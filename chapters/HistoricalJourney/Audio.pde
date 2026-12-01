Soundscape soundscape;
boolean audioHardwareEnabled(){return true;}
class Emitter{
  String id,label,file;double x,y,near,radius,peak,panDistance,gain=0,pan=0,filtered=0;float[] samples;
  double gainAt(double listener){
    double t=Math.max(0,Math.min(1,(Math.abs(x-listener)-near)/(radius-near)));
    return peak*(1-t*t*(3-2*t));
  }
  double panAt(double listener){return Math.max(-0.85,Math.min(0.85,(x-listener)/panDistance));}
}
class Soundscape implements AutoCloseable{
  final int rate;final int blockFrames=256;final int loopFrames;
  final Emitter[] emitters;final float[] air;float[] setar;Emitter[] persianSources;
  volatile double persiaMix=0,persiaListener=ANCHOR,germanyMix=0,germanyListener=ANCHOR;
  final float[] ditters;
  final Emitter germanSalon;
  final FortepianoSound fortepiano;
  double germanCross=0;
  final double gainAlpha,panAlpha,duckDownAlpha,duckUpAlpha,duckTarget,airGain;
  volatile double chapterTarget=1;
  double chapterGain=1;
  volatile double listenerX=ANCHOR,masterTarget;volatile boolean inspecting=false,muted=false;
  volatile boolean running=false,closed=false,deviceOpened=false,muteHeld=false;
  volatile String error=null;volatile long frames=0;
  volatile int listenPreview=-1;
  final float[][] teachingPlucks;
  float[] currentPluck;
  int pluckFrame;
  double persianFiltered=0, previewFilter=0;
  double crossMix=0,duck=1,master=0,memoryGain=0,memoryFilter=0;volatile boolean heardSanctuary=false;long clipped=0;
  javax.sound.sampled.SourceDataLine line;Thread worker;
  Soundscape(boolean hardware){
    JSONObject cfg=loadJSONObject("audio-scene.json");rate=cfg.getInt("sampleRate");
    masterTarget=cfg.getFloat("masterGain");airGain=cfg.getFloat("ambienceGain");
    gainAlpha=1-Math.exp(-1/(rate*cfg.getFloat("gainSmoothingSeconds")));
    panAlpha=1-Math.exp(-1/(rate*cfg.getFloat("panSmoothingSeconds")));
    duckTarget=cfg.getFloat("inspectionDuck");
    duckDownAlpha=1-Math.exp(-1/(rate*cfg.getFloat("duckAttackSeconds")));
    duckUpAlpha=1-Math.exp(-1/(rate*cfg.getFloat("duckReleaseSeconds")));
    air=readMono(cfg.getString("ambienceFile"));loopFrames=air.length;
    JSONArray rows=cfg.getJSONArray("sources");emitters=new Emitter[rows.size()];
    for(int i=0;i<rows.size();i++){
      JSONObject row=rows.getJSONObject(i);Emitter e=new Emitter();
      e.id=row.getString("id");e.label=row.getString("label");e.file=row.getString("file");
      ArtLayer layer=sections[row.getInt("section")];
      e.x=layer.x+row.getFloat("localX")*layer.w;e.y=layer.y+row.getFloat("localY")*layer.h;
      e.near=row.getFloat("near");e.radius=row.getFloat("radius");e.peak=row.getFloat("gain");e.panDistance=row.getFloat("panDistance");
      e.samples=readMono(e.file);
      if(e.samples.length!=loopFrames)throw new RuntimeException("Audio phrase lengths must match: "+e.file);
      emitters[i]=e;
    }
    setar=readMono("persia/setar.wav");persianSources=new Emitter[2];
    for(int i=0;i<2;i++){Emitter e=new Emitter();ArtLayer l=worlds[1].sections[i];e.x=l.x+(i==0?.36:.50)*l.w;e.near=i==0?70:140;e.radius=i==0?1100:1450;e.peak=i==0?.16:.70;e.panDistance=720;persianSources[i]=e;}
    ditters=readMono("germany/ditters-49s.wav");
    germanSalon=new Emitter();
    ArtLayer salon=worlds[2].sections[1];
    germanSalon.x=salon.x+loadJSONObject("learning.json").getJSONObject("augsburg-salon")
      .getJSONArray("performer").getFloat(0)*salon.w;
    germanSalon.near=145;germanSalon.radius=1670;germanSalon.peak=.69;germanSalon.panDistance=790;
    fortepiano=new FortepianoSound(rate);
    teachingPlucks=new float[][]{excerptPluck(emitters[0].samples),makeTeachingPluck()};
    if(hardware)startDevice();
  }
  void placeChapterListener(int world,double x) {
    if(world==1)persiaListener=x;
    if(world==2)germanyListener=x;
  }
  synchronized void strikeFortepiano(int note,boolean strong) {
    if(!muted)fortepiano.strike(note,strong);
  }

