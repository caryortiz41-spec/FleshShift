extends SceneTree
## Repeated ground hazards must honor boss teleport and invulnerability rules.
const POD=preload("res://spore_pod.gd")
const INK=preload("res://ink_fissure.gd")
const BONE=preload("res://bone_spike_wave.gd")
const PROTECTED=preload("res://tests/phase_protected_boss_dummy.gd")
const DUMMY=preload("res://tests/signature_target_dummy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var boss:Node2D=PROTECTED.new()
    arena.add_child(boss)
    boss.global_position=Vector2(80,0)
    var minion:Node2D=DUMMY.new()
    arena.add_child(minion)
    minion.global_position=Vector2(70,0)
    var pod:Node2D=POD.new()
    arena.add_child(pod)
    pod.set_physics_process(false)
    pod.global_position=Vector2.ZERO
    pod._burst()
    pod._cloud_pulse()
    assert(boss.hits==0 and minion.hits==1)
    boss.vulnerable=true
    pod._cloud_pulse()
    assert(boss.hits==1 and minion.hits==2)
    print("SPORE CLOUD SKIPS IMMUNE BOSS, LATER PULSE HITS EXPOSED BOSS: PASS")
    boss.vulnerable=false
    var ink:Node2D=INK.new()
    arena.add_child(ink)
    ink.set_physics_process(false)
    ink.global_position=Vector2.ZERO
    ink.facing=1
    ink._pulse()
    assert(boss.hits==1 and minion.hits==3)
    boss.vulnerable=true
    ink._pulse()
    assert(boss.hits==2 and minion.hits==4)
    print("INK FISSURE SKIPS IMMUNE BOSS WITHOUT WASTING ITS PULSE BUDGET: PASS")
    boss.vulnerable=false
    var spikes:Node2D=BONE.new()
    arena.add_child(spikes)
    spikes.set_physics_process(false)
    spikes.global_position=Vector2.ZERO
    spikes.facing=1
    spikes._erupt(0)
    assert(boss.hits==2 and minion.hits==5)
    assert(boss not in spikes.struck)
    boss.vulnerable=true
    spikes._erupt(1)
    # Move into spike two to verify the target wasn't marked as struck early.
    assert(boss.hits==2)
    boss.global_position=Vector2(185,0)
    spikes._erupt(1)
    assert(boss.hits==3)
    print("BONE SPIKES IGNORE IMMUNE BOSS AND CAN HIT AFTER IT REAPPEARS: PASS")
    quit(0)
