 void drawActor(PImage body,float x,float y,float scale,int direction,boolean isBack){
  pushStyle();pushMatrix();translate(x,y);scale(direction*scale,scale);noTint();
  JSONObject view=geometry.getJSONObject("views").getJSONObject(isBack?"back":"side-right");float mx=isBack?190:158,my=isBack?260:270,gs=.92f;JSONArray heel=view.getJSONArray("heelButton"),tail=view.getJSONArray("tailButton");float hx=mx+(heel.getFloat(0)-120)*gs,hy=my+(heel.getFloat(1)-240)*gs,tx=mx+(tail.getFloat(0)-120)*gs,ty=my+(tail.getFloat(1)-240)*gs;
  if(isBack)image(body,0,0,420,512);
  shape(isBack?backGuitar:sideGuitar,mx-120*gs,my-240*gs,240*gs,340*gs);stroke(77,51,26);strokeWeight(9);noFill();beginShape();vertex(hx,hy);bezierVertex(164,151,180,124,193,129);endShape();
  if(!isBack)image(body,0,0,420,512);
  stroke(68,43,24);strokeWeight(8);noFill();beginShape();vertex(isBack?153:193,isBack?276:129);bezierVertex(isBack?153:232,isBack?298:180,isBack?157:242,isBack?314:249,tx,ty);endShape();stroke(137,96,48);strokeWeight(1);beginShape();vertex(isBack?153:193,isBack?276:129);bezierVertex(isBack?153:232,isBack?298:180,isBack?157:242,isBack?314:249,tx,ty);endShape();noStroke();fill(98,71,37);ellipse(tx,ty,4,4);
  popMatrix();popStyle();
 }
