final String PIANO_KEYS="awsedftgyhujk";
final String[] pianoNotes={"C4","C♯4","D4","D♯4","E4","F4","F♯4","G4","G♯4","A4","A♯4","B4","C5"};
final int[] pianoWhites={0,2,4,5,7,9,11,12};
final int[] pianoBlacks={1,3,6,8,10};
final int[] pianoBoundaries={1,2,4,5,6};
final int PIANO_X=626,PIANO_Y=313,WHITE_W=53,WHITE_H=110,BLACK_W=32,BLACK_H=63;
final int[] pianoStruck=new int[13];
final boolean[] pianoDown=new boolean[13];
boolean strongTouch=false;
int lastPianoNote=-1,hammerStarted=-10000;

boolean pianoIsOpen() {
  return active>=0 && discoveries[active].id.equals("stein-workshop");
}

void resetPianoPanel() {
  Arrays.fill(pianoStruck,-10000);
  Arrays.fill(pianoDown,false);
  strongTouch=false;
  lastPianoNote=-1;
  hammerStarted=-10000;
}

int pianoTime(){return millis();}

void strikePiano(int note) {
  if(!pianoIsOpen() || note<0 || note>=pianoNotes.length)return;
  lastPianoNote=note;
  pianoStruck[note]=hammerStarted=pianoTime();
  soundscape.strikeFortepiano(note,strongTouch);
}

boolean handlePianoPress(char k) {
  if(!pianoIsOpen())return false;
  int n=PIANO_KEYS.indexOf(Character.toLowerCase(k));
  if(n>=0) {
    if(!pianoDown[n])strikePiano(n);
    pianoDown[n]=true;
    return true;
  }
  if(k=='1'||k=='2') {
    strongTouch=k=='2';
    return true;
  }
  return false;
}

void releasePianoKey(char k) {
  int n=PIANO_KEYS.indexOf(Character.toLowerCase(k));
  if(n>=0)pianoDown[n]=false;
}

int pianoHit(float x,float y) {
  if(y<PIANO_Y || x<PIANO_X || x>=PIANO_X+8*WHITE_W || y>=PIANO_Y+WHITE_H)return -1;
  if(y<PIANO_Y+BLACK_H) {
    for(int i=0;i<pianoBlacks.length;i++) {
      float center=PIANO_X+pianoBoundaries[i]*WHITE_W;
      if(abs(x-center)<BLACK_W/2f)return pianoBlacks[i];
    }
  }
  return pianoWhites[(int)((x-PIANO_X)/WHITE_W)];
}

boolean clickPiano(float x,float y) {
  if(y>=145 && y<=176 && x>=PIANO_X && x<PIANO_X+216) {
    strongTouch=x>=PIANO_X+108;
    return true;
  }
  int note=pianoHit(x,y);
  if(note<0)return false;
  strikePiano(note);
  return true;
}

void drawFortepianoLesson(int gold,int textInk,int mutedInk) {
  int panelX=LEARN_X+20;
  lessonText("Play one chromatic octave",panelX,131,432,19,12,textInk);
  pianoTouchButton(PIANO_X, false, gold);
  pianoTouchButton(PIANO_X+108, true, gold);
  lessonText(strongTouch?"Louder, brighter attack":"Quieter, gentler attack",PIANO_X+230,152,200,28,11,mutedInk);
  drawHammerCutaway(PIANO_X,189,gold,mutedInk,lastPianoNote,hammerStarted,strongTouch,true);
  for(int i=0;i<pianoWhites.length;i++)drawPianoKey(pianoWhites[i],PIANO_X+i*WHITE_W-0.5f,false,gold);
  for(int i=0;i<pianoBlacks.length;i++)drawPianoKey(pianoBlacks[i],PIANO_X+pianoBoundaries[i]*WHITE_W-BLACK_W/2f,true,gold);
  lessonText("Stein's key-mounted hammer · simplified cutaway",panelX,434,432,18,11,gold);
  lessonText("Educational sound, modern pitch reference (A4 = 440 Hz).",panelX,453,432,18,10,mutedInk);
  lessonText("Mozart praised Stein's instruments in Augsburg (1777).",panelX,471,432,17,10,mutedInk);
  lessonText("Esc / × to close  ·  A–K play notes, including E",panelX,489,432,18,11,gold);
}

void pianoTouchButton(float x,boolean strong,int gold) {
  colRect(x,145,103,31,strongTouch==strong?gold:color(62,48,47),3);
  fill(strongTouch==strong?color(28,21,25):gold);
  textAlign(CENTER,CENTER);textSize(12);
  text(strong?"2  Strong":"1  Soft",x+51.5f,160);
}

