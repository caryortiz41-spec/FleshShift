extends SceneTree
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
        var cps:Array=stage.CHECKPOINT_POSITIONS if name=="main" else (stage.TOYBOX_CHECKPOINTS if name=="toybox" else stage.CHECKPOINTS)
        for i in [1,2]:
            var hazard:Node2D=stage.get_node("ExtendedHazard%d" % i)
            var cp_nearest:float=INF
            var cp_index:int=-1
            for j in range(cps.size()):
                var dist:float=hazard.global_position.distance_to(cps[j])
                if dist<cp_nearest:
                    cp_nearest=dist
                    cp_index=j
            var enemy_nearest:float=INF
            var nearest_name:String=""
            var nearest_x:float=0.0
            for enemy in get_nodes_in_group("enemy"):
                if enemy is Node2D and enemy!=hazard:
                    var enemy_distance:float=enemy.global_position.distance_to(hazard.global_position)
                    if enemy_distance<enemy_nearest:
                        enemy_nearest=enemy_distance
                        nearest_name=enemy.name
                        nearest_x=enemy.global_position.x
            if name in ["main","toybox","spore","forge"]:
                var nearby:Array=[]
                for enemy in get_nodes_in_group("enemy"):
                    if enemy is Node2D and absf(enemy.global_position.x-hazard.global_position.x)<270:
                        nearby.append("%s:%.0f" % [enemy.name,enemy.global_position.x])
                print("%s TRAP%d hazard=%.0f checkpoint=%.0f nearby=[%s]" % [
                    name,i,hazard.global_position.x,cps[cp_index].x,", ".join(nearby)])
            else:
                print("%s TRAP%d closest_cp=%.0f closest_enemy=%.0f" % [name,i,cp_nearest,enemy_nearest])
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