enum MotionState { IDLE, START_WALK, WALK, STOP_WALK, TURN, INSPECT }
class Player {
 MotionState state=MotionState.IDLE, beforeInspect=MotionState.IDLE;
 float phase=0,elapsed=0,originX,originY,footWorld;int support=1,frame=0,transition=0;
 JSONObject pose;PImage body;float rootX=ANCHOR;float duration=.42f;boolean backView=false;
 void reset(float x){rootX=x;facing=1;state=MotionState.IDLE;phase=elapsed=0;support=1;body=idle;pose=idlePose();footWorld=rootX+(pin(1,0)-200)*.25f;updateOrigin();}
 JSONObject idlePose(){JSONObject q=new JSONObject();q.setJSONArray("feet",animation.getJSONArray("idleFeet"));return q;}
 float pin(int foot,int axis){return pose.getJSONArray("feet").getJSONArray(foot).getFloat(axis);}
 void updateOrigin(){
  originX=rootX-facing*50;footWorld=originX+facing*.25f*pin(support,0);
  originY=ground(footWorld)-.25f*pin(support,1);
  traveler=rootX;camera=constrain(rootX-ANCHOR,0,WORLD-width);
 }
 void idleAtRoot(){body=idle;pose=idlePose();support=1;footWorld=rootX+facing*.25f*(pin(1,0)-200);updateOrigin();}
 void chooseCycle(){frame=((int)(phase*8))%8;pose=frameData.getJSONObject(frame);body=frames[frame];}
 void land(int foot,float offset){footWorld=originX+facing*.25f*pin(foot,0);support=foot;steps.land(offset);}
 void start(int direction){elapsed=0;if(direction!=facing){state=MotionState.TURN;backView=false;return;}state=MotionState.START_WALK;transition=0;support=1;duration=durationFor(0);}
 void beginCycle(){state=MotionState.WALK;phase=0;chooseCycle();support=0;footWorld=rootX+facing*.25f*(pin(0,0)-200);updateOrigin();}
 void beginStop(){state=MotionState.STOP_WALK;transition=support==0?1:2;duration=durationFor(transition);elapsed=0;}
 float durationFor(int t){JSONArray rows=animation.getJSONObject("transitions").getJSONArray(new String[]{"start","stop-r","stop-l"}[t]);int foot=t==1?0:1;return max(.28f,2*abs(rows.getJSONObject(0).getJSONArray("feet").getJSONArray(foot).getFloat(0)-rows.getJSONObject(rows.size()-1).getJSONArray("feet").getJSONArray(foot).getFloat(0))*.25f/SPEED);}
 void transitionPose(){JSONArray rows=animation.getJSONObject("transitions").getJSONArray(new String[]{"start","stop-r","stop-l"}[transition]);int k=min(rows.size()-1,(int)(elapsed/duration*rows.size()));pose=rows.getJSONObject(k);body=transitions[transition][k];updateOrigin();}
 void inspect(){if(state!=MotionState.INSPECT){beforeInspect=state;state=MotionState.INSPECT;}}
 void resume(){if(state==MotionState.INSPECT)state=beforeInspect;}
 void advance(float dt,int input){
  if(state==MotionState.INSPECT)return;
  if(state==MotionState.IDLE){if(input==0)return;start(input);}
  float left=dt,used=0;
  while(left>0.000001f){
   if(state==MotionState.TURN){
    float part=min(left,.24f-elapsed);elapsed+=part;left-=part;used+=part;
    backView=elapsed>=.06f&&elapsed<.18f;
    if(elapsed>=.24f-.00001f){facing=-facing;backView=false;idleAtRoot();state=MotionState.IDLE;elapsed=0;if(input!=0)start(input);else break;}
   }else if(state==MotionState.START_WALK||state==MotionState.STOP_WALK){
    boolean starting=state==MotionState.START_WALK;float part=min(left,duration-elapsed);float u0=elapsed/duration;elapsed+=part;float u1=elapsed/duration;
    float distance=SPEED*duration*(starting?(u1*u1-u0*u0)/2:(u1-u0)-(u1*u1-u0*u0)/2);
    rootX+=facing*distance;used+=part;left-=part;transitionPose();
    if(elapsed>=duration-.00001f){
     if(starting){land(0,used);state=MotionState.WALK;phase=0;chooseCycle();updateOrigin();if(input!=facing)beginStop();}
     else{land(1-support,used);state=MotionState.IDLE;idleAtRoot();if(input!=0)start(input);else break;}
    }
   }else if(state==MotionState.WALK){
    float period=.78f*(110/SPEED),boundary=phase<.5f?.5f:1;float part=min(left,(boundary-phase)*period);rootX+=facing*SPEED*part;phase+=part/period;used+=part;left-=part;
    if(phase>=boundary-.00001f){
     chooseCycle();updateOrigin();land(boundary==1?0:1,used);phase=boundary==1?0:.5f;chooseCycle();updateOrigin();
     if(input!=facing)beginStop();
    }else{chooseCycle();updateOrigin();}
   }else break;
  }
 }
 float contactError(){return abs(originY+.25f*pin(support,1)-ground(footWorld));}
 void draw(){if(backView)drawActor(back,rootX-50,ground(rootX)-120,.25f,1,true);else drawActor(body,originX,originY,.25f,facing,false);}
}
 class Voice{float[] samples;double cursor=0,pitch,gain;long start;}
 class Footsteps{
  volatile float footstepGain=.26f;volatile boolean muted=false;double factor=1;float[][] samples=new float[4][];Random random=new Random(51);ArrayList<Voice> voices=new ArrayList<>();volatile double peakRendered=0;volatile long audibleSamples=0;long frameStart=0,clock=0,serial=0;int last=-1;
  Footsteps(){for(int i=0;i<4;i++)samples[i]=soundscape.readMono(assets+"/footsteps/soft-stone-"+i+".wav");}
  synchronized void clear(){voices.clear();}
  synchronized void beginVisualFrame(){frameStart=clock;}
  synchronized void land(float offset){
   check(active<0&&!actor.state.equals("idle"),"Footstep emitted during idle/inspection");int sample;do{sample=random.nextInt(4);}while(sample==last);last=sample;
   Voice v=new Voice();v.samples=samples[sample];v.pitch=Math.pow(2,(random.nextDouble()*2-1)*.012/Math.log(2));v.gain=Math.pow(10,(random.nextDouble()*1.6-.8)/20);v.start=frameStart+Math.round(offset*48000);voices.add(v);serial++;
  }
  synchronized byte[] render(int count){byte[] result=new byte[count*4];double near=soundscape.footstepMusician().gainAt(soundscape.listenerX)/soundscape.footstepMusician().peak,target=1-.70*Math.pow(near,4),alpha=1-Math.exp(-1/(48000*.25));
   for(int i=0;i<count;i++,clock++){
    factor+=(target-factor)*alpha;double value=0;
    for(Iterator<Voice> it=voices.iterator();it.hasNext();){Voice v=it.next();if(clock<v.start)continue;int at=(int)v.cursor;if(at+1>=v.samples.length){it.remove();continue;}double t=v.cursor-at;value+=(v.samples[at]*(1-t)+v.samples[at+1]*t)*v.gain;v.cursor+=v.pitch;}
    int q=(int)Math.round((soundscape.inspecting||muted?0:value*footstepGain*factor)*32767/Math.sqrt(2));q=constrain(q,-32767,32767);if(q!=0){audibleSamples++;peakRendered=Math.max(peakRendered,Math.abs(q)/32768.0);}result[i*4]=(byte)q;result[i*4+1]=(byte)(q>>8);result[i*4+2]=(byte)q;result[i*4+3]=(byte)(q>>8);
   }return result;
  }
 }