  void previewListening(int world,boolean close) { listenPreview=world*2+(close?0:1); }
  void stopListeningPreview() { listenPreview=-1; }
  synchronized void pluck(int world) {
    if(muted || world<0 || world>=teachingPlucks.length) return;
    if(currentPluck!=null && pluckFrame<rate*.13) return;
    currentPluck=teachingPlucks[world];
    pluckFrame=0;
  }

  synchronized void introPluck() {
    if(muted)return;
    currentPluck=teachingPlucks[1];
    pluckFrame=0;
  }

  synchronized void endingEcho(int index) {
    if(muted)return;
    if(index==2)fortepiano.strike(7,false);
    else {
      currentPluck=teachingPlucks[index];
      pluckFrame=0;
    }
  }

  float[] excerptPluck(float[] existing) {
    int start=0, limit=min(existing.length-29000,rate*5);
    while(start<limit && abs(existing[start])<.017f) start++;
    start=max(0,start-192);
    float[] output=new float[24000];
    for(int i=0;i<output.length;i++) {
      float envelope=min(1,i/120f)*pow(1-i/(float)output.length,1.8f);
      output[i]=existing[start+i]*envelope*.36f;
    }
    return output;
  }

  float[] makeTeachingPluck() {
    float[] output=new float[24000], line=new float[134];
    java.util.Random noiseSource=new java.util.Random(438);
    for(int i=0;i<line.length;i++) line[i]=(noiseSource.nextFloat()*2-1)*.47f;
    for(int i=0;i<output.length;i++) {
      int p=i%line.length, q=(p+1)%line.length;
      float value=line[p];
      line[p]=(line[p]+line[q])*.495f;
      output[i]=value*min(1,i/80f)*pow(1-i/(float)output.length,1.9f)*.26f;
    }
    return output;
  }

