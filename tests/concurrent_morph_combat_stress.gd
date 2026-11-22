extends SceneTree
## Concurrent morph attacks with real targets must expire cleanly across waves.
const ATTACKS=[
    "hero_signature_projectile","phoenix_feather","spore_pod",
    "gravity_well","ink_fissure","chrono_echo","mirror_prism",
    "glutton_chomp","bone_spike_wave","molten_impact",
    "leviathan_pressure_wave"
]
const DUMMY=preload("res://tests/signature_target_dummy.gd")
const BOSS=preload("res://tests/phase_protected_boss_dummy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:CharacterBody2D=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    hero.global_position=Vector2(-2000,-2000)
    var overall_hits:int=0
    for wave in range(5):
        var origin:Vector2=Vector2(1200+wave*800,1500)
        var target:Node2D=DUMMY.new()
        arena.add_child(target)
        target.global_position=origin+Vector2(100,0)
        var protected:Node2D=BOSS.new()
        arena.add_child(protected)
        protected.global_position=origin+Vector2(100,0)
        var effects:Array[Node2D]=[]
        for attack_name in ATTACKS:
            var effect:Node2D=(load("res://"+attack_name+".gd") as GDScript).new()
            if attack_name=="hero_signature_projectile":
                effect.kind=effect.GOLEM_HEAD
                effect.direction=1.0
            if attack_name=="phoenix_feather":
                effect.direction=Vector2.RIGHT
            if attack_name=="leviathan_pressure_wave":
                effect.direction=1.0
            if attack_name in ["mirror_prism","ink_fissure","bone_spike_wave","molten_impact","glutton_chomp","chrono_echo"]:
                effect.facing=1.0
            if attack_name=="gravity_well":
                effect.direction=1.0
            effect.shooter=hero
            arena.add_child(effect)
            effect.set_physics_process(false)
            effect.global_position=origin
            effects.append(effect)
        await process_frame
        # Simulate up to 5.5 seconds while all effects overlap in space.
        for tick in range(55):
            for effect in effects:
                if is_instance_valid(effect) and not effect.is_queued_for_deletion():
                    effect._physics_process(.1)
            await process_frame
        for effect in effects:
            assert(not is_instance_valid(effect))
        assert(protected.hits==0)
        assert(target.hits>0)
        overall_hits+=target.hits
        print("COMBAT STRESS WAVE %d: 11 EFFECTS FREED, %d VALID HITS, PROTECTED BOSS SAFE: PASS" % [wave+1,target.hits])
        target.queue_free()
        protected.queue_free()
        await process_frame
    assert(overall_hits>=20)
    print("FIVE WAVES, 55 TEMPORARY ATTACK INSTANCES, %d VALID HITS: PASS" % overall_hits)
    quit(0)
