from PIL import Image,ImageDraw,ImageFont
im=Image.new('RGB',(1480,1270),'#f4f1e7')
p=ImageDraw.Draw(im)
def line(s,x,y,size,spacing=0,color='#10323c'):
    f=ImageFont.truetype('Tide.ttf',size)
    for c in s:
        p.text((x,y),c,font=f,anchor='ls',fill=color)
        x+=f.getlength(c)+spacing
    if x>1470: print(s,x)
line('Tide',56,150,150)
line('An Turas',990,150,100)
for y in [196,765]:p.line((60,y,1420,y),fill='#b9b3a4',width=2)
for i,s in enumerate(['ABCDEFGHIJKLM','NOPQRSTUVWXYZ','abcdefghijklm','nopqrstuvwxyz']):
    line(s,55,321+i*131,120,16 if i<2 else 34)
line('Á É Í Ó Ú    á é í ó ú',52,904,118,8,'#99612c')
line('Gráinne Ní Mháille',55,1052,84)
line('Rockfleet',890,1052,84)
line('0123456789   ·   1593   “Éire”   &   …   ?',55,1202,85)
im.save('alphabet.png')
