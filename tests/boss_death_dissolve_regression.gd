extends SceneTree
## Every boss leaves a timed noncolliding dissolve after its real death action.
const DEATH_FX=preload("res://combat_death_fx.gd")
const BOSS_SCRIPTS=[
    "boss","dollmaker","skywhale","confectioner","first_smith","unmaking",
    "bone_cathedral","spore_queen","inverted_monarch","unwritten_author",
    "last_clockkeeper","other_self"
]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    for script_name in BOSS_SCRIPTS:
        var boss:Node2D=(load("res://%s.gd" % script_name) as Script).new()
        arena.add_child(boss)
        boss.set_process(false)
        boss.set_physics_process(false)
        boss.global_position=Vector2(220,360)
        if script_name=="boss":
            boss.encounter_active=true
            boss.entrance_complete=true
        elif script_name=="skywhale":
            boss.state="fight"
        elif script_name=="dollmaker":
            boss.encounter_active=true
        else:
            boss.active=true
        if script_name=="first_smith":boss.phase=2
        if script_name=="unmaking":
            boss.regeneration_used=true
            boss.regeneration_casting=false
            boss.phase=2
        boss.health=100.0
        boss.take_damage(1000.0)
        assert(boss.is_queued_for_deletion())
        var death_fx:Array[Node2D]=[]
        for child in arena.get_children():
            if child.get_script()==DEATH_FX:death_fx.append(child)
        assert(death_fx.size()==1)
        var effect:Node2D=death_fx[0]
        assert(effect.get_child_count()==0)
        assert(effect.radius>0.0)
        effect._process(effect.DURATION+.01)
        assert(effect.is_queued_for_deletion())
        await process_frame
        print("%s DEFEAT DISSOLVE SPAWNS AND EXPIRES: PASS" % script_name)
    arena.queue_free()
    await process_frame
    quit(0)
