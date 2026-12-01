extends CharacterBody2D
const IMPACT_FX=preload("res://combat_impact_fx.gd")
signal defeated(xp: int)
## A patrol creature for the Fleshshift vertical slice. Uses no external art.

@export var patrol_distance: float = 96.0
@export var move_speed: float = 65.0
@export var max_health: float = 45.0
@export var contact_damage: float = 10.0
@export_enum("Stalker", "Leaper", "Spore") var kind: int = 0
var _special_clock: float = 0.0
var _warn: float = 0.0
# Leapers must telegraph a jump BEFORE moving, not after it has started.
const LEAPER_WINDUP:float=0.45
var _leap_windup_remaining:float=0.0
var _leap_facing:float=1.0

var health: float
var _start_x: float
var _direction: float = 1.0
var _hit_flash: float = 0.0
var _contact_cooldown: float = 0.0
var _animation_time: float = 0.0
# Each flesh creature animates differently: stalkers drag and pant,
# leapers tense their wing-bones, and spores swell before coughing.
var _breath_clock: float = 0.0
var _limb_clock: float = 0.0
var _cough_clock: float = 0.0
var _lunge_shiver: float = 0.0
# Short physical-looking sprite recoil, without moving the collision body.
# Light blows twitch; heavy blows fold limbs; crushing blows lean further.
const RECOIL_DURATION:float=.32
var _recoil_time:float=0.0
var _recoil_strength:float=0.0
var _recoil_direction:float=1.0


func _ready() -> void:
	if not is_in_group("enemy"):
		add_to_group("enemy")
	_start_x = global_position.x
	health = max_health
	if kind == 1:
		max_health = 57.0
		health = max_health
		contact_damage = 13.0
	elif kind == 2:
		max_health = 36.0
		health = max_health
		contact_damage = 8.0
	var has_collision := false
	for child in get_children():
		if child is CollisionShape2D:
			has_collision = true
			break
	if not has_collision:
		var collision := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = Vector2(30, 38)
		collision.shape = rectangle
		add_child(collision)


func _physics_process(delta: float) -> void:
	_animation_time += delta
	_breath_clock += delta * (5.0 if kind==1 else 2.8 if kind==0 else 4.1)
	_limb_clock += delta * (11.0 if kind==1 else 5.5)
	_cough_clock += delta
	_lunge_shiver = maxf(0.0,_lunge_shiver-delta)
	_recoil_time=maxf(0.0,_recoil_time-delta)
	_hit_flash = maxf(0.0, _hit_flash - delta)
	_contact_cooldown = maxf(0.0, _contact_cooldown - delta)
	_special_clock += delta
	_warn = maxf(0.0, _warn - delta)
	var leap_just_committed:bool=false
	if _leap_windup_remaining > 0.0:
		_leap_windup_remaining=maxf(0.0,_leap_windup_remaining-delta)
		# Commit the attack at the warning boundary. Landing is not required
		# after the windup: a ledge or moving platform may have moved away.
		if _leap_windup_remaining<=0.0:
			_commit_leap()
			leap_just_committed=true
	if global_position.x >= _start_x + patrol_distance:
		_direction = -1.0
	elif global_position.x <= _start_x - patrol_distance:
		_direction = 1.0
	if not leap_just_committed:
		velocity.x = _direction * move_speed
	var target := get_tree().get_first_node_in_group("player") as Node2D
	if kind == 1 and leap_just_committed:
		pass # Preserve the signed launch velocity for this physics frame.
	elif kind == 1 and _leap_windup_remaining>0.0:
		# Anchor the readable warning while the leaper crouches; no surprise
		# horizontal lunge should begin before its 0.45-second tell completes.
		velocity.x=0.0
	elif kind == 1 and is_on_floor() and _special_clock > 2.4 and is_instance_valid(target) and absf(target.global_position.x-global_position.x) < 280.0:
		_begin_leap_warning(target)
		velocity.x=0.0
	elif kind == 2:
		velocity.x *= 0.45
		if _special_clock > 2.9 and is_instance_valid(target) and global_position.distance_to(target.global_position) < 145.0:
			_warn = 0.7
			_special_clock = 0.0
	if not is_on_floor():
		velocity.y = minf(velocity.y + 980.0 * delta, 600.0)
	move_and_slide()
	if is_on_wall():
		_direction *= -1.0

	if _contact_cooldown <= 0.0:
		if is_instance_valid(target):
			var distance := target.global_position.distance_to(global_position)
			if distance < 42.0 and target.has_method("take_damage"):
				target.call("take_damage", contact_damage)
				_contact_cooldown = 1.0
	if kind == 2 and _warn > 0.0 and _warn < 0.11 and is_instance_valid(target):
		if global_position.distance_to(target.global_position) < 120.0:
			target.call("take_damage", 12.0)
		_warn = 0.0
	queue_redraw()


