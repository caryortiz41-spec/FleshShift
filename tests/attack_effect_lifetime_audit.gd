extends SceneTree
## Repeated combat effect lifetime/cleanup sanity across all timed signatures.
const EFFECTS=[
    "hero_signature_projectile","phoenix_feather","spore_pod",
    "gravity_well","ink_fissure","chrono_echo","mirror_prism",
    "glutton_chomp","bone_spike_wave","molten_impact",
    "leviathan_pressure_wave"
]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.global_position=Vector2(-2000,-2000)
    # Three waves catch effects that survive their first lifetime by mistake.
    for wave in range(3):
        var created:Array[Node2D]=[]
        for name in EFFECTS:
            var path:String="res://"+name+".gd"
            var effect:Node2D=(load(path) as GDScript).new()
            if name=="hero_signature_projectile":
                effect.shooter=hero
            elif name=="phoenix_feather" or name=="spore_pod" or name=="gravity_well" or name=="ink_fissure" or name=="chrono_echo" or name=="mirror_prism" or name=="bone_spike_wave" or name=="molten_impact" or name=="leviathan_pressure_wave":
                effect.shooter=hero
            elif name=="glutton_chomp":
                effect.shooter=hero
            arena.add_child(effect)
            effect.global_position=Vector2(1400+wave*210,1500)
            effect.set_physics_process(false)
            created.append(effect)
        await process_frame
        for tick in range(50):
            for effect in created:
                if is_instance_valid(effect) and not effect.is_queued_for_deletion():
                    effect._physics_process(.10)
            await process_frame
        for effect in created:
            assert(not is_instance_valid(effect))
        print("TEMPORARY ATTACK EFFECTS CLEANUP WAVE %d / %d TYPES: PASS" % [wave+1,EFFECTS.size()])
    quit(0)
