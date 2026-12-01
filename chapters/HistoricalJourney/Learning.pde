final int LEARN_X=601, LEARN_Y=78, LEARN_W=474, LEARN_H=436;
JSONObject lessonData;
boolean firstDiscoverySeen=false;
int lessonChoice=-1, lessonActionAt=-10000;
boolean lessonKeyHeld=false;
PImage lessonWorkshop, lessonEvidence;

void beginLesson(Discovery item) {
  firstDiscoverySeen=true;
  if(pianoIsOpen())resetPianoPanel();
  lessonChoice=-1;
  lessonActionAt=-10000;
  lessonWorkshop=null;
  lessonEvidence=null;
  if (item.phase.equals("Remember")) {
    lessonWorkshop=detailCrop(discoveries[0]);
    lessonEvidence=detailCrop(item);
  }
}

PImage detailCrop(Discovery item) {
  JSONArray window=item.lesson.getJSONArray("crop");
  PImage plate=item.layer.art;
  return plate.get(round(window.getFloat(0)*plate.width),
    round(window.getFloat(1)*plate.height),round(window.getFloat(2)*plate.width),
    round(window.getFloat(3)*plate.height));
}

void chooseLesson(int choice) {
  if (active<0 || choice<0 || choice>2) return;
  Discovery item=discoveries[active];
  if (item.phase.equals("Make")) {
    lessonChoice=choice;
    lessonActionAt=millis();
    if (choice==0) soundscape.pluck(worldIndex);
  } else if (choice<2) {
    lessonChoice=choice;
    if (item.phase.equals("Hear")) soundscape.previewListening(worldIndex,choice==0);
  }
}

int lessonButtonCount(Discovery item) { return item.phase.equals("Make")?3:2; }
int lessonButtonY(Discovery item) { return item.phase.equals("Hear")?247:334; }

void clickLesson(float x,float y) {
  if (x>=LEARN_X+LEARN_W-48 && x<=LEARN_X+LEARN_W && y>=LEARN_Y && y<=LEARN_Y+48) {
    closeDiscovery();
    return;
  }
  if(pianoIsOpen()) {clickPiano(x,y);return;}
  Discovery item=discoveries[active];
  int count=lessonButtonCount(item);
  int base=lessonButtonY(item);
  float buttonW=(LEARN_W-40-(count-1)*7)/(float)count;
  for (int i=0;i<count;i++) {
    float bx=LEARN_X+20+i*(buttonW+7);
    if (x>=bx && x<=bx+buttonW && y>=base && y<=base+34) {
      chooseLesson(i);
      return;
    }
  }
  if (!item.phase.equals("Make") || x<LEARN_X+24 || x>LEARN_X+450 || y<172 || y>326) return;
  if (x>LEARN_X+309) chooseLesson(2);
  else if (y>275 && (item.lesson.getString("instrument").equals("kithara") || x<LEARN_X+191))
    chooseLesson(1);
  else chooseLesson(0);
}

void lessonText(String value, float x,float y,float w,float h,int size,int ink) {
  fill(ink);textAlign(LEFT,TOP);textSize(size);textLeading(size+5);
  text(value,x,y,w,h);
}

void lessonFit(PImage art,float x,float y,float w,float h) {
  float scale=min(w/art.width,h/art.height);
  float sw=art.width*scale,sh=art.height*scale;
  noTint();image(art,x+(w-sw)/2,y+(h-sh)/2,sw,sh);
}

void lessonButtons(Discovery item,String[] labels) {
  int count=labels.length;
  float buttonW=(LEARN_W-40-(count-1)*7)/(float)count;
  for (int i=0;i<count;i++) {
    float x=LEARN_X+20+i*(buttonW+7),y=lessonButtonY(item);
    noStroke();fill(lessonChoice==i?item.resonance.glint:color(58,46,49));
    rect(x,y,buttonW,34,3);
    fill(lessonChoice==i?color(35,24,27):item.resonance.glint);
    textAlign(CENTER,CENTER);textSize(12);text((i+1)+"  "+labels[i],x+buttonW/2,y+16);
  }
}

