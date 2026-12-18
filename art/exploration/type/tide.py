"""Run python3 tide.py to draw the Quill / Manuscript study."""
from draw import draw
from fontTools.ttLib.tables._g_l_y_f import GlyphCoordinates

def tide(glyph, glyphs, metrics, cmap):
    # A shorter inner curl leaves the G open at small sizes.
    glyph('G',712,'M662 639 L595 494 C438 764 158 619 158 345 C158 63 377 -36 506 111 C579 194 535 288 437 284 Q461 197 390 198 C264 206 346 407 683 343 L667 302 L562 306 C789 55 396 -96 192 24 C-127 211 48 804 491 692 Q610 658 662 691Z')
    glyph('M',914,'M12 632 Q76 746 193 675 L178 525 C265 734 435 753 506 535 C713 911 1011 428 782 -7 L755 1 C794 484 660 745 526 459 L508 101 Q506 61 564 67 L566 44 L450 -12 L382 47 C461 663 258 737 176 435 L154 113 Q150 52 224 78 L230 53 Q58 -86 35 72 L65 564 Q70 625 18 607Z')
    glyph('N',689,'M12 641 Q121 748 209 688 L537 145 L547 582 Q550 647 472 640 L475 663 L637 717 L591 -8 H536 L150 587 L136 78 L46 -9 L84 580 Q91 642 17 618Z')
    glyph('o',496,'M26 227 C26 545 475 563 475 244 C475 -83 26 -110 26 227Z M146 258 C146 -18 355 -40 355 209 C355 489 146 487 146 258Z')
    from alphabet import alphabet
    alphabet(glyph)
    # Draw the five long vowels from their plain counterparts.
    glyph('í',266,'M35 411 L194 470 V100 Q194 45 250 78 L256 53 Q186 -12 125 -12 Q73 -12 73 63 V396 L39 387Z')
    for base,accent,x in [('a','á',230),('e','é',204),('í','í',117),('o','ó',233),('u','ú',261),('A','Á',382),('E','É',307),('I','Í',140),('O','Ó',345),('U','Ú',368)]:
        plain = glyphs[cmap[ord(base)]]
        advance = metrics[cmap[ord(base)]][0]
        glyph(accent,advance,f'M{x-75} 539 Q{x-4} 610 {x+38} 758 Q{x+110} 752 {x+157} 710 Q{x+75} 587 {x-47} 520Z')
        g = glyphs[cmap[ord(accent)]]
        if accent.isupper():
            g.coordinates=GlyphCoordinates((a, round(786+(b-520)*.72)) for a,b in g.coordinates)
        g.coordinates.extend(plain.coordinates)
        g.flags.extend(plain.flags)
        g.endPtsOfContours.extend(i+g.endPtsOfContours[0]+1 for i in plain.endPtsOfContours)
        g.numberOfContours+=plain.numberOfContours
        metrics[cmap[ord(accent)]]=(advance,0)
    for code,name in cmap.items():
        g=glyphs[name]
        # Ease the lean from Quill's 0.135 to 0.11.
        g.coordinates=GlyphCoordinates((round(.984*x-.023*y),y) for x,y in g.coordinates)
        gap={' ':20,'N':33,'G':2,'M':10,'r':7,'i':18,'í':17,'l':18,'e':8}.get(chr(code),12)
        metrics[name]=(round(.984*metrics[name][0])+gap,min((x for x,y in g.coordinates),default=0))

if __name__=='__main__':
    draw('Quill','Tide',tide)