func _begin_leap_warning(target:Node2D)->void:
	# Lock direction at the warning start. The player can switch sides and
	# evade the committed leap instead of being tracked at the last moment.
	var dx:float=target.global_position.x-global_position.x
	_leap_facing=1.0 if dx>=0.0 else -1.0
	_direction=_leap_facing
	_leap_windup_remaining=LEAPER_WINDUP
	_warn=LEAPER_WINDUP
	_special_clock=0.0

func _commit_leap()->void:
	_direction=_leap_facing
	velocity.x=_leap_facing*230.0
	velocity.y=-420.0
	_lunge_shiver=0.55

func take_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health = maxf(0.0, health - amount)
	# Visual recoil only. Existing movement, collision and attack windups
	# remain authoritative, and a lethal hit still despawns normally.
	var source:Node2D=get_tree().get_first_node_in_group("player") as Node2D
	if is_instance_valid(source):
		_recoil_direction=1.0 if global_position.x>=source.global_position.x else -1.0
	_recoil_strength=0.36 if amount<32.0 else (0.67 if amount<70.0 else 1.0)
	_recoil_time=RECOIL_DURATION
	_hit_flash = 0.18
	IMPACT_FX.spawn(self,amount,.84,Color("ffb49f"))
	if health <= 0.0:
		defeated.emit(25 if kind == 0 else (35 if kind == 1 else 30))
		remove_from_group("enemy")
		queue_free()
	queue_redraw()


# v13.3: expressive World I enemy silhouettes. Visuals only, no hitbox edits.
func _draw() -> void:
	# A brief, directional tissue-fracture silhouette trails each impact.
	# Painted behind the enemy, with no independent collisions or particles.
	_draw_recoil_tissue()
	# Transform only sprite drawing, not the physics body or its health bar.
	var weight:float=clampf(_recoil_time/RECOIL_DURATION,0.0,1.0)
	var settle:float=weight*weight
	var shove:float=_recoil_direction*_recoil_strength*13.0*settle
	var lean:float=_recoil_direction*_recoil_strength*.17*settle
	draw_set_transform(Vector2(shove,-_recoil_strength*7.0*settle),lean,Vector2.ONE)
	match kind:
		0:
			_draw_stalker()
		1:
			_draw_leaper()
		2:
			_draw_spore()
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	_draw_attack_warning()
	_draw_health()

# Brief elastic tissue recoil: veins snap outward then collapse into the
# body, giving regular and crushing blows visibly different silhouettes.
# Warning rings and health are drawn later in untransformed enemy space.
func _draw_recoil_tissue()->void:
	if _recoil_time<=0.0:
		return
	var progress:float=1.0-clampf(_recoil_time/RECOIL_DURATION,0.0,1.0)
	var fade:float=pow(1.0-progress,1.5)*_recoil_strength
	var direction:float=_recoil_direction
	var tint:Color=Color("f2a6b1") if kind==1 else (Color("d58c9d") if kind==0 else Color("aaf3ce"))
	var width:float=24.0+_recoil_strength*18.0
	# Two ghosted folds are deliberately asymmetric relative to the hit source.
	for fold in range(2):
		var origin:Vector2=Vector2(direction*(5.0+fold*8.0),-20.0+fold*11.0)
		var tip:Vector2=origin+Vector2(direction*(width+fold*9.0+progress*17.0),-12.0+fold*24.0)
		draw_colored_polygon(PackedVector2Array([
			origin+Vector2(0,-8),tip+Vector2(0,-4),
			tip+Vector2(-direction*9,7),origin+Vector2(0,9)
		]),Color(tint,.24*fade))
		draw_line(origin,tip,Color(tint,.46*fade),2.4,true)
	# Splinters are especially legible on powerful attacks, but are brief.
	if _recoil_strength>=.67:
		for splinter in range(5):
			var a:float=-1.1+float(splinter)*.52
			var vector:Vector2=Vector2(direction,0).rotated(a)
			var center:Vector2=Vector2(direction*15,-14)+vector*(28.0+_recoil_strength*10.0)
			draw_line(center,center+vector*(8.0+splinter*2.0),
				Color(tint,.52*fade),2.0,true)