  float[] readMono(String path){
    try(javax.sound.sampled.AudioInputStream in=javax.sound.sampled.AudioSystem.getAudioInputStream(new java.io.File(dataPath(path)))){
      javax.sound.sampled.AudioFormat f=in.getFormat();
      if(f.getChannels()!=1 || f.getSampleSizeInBits()!=16 || f.getSampleRate()!=rate || f.isBigEndian() || !f.getEncoding().equals(javax.sound.sampled.AudioFormat.Encoding.PCM_SIGNED))throw new RuntimeException("Expected mono 16-bit little-endian PCM at "+rate+": "+path);
      byte[] bytes=in.readAllBytes();float[] result=new float[bytes.length/2];
      for(int i=0;i<result.length;i++)result[i]=(short)((bytes[2*i]&255)|(bytes[2*i+1]<<8))/32768.0f;
      return result;
    }catch(Exception ex){throw new RuntimeException("Cannot load required audio "+path,ex);}
  }
  Emitter footstepMusician(){return worldIndex==2?germanSalon:worldIndex==1?persianSources[1]:emitters[1];}
  void setListener(double x,boolean inspection){listenerX=x;inspecting=inspection;if(emitters.length>1 && Math.abs(x-emitters[1].x)<600)heardSanctuary=true;}
  public boolean handleKey(char k,boolean down){
    if(k=='m'||k=='M'){if(down&&!muteHeld)muted=!muted;muteHeld=down;return true;}
    if(k=='+'||k=='='){if(down)masterTarget=Math.min(1,masterTarget+0.1);return true;}
    if(k=='-'){if(down)masterTarget=Math.max(0,masterTarget-0.1);return true;}
    return false;
  }
  double renderGermanRecording(double gain,double pan,double filter) {
    int overlap=15360,period=ditters.length-overlap;
    int index=(int)(frames%period);
    double value=ditters[index];
    if(index<overlap) {
      double t=index/(double)overlap;
      value=ditters[period+index]*Math.cos(t*Math.PI/2)+value*Math.sin(t*Math.PI/2);
    }
    germanSalon.filtered+=(value-germanSalon.filtered)*filter;
    germanSalon.gain+=(gain-germanSalon.gain)*gainAlpha;
    germanSalon.pan+=(pan-germanSalon.pan)*panAlpha;
    return germanSalon.filtered*germanSalon.gain;
  }

  void writeSample(byte[] output,int sample,double leftValue,double rightValue) {
    if(Math.abs(leftValue)>.98 || Math.abs(rightValue)>.98)clipped++;
    int left=(int)Math.round(Math.max(-.98,Math.min(.98,leftValue))*32767);
    int right=(int)Math.round(Math.max(-.98,Math.min(.98,rightValue))*32767);
    int at=sample*4;
    output[at]=(byte)left;output[at+1]=(byte)(left>>8);
    output[at+2]=(byte)right;output[at+3]=(byte)(right>>8);
  }

  class MixBlock {
    final double[] targetGain=new double[emitters.length],targetPan=new double[emitters.length],
      filterAlpha=new double[emitters.length],pg=new double[2],pp=new double[2];
    double desiredMaster,desiredDuck,desiredChapter,germanGain,germanPan,germanFilter,germanTarget,mix,desiredMemory,masterAlpha,targetFilter,persianFilterAlpha;
  }
  double mixLeft,mixRight;

  MixBlock prepareMix() {
    MixBlock b=new MixBlock();
    int preview=listenPreview;
    double position=listenerX,persianPosition=persiaListener,germanPosition=germanyListener;
    if(preview>=0 && preview<2) position=emitters[1].x+(preview==0?0:990);
    if(preview==2 || preview==3) persianPosition=persianSources[1].x+(preview==2?0:830);
    if(preview>=4) germanPosition=germanSalon.x+(preview==4?0:880);
    boolean inspection=inspecting && preview<0;b.desiredMaster=muted?0:masterTarget;
    for(int i=0;i<emitters.length;i++){b.targetGain[i]=emitters[i].gainAt(position);b.targetPan[i]=emitters[i].panAt(position);double distance=Math.min(1,Math.abs(emitters[i].x-position)/emitters[i].radius);b.filterAlpha[i]=1-Math.exp(-2*Math.PI*(7000-5700*distance)/rate);}
    b.desiredChapter=chapterTarget;
    b.desiredDuck=inspection?duckTarget:1;
    for(int i=0;i<2;i++){b.pg[i]=persianSources[i].gainAt(persianPosition);b.pp[i]=persianSources[i].panAt(persianPosition);}
    double threshold=Math.max(0,Math.min(1,(persianPosition-4235)/350));
    b.pg[1]+=.06*threshold*threshold*(3-2*threshold);
    b.germanGain=.065+germanSalon.gainAt(germanPosition);
    b.germanPan=germanSalon.panAt(germanPosition)*Math.min(1,b.germanGain/.2);
    double separation=Math.min(1,Math.abs(germanPosition-germanSalon.x)/germanSalon.radius);
    b.germanFilter=1-Math.exp(-2*Math.PI*(7200-5500*separation)/rate);
    b.germanTarget=Math.max(0,Math.min(1,germanyMix));
    b.mix=Math.max(0,Math.min(1,persiaMix));
    double memoryT=Math.max(0,Math.min(1,(position-3100)/1100));memoryT=memoryT*memoryT*(3-2*memoryT);
    b.desiredMemory=heardSanctuary?0.075*memoryT:0;
    b.masterAlpha=1-Math.exp(-1/(rate*0.35));
    b.targetFilter=preview==2 || preview==3?1:0;
    double filterHz=preview==3?1550:7400;
    b.persianFilterAlpha=1-Math.exp(-2*Math.PI*filterHz/rate);
    return b;
  }

