extends SceneTree
## Floating skull's Bone Rain line stays anchored throughout its warning.
const SKULL=preload("res://bone_enemy.gd")
const PLAYER=preload("res://player.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:CharacterBody2D=PLAYER.new()
    arena.add_child(hero)
    hero.set_physics_process(false)
    hero.global_position=Vector2(680,450)
    var skull:Node2D=SKULL.new()
    arena.add_child(skull)
    skull.set_process(false)
    skull.global_position=Vector2(415,450)
    skull.origin=skull.position
    skull.target=hero
    skull.cooldown=0.0
    skull._process(.02)
    assert(is_equal_approx(skull.warning,.9))
    var anchor:Vector2=skull.global_position
    var locked:Vector2=skull.aiming
    var hover:float=skull.hover_clock
    var jaw:float=skull.jaw_clock
    hero.global_position=Vector2(820,320)
    skull._process(.4)
    assert(skull.global_position==anchor and skull.aiming==locked)
    assert(is_equal_approx(skull.hover_clock,hover))
    assert(skull.jaw_clock>jaw)
    skull._process(.42)
    assert(skull.global_position==anchor and skull.warning>0)
    hero.health=hero.max_health
    hero._hurt_time=0.0
    skull._process(.1)
    assert(skull.warning==0.0 and skull.global_position==anchor)
    assert(hero.health==hero.max_health)
    skull._process(.12)
    assert(skull.global_position!=anchor)
    print("BONE SKULL: STILL WARNING, ANIMATED JAW, DODGE SAFETY, HOVER RECOVERY: PASS")
    skull.warning=.5
    var paused:Vector2=skull.global_position
    skull._process(.14)
    assert(skull.global_position==paused)
    skull.take_damage(skull.JAW_BREAK_DAMAGE)
    assert(skull.warning==0 and skull.interrupted_rains==1)
    skull._process(.45)
    skull._process(.08)
    assert(skull.global_position!=paused)
    print("BONE SKULL: JAW BREAK CANCELS CHARGE AND RELEASES HOVER: PASS")
    arena.queue_free()
    await process_frame
    quit(0)
