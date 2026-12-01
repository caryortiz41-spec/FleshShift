extends Node2D
const ILLUSTRATED_BACKDROP:Texture2D=preload("res://assets/worlds/toybox_backdrop.png")
const ATMOSPHERE_SCRIPT=preload("res://environment_atmosphere.gd")
const TOYBOX_PAINT_BRIDGE_WIDTH:float=320.0
## Prototype procedural art: a colossal haunted nursery.
const FLOOR_RECTS = [
    Rect2(0,530,690,160), Rect2(780,530,740,160),
    Rect2(1600,530,1100,160),
    Rect2(2685,530,550,160),Rect2(3345,530,420,160),Rect2(3875,530,325,160),
    Rect2(3080,411,210,18),Rect2(3520,348,220,18),Rect2(3850,407,190,18),
    Rect2(360,405,185,20),Rect2(610,333,170,20),
    Rect2(915,412,190,20),Rect2(1210,341,190,20),
    Rect2(1470,440,160,20),Rect2(1840,363,190,20),
    Rect2(2100,424,185,20),Rect2(2380,344,165,20)
]
var clock: float = 0.0
var ghost_train_active: bool = false
var ghost_train_x: float = -900.0
var ghost_train_target_x: float = 0.0
var ghost_train_wait: float = 5.0
var ghost_train_passes: int = 0
var ghost_train_height: float = 254.0
var ghost_train_height_band: int = 1
var _ghost_rng := RandomNumberGenerator.new()
const GHOST_TRAIN_HEIGHTS := [110.0, 240.0, 370.0]
const GHOST_TRAIN_SPEED: float = 610.0

func _ready() -> void:
    var layer:Node2D=ATMOSPHERE_SCRIPT.new()
    layer.configure(1,4200.0,-210.0,485.0)
    add_child(layer)
    _ghost_rng.randomize()

func _process(delta: float) -> void:
    clock += delta
    if ghost_train_active:
        ghost_train_x -= GHOST_TRAIN_SPEED * delta
        if ghost_train_x <= ghost_train_target_x:
            ghost_train_active = false
            ghost_train_passes += 1
            ghost_train_wait = 12.0 + float(ghost_train_passes % 3) * 2.5
    else:
        ghost_train_wait -= delta
        if ghost_train_wait <= 0.0:
            var player := get_tree().get_first_node_in_group("player") as Node2D
            var focus_x := player.global_position.x if is_instance_valid(player) else 600.0
            ghost_train_x = focus_x + 820.0
            ghost_train_target_x = focus_x - 950.0
            # Choose a fresh high / mid / low flyby for each appearance.
            ghost_train_height_band = _ghost_rng.randi_range(0, GHOST_TRAIN_HEIGHTS.size() - 1)
            ghost_train_height = GHOST_TRAIN_HEIGHTS[ghost_train_height_band]
            ghost_train_active = true
    queue_redraw()

# The painting ends before the later Toybox corridors. Continue its actual
# edge colors into those rooms without stretching the authored nursery art.
func _draw_extended_backdrop()->void:
    var edge:float=float(ILLUSTRATED_BACKDROP.get_width())
    var finish:float=4200.0
    if edge>=finish:return
    var height:float=float(ILLUSTRATED_BACKDROP.get_height())
    # The last column's gradient runs behind the extension. A feathered
    # mirrored strip of the illustrated nursery blends its motifs into the
    # new corridors without a sudden stop or stretched illustration.
    draw_texture_rect_region(ILLUSTRATED_BACKDROP,
        Rect2(edge,-210,finish-edge,height),Rect2(edge-1,0,1,height))
    var bridge:float=minf(TOYBOX_PAINT_BRIDGE_WIDTH,finish-edge)
    for column in range(int(ceil(bridge/8.0))):
        var distance:float=float(column)*8.0
        var width:float=minf(8.0,bridge-distance)
        var transparency:float=pow(1.0-distance/bridge,1.8)
        draw_texture_rect_region(ILLUSTRATED_BACKDROP,
            Rect2(edge+distance,-210,width,height),
            Rect2(edge-distance-width,0,width,height),
            Color(1,1,1,transparency))
    var swish:float=sin(clock*.35)
    # Huge hanging nursery curtains mask the join without becoming platforms.
    for panel in range(5):
        var x:float=edge+110+panel*290.0
        var wave:float=swish*(8.0+float(panel%3)*5.0)
        draw_colored_polygon(PackedVector2Array([
            Vector2(x-115,-175),Vector2(x+114,-175),
            Vector2(x+100+wave,365),Vector2(x-125+wave,365)
        ]),Color(.27,.16,.30,.24))
        draw_line(Vector2(x-105,-175),Vector2(x-115+wave,350),
            Color(.74,.46,.64,.19),6,true)
        draw_line(Vector2(x+102,-175),Vector2(x+96+wave,354),
            Color(.81,.57,.73,.16),4,true)
    # An imperfect line of hanging porcelain moons; echoes the painted dolls.
    for mobile in range(4):
        var x:float=edge+205+mobile*370.0
        var swing:float=sin(clock*.53+mobile)*15.0
        draw_line(Vector2(x,-175),Vector2(x+swing,103),
            Color(.84,.67,.79,.30),3,true)
        draw_circle(Vector2(x+swing,120),44,Color(.27,.19,.31,.62))
        draw_arc(Vector2(x+swing,120),31,PI*.3,PI*1.76,32,
            Color(.90,.72,.85,.42),5,true)
        draw_circle(Vector2(x+swing-12,109),5,Color(.11,.08,.18,.76))
        draw_line(Vector2(x+swing+7,131),Vector2(x+swing+22,142),
            Color(.83,.59,.72,.45),3,true)
    # Soft patterned wallpaper rhythm behind late-world hazards.
    for seam in range(2700,4200,185):
        draw_line(Vector2(seam,-160),Vector2(seam,475),
            Color(.74,.45,.64,.18),2,true)

