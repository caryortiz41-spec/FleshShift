extends Node2D
## Living World's illustrated depth and lighting, deliberately BEHIND gameplay.
## No light masks or physical lights: avoid covering danger tells and keep GPUs fast.
const WORLD_WIDTH:float=4380.0
const LIGHT_SITES:=[Vector2(175,375),Vector2(925,295),Vector2(1730,245),Vector2(2500,360),Vector2(3110,310),Vector2(3660,315),Vector2(4210,340)]
const RIB_SITES:=[345.0,1140.0,1890.0,2560.0,3100.0,3660.0,4210.0]
var clock:float=0.0
var boss_intensity:float=0.0

func _ready()->void:
    name="LivingCinematicLighting"
    z_index=-2

func _process(delta:float)->void:
    clock+=delta
    queue_redraw()

func _draw()->void:
    # Multi-stop light falloff gives visual depth without covering silhouettes.
    for i in range(LIGHT_SITES.size()):
        var focus:Vector2=LIGHT_SITES[i]
        var beat:float=.81+.19*sin(clock*1.7+i*1.31)
        var strength:float=beat*(1.0+(.45*boss_intensity if i==6 else 0.0))
        _draw_soft_glow(focus,228.0,Color(.85,.17,.39),.21*strength)
        _draw_soft_glow(focus,93.0,Color(1,.35,.49),.105*strength)
        # Vertical light shafts use irregular silhouette edges, not uniform bars.
        var s:float=sin(clock*.38+i*1.07)*17.0
        draw_colored_polygon(PackedVector2Array([
            focus+Vector2(-28+s,-5),focus+Vector2(23+s,-5),
            focus+Vector2(134+s,-355),focus+Vector2(-142+s,-355)
        ]),Color(.88,.25,.45,.055*strength))
        draw_circle(focus,7.0+2.0*beat,Color(.98,.45,.54,.27*strength))
    # Anatomical architecture at different scales and angles; subdued behind
    # characters, but substantial enough to break the flat side-scroller grid.
    for i in range(RIB_SITES.size()):
        var x:float=RIB_SITES[i]
        var sway:float=sin(clock*.54+i*.89)*13.0
        var root:Vector2=Vector2(x,545)
        var crown:Vector2=Vector2(x+sway,-175)
        var bulk:float=36.0+float(i%3)*12.0
        draw_colored_polygon(PackedVector2Array([
            root+Vector2(-bulk,0),root+Vector2(-bulk*.72,-220),
            crown+Vector2(-bulk*.25,0),crown+Vector2(bulk*.27,0),
            root+Vector2(bulk*.72,-190),root+Vector2(bulk,0)
        ]),Color(.12,.045,.12,.31))
        draw_line(root+Vector2(4,0),crown+Vector2(4,0),
            Color(.70,.23,.41,.15),4.0,true)
        # Each spine's curved cross ribs change shape and breathing phase.
        for rib in range(4):
            var y:float=-80+float(rib)*120
            var center:Vector2=Vector2(x+sway*(510-y)/720.0,y)
            var reach:float=44+float((i+rib)%3)*16.0
            for side in [-1.0,1.0]:
                var joint:Vector2=center+Vector2(side*reach,-23.0+sin(clock*.67+i+rib)*7.0)
                var tip:Vector2=joint+Vector2(side*(24+rib%3*9),32.0+float(rib%2)*14)
                draw_line(center,joint,Color(.39,.12,.29,.25),11.0,true)
                draw_line(joint,tip,Color(.75,.31,.48,.20),5.0,true)
                draw_circle(joint,4.2,Color(.89,.40,.53,.17))
    # Thin translucent drifting spores break up overly geometric negative space.
    for fleck in range(85):
        var x:float=fposmod(71.0+fleck*183.0+clock*(6.0+fleck%5*1.9),WORLD_WIDTH)
        var y:float=-120+fposmod(fleck*97.0+sin(clock*.64+fleck)*23.0,570.0)
        var shimmer:float=.055+.046*sin(clock*1.16+fleck*2.14)
        draw_circle(Vector2(x,y),1.0+float(fleck%3)*.48,
            Color(.98,.55,.65,shimmer))

# Vertex-alpha triangles interpolate a continuous radial falloff on the GPU.
# Unlike overlapping circles, no hard annular seams survive in screenshots.
func _draw_soft_glow(center:Vector2,radius:float,tint:Color,alpha:float)->void:
    for wedge in range(28):
        var start:float=TAU*float(wedge)/28.0
        var finish:float=TAU*float(wedge+1)/28.0
        var inner:Vector2=center
        var a:Vector2=center+Vector2.from_angle(start)*radius
        var b:Vector2=center+Vector2.from_angle(finish)*radius
        draw_polygon(PackedVector2Array([inner,a,b]),
            PackedColorArray([Color(tint,alpha),Color(tint,0),Color(tint,0)]))