# Telegraphs are world-anchored, even while a damaged body recoils.
# Spore's full 120px blast radius is never visually reduced.
func _draw_attack_warning()->void:
	if _warn<=0.0 or kind==0:
		return
	if kind==1:
		var pulse:float=clampf((.45-_warn)/.45,0.0,1.0)
		var tint:Color=Color(1,.66,.88,.48+.42*pulse)
		draw_arc(Vector2.ZERO,35+_warn*15,0,TAU,42,tint,3.0+pulse*1.4,true)
		if pulse>.65:
			draw_circle(Vector2(0,-43),2.4+pulse*2,Color(1,.95,.99,.78*pulse))
	elif kind==2:
		var urgent:float=clampf((.22-_warn)/.22,0.0,1.0)
		draw_arc(Vector2.ZERO,120,0,TAU,64,
			Color(.5,1,.73,.72+.26*urgent),3.0+urgent*2,true)
		# Inner clock ring advances without suggesting a smaller blast radius.
		draw_arc(Vector2.ZERO,34,0,TAU*(1.0-clampf(_warn/.7,0.0,1.0)),
			32,Color(.88,1,.82,.55+.42*urgent),3,true)

func _draw_health() -> void:
	# Small, centered health bar raised above the tallest silhouettes.
	var top:float=-58.0 if kind==1 else -49.0
	var accent:Color=Color("eaa88b") if kind==0 else (Color("f2a8eb") if kind==1 else Color("8bffce"))
	draw_rect(Rect2(-18,top,36,5),Color("201624"))
	draw_rect(Rect2(-17,top+1,34*clampf(health/maxf(max_health,1),0,1),3),accent)

func _draw_stalker() -> void:
	var t:float=_animation_time
	var breath:float=sin(_breath_clock)*2.5
	var gait:float=sin(_limb_clock)*6
	var darkness:Color=Color("231e2f")
	var hide:Color=Color("624451") if _hit_flash<=0 else Color("ffbab0")
	var tendon:Color=Color("a36c70")
	var claw:Color=Color("e6c7ac")
	# Stalker is long, thin, asymmetrical and bent forward. Its back drags a
	# ragged tissue cape which moves independently of the feet.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-17,-19+breath),Vector2(-25,4),Vector2(-19,19),
		Vector2(2,12),Vector2(12,-22+breath)]),Color("42303c"))
	for side in [-1.0,1.0]:
		var step:float=gait*side
		var knee:Vector2=Vector2(side*10,6+step*.5)
		var foot:Vector2=Vector2(side*(15+step*.3),20-absf(step)*.24)
		draw_line(Vector2(side*6,-1),knee,darkness,7,true)
		draw_line(knee,foot,hide,6,true)
		for toe in range(3):
			draw_line(foot,foot+Vector2(side*(7+toe*3),2+toe),
				claw,2.2,true)
	# Breathing exposed ribs are visible through a split belly.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-17,-30+breath),Vector2(-6,-36+breath),
		Vector2(17,-20+breath),Vector2(13,8),
		Vector2(-11,9)]),hide)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9,-24+breath),Vector2(0,-27+breath),
		Vector2(6,4),Vector2(-7,2)]),Color("30252f"))
	for rib in range(4):
		var yy:float=-23+rib*7+breath
		draw_line(Vector2(-9,yy),Vector2(4,yy+4),tendon,2.2,true)
	# One reaching arm, one dragging arm, with separate idle tremors.
	for side in [-1.0,1.0]:
		var reach:float=sin(t*3.2+side*1.5)*5.0
		var elbow:Vector2=Vector2(side*(24+reach),-10+breath+side*5)
		var hand:Vector2=Vector2(side*(32+reach),10+side*7+reach)
		draw_line(Vector2(side*13,-21+breath),elbow,darkness,8,true)
		draw_line(elbow,hand,tendon,5,true)
		for finger in range(3):
			draw_line(hand,hand+Vector2(side*(6+finger*4),8+finger*2),
				claw,2,true)
	# Narrow hanging skull, asymmetrical horn stubs, single exposed jaw.
	var nod:float=sin(t*3.6)*2.6
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12,-37+nod+breath),Vector2(-16,-48+nod+breath),
		Vector2(-8,-52+nod+breath),Vector2(11,-46+nod+breath),
		Vector2(17,-31+nod+breath),Vector2(5,-24+nod+breath),
		Vector2(-11,-27+nod+breath)]),hide)
	for side in [-1.0,1.0]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(side*10,-47+nod+breath),
			Vector2(side*(16+side*2),-59+nod+breath),
			Vector2(side*17,-42+nod+breath)]),darkness)
	draw_circle(Vector2(_direction*6,-39+nod+breath),4,Color("eaa381"))
	draw_circle(Vector2(_direction*7,-39+nod+breath),1.8,Color("221820"))
	var jaw:float=1.5+absf(sin(t*4.5))*3.5
	draw_line(Vector2(-7,-28+nod+breath),Vector2(12,-27+jaw+nod+breath),
		darkness,4,true)
	for tooth in range(4):
		var xx:float=-4+tooth*4
		draw_line(Vector2(xx,-28+nod+breath),
			Vector2(xx+2,-24+jaw+nod+breath),claw,1.8,true)

