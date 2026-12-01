enum IntroStage { GREET, NAME, ACKNOWLEDGE, INVITE, STORY, CONCERT, GIFT, NIGHT, HEAR, ECHO, REVEAL, VISION, WALK, EXPLORE, INSPECT, PORTAL, TRANSITION, COMPLETE }

boolean introActive;
String playerName="Friend";
int introHintUntil;
IntroController intro;
boolean introEnabled(){return true;}
void mouseMoved(){if(introActive)intro.hoverEcho(mouseX,mouseY);}

class IntroController {
  final JSONObject copy=loadJSONObject("intro.json");
  final JSONObject openingRoute=copy.getJSONObject("portal");
  final IntroArt art=new IntroArt();
  final HashSet<Integer> held=new HashSet<Integer>();
  final float keyWorld=730,reach=126;
  final int nameLimit=24;
  final float[] echoX={454,590,796},echoY={325,285,317};
  final int keyEcho=1;
  final float revealSeconds=1.25f;
  IntroStage stage=IntroStage.COMPLETE;
  String draft="";
  float time,beatTime;
  boolean named,needsFreshMovement,ignoreOpeningSpace;
  boolean echoRevealed,pointerFocus;
  int echoFocus=-1,dullEcho=-1;
  float dullUntil;

  void change(IntroStage next){stage=next;beatTime=0;}

  void begin(){
    introActive=true;
    portal.running=portal.opening=false;
    useWorld(0,ANCHOR);
    actor.backView=false;
    soundscape.chapterTarget=0;
    if(soundscape.frames==0)soundscape.chapterGain=0;
    soundscape.setListener(ANCHOR,false);
    draft=named?playerName:"";
    time=0;
    echoRevealed=pointerFocus=false;
    echoFocus=dullEcho=-1;
    dullUntil=0;
    clearInput();
    change(IntroStage.GREET);
    soundscape.introPluck();
    lastTime=millis();
  }

  void clearInput(){
    held.clear();
    ignoreOpeningSpace=false;
    soundscape.muteHeld=false;
    needsFreshMovement=true;
    steps.clear();
  }

  void enterGreece(){
    portal.running=portal.opening=false;
    introActive=false;
    change(IntroStage.COMPLETE);
    clearInput();
    useWorld(0,ANCHOR);
    actor.backView=false;
    soundscape.setListener(ANCHOR,false);
    setPortalMusicBlend(0,0,1);
    soundscape.chapterTarget=1;
    introHintUntil=millis()+8500;
    lastTime=millis();
  }

  boolean inReach(){return abs(traveler-keyWorld)<=reach;}
  float featureX(){return keyWorld-camera;}
  float featureY(){return ground(keyWorld)-86;}
  float sealX(){return featureX()+32;}
  float sealY(){return featureY()-62;}
  boolean walkingStage(){return stage==IntroStage.WALK||stage==IntroStage.EXPLORE||stage==IntroStage.PORTAL;}
  boolean memoryStage(){return stage==IntroStage.CONCERT||stage==IntroStage.GIFT||stage==IntroStage.NIGHT;}
  boolean compactDialogue(){
    return stage==IntroStage.ACKNOWLEDGE||stage==IntroStage.INVITE||stage==IntroStage.STORY||memoryStage();
  }

  void update(float dt){
    if(stage==IntroStage.TRANSITION){
      portal.advance(dt);
      return;
    }
    if(stage==IntroStage.INSPECT)return;
    time+=dt;beatTime+=dt;sceneTime=time;
    if(stage==IntroStage.REVEAL&&echoRevealed&&beatTime>=revealSeconds)change(IntroStage.VISION);
    if(!walkingStage()||needsFreshMovement)return;
    int direction=(held.contains((int)'d')||held.contains(1000+RIGHT)?1:0)
      -(held.contains((int)'a')||held.contains(1000+LEFT)?1:0);
    if(traveler>=keyWorld+55&&direction>0)direction=0;
    advanceMotion(dt,direction);
    soundscape.setListener(traveler,false);
    if(stage==IntroStage.WALK&&inReach())change(IntroStage.EXPLORE);
  }

  int keyId(char c,int code){return c==CODED?1000+code:Character.toLowerCase(c);}
  void release(char c,int code){
    held.remove(keyId(c,code));
    if(c==' ')ignoreOpeningSpace=false;
    if(c=='m'||c=='M')soundscape.handleKey(c,false);
  }

  void press(char c,int code){
    int id=keyId(c,code);
    if(stage==IntroStage.NAME && (c==BACKSPACE||c==DELETE)){
      if(!draft.isEmpty())draft=draft.substring(0,draft.offsetByCodePoints(draft.length(),-1));
      return;
    }
    if(!held.add(id))return;
    if((id=='s'&&stage!=IntroStage.NAME)||(c==ESC&&stage==IntroStage.NAME)){
      enterGreece();
      return;
    }
    if(stage==IntroStage.TRANSITION)return;
    boolean confirm=c==ENTER||c==RETURN||c==' ';
    if(stage==IntroStage.NAME){
      if(c==ENTER||c==RETURN)confirmName();
      return;
    }
    if(soundscape.handleKey(c,true))return;
    if(id=='f'){steps.muted=!steps.muted;return;}
    if(stage==IntroStage.ECHO){
      if(id=='a'||id==1000+LEFT)cycleEcho(-1);
      else if(id=='d'||id==1000+RIGHT)cycleEcho(1);
      else if(id=='e'||c==ENTER||c==RETURN)selectEcho(echoFocus);
      return;
    }
    if(stage==IntroStage.INSPECT){
      if(id=='e'||c==ESC)closeInspection();
      return;
    }
    if(walkingStage() && (id=='a'||id=='d'||id==1000+LEFT||id==1000+RIGHT))
      needsFreshMovement=false;
    if(id=='e'&&inReach()){
      if(stage==IntroStage.EXPLORE)inspectKey();
      else if(stage==IntroStage.PORTAL)beginPortal();
      return;
    }
    if(confirm){
      ignoreOpeningSpace=stage==IntroStage.GREET&&c==' ';
      advanceDialogue();
    }
  }

