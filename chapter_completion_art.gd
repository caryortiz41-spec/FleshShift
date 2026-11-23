extends Control
## Decorative, non-interactive chapter completion overlay. No navigation logic.
const CHAPTER_COLORS:=[
    Color("e08ba6"),Color("cbb5e4"),Color("88e9f2"),Color("a6e991"),
    Color("b5a2ed"),Color("b5cbeb"),Color("e5b878"),Color("a9e5fa"),
    Color("ffd1de"),Color("afc9b9"),Color("ffa978"),Color("d0b4f1")
]
var chapter:int=0
var elapsed:float=0.0

func configure(index:int)->void:
    chapter=clampi(index,0,CHAPTER_COLORS.size()-1)
    name="ChapterCompletionArt"
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    process_mode=Node.PROCESS_MODE_ALWAYS
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(delta:float)->void:
    elapsed+=delta
    queue_redraw()

func _draw()->void:
    var w:float=size.x
    var h:float=size.y
    if w<40 or h<40:return
    var color:Color=CHAPTER_COLORS[chapter]
    var breathe:float=.72+.28*sin(elapsed*.65)
    # Fine corner filigree never enters the central completion text region.
    for corner in [Vector2(35,35),Vector2(w-35,35),Vector2(35,h-35),Vector2(w-35,h-35)]:
        var dir_x:float=1.0 if corner.x<w*.5 else -1.0
        var dir_y:float=1.0 if corner.y<h*.5 else -1.0
        draw_line(corner,corner+Vector2(dir_x*110,0),Color(color,.48*breathe),2.5,true)
        draw_line(corner,corner+Vector2(0,dir_y*79),Color(color,.48*breathe),2.5,true)
        draw_circle(corner,4,Color(color,.62*breathe))
        draw_arc(corner+Vector2(dir_x*18,dir_y*18),18,0,TAU,36,
            Color(color,.22*breathe),1.7,true)
    # Small chapter emblem, kept above the readable message block.
    var crest:Vector2=Vector2(w*.5,65)
    draw_arc(crest,32,PI*.13,PI*1.87,47,Color(color,.42*breathe),2.2,true)
    draw_arc(crest,23,PI*1.12,PI*2.88,47,Color(color,.24*breathe),2,true)
    for spoke in range(6):
        var a:float=float(spoke)*TAU/6.0+elapsed*.095
        var tip:Vector2=crest+Vector2.from_angle(a)*25
        draw_circle(tip,2.4,Color(color,.48*breathe))
    # Two separate edge strands sway rather than obscuring center typography.
    for side in [0,1]:
        var x:float=22 if side==0 else w-22
        for i in range(7):
            var y:float=150+float(i)*49
            var offset:float=sin(elapsed*.5+float(i)*.8+side)*4
            draw_line(Vector2(x,y),Vector2(x+offset,y+25),
                Color(color,.13+.08*breathe),1.5,true)
    # Faint footline: one element for each chapter, never a completion counter.
    var line_y:float=h-61
    draw_line(Vector2(w*.22,line_y),Vector2(w*.78,line_y),Color(color,.18*breathe),1.5,true)
    for i in range(12):
        var x:float=w*.32+float(i)*w*.36/11.0
        draw_circle(Vector2(x,line_y),2.2 if i==chapter else 1.3,
            Color(color,(.68 if i==chapter else .19)*breathe))
