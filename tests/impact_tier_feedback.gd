extends SceneTree
## Shared hit FX use different visual tiers but never create damaging objects.
const FX=preload("res://combat_impact_fx.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var stage:=Node2D.new()
    root.add_child(stage)
    var source:=Node2D.new()
    stage.add_child(source)
    source.global_position=Vector2(440,480)
    var cases:Array=[
        [8.0,0],
        [31.99,0],
        [32.0,1],
        [69.99,1],
        [70.0,2],
        [165.0,2]
    ]
    for item in cases:
        var damage:float=item[0]
        var expected_tier:int=item[1]
        var fx:Node2D=FX.spawn(source,damage)
        assert(fx!=null)
        assert(fx.hit_tier==expected_tier)
        assert(is_equal_approx(fx.last_damage,damage))
        assert(fx.global_position==source.global_position)
        assert(fx.get_child_count()==0)
        assert(not fx is CollisionObject2D)
        fx.set_process(false)
        fx._process(fx.DURATION*.5)
        assert(not fx.is_queued_for_deletion())
        fx._process(fx.DURATION*.51)
        assert(fx.is_queued_for_deletion())
        print("HIT %.2f TIER %d NONCOLLIDING, FINITE LIFETIME: PASS" % [damage,expected_tier])
        await process_frame
    assert(stage.get_child_count()==1)
    print("ALL HIT FEEDBACK EFFECTS CLEAN UP WITHOUT A NEW ATTACK: PASS")
    quit(0)
