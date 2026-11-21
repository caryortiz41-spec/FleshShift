extends SceneTree
## World VI creature visuals must preserve original attacks and intro timing.
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:Node2D=(load("res://library.tscn") as PackedScene).instantiate()
    root.add_child(stage)
    current_scene=stage
    await process_frame
    stage.set_process(false)
    stage.player.set_physics_process(false)
    # Launch in a fresh run to inspect the scripted giant ink blob.
    if stage._entry_blob!=null:
        var blob:Node2D=stage._entry_blob
        blob.set_process(false)
        var spits:int=0
        blob.player_spat.connect(func()->void:spits+=1)
        blob._process(1.48)
        assert(blob.state==1)
        blob._process(1.02)
        assert(blob.state==2 and blob.emitted)
        print("INK BLOB APPROACH, RETCH AND SPIT EVENT: PASS")
    var scribes:Array=get_nodes_in_group("library_enemy")
    assert(scribes.size()>=9)
    var scribe:Node2D=scribes[0]
    scribe.set_process(false)
    scribe._process(.13)
    assert(scribe.elapsed>.1 and scribe.health==scribe.max_health)
    scribe.warning=.20
    scribe._process(.24)
    assert(scribe.shot_count==3)
    print("INK SCRIBE ANIMATION PRESERVES THREE-SHARD VOLLEY: PASS")
    var bombers:Array=get_nodes_in_group("library_ink_bomber")
    assert(bombers.size()==4)
    var bomber:Node2D=bombers[0]
    bomber.set_process(false)
    stage.player.global_position=bomber.global_position+Vector2(100,0)
    bomber._process(.03)
    assert(bomber.triggered and bomber.warning>0)
    stage.player.global_position+=Vector2(300,0)
    bomber._process(.88)
    assert(not is_instance_valid(bomber) or bomber.is_queued_for_deletion())
    print("INK BOMBER PULSE PRESERVES DODGEABLE BLAST WARNING: PASS")
    var author:Node2D=stage.author
    author.set_process(false)
    author.begin_entrance()
    for i in range(34):author._process(.1)
    assert(author.entrance_complete)
    author.active=true
    author.ink_shift_clock=5.2
    author._process(.02)
    assert(author.ink_shift_warning>0)
    author._process(.93)
    assert(author.ink_shift_recovery>0)
    print("AUTHOR BLINK, QUILL AND ROBE ANIMATION PRESERVE INK TELEPORT: PASS")
    quit(0)
