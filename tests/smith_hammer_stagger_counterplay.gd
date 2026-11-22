extends SceneTree
## Heavy counters to a normal hammer windup, not a scripted floor collapse.
const SMITH=preload("res://first_smith.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.global_position=Vector2(120,0)
    var smith:Node2D=SMITH.new()
    arena.add_child(smith)
    smith.set_process(false)
    smith.active=true
    smith.visible=true
    smith.target=hero
    smith.phase=1
    smith.warning=.65
    smith.take_damage(35)
    assert(smith.warning==.65 and smith.interrupted_hammer_count==0)
    smith.take_damage(76)
    assert(smith.warning==0 and smith.interrupted_hammer_count==1)
    assert(smith.hammer_recoil_time>0 and smith.hammer_interrupt_lockout>3)
    print("HEAVY DAMAGE CANCELS NORMAL HAMMER WINDUP; WEAK HIT DOES NOT: PASS")
    smith.warning=.6
    smith.take_damage(96)
    assert(smith.warning==.6 and smith.interrupted_hammer_count==1)
    smith._process(.48)
    assert(smith.hammer_recoil_time==0)
    assert(smith.hammer_interrupt_lockout>0)
    print("INTERRUPT HAS LOCKOUT; RECOIL FINISHES: PASS")
    smith.warning=.6
    smith.take_damage(250)
    assert(smith.phase_transition_locked)
    assert(smith.slam_playing and smith.warning==0)
    var interrupted:int=smith.interrupted_hammer_count
    smith.take_damage(200)
    assert(smith.slam_playing and smith.interrupted_hammer_count==interrupted)
    smith._process(smith.SLAM_TOTAL+.1)
    assert(smith.slam_impact_done)
    print("PHASE ONE FLOOR-COLLAPSE CINEMATIC CANNOT BE INTERRUPTED: PASS")
    smith.resume_second_phase()
    smith.hammer_interrupt_lockout=0.0
    smith.warning=.45
    var hp:float=smith.health
    smith.take_damage(82)
    assert(smith.health==hp-82)
    assert(smith.warning==0 and smith.interrupted_hammer_count==interrupted+1)
    print("PHASE TWO HAMMER HAS INTERRUPT WINDOW AFTER LOCKOUT: PASS")
    quit(0)