void makeDiagram(Discovery item) {
  float x=LEARN_X+184, y=249;
  boolean greek=item.lesson.getString("instrument").equals("kithara");
  int gold=item.resonance.glint, shadow=color(155,116,76);
  float age=max(0,millis()-lessonActionAt);
  float vibration=lessonChoice==0 && age<600?sin(age*.087f)*exp(-age/185)*7:0;
  noStroke();fill(31,24,30);rect(LEARN_X+20,174,434,150,3);
  pushMatrix();translate(x,y);
  stroke(lessonChoice==1?gold:shadow);strokeWeight(2);fill(86,61,48);
  if (greek) {
    beginShape();vertex(-47,19);bezierVertex(-77,10,-60,-48,-44,-51);
    vertex(-33,-46);bezierVertex(-44,-28,-51,-7,-27,2);
    vertex(27,2);bezierVertex(51,-7,44,-28,33,-46);
    vertex(44,-51);bezierVertex(60,-48,77,10,47,19);
    vertex(37,50);vertex(-37,50);endShape(CLOSE);
    strokeWeight(5);line(-51,-47,51,-47);
  } else {
    ellipse(-34,26,59,67);
    quad(-22,13,78,-55,85,-49,-13,23);
    line(78,-57,92,-38);
    for (int i=0;i<7;i++) { float dx=i*10;line(-13+dx,11-dx*.68f,-9+dx,18-dx*.68f); }
  }
  noFill();stroke(lessonChoice==0?gold:shadow);strokeWeight(1.05f);
  int strings=greek?7:3;
  for (int i=0;i<strings;i++) {
    float u=greek?(-27+i*9):(-43+i*4);
    float topX=greek?u:76+i*2,topY=greek?-45:-52+i*2;
    float bottomX=u,bottomY=greek?25:34+i*2;
    beginShape();
    for (int k=0;k<=18;k++) {
      float t=k/18f;
      vertex(lerp(topX,bottomX,t)+sin(t*PI)*vibration,lerp(topY,bottomY,t));
    }
    endShape();
  }
  popMatrix();
  float tx=LEARN_X+365,ty=241;
  stroke(lessonChoice==2?gold:shadow);strokeWeight(2);fill(83,57,47);
  if (greek) {
    beginShape();vertex(tx,ty-22);bezierVertex(tx+31,ty-10,tx+18,ty+15,tx+1,ty+27);
    bezierVertex(tx-17,ty+17,tx-27,ty-4,tx,ty-22);endShape(CLOSE);
  } else {
    rect(tx-13,ty-21,29,55,13);
    noFill();arc(tx+1,ty-5,17,20,PI,TWO_PI);
  }
  lessonText("1",LEARN_X+71,204,35,20,12,gold);
  lessonText("2",LEARN_X+68,279,35,20,12,gold);
  lessonText("3",LEARN_X+350,193,35,20,12,gold);
}

void drawHearLink(Discovery item) {
  JSONArray position=item.lesson.getJSONArray("performer");
  float x=item.resonance.screenX(item.layer,position.getFloat(0));
  float y=item.resonance.screenY(item.layer,position.getFloat(1));
  if (x<20 || x>width-20) return;
  stroke(item.resonance.glint,180);strokeWeight(1);noFill();
  for (int i=0;i<3;i++) {
    float r=11+i*6;
    arc(x,y,r*2,r*1.3f,-.78f,.78f);
  }
  fill(32,24,28,225);noStroke();rect(x-54,y-42,108,20,2);
  fill(item.resonance.glint);textSize(11);textAlign(CENTER,CENTER);
  text(lessonChoice==1?"Heard from afar":"Performer",x,y-32);
}

