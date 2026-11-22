extends SceneTree
## Real Human dodge versus all Confectioner candy patterns in both phases.
const CHEF=preload("res://confectioner.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero._form=0
    hero.max_health=500
    hero.health=500
    var chef:Node2D=CHEF.new()
    stage.add_child(chef)
    chef.set_process(false)
    chef.position=Vector2(3200,320)
    chef.active=true
    chef.visible=true
    chef.target=hero
    for phase in [1,2]:
        chef.phase=phase
        for pattern in range(3):
            chef.pattern=pattern
            hero.global_position=chef.global_position+Vector2(110,0)
            chef.marked=hero.global_position
            hero._hurt_time=0
            hero._dodge_remaining=0
            hero._dodge_cooldown=0
            hero._facing=-1
            var before:float=hero.health
            Input.action_press("dodge")
            hero._physics_process(1.0/60.0)
            Input.action_release("dodge")
            assert(hero._dodge_remaining>0)
            assert(chef.warned_attack_contains(hero.global_position))
            chef._attack()
            assert(hero.health==before)
            hero._physics_process(.35)
            assert(hero._dodge_remaining==0)
            hero._hurt_time=0
            hero.global_position=chef.global_position+Vector2(110,0)
            chef.marked=hero.global_position
            assert(chef.warned_attack_contains(hero.global_position))
            chef._attack()
            var expected:int=([28,25,31] if phase==1 else [35,34,41])[pattern]
            assert(is_equal_approx(hero.health,before-expected))
            print("CONFECTIONER PHASE %d PATTERN %d DODGE / ORIGINAL %d DAMAGE: PASS" % [phase,pattern,expected])
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
