"""Bake the orchid guardian in five views, mirrored to eight by field_flock."""
from math import sin, cos, pi, tau, hypot
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import json
from hashlib import sha256

ROOT = Path(__file__).parent / "Field"
ink, dark, base, blue, sky, ice, white, violet, purple, cyan, gold, brass, sun = (
    "#"+v for v in "0c0a21 191939 253266 39569b 699dd8 b5e8ff f6ffff 493178 9776ee 38fffa ffbe50 9b492b fff8a2".split())
clips = dict(idle=16,walk=16,run=20,strike=20,pounce=24,flame=24,howl=20,hurt=12,rest=20,fall=20)

def frame(d,clip,i,n):
    img=Image.new("RGBA",(400,360))
    draw=ImageDraw.Draw(img)
    t=i/n*tau
    u=i/(n-1)
    impact=dict(strike=10,pounce=17,flame=11).get(clip,-20)
    snap=max(0,1-abs(i-impact)/5)
    howl=sin(pi*u)**2 if clip=="howl" else 0
    recoil=sin(pi*u) if clip=="hurt" else 0
    spring=sin(pi*u)**2 if clip=="pounce" else 0
    fall=min(1,u*1.65) if clip=="fall" else 0
    rest=min(1,2*sin(pi*u)**2) if clip=="rest" else 0
    pace={"walk":.58,"run":1}.get(clip,0)
    cycle=t*(2 if clip=="run" else 1)
    s,c=sin(d*pi/4),cos(d*pi/4)
    def pt(x,y,z):
        return round(200+x*s+y*c),round(290+.39*(x*c-y*s)-z)
    def poly(col,*ps):
        draw.polygon([(round(x),round(y)) for x,y in ps],col)
    def oval(p,w,h,col):
        x,y=p
        draw.ellipse((x-w,y-h,x+w,y+h),col)
    def lock(p,q,w,colors,bend=0):
        # A pointed tuft with a stepped shadow, a midtone and a broken glint.
        x,y=p
        a,b=q[0]-x,q[1]-y
        length=max(1,hypot(a,b))
        def at(k,h):
            r=(h*w+4*bend*k*(1-k))/length
            return (x+a*k-b*r,y+b*k+a*r)
        lo,mid,hi=colors
        poly(lo,at(0,0),at(.28,-.96),at(.66,-.64),q,at(.6,.76),at(.28,1))
        poly(mid,at(.04,0),at(.32,-.85),at(.62,-.56),at(.96,0),at(.48,.34))
        poly(hi,at(.23,-.45),at(.34,-.83),at(.56,-.62),at(.85,-.11),at(.44,-.43))
    navy=(dark,base,blue)
    moon=(base,blue,sky)
    frost=(blue,sky,ice)
    snow=(sky,ice,white)
    spirit=(violet,purple,cyan)
    breath=2*cos(t)+pace*5*cos(2*cycle)
    lift=27*spring-10*rest-46*fall
    z=82+lift+breath
    hx=60+14*snap-10*recoil-12*howl
    head=pt(hx,0,z+16+24*howl-14*snap-10*rest-6*fall)
    def tail():
        root=pt(-49,0,z)
        sway=19+14*sin(t)+52*abs(c)**5
        for j in range(10):
            r=j/9
            end=pt(-72-46*r, sway*r, z-9+(56-89*max(c,0)**4)*r*r+8*r*cos(t-r))
            for m in [-1,1]:
                lock(root,(end[0]+m*(5+4*sin(r*3)),end[1]-6),12,
                     [navy,moon,frost,spirit,snow][min(4,j//2)],m*4)
            root=pt(-52-49*r,sway*r*.7,z-6+(36-62*max(c,0)**4)*r*r)
    def leg(f,m):
        a=cycle+pi*((f*m)<0)
        step=pace*sin(a)*23+spring*f*19+snap*(f>0)*11
        x=44*f
        foot=pt(x+step+fall*24,m*(27 if f>0 else 22),max(0,cos(a))*pace*22+spring*17)
        hip=pt(x,m*21,z-4)
        knee=pt(x-10+step*.4,m*24,30+lift*.45+pace*8*cos(a))
        for p,q,w in [(hip,knee,16 if f<0 else 14),(knee,foot,10)]:
            x1,y1=p
            x2,y2=q
            poly(dark,(x1-w,y1),(x1+w,y1),(x2+8,y2),(x2-9,y2))
            lock((x1,y1-11),(x2+4,y2+6),w,moon)
            lock((x1-6,y1-8),(x2-9,y2-3),w*.58,navy,3)
        x,y=foot
        for k,col in enumerate((brass,gold,sun,ink,purple)):
            poly(col,(x-10,y-22+k*2),(x,y-18+k*2),(x+10,y-22+k*2),(x+9,y-19+k*2),(x,y-15+k*2),(x-10,y-19+k*2))
        oval((x+2*s,y-6),12,8,dark)
        for j in [-1,0,1]:
            toe=x+j*7+4*s
            oval((toe,y-4),4,5,blue)
            lock((toe,y-6),(toe+5*s,y+3),3,snow)
    def body():
        for j in range(9):
            p=pt(-47+j*11,0,z-3)
            oval(p,34,30+int(j*.8),dark)
            oval((p[0],p[1]-4),33,27,base)
        for j in range(8):
            for k in range(-2,3):
                x=-32+j*11
                p=pt(x,k*11,z+28-5*k*k)
                q=pt(x-38,k*17,z+18-8*k*k+4*sin(j*4+k))
                lock(p,q,11,moon if abs(k)<2 else navy,k*2)
    def mane():
        x,y=pt(38,0,z+10)
        oval((x,y),47,49,dark)
        for layer in range(3):
            for m in [-1,1]:
                for j in range(8):
                    a=-1.12+j*.42
                    length=65-8*layer+5*cos(7*j+layer)+2*sin(t+j)
                    p=(x+m*14*cos(a),y+15*sin(a))
                    q=(x+m*length*cos(a)-18*s,y+length*sin(a)+9)
                    lock(p,q,15,[navy,moon,frost,spirit][(layer+(j%3==0))],m*(7+layer))
        if d>=3:
            for j in range(-3,4):
                lock((x+j*7,y-31),(x+j*13-11*s,y+36-abs(j)*5),14,moon if j%2 else frost,j*3)
        if d<3:
            for m in [-1,1]:
                for j in range(4):
                    lock((x+8*m,y+12+j*7),(x+m*(36-j*10)+9*s,y+48+j*6),12,snow if j%2 else frost,m*4)
                lock((x+m*40,y+4),(x+12*s,y+42),6,(brass,gold,sun),m*5)
            jewel(x+12*s,y+42,10)
    def jewel(x,y,w):
        for size,col in [(w+2,ink),(w,gold),(w-2,brass),(w-3,violet),(w-5,cyan),(2,white)]:
            poly(col,(x,y-1.6*size),(x+size,y),(x,y+1.5*size),(x-size,y))
    def face():
        x,y=head
        turn=[0,.52,1,.64,0][d]
        for m in [-1,1]:
            def P(col,*pairs):
                poly(col,*[(x+m*a+turn*b*.09,y+b) for a,b in pairs])
            tilt=3*sin(t+m)
            P(ink,(7,-14),(17,-40),(36+tilt,-55),(35,-18),(44,-8),(19,2))
            P(blue,(10,-12),(19,-38),(34+tilt,-51),(29,-21),(37,-13))
            P(ice,(16,-22),(20,-37),(34+tilt,-51),(25,-34))
            P(violet,(19,-16),(30+tilt,-44),(27,-22),(32,-17))
            P(purple,(19,-16),(27,-33),(25,-18))
            for j in range(4):
                lock((x+m*13,y-17+j*6),(x+m*(44+4*sin(j*4)),y-23+j*15),9,[moon,navy,frost,snow][j],m*4)
        oval(head,30,29,base)
        for j in [-1,1,0]:
            lock((x+j*4,y-7),(x+j*16-8*s,y-43+6*abs(j)),12,moon if j else frost,j*2)
        for m in [-1,1]:
            for j in range(4):
                lock((x+m*3,y-3),(x+m*(15+j*8)-8*s,y-39+j*7),10,moon if j%2 else frost,m*5)
        if d>=3:
            for j in range(-3,4):
                lock((x+j*6,y-27),(x+j*12-12*s,y+32-abs(j)*4),10,moon if j%2 else frost,j*2)
            return
        X=x+round(turn*19)
        gap=round(3+12*snap+7*howl)
        for m in [-1,1]:
            if m==1 and d==2:continue
            def F(col,*pairs):
                poly(col,*[(X+m*a*(1-turn*m*.51),y+b) for a,b in pairs])
            F(dark,(0,7),(12,-12),(30,-17),(24,3),(13,20))
            F(ice,(4,13),(26,0),(23,9),(34,7),(14,23),(6,24))
            F(white,(7,16),(22,6),(16,14),(25,10),(14,20))
            F(ink,(3,5),(13,-5),(30,-10),(18,5),(7,9))
            F("#f34a24",(5,4),(24,-5),(17,4),(10,6))
            F(sun,(7,3),(21,-3),(15,4),(11,5))
            F(white,(10,3),(17,0),(14,3))
            F(sky,(3,1),(11,-10),(33,-16),(18,-9))
            F(white,(6,-2),(14,-10),(26,-13))
            F(gold,(0,-15),(17,-27),(11,-15),(0,-5))
        jewel(X,y-15,8)
        nx=X+round(19*turn)
        ny=y+round(19-9*turn-12*howl)
        poly(ink,(X-14,y+14),(nx+10,ny),(nx+6,ny+gap+8),(nx-7,ny+gap+9),(X-14,y+19))
        oval((nx,ny+gap+6),8,3,ice)
        oval((nx,ny+gap+1),6,3,"#c33867")
        for m in [-1,1]:
            poly(white,(nx+m*11,ny),(nx+m*8,ny+min(9,gap+4)),(nx+m*5,ny+2))
        poly(sky,(X-7,y+5),(X+5,y+5),(nx+13,ny),(nx+9,ny+5),(nx-11,ny+5),(X-14,y+13))
        oval((nx,ny+1),11,5,white)
        poly(ink,(nx-8,ny-4),(nx+8,ny-4),(nx+5,ny+2),(nx,ny+5),(nx-6,ny+2))
        oval((nx-2,ny-3),4,1,blue)
    if d<3:tail()
    if d>2:
        face()
        mane()
    for f in [-1,1]:
        if d==0 and f==1:continue
        leg(f,-1)
    body()

    for f in ([-1,1] if d<3 else [1,-1]):leg(f,1)
    if d==0:leg(1,-1)
    if d<3:
        mane()
        face()
    else:
        for j in range(-3,4):
            lock(pt(-13,j*6,z+27),pt(-75,j*10,z+9-abs(j)*5),12,frost if j%2 else moon,j*2)
        tail()
    box=img.getbbox()
    img=img.crop(box)
    if fall:
        img=img.rotate(-68*fall,expand=True,resample=Image.Resampling.NEAREST)
        img=img.crop(img.getbbox())
        box=(200-img.width//2,300-img.height)
    outline=Image.new("RGBA",(img.width+4,img.height+4),ink)
    alpha=Image.new("L",outline.size)
    alpha.paste(img.getchannel("A"),(2,2))
    outline.putalpha(alpha.filter(ImageFilter.MaxFilter(5)))
    outline.paste(img,(2,2),img)
    return outline,box[0]-74,box[1]-64

if __name__=="__main__":
    import sys,tempfile
    if "preview" in sys.argv:
        sheet=Image.new("RGB",(1300,650),"#435450")
        for d in range(5):
            for j,key in enumerate(["idle","run","strike"]):
                im,x,y=frame(d,key,[0,2,10][j],clips[key])
                sheet.paste(im,(260*d+x,218*j+y-23),im)
        sheet.save(Path(tempfile.gettempdir())/"wolf-preview.png")
    else:
        sheet=Image.new("RGBA",(6144,8192))
        rows=[]
        x=y=h=0
        seen={}
        for d in range(5):
            for key,n in clips.items():
                for i in range(n):
                    im,a,b=frame(d,key,i,n)
                    key_id=sha256(im.tobytes()).digest(),im.size
                    if key_id in seen:
                        rows.append([*seen[key_id],a,b])
                        continue
                    if x+im.width>sheet.width:
                        y+=h+2
                        x=h=0
                    seen[key_id]=(x,y,im.width,im.height)
                    sheet.paste(im,(x,y))
                    rows.append([x,y,im.width,im.height,a,b])
                    x+=im.width+2
                    h=max(h,im.height)
        print(len(seen),y+h)
        assert y+h<=sheet.height
        sheet.crop((0,0,sheet.width,y+h)).save(ROOT/"guardian.png")
        (ROOT/"guardian.json").write_text(json.dumps(rows,separators=(",",":")))
