"""Build original pixel rigs in local forward, side, height coordinates. Requires Pillow."""
from pathlib import Path
from math import sin, cos, pi, hypot, tau
from PIL import Image, ImageDraw
import json

ROOT = Path(__file__).parent / "Flock"
# Shadow, middle, highlight, marking, elemental core
COATS = {
    4:"79203a df4827 ff9239 fff3cb ffd454", 5:"28255f 5154bc 9288f3 241b49 68fff4",
    7:"735898 c3bbee fffaff 703993 6feaff", 8:"192454 374885 789ad1 d4faff 55dfff",
    9:"525599 83bce0 d6fcff 493277 fde972",10:"205758 259677 86ecae ff83bc ffe477",
    11:"4d2534 884148 be6946 ffe5a6 ff6225",12:"236063 45aa99 a5ebc9 fff4d0 ffc855",
    13:"1a1235 36245c 674195 bd6bdb f95dcf",14:"26354c 48676c 7faaa1 d5a671 74ffe5",
    15:"676782 c3c4d8 fffce9 2b2642 ffb933",16:"90203c e7412b ff9051 ffe870 fff7bd",
    17:"241341 49246c 9755b2 e277ba ff5778",18:"123963 2379a3 61e6db f7edbb ffae43",
    19:"893650 ed942b ffe768 492046 fffad9",20:"374ea5 70a6ea c4ffff effaff 6effff"}
INK="#160f2a"
WHITE="#fff9ed"
GOLD="#ffc25a"
FLY={5,9,10,16,17,18,19,20}
FRAMES=12

