extends SceneTree
## Expanded-corridor projectiles must not disappear at old chapter boundaries.
const CLOCK_BOLT=preload("res://clockwork_bolt.gd")
const INK_BOLT=preload("res://library_ink_bolt.gd")
const GRAVITY_DISC=preload("res://gravity_disc.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
    var arena:=Node2D.new()
    root.add_child(arena)
    var hero:=CharacterBody2D.new()
    hero.set_script(load("res://player.gd"))
    arena.add_child(hero)
    hero.set_physics_process(false)
    hero._form=0
    for kind in range(3):
        var projectile:Node2D
        match kind:
            0:projectile=CLOCK_BOLT.new()
            1:projectile=INK_BOLT.new()
            2:projectile=GRAVITY_DISC.new()
        arena.add_child(projectile)
        projectile.set_process(false)
        projectile.global_position=Vector2(4450,490)
        hero.global_position=Vector2(4630,510) if kind==2 else Vector2(4700,490)
        hero._hurt_time=0
        hero.health=hero.max_health
        projectile.target=hero
        if kind==0:projectile.velocity=Vector2.RIGHT*290
        elif kind==1:projectile.velocity=Vector2.RIGHT*290
        else:projectile.direction=Vector2.RIGHT
        projectile._process(.12)
        assert(not projectile.is_queued_for_deletion())
        print("%s EXPANDED CHAPTER SPAWN SURVIVES: PASS" % ["CLOCKWORK","LIBRARY","GRAVITY"][kind])
        for frame in range(10):
            if projectile.is_queued_for_deletion():break
            projectile._process(.12)
        assert(hero.health<hero.max_health)
        assert(projectile.is_queued_for_deletion())
        print("%s FAR-RIGHT PROJECTILE COLLIDES AND CLEANS UP: PASS" % ["CLOCKWORK","LIBRARY","GRAVITY"][kind])
        projectile.queue_free()
        await process_frame
    # When no target is in range, every projectile has a bounded lifetime.
    for kind in range(3):
        var projectile:Node2D
        match kind:
            0:projectile=CLOCK_BOLT.new()
            1:projectile=INK_BOLT.new()
            2:projectile=GRAVITY_DISC.new()
        arena.add_child(projectile)
        projectile.set_process(false)
        projectile.global_position=Vector2(4550,490)
        hero.global_position=Vector2(-1000,-1000)
        projectile.target=hero
        if kind==0:projectile.velocity=Vector2.RIGHT*290
        elif kind==1:projectile.velocity=Vector2.RIGHT*290
        else:projectile.direction=Vector2.RIGHT
        for frame in range(60):
            if projectile.is_queued_for_deletion():break
            projectile._process(.12)
        assert(projectile.is_queued_for_deletion())
        print("%s OFF-TARGET PROJECTILE STILL EXPIRES: PASS" % ["CLOCKWORK","LIBRARY","GRAVITY"][kind])
        projectile.queue_free()
        await process_frame
    quit(0)
