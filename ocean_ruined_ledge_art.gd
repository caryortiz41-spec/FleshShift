extends Node2D
## Weathered sea-stone cladding on the *actual* Ocean ledge rectangles.
## Fully cosmetic; no PhysicsBody2D, collision shape, or gameplay state.
var surfaces:Array[Rect2]=[]
var elapsed:float=0.0

func configure(rectangles:Array)->void:
    name="OceanRuinedLedges"
    z_index=-3
    surfaces.clear()
    for rect in rectangles:
        surfaces.append(rect)

func _process(delta:float)->void:
    elapsed+=delta
    queue_redraw()

func _draw()->void:
    for rect in surfaces:
        _paint_ledge(rect)

func _paint_ledge(rect:Rect2)->void:
    var lip:float=minf(7.0,rect.size.y)
    draw_rect(rect,Color("143c4d"))
    draw_rect(Rect2(rect.position,Vector2(rect.size.x,lip)),Color("477b86"))
    draw_line(rect.position+Vector2(0,1),Vector2(rect.end.x,rect.position.y+1),
        Color("a7dbe0",.87),2.0,true)
    # Inset blocks of drowned carved stone, all contained inside the ledge.
    var blocks:int=maxi(1,int(ceil(rect.size.x/62.0)))
    for i in range(blocks):
        var left:float=rect.position.x+i*62.0
        var right:float=minf(left+62.0,rect.end.x)
        if right-left<5.0:continue
        var mid:float=(left+right)*.5
        var start_y:float=rect.position.y+lip
        var bottom:float=rect.end.y-1.0
        if start_y>=bottom:continue
        draw_colored_polygon(PackedVector2Array([
            Vector2(left+1,start_y),Vector2(right-1,start_y),
            Vector2(right-4,bottom),Vector2(left+3,bottom)
        ]),Color("245162" if i%3==0 else "1c4759"))
        draw_line(Vector2(right-2,start_y+1),Vector2(right-3,bottom),
            Color("78b4b9",.3),1.3,true)
        var y:float=minf(start_y+3.0,bottom)
        # Runes in the original carved stone, not floating on the water.
        var shine:float=.68+.32*sin(elapsed*1.25+i*1.4+rect.position.y*.003)
        draw_arc(Vector2(mid,y+2),minf(11.0,(right-left)*.25),
            PI*.1,PI*.9,16,Color(.45,.96,.83,.30*shine),1.6,true)
        draw_circle(Vector2(mid,y+2),2.0,Color(.65,1,.88,.26*shine))
    # Shallow raised barnacle detail on the top edge remains inside the
    # physical platform; even narrow 18px steps remain safely readable.
    for j in range(int(rect.size.x/42.0)):
        var x:float=rect.position.x+21.0+j*42.0
        var y:float=rect.position.y+minf(4.0,lip*.5)
        draw_circle(Vector2(x,y),3.0,Color("163846",.8))
        draw_arc(Vector2(x,y),2.4,PI,TAU,14,Color("c4e7d4",.42),1,true)
