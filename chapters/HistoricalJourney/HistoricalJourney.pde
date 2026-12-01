import java.util.*;
final float WORLD=5600, ANCHOR=308;
float SPEED=130,traveler=ANCHOR,camera=0,lastTime,sceneTime=0;
boolean leftHeld,rightHeld,eHeld,fHeld,help=false,neutral=false,freezeUntilInput=false;
boolean[] visited=new boolean[3];
int facing=1,active=-1;
float[] stops=new float[3];
ArtLayer mountains;ArtLayer[] sections=new ArtLayer[3];Discovery[] discoveries=new Discovery[3];
JSONObject animation,geometry;JSONArray frameData;PImage[] frames;PImage idle,back;PShape sideGuitar,backGuitar;
PImage[][] transitions=new PImage[3][];Player actor;Footsteps steps;
String assets="character";
void settings(){size(1100,640);smooth(4);pixelDensity(1);}
void setup(){
 surface.setTitle("The Space Between Notes · Historical Music Journey");textFont(createFont("Monospaced",14));noiseSeed(73);frameRate(60);
 loadScene();loadCharacter();actor=new Player();
 soundscape=new Soundscape(false);steps=new Footsteps();actor.reset(ANCHOR);soundscape.setListener(traveler,false);
 if(introEnabled()){intro=new IntroController();ending=new EndingController();intro.begin();}
 if(audioHardwareEnabled())soundscape.startDevice();lastTime=millis();
}
void loadCharacter(){
 animation=loadJSONObject("character/character-animation.json");geometry=loadJSONObject("character/guitar-geometry.json");frameData=animation.getJSONArray("frames");
 frames=new PImage[frameData.size()];for(int i=0;i<frames.length;i++)frames[i]=loadImage(assets+"/frames/"+nf(i,2)+".png");
 idle=loadImage(assets+"/idle.png");back=loadImage(assets+"/back.png");sideGuitar=loadShape(assets+"/guitar/side-right.svg");backGuitar=loadShape(assets+"/guitar/back.svg");
 for(int t=0;t<3;t++){int count=animation.getJSONObject("transitions").getJSONArray(new String[]{"start","stop-r","stop-l"}[t]).size();transitions[t]=new PImage[count];for(int i=0;i<count;i++)transitions[t][i]=loadImage(assets+"/"+new String[]{"start","stop-r","stop-l"}[t]+"/"+nf(i,2)+".png");}

}
float ground(float x){return neutral?583:583+2.5f*sin(x*.0012f);}
float progress(){return constrain(camera/(WORLD-width),0,1);}
void seek(float p){
 traveler=ANCHOR+constrain(p,0,1)*(WORLD-width);camera=traveler-ANCHOR;
 if(steps!=null)steps.clear();if(actor!=null)actor.reset(traveler);freezeUntilInput=false;
 if(soundscape!=null)soundscape.setListener(traveler,active>=0);
}
void advanceMotion(float dt,int input){
 if((traveler<=ANCHOR+.1f&&input<0)||(traveler>=WORLD-width+ANCHOR-.1f&&input>0))input=0;
 steps.beginVisualFrame();actor.advance(dt,input);
 float shift=constrain(traveler,ANCHOR,WORLD-width+ANCHOR)-traveler;
 if(shift!=0){actor.rootX+=shift;actor.footWorld+=shift;actor.updateOrigin();}
}
void draw(){
 float now=millis(),dt=constrain((now-lastTime)/1000f,0,.05f);lastTime=now;
 if(introActive){intro.update(dt);intro.render();soundscape.drawStatus();return;}
 if(ending!=null&&ending.running()){ending.update(dt);ending.render();return;}
 if(!focused){leftHeld=rightHeld=false;eHeld=fHeld=false;freezeUntilInput=true;steps.clear();}
 if(portal.running){portal.advance(dt);}else if(active<0){
  sceneTime+=dt;int input=(rightHeld?1:0)-(leftHeld?1:0);
  if(input!=0)freezeUntilInput=false;
  if(!freezeUntilInput)advanceMotion(dt,input);
 }
 soundscape.setListener(portal.running?portal.sourceX:traveler,active>=0);if(!portal.running)soundscape.placeChapterListener(worldIndex,traveler);renderScene();soundscape.drawStatus();
}
void drawTraveler(){actor.draw();}
void renderBaseScene(){renderBaseScene(true);}
void renderBaseScene(boolean showTraveler){
 if(neutral){
  background(221,209,187);noStroke();fill(204,191,168);rect(0,583,width,57);stroke(145,137,122);line(0,583,width,583);noStroke();
  for(int i=-100;i<250;i++){float x=i*40-camera;if(x>=0&&x<width){stroke(174,163,142);line(x,587,x,591);noStroke();}}
  pushMatrix();translate(-camera,0);drawTraveler();popMatrix();hud();if(active>=0)panel();return;
 }
 background(208,161,103);mountains.render(camera);drawAtmosphere();
 if(worldIndex==0)drawGreekTreesBehindTraveler();
 else if(worldIndex==1)drawPersianStreet();
 else if(worldIndex==2)augsburgLegacyRoom.render(camera);
 for(ArtLayer section:sections)section.render(camera);
 if(worldIndex==1)drawPersianForeground();
 if(worldIndex==2)drawAugsburgForeground();
 pushMatrix();translate(-camera,0);drawGround();popMatrix();
 if(showTraveler){pushMatrix();translate(-camera,0);drawTraveler();popMatrix();}
 if(worldIndex==0)drawReviewGreekForeground();drawVignette();hud();
 if(active>=0) panel();
 else {
   int near=nearby();
   if(near>=0 && !portal.running) discoveries[near].drawHighlight();
   else if (showTraveler && !portal.running && !firstDiscoverySeen && worldIndex==0
     && (millis()<9000 || millis()<introHintUntil) && progress()<.10f)
     firstInteractionHint();
 }
}
void check(boolean value,String message){if(!value)throw new RuntimeException(message);}

void renderScene(){if(portal.running)portal.render();else{renderBaseScene();if(!neutral&&active<0)portal.drawTrigger();if(credits)drawCredits();}}
