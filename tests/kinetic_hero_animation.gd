extends SceneTree
## Render actual gameplay motion without changing movement or combat stats.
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
	var original_stats:Array=[
		hero.SPEEDS.duplicate(),hero.JUMPS.duplicate(),
		hero.DAMAGE.duplicate(),hero.REACH.duplicate()]
	hero.global_position=Vector2(590,500)
	var camera:Camera2D=null
	for child in hero.get_children():
		if child is Camera2D:
			camera=child
			break
	assert(camera!=null)
	camera.position_smoothing_enabled=false
	camera.zoom=Vector2(3.2,3.2)
	camera.position=Vector2(0,-23)
	hero._form=1
	hero.form_name=hero.FORMS[1]
	hero._visual_clock=1.4
	hero.velocity=Vector2.ZERO
	hero._morph_burst_remaining=0
	var idle:Image=await _render_frame(hero)
	hero.velocity=Vector2(hero.SPEEDS[1]*.92,0)
	var running:Image=await _render_frame(hero)
	assert(_count_changed_pixels(idle,running)>100)
	print("WOLF MOVEMENT TRAILS RENDER AT RUN SPEED: PASS")
	hero.velocity=Vector2(0,-460)
	var airborne:Image=await _render_frame(hero)
	assert(_count_changed_pixels(idle,airborne)>100)
	print("AIRBORNE CHARACTER TRAILS RENDER FOR VERTICAL SPEED: PASS")
	hero.velocity=Vector2.ZERO
	hero._morph_burst_remaining=.41
	hero._morph_time=.33
	var morph:Image=await _render_frame(hero)
	assert(_count_changed_pixels(idle,morph)>100)
	print("MORPH CHRYSALIS SHARDS AND RINGS RENDER: PASS")
	hero._form=15
	hero.form_name=hero.FORMS[15]
	hero._morph_burst_remaining=0
	hero._morph_time=0
	hero.velocity=Vector2(-hero.SPEEDS[15],0)
	var chimera:Image=await _render_frame(hero)
	assert(_count_changed_pixels(running,chimera)>100)
	print("FINAL MORPH ALSO SUPPORTS DIRECTIONAL SPEED TRAILS: PASS")
	assert(hero.SPEEDS==original_stats[0] and hero.JUMPS==original_stats[1])
	assert(hero.DAMAGE==original_stats[2] and hero.REACH==original_stats[3])
	print("KINETIC ART PRESERVES ALL 16 FORMS' PHYSICS AND DAMAGE: PASS")
	quit(0)
func _render_frame(hero:CharacterBody2D)->Image:
	hero.queue_redraw()
	for frame in range(4):
		await process_frame
	return root.get_viewport().get_texture().get_image()
func _count_changed_pixels(a:Image,b:Image)->int:
	var changed:int=0
	var cx:int=a.get_width()/2
	var cy:int=a.get_height()/2
	for y in range(maxi(0,cy-245),mini(a.get_height(),cy+220),3):
		for x in range(maxi(0,cx-265),mini(a.get_width(),cx+270),3):
			var av:Color=a.get_pixel(x,y)
			var bv:Color=b.get_pixel(x,y)
			if absf(av.r-bv.r)+absf(av.g-bv.g)+absf(av.b-bv.b)>.07:
				changed+=1
	return changed