func _draw() -> void:
    draw_texture(ILLUSTRATED_BACKDROP,Vector2(0,-210))
    _draw_extended_backdrop()
    # Giant dusty nursery wallpaper with glowing stitched seams.
    for x in range(0,2700,190):
        draw_line(Vector2(x,-160),Vector2(x,530),Color("815a6a"),4)
        for j in range(7):
            var y := -85.0 + float(j)*91.0
            draw_circle(Vector2(x+97,y),12.0,Color("b17c92",0.27))
            draw_circle(Vector2(x+97,y),5.0,Color("e5b1bc",0.24))
    # Animated pendulums, giant buttons, missing-eyed dolls.
    for x in [380.0,1120.0,1960.0,2550.0]:
        var swing := sin(clock*0.65 + x*0.001)*21.0
        draw_line(Vector2(x,-170),Vector2(x+swing,160),Color("aea3ab"),6,true)
        draw_circle(Vector2(x+swing,180),47,Color("c19b88"))
        draw_circle(Vector2(x+swing-16,170),10,Color("251e35"))
        draw_line(Vector2(x+swing+9,166),Vector2(x+swing+24,166),Color("3f2e36"),4)
        draw_arc(Vector2(x+swing,187),19,0.15,PI-0.15,16,Color("713b51"),3)
    # A ghost locomotive flies through the back of the haunted nursery.
    # Every pass follows the current camera region, making the encounter visible
    # whether players are near the start, in the middle, or near the level's end.
    if ghost_train_active:
        _draw_haunted_train()
    for x in range(110,2700,355):
        var yy := 340.0 + sin(clock*0.8 + x)*4.0
        draw_rect(Rect2(x,yy,110,110),Color("7c5663"))
        draw_rect(Rect2(x+6,yy+6,98,98),Color("a77782"))
        draw_string(ThemeDB.fallback_font,Vector2(x+40,yy+75),["A","B","C","D"][int(x/355)%4],HORIZONTAL_ALIGNMENT_LEFT,-1,52,Color("f5d5ab"))
    # Toy train cars follow the floor in the distant background.
    for i in range(7):
        var xx := fposmod(float(i)*125.0 + clock*15.0,2700.0)
        draw_rect(Rect2(xx,475,102,43),Color("6c4861"))
        draw_circle(Vector2(xx+23,521),12,Color("bba6b6"))
        draw_circle(Vector2(xx+81,521),12,Color("bba6b6"))
    for rect in FLOOR_RECTS:
        draw_rect(rect,Color("443146"))
        draw_rect(Rect2(rect.position,Vector2(rect.size.x,12)),Color("b18b77"))
        draw_line(rect.position,Vector2(rect.end.x,rect.position.y),Color("f9c4a3"),3)
        for x in range(int(rect.position.x)+20,int(rect.end.x),55):
            draw_line(Vector2(x,rect.position.y+15),Vector2(x+20,rect.position.y+38),Color("81596c"),3)
    draw_string(ThemeDB.fallback_font,Vector2(67,250),"WORLD II  -  THE FORGOTTEN TOYBOX",HORIZONTAL_ALIGNMENT_LEFT,-1,31,Color("ffdbad"))


