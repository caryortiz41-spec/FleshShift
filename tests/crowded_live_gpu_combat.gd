extends SceneTree
## Live GPU crowded-combat diagnostic on Genesis. Not a hardware guarantee.
const FX=preload("res://combat_impact_fx.gd")
const ENEMY=preload("res://enemy.gd")
const ENEMIES:=15
const FRAMES:=180
const IMPACTS_PER_VOLLEY:=18
func _initialize()->void:
    call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://main.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    var hero:CharacterBody2D=stage.player
    hero.set_physics_process(false)
    hero.global_position=Vector2(2750,485)
    var camera:Camera2D=null
    for child in hero.get_children():
        if child is Camera2D:
            camera=child
    assert(camera!=null)
    camera.make_current()
    camera.position_smoothing_enabled=false
    camera.limit_left=-10000
    camera.limit_right=10000
    camera.reset_smoothing()
    var actors:Array[Node2D]=[]
    var original_enemies:Array=get_nodes_in_group("enemy")
    for foe in original_enemies:
        foe.set_physics_process(false)
        if foe.has_method("set_process"):foe.set_process(false)
    for index in range(ENEMIES):
        var enemy:CharacterBody2D=ENEMY.new()
        enemy.kind=index%3
        stage.add_child(enemy)
        enemy.global_position=hero.global_position+Vector2(-260+(index%8)*75,-22+(index/8)*55)
        enemy.set_physics_process(false)
        enemy.health=150
        enemy.max_health=150
        actors.append(enemy)
    for frame in range(18):
        await process_frame
    var folder:String="res://qa/screenshots/crowded_combat"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
    var intervals:Array[float]=[]
    var active_peak:int=0
    var fired:int=0
    var stamp:int=Time.get_ticks_usec()
    for frame in range(FRAMES):
        if frame%18==0:
            for index in range(IMPACTS_PER_VOLLEY):
                var actor:Node2D=actors[(index+frame/18)%actors.size()]
                var damage:float=11.0 if index%3==0 else (42.0 if index%3==1 else 88.0)
                var fx:Node2D=FX.spawn(actor,damage,1.0)
                assert(fx!=null)
                fired+=1
        for index in range(actors.size()):
            var enemy:Node2D=actors[index]
            enemy._physics_process(1.0/60.0)
            enemy.queue_redraw()
        await process_frame
        var now:int=Time.get_ticks_usec()
        intervals.append(float(now-stamp)*.001)
        stamp=now
        if frame==90:
            var screenshot:Image=root.get_viewport().get_texture().get_image()
            assert(screenshot!=null and screenshot.get_width()>=640)
            var capture_path:String=folder+"/mid_volley.png"
            assert(screenshot.save_png(ProjectSettings.globalize_path(capture_path))==OK)
            print("CROWDED BATTLE GPU SCREENSHOT: PASS")
        var active:int=0
        for child in stage.get_children():
            if child is Node2D and child.get_script()==FX:
                active+=1
        active_peak=maxi(active_peak,active)
    intervals.sort()
    var sum_ms:float=0.0
    for interval in intervals:
        sum_ms+=interval
    print("CROWDED LIVE COMBAT: %d ENEMIES, %d ACCEPTED IMPACT VISUALS, PEAK %d LIVE BURSTS" % [ENEMIES,fired,active_peak])
    print("CROWDED GPU FRAME PACING: mean %.2fms, median %.2fms, p95 %.2fms" % [sum_ms/intervals.size(),intervals[intervals.size()/2],intervals[int((intervals.size()-1)*.95)]])
    assert(fired==180 and active_peak>0)
    for settle in range(30):
        await process_frame
    for child in stage.get_children():
        if child is Node2D and child.get_script()==FX:
            assert(false,"Impact nodes retained after effect lifetime")
    print("CROWDED GPU COMBAT EFFECTS RELEASE CLEANLY: PASS")
    current_scene=null
    stage.queue_free()
    await process_frame
    quit(0)
