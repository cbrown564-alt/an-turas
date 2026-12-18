"""Build a local type comparison from the opening template and county geometry."""
from pathlib import Path
import json

html=Path('index.html').read_text()
portrait=html.split('<section>')[1].split('</section>')[0]
html=html.split('</style>')[0].replace('Opening type studies','Tide screen studies')
maps=json.loads(Path('../../../ios/AnTuras/Resources/county-boundaries.json').read_text())

def project(lon,lat):
    return ((lon*.594823+6.180348)/3.89209,(-lat+55.36582)/3.89209)

paths=[]
for county in maps['counties']:
    d=''
    for ring in county['rings']:
        if len(ring)<3: continue
        d+='M'+' '.join('%d,%d'%(round(x*2000),round(y*2000)) for x,y in map(lambda p:project(*p),ring))+'Z'
    paths.append('<path d="'+d+'" fill="'+('#217a6b' if county['en']=='Mayo' else '#d6e0c7')+'"/>')

def screen(near):
    h=312 if near else 374
    scale=(h-32)*(5.6 if near else 1)
    x,y=project(-9.74,53.84)
    dx=201-scale*(x if near else .37595)
    dy=h/2-y*scale if near else 16
    px,py=dx+x*scale,dy+y*scale
    ex,ey=max(72,px-108),py-(12 if near else 78)
    title='Rockfleet' if near else 'Her son was in prison.'
    label='Clew Bay' if near else 'Maigh Eo'
    context='COUNTY MAYO' if near else 'IRELAND'
    prose='On the shore of Clew Bay, a castle gave Gráinne’s household shelter and a way out to sea.' if near else 'Her brother was being held too. Back on the Mayo coast, her livelihood was at risk.'
    more='<div class="listen">▶　farraige · sea</div>' if near else ''
    action='Learn Irish at Rockfleet' if near else 'Explore Mayo'
    end='<div class="story">Read the story without exercises</div>' if near else ''
    return f"""<section class="map"><div class="nav"><span>‹</span><small>{context}</small><span style="width:5cqw"><svg viewBox="0 0 24 24" stroke="currentColor" fill="none" stroke-width="2"><circle cx="10" cy="10" r="7.5"/><path d="M16 16L22 22"/></svg></span></div>
    <svg class="atlas" viewBox="0 0 402 {h}"><g transform="translate({dx} {dy}) scale({scale/2000})" stroke="#183a39" stroke-width="{1400/scale}"><use href="#land"/></g>
    <g stroke="#ffd68c" fill="none" stroke-width="1.5"><path d="M{px} {py}L{ex} {ey}"/><circle cx="{px}" cy="{py}" r="11"/><circle cx="{px}" cy="{py}" r="5" fill="#ffd68c"/></g>
    <text x="{ex}" y="{ey-12}" text-anchor="middle" fill="white">{label}</text></svg>
    <footer><div class="name">{title}</div>{more}<p>{prose}</p><div class="follow">{action}　→</div>{end}</footer></section>"""