func _draw_haunted_train() -> void:
    var x := ghost_train_x
    var y := ghost_train_height + sin(clock * 7.2) * 5.0
    _draw_purple_fire(x, y)
    # Phantom trail and cold fog behind the racing engine.
    for i in range(9):
        var trail_x := x + 75.0 + float(i) * 46.0
        draw_circle(Vector2(trail_x,y + sin(clock*2.0+i)*15.0), 32.0 + float(i)*3.0, Color(0.37,0.22,0.63,0.15*(1.0-float(i)/10.0)))
    for car in range(3):
        var cx := x + 148.0 + float(car) * 124.0
        var cy := y + sin(clock*8.5 + float(car))*4.0
        draw_rect(Rect2(cx,cy-30,111,68),Color("37253f"))
        draw_rect(Rect2(cx+5,cy-25,101,57),Color("6e4770"))
        draw_line(Vector2(cx,cy-31),Vector2(cx+111,cy-31),Color("b9b0dd"),4,true)
        for w in range(3):
            var wx := cx+24.0+float(w)*30.0
            draw_rect(Rect2(wx-10,cy-14,19,24),Color("121724"))
            draw_circle(Vector2(wx,cy-2),5.0,Color("aaffeb"))
        for wheel in [cx+26.0,cx+86.0]:
            draw_circle(Vector2(wheel,cy+41),12,Color("201b35"))
            draw_circle(Vector2(wheel,cy+41),5,Color("c6b4dc"))
        draw_line(Vector2(cx-15,cy+19),Vector2(cx,cy+19),Color("b6a5cb"),5,true)
        # Cursed puppets peer from the three carriage windows. Their heads
        # sway independently, making the locomotive more than boxy geometry.
        for window in range(3):
            var wx:float=cx+24.0+float(window)*30.0
            var nod:float=sin(clock*3.9+car*2.1+window)*3.5
            var pupil:float=sin(clock*1.5+window+car)*2.2
            draw_circle(Vector2(wx,cy-3+nod),9.5,Color("2d203e"))
            draw_circle(Vector2(wx,cy-3+nod),6.8,Color("b5a4c8",.85))
            draw_circle(Vector2(wx-2.5+pupil,cy-6+nod),2.3,Color("f7eafa"))
            draw_circle(Vector2(wx+3+pupil*.4,cy-6+nod),2.1,Color("f7eafa"))
            draw_arc(Vector2(wx,cy-2+nod),4.5,.2,PI-.2,12,
                Color("5c345c"),1.5,true)
        # Ragged carriage roof fabric and dangling chains convey decay.
        var cloth:float=sin(clock*2.9+car*1.6)*7.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(cx+8,cy-31),Vector2(cx+42,cy-39),
            Vector2(cx+82,cy-33),Vector2(cx+103,cy-36),
            Vector2(cx+105+cloth,cy-18),Vector2(cx+63,cy-25),
            Vector2(cx+12,cy-18)
        ]),Color("34213f",.85))
        for chain in range(3):
            var ax:float=cx+13+chain*41.0
            var swing:float=sin(clock*3.2+car+chain)*6.0
            draw_line(Vector2(ax,cy+36),Vector2(ax+swing,cy+55+chain%2*9),
                Color("c7a4d4",.42),2,true)
    # Engine body and exaggerated menacing front face.
    draw_rect(Rect2(x-110,y-34,215,77),Color("251d37"))
    draw_rect(Rect2(x-102,y-28,200,63),Color("694665"))
    draw_rect(Rect2(x-62,y-82,78,56),Color("35223d"))
    draw_rect(Rect2(x-55,y-76,64,48),Color("7d4f70"))
    draw_rect(Rect2(x-42,y-112,21,31),Color("373042"))
    draw_rect(Rect2(x-54,y-116,45,8),Color("b5a2cc"))
    for i in range(6):
        var drift := float(i)*25.0 + fposmod(clock*95.0+float(i)*37.0,180.0)
        draw_circle(Vector2(x-34+drift*0.25,y-125-drift*0.6),9+float(i%3)*4,Color(0.7,0.54,0.91,0.33))
    # Face is the leading left-hand boiler: furious eyes, brow, teeth.
    draw_circle(Vector2(x-85,y-3),39.0,Color("21192d"))
    draw_circle(Vector2(x-85,y-3),34.0,Color("a08296"))
    draw_line(Vector2(x-109,y-17),Vector2(x-92,y-12),Color("2c182a"),6,true)
    draw_line(Vector2(x-78,y-12),Vector2(x-59,y-21),Color("2c182a"),6,true)
    draw_circle(Vector2(x-100,y-8),7.0,Color("ff426d"))
    draw_circle(Vector2(x-70,y-8),7.0,Color("ff426d"))
    draw_circle(Vector2(x-98,y-8),2.8,Color("fff3e6"))
    draw_circle(Vector2(x-69,y-8),2.8,Color("fff3e6"))
    draw_colored_polygon(PackedVector2Array([
        Vector2(x-109,y+9), Vector2(x-62,y+9),
        Vector2(x-72,y+25), Vector2(x-100,y+25)]),Color("221321"))
    for tooth in range(6):
        var tx := x-106+float(tooth)*8.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(tx,y+9),Vector2(tx+7,y+9),Vector2(tx+3.5,y+18)]),Color("f6e8db"))
    draw_arc(Vector2(x-85,y-3),39,0,TAU,48,Color("cdb6dc"),4,true)
    # The boiler face contorts as the engine howls through the nursery.
    var howl:float=.5+.5*sin(clock*5.4)
    draw_arc(Vector2(x-85,y+13),18.0+howl*6.0,.12,PI-.12,24,
        Color("fa7ba9",.43+.30*howl),3.2,true)
    for scar in range(3):
        var left:float=x-114.0+scar*28.0
        var rise:float=y-34.0+scar%2*9.0
        draw_line(Vector2(left,rise),Vector2(left+13.0,rise+9.0),
            Color("3a1f39"),3,true)
        draw_line(Vector2(left+4,rise+2),Vector2(left+7,rise-4),
            Color("ddbadc",.62),1.4,true)
    for ember in range(9):
        var progress:float=fposmod(float(ember)*.173+clock*(.22+ember%3*.05),1.0)
        var ex:float=x-126.0+sin(ember*2.6+clock)*29.0
        var ey:float=y+13.0-progress*130.0
        draw_circle(Vector2(ex,ey),2.1+ember%3*.55,
            Color(.97,.39,.72,(1.0-progress)*.48))
    for wheel in [x-12.0,x+64.0]:
        draw_circle(Vector2(wheel,y+46),17.0,Color("1f1931"))
        draw_circle(Vector2(wheel,y+46),8.0,Color("d2bdd9"))
    # No collision: this periodic spectacle is always scenery, never a hazard.


