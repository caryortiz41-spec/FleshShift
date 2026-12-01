extends Node2D
## Foreground-depth paint on actual World I collision surfaces, no physics.
## Renders behind characters and telegraphs; gaps remain completely empty.
var surfaces:Array[Rect2]=[]
var elapsed:float=0.0

func configure(platforms:Array)->void:
    surfaces.clear()
    for platform in platforms:
        surfaces.append(platform)
    name="LivingPlatformFinish"
    z_index=-3

func _process(delta:float)->void:
    elapsed+=delta
    queue_redraw()

func _draw()->void:
    for rect in surfaces:
        _paint_surface(rect)

func _paint_surface(rect:Rect2)->void:
    # The base pigment and three bands stay strictly INSIDE each real
    # platform. These never bridge the two expanded traversal gaps.
    draw_rect(rect,Color("271626"))
    var lip:float=minf(12.0,rect.size.y)
    draw_rect(Rect2(rect.position,Vector2(rect.size.x,lip)),Color("67384e"))
    draw_rect(Rect2(rect.position+Vector2(0,lip-3),
        Vector2(rect.size.x,minf(3.0,rect.size.y))),Color("a4596e"))
    draw_line(rect.position+Vector2(0,1),
        rect.position+Vector2(rect.size.x,1),Color("ec9ca5"),2,true)
    # Fine muscular seams grow into the tissue below the walkable edge.
    # Limit length for raised 18px platforms, too, so nothing extends into
    # the jump route, other platforms or the pit regions.
    var count:int=maxi(1,int(rect.size.x/67.0))
    for index in range(count):
        var x:float=rect.position.x+minf(22.0+index*67.0,rect.size.x-5.0)
        var depth:float=minf(rect.size.y-15.0,20.0+float(index%3)*12.0)
        var start:Vector2=Vector2(x,rect.position.y+lip)
        var tip:Vector2=start+Vector2(8.0+float(index%2)*7.0,maxf(1.0,depth))
        tip.x=minf(tip.x,rect.end.x-1.0)
        tip.y=minf(tip.y,rect.end.y-1.0)
        draw_line(start,tip,Color("b65e76",.42),2,true)
        var pulse:float=.56+.44*sin(elapsed*1.7+float(index)*.9+rect.position.x*.006)
        var nodule:Vector2=Vector2(x,rect.position.y+lip*.42)
        draw_circle(nodule,4.5,Color(.98,.42,.54,.08+.10*pulse))
        draw_circle(nodule,1.7,Color(1,.68,.69,.24+.32*pulse))
    # Thin repeating edge fibers keep the readable platform rim continuous.
    for mark in range(int(rect.size.x/29.0)):
        var xx:float=rect.position.x+14.0+mark*29.0
        var length:float=4.0+float(mark%3)*1.5
        draw_line(Vector2(xx,rect.position.y+3),
            Vector2(xx+3,rect.position.y+minf(lip-1.0,length+3)),
            Color("d47a88",.27),1.2,true)