func _draw_leaper() -> void:
	var t:float=_animation_time
	var leap:float=clampf(-velocity.y/420.0,0,1)
	var wing:float=leap*18+sin(_limb_clock*1.5)*5+_lunge_shiver*8
	var body:Color=Color("553148") if _hit_flash<=0 else Color("ffbab0")
	var bone:Color=Color("dfbad5")
	var web:Color=Color("a36caa")
	# Membrane wings hinge behind the body, with individual skeletal struts.
	for side in [-1.0,1.0]:
		var tip:Vector2=Vector2(side*51,-57-wing)
		var inner:Vector2=Vector2(side*18,-22)
		var lower:Vector2=Vector2(side*49,-5+wing*.4)
		draw_colored_polygon(PackedVector2Array([
			inner,tip,Vector2(side*34,-29-wing*.65),lower,
			Vector2(side*22,3)]),Color("874c81"))
		draw_colored_polygon(PackedVector2Array([
			inner,Vector2(side*43,-48-wing*.8),
			Vector2(side*34,-15),Vector2(side*22,3)]),web)
		draw_line(inner,tip,bone,4,true)
		draw_line(inner,lower,bone,3,true)
		for claw in range(2):
			draw_line(tip,tip+Vector2(side*(5+claw*5),-7+claw*4),
				Color("efd6e3"),2.5,true)
	# Powerful digitigrade spring legs tuck during the upward lunge.
	for side in [-1.0,1.0]:
		var kick:float=sin(_limb_clock+side*1.6)*4
		draw_line(Vector2(side*9,2),Vector2(side*20,13-leap*15+kick),
			Color("30253a"),9,true)
		draw_line(Vector2(side*20,13-leap*15+kick),
			Vector2(side*12,24-leap*10-kick),body,7,true)
		for toe in range(3):
			draw_line(Vector2(side*12,24-leap*10-kick),
				Vector2(side*(19+toe*3),27-leap*10-kick),
				bone,2.3,true)
	var inhale:float=sin(_breath_clock)*3.3
	draw_colored_polygon(PackedVector2Array([
		Vector2(-20,-24+inhale),Vector2(-6,-38+inhale),
		Vector2(16,-31+inhale),Vector2(23,-7),
		Vector2(13,10),Vector2(-15,8)]),body)
	for rib in range(3):
		var yy:float=-21+rib*8+inhale
		draw_arc(Vector2(0,yy),12+rib*2,.25,PI-.25,16,bone,2,true)
	# Batlike angular head with long ears and bright predatory twin eyes.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-19,-35+inhale),Vector2(-28,-61+inhale),
		Vector2(-6,-50+inhale),Vector2(11,-54+inhale),
		Vector2(29,-64+inhale),Vector2(22,-34+inhale),
		Vector2(7,-23+inhale),Vector2(-10,-25+inhale)]),body)
	for side in [-1.0,1.0]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(side*20,-48+inhale),Vector2(side*26,-58+inhale),
			Vector2(side*12,-43+inhale)]),Color("b96c98"))
		draw_circle(Vector2(side*10,-40+inhale),4.5,Color("fff2b9"))
		draw_circle(Vector2(side*10+_direction*1.5,-40+inhale),1.9,Color("4c2447"))
	draw_line(Vector2(-11,-28+inhale),Vector2(13,-28+inhale),
		Color("231d2b"),4,true)
	for fang in range(4):
		var x:float=-9+fang*6
		draw_line(Vector2(x,-29+inhale),Vector2(x+2,-23+inhale),bone,2,true)
	if _lunge_shiver>0:
		for shard in range(6):
			var a:float=TAU*shard/6+t
			draw_circle(Vector2.from_angle(a)*35,2.5,
				Color(1,.64,.91,_lunge_shiver*.75))

