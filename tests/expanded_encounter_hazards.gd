extends SceneTree
## Hazard state machine, warning window, damage once per pulse, recovery.
const STAGES=["main","toybox","spore","gravity","library","clockwork","mirror","sugar","graveyard","forge","void"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for name in STAGES:
        var stage:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        for i in range(1,3):
            var trap:Node2D=stage.get_node("ExtendedHazard%d" % i)
            trap.set_process(false)
            var hero:CharacterBody2D=stage.player
            hero.transport_locked=false
            hero.health=hero.max_health
            hero._hurt_time=0
            hero.global_position=trap.global_position+Vector2(0,-35)
            trap.state=0
            trap.timer=0
            trap.has_hit=false
            trap.player=hero
            trap._process(.016)
            assert(trap.state==1)
            assert(is_equal_approx(hero.health,hero.max_health))
            trap._process(trap.WARN_TIME-.01)
            assert(trap.state==1)
            assert(is_equal_approx(hero.health,hero.max_health))
            trap._process(.02)
            assert(trap.state==2)
            assert(hero.health<hero.max_health)
            var after_damage:float=hero.health
            trap._process(.12)
            assert(is_equal_approx(hero.health,after_damage))
            trap._process(trap.ACTIVE_TIME)
            assert(trap.state==3)
            trap._process(trap.REST_TIME+.01)
            assert(trap.state==0)
        print("%s: TWO DISTINCT TELEGRAPHED ENCOUNTERS AND SINGLE-HIT COOLDOWN: PASS" % name.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
