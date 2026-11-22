extends SceneTree
## Integration: actual boss scripts and chapter scenes must honor untouchable phases.
const WELL=preload("res://gravity_well.gd")
const CASES=[
    ["spore","queen","ceiling_mode"],
    ["library","author","ink_shift_warning"],
    ["mirror","other_self","step_warning"],
    ["void","unmaking","regeneration_casting"]
]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for case in CASES:
        var scene:Node2D=(load("res://"+case[0]+".tscn") as PackedScene).instantiate()
        root.add_child(scene)
        current_scene=scene
        await process_frame
        scene.set_process(false)
        scene.player.set_physics_process(false)
        var boss:Node2D=scene.get(case[1])
        assert(boss!=null)
        boss.set_process(false)
        if boss is CharacterBody2D:boss.set_physics_process(false)
        boss.visible=true
        boss.active=true
        boss.entrance_playing=false
        boss.entrance_complete=true
        boss.global_position=Vector2(3200,460)
        # Prevent incidental level foes from affecting this health check.
        for foe in get_nodes_in_group("enemy"):
            if foe!=boss:foe.remove_from_group("enemy")
        var hp:float=boss.health
        match case[2]:
            "ceiling_mode":
                boss.ceiling_mode=true
                boss.floor_recovery=0
            "ink_shift_warning":boss.ink_shift_warning=.45
            "step_warning":boss.step_warning=.45
            "regeneration_casting":boss.regeneration_casting=true
        var protected:Node2D=WELL.new()
        scene.add_child(protected)
        protected.set_physics_process(false)
        protected.global_position=boss.global_position
        protected._collapse()
        assert(boss.health==hp)
        assert(boss not in protected.locked_targets)
        match case[2]:
            "ceiling_mode":boss.ceiling_mode=false
            "ink_shift_warning":boss.ink_shift_warning=0
            "step_warning":boss.step_warning=0
            "regeneration_casting":boss.regeneration_casting=false
        var active:Node2D=WELL.new()
        scene.add_child(active)
        active.set_physics_process(false)
        active.global_position=boss.global_position
        active._collapse()
        assert(boss.health<hp)
        assert(is_equal_approx(hp-boss.health,active.BOSS_DAMAGE))
        print("%s REAL BOSS PROTECTED/EXPOSED DAMAGE: PASS" % String(case[0]).to_upper())
        current_scene=null
        scene.queue_free()
        await process_frame
    quit(0)
