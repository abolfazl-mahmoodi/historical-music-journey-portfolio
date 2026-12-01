class WorldTransition{
 boolean running=false;float elapsed=0,duration=3,sourceX,noticeUntil=0;int fromWorld,toWorld;String notice="";
 boolean opening=false,closing=false;
 float openingX,openingY;
 PImage fromImage,toImage,masked;PGraphics mask;JSONArray links,definitions;JSONObject link,clickedLink;
 void load(){links=loadJSONArray("portals.json");definitions=loadJSONArray("worlds.json");mask=createGraphics(1100,640);}
 boolean finalPassage(JSONObject d){return d.getString("role").equals("ending");}
 boolean available(JSONObject d){if(finalPassage(d))return ending!=null&&worldIndex==2&&d.getBoolean("enabled");int target=d.getInt("toWorld");boolean registered=false;for(int i=0;i<definitions.size();i++){JSONObject w=definitions.getJSONObject(i);if(w.getInt("id")==target)registered=w.getBoolean("enabled");}return registered&&portalMusicAvailable(target)&&d.getBoolean("enabled")&&target>=0&&target<worlds.length&&worlds[target]!=null;}
 JSONObject currentLink(){JSONObject best=null;float distance=Float.MAX_VALUE;for(int i=0;i<links.size();i++){JSONObject d=links.getJSONObject(i);if(d.getInt("fromWorld")!=worldIndex)continue;float delta=abs(traveler-d.getFloat("triggerX"));if(delta<distance){best=d;distance=delta;}}return best;}
 boolean nearTrigger(){JSONObject d=currentLink();return !running&&active<0&&d!=null&&abs(traveler-d.getFloat("triggerX"))<=d.getFloat("range");}
 boolean inRange(){JSONObject d=currentLink();return nearTrigger()&&available(d);}
 boolean hit(float x,float y){if(running||active>=0)return false;for(int i=0;i<links.size();i++){JSONObject d=links.getJSONObject(i);if(d.getInt("fromWorld")==worldIndex&&abs(traveler-d.getFloat("triggerX"))<=d.getFloat("range")&&dist(x,y,d.getFloat("triggerX")-camera,ground(d.getFloat("triggerX"))-73)<32){clickedLink=d;return true;}}return false;}
 void begin(){
  if(running||active>=0)return;JSONObject route=clickedLink!=null?clickedLink:currentLink();clickedLink=null;
  if(route==null||route.getInt("fromWorld")!=worldIndex||abs(traveler-route.getFloat("triggerX"))>route.getFloat("range"))return;
  if(!available(route)){notice="The next passage is closed";noticeUntil=millis()+2200;return;}
  if(finalPassage(route)){ending.approach(route);return;}
  opening=closing=false;link=route;fromWorld=worldIndex;toWorld=link.getInt("toWorld");duration=link.getFloat("duration");sourceX=traveler;
  actor.reset(sourceX);steps.clear();leftHeld=rightHeld=false;renderBaseScene();fromImage=get();
  useWorld(toWorld,link.getFloat("entryX"));renderBaseScene();toImage=get();masked=toImage.copy();
  useWorld(fromWorld,sourceX);elapsed=0;running=true;soundscape.placeChapterListener(toWorld,link.getFloat("entryX"));soundscape.placeChapterListener(fromWorld,sourceX);
 }
 void beginOpening(JSONObject route,float markX,float markY){
  link=route;toWorld=0;duration=route.getFloat("duration");sourceX=traveler;
  closing=false;opening=true;running=true;elapsed=0;openingX=markX;openingY=markY;
  intro.drawStage(false);
  fromImage=get();
  useWorld(0,ANCHOR);renderBaseScene(false);toImage=get();masked=toImage.copy();
  actor.reset(sourceX);sceneTime=intro.time;
  setPortalMusicBlend(0,0,1);soundscape.setListener(ANCHOR,false);
 }
 void beginEnding(JSONObject route){
  link=route;duration=route.getFloat("duration");sourceX=traveler;
  opening=false;closing=true;running=true;elapsed=0;
  openingX=route.getFloat("triggerX")-camera;openingY=ground(traveler)-73;
  renderBaseScene(false);fromImage=get();
  actor.reset(ANCHOR);actor.backView=false;ending.drawVoid(false,false);
  toImage=get();masked=toImage.copy();
 }
 void advance(float dt){
  if(!running)return;elapsed=min(duration,elapsed+dt);float t=elapsed/duration;t=t*t*(3-2*t);
  if(opening){
   soundscape.chapterTarget=t;
   if(elapsed>=duration)intro.enterGreece();
   return;
  }
  if(closing){
   soundscape.chapterTarget=1-t;
   if(elapsed>=duration){running=closing=false;ending.arrive();}
   return;
  }
  setPortalMusicBlend(fromWorld,toWorld,t);
  if(elapsed>=duration){running=false;useWorld(toWorld,link.getFloat("entryX"));setPortalMusicBlend(fromWorld,toWorld,1);lastTime=millis();}
 }
 void drawTrigger(){
  pushStyle();for(int n=0;n<links.size();n++){
   JSONObject d=links.getJSONObject(n);if(d.getInt("fromWorld")!=worldIndex)continue;float x=d.getFloat("triggerX")-camera,y=ground(d.getFloat("triggerX"))-73;if(x< -40||x>width+40)continue;
   boolean enabled=available(d);noFill();stroke(enabled?unhex(d.getString("sourceColor")):unhex(d.getString("targetColor")),enabled?210:125);strokeWeight(1.5f);ellipse(x,y,44,44);
   for(int i=-1;i<=1;i++){beginShape();for(int k=0;k<=18;k++){float u=k/18f;vertex(x+i*7+sin(u*PI)*sin(sceneTime*6+i)*1.6f,y-13+u*26);}endShape();}
   int direction=d.getString("role").equals("back")?-1:1;line(x+direction*27,y,x+direction*37,y);line(x+direction*37,y,x+direction*32,y-4);line(x+direction*37,y,x+direction*32,y+4);
   if(active<0&&abs(traveler-d.getFloat("triggerX"))<=d.getFloat("range")){fill(22,23,28,225);noStroke();rect(x-128,y-59,256,24,2);fill(225,198,151);textAlign(CENTER);textSize(11);text(d.getString("label"),x,y-42);}
  }
  if(millis()<noticeUntil&&notice.length()>0){fill(218,193,151);textAlign(RIGHT);textSize(11);text(notice,width-18,40);}popStyle();
 }
 float smoothPhase(float x){x=constrain(x,0,1);return x*x*(3-2*x);}
 void render(){
  float t=constrain(elapsed/duration,0,1),wave=smoothPhase((t-.16f)/.29f),ornament=smoothPhase((t-.43f)/.22f),reveal=smoothPhase((t-.60f)/.40f);
  image(fromImage,0,0);pushStyle();noStroke();fill(16,24,26,45*sin(PI*t));rect(0,0,width,height);
  float cx=width*.58f,cy=height*.52f;
  if(opening||closing){cx=lerp(openingX,cx,wave);cy=lerp(openingY,cy,wave);}
  if(reveal>0){
   float w=lerp(70,width*2.6f,reveal),h=lerp(160,height*2.7f,reveal),top=cy-h*.55f;boolean pointed=link.getString("gateway").equals("pointed");
   mask.beginDraw();mask.background(0);mask.noStroke();mask.fill(255);mask.beginShape();mask.vertex(cx-w/2,height+20);mask.vertex(cx-w/2,cy);
   if(pointed){mask.bezierVertex(cx-w/2,cy-h*.3f,cx-w*.2f,top+h*.12f,cx,top);mask.bezierVertex(cx+w*.2f,top+h*.12f,cx+w/2,cy-h*.3f,cx+w/2,cy);}
   else{mask.bezierVertex(cx-w/2,top,cx+w/2,top,cx+w/2,cy);}
   mask.vertex(cx+w/2,height+20);mask.endShape(CLOSE);mask.endDraw();masked.copy(toImage,0,0,width,height,0,0,width,height);masked.mask(mask.get());image(masked,0,0);
  }
  if(opening||closing){pushMatrix();translate(-camera,0);drawTraveler();popMatrix();}
  float fade=1-smoothPhase((t-.79f)/.2f);int warm=unhex(link.getString("sourceColor")),cool=unhex(link.getString("targetColor")),gold=unhex(link.getString("accentColor"));int petals=link.getInt("petals");String pattern=link.getString("pattern");
  boolean keyboard=link.getBoolean("keyboard",false);
  float aligned=keyboard?smoothPhase((t-.54f)/.24f):0;
  noFill();strokeWeight(1.8f);
  for(int pass=0;pass<2;pass++)for(int i=0;i<7;i++){
   int c=i%2==0?lerpColor(warm,cool,wave*.9f):lerpColor(warm,gold,ornament);if(pass==0){stroke(18,21,25,210*fade);strokeWeight(3.8f);}else{stroke(c,255*fade);strokeWeight(1.8f);}beginShape();
   float radius=(50+i*19)*(1+.035f*sin(elapsed*8-i));
   for(int k=0;k<=120;k++){
    float u=k/120f,a=-HALF_PI+u*TWO_PI;float sx=cx+(i-3)*20+sin(PI*u)*sin(elapsed*29+i*1.3f+u*PI)*10*(1-wave),sy=cy-130+u*260;
    float design=pattern.equals("girih")||closing?(i%2==0?1:.75f+.25f*cos(a*petals)):pattern.equals("laurel")?(1+.10f*sin(a*petals)):(.78f+.22f*sin(a*3+i*.4f));
    float r=radius*lerp(1,design,ornament),px=cx+cos(a)*r,py=cy+sin(a)*r;
    float lane=cx-112+i*32;
    float keyX=lane+((u>.25f && u<.75f)?24:0);
    float keyY=cy+((u>.25f && u<.5f)||(u>.75f && u<1)?-9:57);
    vertex(lerp(lerp(sx,px,wave),keyX,aligned),lerp(lerp(sy,py,wave),keyY,aligned));
   }endShape();
  }
  if(wave<1){pushStyle();float a=220*(1-wave);stroke(23,21,24,a);strokeWeight(8);line(cx-77,cy-137,cx+77,cy-137);line(cx-77,cy+137,cx+77,cy+137);stroke(warm,a);strokeWeight(1.4f);line(cx-77,cy-137,cx+77,cy-137);line(cx-77,cy+137,cx+77,cy+137);fill(23,21,24,a);for(int i=0;i<7;i++){ellipse(cx+(i-3)*20,cy-137,6,6);ellipse(cx+(i-3)*20,cy+137,6,6);}popStyle();}
  if(ornament>0){stroke(gold,200*ornament*fade*(1-aligned));strokeWeight(1.3f);pushMatrix();translate(cx,cy);rotate(elapsed*.13f);
   for(int j=0;j<petals;j++){pushMatrix();rotate(j*TWO_PI/petals);if(pattern.equals("laurel")){ellipse(132,0,24,7);ellipse(150,8,18,6);}else if(pattern.equals("girih")){line(82,0,135,29);line(135,29,177,0);line(177,0,135,-29);line(135,-29,82,0);}else{
    bezier(84,0,114,-26,166,-30,171,-4);
    bezier(171,-4,169,13,140,16,138,1);arc(143,1,14,10,-PI*.6f,PI);
    bezier(84,0,114,26,166,30,171,4);
   }popMatrix();}popMatrix();
  }
  if(keyboard && aligned>0)drawKeyboardPassage(cx,cy,gold,aligned*fade,t);
  popStyle();
 }
 void drawKeyboardPassage(float x,float y,int gold,float alpha,float t) {
  pushStyle();float left=x-114,top=y-11;
  stroke(gold,223*alpha);strokeWeight(1.35f);
  for(int i=0;i<7;i++){
   fill(216,176,112,70*alpha);rect(left+i*32,top,28,67,2);
  }
  for(int i:new int[]{1,2,4,5,6}){
   fill(19,24,40,223*alpha);rect(left+i*32-9,top,14,38,2);
  }
  float strike=smoothPhase((t-.72f)/.10f);
  pushMatrix();translate(x+7,y-57);rotate(lerp(-.55f,.19f,strike));
  stroke(59,34,31,225*alpha);strokeWeight(8);line(-52,13,42,-13);
  stroke(199,145,89,230*alpha);strokeWeight(3);line(-52,13,42,-13);
  fill(205,157,110,240*alpha);stroke(gold,220*alpha);ellipse(42,-13,25,15);popMatrix();
  popStyle();
 }

}
