extends Node2D
## A stitched marionette quilt wrapped exactly over World II's real platforms.
## Pure low-z decorative paint; never spans pits or adds physics bodies.
var surfaces:Array[Rect2]=[]
var clock:float=0.0
const PATCH_COLORS=[Color("6f506b"),Color("79596e"),Color("684b67"),Color("8b6278")]
func configure(rects:Array)->void:
    name="ToyboxPatchworkFinish"
    z_index=-3
    surfaces.clear()
    for rect in rects:surfaces.append(rect)
func _process(delta:float)->void:
    clock+=delta
    queue_redraw()
func _draw()->void:
    for rect in surfaces:
        _draw_patchwork(rect)
func _draw_patchwork(rect:Rect2)->void:
    draw_rect(rect,Color("3c2b44"))
    var lip:float=minf(12.0,rect.size.y)
    draw_rect(Rect2(rect.position,Vector2(rect.size.x,lip)),Color("af8c9d"))
    draw_line(rect.position+Vector2(0,1),Vector2(rect.end.x,rect.position.y+1),Color("ffe1c0"),2.5,true)
    var count:int=maxi(1,int(ceil(rect.size.x/76.0)))
    for patch in range(count):
        var x0:float=rect.position.x+patch*76.0
        var x1:float=minf(x0+76.0,rect.end.x)
        var top:float=rect.position.y+lip
        var bottom:float=rect.end.y-1.0
        if bottom<=top:continue
        draw_colored_polygon(PackedVector2Array([
            Vector2(x0,top),Vector2(x1,top),
            Vector2(x1,bottom),Vector2(x0,bottom)
        ]),PATCH_COLORS[patch%PATCH_COLORS.size()])
        # Curved felt seam and hand-stitched crosses, confined to this patch.
        draw_line(Vector2(x0,top+2),Vector2(x0,bottom),Color("e6b0b1",.32),2,true)
        if bottom-top>24:
            var middle:float=(x0+x1)*.5
            var y:float=minf(top+34.0,bottom-10.0)
            draw_arc(Vector2(middle,y),minf(27.0,(x1-x0)*.39),.12,PI-.12,22,
                Color("d8a4c0",.23),2.4,true)
            var breath:float=.75+.25*sin(clock*1.25+patch*1.3+rect.position.x*.002)
            draw_circle(Vector2(middle,y-7),6.0,Color(.88,.64,.76,.13*breath))
            draw_circle(Vector2(middle,y-7),2.5,Color(.99,.79,.85,.26*breath))
        for stitch in range(3):
            var sx:float=x0+12.0+stitch*19.0
            if sx>=x1-5:continue
            var sy:float=minf(top+7.0,bottom-3.0)
            draw_line(Vector2(sx-3,sy-2),Vector2(sx+3,sy+2),Color("f2caaf",.42),1.5,true)
            draw_line(Vector2(sx-3,sy+2),Vector2(sx+3,sy-2),Color("f2caaf",.42),1.5,true)