func _draw_purple_fire(x: float, y: float) -> void:
    # The engine travels LEFT, so the supernatural exhaust reaches RIGHT,
    # beyond its trailing carriages. Layers overlap without a texture asset.
    var mouth := x + 478.0
    var fire_length := 540.0
    var rhythm := sin(clock * 13.0)
    var flicker := 1.0 + rhythm * 0.08
    # Outer haze: dark-violet flames with segmented, fluttering edges.
    for layer in range(4):
        var fraction := float(layer) / 3.0
        var length := fire_length * (1.0 - fraction * 0.15)
        var thickness := (69.0 - fraction * 49.0) * flicker
        var colors: Array[Color] = [Color(0.27,0.055,0.55,0.38), Color(0.43,0.11,0.78,0.46), Color(0.65,0.30,0.98,0.58), Color(0.88,0.70,1.0,0.76)]
        var color: Color = colors[layer]
        # Draw short convex flame ribbons, rather than one self-crossing
        # polygon. This stays valid as the animated edges ripple.
        for j in range(12):
            var u0 := float(j) / 12.0
            var u1 := float(j+1) / 12.0
            var center0 := y + sin(clock*10.5-u0*20.0 + fraction*3.0) * 11.0 * (1.0-u0)
            var center1 := y + sin(clock*10.5-u1*20.0 + fraction*3.0) * 11.0 * (1.0-u1)
            var thick0 := 4.0 + thickness * pow(1.0-u0,0.7)
            var thick1 := 4.0 + thickness * pow(1.0-u1,0.7)
            draw_colored_polygon(PackedVector2Array([
                Vector2(mouth + u0*length, center0-thick0),
                Vector2(mouth + u1*length, center1-thick1),
                Vector2(mouth + u1*length, center1+thick1),
                Vector2(mouth + u0*length, center0+thick0)
            ]),color)
    # Independent flame tongues, curling backwards and fading away.
    for i in range(15):
        var u := float(i) / 15.0
        var tail_x := mouth + (u + 0.05)*fire_length
        var tip_y := y + sin(clock*9.0 + float(i)*2.5)*35.0 * (1.0-u)
        var length := 32.0 + float(i%5)*16.0
        var height := 10.0 + float(i%4)*5.0
        draw_colored_polygon(PackedVector2Array([
            Vector2(tail_x-28.0, y-height),
            Vector2(tail_x+length, tip_y),
            Vector2(tail_x-28.0, y+height)
        ]), Color(0.65,0.25,1.0,0.24*(1.0-u)))
    # Little ghost-white cinders whirl through the full trailing plume.
    for i in range(28):
        var u := fposmod(float(i)*0.177 + clock*(0.055+float(i%3)*0.013),1.0)
        var px := mouth + u*fire_length
        var offset := sin(clock*7.0 + float(i)*2.4 + u*19.0) * 24.0 * (1.0-u)
        var alpha := 0.85*(1.0-u)
        draw_circle(Vector2(px,y+offset),1.4+float(i%3),Color(1.0,0.96,1.0,alpha))
        if i%5 == 0:
            draw_line(Vector2(px-4.0,y+offset),Vector2(px+5.0,y+offset),Color(0.91,0.75,1.0,alpha*0.7),1.5,true)
