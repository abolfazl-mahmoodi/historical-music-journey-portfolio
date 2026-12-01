class IntroArt {
  final int gold=color(217,180,123), pale=color(247,228,194), quiet=color(169,151,157), ink=color(20,16,25);
  final PFont titleFont=createFont("Serif",42,true), storyFont=createFont("Serif",23,true);
  final PFont labelFont=createFont("Monospaced",12,true);
  final PImage paper=paperLayer();
  final PImage[] memories={
    loadImage("intro/concert.png"),loadImage("intro/gift.png"),loadImage("intro/night.png")
  };
  final int nextX=872,nextY=554,nextW=174,nextH=38;
  final int conversationLift=173;

  PImage paperLayer(){
    PImage plate=createImage(width,height,RGB);
    Random grain=new Random(88);
    plate.loadPixels();
    for(int y=0;y<height;y++)for(int x=0;x<width;x++){
      float dx=(x-605)/590f,dy=(y-324)/340f;
      float light=max(0,1-dx*dx-dy*dy);
      int speck=grain.nextInt(5)-2;
      plate.pixels[y*width+x]=color(9+light*17+speck,7+light*12+speck,13+light*20+speck);
    }
    plate.updatePixels();
    return plate;
  }

  void stage(IntroController c,boolean showActor){
    pushStyle();
    noTint();image(paper,0,0);
    float f=ground(traveler);
    if(c.stage==IntroStage.GREET){
      noStroke();
      for(int i=24;i>0;i--){
        fill(154,105,91,2.8f*max(0,1-c.beatTime/8));
        ellipse(309,f-94,i*8,i*6);
      }
    }
    strokeWeight(1);
    for(int i=-1;i<=1;i++){
      float x=847+i*27-camera*.19f;
      noFill();stroke(174,126,79,35+5*sin(c.time*1.25f+i));
      beginShape();
      for(int j=0;j<=45;j++){
        float u=j/45f;
        vertex(x+sin(u*PI)*sin(c.time*2.6f+u*TWO_PI+i)*7,157+u*288);
      }
      endShape();
    }
    noStroke();fill(12,9,14);
    beginShape();vertex(0,height);
    for(int x=0;x<=width;x+=4)vertex(x,ground(x+camera));
    vertex(width,height);endShape(CLOSE);
    strokeWeight(1);
    for(int i=0;i<95;i++){
      float wx=floor(camera/23)*23+(i-2)*23;
      float x=wx-camera, y=ground(wx);
      stroke(145,113,91,14+(i*31)%34);
      line(x,y,x+7+(i*13)%14,y+((i%3)-1)*.6f);
      stroke(107,80,99,15+(i*37)%25);
      line(x+5,y+4+(i*17)%29,x+14+(i*23)%16,y+4+(i*17)%29);
    }
    if(c.walkingStage()||c.stage==IntroStage.INSPECT){
      float x=c.featureX(), y=c.featureY();
      if(c.stage==IntroStage.PORTAL)passage(x,y,c.time);
      else resonance(x,y,c.time,c.inReach());
    }
    if(c.stage==IntroStage.ECHO||c.stage==IntroStage.REVEAL||c.stage==IntroStage.VISION||c.stage==IntroStage.WALK)
      drawEcho(c);
    if(showActor){pushMatrix();translate(-camera,0);drawTraveler();popMatrix();}
    popStyle();
  }

  void resonance(float x,float y,float t,boolean bright){
    noStroke();
    for(int i=9;i>0;i--){fill(209,150,80,(bright?4:2.6f));ellipse(x,y,i*10,i*11);}
    stroke(gold,bright?210:148);strokeWeight(1.25f);noFill();
    bezier(x-12,y-22,x-24,y-16,x-23,y+21,x-11,y+23);
    bezier(x+12,y-22,x+24,y-16,x+23,y+21,x+11,y+23);
    line(x-12,y-22,x+12,y-22);line(x-11,y+23,x+11,y+23);
    for(int i=-1;i<=1;i++){
      beginShape();
      for(int j=0;j<=22;j++){
        float u=j/22f;
        vertex(x+i*6+sin(u*PI)*sin(t*7+i+u*PI)*2.8f,y-21+u*42);
      }
      endShape();
    }
    noStroke();fill(pale,200);ellipse(x,y-22,3,3);ellipse(x,y+23,3,3);
  }

  void passage(float x,float y,float t){
    resonance(x,y,t,true);noFill();stroke(gold,155);strokeWeight(1.1f);
    ellipse(x,y,61,61);ellipse(x,y,71,71);
    for(int i=0;i<8;i++){
      float angle=i*TWO_PI/8+t*.15f;
      stroke(gold,100);line(x+cos(angle)*33,y+sin(angle)*33,x+cos(angle)*39,y+sin(angle)*39);
    }
  }

  void drawEcho(IntroController c){
    boolean choosing=c.stage==IntroStage.ECHO;
    float travelFade=c.stage==IntroStage.WALK?1-constrain(camera/265,0,1):1;
    float progress=c.stage==IntroStage.REVEAL?constrain(c.beatTime/.88f,0,1):1;
    if(choosing&&c.echoFocus==c.keyEcho)echoPath(c,.38f,87);
    if(c.echoRevealed)echoPath(c,progress,151*travelFade);
    for(int i=0;i<c.echoX.length;i++){
      boolean meaningful=i==c.keyEcho;
      if(!choosing&&(!meaningful||!c.echoRevealed))continue;
      boolean focused=choosing&&i==c.echoFocus;
      float x=c.echoX[i]-camera,y=c.echoY[i];
      float tremor=i==c.dullEcho?max(0,(c.dullUntil-c.time)/.6f):0;
      float alpha=choosing?(focused?(meaningful?220:139):(meaningful?154:87)):229*travelFade;
      noFill();stroke(gold,alpha);strokeWeight(1.25f);
      for(int lane=meaningful?-1:0;lane<=(meaningful?1:0);lane++){
        beginShape();
        for(int j=0;j<=24;j++){
          float u=j/24f;
          vertex(x+lane*4+sin(u*PI)*sin(c.time*5+i+u*TWO_PI)*(2+5*tremor),y-12+u*24);
        }
        endShape();
      }
      if(focused||tremor>0){
        stroke(gold,alpha*.58f);
        arc(x,y,35+19*tremor,35+19*tremor,-.94f,.94f);
        arc(x,y,35+19*tremor,35+19*tremor,PI-.94f,PI+.94f);
      }
    }
    if(c.stage==IntroStage.REVEAL||c.stage==IntroStage.VISION){
      resonance(c.featureX(),c.featureY(),c.time,progress>=1);
      if(c.stage==IntroStage.REVEAL&&progress>=1){
        float pulse=constrain((c.beatTime-.88f)/.37f,0,1);
        noFill();stroke(gold,150*(1-pulse));strokeWeight(1);
        ellipse(c.featureX(),c.featureY(),42+pulse*37,48+pulse*42);
      }
    }
  }

  void echoPath(IntroController c,float end,float alpha){
    float x=c.echoX[c.keyEcho]-camera,y=c.echoY[c.keyEcho];
    float toX=c.featureX(),toY=c.featureY();
    stroke(gold,alpha);strokeWeight(1.15f);noFill();
    beginShape();
    for(int j=0;j<=64;j++){
      float u=end*j/64f;
      vertex(bezierPoint(x,x+96,toX-48,toX,u)+sin(u*27-c.time*7)*sin(u*PI)*5,
        bezierPoint(y,y+7,toY-30,toY,u));
    }
    endShape();
  }

  void ui(IntroController c){
    pushStyle();
    switch(c.stage){
      case GREET:
        textFont(titleFont);fill(pale);textAlign(LEFT,BASELINE);text(c.words("title"),67,117);
        stroke(gold,95);line(68,134,342,134);
        dialogue(c,"greet",true);break;
      case NAME:
        panelBase(362,348,559,181);
        label(c.words("traveler"),388,377,gold);
        paragraph(c.words("namePrompt"),388,389,486,42);
        noStroke();fill(10,8,14);rect(388,430,487,37,3);
        stroke(gold,110);line(388,467,875,467);
        fill(pale);textAlign(LEFT,BASELINE);textFont(storyFont);textSize(20);
        if(textWidth(c.draft)>440)textSize(20*440/textWidth(c.draft));
        text(c.draft,401,455);
        if(c.beatTime%1<.54f){float cursor=402+textWidth(c.draft);stroke(pale);line(cursor,439,cursor,458);}
        label("Blank uses "+c.words("fallbackName"),390,498,quiet);
        button(752,475,123,36,"Enter · Confirm");
        break;
      case ACKNOWLEDGE:
        compact(c.words("traveler"),c.words("acknowledge"),null,-conversationLift);break;
      case INVITE:
        compact(c.words("traveler"),c.words("invite"),c.words("tellMe"),-conversationLift);break;
      case STORY:
        compact(c.words("traveler"),c.words("story"),null,-conversationLift);break;
      case CONCERT:
        showMemory(c,0,"concertTitle","concert");break;
      case GIFT:
        showMemory(c,1,"giftTitle","gift");break;
      case NIGHT:
        showMemory(c,2,"nightTitle","night");break;
      case HEAR:
        dialogue(c,"hear",true);break;
      case ECHO:
        label("Reveal the echo",393,241,gold);
        label("← / → or A / D to focus   ·   E / Enter to reveal",393,550,quiet);
        if(c.pointerFocus&&c.echoFocus==c.keyEcho)label("Click to reveal the echo",610,265,pale);
        if(c.time<c.dullUntil)label("A faint vibration. Try another echo.",393,520,gold);
        break;
      case VISION:
        if(!c.echoRevealed)break;
        panelBase(362,78,611,183);
        label(c.words("traveler"),387,106,gold);
        paragraph(c.words("vision"),387,119,561,95);
        button(798,211,155,37,"Enter / Space · Next");
        break;
      case WALK:
        guidance(c,"walk");walkCue();break;
      case EXPLORE:
        guidance(c,"explore");
        if(c.inReach())drawDiscoverySeal(null,c.sealX(),c.sealY(),c.featureX(),c.featureY(),
          c.sealX()+17,gold,ink,"Explore","Listen to the vibrating string");
        else walkCue();
        break;
      case INSPECT:
        panelBase(411,217,501,230);
        label("INSPECT",439,247,gold);
        paragraph(c.words("inspectTitle"),439,257,430,35);
        paragraph(c.words("inspect"),439,303,440,91);
        button(724,395,180,43,"E / Esc · Close");
        button(870,217,42,42,"×");
        break;
      case PORTAL:
        guidance(c,"ready");
        if(c.inReach())button(c.featureX()-116,c.featureY()-61,232,29,"E / click · Enter the passage");
        else walkCue();
        break;
      default: break;
    }
    popStyle();
  }

  void showMemory(IntroController c,int index,String title,String body){
    PImage plate=memories[index];
    float scale=min(1052f/plate.width,440f/plate.height);
    float w=plate.width*scale,h=plate.height*scale;
    noTint();
    image(plate,(width-w)/2,64+(440-h)/2,w,h);
    compact(c.words("traveler")+"  ·  "+c.words(title),c.words(body),null,0);
  }

  boolean hitCompactNext(float x,float y,boolean memory){
    int top=nextY-(memory?0:conversationLift);
    return x>=nextX&&x<=nextX+nextW&&y>=top&&y<=top+nextH;
  }

  void compact(String heading,String body,String choice,int offset){
    panelBase(28,518+offset,1044,104);
    label(heading,54,541+offset,gold);
    textFont(storyFont);textSize(20);textLeading(22);textAlign(LEFT,TOP);fill(pale);
    text(body,54,548+offset,796,68);
    if(choice!=null)label("Enter / Space",912,546+offset,quiet);
    button(nextX,nextY+offset,nextW,nextH,choice==null?"Enter / Space · Next":choice);
  }

  void guidance(IntroController c,String body){
    panelBase(66,91,588,100);
    label(c.words("traveler"),89,119,gold);
    paragraph(c.words(body),89,129,540,47);
  }
  void walkCue(){label("A / D or ← / → to walk",363,558,gold);}
  void dialogue(IntroController c,String body,boolean next){
    panelBase(362,364,559,165);
    label(c.words("traveler"),387,392,gold);
    paragraph(c.words(body),387,404,508,78);
    if(next)button(750,480,155,37,"Enter / Space · Next");
  }
  void panelBase(float x,float y,float w,float h){
    noStroke();fill(19,15,24,247);rect(x,y,w,h,4);
    stroke(gold,115);noFill();rect(x+.5f,y+.5f,w-1,h-1,4);
  }
  void label(String s,float x,float y,int c){
    textFont(labelFont);fill(c);textAlign(LEFT,BASELINE);text(s,x,y);
  }
  void paragraph(String s,float x,float y,float w,float h){
    textFont(storyFont);textSize(22);textLeading(26);textAlign(LEFT,TOP);fill(pale);text(s,x,y,w,h);
  }
  void button(float x,float y,float w,float h,String label){
    pushStyle();boolean hover=mouseX>=x&&mouseX<=x+w&&mouseY>=y&&mouseY<=y+h;
    stroke(gold,hover?240:125);strokeWeight(1);fill(hover?color(57,41,45):ink);
    rect(x,y,w,h,3);textFont(labelFont);fill(pale);textAlign(CENTER,CENTER);text(label,x+w/2,y+h/2-1);
    popStyle();
  }

}
