from PIL import Image, ImageDraw, ImageFont
im=Image.new('RGB',(1480,620),'#0c2731')
p=ImageDraw.Draw(im)
def line(x,y,t,size,color='#f6f2e8'):
    p.text((x,y),t,font=ImageFont.truetype('Tide.ttf',size),fill=color,anchor='ls')
line(57,189,'Gráinne Ní Mháille',171)
p.line((66,254,1406,254),fill='#496069',width=2)
line(61,412,'An Turas',145)
line(772,412,'á é í ó ú',142,'#f6d396')
line(65,554,'Gráinne Ní Mháille     An Turas',90)
im.save('tide.png')
