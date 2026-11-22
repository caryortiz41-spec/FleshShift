extends SceneTree
## Candy squash is visual-only; fuse, explosion reach, and defuse remain authoritative.
const CANDY=preload("res://sugar_enemy.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    arena.add_child(hero)
    hero.add_to_group("player")
    hero.global_position=Vector2(200,450)
    for damage in [10.0,40.0,72.0]:
        var candy:Node2D=CANDY.new()
        arena.add_child(candy)
        candy.set_process(false)
        candy.global_position=Vector2(450,450)
        candy.target=hero
        candy.health=150.0
        candy.max_health=150.0
        var before:Vector2=candy.global_position
        candy.take_damage(damage)
        assert(is_equal_approx(candy.health,150.0-damage))
        assert(candy.candy_recoil_time==candy.CANDY_RECOIL_DURATION)
        assert(candy.candy_recoil_direction>0.0)
        assert(is_equal_approx(candy.candy_recoil_strength,.34 if damage<32 else (.66 if damage<70 else 1.0)))
        assert(candy.global_position==before)
        assert(candy.blast_contains(before+Vector2(194,0)))
        assert(not candy.blast_contains(before+Vector2(196,0)))
        candy._process(.15)
        assert(candy.candy_recoil_time>0.0)
        candy._process(.20)
        assert(candy.candy_recoil_time==0.0)
        candy.queue_free()
        await process_frame
        print("CANDY HIT %.0f: BODY RECOIL WITHOUT BLAST-RADIUS CHANGE: PASS"%damage)
    hero.global_position=Vector2(700,450)
    var reverse:Node2D=CANDY.new()
    arena.add_child(reverse)
    reverse.set_process(false)
    reverse.global_position=Vector2(450,450)
    reverse.target=hero
    reverse.take_damage(8.0)
    assert(reverse.candy_recoil_direction<0.0)
    print("CANDY RECOIL DIRECTION FOLLOWS ATTACKER: PASS")
    quit(0)