  void type(char c){
    if(c==' '&&ignoreOpeningSpace){ignoreOpeningSpace=false;return;}
    if(stage!=IntroStage.NAME||Character.isISOControl(c)||c==CODED
      ||Character.isSurrogate(c)||Character.getType(c)==Character.FORMAT)return;
    if(draft.length()<nameLimit)draft+=c;
  }

  void confirmName(){
    playerName=draft.strip();
    if(playerName.isEmpty())playerName=copy.getString("fallbackName");
    named=true;
    change(IntroStage.ACKNOWLEDGE);
  }

  void advanceDialogue(){
    switch(stage){
      case GREET: change(IntroStage.NAME); break;
      case ACKNOWLEDGE: change(IntroStage.INVITE); break;
      case INVITE: change(IntroStage.STORY); break;
      case STORY: change(IntroStage.CONCERT); break;
      case CONCERT: change(IntroStage.GIFT); soundscape.introPluck(); break;
      case GIFT: change(IntroStage.NIGHT); soundscape.introPluck(); break;
      case NIGHT: change(IntroStage.HEAR); soundscape.introPluck(); break;
      case HEAR: change(IntroStage.ECHO); break;
      case VISION:
        if(echoRevealed){needsFreshMovement=true;change(IntroStage.WALK);}
        break;
      default: break;
    }
  }

  int echoAt(float x,float y){
    for(int i=0;i<echoX.length;i++)if(dist(x,y,echoX[i],echoY[i])<=40)return i;
    return -1;
  }

  void hoverEcho(float x,float y){
    if(stage!=IntroStage.ECHO)return;
    echoFocus=echoAt(x,y);
    pointerFocus=echoFocus>=0;
  }

  void cycleEcho(int direction){
    pointerFocus=false;
    int count=echoX.length;
    echoFocus=echoFocus<0?(direction>0?0:count-1):(echoFocus+count+direction)%count;
  }

  void selectEcho(int index){
    if(stage!=IntroStage.ECHO||index<0)return;
    if(index!=keyEcho){
      dullEcho=index;
      dullUntil=time+.6f;
      return;
    }
    echoRevealed=true;
    change(IntroStage.REVEAL);
    soundscape.introPluck();
  }

  boolean inside(float x,float y,float left,float top,float w,float h){
    return x>=left&&x<=left+w&&y>=top&&y<=top+h;
  }
  void click(float x,float y){
    if(inside(x,y,908,24,165,38)){enterGreece();return;}
    if(stage==IntroStage.NAME){
      if(inside(x,y,752,475,123,36))confirmName();
      return;
    }
    if(stage==IntroStage.ECHO){selectEcho(echoAt(x,y));return;}
    if(compactDialogue()){
      if(art.hitCompactNext(x,y,memoryStage()))advanceDialogue();
      return;
    }
    if(stage==IntroStage.VISION){
      if(inside(x,y,798,211,155,37))advanceDialogue();
      return;
    }
    if(stage==IntroStage.INSPECT){
      if(inside(x,y,724,395,180,43)||inside(x,y,870,217,42,42))closeInspection();
      return;
    }
    if(stage==IntroStage.EXPLORE&&inReach()&&(dist(x,y,featureX(),featureY())<33
      ||inside(x,y,sealX(),sealY(),MARKER_W,MARKER_H)))inspectKey();
    else if(stage==IntroStage.PORTAL&&inReach()&&(dist(x,y,featureX(),featureY())<36
      ||inside(x,y,featureX()-116,featureY()-61,232,29)))beginPortal();
    else if(inside(x,y,750,480,155,37))advanceDialogue();
  }

  void inspectKey(){
    change(IntroStage.INSPECT);
    actor.inspect();
    steps.clear();
    soundscape.setListener(traveler,true);
    soundscape.introPluck();
  }
  void closeInspection(){
    actor.resume();
    needsFreshMovement=true;
    held.remove((int)'a');held.remove((int)'d');held.remove(1000+LEFT);held.remove(1000+RIGHT);
    soundscape.setListener(traveler,false);
    change(IntroStage.PORTAL);
  }

  void beginPortal(){
    change(IntroStage.TRANSITION);
    steps.clear();
    soundscape.introPluck();
    portal.beginOpening(openingRoute,featureX(),featureY());
  }

  String words(String field){return copy.getString(field).replace("{name}",playerName).replace("{traveler}",copy.getString("traveler"));}

  void render(){
    if(stage==IntroStage.TRANSITION)portal.render();
    else {
      drawStage(!memoryStage());
      art.ui(this);
    }
    art.button(908,24,165,38,stage==IntroStage.NAME?"Esc · Skip intro":"S · Skip intro");
  }

  void drawStage(boolean showActor){
    art.stage(this,showActor);
  }
}
