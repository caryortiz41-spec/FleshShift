extends Node2D
## The cupcake spits out a harmless pile of sparkling sugar.
var age:=0.0
var lifetime:=2.0
func _process(delta:float)->void:
    age+=delta
    if age>=lifetime:
        queue_free()
        return
    queue_redraw()
func _draw()->void:
    var alpha:float=1.0-smoothstep(1.3,lifetime,age)
    var mound:=Color(1,.96,.83,.94*alpha)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-38,0),Vector2(-29,-11),Vector2(-18,-13),
        Vector2(-10,-27),Vector2(0,-31),Vector2(14,-21),
        Vector2(23,-17),Vector2(38,0)
    ]),mound)
    draw_arc(Vector2(0,-1),37,PI,TAU,32,Color(.98,.81,.88,.7*alpha),3,true)
    for i in range(32):
        var x:float=fposmod(float(i)*23.7,70.0)-35
        var y:float=-float(i%6)*3.9-4
        if absf(x)<35.0-absf(y)*.6:
            draw_circle(Vector2(x,y),1.2+float(i%3)*.5,
                Color(1,1,.94,.86*alpha))
    # A few crystals arc outward and fall when first spat out.
    if age<.8:
        for i in range(14):
            var direction:float=-1 if i%2 else 1
            var speed:float=50+float(i%5)*23
            var x:float=direction*speed*age
            var y:float=-38-float(i%4)*15+age*age*165
            draw_circle(Vector2(x,y),2+float(i%3),Color(1,.92,.86,(1-age/.8)*.95))
