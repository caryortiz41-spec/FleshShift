extends SceneTree
## Native physics + enemy AI GPU encounter, not manual enemy ticking.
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
    hero.set_physics_process(false)
    hero.global_position=Vector2(3190,491)
    hero.max_health=900
    hero.health=900
    hero._form=3
    hero._meters[3]=100
    hero.charge=100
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
    var folder:String="res://qa/screenshots/crowded_ai_combat"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    var spans:Array[float]=[]
    var total_warning_frames:int=0
    var total_contacts:int=0
    var super_damage_hits:int=0
    var max_simultaneous_warnings:int=0
    var opening_health:float=hero.health
    var previous_health:float=hero.health
    var stamp:int=Time.get_ticks_usec()
    for frame in range(FRAMES):
        if frame==110:
            # Cast through the player's real super input and targeting.
            assert(hero.can_cast_super())
            Input.action_press("super")
            hero._physics_process(1.0/60.0)
            Input.action_release("super")
            for foe in actors:
                if foe.health<320:
                    super_damage_hits+=1
            assert(hero._meters[3]==0 and hero.shared_super_remaining>0)
        await physics_frame
        await process_frame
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
            assert(shot.save_png(ProjectSettings.globalize_path(folder+"/super_and_ai.png"))==OK)
            print("REAL AI COMBAT SUPER GPU FRAME: PASS")
    var moved:int=0
    var furthest:float=0.0
    for i in range(actors.size()):
        var delta:float=actors[i].global_position.distance_to(starting_positions[i])
        furthest=maxf(furthest,delta)
        if delta>6:moved+=1
    spans.sort()
    var sum_ms:float=0.0
    for ms in spans:sum_ms+=ms
    print("AI COMBAT: %d ENEMIES, %d MOVED, MAX MOTION %.1fPX, %d WARNING FRAMES, %d SIMULTANEOUS WARNINGS" % [
        COUNT,moved,furthest,total_warning_frames,max_simultaneous_warnings])
    print("REAL ATTACKS: %d PLAYER DAMAGE EVENTS, %.1f HP LOST; PHOENIX SUPER HIT %d ENEMIES" % [
        total_contacts,opening_health-hero.health,super_damage_hits])
    print("AI GPU FRAME PACING: mean %.2fms, median %.2fms, p95 %.2fms" % [
        sum_ms/spans.size(),spans[spans.size()/2],spans[int((spans.size()-1)*.95)]])
    assert(moved>=8)
    assert(total_warning_frames>0 and max_simultaneous_warnings>=2)
    assert(total_contacts>0 and hero.health<opening_health)
    assert(super_damage_hits>=3)
    assert(hero.health>0)
    print("REAL ENEMY AI, ACTUAL ATTACK WARNINGS AND SUPER HIT CONFIRMED: PASS")
    if is_instance_valid(hero._super_sound_player):
        hero._super_sound_player.stop()
        hero._super_sound_player.stream=null
    await process_frame
    current_scene=null
    stage.queue_free()
    await process_frame
    await process_frame
    quit(0)
