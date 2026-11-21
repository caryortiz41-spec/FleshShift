extends Node2D
## A subtly misfiled bookcase folds away to reveal an elevated hidden chapter.
## This optional room contains no enemy and never blocks the main path.
signal chapter_opened
signal fragment_collected
const DOOR_POINT := Vector2(1985,490)
const ROOM_ENTRY := Vector2(2080,25)
const ROOM_EXIT := Vector2(2075,22)
const REWARD_POINT := Vector2(2220,24)
const ROOM_FLOOR := Rect2(1980,81,360,23)
var opened := false
var open_amount := 0.0
var fragment_found := false
var clock := 0.0
var _floor: StaticBody2D
var _shape: CollisionShape2D
func _ready() -> void:
    # Behind the hero so the secret chamber never covers the playable sprite.
    z_index=-1
    _floor=StaticBody2D.new()
    _floor.name="SecretRoomFloor"
    _floor.position=ROOM_FLOOR.get_center()
    _shape=CollisionShape2D.new()
    var platform:=RectangleShape2D.new()
    platform.size=ROOM_FLOOR.size
    _shape.shape=platform
    _shape.disabled=true
    _floor.add_child(_shape)
    add_child(_floor)
func open_chapter() -> bool:
    if opened:
        return false
    opened=true
    _shape.set_deferred("disabled",false)
    chapter_opened.emit()
    return true
func mark_fragment_found() -> void:
    if fragment_found:
        return
    fragment_found=true
    fragment_collected.emit()
func _process(delta:float) -> void:
    clock+=delta
    if opened:
        open_amount=minf(1.0,open_amount+delta*1.5)
    queue_redraw()
func _draw() -> void:
    # A normal shelf, with one subtle violet misfiled volume among its spines.
    var door:=Rect2(DOOR_POINT.x-53,DOOR_POINT.y-167,106,193)
    draw_rect(door,Color("282235"))
    draw_rect(door.grow(-7),Color("513c50"))
    if opened:
        draw_rect(door.grow(-9),Color(.08,.06,.2,.82))
        draw_arc(Vector2(DOOR_POINT.x,DOOR_POINT.y-95),55,PI*.15,
            PI*.85,28,Color(.77,.56,1,.75),3,true)
    for row in range(3):
        var yy:float=door.position.y+15+row*54
        for book in range(7):
            var xx:float=door.position.x+12+book*12
            var is_clue:bool=row==1 and book==4
            var color:Color=Color("ae83f1") if is_clue else [
                Color("715c7d"),Color("70665d"),Color("785d6a")
            ][(book+row)%3]
            var shift:float=83*open_amount
            draw_rect(Rect2(xx+shift,yy,10,40),color)
            if is_clue:
                draw_circle(Vector2(xx+5+shift,yy+11),3+sin(clock*3)*.7,
                    Color("f8dcff"))
        draw_line(Vector2(door.position.x+4+open_amount*83,yy+46),
            Vector2(door.end.x-4+open_amount*83,yy+46),
            Color("ae8b7f"),5,true)
    if not opened:
        draw_string(ThemeDB.fallback_font,
            Vector2(door.position.x-15,door.position.y-18),
            "A BOOK IS OUT OF PLACE",HORIZONTAL_ALIGNMENT_LEFT,-1,12,
            Color("c6a9e2"))
    else:
        draw_string(ThemeDB.fallback_font,
            Vector2(door.position.x-4,door.position.y-18),
            "CHAPTER OPEN",HORIZONTAL_ALIGNMENT_LEFT,-1,12,
            Color("e7cbff"))
    if not opened:
        return
    # The hidden room exists high above the ordinary floor, so its camera
    # reveals an otherwise unseen part of the Library.
    var chamber:=Rect2(ROOM_FLOOR.position+Vector2(-16,-175),
        Vector2(ROOM_FLOOR.size.x+32,199))
    draw_rect(chamber,Color("141327"))
    draw_rect(Rect2(chamber.position,Vector2(chamber.size.x,13)),
        Color("7c639b"))
    draw_rect(ROOM_FLOOR,Color("534866"))
    draw_line(ROOM_FLOOR.position,Vector2(ROOM_FLOOR.end.x,ROOM_FLOOR.position.y),
        Color("d4b6fa"),5,true)
    for i in range(23):
        var x:float=chamber.position.x+18+float(i)*16
        draw_rect(Rect2(x,chamber.position.y+25,10,94-float(i%3)*12),
            Color("574264") if i%4 else Color("8d689a"))
    draw_string(ThemeDB.fallback_font,
        chamber.position+Vector2(23,160),"THE MISSING CHAPTER",
        HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("e4c9ff"))
    draw_circle(ROOM_EXIT+Vector2(0,-35),15,Color(.66,.4,1,.24))
    draw_circle(ROOM_EXIT+Vector2(0,-35),7,Color("d3adff"))
    draw_string(ThemeDB.fallback_font,ROOM_EXIT+Vector2(-37,-62),
        "EXIT PAGE",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("e5d4ff"))
    if not fragment_found:
        var orb:=REWARD_POINT+Vector2(0,-24+sin(clock*3)*6)
        draw_circle(orb,25,Color(.76,.6,1,.18))
        draw_colored_polygon(PackedVector2Array([
            orb+Vector2(-13,-8),orb+Vector2(0,-29),orb+Vector2(14,-9),
            orb+Vector2(9,14),orb+Vector2(-8,14)
        ]),Color("d7bcfc"))
        draw_circle(orb,6,Color("fff6ff"))
        draw_string(ThemeDB.fallback_font,REWARD_POINT+Vector2(-45,-70),
            "MEMORY FRAGMENT",HORIZONTAL_ALIGNMENT_LEFT,-1,12,
            Color("f2e5ff"))
    else:
        # A once-blank book page reveals the clue to the game's secret
        # Thirteenth Floor. It is a hint only, not a live teleport or menu.
        var page:=Rect2(REWARD_POINT+Vector2(-80,-143),Vector2(170,130))
        draw_rect(page.grow(4),Color(.78,.58,1,.15))
        draw_rect(page,Color("cbbce0"))
        draw_line(page.position+Vector2(85,8),
            page.position+Vector2(85,120),Color("77638b"),2,true)
        draw_string(ThemeDB.fallback_font,page.position+Vector2(56,75),
            "13",HORIZONTAL_ALIGNMENT_LEFT,-1,43,Color("47235c"))
        draw_string(ThemeDB.fallback_font,
            REWARD_POINT+Vector2(-110,24),
            "THE FLOOR THEY ERASED",HORIZONTAL_ALIGNMENT_LEFT,-1,13,
            Color("ebd4fa"))
        draw_string(ThemeDB.fallback_font,
            REWARD_POINT+Vector2(-104,44),
            "STILL REMEMBERS YOU.",HORIZONTAL_ALIGNMENT_LEFT,-1,13,
            Color("ebd4fa"))
        for i in range(8):
            var angle:float=TAU*float(i)/8.0+clock*.5
            var pos:=page.get_center()+Vector2.from_angle(angle)*(103+6*sin(clock*2+i))
            draw_circle(pos,2+float(i%2),Color(.85,.67,1,.47))
