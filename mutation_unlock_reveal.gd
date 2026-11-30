extends Control
## Screen-space, time-limited cosmetic reveal for first-time form unlocks.
## Mouse and keyboard pass through; no movement, input or save mutation.
const REVEAL_DURATION:=2.35
const FORM_NAMES:=[
    "PARASITE", "WIND-UP WARRIOR", "ABYSSAL LEVIATHAN", "SPORE TITAN",
    "GRAVITY BEAST", "INK DEMON", "CHRONO PHANTOM", "MIRROR WRAITH",
    "GLUTTON BEAST", "BONE COLOSSUS", "MOLTEN JUGGERNAUT", "CHIMERA PRIME"
]
const TINTS:=[
    Color("b7ff72"), Color("e8b46a"), Color("3ff0e3"), Color("b9ef78"),
    Color("c9b2ff"), Color("a1a4e9"), Color("eed39a"), Color("b9eaff"),
    Color("ffacd0"), Color("d4ead8"), Color("ffb16e"), Color("d5baff")
]
var form_index:int=4
var age:float=0.0

func configure(index:int)->void:
    form_index=clampi(index,4,15)
    name="MutationUnlockReveal"
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    process_mode=Node.PROCESS_MODE_ALWAYS

func _ready()->void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    queue_redraw()

func _process(delta:float)->void:
    age+=delta
    if age>=REVEAL_DURATION:
        get_parent().queue_free()
        return
    queue_redraw()

func _draw()->void:
    if size.x<200 or size.y<200:return
    var color:Color=TINTS[form_index-4]
    var begin:float=clampf(age/.28,0.0,1.0)
    var finish:float=clampf((REVEAL_DURATION-age)/.55,0.0,1.0)
    var visibility:float=begin*finish
    var y:float=size.y*.25-4.0*sin(age*2.5)
    var cx:float=size.x*.5
    var core:=Vector2(cx,y)
    # A compact top-third panel keeps the playable ground and attack cues visible.
    var width:float=minf(610.0,size.x*.78)
    var left:float=cx-width*.5
    draw_rect(Rect2(left,y-78,width,155),Color(.018,.024,.046,.68*visibility))
    draw_rect(Rect2(left,y-78,width,3),Color(color,.68*visibility))
    draw_rect(Rect2(left,y+74,width,2),Color(color,.36*visibility))
    var burst:float=1.0-clampf(age/.75,0.0,1.0)
    for ring in range(3):
        var radius:float=37.0+float(ring)*23.0+(1.0-burst)*25.0
        draw_arc(core,radius,age*.48+ring*.6,age*.48+ring*.6+PI*1.45,
            44,Color(color,(.30+.09*burst)*visibility),2.5,true)
    for i in range(20):
        var angle:float=float(i)*TAU/20.0+age*(.65 if i%2==0 else -.35)
        var travel:float=35.0+float(i%5)*10.0+age*11.0
        var pt:Vector2=core+Vector2.from_angle(angle)*travel
        draw_circle(pt,1.6+float(i%3)*.65,Color(color,.48*visibility))
    var font:Font=ThemeDB.fallback_font
    _centered(font,"NEW TRANSFORMATION",Vector2(cx,y-43),14,Color(color,visibility))
    _centered(font,FORM_NAMES[form_index-4],Vector2(cx,y+6),26,Color.WHITE*visibility)
    _centered(font,"FORM UNLOCKED  /  J ATTACK  /  L SUPER",Vector2(cx,y+47),13,
        Color(color,.90*visibility))

func _centered(font:Font,value:String,position:Vector2,font_size:int,tint:Color)->void:
    var measured:float=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
    var start:=Vector2(position.x-measured*.5,position.y)
    draw_string_outline(font,start,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,3,
        Color(0,0,0,tint.a*.85))
    draw_string(font,start,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,tint)
