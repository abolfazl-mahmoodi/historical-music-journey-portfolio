class ArtLayer{
  PImage art;float x,y,w,h,depth;
  ArtLayer(String file,float px,float py,float pw,float ph,float parallax){
    art=loadImage(file);
    if(art==null)throw new RuntimeException("Missing data/ artwork: "+file);
    x=px;y=py;w=pw;h=ph;depth=parallax;
  }
  void render(float offset){noTint();image(art,x-offset*depth,y,w,h);}
}
void drawAtmosphere(){
  noStroke();
  for(int i=0;i<35;i++){
    float x=(i*137.3f-camera*0.27f+width*9)%width;
    float y=120+(i*63.7f)%420+sin(sceneTime*0.25f+i)*8;
    fill(254,224,164,16+(i%4)*5);ellipse(x,y,1.4f,1.4f);
  }
}
void drawGround(){
  noStroke();fill(18,14,14);beginShape();vertex(0,height);
  for(int x=0;x<=WORLD;x+=8)vertex(x,ground(x));
  vertex(WORLD,height);endShape(CLOSE);
  for(int i=0;i<400;i++){
    float x=i*14.7f+noise(i*2.7f)*10;
    fill(25,20,19);ellipse(x,ground(x)+2,4+noise(i)*12,2+noise(i+12)*4);
  }
}
void drawVignette(){
  noFill();strokeWeight(1);
  for(int i=0;i<28;i++){stroke(28,16,29,(28-i)*0.22f);rect(i,i,width-i*2,height-i*2);}
  noStroke();
}
