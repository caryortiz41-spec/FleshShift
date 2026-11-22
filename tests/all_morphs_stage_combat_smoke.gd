extends SceneTree
## Real stage scenes exercise the exact hero attack entrypoints for all 16 forms.
## Save data is protected by qa/run_all_morph_combat_smoke.sh.
const STAGES=[
    "main","main","main","main","main","toybox","ocean","spore",
    "gravity","library","clockwork","mirror","sugar","graveyard","forge","void"
]
const EXPECTED=[
    "human","wolf","signature","phoenix_feather","parasite","signature",
    "leviathan_pressure_wave","spore_pod","gravity_well","ink_fissure",
    "chrono_echo","mirror_prism","glutton_chomp","bone_spike_wave",
    "molten_impact","chimera"
]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for form in range(16):
        var scene:Node2D=(load("res://"+STAGES[form]+".tscn") as PackedScene).instantiate()
        root.add_child(scene)
        current_scene=scene
        await process_frame
        scene.set_process(false)
        var hero:CharacterBody2D=scene.player
        hero.set_physics_process(false)
        hero.global_position=Vector2(3400,420)
        hero._form=form
        hero._facing=1
        hero.health=hero.max_health
        # Avoid stage AI injecting attacks during this deterministic integration run.
        for existing in get_nodes_in_group("enemy"):
            existing.remove_from_group("enemy")
        var prior:Array=scene.get_children()
        match form:
            0:hero._human_morning_star_attack()
            1:hero._start_wolf_pounce()
            2,5:hero._launch_signature_basic()
            3:hero._launch_phoenix_feathers()
            4:hero._parasite_tendril_attack()
            6:hero._launch_leviathan_pressure()
            7:hero._throw_spore_pod()
            8:hero._cast_gravity_well()
            9:hero._cast_ink_fissure()
            10:hero._cast_chrono_echo()
            11:hero._cast_mirror_prism()
            12:hero._start_glutton_chomp()
            13:hero._raise_bone_spikes()
            14:hero._slam_molten_hammer()
            15:hero._chimera_triad_attack()
        var expected:String=EXPECTED[form]
        if expected=="human":
            assert(hero._human_combo_step==1)
        elif expected=="wolf":
            assert(hero._wolf_pounce_time>0)
        elif expected=="parasite":
            assert(hero._parasite_lash_time>0)
        elif expected=="signature":
            var projectiles:int=0
            for node in scene.get_children():
                if node.get_script()!=null and node.get_script().resource_path=="res://hero_signature_projectile.gd":
                    projectiles+=1
            assert(projectiles==1)
        elif expected=="chimera":
            assert(hero._chimera_cycle_step==1)
        else:
            var nodes:Array=get_nodes_in_group(expected)
            assert(nodes.size()==(3 if form==3 else 1))
            for attack in nodes:
                attack.set_physics_process(false)
        print("%02d %-20s IN WORLD %-10s: PASS" % [form,hero.FORMS[form],STAGES[form].to_upper()])
        current_scene=null
        scene.queue_free()
        await process_frame
    quit(0)
