extends SceneTree
## Candy blast warnings must show the full damage radius, not a tiny halo.
const BOMB=preload("res://sugar_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:CharacterBody2D=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    var candy:Node2D=BOMB.new()
    arena.add_child(candy)
    candy.set_process(false)
    candy.global_position=Vector2(400,450)
    candy.target=hero
    assert(candy.blast_contains(Vector2(594,450)))
    assert(candy.blast_contains(Vector2(400,644)))
    assert(not candy.blast_contains(Vector2(595,450)))
    assert(not candy.blast_contains(Vector2(400,645)))
    print("CANDY EXPLOSION EXACT 195PX DANGER EDGE: PASS")
    hero.global_position=Vector2(510,450)
    candy._process(.02)
    assert(candy.triggered and candy.warning>0)
    var hp:float=hero.health
    hero.global_position=Vector2(594,450)
    candy._process(.86)
    assert(hero.health<hp)
    print("PLAYER INSIDE VISUAL WARNING TAKES EXPLOSION DAMAGE: PASS")
    var safe:Node2D=BOMB.new()
    arena.add_child(safe)
    safe.set_process(false)
    safe.global_position=Vector2(400,450)
    safe.target=hero
    hero._hurt_time=0
    hero.health=hero.max_health
    hero.global_position=Vector2(510,450)
    safe._process(.02)
    hero.global_position=Vector2(595.1,450)
    safe._process(.86)
    assert(hero.health==hero.max_health)
    print("PLAYER JUST OUTSIDE WARNING IS SAFE: PASS")
    quit(0)
