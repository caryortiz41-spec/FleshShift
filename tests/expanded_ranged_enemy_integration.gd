extends SceneTree
## Ranged enemies from actual late chapters fire projectiles that remain active.
const CASES=["clockwork","library","gravity"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for name in CASES:
        var stage:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        stage.player.set_physics_process(false)
        var hero:CharacterBody2D=stage.player
        hero.global_position=Vector2(4760,490)
        hero._hurt_time=0
        hero.health=hero.max_health
        var foes:Array=get_nodes_in_group(name+"_enemy")
        assert(not foes.is_empty())
        var shooter:Node2D=foes[0]
        shooter.set_process(false)
        shooter.global_position=Vector2(4460,490)
        shooter.center=shooter.position
        shooter.target=hero
        shooter.warning=.04
        shooter.cooldown=2.0
        if name=="gravity":shooter.aim=hero.global_position
        else:shooter.aim=Vector2.RIGHT
        var initial:int=stage.get_child_count()
        shooter._process(.05)
        var shots:Array=[]
        for child in stage.get_children():
            if child.get_script()!=null and child.get_script().resource_path.ends_with(
                {"clockwork":"clockwork_bolt.gd","library":"library_ink_bolt.gd","gravity":"gravity_disc.gd"}[name]):
                shots.append(child)
        var count:int=2 if name=="clockwork" else (3 if name=="library" else 1)
        assert(shots.size()>=count)
        for shot in shots:
            shot.set_process(false)
            shot._process(.10)
            assert(not shot.is_queued_for_deletion())
        print("%s: %d REAL ENEMY PROJECTILES SURVIVE EXPANDED CORRIDOR: PASS" % [name.to_upper(),shots.size()])
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
