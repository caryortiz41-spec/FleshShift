extends SceneTree
## Tin soldier strike must be telegraphed, directional and avoidable.
const SOLDIER=preload("res://toybox_enemy.gd")
const PLAYER=preload("res://player.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(PLAYER)
    arena.add_child(hero)
    hero.set_physics_process(false)
    hero.add_to_group("player")
    var soldier:CharacterBody2D=SOLDIER.new()
    arena.add_child(soldier)
    soldier.set_physics_process(false)
    soldier.global_position=Vector2(450,480)
    hero.global_position=Vector2(485,430)
    soldier._attack_clock=1.70
    soldier._physics_process(.04)
    assert(soldier._soldier_windup_remaining>0.0)
    assert(soldier._soldier_facing>0.0)
    assert(soldier._spring_recoil==0.0)
    assert(is_zero_approx(soldier.velocity.x))
    soldier._physics_process(.2)
    assert(soldier._soldier_windup_remaining>0)
    assert(soldier._spring_recoil==0.0)
    # Evade to the opposite side after the warning begins.
    hero.global_position=Vector2(405,430)
    soldier._physics_process(.29)
    assert(is_zero_approx(soldier._soldier_windup_remaining))
    assert(soldier._soldier_facing>0.0)
    assert(soldier._spring_recoil>0.0)
    assert(soldier._hurt_cooldown==0.0)
    # Restore a fixed strike position after simulating ungrounded physics.
    soldier.global_position=Vector2(450,480)
    # A target on the same x coordinate but another platform cannot be hit.
    hero.global_position=Vector2(480,280)
    soldier._begin_soldier_windup(30)
    soldier._finish_soldier_strike()
    assert(soldier._hurt_cooldown==0.0)
    # A valid target standing in the telegraphed lane receives a strike.
    hero.global_position=Vector2(487,430)
    soldier._finish_soldier_strike()
    assert(is_equal_approx(soldier._hurt_cooldown,1.0))
    print("TOYBOX SOLDIER: WINDUP, DODGE BEHIND, VERTICAL RANGE, STRIKE RECOVERY: PASS")
    arena.queue_free()
    await process_frame
    quit(0)
