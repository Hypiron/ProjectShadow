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
def save(name,fn):
    for bad in(0,1):
        r=random.Random(name); im=Image.new('RGBA',(96,112)); d=D.Draw(im); fn(d,r,bad); outline(im).save(f'{OUT}{name}_{bad}.png')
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
def npc(d,r,b):
    c=(92,40,52) if b else (228,218,190); l,m,s=tones(c)
    d.polygon([(48,70),(37,106),(59,106)],m); d.polygon([(48,70),(37,106),(44,106)],l); d.polygon([(48,70),(59,106),(53,106)],s)
    d.ellipse([39,60,57,80],m); d.ellipse([43,65,53,77],(136,150,126) if b else (226,176,146)); d.point([(46,70),(50,70)],(20,6,12)); d.line([41,86,55,86],gold(b),2)
    if b:gore(d,r,8,(42,72,54,100))
def corpse(d,r,b):
    d.ellipse([14,88,82,110],(84,4,18)); d.ellipse([24,93,70,106],(120,8,22))
    d.polygon([(30,94),(58,90),(64,102),(34,104)],(70,50,66)); d.line([60,96,78,104],(96,80,86),5); d.line([34,94,18,88],(150,140,120),4)
    for x in(42,47,52):d.arc([x-4,90,x+4,102],180,360,(220,208,180))
    skull(d,24,91); d.line([52,96,66,72],(170,176,190),2); d.line([59,78,68,82],(128,86,48),2); gore(d,r,9,(20,90,76,102))
for k in range(5):save(f'house{k}',house(k))
for n,f in dict(god=god,gate=gate,tree=tree,npc=npc,corpse=corpse).items():save(n,f)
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
