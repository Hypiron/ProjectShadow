from PIL import Image, ImageDraw as D
import random
OUT='art/village/'
def mix(a,b,t):return tuple(int(x+(y-x)*t) for x,y in zip(a,b))
def tones(c):return mix(c,(255,240,200),.3),c,mix(c,(12,4,22),.45)
def outline(im):
    a=im.split()[3]; p=a.load(); o=im.copy(); q=o.load()
    for x in range(im.width):
        for y in range(im.height):
            if not p[x,y] and any(0<=x+i<im.width and 0<=y+j<im.height and p[x+i,y+j] for i,j in((1,0),(-1,0),(0,1),(0,-1))):q[x,y]=(18,8,20,255)
    return o
def box(d,x,y,w,h,c):
    l,m,s=tones(c); d.rectangle([x,y,x+w-1,y+h-1],m); d.rectangle([x,y,x+1,y+h-1],l); d.rectangle([x+w*2//3,y,x+w-1,y+h-1],s)
def bricks(d,x,y,w,h,c,r):
    box(d,x,y,w,h,c)
    for j in range(y,y+h,5):
        d.line([x,j,x+w-1,j],tones(c)[2])
        for i in range(x+(j//5%2)*4,x+w,9):d.line([i,j,i,min(j+4,y+h-1)],tones(c)[2])
def roof(d,cx,y,h,half,c):
    l,m,s=tones(c)
    for i in range(h):
        w=3+i*half//h
        d.line([cx-w,y+i,cx,y+i],l if i%4==1 else m); d.line([cx,y+i,cx+w,y+i],mix(s,m,.4) if i%4==1 else s)
        if i%4==3:
            for x in range(cx-w+(i//4%2)*3,cx+w,6):d.point((x,y+i-1),s)
def arch(d,x,y,w,h,c):
    d.ellipse([x,y,x+w,y+w],c); d.rectangle([x,y+w//2,x+w,y+h],c)
def skull(d,x,y):
    d.ellipse([x,y,x+6,y+5],(214,201,172)); d.rectangle([x+1,y+5,x+5,y+7],(170,152,128)); d.point([(x+2,y+3),(x+4,y+3)],(30,8,12))
def gore(d,r,n,area):
    for _ in range(n):
        x,y=r.randint(area[0],area[2]),r.randint(area[1],area[3]); c=r.choice([(128,10,22),(88,4,18),(158,22,28)])
        d.line([x,y,x,y+r.randint(3,11)],c); d.ellipse([x-2,y-1,x+2,y+1],c)
def save(name,fn=None):
    for bad in(0,1):
        r=random.Random(name); im=Image.new('RGBA',(96,112)); d=D.Draw(im)
        (fn or (lambda d,r,b:draw_kind(name,d,r,b)))(d,r,bad)
        outline(im).save(f'{OUT}{name}_{bad}.png')
stone=lambda b:(78,62,74) if b else (196,184,160)
gold=lambda b:(128,86,48) if b else (232,184,76)
glass=lambda b:(196,24,32) if b else (255,218,110)
def house(k):
    def f(d,r,b):
        c=[(172,70,52),(62,92,150),(112,76,146),(66,116,82),(150,112,52)][k]; c=mix(c,(46,8,16),.6*b)
        bricks(d,18,62,60,44,stone(b),r); box(d,12,74,8,32,stone(b)); box(d,76,74,8,32,stone(b)); box(d,14,104,68,6,mix(stone(b),(0,0,0),.3))
        box(d,66,30,9,28,stone(b)); roof(d,48,22,42,38,c)
        arch(d,40,36,16,22,(30,16,28)); arch(d,43,39,10,16,glass(b)); d.line([48,39,48,55],(30,16,28))
        arch(d,40,82,16,24,(40,22,20)); arch(d,43,85,10,21,(98,58,38)); d.point((50,96),gold(b))
        for x in(24,62):
            arch(d,x,72,10,20,(30,16,28)); arch(d,x+2,74,6,16,glass(b)); d.line([x+5,74,x+5,90],(60,30,40)); d.line([x+2,82,x+8,82],(60,30,40))
        d.rectangle([47,6,49,24],gold(b)); d.rectangle([43,10,53,12],gold(b))
        if b:
            for _ in range(5):
                x,y=r.randint(30,66),r.randint(38,58); d.polygon([(x,y),(x+7,y-3),(x+5,y+6)],(14,4,10))
            gore(d,r,22,(20,62,74,94)); skull(d,45,76); skull(d,14,100); skull(d,74,102)
    return f
def god(d,r,b):
    s=stone(b)
    for i in range(16):
        import math; a=i*math.tau/16; d.line([48+18*math.cos(a),28+18*math.sin(a),48+(30 if i%2 else 25)*math.cos(a),28+(30 if i%2 else 25)*math.sin(a)],gold(b),2)
    d.ellipse([30,10,66,46],outline=gold(b),width=2)
    l,m,sh=tones(s); d.polygon([(48,18),(30,48),(24,94),(72,94),(66,48)],m); d.polygon([(48,18),(30,48),(24,94),(36,94)],l); d.polygon([(48,18),(66,48),(72,94),(60,94)],sh)
    for x in(36,43,54,60):d.line([x,50,x-(48-x)//4,93],sh)
    d.ellipse([39,20,57,40],sh); d.ellipse([42,24,54,39],(20,6,16) if b else (255,250,214))
    box(d,40,54,16,6,s); box(d,18,94,60,8,s); box(d,12,102,72,8,mix(s,(0,0,0),.2))
    if b:
        d.line([44,30,44,48],(170,16,28)); d.line([52,30,52,56],(170,16,28)); gore(d,r,45,(28,48,68,100)); d.polygon([(60,56),(70,50),(68,70)],(14,4,10)); skull(d,22,95); skull(d,66,97); skull(d,56,104)
def gate(d,r,b):
    for x in(2,70):
        bricks(d,x,34,24,74,stone(b),r); roof(d,x+12,8,28,13,(56,14,28) if b else (62,92,150)); arch(d,x+8,48,8,18,glass(b))
    bricks(d,26,36,44,18,stone(b),r); arch(d,26,48,43,60,(30,16,28)); arch(d,30,52,35,56,(64,4,16) if b else (255,238,170))
    if not b:
        for i in range(5):d.line([47,70,32+i*8,107],(255,255,230))
    else:
        for x in range(34,66,7):d.line([x,54,x,r.randint(66,96)],(150,120,120)); skull(d,x-3,r.randint(66,92))
        gore(d,r,30,(28,50,66,96))
    d.ellipse([39,28,56,45],gold(b)); d.ellipse([44,33,51,40],glass(b))
def tree(d,r,b):
    t=(52,34,38) if b else (110,76,52); box(d,43,60,10,46,t); d.polygon([(38,108),(44,96),(52,96),(60,108)],t)
    if not b:
        for _ in range(150):
            x,y=r.gauss(48,15),r.gauss(42,13); d.ellipse([x-6,y-5,x+6,y+5],tones((92,140,74))[0 if x+y<80 else 2 if x+y>104 else 1])
    else:
        def br(x,y,dx,dy,n):
            if n:
                d.line([x,y,x+dx,y+dy],t,n); br(x+dx,y+dy,dx*.6-7,dy*.75,n-1); br(x+dx,y+dy,dx*.6+7,dy*.75,n-1)
        br(48,62,0,-22,4); gore(d,r,9,(20,30,76,60)); d.line([28,38,28,62],(120,100,90)); skull(d,25,62)
def npc(v):
    def f(d,r,b):
        t=b*1.0
        robe=mix([(238,230,206),(198,178,216),(178,202,216),(222,198,170)][v],[(74,28,38),(52,30,64),(36,48,66),(62,40,30)][v],t)
        l,m,sh=tones(robe)
        base=96 if v!=3 else 102
        d.polygon([(48,56),(33,base),(63,base)],m); d.polygon([(48,56),(33,base),(43,base)],l); d.polygon([(48,56),(63,base),(55,base)],sh)
        d.rectangle([33,base,63,base+7],mix(m,(0,0,0),.4))
        skin=mix((226,180,150),(132,146,124),t)
        d.ellipse([40,52,56,70],skin)
        if v in (0,2):
            d.polygon([(48,42),(35,70),(61,70)],sh); d.polygon([(48,45),(40,66),(56,66)],m); d.ellipse([42,56,54,70],mix(skin,(0,0,0),.35))
        else:
            d.ellipse([39,47,57,62],[(96,70,48),(62,48,40),(178,152,98),(50,40,44)][v])
        d.point([(44,61),(51,61)],(26,10,16))
        d.line([34,74,30,88],mix(skin,(0,0,0),.18),3); d.line([62,74,66,88],mix(skin,(0,0,0),.18),3)
        if v==1:
            d.line([48,68,48,96],gold(b),2); d.ellipse([43,64,53,74],gold(b)); d.ellipse([46,67,50,71],mix((255,246,200),(130,8,18),t))
        if v==2:
            d.line([67,56,67,104],(98,72,50),3); d.ellipse([61,48,73,60],gold(b)); d.ellipse([64,51,70,57],mix((255,244,196),(120,8,18),t))
        if v==3:
            d.rectangle([29,70,45,88],(118,90,58)); d.rectangle([31,72,43,86],(232,222,194))
            for y in range(75,86,3):d.line([33,y,41,y],(152,142,122))
        if t>.4:
            for j in range(int(t*5)):d.line([42+j*4,70,41+j*4,84],(142,12,24),2)
            gore(d,r,6,(36,72,60,100))
    return f

def corpse(v):
    def f(d,r,b):
        d.ellipse([12,86,84,110],(78,4,16)); d.ellipse([22,91,72,106],(116,8,22))
        if v==0:
            d.polygon([(30,94),(58,90),(64,102),(34,104)],(70,50,66)); d.line([60,96,78,104],(96,80,86),5)
            for x in(42,47,52):d.arc([x-4,90,x+4,102],180,360,(220,208,180))
            skull(d,24,91); d.line([52,96,66,72],(170,176,190),2); d.line([59,78,68,82],(128,86,48),2)
        elif v==1:
            d.polygon([(26,100),(46,86),(62,92),(58,106),(30,106)],(58,42,70)); d.polygon([(26,100),(40,88),(42,104)],(84,66,98))
            d.ellipse([58,82,72,96],(208,194,166)); d.point([(62,88),(67,88)],(24,8,14)); d.line([61,94,69,94],(122,24,30))
            for x in range(30,52,6):d.line([x,92,x+2,104],(152,20,28),2)
            d.line([24,104,10,96],(196,182,156),4)
        else:
            d.polygon([(22,104),(70,98),(66,108),(26,110)],(44,34,48))
            for x in range(28,64,7):d.line([x,99,x+1,108],(214,202,176),3)
            skull(d,56,92); d.ellipse([30,94,40,102],(196,182,156)); d.line([40,98,52,96],(170,156,132),3)
            for j in range(5):d.line([24+j*9,110,22+j*9,103],(132,10,22),2)
        gore(d,r,11,(16,86,80,104))
    return f

for k in range(5):save(f'house{k}',house(k))
for n,f in dict(god=god,gate=gate,tree=tree).items():save(n,f)
for v in range(4):save(f'npc{v}',npc(v))
for v in range(3):save(f'corpse{v}',corpse(v))
# piso: pedra (s) e relva (g)
for kind,cols in(('s',((176,162,132),(58,42,48))),('g',((96,128,70),(36,24,28)))):
    for b in(0,1):
        for v in range(3):
            r=random.Random(f'{kind}{v}'); c=cols[b]; im=Image.new('RGBA',(40,22),mix(c,(0,0,0),.25)+(255,)); d=D.Draw(im)
            if kind=='s':
                for j in range(0,22,7):
                    for i in range(-(j%2)*5,40,10):
                        m=mix(c,(0,0,0),r.random()*.15); d.rectangle([i+1,j+1,i+8,j+5],m); d.line([i+1,j+1,i+7,j+1],tones(m)[0])
            else:
                d.rectangle([0,0,39,21],c)
                for _ in range(80):
                    x,y=r.randrange(40),r.randrange(22); d.line([x,y,x,y-r.randint(0,2)],tones(c)[r.choice((0,2,2))])
            if b and v:
                for _ in range(v*5):
                    x,y=r.randrange(40),r.randrange(22); d.ellipse([x-2,y-1,x+3,y+1],(104,6,20))
            im.save(f'{OUT}{kind}{v}_{b}.png')
