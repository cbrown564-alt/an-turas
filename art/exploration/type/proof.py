from PIL import Image, ImageDraw, ImageFont
faces=['Quill','Haven','Gaelic','Manuscript']
img=Image.new('RGB',(1580,800),'#f6f2e8')
p=ImageDraw.Draw(img)
for i,f in enumerate(faces):
    y=i*200
    p.text((40,y+22),str(i+1)+'   /   '+f,font=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial Bold.ttf',24),fill='#8A5327')
    for x,size,s in [(36,119,'Gráinne Ní Mháille'),(1080,109,'An Turas')]:
        p.text((x,y+156),s,font=ImageFont.truetype(f+'.ttf',size),anchor='ls',fill='#102E38')
    p.line((40,y+199,1540,y+199),fill='#cec6b5',width=2)
img.save('hands.png')
