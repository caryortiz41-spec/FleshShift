extends SceneTree
const DUMMY=preload("res://tests/signature_target_dummy.gd")
const PROJECTILE=preload("res://hero_signature_projectile.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    var first:=DUMMY.new()
    var second:=DUMMY.new()
    arena.add_child(first)
    arena.add_child(second)
    first.global_position=Vector2(95,10)
    second.global_position=Vector2(185,10)
    var head:=PROJECTILE.new()
    head.kind=PROJECTILE.GOLEM_HEAD
    head.shooter=hero
    arena.add_child(head)
    head.global_position=Vector2.ZERO
    head._damage_along_segment(Vector2.ZERO,Vector2(220,0))
    assert(first.hits==1 and second.hits==1)
    head._damage_along_segment(Vector2.ZERO,Vector2(220,0))
    assert(first.hits==1 and second.hits==1)
    print("GOLEM HEAD PIERCES TWO ENEMIES WITHOUT REPEAT DAMAGE: PASS")
    first.hits=0
    second.hits=0
    var gear:=PROJECTILE.new()
    gear.kind=PROJECTILE.GEAR
    gear.shooter=hero
    gear.direction=1.0
    arena.add_child(gear)
    gear.global_position=Vector2.ZERO
    gear._damage_along_segment(Vector2.ZERO,Vector2(130,0))
    assert(first.hits==1 and second.hits==0)
    assert(gear.direction==-1.0)
    print("GEAR STRIKES ONE TARGET AND REBOUNDS: PASS")
    var wall:=StaticBody2D.new()
    arena.add_child(wall)
    wall.global_position=Vector2(260,0)
    var shape:=CollisionShape2D.new()
    var rect:=RectangleShape2D.new()
    rect.size=Vector2(12,120)
    shape.shape=rect
    wall.add_child(shape)
    await physics_frame
    gear.global_position=Vector2(240,0)
    gear.direction=1.0
    gear._physics_process(.05)
    assert(gear.direction==-1.0 and gear.remaining_bounces==1)
    print("GEAR REFLECTS FROM PHYSICS WALL: PASS")
    quit(0)
