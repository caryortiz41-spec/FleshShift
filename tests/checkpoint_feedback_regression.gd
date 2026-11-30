extends SceneTree
## Visual-only checkpoint activation and respawn cues do not alter progression.
const PLAYER=preload("res://player.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var hero:CharacterBody2D=PLAYER.new()
    root.add_child(hero)
    hero.set_physics_process(false)
    hero.max_health=100.0
    hero.health=35.0
    hero.set_checkpoint(Vector2(100,150))
    assert(hero._checkpoint_flash_remaining==0.0)
    assert(hero._respawn_flash_remaining==0.0)
    hero.activate_extended_checkpoint(Vector2(370,500))
    assert(hero._spawn==Vector2(370,500))
    assert(is_equal_approx(hero.health,55.0))
    assert(is_equal_approx(hero._checkpoint_flash_remaining,1.25))
    assert(hero._respawn_flash_remaining==0.0)
    hero.activate_extended_checkpoint(Vector2(800,500))
    assert(is_equal_approx(hero.health,75.0))
    hero._checkpoint_flash_remaining=.2
    hero._respawn_after_defeat()
    assert(hero.global_position==Vector2(800,500))
    assert(hero.health==hero.max_health)
    assert(hero._checkpoint_flash_remaining==0.0)
    assert(is_equal_approx(hero._respawn_flash_remaining,1.55))
    assert(is_equal_approx(hero._hurt_time,1.0))
    assert(hero._form==0)
    hero.queue_free()
    await process_frame
    print("CHECKPOINT HEAL, VISUAL SAVE CUE AND RESPAWN IMMUNITY: PASS")
    quit(0)