void panel() {
  Discovery item=discoveries[active];
  JSONObject lesson=item.lesson;
  int gold=item.resonance.glint, textInk=color(246,229,204), mutedInk=color(203,180,152);
  pushStyle();
  if (item.phase.equals("Hear")) drawHearLink(item);
  if (item.phase.equals("Remember")) item.resonance.draw(item.layer);
  noStroke();fill(24,21,28,249);rect(LEARN_X,LEARN_Y,LEARN_W,LEARN_H,6);
  noFill();stroke(gold,125);rect(LEARN_X+5,LEARN_Y+5,LEARN_W-10,LEARN_H-10,3);
  lessonText(item.phase.toUpperCase(Locale.ROOT)+"  /  "+item.name,LEARN_X+20,99,400,30,17,gold);
  if(item.faPhase!=null) image(item.faPhase,LEARN_X+315,98);
  lessonText("×",LEARN_X+432,92,28,30,20,gold);
  if(pianoIsOpen()) {
    drawFortepianoLesson(gold,textInk,mutedInk);
    popStyle();
    return;
  }
  if (item.phase.equals("Make")) {
    lessonText("Try a part of the instrument.",LEARN_X+20,141,434,24,13,textInk);
    makeDiagram(item);
    JSONArray part=lesson.getJSONArray("parts");
    lessonButtons(item,new String[]{part.getString(0),part.getString(1),part.getString(2)});
    String fact=lessonChoice<0?item.fact:lesson.getJSONArray("facts").getString(lessonChoice);
    lessonText(fact,LEARN_X+20,378,434,58,13,textInk);
    lessonText("Illustrative pluck · no historical tuning claim",LEARN_X+20,445,434,18,11,mutedInk);
  } else if (item.phase.equals("Hear")) {
    lessonText(lesson.getString("context"),LEARN_X+20,143,434,62,14,textInk);
    lessonButtons(item,new String[]{"Listen closer","Listen from afar"});
    String state=lessonChoice==0?"Closer: more direct and clear.":
      lessonChoice==1?"Farther: quieter and softer.":"Try both positions while the same music plays.";
    lessonText(state,LEARN_X+20,298,434,45,14,textInk);
    lessonText(lesson.getString("credit"),LEARN_X+20,354,434,37,12,gold);
    if (item.faText!=null) image(item.faText,LEARN_X+20,392);
  } else {
    float x=LEARN_X+20;
    boolean stein=item.id.equals("stein-surviving");
    noStroke();fill(44,34,38);rect(x,145,209,177,3);rect(x+221,145,209,177,3);
    if (stein) {
      pushMatrix();
      translate(x+4,202);scale(201f/424);
      drawHammerCutaway(0,0,gold,mutedInk,-1,-10000,false,false);
      popMatrix();
      lessonText("Key lever · hammer · string",x+7,269,198,29,11,textInk);
    } else lessonFit(lessonWorkshop,x+4,166,201,151);
    lessonFit(lessonEvidence,x+225,166,201,151);
    if (lessonChoice>=0) {
      noFill();stroke(gold,205);
      rect(x+lessonChoice*221,145,209,177,3);
    }
    lessonText(stein?"Workshop action":"Workshop",x+7,147,205,20,11,gold);
    lessonText(stein?"1775 Stein · reconstruction":"Surviving evidence",x+228,147,202,20,11,gold);
    lessonButtons(item,new String[]{stein?"Keyboard & hammer":"Workshop detail","Surviving detail"});
    lessonText(lessonChoice==0 ? (stein?"Pressing a key lifts its hammer to strike the string. The hammer falls back so the string can ring."
      :"Compare the shape and string placement in the two images.")
      : lesson.getString("evidence"),x,377,434,43,12,textInk);
    if(lesson.hasKey("extra")) {
      lessonText(lesson.getString("limit"),x,414,434,31,11,textInk);
      lessonText(lesson.getString("extra"),x,445,434,27,10,mutedInk);
      lessonText(lesson.getString("credit"),x,474,434,13,9,mutedInk);
    } else {
      lessonText(lesson.getString("limit"),x,422,434,36,12,textInk);
      lessonText(lesson.getString("credit"),x,462,434,30,10,mutedInk);
    }
  }
  if (!item.phase.equals("Remember")) lessonText(lesson.getString("source"),LEARN_X+20,466,434,19,10,mutedInk);
  lessonText("E / Esc to close",LEARN_X+20,490,434,18,11,gold);
  popStyle();
}
