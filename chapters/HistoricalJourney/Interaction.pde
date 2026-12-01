class Discovery{
  String id,name,fact,sourceUrl; PImage faText,faPhase;
  ArtLayer layer;
  float x,y,w,h,focus,range,markerOffset=25,markerLift=63;
  PImage crop;
  ResonantInk resonance;
  JSONObject lesson;
  String phase;
  Discovery(JSONObject d,ArtLayer l,float worldFocus){
    id=d.getString("id");name=d.getString("name");fact=d.getString("fact");sourceUrl=d.getString("sourceUrl");
    if(d.hasKey("fa"))faText=makePersianText(d.getString("fa"),420,52);
    layer=l;focus=worldFocus;range=d.getFloat("range");
    if(d.hasKey("marker")) {
      JSONArray marker=d.getJSONArray("marker");
      markerOffset=marker.getFloat(0);markerLift=marker.getFloat(1);
    }
    JSONArray z=d.getJSONArray("zone");
    x=l.x+z.getFloat(0)*l.w;y=l.y+z.getFloat(1)*l.h;w=z.getFloat(2)*l.w;h=z.getFloat(3)*l.h;
    int sx=round(z.getFloat(0)*l.art.width),sy=round(z.getFloat(1)*l.art.height);
    int sw=round(z.getFloat(2)*l.art.width),sh=round(z.getFloat(3)*l.art.height);
    crop=l.art.get(sx,sy,sw,sh);
    lesson=lessonData.getJSONObject(id);phase=lesson.getString("phase");
    if(lesson.hasKey("faPhase")) faPhase=makePersianText(lesson.getString("faPhase"),98,22);
    resonance=new ResonantInk(d.getJSONObject("resonance"));
  }
  boolean inRange(){return abs(traveler-focus)<=range;}
  boolean contains(float sx,float sy){
    float wx=sx+camera;
    if(wx<x || wx>x+w || sy<y || sy>y+h)return false;
    int px=constrain((int)((wx-x)/w*crop.width),0,crop.width-1);
    int py=constrain((int)((sy-y)/h*crop.height),0,crop.height-1);
    return ((crop.pixels[py*crop.width+px]>>>24)&255)>30;
  }
  void drawHighlight(){
    resonance.draw(layer);
    drawDiscoveryMarker(this);
  }
}
int nearby(){
  if(neutral)return -1;
  int best=-1;float distance=Float.MAX_VALUE;
  for(int i=0;i<3;i++){
    float d=abs(traveler-discoveries[i].focus);
    if(discoveries[i].inRange() && d<distance){best=i;distance=d;}
  }
  return best;
}
void openDiscovery(int n){
  if(neutral || active>=0 || n<0 || n>=3 || !discoveries[n].inRange())return;
  active=n;beginLesson(discoveries[n]);visited[n]=true;actor.inspect();if(steps!=null)steps.clear();
  leftHeld=false;rightHeld=false;
}
void closeDiscovery(){soundscape.stopListeningPreview();actor.resume();freezeUntilInput=true;active=-1;leftHeld=false;rightHeld=false;lastTime=millis();}
void inspect(){if(active>=0)closeDiscovery();else if(portal.nearTrigger())portal.begin();else openDiscovery(nearby());}
void hud(){
 pushStyle();
 if(!help){fill(218,192,149,145);textSize(10);textAlign(RIGHT);text("H · controls",width-16,height-14);popStyle();return;}
 noStroke();fill(19,19,24,235);rect(18,55,566,172,3);fill(226,199,154);textAlign(LEFT);textSize(12);textLeading(23);
 text("A/D or arrows: walk (130 px/s)    E/click: inspect or portal\n1–3: current chapter discoveries    R: restart chapter\nM: music mute    +/-: music level\nF: footsteps mute    [ / ]: footstep level\nC: source credits    G: Greece    N: neutral stage\nI: replay introduction    H: close controls",34,68,540,151);popStyle();
}
void restart(){portal.running=false;seek(0);sceneTime=0;active=-1;leftHeld=false;rightHeld=false;eHeld=false;for(int i=0;i<3;i++)visited[i]=false;}
void keyPressed(){
  if(introActive){intro.press(key,keyCode);if(key==ESC)key=0;return;}
  if(ending!=null&&ending.running()){ending.press(key,keyCode);if(key==ESC)key=0;return;}
  if(portal.running){if(key==ESC)key=0;return;}
  if(handlePianoPress(key))return;
  if((key=='i'||key=='I')&&intro!=null&&active<0&&!credits){intro.begin();return;}
  if((key=='c'||key=='C')&&active<0){credits=!credits;return;}
  if((key=='g'||key=='G')&&active<0){useWorld(0,ANCHOR);setPortalMusicBlend(0,0,1);freezeUntilInput=false;return;}
  if(debugSpeedToggle && (key=='p'||key=='P') && active<0){SPEED=SPEED<120?130:110;return;}
  if(soundscape!=null && soundscape.handleKey(key,true))return;
  if(key=='f'||key=='F'){if(!fHeld)steps.muted=!steps.muted;fHeld=true;return;}
  if(key=='['){steps.footstepGain=max(0,steps.footstepGain-.02f);return;}
  if(key==']'){steps.footstepGain=min(.5f,steps.footstepGain+.02f);return;}
  if(key=='e'||key=='E'){if(eHeld)return;eHeld=true;}
  if(active>=0){
    if(key=='e'||key=='E'||key==ESC){if(key==ESC)key=0;closeDiscovery();}
    else if(key>='1' && key<='3' && !lessonKeyHeld) {
      lessonKeyHeld=true;chooseLesson(key-'1');
    }
    return;
  }
  if(key==CODED){if(keyCode==LEFT)leftHeld=true;if(keyCode==RIGHT)rightHeld=true;}
  if(key=='a'||key=='A')leftHeld=true;
  if(key=='d'||key=='D')rightHeld=true;
  if(key=='e'||key=='E')inspect();
  if(key=='n'||key=='N'){neutral=!neutral;actor.updateOrigin();}
  if(key=='h'||key=='H')help=!help;
  if(key>='1'&&key<='3'){seek((stops[key-'1']-ANCHOR)/(WORLD-width));leftHeld=false;rightHeld=false;}
  if(key=='r'||key=='R')restart();
  if(key==ESC)key=0;
}
void keyReleased(){
  if(introActive){intro.release(key,keyCode);return;}
  if(ending!=null&&ending.running()){ending.release(key,keyCode);return;}
  releasePianoKey(key);
  if(key>='1' && key<='3')lessonKeyHeld=false;
  if(key=='f'||key=='F')fHeld=false;
  if(soundscape!=null && soundscape.handleKey(key,false))return;
  if(key=='e'||key=='E')eHeld=false;
  if(key==CODED){if(keyCode==LEFT)leftHeld=false;if(keyCode==RIGHT)rightHeld=false;}
  if(key=='a'||key=='A')leftHeld=false;
  if(key=='d'||key=='D')rightHeld=false;
}
void keyTyped(){if(introActive)intro.type(key);}
void focusLost(){if(introActive)intro.clearInput();if(ending!=null&&ending.running()){ending.held.clear();soundscape.muteHeld=false;}Arrays.fill(pianoDown,false);lessonKeyHeld=false;leftHeld=false;rightHeld=false;eHeld=fHeld=false;freezeUntilInput=true;if(steps!=null)steps.clear();}
void mousePressed(){
  if(introActive){intro.click(mouseX,mouseY);return;}
  if(ending!=null&&ending.running()){ending.click(mouseX,mouseY);return;}
  if(portal.running)return;
  if(active<0&&portal.hit(mouseX,mouseY)){portal.begin();return;}
  if(active>=0){clickLesson(mouseX,mouseY);return;}
  int n=nearby();
  if(n>=0 && (discoveries[n].contains(mouseX,mouseY) || hitDiscoveryMarker(discoveries[n],mouseX,mouseY)))openDiscovery(n);
}
