from PIL import Image,ImageDraw
import numpy as np,wave
im=Image.new("RGB",(512,512),"#14203c")
d=ImageDraw.Draw(im)
for r,c in [(230,"#f52d47"),(208,"#ffbd23"),(165,"ivory")]:
 d.ellipse((256-r,256-r,256+r,256+r),fill=c)
for s in [-1,1]:
 x=256+s*65
 d.ellipse((x-18,214,x+18,260),fill="#14203c")
 d.line((x-50*s,200,x+40*s,165),fill="#14203c",width=20)
 d.ellipse((x-69,263,x+69,357),fill="#ffe0b4")
d.polygon([(211,270),(301,270),(256,315)],fill="#14203c")
im.save("game/icon.png")
rate=22050
def save(name,a):
 with wave.open("game/"+name+".wav","wb") as w:
  w.setparams((1,2,rate,0,'NONE','NONE'))
  w.writeframes((np.clip(a,-.9,.9)*32767).astype('<i2').tobytes())
for j,notes in enumerate([[64,0,71,69,0,67,62,0,59,62,0,67,69,0,62,0],[76,71,0,74,67,71,74,0,69,0,72,76,71,67,64,62]]):
 a=[]
 for i,k in enumerate(notes):
  t=np.arange(4900 if j else 6100)/rate
  f=440*2**((k-69)/12)
  v=.23*np.sin(t*6.283*f)*np.exp(-17*t) if k else 0
  v+=.15*np.sin(t*6.283*[82,98,73,110][i//4])*np.exp(-12*t)
  if i%2==0:v+=.35*np.sin(6.283*(110*t-165*t*t))*np.exp(-24*t)
  a.extend(v*np.minimum(1,t*400)*np.minimum(1,(t[-1]-t)*200))
 save(['menu','play'][j],np.array(a))
for name,f,g in [('coin',990,3200),('hit',158,-219),('jump',295,1280),('horn',361,-78),('tap',610,-1200),('boost',90,2000),('win',540,1600),('voice',314,-405),('splash',300,-90)]:
 t=np.arange(9600)/rate
 v=np.sin(6.283*(t*f+g*t*t/2))
 if name=='splash':v=np.random.default_rng(24).uniform(-1,1,len(t))
 save(name,v*.5*np.exp(-t*(23 if name=='tap' else 10)))