style="""
article{--title:Tide;--mark:Tide}
body.plainLabels .atlas text{font-family:ui-serif,Georgia,serif;font-weight:600;letter-spacing:-.017em}
body.original article{--title:ui-serif,Georgia,serif;--mark:ui-serif,Georgia,serif}
.original :is(.brand,.name,.atlas text){font-weight:600;letter-spacing:-.017em}
header{max-width:1656px}input{accent-color:#10323c}
.map{background:#10323c;text-align:center}
.map:before,.lesson:before{display:none}
.nav{display:flex;align-items:center;justify-content:space-between;padding:17cqw 7cqw 4cqw;font-size:9cqw}
.atlas{width:100%;background:linear-gradient(90deg,#ffffff18 1px,transparent 1px) center /11.94cqw 100%,linear-gradient(#ffffff18 1px,transparent 1px) 0 0/100% 11.94cqw;mask-image:linear-gradient(transparent,#000 6%,#000 94%,transparent)}
.atlas text{font:21px var(--title);paint-order:stroke;stroke:#09212a80;stroke-width:2;filter:drop-shadow(0 1px 3px black)}
.map .listen{justify-content:center}.map footer{gap:3cqw}.atlas{max-height:92cqw}.map:has(.story) .atlas{max-height:77cqw}
.story{font-weight:600;font-size:3.6cqw;margin:1.2cqw 0}
.lesson{background:#ecede7;color:#23281f;font-size:4.23cqw}
.bar{display:flex;justify-content:space-between;padding:15cqw 5cqw 3cqw;font-size:7cqw}
.track{margin:0 5% 4%;height:1.5cqw;background:linear-gradient(to right,#166535 10%,#cccec5 10%);border-radius:3px}
.castle{height:60cqw;background:linear-gradient(transparent 46%,#000b),url(../../../ios/AnTuras/Assets.xcassets/mayo-rockfleet-sea-surge.imageset/mayo-rockfleet-sea-surge.jpeg) center/cover;color:white;display:flex;flex-direction:column;justify-content:flex-end;gap:1cqw;padding:4cqw 5cqw}
.word{margin:4cqw 5cqw;display:grid;gap:3.2cqw;color:#50584c}
.word .name{font-size:8.46cqw;color:#23281f}
.word p{display:flex;gap:2cqw;line-height:5.6cqw;border-top:1px solid #d1d4cb;padding-top:4cqw}
.word p:before{content:'✓';color:#50704a}
.replay{display:flex;align-items:center;color:#506449;font-weight:600;gap:3cqw}
.replay span{border:1px solid #d1d4cb;border-radius:50%;background:#f7f7f2;padding:4cqw}
.replay aside{margin-left:auto}
.lesson .follow{position:absolute;left:5%;right:5%;bottom:5.6%;color:white;background:#23281f}
.note{max-width:1656px;margin:24px auto 0;font-size:14px;line-height:1.5}
</style>"""
lesson="""<section class="lesson"><div class="bar"><span>‹</span><span>☰</span></div><div class="track"></div>
<div class="castle">Rockfleet · your first Irish word<aside>Generated illustration</aside></div>
<div class="word"><div class="name" lang="ga">Caisleán</div><div>castle</div>
<div class="replay"><span>▶</span> Listen again <aside>∿ Slow</aside></div>
<p>Caisleán means castle. Boats could come close to its walls at Rockfleet.</p></div>
<div class="follow">Continue</div></section>"""
html+=style+"""<header><b>An Turas　 /　 Display type</b>
<button aria-pressed="true">Tide</button><button aria-pressed="false">System serif</button>
<label><input type="checkbox" id="labels" onchange="document.body.classList.toggle('plainLabels',this.checked)"> System map labels</label>
<label>Size <input aria-label="Heading size" type="range" min="85" max="120" value="100" step="5"> <output>100%</output></label></header>
<svg width="0" height="0" style="position:absolute"><defs><g id="land">"""+''.join(paths)+'</g></defs></svg><main>'
for title,screen_html in zip(['The opening','Ireland','Clew Bay','First Irish'],['<section>'+portrait+'</section>',screen(False),screen(True),lesson]):
    html+=f'<article><h2>{title}</h2>{screen_html}</article>'
html+='</main><div class="note">Typography preview · The app controls are illustrative. '+ ' '.join(s['attribution'] for s in maps['sources'])+'</div>'
html+="""<script>
const buttons=[...document.querySelectorAll('button')]
buttons.forEach((b,i)=>b.onclick=()=>{
 document.body.classList.toggle('original',i===1)
 buttons.forEach((e,k)=>e.ariaPressed=String(k===i))
})
const size=document.querySelector('input[type=range]')
size.oninput=()=>{
 document.querySelector('output').textContent=size.value+'%'
 document.querySelectorAll('.name').forEach(n=>n.style.fontSize=(n.closest('.lesson')?8.46:10.945)*size.value/100+'cqw')
}
</script></html>"""
Path('screens.html').write_text(html)
