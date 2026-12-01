enum EndingStage { OFF, PASSAGE, TRANSITION, RETURN, KEY, RESONANCE, REALIZATION, VISION, GOODBYE, BAND, HOME, FADE, TITLE, CREDITS }
EndingController ending;

class EndingController {
  final JSONObject copy=loadJSONObject("ending.json");
  final HashSet<Integer> held=new HashSet<Integer>();
  final IntroArt art=intro.art;
  final float keyX=650,keyY=384;
  final float[] echoX={439,650,864}, echoY={316,209,316};
  final int[] inks={color(224,173,105),color(105,184,173),color(136,161,207)};
  final float[] entrances={.32f,1.92f,3.52f};
  final String[] options={"Restart Journey","Explore Historical Chapters","Credits","Exit"};
  EndingStage stage=EndingStage.OFF;
  JSONObject route;
  int played,selected;
  float age;
  boolean keyFocus;
  String endingText(String name){return copy.getString(name).replace("{name}",playerName);}
  boolean running(){return stage!=EndingStage.OFF;}
  void set(EndingStage next){stage=next;age=0;}
  void approach(JSONObject link){
    route=link;held.clear();
    if(eHeld)held.add((int)'e');
    leftHeld=rightHeld=false;steps.clear();
    actor.reset(traveler);actor.backView=false;
    soundscape.introPluck();
    set(EndingStage.PASSAGE);
  }
  void arrive(){
    played=0;keyFocus=false;selected=0;
    intro.time=0;
    soundscape.chapterTarget=0;
    set(EndingStage.RETURN);
  }
  void activate(){
    if(stage!=EndingStage.KEY)return;
    played=0;keyFocus=true;set(EndingStage.RESONANCE);
  }
  void update(float dt){
    if(stage==EndingStage.TRANSITION){portal.advance(dt);return;}
    age+=dt;
    if(stage==EndingStage.RESONANCE){
      if(played<entrances.length&&age>=entrances[played])soundscape.endingEcho(played++);
      if(age>=6.1f)set(EndingStage.REALIZATION);
    }
    if(stage==EndingStage.FADE&&age>=1.05f)set(EndingStage.TITLE);
    if(stage!=EndingStage.PASSAGE)intro.time+=dt;
  }
  void advance(){
    switch(stage){
      case PASSAGE:
        set(EndingStage.TRANSITION);portal.beginEnding(route);break;
      case RETURN: set(EndingStage.KEY);break;
      case REALIZATION: set(EndingStage.VISION);break;
      case VISION: set(EndingStage.GOODBYE);break;
      case GOODBYE: set(EndingStage.BAND);break;
      case BAND: set(EndingStage.HOME);break;
      case HOME: set(EndingStage.FADE);break;
      default: break;
    }
  }
  void press(char c,int code){
    int id=intro.keyId(c,code);
    if(!held.add(id))return;
    if(soundscape.handleKey(c,true))return;
    boolean select=c==ENTER||c==RETURN||id=='e';
    if(stage==EndingStage.CREDITS){
      if(c==ESC||id=='c'||select)set(EndingStage.TITLE);
      return;
    }
    if(stage==EndingStage.TITLE){
      if(c==CODED&&(code==UP||code==LEFT))selected=(selected+3)%4;
      if(c==CODED&&(code==DOWN||code==RIGHT))selected=(selected+1)%4;
      if(select||c==' '){
        chooseOption(selected);
        if(introActive)intro.held.add(id);
      }
      return;
    }
    if(stage==EndingStage.KEY){
      if(c==CODED&&(code==LEFT||code==RIGHT)||id=='a'||id=='d'||c==TAB)keyFocus=true;
      if(select)activate();
      return;
    }
    if(select||c==' ')advance();
  }
  void release(char c,int code){
    held.remove(intro.keyId(c,code));
    if(c=='m'||c=='M')soundscape.handleKey(c,false);
  }
  void click(float x,float y){
    if(stage==EndingStage.KEY){
      if(dist(x,y,keyX,keyY)<45||intro.inside(x,y,512,438,276,38))activate();
      return;
    }
    if(stage==EndingStage.CREDITS){
      if(intro.inside(x,y,834,568,206,35))set(EndingStage.TITLE);
      return;
    }
    if(stage==EndingStage.TITLE){
      for(int i=0;i<4;i++)if(intro.inside(x,y,menuX(i),menuY(i),248,42)){chooseOption(i);return;}
      return;
    }
    if(intro.inside(x,y,art.nextX,art.nextY+dialogueOffset(),art.nextW,art.nextH))advance();
  }
  int menuX(int index){return 292+268*(index%2);}
  int menuY(int index){return 348+56*(index/2);}
  void chooseOption(int index){
    switch(index){
      case 0:
        clear();
        for(Chapter chapter:worlds)Arrays.fill(chapter.visits,false);
        playerName=intro.copy.getString("fallbackName");intro.named=false;firstDiscoverySeen=false;
        soundscape.heardSanctuary=false;intro.begin();
        break;
      case 1: clear();intro.enterGreece();break;
      case 2: set(EndingStage.CREDITS);break;
      case 3: exit();break;
      default: break;
    }
  }
  void clear(){
    set(EndingStage.OFF);held.clear();portal.opening=portal.closing=portal.running=false;
    route=null;played=selected=0;keyFocus=false;
    steps.clear();leftHeld=rightHeld=eHeld=fHeld=false;
  }