  void mixEarlierChapters(MixBlock b) {
      int index=(int)(frames%loopFrames);
      double l=air[index]*airGain,r=air[(index+127)%loopFrames]*airGain;
      for(int i=0;i<emitters.length;i++){
        Emitter e=emitters[i];e.gain+=(b.targetGain[i]-e.gain)*gainAlpha;e.pan+=(b.targetPan[i]-e.pan)*panAlpha;
        e.filtered+=(e.samples[index]-e.filtered)*b.filterAlpha[i];
        double value=e.filtered*e.gain*duck;
        l+=value*Math.sqrt((1-e.pan)*0.5);r+=value*Math.sqrt((1+e.pan)*0.5);
      }
      memoryGain+=(b.desiredMemory-memoryGain)*gainAlpha;
      float[] hymn=emitters[1].samples;
      double echo=(hymn[(index+loopFrames-6240)%loopFrames]+hymn[(index+loopFrames-10560)%loopFrames])*0.5;
      memoryFilter+=(echo-memoryFilter)*(1-Math.exp(-2*Math.PI*950/rate));
      l+=memoryFilter*memoryGain*duck;r+=memoryFilter*memoryGain*duck;
      crossMix+=(b.mix-crossMix)*gainAlpha;double greekWeight=Math.cos(crossMix*Math.PI/2),persiaWeight=Math.sin(crossMix*Math.PI/2);
      l*=master*greekWeight;r*=master*greekWeight;
      int overlap=12000,period=setar.length-overlap,si=(int)(frames%period);double voice=setar[si];
      if(si<overlap){double t=si/(double)overlap;voice=setar[period+si]*Math.cos(t*Math.PI/2)+setar[si]*Math.sin(t*Math.PI/2);}
      persianFiltered+=(voice-persianFiltered)*b.persianFilterAlpha;
      previewFilter+=(b.targetFilter-previewFilter)*gainAlpha;
      voice+=(persianFiltered-voice)*previewFilter;
      double pl=0,pr=0;for(int i=0;i<2;i++){Emitter e=persianSources[i];e.gain+=(b.pg[i]-e.gain)*gainAlpha;e.pan+=(b.pp[i]-e.pan)*panAlpha;double value=voice*e.gain*duck;pl+=value*Math.sqrt((1-e.pan)*.5);pr+=value*Math.sqrt((1+e.pan)*.5);}
      l+=pl*master*persiaWeight;r+=pr*master*persiaWeight;
    mixLeft=l;mixRight=r;
  }

  void mixAugsburgAndNotes(MixBlock b) {
    double l=mixLeft,r=mixRight;
      germanCross+=(b.germanTarget-germanCross)*gainAlpha;
      double olderWeight=Math.cos(germanCross*Math.PI/2);
      double germanWeight=Math.sin(germanCross*Math.PI/2);
      l*=olderWeight;r*=olderWeight;
      double salon=renderGermanRecording(b.germanGain,b.germanPan,b.germanFilter)*duck*master*germanWeight;
      l+=salon*Math.sqrt((1-germanSalon.pan)*.5);r+=salon*Math.sqrt((1+germanSalon.pan)*.5);
      chapterGain+=(b.desiredChapter-chapterGain)*gainAlpha;
      l*=chapterGain;r*=chapterGain;
      double educationalNote=fortepiano.render()*master;
      l+=educationalNote;r+=educationalNote;
      if(currentPluck!=null) {
        double sampleVoice=currentPluck[pluckFrame++]*master*.8;
        l+=sampleVoice;r+=sampleVoice;
        if(pluckFrame>=currentPluck.length) currentPluck=null;
      }
    mixLeft=l;mixRight=r;
  }

