extends SceneTree
## Living platform paint follows colliders, hero cloak never touches physics.
const FINISH=preload("res://living_platform_finish.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    var foreground:Node2D=stage.get_node("LivingPlatformFinish")
    assert(foreground.get_script()==FINISH and foreground.z_index<0)
    assert(foreground.surfaces.size()==stage.PLATFORMS.size())
    for surface in foreground.surfaces:
        assert(surface in stage.PLATFORMS)
    var hero:CharacterBody2D=stage.player
    hero._form=0
    hero.velocity=Vector2(190,0)
    var pos:Vector2=hero.global_position
    var collision_count:int=hero.get_children().filter(func(n):return n is CollisionShape2D).size()
    foreground.set_process(false)
    foreground._process(.16)
    hero.queue_redraw()
    assert(hero.global_position==pos)
    assert(hero.get_children().filter(func(n):return n is CollisionShape2D).size()==collision_count)
    assert(not foreground is CollisionObject2D)
    print("LIVING FOREGROUND AND HUMAN CLOAK: NO NEW HITBOXES OR CHANGED PLATFORMS: PASS")
    quit(0)