func _draw_spore() -> void:
	var t:float=_animation_time
	var breath:float=sin(_breath_clock)*3.4
	var cough_age:float=fposmod(_cough_clock,4.9)
	var coughing:bool=cough_age>4.15
	var olive:Color=Color("314d43") if _hit_flash<=0 else Color("ffbab0")
	var rind:Color=Color("5b8067")
	var glow:Color=Color("b6ff9b")
	# Broad and short silhouette, small rooted feet and a pulsating cyst body.
	for side in [-1.0,1.0]:
		var step:float=sin(_limb_clock+side)*2
		draw_line(Vector2(side*10,2),Vector2(side*17,20+step),
			olive,8,true)
		for root in range(3):
			draw_line(Vector2(side*17,20+step),
				Vector2(side*(22+root*5),24+root*2+step),
				rind,2.5,true)
	draw_circle(Vector2(0,-16),23+breath*.55,olive)
	draw_circle(Vector2(0,-19),19+breath*.5,rind)
	# Crown of differently sized capped fungi creates a readable silhouette.
	for cap in range(5):
		var x:float=-18+cap*9
		var yy:float=-36+absf(sin(float(cap)*1.8))*8+sin(t*2+cap)*2
		draw_line(Vector2(x*.68,-21),Vector2(x,yy+4),
			Color("719a7a"),4,true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(x-9,yy+2),Vector2(x-6,yy-6),
			Vector2(x,yy-11),Vector2(x+7,yy-5),
			Vector2(x+10,yy+2)]),
			Color("a8de8e") if cap%2==0 else Color("83bf9c"))
		for spot in range(2):
			draw_circle(Vector2(x+(spot-.5)*7,yy-3),2,
				Color("efffc7"))
	# Luminous blisters inflate as the timed cough draws close.
	var charge:float=clampf((cough_age-3.7)/.45,0,1)
	for sac in range(8):
		var a:float=TAU*float(sac)/8+t*.18
		var pos:Vector2=Vector2(0,-17)+Vector2.from_angle(a)*(17+breath*.35)
		draw_circle(pos,4.0+sin(t*2+sac)*.9+charge*1.5,glow)
		draw_circle(pos,1.4,Color("e6ffe1"))
	# Glassy multiple eyes and a breathing fungal slit.
	for eye in [-9.0,0.0,9.0]:
		draw_circle(Vector2(eye,-17),4,Color("f1ffc7"))
		draw_circle(Vector2(eye+_direction*1.1,-16.5),1.7,
			Color("2a4035"))
	draw_line(Vector2(-7,-7),Vector2(8,-8+breath*.2),
		Color("263c36"),3,true)
	if coughing:
		var age:float=(cough_age-4.15)/.75
		for mote in range(10):
			var angle:float=TAU*float(mote)/10+t
			draw_circle(Vector2(0,-15)+Vector2.from_angle(angle)*(19+age*(18+mote*3)),
				2.4,Color(.68,1,.71,(1-age)*.72))
