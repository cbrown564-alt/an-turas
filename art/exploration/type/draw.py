"""An Turas display studies. Run with fonttools and skia-pathops."""
from pathlib import Path
import pathops
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.svgLib.path import parse_path
from fontTools.ttLib import TTFont

def draw(face, study=None, refine=None):
    index = ['Headland', 'Quill', 'Press'].index(face)
    pen = face == 'Quill'
    block = face == 'Press'
    cut = face == 'Headland'
    w, hair, height = {'Headland':(103,42,462),'Quill':(121,46,456),'Press':(166,86,505)}[face]
    H = height
    glyphs, metrics, cmap = {}, {}, {}
    def glyph(c,width,*parts):
        shape = pathops.Path()
        for part in parts:
            p = pathops.Path()
            parse_path(part,p.getPen())
            shape = pathops.op(shape,p,pathops.PathOp.UNION)
        tt = TTGlyphPen(None)
        scale = .905 if block else .97 if pen else 1
        shape.draw(TransformPen(Cu2QuPen(tt,0.8), (scale,0,.135 if pen else 0,1,0,0)))
        g = tt.glyph()
        name = 'uni%04X'%ord(c) if c else '.notdef'
        if c: cmap[ord(c)] = name
        glyphs[name] = g
        metrics[name] = (round(width*scale),min((x for x,y in g.coordinates), default=0))
    def stem(x,h,top=True):
        r = x+w
        if pen:
            return f'M{x-38} {h-45} L{r} {h+14} V100 Q{r} 45 {r+56} 78 L{r+62} 53 Q{r-8} -12 {x+52} -12 Q{x} -12 {x} 63 V{h-60} L{x-34} {h-69} Z'
        if block:
            return f'M{x-34} {h-14} L{r} {h} V69 L{r+34} 57 V0 H{x-36} V59 L{x} 69 V{h-75} L{x-34} {h-70}Z'
        return f'M{x-56} {h-20} L{r} {h+13} V128 Q{r} 30 {r+57} 9 V0 H{x-57} V9 Q{x} 30 {x} 128 V{h-56} L{x-56} {h-33} Z'
    def cap(x):
        r=x+w
        if block: return f'M{x-37} 700 H{r+38} V635 L{r} 626 V75 L{r+38} 64 V0 H{x-37} V65 L{x} 76 V625 L{x-37} 636Z'
        if pen: return f'M{x-60} 654 L{r} 714 V115 Q{r} 54 {r+46} 45 L{x+25} -12 Q{x} 12 {x} 82 V634 H{x-60} Z'
        return f'M{x-70} 700 H{r+70} V690 Q{r} 661 {r} 566 V134 Q{r} 39 {r+70} 10 V0 H{x-70} V10 Q{x} 39 {x} 134 V566 Q{x} 661 {x-70} 690 Z'
    dot = ['M64 615 L131 680 L197 615 L131 550Z','M53 607 L136 692 L214 627 L130 545Z','M51 560 V705 H212 V560Z'][index]
    def fada(x):
        return [f'M{x-44} 545 L{x+56} 732 L{x+153} 732 L{x-10} 545Z',
                f'M{x-60} 534 Q{x+4} 592 {x+60} 732 L{x+161} 695 Q{x+59} 578 {x-32} 525Z',
                f'M{x-87} 562 L{x-4} 731 H{x+170} L{x+3} 562Z'][index]
    glyph('',500,'M60 0V690H440V0Z M110 50H390V640H110Z')
    glyph(' ',215)
    glyph('i',w+145,stem(73,H),dot)
    glyph('í',w+145,stem(73,H),fada(73+w//2))
    glyph('l',w+145,stem(73,722))
    shoulder = [
        'M144 340 Q220 474 328 474 Q467 474 467 302 V115 Q467 30 522 9 V0 H308 V9 Q364 31 364 110 V282 Q364 399 273 399 Q198 399 144 295Z',
        'M142 282 Q237 463 368 470 Q491 480 465 284 L442 117 Q429 34 503 84 L513 59 Q456 -10 376 -10 Q303 -10 320 106 L345 287 Q362 385 298 385 Q233 385 146 215Z',
        'M178 350 Q234 521 385 518 Q532 518 532 331 V68 L564 57 V0 H335 V62 L366 71 V311 Q366 400 306 400 Q254 400 193 290Z'][index]
    for c,h in [('n',H),('h',722)]:
        glyph(c,585 if block else 538,stem(73,h),shoulder)
    glyph('r', [376,378,425][index],stem(73,H),[
        'M148 293 Q254 535 363 456 L333 340 Q237 405 158 224Z',
        'M146 243 Q267 509 361 469 L338 338 Q263 387 151 169Z',
        'M192 291 Q246 527 406 512 V335 Q270 354 206 219Z'][index])
    a=[
        'M58 356 Q153 474 263 474 Q398 474 398 326 V111 Q398 38 468 58 L474 39 Q347 -69 305 53 Q238 -12 151 -12 Q27 -12 27 106 Q27 209 294 269 V323 Q294 423 221 423 Q154 423 133 316Z M294 226 Q130 191 130 121 Q130 49 197 49 Q251 49 294 96Z',
        'M350 459 L436 484 L409 121 Q401 43 470 86 L481 60 Q356 -64 301 21 L291 88 Q219 -11 133 -11 Q16 -11 20 169 Q26 438 290 468Z M304 392 Q140 436 141 178 Q140 71 199 71 Q247 71 289 159Z',
        'M39 440 Q144 522 289 518 Q471 518 471 341 V70 L508 56 V0 H330 L313 53 Q256 -12 160 -12 Q23 -12 23 130 Q23 289 305 297 V336 Q305 434 196 414 L163 339 H39Z M305 217 Q181 212 181 140 Q181 83 235 83 Q277 83 305 123Z'][index]
    for c in 'aá':
        glyph(c,528 if block else 487,a,fada(246) if c=='á' else '')
    glyph('e',[456,443,516][index],[
        'M422 266 H136 C131 40 302 14 418 137 L436 119 C333 -101 24 -37 24 211 C24 532 426 566 422 266Z M137 306 L317 314 C316 481 156 473 137 306Z',
        'M146 161 C164 29 282 56 396 158 L412 135 C275 -84 18 -56 18 183 C18 433 303 546 391 427 Q490 281 146 161Z M142 202 C335 291 328 426 254 418 Q148 404 142 202Z',
        'M487 212 H192 Q195 28 445 148 L483 83 Q396 -11 253 -11 Q20 -11 20 243 Q20 518 274 518 Q502 518 487 212Z M191 297 H330 Q330 432 269 432 Q199 432 191 297Z'][index])
    glyph('G',[716,704,735][index],[
        'M631 515 H616 C500 783 155 702 155 360 C155 127 322 -20 510 62 V225 Q510 288 404 310 V320 H690 V310 Q616 293 616 227 V57 C331 -103 32 32 32 332 C32 654 346 790 617 672Z',
        'M610 485 Q428 771 251 587 C101 414 144 38 388 47 Q443 47 475 76 V253 Q454 308 369 277 L362 301 Q477 403 651 361 L611 311 V80 L655 56 Q475 -36 283 0 C-90 81 -28 666 411 718 Q563 725 652 644Z',
        'M669 469 H527 L490 597 C307 650 222 523 222 339 Q222 53 485 100 V243 L386 260 V341 H704 V264 L659 246 V36 C294 -90 27 36 27 338 Q27 725 433 716 Q567 716 669 672Z'][index])
    thin=91 if block else 54
    glyph('N',700,cap(87) if block else ('M17 700H161L140 618V125Q140 30 214 10V0H16V10Q86 30 86 125V605Z' if cut else 'M21 658 L120 700 H164 L144 90 L63 -15 L94 600Z'),
          f'M{120 if pen else 99} 700 H{87+w} L563 {w+5} V700 H{563+thin} V{-9 if not block else 0} H{503 if block else 587} Z',
          'M493 700H687V690Q616 664 616 585L563 520V579Q563 667 493 690Z' if cut else 'M471 700 H689 V628 H493Z' if block else 'M484 660 L617 716 V578 H563Z')
    glyph('M',900 if block else 865,
          'M14 700 H197 L438 169 L666 700 H744 L445 -9 H414 L137 578 V132 Q137 30 206 10 V0 H15 V10 Q83 31 83 132 V578 Q83 669 14 690Z' if cut else
          'M23 642 Q153 767 222 677 L425 167 L655 694 L787 714 L420 -8 H375 L152 554 L132 75 L32 -12 L96 568 Q105 638 23 616Z' if pen else
          'M32 700 H262 L448 217 L627 700 H751 L484 0 H354 L176 478 V77 L223 62 V0 H26 V62 L80 76 V620 L32 636Z',
          cap(659 if block else 666) if not pen else "M666 646 L787 714 V115 Q787 54 833 45 L691 -12 Q666 12 666 82Z")
    # Wordmark
    glyph('A',722,[
        'M9 0V10 Q64 25 112 143 L348 714 H372 L618 111 Q648 31 710 10 V0 H443 V10 Q536 23 495 124 L343 530 L183 125 Q146 23 240 10 V0Z',
        'M-28 15 Q34 36 89 148 L370 710 L438 737 L604 119 Q621 52 685 83 L690 58 Q548 -54 503 22 L356 556 L145 103 Q119 24 36 -15Z',
        'M12 0V66 L67 77 L270 702 H473 L659 78 L715 65 V0 H398 V65 L462 78 L337 559 L193 78 L254 65 V0Z'][index],
        ['M193 251H489V205H176Z','M166 233L493 279V216L153 185Z','M159 270H515V176H159Z'][index])
    glyph('T',660,cap(330-w//2) if not pen else 'M270 681 H391 V115 Q391 54 437 45 L295 -12 Q270 12 270 82Z',[
        'M32 716 Q74 700 140 700 H520 Q584 700 628 716 L644 525 H631 Q582 652 495 652 H165 Q72 652 30 525 H16Z',
        'M-15 579 Q21 743 173 721 Q499 684 622 737 Q600 598 458 622 L169 648 Q74 659 5 565Z',
        'M26 700H634V487H535L505 605H155L125 487H26Z'][index])
    glyph('u',580 if block else 535,stem(347 if block else 351,H),[
        'M19 450 L175 475 V169 Q175 61 255 61 Q332 61 383 168 V102 Q289 -13 197 -13 Q72 -13 72 137 V405 L19 436Z',
        'M6 410 Q162 542 187 427 L158 160 Q145 71 207 71 Q283 71 384 257 L378 175 Q264 -12 135 -12 Q15 -12 36 167 L62 357 Q76 425 12 390Z',
        'M21 492 L222 505 V180 Q222 103 275 103 Q333 103 382 214 V112 Q317 -11 196 -11 Q56 -11 56 145 V427 L21 435Z'][index])
    glyph('s',430 if block else 391,[
        'M334 331 H324 C277 481 105 451 111 362 C115 281 367 279 367 133 Q362 -53 41 5 L28 150 H40 C99 -24 280 6 280 102 C280 180 33 194 33 330 Q33 511 334 464Z',
        'M365 410 L297 330 C234 456 111 434 122 365 C136 299 350 275 350 152 C350 -4 130 -63 0 43 L57 128 C135 2 275 20 260 99 C245 177 31 192 31 330 C31 438 238 538 365 410Z',
        'M383 341 H289 L262 415 Q151 442 162 375 C173 322 412 335 412 165 Q412 -59 29 8 V162 H127 L153 85 Q274 65 264 128 C254 196 21 161 21 352 Q21 565 383 492Z'][index])
    if refine:
        refine(glyph, glyphs, metrics, cmap)
        face = study
    elif study:
        from studies import redraw
        face = study
        redraw(study, glyph, glyphs, metrics, cmap)
    fb = FontBuilder(1000,isTTF=True)
    fb.setupGlyphOrder(list(glyphs))
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs)
    fb.setupHorizontalMetrics(metrics)
    ascent = 980 if refine else 900
    fb.setupHorizontalHeader(ascent=ascent,descent=-240)
    family = 'Turas '+face
    fb.setupNameTable(dict(familyName=family,styleName='Regular',fullName=family,psName='Turas'+face,uniqueFontIdentifier=family+' Study 0.1',version='Version 0.100'))
    fb.setupOS2(sTypoAscender=ascent,sTypoDescender=-240,usWinAscent=ascent,usWinDescent=240,sxHeight=H,sCapHeight=700)
    fb.setupPost()
    fb.setupMaxp()
    fb.save(face+'.ttf')
    font=TTFont(face+'.ttf')
    sample='Gráinne Ní Mháille'
    print(face,sum(font['hmtx'][font.getBestCmap()[ord(c)]][0] for c in sample)*.044)

if __name__ == '__main__':
    for face in ['Headland', 'Quill', 'Press']:
        draw(face)
