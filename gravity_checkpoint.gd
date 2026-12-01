extends Node2D
## Shared, biome-specific checkpoint landmark, without gameplay interaction.
const WORLD_COLORS:=[
    Color("d8a4e8"), # Toybox
    Color("caa8ff"), # Gravity
    Color("e2c69d"), # Library
    Color("e7b76a"), # Clockwork
    Color("a6e2f2"), # Mirror
    Color("ffd0e7"), # Sugar
    Color("c0d2c2"), # Graveyard
    Color("ffc38c"), # Forge
    Color("d4b3fa")  # Void
]
var biome:int=1
var activated := false
var clock := 0.0
func _process(delta: float) -> void:
    clock+=delta
    queue_redraw()
func _draw() -> void:
    var float_y:float=sin(clock*2.0)*6.0
    var base:Color=WORLD_COLORS[clampi(biome,0,WORLD_COLORS.size()-1)]
    var light:Color=base.lightened(.32) if activated else base.darkened(.34)
    var core:Vector2=Vector2(0,-82+float_y)
    # Toybox-only haunted dollhouse shrine: crooked upholstery, stitched
    # ribbon wings and dangling buttons frame the original save glyph.
    if biome==0:
        _draw_toybox_shrine(base,light,float_y)
    draw_line(Vector2(0,0),Vector2(0,-51),base.darkened(.65),6,true)
    for side in [-1.0,1.0]:
        draw_line(Vector2(side*23,3),Vector2(side*10,-52),base.darkened(.50),5,true)
        draw_line(Vector2(side*12,-72+float_y),Vector2(side*26,-89+float_y),light,4,true)
    draw_colored_polygon(PackedVector2Array([
        Vector2(-35,-79+float_y),Vector2(-22,-102+float_y),
        Vector2(0,-93+float_y),Vector2(22,-102+float_y),
        Vector2(35,-79+float_y),Vector2(0,-61+float_y)
    ]),base if activated else base.darkened(.42))
    draw_circle(core,9,light)
    # Subtle symbols distinguish the chapter even when every marker is unlit.
    match biome:
        0: # Clockwork doll-face, Toybox
            draw_circle(core+Vector2(-14,-10),4,light)
            draw_circle(core+Vector2(14,-10),4,light)
            draw_arc(core+Vector2(0,13),15,PI*.12,PI*.88,19,light,2,true)
        1: # Inverted royal crown, Gravity
            draw_line(core+Vector2(-16,19),core+Vector2(0,4),light,2.4,true)
            draw_line(core+Vector2(0,4),core+Vector2(16,19),light,2.4,true)
        2: # Open illuminated book, Library
            draw_line(core+Vector2(-19,17),core+Vector2(0,8),light,2.4,true)
            draw_line(core+Vector2(0,8),core+Vector2(19,17),light,2.4,true)
        3: # Twelve-point dial, Clockwork
            draw_arc(core+Vector2(0,8),15,0,TAU,30,light,2.3,true)
            draw_line(core+Vector2(0,8),core+Vector2(9,-1),light,2.2,true)
        4: # Fractured reflection, Mirror
            draw_line(core+Vector2(-16,-15),core+Vector2(12,17),light,2.4,true)
            draw_line(core+Vector2(12,17),core+Vector2(-4,8),light,2.2,true)
        5: # Candy swirl, Sugar
            draw_arc(core+Vector2(0,8),17,-PI*.4,PI*1.35,25,light,3,true)
        6: # Grave marker, Graveyard
            draw_line(core+Vector2(0,-15),core+Vector2(0,21),light,2.5,true)
            draw_line(core+Vector2(-15,-1),core+Vector2(15,-1),light,2.5,true)
        7: # Hammer and anvil silhouette, Forge
            draw_line(core+Vector2(-14,-14),core+Vector2(14,16),light,3,true)
            draw_line(core+Vector2(4,-14),core+Vector2(18,-2),light,3,true)
        8: # Broken reality ring, Void
            draw_arc(core+Vector2(0,8),17,PI*.14,PI*1.15,24,light,2.5,true)
            draw_arc(core+Vector2(0,8),17,PI*1.3,PI*1.9,14,light,2.5,true)
    if activated:
        draw_arc(core,42,0,TAU,48,Color(light,.54),3,true)
        for i in range(6):
            var a:float=clock*.7+TAU*float(i)/6
            draw_circle(core+Vector2.from_angle(a)*46,3,light)
    draw_string(ThemeDB.fallback_font,Vector2(-75,-128+float_y),
        "CHECKPOINT SAVED" if activated else "CHECKPOINT",
        HORIZONTAL_ALIGNMENT_LEFT,-1,13,light)

func _draw_toybox_shrine(base:Color,light:Color,float_y:float)->void:
    var heartbeat:float=.7+.3*sin(clock*1.8)
    for side in [-1.0,1.0]:
        var flap:float=sin(clock*.95+side)*4.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(side*21,-105+float_y),
            Vector2(side*(55+flap),-123+float_y),
            Vector2(side*(45+flap),-45+float_y),
            Vector2(side*23,-39+float_y)
        ]),Color("5c3b65",.73))
        draw_line(Vector2(side*25,-107+float_y),
            Vector2(side*(51+flap),-58+float_y),Color(light,.40),3.0,true)
        for stitch in range(4):
            var yy:float=-91+stitch*16+float_y
            var x:float=side*(35+sin(clock*.6+stitch)*2.0)
            draw_line(Vector2(x-side*4,yy-3),Vector2(x+side*4,yy+3),
                Color("f0c7d2",.49),1.7,true)
        var button:Vector2=Vector2(side*(36+flap*.4),-53+float_y)
        draw_circle(button,6.4,Color("322137"))
        draw_circle(button,3.2,Color(light,.65*heartbeat))
    draw_arc(Vector2(0,-84+float_y),49,PI*.13,PI*.87,28,
        Color(base.lightened(.17),.58),4.0,true)
