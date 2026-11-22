extends SceneTree
## Real Human dodge and counterattack during active enemy AI and contact.
const ENEMY=preload("res://enemy.gd")
const FRAMES:=240
const COUNT:=12
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(true)
    hero.global_position=Vector2(3190,491)
    hero.max_health=900
    hero.health=900
    hero._form=0
    hero.charge=0
    hero.shared_super_remaining=0
    hero.morph_lock_remaining=0
    hero.transport_locked=false
    hero.parasite_stage=1
    var camera:Camera2D=null
    for node in hero.get_children():
        if node is Camera2D:camera=node
    assert(camera!=null)
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    camera.reset_smoothing()
    for existing in get_nodes_in_group("enemy"):
        existing.set_physics_process(false)
        existing.set_process(false)
    var actors:Array[CharacterBody2D]=[]
    var starting_positions:Array[Vector2]=[]
    for i in range(COUNT):
        var foe:CharacterBody2D=ENEMY.new()
        foe.kind=i%3
        stage.add_child(foe)
        foe.global_position=Vector2(3020+(i%6)*54,465+(i/6)*8)
        foe.max_health=320
        foe.health=320
        foe._special_clock=2.85
        actors.append(foe)
        starting_positions.append(foe.global_position)
    var folder:String="res://qa/screenshots/crowded_dodge_ai_combat"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    var spans:Array[float]=[]
    var total_warning_frames:int=0
    var total_contacts:int=0
    var counterattack_hits:int=0
    var dodge_triggered:bool=false
    var dodge_blocked:bool=false
    var cooldown_held:bool=false
    var damage_after_dodge:bool=false
    var max_simultaneous_warnings:int=0
    var opening_health:float=hero.health
    var previous_health:float=hero.health
    var hero_start_x:float=hero.global_position.x
    var hero_min_x:float=hero_start_x
    var hero_max_x:float=hero_start_x
    var hp_before_counter:Array[float]=[]
    var stamp:int=Time.get_ticks_usec()
    for frame in range(FRAMES):
        # Exercise real player locomotion, letting Godot invoke physics
        # naturally, instead of manually stepping the hero.
        var left:bool=(frame>=12 and frame<66) or (frame>=137 and frame<171)
        var right:bool=(frame>=70 and frame<106) or (frame>=178 and frame<217)
        if left:
            Input.action_press("ui_left")
            Input.action_release("ui_right")
        elif right:
            Input.action_press("ui_right")
            Input.action_release("ui_left")
        else:
            Input.action_release("ui_left")
            Input.action_release("ui_right")
        if frame==52:
            hero._facing=1
            Input.action_press("dodge")
        if frame==55:
            Input.action_release("dodge")
        if frame==57:
            dodge_triggered=hero._dodge_remaining>0 and hero._dodge_cooldown>0
            var before:float=hero.health
            hero.take_damage(19)
            dodge_blocked=is_equal_approx(hero.health,before)
        if frame==72:
            # An early second dodge must not bypass cooldown.
            Input.action_press("dodge")
        if frame==75:
            Input.action_release("dodge")
            cooldown_held=hero._dodge_remaining==0 and hero._dodge_cooldown>0
        if frame==105:
            # Aim at a live member of the active encounter, not a dummy.
            hero._facing=1
            var near:CharacterBody2D=actors[4]
            near.global_position=hero.global_position+Vector2(48,-9)
            for foe in actors:
                hp_before_counter.append(foe.health)
            hero._attack_time=0
            Input.action_press("attack")
        if frame==108:
            Input.action_release("attack")
        await physics_frame
        await process_frame
        hero_min_x=minf(hero_min_x,hero.global_position.x)
        hero_max_x=maxf(hero_max_x,hero.global_position.x)
        if frame==115:
            for i in range(actors.size()):
                if actors[i].health<hp_before_counter[i]:
                    counterattack_hits+=1
            assert(counterattack_hits>0)
        if frame==130:
            # After the I-frame window, a fresh hit must be accepted.
            hero._hurt_time=0.0
            var before:float=hero.health
            hero.take_damage(7)
            damage_after_dodge=is_equal_approx(hero.health,before-7.0)
        var now:int=Time.get_ticks_usec()
        spans.append(float(now-stamp)*.001)
        stamp=now
        var simultaneous:int=0
        for foe in actors:
            if foe._warn>0:
                simultaneous+=1
                total_warning_frames+=1
        max_simultaneous_warnings=maxi(max_simultaneous_warnings,simultaneous)
        if hero.health<previous_health:
            total_contacts+=1
        previous_health=hero.health
        if frame==120:
            var shot:Image=root.get_viewport().get_texture().get_image()
            assert(shot!=null and shot.get_width()>=640)
            assert(shot.save_png(ProjectSettings.globalize_path(folder+"/dodge_counter_ai.png"))==OK)
            print("HUMAN DODGE COUNTER AI GPU FRAME: PASS")
    var moved:int=0
    var furthest:float=0.0
    for i in range(actors.size()):
        var delta:float=actors[i].global_position.distance_to(starting_positions[i])
        furthest=maxf(furthest,delta)
        if delta>6:moved+=1
    spans.sort()
    var sum_ms:float=0.0
    for ms in spans:sum_ms+=ms
    print("DODGE AI COMBAT: %d ENEMIES, %d MOVED, MAX MOTION %.1fPX, %d WARNING FRAMES, %d SIMULTANEOUS WARNINGS" % [
        COUNT,moved,furthest,total_warning_frames,max_simultaneous_warnings])
    print("MOVING HUMAN SPAN: %.1f-%.1f PX; CONTACT EVENTS %d; %d ENEMIES COUNTERATTACKED" % [
        hero_min_x,hero_max_x,total_contacts,counterattack_hits])
    print("DODGE AI GPU FRAME PACING: mean %.2fms, median %.2fms, p95 %.2fms" % [
        sum_ms/spans.size(),spans[spans.size()/2],spans[int((spans.size()-1)*.95)]])
    assert(moved>=8)
    assert(hero_max_x-hero_min_x>=50)
    assert(total_warning_frames>0 and max_simultaneous_warnings>=2)
    assert(total_contacts>0 and hero.health<opening_health)
    assert(dodge_triggered and dodge_blocked and cooldown_held and damage_after_dodge)
    assert(counterattack_hits>=1)
    assert(hero.health>0)
    print("MOVING HUMAN, I-FRAMES, COOLDOWN, REAL AI AND COUNTERATTACK: PASS")
    Input.action_release("ui_left")
    Input.action_release("ui_right")
    Input.action_release("dodge")
    Input.action_release("attack")
    if is_instance_valid(hero._super_sound_player):
        hero._super_sound_player.stop()
        hero._super_sound_player.stream=null
    await process_frame
    current_scene=null
    stage.queue_free()
    await process_frame
    await process_frame
    quit(0)
