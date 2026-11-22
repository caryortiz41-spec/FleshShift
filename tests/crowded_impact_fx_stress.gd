extends SceneTree
## Many accepted attack flashes may coexist briefly during wide morph supers.
const FX=preload("res://combat_impact_fx.gd")
const WAVE_COUNT:=4
const BURSTS_PER_WAVE:=40
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var source:=Node2D.new()
    arena.add_child(source)
    var max_simultaneous:int=0
    for wave in range(WAVE_COUNT):
        var effects:Array[Node2D]=[]
        for index in range(BURSTS_PER_WAVE):
            source.global_position=Vector2(170+index*17,250+wave*40)
            var damage:float=15.0 if index%3==0 else (45.0 if index%3==1 else 92.0)
            var burst:Node2D=FX.spawn(source,damage,.7)
            assert(burst!=null and burst.get_child_count()==0)
            burst.set_process(false)
            effects.append(burst)
        assert(effects.size()==BURSTS_PER_WAVE)
        max_simultaneous=maxi(max_simultaneous,effects.size())
        for advance in range(4):
            for effect in effects:
                if is_instance_valid(effect) and not effect.is_queued_for_deletion():
                    effect._process(.10)
            await process_frame
        for effect in effects:
            assert(not is_instance_valid(effect))
        assert(arena.get_child_count()==1)
        print("IMPACT STRESS WAVE %d: %d LIGHT/HEAVY/CRUSHING EFFECTS FREED: PASS" % [wave+1,BURSTS_PER_WAVE])
    assert(max_simultaneous==BURSTS_PER_WAVE)
    print("ALL 160 IMPACT BURSTS RELEASED; NO RESIDUAL NODES: PASS")
    quit(0)
