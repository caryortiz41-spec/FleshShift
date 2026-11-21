extends SceneTree
const EFFECT=preload("res://combat_impact_fx.gd")
## Verifies all late-campaign enemies/bosses spawn impact only on accepted hits.
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var specs:Array=[
        ["spore","spore_enemy.gd","queen"],
        ["gravity","gravity_enemy.gd","monarch"],
        ["library","library_enemy.gd","author"],
        ["clockwork","clockwork_enemy.gd","clockkeeper"],
        ["mirror","mirror_enemy.gd","other_self"],
        ["sugar","sugar_enemy.gd","confectioner"],
        ["graveyard","bone_enemy.gd","bone_cathedral"],
        ["forge","forge_enemy.gd","first_smith"],
        ["void","void_enemy.gd","unmaking"]
    ]
    for spec in specs:
        var world:String=spec[0]
        var scene:Node2D=(load("res://%s.tscn"%world) as PackedScene).instantiate()
        root.add_child(scene)
        current_scene=scene
        await process_frame
        scene.set_process(false)
        scene.player.set_physics_process(false)
        var enemy:Node2D=null
        for candidate in get_nodes_in_group("enemy"):
            if not is_instance_valid(candidate):continue
            if candidate.get_script() != null and candidate.get_script().resource_path=="res://%s"%spec[1]:
                enemy=candidate
                break
        assert(enemy!=null)
        enemy.set_process(false)
        if enemy is CharacterBody2D:enemy.set_physics_process(false)
        var enemy_hp:float=enemy.health
        var enemy_parent:Node=enemy.get_parent()
        enemy.take_damage(8.0)
        assert(enemy.health<enemy_hp)
        var fx1:Node2D=_find_impact(enemy_parent)
        assert(fx1!=null and fx1.get_child_count()==0)
        print("%s ENEMY ACTUAL DAMAGE SPAWNS NONCOLLIDING IMPACT: PASS"%world.to_upper())
        var boss:Node2D=scene.get(spec[2])
        assert(boss!=null)
        boss.set_process(false)
        if boss is CharacterBody2D:boss.set_physics_process(false)
        boss.active=true
        var boss_hp:float=boss.health
        var boss_parent:Node=boss.get_parent()
        var count_before:int=_impact_count(boss_parent)
        boss.take_damage(11.0)
        assert(boss.health<boss_hp)
        assert(_impact_count(boss_parent)==count_before+1)
        print("%s BOSS ACCEPTED DAMAGE SPAWNS LARGER IMPACT: PASS"%world.to_upper())
        if world=="spore":
            boss.ceiling_mode=true
            boss.floor_recovery=0
            var count:int=_impact_count(boss_parent)
            boss.take_damage(9.0)
            assert(_impact_count(boss_parent)==count)
            print("CEILING INVULNERABILITY PRODUCES NO FALSE IMPACT: PASS")
        if world=="void":
            boss.regeneration_casting=true
            var count:int=_impact_count(boss_parent)
            boss.take_damage(9.0)
            assert(_impact_count(boss_parent)==count)
            print("REGENERATION INVULNERABILITY PRODUCES NO FALSE IMPACT: PASS")
        current_scene=null
        scene.queue_free()
        await process_frame
    quit(0)
func _find_impact(parent:Node)->Node2D:
    for node in parent.get_children():
        if node.get_script()==EFFECT:
            return node
    return null
func _impact_count(parent:Node)->int:
    var count:int=0
    for node in parent.get_children():
        if node.get_script()==EFFECT:count+=1
    return count