  void drawVoid(boolean showActor,boolean memories){
    intro.drawStage(showActor);
    if(!memories)return;
    pushStyle();
    for(int i=0;i<3;i++){
      float progress=stage==EndingStage.RESONANCE?portal.smoothPhase((age-entrances[i])/.84f):0;
      float x=lerp(echoX[i],keyX,progress),y=lerp(echoY[i],keyY,progress);
      if(stage==EndingStage.RESONANCE&&progress>0){
        noFill();stroke(inks[i],125*(1-progress*.72f));strokeWeight(1.2f);
        bezier(echoX[i],echoY[i],x,echoY[i]+26,x,y-18,x,y);
      }
      boolean settled=stage==EndingStage.REALIZATION||stage==EndingStage.VISION||stage==EndingStage.GOODBYE||stage==EndingStage.BAND;
      if(progress<.995f)instrumentMark(i,x,y,settled?65:139+28*sin(intro.time*2.2f-i));
    }
    if(stage!=EndingStage.RETURN){
      boolean bright=keyFocus||dist(mouseX,mouseY,keyX,keyY)<45||stage==EndingStage.RESONANCE;
      art.resonance(keyX,keyY,intro.time,bright);
      if(stage==EndingStage.RESONANCE&&age>=4.35f){
        float pulse=constrain((age-4.35f)/1.5f,0,1);
        noFill();stroke(art.gold,137*(1-pulse));strokeWeight(1.1f);
        ellipse(keyX,keyY,44+pulse*61,48+pulse*67);
      }
    }
    popStyle();
  }
  void instrumentMark(int i,float x,float y,float alpha){
    pushMatrix();translate(x,y);noFill();stroke(inks[i],alpha);strokeWeight(1.3f);
    if(i==0){
      bezier(-17,-20,-29,-40,-22,7,-13,16);bezier(17,-20,29,-40,22,7,13,16);
      line(-20,-19,20,-19);line(-13,16,13,16);
      for(int n=-3;n<=3;n++)line(n*4,-19,n*3,15);
      arc(0,15,26,12,0,PI);
    }else if(i==1){
      ellipse(-14,9,22,32);line(-10,3,24,-25);line(-7,6,27,-22);
      line(21,-22,22,-28);line(25,-23,29,-22);arc(-14,12,12,19,0,PI+.1f);
    }else{
      beginShape();vertex(-28,-3);vertex(-16,-17);bezierVertex(2,-23,26,-16,30,-8);vertex(24,1);vertex(-28,1);endShape();
      rect(-28,2,52,14,1);for(int n=1;n<7;n++)line(-28+7*n,2,-28+7*n,16);
      line(-22,16,-24,23);line(20,16,22,23);
    }
    popMatrix();
  }
  void render(){
    pushStyle();
    if(stage==EndingStage.TRANSITION){portal.render();popStyle();return;}
    if(stage==EndingStage.PASSAGE)renderBaseScene();
    else if(stage==EndingStage.HOME||stage==EndingStage.FADE)home();
    else if(stage==EndingStage.TITLE||stage==EndingStage.CREDITS)title();
    else drawVoid(true,true);
    switch(stage){
      case PASSAGE: dialogue("portal");break;
      case RETURN: dialogue("return");break;
      case KEY: art.button(512,438,276,38,"E · Bring the echoes together");break;
      case REALIZATION: dialogue("realization");break;
      case VISION: dialogue("vision");break;
      case GOODBYE: dialogue("goodbye");break;
      case BAND: dialogue("band");break;
      case HOME: dialogue("home");break;
      default: break;
    }
    popStyle();
  }
  void dialogue(String field){
    art.compact(intro.words("traveler"),endingText(field),null,dialogueOffset());
  }
  int dialogueOffset(){return stage==EndingStage.HOME?0:-430;}
  void home(){
    image(art.paper,0,0);
    PImage room=art.memories[2];
    float h=440,w=h*room.width/room.height;
    image(room,(width-w)/2,64,w,h);
    if(stage==EndingStage.FADE){noStroke();fill(11,8,15,255*portal.smoothPhase(age/1.05f));rect(0,0,width,height);}
  }
  void title(){
    image(art.paper,0,0);
    if(stage==EndingStage.CREDITS){
      drawCredits(false);
      art.button(834,568,206,35,"Back · Esc / C");
      return;
    }
    textFont(art.titleFont);textSize(43);textAlign(CENTER,BASELINE);fill(art.pale);
    text(endingText("title"),width/2,211);
    stroke(art.gold,115);line(426,236,674,236);
    textFont(art.storyFont);textSize(22);fill(art.pale);text(endingText("closing"),width/2,275);
    textSize(18);text(endingText("thanks"),width/2,311);
    for(int i=0;i<4;i++)art.button(menuX(i),menuY(i),248,42,(i==selected?"›  ":"")+options[i]);
  }
}