void colRect(float x,float y,float w,float h,int ink,float radius) {
  noStroke();fill(ink);rect(x,y,w,h,radius);
}

void drawPianoKey(int n,float x,boolean black,int gold) {
  boolean depressed=pianoDown[n] || pianoTime()-pianoStruck[n]<190;
  float y=PIANO_Y+(depressed?4:0);
  int w=black?BLACK_W:WHITE_W,h=black?BLACK_H:WHITE_H;
  colRect(x,y,w-1,h-1,depressed?gold:black?color(44,38,47):color(231,212,174),3);
  fill(black&&!depressed?color(249,226,177):color(41,29,30));
  textAlign(CENTER,CENTER);textSize(black?10:12);
  text(pianoNotes[n],x+w/2,y+h-(black?24:32));
  textSize(black?10:11);
  text(Character.toUpperCase(PIANO_KEYS.charAt(n)),x+w/2,y+h-12);
}

void drawHammerCutaway(float x,float y,int gold,int mutedInk,int note,int started,boolean strong,boolean labels) {
  colRect(x,y,424,106,color(32,27,36),4);
  float elapsed=max(0,pianoTime()-started);
  float rise=elapsed<100?elapsed/100:constrain(1-(elapsed-100)/205,0,1);
  float vibration=elapsed>94&&elapsed<620?sin((elapsed-94)*.12f)*exp(-(elapsed-94)/180)*(strong?4.8f:2.8f):0;
  float lift=rise*5;
  stroke(160,119,78);strokeWeight(7);
  line(x+53,y+78+lift,x+270,y+69-lift);
  stroke(202,162,104);strokeWeight(3);
  line(x+63,y+76+lift,x+263,y+68-lift);
  float pivotX=x+194,pivotY=y+61-lift;
  stroke(170,132,94);strokeWeight(4);line(pivotX,pivotY+9,pivotX,pivotY);
  float angle=lerp(-.11f,-.65f,rise);
  float headX=pivotX+77*cos(angle),headY=pivotY+77*sin(angle);
  stroke(204,159,103);strokeWeight(6);line(pivotX-15,pivotY+8,headX,headY);
  noStroke();fill(231,183,121);ellipse(headX,headY,17,12);
  fill(61,42,40);ellipse(pivotX,pivotY,7,7);
  stroke(gold);strokeWeight(1.4f);noFill();
  beginShape();
  for(int i=0;i<=42;i++) {
    float u=i/42f;
    vertex(x+120+u*259,y+7+sin(u*PI*4)*sin(u*PI)*vibration);
  }
  endShape();
  if (labels) {
    lessonText("string",x+330,y+15,84,18,10,mutedInk);
    lessonText("key lever",x+48,y+85,100,14,10,mutedInk);
    lessonText("hammer",x+306,y+54,96,18,10,mutedInk);
    if(note>=0)lessonText(pianoNotes[note],x+16,y+19,68,25,15,gold);
  }
}

class FortepianoSound {
  final float[][][] bank=new float[2][13][];
  final ArrayList<PianoVoice> voices=new ArrayList<PianoVoice>();

  FortepianoSound(int rate) {
    for(int touch=0;touch<2;touch++)for(int n=0;n<13;n++) {
      boolean strong=touch==1;
      float[] sample=new float[rate*3/2];
      double hz=440*Math.pow(2,(n+60-69)/12.0);
      for(int i=0;i<sample.length;i++) {
        double t=i/(double)rate,w=2*Math.PI*hz*t;
        double attack=(1-Math.exp(-t/(strong?.0014:.004)));
        double envelope=attack*Math.exp(-t*(strong?3.7:4.4))*Math.min(1,(1.5-t)*18);
        double overtones=.74*Math.sin(w)+.20*Math.sin(2*w)*Math.exp(-t*3)
          +(strong?.26:.09)*Math.sin(3*w)*Math.exp(-t*8)
          +(strong?.15:.045)*Math.sin(4*w)*Math.exp(-t*14);
        sample[i]=(float)((strong?.17:.079)*envelope*overtones);
      }
      bank[touch][n]=sample;
    }
  }

  void strike(int note,boolean strong) {
    if(voices.size()>=8)return;
    voices.add(new PianoVoice(bank[strong?1:0][note]));
  }

  double render() {
    double out=0;
    for(int i=voices.size()-1;i>=0;i--) {
      PianoVoice voice=voices.get(i);
      out+=voice.samples[voice.index++];
      if(voice.index==voice.samples.length)voices.remove(i);
    }
    return .33*Math.tanh(out/.33);
  }
}

class PianoVoice {
  final float[] samples;
  int index=0;
  PianoVoice(float[] source){samples=source;}
}