def pose(k,d,action,i):
    canvas=Image.new("RGBA",(96,96))
    draw=ImageDraw.Draw(canvas)
    low,mid,hi,mark,glow=["#"+c for c in COATS[k].split()]
    bones=[]
    ang=d*pi/4
    side,front=sin(ang),cos(ang)
    t=tau*i/FRAMES
    step=[0,.65,1,0,0,.35][action]
    leap=sin(pi*i/11) if action==3 else 0
    snap=max(0,(i-5)/6) if action==3 else 0
    flinch=sin(pi*i/11) if action==4 else 0
    lift=(7+2*sin(t)) if action==5 else 0
    z=18+1.35*sin(t)+step*2*cos(2*t)-3*leap+3*snap-3*flinch+lift
    if k==11:z-=4
    if k==14:z-=2
    if k==12:z+=5
    if k in (5,10,19,20):z+=3
    if k==13:z-=2
    advance=5*snap-3*leap-4*flinch
    def p(f,s,h):
        f+=advance
        ground_offset=.41*(abs(front)*10+side*(11 if k==14 else 6)) if k in (4,7,8,9,11,12,13,14,15) else 0
        return (round(48+side*f+front*s),round(70-ground_offset+.41*(front*f-side*s)-h))
    def line(a,b,c,w=1):
        draw.line([a,b],fill=c,width=w)
    def dot(a,w,h,c):
        x,y=a
        draw.ellipse((x-w,y-h,x+w,y+h),fill=c)
    def pearl(a,w,h,palette=None):
        x,y=a
        l,m,b=palette or (low,mid,hi)
        dot(a,w,h,INK)
        dot((x,y),w-1,h-1,l)
        dot((x,y-1),w-2,h-2,m)
        dot((x-1,y-h//3),max(1,w-3),max(1,h//2-1),b)
    def leaf(a,b,w,base,lit,curve=0):
        x,y=a
        dx,dy=b[0]-x,b[1]-y
        norm=max(1,hypot(dx,dy))
        def at(u,v):
            return round(x+dx*u-dy*v/norm),round(y+dy*u+dx*v/norm)
        poly=[a,at(.28,curve+w),at(.62,curve+w*.68),b,at(.55,curve-w*.85),at(.24,curve-w)]
        draw.polygon(poly,base,INK if w>=3 else base)
        draw.polygon([at(.09,0),at(.34,curve-w*.58),at(.65,curve-w*.33),b,at(.48,curve)],lit)
    def chain(*points):
        bones.extend([(*a,*b) for a,b in zip(points,points[1:])])
    def gem(a,r=2,c=None):
        x,y=a
        draw.polygon([(x,y-r-1),(x+r,y),(x,y+r+1),(x-r,y)],c or glow)
        line((x,y-1),(x,y),WHITE)
    def flame(a,n):
        x,y=a
        wave=sin(t+n)
        b=(x+round(4*wave),y-8-round(3*cos(t+n)))
        leaf(a,b,3,mid,glow,2)
        line((x,y),(x+1,y-4),WHITE)
        dot((b[0]-3,b[1]-2),1,1,glow)
    def wing(s):
        rate=sin(t+.35)
        reach=(25+4*cos(t))*(.88 if action==0 else 1.)
        high=7+rate*10+leap*7
        root=p(2,s*4,z+1)
        wrist=p(0,s*reach*.64,z+9+high*.4)
        tip=p(-7,s*reach,z+high)
        chain(root,wrist,tip)
        if k==19:
            for j in (1,-1):
                b=p(12*j-3,s*(reach+3*j),z+high+9*j)
                leaf(root,b,10,mark,mid,s*3)
                for h in range(3):
                    leaf(root,p(10*j-5+h*3,s*(reach-2+2*j-h),z+high+8*j+h-3),3,mid,hi)
                dot(b,3,3,mark)
                dot(b,1,1,glow)
        elif k==17:
            tips=[p(-6-j*6,s*(reach-j*4),z+high-j*4) for j in range(4)]
            draw.polygon([root,wrist,*tips],low,INK)
            for a,b in zip(tips,tips[1:]):
                draw.polygon([wrist,a,((a[0]+b[0])//2,(a[1]+b[1])//2-3),b],mid)
                line(wrist,a,hi,2)
            line(root,wrist,mark,2)
            leaf(wrist,p(5,s*reach*.76,z+high+11),2,hi,WHITE)
        else:
            for j in reversed(range(7)):
                b=p(-3-3*j,s*(reach-j*1.55),z+high+5-j*2.7)
                leaf(root if j>3 else wrist,b,4,low,mark if j%3==0 else hi,s*2)
            leaf(root,wrist,6,mid,hi)
            for j in range(3):
                leaf(root,p(-4-j*3,s*(13-j),z+high*.5-j*2),3,mid,glow)
    def tail():
        count={4:2,7:3,16:4,18:1,20:3}.get(k,1)
        for n in range(count):
            u=n-(count-1)/2
            wave=sin(t+n*.6)
            a=p(-8,0,z)
            b=p(-17,u*5+wave*4,z+(6 if k!=16 else -4)+3*cos(t+n))
            c=p(-26+abs(u)*2,u*11+wave*8,z+13+6*sin(t+n+1) if k!=16 else z-4+u*4+4*wave)
            chain(a,b,c)
            if k==12:
                leaf(a,b,5,mid,mark)
            elif k==11:
                line(a,b,low,2)
                flame(b,3)
            elif k in (4,7,9,16,20):
                leaf(a,c,7 if k in (4,7) else 4,mid,hi,5+u*2)
                leaf(b,c,3,mark,glow)
                if k==4:flame(c,n)
            else:
                line(a,b,INK,6)
                line(b,c,INK,5)
                line(a,b,mid,4)
                line(b,c,hi,3)
                if k==15:dot(b,2,2,mark)
                leaf(b,c,3,mid,glow)
    def leg(f,s):
        h=t+(pi if s*f<0 else 0)+(1.3 if k==14 and f<0 else 0)
        swing=cos(h)*6*step
        ground=max(0,sin(h))*7*step+lift
        if f>0:ground+=leap*6
        spread=11 if k==14 else 6
        a=p(f*8,s*spread,z)
        knee=p(f*8-f*3+swing*.5,s*spread,z*.62+ground*.4)
        ankle=p(f*9+swing,s*spread,ground+5)
        foot=p(f*9+2+swing+snap*3,s*spread,ground+2)
        chain(a,knee,ankle,foot)
        w=3 if k==12 else 5 if k in (11,14,15) else 4
        line(a,knee,INK,w*2+1)
        line(knee,ankle,INK,w+2)
        line(a,knee,mid if s>0 else low,w*2-1)
        line(knee,ankle,hi if s>0 else mid,w)
        dot(knee,w-1,w-1,mid)
        dot(ankle,2,2,GOLD if k in (7,12,15) else low)
        dot(foot,w,2,INK)
        dot((foot[0],foot[1]-1),w-1,1,hi)
        for j in [-1,1]:line((foot[0]+j,foot[1]),(foot[0]+j+1,foot[1]+1),WHITE)
    def face(center):
        f,h=center
        head=p(f,0,h)
        chain(p(6,0,z),head)
        w={5:11,11:10,14:7,15:10,16:6,18:8,19:4}.get(k,9)
        for s in (-1,1):
            ear=p(f-2,s*w*.58,h+4)
            tip=p(f-4,s*(w+2),h+(15 if k in (4,7,17) else 11)+sin(t+s)*2-3*flinch)
            if k in (13,15):
                pearl(ear,4,4,(low,mark,mid))
                dot(ear,2,2,low)
            elif k in (12,18):
                branch=p(f-7,s*10,h+12)
                line(ear,branch,low,4)
                line(ear,branch,GOLD,2)
                for j in (0,1,2):
                    line(branch,p(f-10+j*4,s*(10+j*2),h+18-j*2),GOLD,2)
                leaf(ear,p(f-4,s*15,h+6),3,mid,hi)
            elif k==19:
                line(ear,tip,mark)
                dot(tip,1,1,glow)
            elif k in (5,10,20,16):
                leaf(ear,tip,4,mid,mark)
            elif k!=14:
                leaf(ear,tip,5,low,mark if k!=15 else hi,s*2)
            if k in (4,7,8,13,15,18):
                for j in range(3):
                    leaf(p(f-2,s*3,h-j*2),p(f-7,s*(w+4-j),h+5-j*5),4,low,hi if j==0 else mid)
        pearl(head,w,w-1)
        if front<-.5:return
        x,y=head
        if k in (5,10,20):dot((x+round(3*side),y+1),7,5,low)
        for s in (-1,1):
            if s>0 and side>.55:continue
            ex=x+round(side*w*.56+s*max(3,w*.49)*max(.35,front))
            ey=y+1
            if k==15:
                for j in range(3):line((ex-s*2,ey-6+j*2),(ex+s*3,ey-4+j*2),mark,1)
            line((ex-2*s,ey+1),(ex+2*s,ey-1),INK,4)
            line((ex-s,ey+1),(ex+s,ey),glow,2 if flinch<.6 else 1)
            if flinch<.6:dot((ex,ey),1,1,WHITE)
            if k==11:leaf((ex,ey+6),(ex+s*4,ey-3),3,mark,WHITE)
        if k not in (5,10,19,20):
            x+=round(side*(w-1))
            y+=4
            if k==11:
                pearl((x,y),6,4,("#82363d","#bf645a","#f8a079"))
                for j in (-1,1):
                    dot((x+2*j,y),1,1,INK)
                    leaf((x+5*j,y+2),(x+8*j,y-7),2,mark,WHITE)
            elif k==16:leaf((x-2,y-1),(x+round(side*6),y+4),3,GOLD,WHITE)
            else:
                dot((x,y+round(2*snap)),4,2+round(2*snap),INK)
                dot((x,y),4,2,mark if k in (4,8,12,18) else hi)
                line((x-1,y-1),(x+1,y-1),INK,2)
                if snap>.3:
                    for j in [-2,2]:line((x+j,y+2),(x+j,y+4),WHITE)
        if k!=19:gem((head[0]+round(4*side),head[1]-4),2)
    def torso():
        a=p(-8,0,z)
        b=p(7,0,z+1)
        chain(a,b)
        if k==18:
            prev=p(-19,0,z)
            for s in (-1,1):
                for j in range(4):
                    leaf(prev,p(-24+j*2,s*(8+j*2),z+10-4*j+3*cos(t)),4,mid,hi)

            for j in range(16):
                pt=p(j*2-19,8*sin(t+j*.5),z+8*sin(t+j*.36))
                chain(prev,pt)
                pearl(pt,6,6)
                leaf(pt,(pt[0]-4,pt[1]-10),2,mark,GOLD)
                prev=pt
            return
        if k in (5,10,20):
            if k==5:
                for s in (-1,1):
                    hand=p(6,s*15,z-4+4*sin(t+s))
                    chain(b,hand)
                    leaf(b,hand,6,low,mid,s*3)
                    flame(hand,s)
            if k==20:
                for j in range(-2,3):
                    tip=p(-4,j*9,z+22-abs(j)*5+3*sin(t+j))
                    chain(a,tip)
                    leaf(a,tip,5,mid,hi,j)
                    gem(tip,2,WHITE)
            if k==10:
                for j in range(8):
                    angle=j*pi/4
                    petal=p(17*cos(angle),17*sin(angle),z+10+4*sin(t+angle))
                    leaf(p(0,0,z),petal,6,"#b33f77",mark)
                    gem(petal,1)
            for n in range(7):
                angle=t+n*tau/7
                c=p(9*cos(angle),13*sin(angle),z-15+2*sin(t+n))
                leaf(b,c,5,low,mark if k==10 else hi,3)
                chain(b,c)
            pearl(p(0,0,z),9,9)
            gem(p(5,0,z),3)
            return
        w=9 if k not in (11,14,15) else 12
        if k in (16,17,19):w=6
        line(a,b,INK,2*w)
        line(a,b,mid,2*w-2)
        pearl(a,w,w-1)
        pearl(b,w,w)
        if k==14:
            pearl(p(0,0,z+4),16,13)
            for j in range(7):
                angle=j*tau/6
                c=p(10*cos(angle) if j else 0,10*sin(angle) if j else 0,z+(8 if j else 11))
                pearl(c,5,4,(low,mark,hi))
                gem(c,1)
        elif k in (11,8):
            for j in range(6):
                a=p(8-j*3,0,z+6)
                b=p(-j*3,0,z+17+3*sin(j+t))
                leaf(a,b,4,low,glow)
                if k==11:flame(b,j)
        elif k in (12,13,15):
            for s in (-1,1):
                for j in range(5):
                    a=p(j*4-9,s*4,z+6+sin(j))
                    b=p(j*4-6,s*8,z-1)
                    if k==15:leaf(a,b,2,mark,low)
                    else:
                        dot(a,2,2,low)
                        dot(a,1,1,mark)
                        dot(b,1,1,mark)
        else:
            for j in range(5):
                leaf(p(5-j*2,3,z+6),p(-4-j*2,6,z+4-j),3,mid,hi)
        if k in (7,8,12,15):
            for j in range(-4,5):
                dot(p(9,j*2,z-6+abs(j)),1,1,GOLD)
            gem(p(10,0,z-7),3)
    animal=k in (4,7,8,9,11,12,13,14,15)
    wings=k in (9,16,17,19)
    head=(12+4*snap,z+{5:5,10:4,11:1,12:12,14:-2,16:6,18:6*sin(t+5.4)+2,19:2,20:6}.get(k,5)+cos(t)+flinch*3)
    if k in (5,10,20):head=(4,z+5+cos(t))
    if k==19:head=(8,z+2)
    if k==12:
        line(p(6,0,z),p(head[0],0,head[1]),mid,9)
    if k==18:
        head=(14,z+8*sin(t+5.4)+2)
    if front<0:face(head)
    if front>=0 and k not in (5,10,14,17,18,19,20):tail()
    if wings:wing(-1)
    if animal:
        for f in (-1,1):leg(f,-1)
    torso()
    if animal:
        for f in (-1,1):leg(f,1)
    if wings:wing(1)
    if front<0 and k not in (5,10,14,17,18,19,20):tail()
    if front>=0:face(head)
    # Small independently phased motes and the last beat of the wind-up.
    for j in range(4):
        point=p(-12+4*j,sin(t+j)*15,z+14+4*cos(t+j*2))
        if k==8 and j>0:line(last,point,glow)
        last=point
        if j==0:gem(point,1)
        else:dot(point,1,1,glow)
    if action==3:
        for s in (-1,1):
            a=p(11,s*11,z+7)
            b=p(15+snap*14,s*(10-7*snap),z+4+leap*6)
            leaf(a,b,2,glow,WHITE,s*3)
            gem(b,2)
    return canvas,bones

def bake():
    ROOT.mkdir(exist_ok=True)
    preview=Image.new("RGBA",(8*96,16*96),"#364753")
    for row,k in enumerate(COATS):
        sheet=Image.new("RGBA",(96*FRAMES,96*(30 if k in FLY else 25)))
        joints=[]
        for action in range(6 if k in FLY else 5):
            for direction in range(5):
                for i in range(FRAMES):
                    art,rig=pose(k,direction,action,i)
                    sheet.paste(art,(96*i,96*(action*5+direction)))
                    joints.append(rig)
                    if (action,i) in [(0,1),(3,9)] and (not action or direction in (0,1,2)):
                        preview.alpha_composite(art,((5*int(action>0)+direction)*96,row*96))
        sheet.save(ROOT/f"{k}.png")
        (ROOT/f"{k}.json").write_text(json.dumps(joints,separators=(',',':')))
    preview.save(ROOT/"preview.png")

if __name__=="__main__":
    bake()
