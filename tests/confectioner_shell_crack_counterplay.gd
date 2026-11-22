extends SceneTree
const CHEF=preload("res://confectioner.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.global_position=Vector2(150,0)
    var chef:Node2D=CHEF.new()
    arena.add_child(chef)
    chef.set_process(false)
    chef.visible=true
    chef.active=true
    chef.target=hero
    chef.warning=.61
    chef.take_damage(27)
    assert(chef.warning==.61 and chef.shell_crack_count==0)
    chef.take_damage(70)
    assert(chef.warning==0 and chef.shell_crack_count==1)
    assert(chef.shell_crack_time>0 and chef.shell_crack_lockout>3)
    print("SUGAR SHELL INTERRUPT REQUIRES HEAVY HIT DURING WARNING: PASS")
    chef.warning=.63
    chef.take_damage(78)
    assert(chef.warning==.63 and chef.shell_crack_count==1)
    chef._process(.58)
    assert(chef.shell_crack_time==0)
    assert(chef.shell_crack_lockout>0)
    print("SHELL CRACK CANNOT STUN-LOCK BOSS AND VISUAL EXPIRES: PASS")
    chef.health=chef.MAX_HEALTH*.5+4
    chef.phase=1
    chef.warning=.48
    chef.take_damage(85)
    assert(chef.health<chef.MAX_HEALTH*.5)
    chef._process(.04)
    assert(chef.phase==2)
    print("SUGAR BOSS PHASE TWO STILL TRIGGERS DURING REACTION LOCKOUT: PASS")
    chef.shell_crack_lockout=0.0
    chef.warning=.5
    chef.take_damage(75)
    assert(chef.warning==0 and chef.shell_crack_count==2)
    print("PHASE TWO RETAINS ITS OWN INTERRUPT WINDOW: PASS")
    quit(0)