  synchronized void render(byte[] output,int count){
    if(output.length<count*4)throw new IllegalArgumentException("Stereo output buffer too short");
    if(closed){java.util.Arrays.fill(output,(byte)0);return;}
    MixBlock b=prepareMix();
    for(int sample=0;sample<count;sample++){
      master+=(b.desiredMaster-master)*b.masterAlpha;
      duck+=(b.desiredDuck-duck)*(b.desiredDuck<duck?duckDownAlpha:duckUpAlpha);
      mixEarlierChapters(b);
      mixAugsburgAndNotes(b);
      writeSample(output,sample,mixLeft,mixRight);
      frames++;
    }
    if(steps!=null){
      byte[] sfx=steps.render(count);
      for(int i=0;i<count*2;i++){
        int at=i*2;int music=(short)((output[at]&255)|(output[at+1]<<8));int shoe=(short)((sfx[at]&255)|(sfx[at+1]<<8));
        int mixed=Math.max(-32767,Math.min(32767,music+shoe));output[at]=(byte)mixed;output[at+1]=(byte)(mixed>>8);
      }
    }
  }
  void startDevice(){
    try{
      javax.sound.sampled.AudioFormat format=new javax.sound.sampled.AudioFormat(rate,16,2,true,false);
      line=javax.sound.sampled.AudioSystem.getSourceDataLine(format);AudioDevice.openOutput(line,format,2048*4);line.start();
      deviceOpened=true;running=true;
      worker=new Thread(new Runnable(){public void run(){
        byte[] block=new byte[blockFrames*4];
        try{while(running){render(block,blockFrames);int written=0;while(running && written<block.length)written+=line.write(block,written,block.length-written);}}
        catch(Exception ex){if(running)error="Playback stopped: "+ex.getClass().getSimpleName();}
        finally{running=false;}
      }},"Delphi-audio");worker.setDaemon(true);worker.setPriority(Thread.NORM_PRIORITY+1);worker.start();
    }catch(Exception ex){error="Audio output unavailable: "+ex.getClass().getSimpleName();if(line!=null)line.close();line=null;}
  }
  void drawStatus(){
    if(error==null && !muted)return;
    pushStyle();noStroke();fill(26,22,29,225);rect(15,13,450,27,3);fill(241,213,165);textSize(12);textAlign(LEFT);
    text(error!=null?error+" (visuals remain usable)":"Audio muted — M to restore",25,32);popStyle();
  }
  public void close(){
    if(closed)return;closed=true;running=false;
    if(line!=null){try{line.stop();line.flush();line.close();}catch(Exception ignored){}}
    if(worker!=null && worker!=Thread.currentThread())try{worker.join(1500);}catch(InterruptedException ex){Thread.currentThread().interrupt();}
  }
}
void dispose(){if(soundscape!=null)soundscape.close();super.dispose();}

boolean portalMusicAvailable(int world){return world>=0 && world<3;}
void setPortalMusicBlend(int sourceWorld,int destinationWorld,float amount){
 if(!portalMusicAvailable(sourceWorld)||!portalMusicAvailable(destinationWorld))return;
 float t=constrain(amount,0,1);
 soundscape.persiaMix=lerp(sourceWorld==0?0:1,destinationWorld==0?0:1,t);
 soundscape.germanyMix=lerp(sourceWorld==2?1:0,destinationWorld==2?1:0,t);
}
