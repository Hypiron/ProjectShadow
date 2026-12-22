"""Pillow atlas check. Run from the folder containing Nadir."""
from PIL import Image
import hashlib
from pathlib import Path
owners={}
for job in range(6):
 margin=128
 for sheet in range(3):
  im=Image.open('Nadir/art/turn%d_%d.png'%(job,sheet))
  assert im.size==(4096,4096)
  for action in range(4):
   for frame in range(16):
    poses=set()
    for direction in range(16):
     slot=action*256+direction*16+frame
     x=slot%32*128
     y=slot//32*128
     tile=im.crop((x,y,x+128,y+128))
     a,b,c,d=tile.getbbox()
     margin=min(margin,a,b,128-c,128-d)
     sig=hashlib.sha256(tile.tobytes()).digest()
     assert owners.setdefault(sig,job)==job
     poses.add(sig)
    assert len(poses)==16,(job,sheet,action,frame)
 assert margin>1,(job,margin)
 print('Class',job, 'minimum transparent border',margin)
print('PASS 18432 frames; 16 directions per pose, no identical sprite across classes.')
