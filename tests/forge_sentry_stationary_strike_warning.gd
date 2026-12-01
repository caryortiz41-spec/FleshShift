extends SceneTree
## Forge sentry warns from a locked position; heat/piston channels still move.
const SENTRY=preload("res://forge_enemy.gd")
const PLAYER=preload("res://player.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:CharacterBody2D=PLAYER.new()
    arena.add_child(hero)
    hero.set_physics_process(false)
    hero.global_position=Vector2(690,445)
    var sentry:Node2D=SENTRY.new()
    arena.add_child(sentry)
    sentry.set_process(false)
    sentry.global_position=Vector2(420,445)
    sentry.origin=sentry.position
    sentry.target=hero
    sentry.cooldown=0.0
    sentry._process(.02)
    assert(is_equal_approx(sentry.warning,.95))
    var anchor:Vector2=sentry.global_position
    var marker:Vector2=sentry.marked
    var hover:float=sentry.hover_clock
    var piston:float=sentry.piston_clock
    var heat:float=sentry.furnace_pulse
    hero.global_position=Vector2(820,325)
    sentry._process(.4)
    assert(sentry.global_position==anchor and sentry.marked==marker)
    assert(is_equal_approx(sentry.hover_clock,hover))
    assert(sentry.piston_clock>piston and sentry.furnace_pulse>heat)
    sentry._process(.43)
    assert(sentry.global_position==anchor and sentry.warning>0)
    hero._hurt_time=0.0
    hero.health=hero.max_health
    sentry._process(.13)
    assert(sentry.warning==0.0 and sentry.global_position==anchor)
    assert(hero.health==hero.max_health)
    sentry._process(.10)
    assert(sentry.global_position!=anchor)
    print("FORGE SENTRY: FIXED STRIKE TETHER, LIVE PISTONS, DODGE AND RECOVERY: PASS")
    sentry.warning=.5
    var before_vent:Vector2=sentry.global_position
    sentry._process(.12)
    assert(sentry.global_position==before_vent)
    sentry.take_damage(sentry.PRESSURE_VENT_THRESHOLD)
    assert(sentry.warning==0 and sentry.vent_count==1)
    sentry._process(.66)
    sentry._process(.1)
    assert(sentry.global_position!=before_vent)
    print("FORGE SENTRY: PRESSURE VENT INTERRUPTS STRIKE AND RESTORES HOVER: PASS")
    arena.queue_free()
    await process_frame
    quit(0)
