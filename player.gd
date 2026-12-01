extends CharacterBody2D
signal respawned

# Prototype-only movement and morph data. All meters use the range 0..100.
const MUTATION_UNLOCK_REVEAL=preload("res://mutation_unlock_reveal.gd")
const HERO_SIGNATURE_PROJECTILE=preload("res://hero_signature_projectile.gd")
const PHOENIX_FEATHER=preload("res://phoenix_feather.gd")
const SPORE_POD=preload("res://spore_pod.gd")
const GRAVITY_WELL=preload("res://gravity_well.gd")
const LEVIATHAN_PRESSURE_WAVE=preload("res://leviathan_pressure_wave.gd")
const INK_FISSURE=preload("res://ink_fissure.gd")
const CHRONO_ECHO=preload("res://chrono_echo.gd")
const MIRROR_PRISM=preload("res://mirror_prism.gd")
const GLUTTON_CHOMP=preload("res://glutton_chomp.gd")
const BONE_SPIKE_WAVE=preload("res://bone_spike_wave.gd")
const MOLTEN_IMPACT=preload("res://molten_impact.gd")
const HUMAN_CHAIN_REACH:Array[float]=[91.0,117.0,145.0]
const HUMAN_CHAIN_DAMAGE:Array[float]=[18.0,23.0,31.0]
const HUMAN_CHAIN_COMBO_WINDOW:=.95
# Attack recovery is an intentional tradeoff, not a universal .38-second
# cadence. Heavy fields and multi-phase strikes have longer commitment.
# Keep Human's combo inside its .95s chain window; Wolf stays responsive.
const BASIC_ATTACK_RECOVERY:Array[float]=[
	.30, # Human: chain morning star
	.28, # Wolf: quick pounce (longer than its .23s dash)
	.55, # Golem: armor-breaking rolling head
	.45, # Phoenix: three airborne feathers
	.42, # Parasite: branching tendrils
	.50, # Wind-Up: returning gear
	.49, # Leviathan: piercing pressure
	.65, # Spore: lingering cloud
	.68, # Gravity: pull, fling and collapse
	.72, # Ink: binding fissure
	.58, # Chrono: delayed time echo
	.54, # Mirror: two-sided prism
	.70, # Glutton: two bites finish by .35s
	.69, # Bone: three ground spikes
	.84, # Molten: heavy impact plus heat
	.56  # Chimera: rotating cleave, fire, gravity
]
# Short, consistent HUD guidance for every playable form. Keep the
# important J/basic and L/super controls visible at every chapter.
const BASIC_ATTACK_HINTS:=[
	"HUMAN / J MORNING-STAR CHAIN / SHIFT DODGE",
	"WOLF / J POUNCE / DOUBLE JUMP / L SUPER",
	"GOLEM / J SHIELD-BREAKING HEAD / L SUPER",
	"PHOENIX / J FIRE FEATHERS / GLIDE / L SUPER",
	"PARASITE / J BRANCHING TENDRILS / L SUPER",
	"WIND-UP / J RICOCHET GEAR / L SUPER",
	"LEVIATHAN / J WATER LANCE / FAST SWIM / L SUPER",
	"SPORE / J TOXIC POD / L SUPER",
	"GRAVITY / J PULL-AND-FLING / L SUPER",
	"INK / J BINDING FISSURE / L SUPER",
	"CHRONO / J TIME ECHO / L SUPER",
	"MIRROR / J TWO-SIDED CUT / L SUPER",
	"GLUTTON / J DOUBLE BITE + HEAL / L SUPER",
	"BONE / J RISING SPIKES / L SUPER",
	"MOLTEN / J SMASH + EMBERS / L SUPER",
	"CHIMERA / J CLEAVE > FIRE > GRAVITY / L SUPER"
]
func basic_attack_hint()->String:
	if _form==4:
		return BASIC_ATTACK_HINTS[_form]+" / "+parasite_stage_name()
	return BASIC_ATTACK_HINTS[_form]

func attack_recovery_duration()->float:
	return BASIC_ATTACK_RECOVERY[_form]*(1.65 if temporal_slow_remaining>0 else 1.0)

const GRAVITY_PIXEL_ATLAS:Texture2D=preload("res://assets/hero/gravity_beast_atlas.png")
const GRAVITY_FRAME_SIZE:=Vector2(128,132)
const GRAVITY_FRAME_COUNT:=10
const SPORE_PIXEL_ATLAS:Texture2D=preload("res://assets/hero/spore_titan_atlas.png")
const SPORE_FRAME_SIZE:=Vector2(128,128)
const SPORE_FRAME_COUNT:=10
const LEVIATHAN_PIXEL_ATLAS:Texture2D=preload("res://assets/hero/abyssal_leviathan_atlas.png")
const LEVIATHAN_FRAME_SIZE:=Vector2(160,120)
const LEVIATHAN_FRAME_COUNT:=10
const WINDUP_PIXEL_ATLAS:Texture2D=preload("res://assets/hero/windup_mechanist_atlas.png")
const WINDUP_FRAME_SIZE:=Vector2(112,112)
const WINDUP_FRAME_COUNT:=10
const PARASITE_PIXEL_ATLAS:Texture2D=preload("res://assets/hero/parasite_evolution_atlas.png")
const PARASITE_FRAME_SIZE:=Vector2(112,112)
const PARASITE_FRAME_COUNT:=10
const PARASITE_STAGES:=3
const PHOENIX_PIXEL_ATLAS:Texture2D=preload("res://assets/hero/phoenix_ascendant_atlas.png")
const PHOENIX_FRAME_SIZE:=Vector2(112,112)
const PHOENIX_FRAME_COUNT:=10
const GOLEM_PIXEL_ATLAS:Texture2D=preload("res://assets/hero/golem_reliquary_atlas.png")
const GOLEM_FRAME_SIZE:=Vector2(100,112)
const GOLEM_FRAME_COUNT:=10
const WOLF_PIXEL_ATLAS:Texture2D=preload("res://assets/hero/wolf_revenant_atlas.png")
const WOLF_FRAME_SIZE:=Vector2(112,108)
const WOLF_FRAME_COUNT:=10
const HUMAN_PIXEL_ATLAS:Texture2D=preload("res://assets/hero/human_reliquary_atlas.png")
const HUMAN_FRAME_SIZE:=Vector2(80,100)
const HUMAN_FRAME_COUNT:=10
const FORMS := ["Human", "Wolf", "Golem", "Phoenix", "Parasite", "Wind-Up Warrior", "Abyssal Leviathan", "Spore Titan", "Gravity Beast", "Ink Demon", "Chrono Phantom", "Mirror Wraith", "Glutton Beast", "Bone Colossus", "Molten Juggernaut", "Chimera Prime"]
const SPEEDS := [245.0, 380.0, 170.0, 270.0, 310.0, 280.0, 285.0, 255.0, 300.0, 325.0, 340.0, 350.0, 275.0, 225.0, 255.0, 365.0]
const JUMPS := [440.0, 530.0, 370.0, 490.0, 465.0, 550.0, 475.0, 465.0, 610.0, 520.0, 555.0, 570.0, 480.0, 450.0, 485.0, 620.0]
const DAMAGE := [18.0, 25.0, 38.0, 22.0, 27.0, 34.0, 43.0, 47.0, 50.0, 54.0, 58.0, 60.0, 64.0, 70.0, 74.0, 82.0]
const REACH := [66.0, 76.0, 91.0, 105.0, 115.0, 122.0, 145.0, 142.0, 160.0, 168.0, 180.0, 190.0, 205.0, 230.0, 240.0, 265.0]
const TINTS := [Color("b9d5e4"), Color("8bb2ff"), Color("d9af79"), Color("ff884a"), Color("b7ff72"), Color("e8b46a"), Color("3ff0e3"), Color("b9ef78"), Color("c9b2ff"), Color("a1a4e9"), Color("eed39a"), Color("b9eaff"), Color("ffacd0"), Color("d4ead8"), Color("ffb16e"), Color("d5baff")]

var form_name: String = "Human"
var charge: float = 0.0
var health: float = 100.0
var max_health: float = 100.0
var _form: int = 0
# The first lethal hit while morphed breaks the form rather than ending the
# attempt. The rescue recharges only after a real checkpoint respawn.
const LAST_STAND_HP := 35.0
const MORPH_BREAK_LOCK := 9.0
const DODGE_DURATION := 0.32
const DODGE_COOLDOWN := 1.3
# Prevent charged supers from being machine-gunned by cycling forms.
# Each morph keeps its own meter; only the short recovery is shared.
const SHARED_SUPER_RECOVERY := 2.4
var last_stand_available: bool = true
var morph_lock_remaining: float = 0.0
var morph_break_flash: float = 0.0
var _dodge_remaining: float = 0.0
var _dodge_cooldown: float = 0.0
var _dodge_direction: float = 1.0
var _meters: Array[float] = [0.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 100.0]
var _facing: float = 1.0
var _attack_time: float = 0.0
var _super_time: float = 0.0
# Captured from the immediate super strike: the effect must communicate
# each form's real attack reach, not the old identical 210px circle.
var _super_visual_reach:float=0.0
var _super_visual_omni:bool=true
var _super_visual_facing:float=1.0
var _super_visual_tint:Color=Color.WHITE
var _super_visual_form:int=0
# Procedurally synthesized original sound cues, one for each charged morph.
# Kept short and quiet enough to sit under future music/voice.
const SUPER_AUDIO_PATHS=[
    "",
    "res://audio/supers/super_01_wolf.wav",
    "res://audio/supers/super_02_golem.wav",
    "res://audio/supers/super_03_phoenix.wav",
    "res://audio/supers/super_04_parasite.wav",
    "res://audio/supers/super_05_windup.wav",
    "res://audio/supers/super_06_leviathan.wav",
    "res://audio/supers/super_07_spore.wav",
    "res://audio/supers/super_08_gravity.wav",
    "res://audio/supers/super_09_ink.wav",
    "res://audio/supers/super_10_chrono.wav",
    "res://audio/supers/super_11_mirror.wav",
    "res://audio/supers/super_12_glutton.wav",
    "res://audio/supers/super_13_bone.wav",
    "res://audio/supers/super_14_molten.wav",
    "res://audio/supers/super_15_chimera.wav",
]
var _super_sound_player:AudioStreamPlayer
var _super_last_sound_form:int=0
var shared_super_remaining: float = 0.0
var _morph_time: float = 0.0
var _hurt_time: float = 0.0
var _extra_jump: bool = true
var _spawn: Vector2
var parasite_unlocked: bool = false
var windup_unlocked: bool = false
var leviathan_unlocked: bool = false
var spore_unlocked: bool = false
var gravity_unlocked: bool = false
var ink_unlocked: bool = false
var chrono_unlocked: bool = false
var mirror_unlocked: bool = false
var glutton_unlocked: bool = false
var bone_unlocked: bool = false
var molten_unlocked: bool = false
var chimera_unlocked: bool = false
var temporal_slow_remaining: float = 0.0
var temporal_slow_total: float = 0.0
var temporal_release_flash: float = 0.0
const TEMPORAL_SLOW_FACTOR := 0.55

func apply_temporal_slow(duration:float=2.3) -> void:
	# Human dodge protects from the time snare, not just its impact damage.
	if _form==0 and _dodge_remaining>0.0:
		return
	# Temporal armor gives the Chrono Phantom a modest resistance.
	var duration_factor:float=.55 if _form==10 else 1.0
	var effective_duration:float=duration*duration_factor
	temporal_slow_remaining=maxf(temporal_slow_remaining,effective_duration)
	temporal_slow_total=maxf(temporal_slow_total,temporal_slow_remaining)
	temporal_release_flash=0.0
var _tsunami_time: float = 0.0
var _tsunami_second_wave: bool = false
var windup_xp: int = 0
var _spring_time: float = 0.0
var _golem_head_flight_time:float=0.0
var _human_combo_step:int=0
var _human_last_swing:int=0
var _human_swing_duration:float=.30
var _human_combo_window:float=0.0
# Wolf pounce is a real short dash with swept enemy hit detection.
const WOLF_POUNCE_DURATION:=.23
const WOLF_POUNCE_SPEED:=675.0
const WOLF_POUNCE_DAMAGE:=31.0
var _wolf_pounce_time:float=0.0
var _wolf_pounce_facing:float=1.0
var _wolf_pounce_hits:Array[Node]=[]
# Parasite basic grows from a single tendril to a branching life-siphon lash.
var _parasite_lash_time:float=0.0
var _parasite_lash_stage:int=1
# Final form's basic attack rotates between three mastered techniques.
var _chimera_cycle_step:int=0
var _chimera_last_style:int=0
var _chimera_combo_flash:float=0.0




func restore_chimera() -> void:
	chimera_unlocked=true

func unlock_chimera() -> void:
	if chimera_unlocked:
		return
	chimera_unlocked=true
	_show_unlock_reveal(15)
	if morph_lock_remaining<=0:
		select_hero(15)

func restore_molten() -> void:
	molten_unlocked=true

func unlock_molten() -> void:
	if molten_unlocked:
		return
	molten_unlocked=true
	_show_unlock_reveal(14)
	if morph_lock_remaining<=0:
		select_hero(14)

func restore_bone() -> void:
	bone_unlocked=true

func unlock_bone() -> void:
	if bone_unlocked:
		return
	bone_unlocked=true
	_show_unlock_reveal(13)
	if morph_lock_remaining<=0:
		select_hero(13)

func restore_glutton() -> void:
	glutton_unlocked=true

func unlock_glutton() -> void:
	if glutton_unlocked:
		return
	glutton_unlocked=true
	_show_unlock_reveal(12)
	if morph_lock_remaining<=0:
		select_hero(12)

func restore_mirror() -> void:
	mirror_unlocked=true

func unlock_mirror() -> void:
	if mirror_unlocked:
		return
	mirror_unlocked=true
	_show_unlock_reveal(11)
	if morph_lock_remaining<=0:
		select_hero(11)

func restore_chrono() -> void:
	chrono_unlocked=true

func unlock_chrono() -> void:
	if chrono_unlocked:
		return
	chrono_unlocked=true
	_show_unlock_reveal(10)
	if morph_lock_remaining<=0:
		select_hero(10)

func restore_ink() -> void:
	ink_unlocked=true

func unlock_ink() -> void:
	if ink_unlocked:
		return
	ink_unlocked=true
	_show_unlock_reveal(9)
	if morph_lock_remaining>0:
		return
	select_hero(9)

func restore_gravity() -> void:
	gravity_unlocked=true

func unlock_gravity() -> void:
	if gravity_unlocked:
		return
	gravity_unlocked=true
	_show_unlock_reveal(8)
	if morph_lock_remaining>0:
		return
	select_hero(8)

func restore_spore() -> void:
	spore_unlocked = true

func unlock_spore() -> void:
	if spore_unlocked:
		return
	spore_unlocked = true
	_show_unlock_reveal(7)
	if morph_lock_remaining>0.0:
		return
	select_hero(7)

func restore_leviathan() -> void:
	leviathan_unlocked = true

func unlock_leviathan() -> void:
	if leviathan_unlocked:
		return
	leviathan_unlocked = true
	_show_unlock_reveal(6)
	if morph_lock_remaining>0.0:
		return
	select_hero(6, 0.5)

func restore_windup() -> void:
	windup_unlocked = true

func unlock_windup() -> void:
	if windup_unlocked:
		return
	windup_unlocked = true
	_show_unlock_reveal(5)
	if morph_lock_remaining>0.0:
		return
	select_hero(5)
var parasite_xp: int = 0
var parasite_stage: int = 1
var evolution_flash: float = 0.0
var _impact_time: float = 0.0
var _shake_time: float = 0.0
# Non-gameplay readability feedback: a ready super glows, completed hits
# briefly confirm contact, and each change of form gets a clear burst.
var _ready_super_pulse:float = 0.0
var _ready_super_was_available:bool = false
var _hit_confirm_remaining:float = 0.0
# Visual-only checkpoint and recovery signals. Save/health rules are unchanged.
var _checkpoint_flash_remaining:float=0.0
var _respawn_flash_remaining:float=0.0
var _hit_confirm_count:int = 0
var _morph_burst_remaining:float = 0.0
var _visual_clock: float = 0.0
var _aftershock_time: float = 0.0
var _aftershock_fired: bool = false
var _mutation_slam_ready: bool = true
var transport_locked: bool = false
var fall_limit_y:float=850.0
# Enabled only by World III water volumes. Existing worlds remain unchanged.
var water_swimming: bool = false
# World V lift zones temporarily loosen gravity and add an upward force.
var gravity_lift: bool = false

func on_enemy_defeated() -> void:
	# Ascension's new passive: Devour grants health on every kill.
	if _form == 4 and parasite_stage == 3:
		health = minf(max_health, health + 8.0)
		_impact_time = 0.28


func restore_parasite_evolution(xp: int) -> void:
	parasite_xp = clampi(xp, 0, 9999)
	_update_parasite_stage(false)

func add_mutation_xp(amount: int) -> void:
	if not parasite_unlocked:
		return
	parasite_xp = clampi(parasite_xp + maxi(0, amount), 0, 9999)
	_update_parasite_stage(true)

func _update_parasite_stage(animate: bool) -> void:
	var new_stage := 3 if parasite_xp >= 200 else (2 if parasite_xp >= 75 else 1)
	if new_stage > parasite_stage and animate:
		evolution_flash = 1.2
	parasite_stage = new_stage

func parasite_stage_name() -> String:
	return ["", "AWAKENING", "MUTATION", "ASCENSION"][parasite_stage]

func _ready() -> void:
	add_to_group("player")
	_spawn = global_position
	# Server/headless combat tests do not need a live device or streamed
	# audio resources; normal display sessions create one quiet sound player.
	if DisplayServer.get_name()!="headless":
		_super_sound_player=AudioStreamPlayer.new()
		_super_sound_player.name="MorphSuperAudio"
		_super_sound_player.volume_db=-15.0
		add_child(_super_sound_player)

func _exit_tree()->void:
	if is_instance_valid(_super_sound_player):
		_super_sound_player.stop()
		_super_sound_player.stream=null

func _play_super_audio(form:int)->void:
	if form<=0 or form>=SUPER_AUDIO_PATHS.size():
		return
	_super_last_sound_form=form
	if not is_instance_valid(_super_sound_player):
		return
	_super_sound_player.stop()
	_super_sound_player.stream=load(SUPER_AUDIO_PATHS[form])
	_super_sound_player.play()

func restore_parasite() -> void:
	parasite_unlocked = true

func set_checkpoint(pos: Vector2) -> void:
	_spawn = pos

# One-time reward for earning a new checkpoint during the extended route.
# Restoring an existing save still calls set_checkpoint(), never this helper.
func activate_extended_checkpoint(pos:Vector2)->void:
	set_checkpoint(pos)
	health=minf(max_health,health+max_health*.20)
	_checkpoint_flash_remaining=1.25
	queue_redraw()


func apply_boss_reward() -> void:
	max_health = 125.0
	health = minf(max_health, health + 25.0)

func apply_toybox_reward() -> void:
	# Dollmaker's permanent prize: enchanted porcelain heart (+15 maximum HP).
	var previous_max := max_health
	max_health = 140.0
	health = minf(max_health, health + (max_health - previous_max))

func unlock_parasite() -> void:
	if parasite_unlocked:
		return
	parasite_unlocked = true
	_show_unlock_reveal(4)
	if morph_lock_remaining>0.0:
		return
	select_hero(4)

func _show_unlock_reveal(form:int)->void:
	# Emitted only on first-time acquisition, never on progress restore.
	if not is_inside_tree():return
	var previous:Node=get_node_or_null("MutationRevealLayer")
	if previous!=null:previous.queue_free()
	var layer:=CanvasLayer.new()
	layer.name="MutationRevealLayer"
	layer.layer=24
	layer.process_mode=Node.PROCESS_MODE_ALWAYS
	var graphic:Control=MUTATION_UNLOCK_REVEAL.new()
	graphic.configure(form)
	layer.add_child(graphic)
	add_child(layer)

func select_hero(index: int, morph_duration:float=0.4) -> bool:
	if index<0 or index>=FORMS.size():
		return false
	if morph_lock_remaining>0.0 and index!=0:
		return false
	if index==4 and not parasite_unlocked:
		return false
	if index==5 and not windup_unlocked:
		return false
	if index==6 and not leviathan_unlocked:
		return false
	if index==7 and not spore_unlocked:
		return false
	if index==8 and not gravity_unlocked:
		return false
	if index==9 and not ink_unlocked:
		return false
	if index==10 and not chrono_unlocked:
		return false
	if index==11 and not mirror_unlocked:
		return false
	if index==12 and not glutton_unlocked:
		return false
	if index==13 and not bone_unlocked:
		return false
	if index==14 and not molten_unlocked:
		return false
	if index==15 and not chimera_unlocked:
		return false
	if _form==index:
		return true
	_wolf_pounce_time=0.0
	_wolf_pounce_hits.clear()
	_chimera_cycle_step=0
	_form=index
	form_name=FORMS[_form]
	_morph_time=morph_duration
	_morph_burst_remaining=.55
	# Readiness must be re-evaluated for the newly selected meter, not
	# inherited from the preceding hero's charge state.
	_ready_super_was_available=false
	_ready_super_pulse=0.0
	charge=_meters[_form]
	queue_redraw()
	return true

func can_cast_super() -> bool:
	return not transport_locked and _form != 0 and charge >= 100.0 and shared_super_remaining <= 0.0 and morph_lock_remaining <= 0.0

func super_recovery_status() -> String:
	return "SUPER RECOVERING %.1fs" % shared_super_remaining if shared_super_remaining > 0.0 else ""

func last_stand_status() -> String:
	if morph_lock_remaining>0.0:
		return "  /  HUMAN LAST STAND %.0fs / SHIFT DODGE" % ceilf(morph_lock_remaining)
	if _form==0:
		return "  /  SHIFT DODGE"
	return ""

func _begin_morph_break() -> void:
	_super_time=0.0
	_super_visual_reach=0.0
	last_stand_available=false
	_form=0
	form_name=FORMS[0]
	charge=0.0
	health=minf(max_health,LAST_STAND_HP)
	morph_lock_remaining=MORPH_BREAK_LOCK
	morph_break_flash=1.4
	_hurt_time=1.8
	_dodge_remaining=0.0
	_wolf_pounce_time=0.0
	_wolf_pounce_hits.clear()
	_human_combo_step=0
	_human_combo_window=0.0
	velocity=Vector2(0,-190)
	_shake_time=.36
	queue_redraw()

func _respawn_after_defeat() -> void:
	_respawn_flash_remaining=1.55
	_checkpoint_flash_remaining=0.0
	_super_time=0.0
	_super_visual_reach=0.0
	global_position=_spawn
	velocity=Vector2.ZERO
	health=max_health
	_hurt_time=1.0
	morph_lock_remaining=0.0
	morph_break_flash=0.0
	_dodge_remaining=0.0
	_wolf_pounce_time=0.0
	_wolf_pounce_hits.clear()
	_dodge_cooldown=0.0
	shared_super_remaining=0.0
	last_stand_available=true
	temporal_slow_remaining=0.0
	temporal_slow_total=0.0
	temporal_release_flash=0.0
	_human_combo_step=0
	_human_combo_window=0.0
	# Death must cancel pending attacks from the previous life. Otherwise a
	# delayed Parasite aftershock or Leviathan second wave can fire at spawn,
	# and old attack/morph poses can carry over into the new Human life.
	_attack_time=0.0
	_morph_time=0.0
	_morph_burst_remaining=0.0
	_parasite_lash_time=0.0
	_tsunami_time=0.0
	_tsunami_second_wave=false
	_aftershock_time=0.0
	_aftershock_fired=false
	_spring_time=0.0
	_golem_head_flight_time=0.0
	_chimera_cycle_step=0
	_chimera_combo_flash=0.0
	_impact_time=0.0
	_hit_confirm_remaining=0.0
	_ready_super_pulse=0.0
	_ready_super_was_available=false
	# Restart safely in Human form, keeping all unlocked morphs available.
	_form=0
	form_name=FORMS[0]
	charge=0.0
	respawned.emit()

func _physics_process(delta: float) -> void:
	if transport_locked:
		velocity = Vector2.ZERO
		queue_redraw()
		return
	temporal_release_flash=maxf(0.0,temporal_release_flash-delta)
	var was_temporally_slowed:bool=temporal_slow_remaining>0.0
	temporal_slow_remaining=maxf(0.0,temporal_slow_remaining-delta)
	if was_temporally_slowed and temporal_slow_remaining<=0:
		temporal_release_flash=.65
		temporal_slow_total=0.0
	morph_lock_remaining=maxf(0.0,morph_lock_remaining-delta)
	morph_break_flash=maxf(0.0,morph_break_flash-delta)
	_dodge_remaining=maxf(0.0,_dodge_remaining-delta)
	_wolf_pounce_time=maxf(0.0,_wolf_pounce_time-delta)
	_dodge_cooldown=maxf(0.0,_dodge_cooldown-delta)
	_attack_time = maxf(0.0, _attack_time - delta)
	_parasite_lash_time=maxf(0.0,_parasite_lash_time-delta)
	_chimera_combo_flash=maxf(0.0,_chimera_combo_flash-delta)
	_super_time = maxf(0.0, _super_time - delta)
	shared_super_remaining = maxf(0.0, shared_super_remaining - delta)
	_morph_time = maxf(0.0, _morph_time - delta)
	_morph_burst_remaining=maxf(0.0,_morph_burst_remaining-delta)
	_hit_confirm_remaining=maxf(0.0,_hit_confirm_remaining-delta)
	_checkpoint_flash_remaining=maxf(0.0,_checkpoint_flash_remaining-delta)
	_respawn_flash_remaining=maxf(0.0,_respawn_flash_remaining-delta)
	_ready_super_pulse=maxf(0.0,_ready_super_pulse-delta)
	_hurt_time = maxf(0.0, _hurt_time - delta)
	_impact_time = maxf(0.0, _impact_time - delta)
	_shake_time = maxf(0.0, _shake_time - delta)
	_visual_clock += delta
	_aftershock_time = maxf(0.0, _aftershock_time - delta)
	_spring_time = maxf(0.0, _spring_time - delta)
	_golem_head_flight_time=maxf(0.0,_golem_head_flight_time-delta)
	_human_combo_window=maxf(0.0,_human_combo_window-delta)
	if _human_combo_window<=0.0:
		_human_combo_step=0
	_tsunami_time = maxf(0.0, _tsunami_time - delta)
	if _tsunami_second_wave and _tsunami_time <= 0.38:
		_tsunami_second_wave = false
		_strike(78.0, 310.0, true)
	if _aftershock_time > 0.0 and _aftershock_time <= 0.33 and not _aftershock_fired:
		_aftershock_fired = true
		_strike(46.0, 335.0, true)
	var camera := get_node_or_null("Camera2D") as Camera2D
	if camera != null:
		camera.offset = Vector2(sin(_visual_clock * 78.0), cos(_visual_clock * 105.0)) * (_shake_time * 8.0)
	evolution_flash = maxf(0.0, evolution_flash - delta)
	# Number row 1–8 directly selects the corresponding hero; K still cycles.
	# Ignore locked forms rather than silently changing to another hero.
	for slot in range(FORMS.size()):
		if Input.is_action_just_pressed(StringName("hero_%d" % (slot+1))):
			select_hero(slot)
	if Input.is_action_just_pressed("morph") and morph_lock_remaining<=0.0:
		# Cycle past locked forms instead of resetting to Human. This is
		# especially important for an earned late-game morph on a fresh run.
		for offset in range(1, FORMS.size() + 1):
			var candidate := (_form + offset) % FORMS.size()
			if candidate == 4 and not parasite_unlocked:
				continue
			if candidate == 5 and not windup_unlocked:
				continue
			if candidate == 6 and not leviathan_unlocked:
				continue
			if candidate == 7 and not spore_unlocked:
				continue
			if candidate == 8 and not gravity_unlocked:
				continue
			if candidate == 9 and not ink_unlocked:
				continue
			if candidate == 10 and not chrono_unlocked:
				continue
			if candidate == 11 and not mirror_unlocked:
				continue
			if candidate == 12 and not glutton_unlocked:
				continue
			if candidate == 13 and not bone_unlocked:
				continue
			if candidate == 14 and not molten_unlocked:
				continue
			if candidate == 15 and not chimera_unlocked:
				continue
			# Use the very same transition as direct form selection: it
			# refreshes the active meter and shows the burst every time.
			select_hero(candidate)
			break
	if _form != 0:
		_meters[_form] = minf(100.0, _meters[_form] + delta * 9.0)
	charge = _meters[_form]
	# The full-meter cue should flash only when a super first becomes usable,
	# not constantly restart while the charge stays at 100 percent.
	var super_ready:bool=can_cast_super()
	if super_ready and not _ready_super_was_available:
		_ready_super_pulse=.8
	_ready_super_was_available=super_ready
	var direction := Input.get_axis("ui_left", "ui_right")
	if absf(direction) > 0.01:
		_facing = signf(direction)
	if _form==0 and Input.is_action_just_pressed("dodge") and _dodge_cooldown<=0.0:
		_dodge_remaining=DODGE_DURATION
		_dodge_cooldown=DODGE_COOLDOWN
		_dodge_direction=_facing
		_hurt_time=maxf(_hurt_time,DODGE_DURATION)
	# Gravity Beast has lighter effective gravity and larger jumps in air.
	var aquatic_boost := 1.75 if water_swimming and _form == 6 else 1.0
	var slow_factor:float=TEMPORAL_SLOW_FACTOR if temporal_slow_remaining>0 else 1.0
	velocity.x = move_toward(velocity.x, direction * float(SPEEDS[_form]) * aquatic_boost*slow_factor, delta * 2300.0 * aquatic_boost*slow_factor)
	if _dodge_remaining>0.0:
		velocity.x=_dodge_direction*640.0*slow_factor
	if _form==1 and _wolf_pounce_time>0.0:
		velocity.x=_wolf_pounce_facing*WOLF_POUNCE_SPEED*slow_factor
	if water_swimming:
		# Water pockets allow full vertical movement and buoyancy, without
		# holding jump down as repeated jump events.
		var up_axis := Input.get_action_strength("ui_up")
		var down_axis := 1.0 if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) else 0.0
		var swim_power := 480.0 if _form == 6 else 285.0
		velocity.y = move_toward(velocity.y, (down_axis - up_axis) * swim_power - (95.0 if _form == 6 else 68.0), delta * (1100.0 if _form == 6 else 760.0))
	elif is_on_floor():
		_extra_jump = true
		_mutation_slam_ready = true
	else:
		velocity.y += ((-740.0 if gravity_lift else 580.0) if _form==8 else
			(-550.0 if gravity_lift else 1050.0)) * delta
		if _form == 3 and Input.is_action_pressed("ui_up") and velocity.y > 70.0:
			velocity.y = 70.0
	if Input.is_action_just_pressed("ui_up") and not water_swimming:
		if is_on_floor():
			velocity.y = -float(JUMPS[_form])
			if _form == 5:
				_spring_time = 0.35
		elif (_form == 4 and parasite_stage >= 2 and not _extra_jump and _mutation_slam_ready):
			# Mutation and Ascension get a third vertical jump that slams nearby enemies.
			velocity.y = -355.0
			_mutation_slam_ready = false
			_strike(38.0, 100.0, true)
			_impact_time = 0.22
		elif (_form == 1 or _form == 4) and _extra_jump:
			velocity.y = -float(JUMPS[_form]) * 0.82
			_extra_jump = false
	if Input.is_action_just_pressed("attack") and _attack_time <= 0.0:
		_attack_time=attack_recovery_duration()
		var multiplier := 1.0 + float(parasite_stage - 1) * 0.3 if _form == 4 else 1.0
		if _form==1:
			_start_wolf_pounce()
		elif _form==0:
			_human_morning_star_attack()
		elif _form==2 or _form==5:
			_launch_signature_basic()
		elif _form==3:
			_launch_phoenix_feathers()
		elif _form==6:
			_launch_leviathan_pressure()
		elif _form==7:
			_throw_spore_pod()
		elif _form==8:
			_cast_gravity_well()
		elif _form==9:
			_cast_ink_fissure()
		elif _form==10:
			_cast_chrono_echo()
		elif _form==11:
			_cast_mirror_prism()
		elif _form==12:
			_start_glutton_chomp()
		elif _form==13:
			_raise_bone_spikes()
		elif _form==14:
			_slam_molten_hammer()
		elif _form==15:
			_chimera_triad_attack()
		elif _form==4:
			_parasite_tendril_attack()
		else:
			_strike(float(DAMAGE[_form]) * multiplier, float(REACH[_form]) + (float(parasite_stage - 1) * 15.0 if _form == 4 else 0.0), false)
	if Input.is_action_just_pressed("super") and can_cast_super():
		shared_super_remaining=SHARED_SUPER_RECOVERY
		_meters[_form] = 0.0
		charge = 0.0
		_super_time = 0.65
		_super_visual_reach=0.0
		_super_visual_facing=_facing
		_super_visual_tint=TINTS[_form]
		_super_visual_form=_form
		_play_super_audio(_form)
		match _form:
			1:
				_strike(72.0, 230.0, false)
				velocity.x = _facing * 640.0
			2:
				_strike(95.0, 185.0, true)
			3:
				_strike(80.0, 265.0, true)
			15:
				# Fleshshiftosis: a fused pulse of all remembered forms.
				_strike(355.0,550.0,true)
				velocity.y=-260.0
			14:
				# Starfall shatters metal and showers the field in flame.
				_strike(305.0,490.0,true)
				velocity.y=-245.0
			13:
				# Grave Awakening: exploding ribs and bone pillars.
				_strike(285.0,475.0,true)
				velocity.y=-205.0
			12:
				# Sugar Rush: a wide sugary shockwave and unstoppable forward dash.
				_strike(255.0,440.0,true)
				velocity.x=_facing*490.0
			11:
				# Shatterstorm sends crystalline shards through an entire arena.
				_strike(240.0,425.0,true)
				velocity.y=-170.0
			10:
				# Time Fracture: a massive pulse and fast temporal dash.
				_strike(225.0,400.0,true)
				velocity.x=_facing*420.0
			9:
				# Rewrite Reality: tear through the written space around the actor.
				_strike(205.0,375.0,true)
				velocity.y=-180
			8:
				# Gravity Collapse: violent distortion of a broad radius.
				_strike(190.0,355.0,true)
				velocity.y=-260.0
			7:
				# Mycelium Uprising: a wide burst of living roots that
				# entangles and crushes any ordinary foe nearby.
				_strike(185.0, 340.0, true)
				_aftershock_time = 0.65
				_aftershock_fired = true
			6:
				# Tsunami Drop: a crushing omnidirectional water blast and
				# delayed afterwave that punishes clustered enemies.
				_strike(155.0, 375.0, true)
				_tsunami_time = 0.65
				_tsunami_second_wave = true
				if water_swimming:
					velocity.y = 390.0
			5:
				# Toy Tantrum: a blast of metal springs and clockwork.
				_strike(118.0, 235.0, true)
				velocity.y = -330.0
				_spring_time = 0.65
			4:
				# Heartquake: an expanding omni-directional bio-shockwave.
				_strike(115.0 + float(parasite_stage - 1) * 40.0, 245.0 + float(parasite_stage - 1) * 45.0, true)
				if parasite_stage == 3:
					# Ascension adds a second delayed shockwave, rewarding timing.
					_aftershock_time = 0.6
					_aftershock_fired = false
	var wolf_before_move:Vector2=global_position
	move_and_slide()
	if _form==1 and _wolf_pounce_time>0.0:
		_wolf_pounce_sweep(wolf_before_move,global_position)
	# Falls always return to the checkpoint; Last Stand only rescues
	# actual combat damage, never bottomless pits.
	if health<=0.0 or global_position.y>fall_limit_y:
		_respawn_after_defeat()
	queue_redraw()

func begin_cupcake_death() -> void:
	# A cupcake's successful bite bypasses health, armor, and Last Stand.
	# Suppress normal respawning until the swallow-and-spit gag finishes.
	transport_locked=true
	health=0.0
	visible=false
	velocity=Vector2.ZERO
	_hurt_time=0.0

func finish_cupcake_death() -> void:
	_respawn_after_defeat()
	transport_locked=false
	visible=true
	var camera:=get_node_or_null("Camera2D") as Camera2D
	if camera:
		camera.position=Vector2(0,-94)
	queue_redraw()

func take_damage(amount: float) -> void:
	if transport_locked or _hurt_time > 0.0:
		return
	var actual_damage: float=amount*(0.55 if _form==2 else 1.0)
	if actual_damage>=health and _form!=0 and last_stand_available:
		_begin_morph_break()
		return
	health=maxf(0.0,health-actual_damage)
	_hurt_time=0.8
	_shake_time = 0.18
	velocity.y = -185.0

# Morning-star Human is a controlled, three-stroke melee weapon rather than
# the generic short-reach slash. Each next swing within the combo window
# extends further and ends in a heavy spiked-ball blow.
# On J, Wolf leaps forward in one fast, committed attack. Every creature
# intersected along the actual traveled path is struck once per pounce.
# Awakening: one focused barb. Mutation: two-target branching tendril.
# Ascension: three-target longer lash that siphons small amounts of health.
# Distinct targeting and recovery create more than a linear damage increase.
func _parasite_tendril_attack()->void:
	var stage:int=clampi(parasite_stage,1,3)
	_parasite_lash_stage=stage
	_parasite_lash_time=.34
	var range_by_stage:Array[float]=[130.0,168.0,208.0]
	var damage_by_stage:Array[float]=[27.0,33.0,39.0]
	var max_targets:int=stage
	var candidates:Array[Node2D]=[]
	for foe in get_tree().get_nodes_in_group("enemy"):
		if not foe is Node2D or not foe.has_method("take_damage"):
			continue
		var offset:Vector2=foe.global_position-global_position
		if offset.x*_facing < -12.0:
			continue
		if offset.length()>range_by_stage[stage-1] or absf(offset.y)>100:
			continue
		candidates.append(foe)
	candidates.sort_custom(func(a:Node2D,b:Node2D)->bool:
		return a.global_position.distance_squared_to(global_position)<b.global_position.distance_squared_to(global_position))
	var hits:int=0
	for foe in candidates:
		if hits>=max_targets:
			break
		# Bosses can optionally reject hits outside their vulnerable silhouette.
		if foe.has_method("can_receive_attack_at"):
			if not bool(foe.can_receive_attack_at(global_position,range_by_stage[stage-1],_facing,false)):
				continue
		foe.take_damage(damage_by_stage[stage-1])
		hits+=1
	if stage==3 and hits>0:
		health=minf(max_health,health+minf(12.0,float(hits)*4.0))
	if hits>0:
		_hit_confirm_remaining=.24
		_hit_confirm_count=mini(hits,6)
		_impact_time=.22
		_shake_time=maxf(_shake_time,.12)

func _start_wolf_pounce()->void:
	_wolf_pounce_time=WOLF_POUNCE_DURATION
	_wolf_pounce_facing=_facing
	_wolf_pounce_hits.clear()
	velocity.x=_wolf_pounce_facing*WOLF_POUNCE_SPEED
	velocity.y=minf(velocity.y,-110.0)
	_impact_time=maxf(_impact_time,.13)

func _wolf_pounce_sweep(start:Vector2,finish:Vector2)->void:
	var travel:Vector2=finish-start
	var hits:int=0
	for foe in get_tree().get_nodes_in_group("enemy"):
		if not foe is Node2D or not foe.has_method("take_damage") or foe in _wolf_pounce_hits:
			continue
		var target_pos:Vector2=foe.global_position+Vector2(0,-10)
		var factor:float=clampf((target_pos-start).dot(travel)/maxf(travel.length_squared(),.001),0,1)
		var contact:Vector2=start+travel*factor
		if target_pos.distance_to(contact)>48.0:
			continue
		# A phase-shifting boss cannot be hit or consume a pounce's
		# once-per-target allowance until it becomes tangible again.
		if foe.has_method("can_receive_attack_at"):
			if not bool(foe.can_receive_attack_at(contact,48.0,_wolf_pounce_facing,true)):
				continue
		_wolf_pounce_hits.append(foe)
		foe.take_damage(WOLF_POUNCE_DAMAGE)
		hits+=1
	if hits>0:
		_hit_confirm_remaining=.24
		_hit_confirm_count=mini(_wolf_pounce_hits.size(),6)
		_impact_time=.22
		_shake_time=maxf(_shake_time,.12)

func _human_morning_star_attack()->void:
	_human_swing_duration=maxf(.001,_attack_time)
	if _human_combo_window<=0.0:
		_human_combo_step=0
	var swing:int=_human_combo_step
	_human_last_swing=swing
	_human_combo_step=(swing+1)%3
	_human_combo_window=HUMAN_CHAIN_COMBO_WINDOW
	_strike(HUMAN_CHAIN_DAMAGE[swing],HUMAN_CHAIN_REACH[swing],false)
	if swing==2:
		_impact_time=maxf(_impact_time,.25)
		_shake_time=maxf(_shake_time,.13)

# Phoenix exchanges the ordinary close-range swipe for three narrow
# fire-feather trajectories. They favor airborne spacing and scorch targets.
func _launch_phoenix_feathers()->void:
	for spread in [-.21,0.0,.21]:
		var feather:Node2D=PHOENIX_FEATHER.new()
		feather.direction=Vector2(_facing,0).rotated(spread)
		feather.shooter=self
		feather.base_damage=12.0
		get_parent().add_child(feather)
		feather.global_position=global_position+Vector2(_facing*32,-18)+Vector2(0,spread*30.0)
	_impact_time=maxf(_impact_time,.12)

# Spore Titan throws a slow, arcing seed. It creates a lingering fungal
# cloud that damages enemies which remain inside instead of instant melee.
func _throw_spore_pod()->void:
	var pod:Node2D=SPORE_POD.new()
	pod.shooter=self
	pod.velocity=Vector2(_facing*SPORE_POD.POD_SPEED,SPORE_POD.POD_LIFT)
	get_parent().add_child(pod)
	pod.global_position=global_position+Vector2(_facing*40,-19)
	_impact_time=maxf(_impact_time,.13)

# Gravity Beast traps small enemies briefly in a localized gravity well,
# then flings them away; large arena bosses remain anchored.
func _cast_gravity_well()->void:
	var well:Node2D=GRAVITY_WELL.new()
	well.shooter=self
	well.direction=_facing
	get_parent().add_child(well)
	well.global_position=global_position+Vector2(_facing*132,-40)
	_impact_time=maxf(_impact_time,.15)

# Leviathan launches a piercing water-pressure current, with better
# reach, force and damage while swimming.
func _launch_leviathan_pressure()->void:
	var current:Node2D=LEVIATHAN_PRESSURE_WAVE.new()
	current.direction=_facing
	current.underwater=water_swimming
	current.shooter=self
	get_parent().add_child(current)
	current.global_position=global_position+Vector2(_facing*35,-12)
	_impact_time=maxf(_impact_time,.15)

# Ink Demon's lash leaves a lingering strip of cursed ink which damages
# crossing enemies and temporarily silences compatible ranged foes.
func _cast_ink_fissure()->void:
	var fissure:Node2D=INK_FISSURE.new()
	fissure.facing=_facing
	fissure.shooter=self
	get_parent().add_child(fissure)
	fissure.global_position=global_position+Vector2(0,-18)
	_impact_time=maxf(_impact_time,.14)

# Chrono Phantom stamps an attack at a fixed location and rewrites it
# after a short delay; moving enemies may escape the echo.
func _cast_chrono_echo()->void:
	var echo:Node2D=CHRONO_ECHO.new()
	echo.facing=_facing
	echo.shooter=self
	get_parent().add_child(echo)
	echo.global_position=global_position+Vector2(0,-13)
	_impact_time=maxf(_impact_time,.14)

# Mirror Wraith throws a cut forward, then attacks behind its original
# position via a delayed reflection. The player can change sides freely.
func _cast_mirror_prism()->void:
	var prism:Node2D=MIRROR_PRISM.new()
	prism.facing=_facing
	prism.shooter=self
	get_parent().add_child(prism)
	prism.global_position=global_position+Vector2(0,-14)
	_impact_time=maxf(_impact_time,.15)

# Glutton Beast's staged maw opens deceptively, then bites twice.
# Landing a bite grants modest HP without exceeding the normal health cap.
func _start_glutton_chomp()->void:
	var chomp:Node2D=GLUTTON_CHOMP.new()
	chomp.facing=_facing
	chomp.shooter=self
	get_parent().add_child(chomp)
	chomp.global_position=global_position+Vector2(0,-14)
	_impact_time=maxf(_impact_time,.14)

# Bone Colossus raises three sequential spikes that travel outward.
# Timing and spacing favor ground enemies over high flying targets.
func _raise_bone_spikes()->void:
	var spikes:Node2D=BONE_SPIKE_WAVE.new()
	spikes.facing=_facing
	spikes.shooter=self
	get_parent().add_child(spikes)
	spikes.global_position=global_position+Vector2(0,-12)
	_impact_time=maxf(_impact_time,.18)

# Molten Juggernaut uses one delayed crushing strike followed by a
# series of lingering ember pulses around the impact zone.
func _slam_molten_hammer()->void:
	var impact:Node2D=MOLTEN_IMPACT.new()
	impact.facing=_facing
	impact.shooter=self
	get_parent().add_child(impact)
	impact.global_position=global_position+Vector2(0,-17)
	_impact_time=maxf(_impact_time,.17)

# Chimera Prime combines a brutal cleave, fire feathers and a gravity
# rupture in a three-hit rotation. An attack always advances its form style.
func _chimera_triad_attack()->void:
	var current:int=_chimera_cycle_step
	_chimera_last_style=current
	_chimera_cycle_step=(current+1)%3
	_chimera_combo_flash=.42
	match current:
		0:
			_strike(72.0,188.0,false)
		1:
			for angle in [-.13,0.0,.13]:
				var feather:Node2D=PHOENIX_FEATHER.new()
				feather.direction=Vector2(_facing,0).rotated(angle)
				feather.shooter=self
				feather.base_damage=22.0
				get_parent().add_child(feather)
				feather.global_position=global_position+Vector2(_facing*36,-22)
		2:
			_cast_gravity_well()
	_impact_time=maxf(_impact_time,.16)

func _launch_signature_basic()->void:
	# Golem head bowls through a crowd; Wind-Up gears ricochet off level walls.
	# Neither attack uses the old short-range hit sweep.
	var projectile:Node2D=HERO_SIGNATURE_PROJECTILE.new()
	projectile.kind=HERO_SIGNATURE_PROJECTILE.GOLEM_HEAD if _form==2 else HERO_SIGNATURE_PROJECTILE.GEAR
	projectile.direction=_facing
	projectile.damage=float(DAMAGE[_form])
	projectile.speed=520.0 if _form==2 else 480.0
	projectile.lifetime=2.1 if _form==2 else 3.0
	projectile.shooter=self
	if _form==2:
		_golem_head_flight_time=2.1
	get_parent().add_child(projectile)
	projectile.global_position=global_position+Vector2(_facing*29,-13)

func _strike(amount: float, reach: float, omnidirectional: bool) -> void:
	# Record only the immediate charged strike, never delayed afterwaves.
	if _super_time>0.64 and _super_visual_reach<=0.0:
		_super_visual_reach=reach
		_super_visual_omni=omnidirectional
		_super_visual_facing=_facing
	var hits := 0
	for enemy in get_tree().get_nodes_in_group("enemy"):
		if not enemy is Node2D or not enemy.has_method("take_damage"):
			continue
		var offset: Vector2 = enemy.global_position - global_position
		var in_range := offset.length() <= reach and (omnidirectional or offset.x * _facing >= -12.0)
		# Large bosses can define their actual visual hit silhouette, rather
		# than being hittable only near their origin point.
		if enemy.has_method("can_receive_attack_at"):
			in_range = bool(enemy.can_receive_attack_at(global_position, reach, _facing, omnidirectional))
		if in_range:
			enemy.take_damage(amount)
			hits += 1
	if hits > 0:
		_hit_confirm_remaining=.24
		_hit_confirm_count=mini(hits,6)
		_impact_time = 0.22
		_shake_time = minf(0.28, _shake_time + 0.1 + float(hits) * 0.045)

# Cosmetic super identities. These shapes are tied to the casting form,
# not the currently selected morph, and have no collision or extra damage.
func _draw_super_signature(progress:float,fade:float)->void:
	var reach:float=_super_visual_reach
	var accent:Color=_super_visual_tint
	match _super_visual_form:
		1:
			# Wolf: converging slash streaks chase the forward shock front.
			for claw in range(4):
				var yy:float=(float(claw)-1.5)*33.0
				var head:float=_super_visual_facing*(45.0+progress*(reach-49.0))
				draw_line(Vector2(head-_super_visual_facing*85.0,yy+21),
					Vector2(head,yy-19),Color(accent,.66*fade),5.0,true)
				draw_circle(Vector2(head,yy-19),4.0,Color(.92,.98,1,.77*fade))
		3:
			# Phoenix: expanding feathers arc outward from an ember core.
			for feather in range(12):
				var theta:float=TAU*float(feather)/12.0+progress*.28
				var direction:Vector2=Vector2.from_angle(theta)
				var center:Vector2=direction*(39.0+progress*(reach-53.0))
				var wing:Vector2=direction.rotated(PI*.5)
				draw_colored_polygon(PackedVector2Array([
					center+direction*17.0,center-wing*9.0,
					center-direction*21.0,center+wing*9.0]),
					Color(accent,.51*fade))
				draw_line(center-direction*13.0,center+direction*12.0,
					Color(1,.97,.72,.56*fade),2.0,true)
		2:
			# Golem: stone shock plates crack outward in a stepped pattern.
			for shard in range(10):
				var theta:float=TAU*float(shard)/10.0
				var vector:Vector2=Vector2.from_angle(theta)
				var tangent:Vector2=vector.rotated(PI*.5)
				var distance:float=reach*(.24+.7*progress)
				var origin:Vector2=vector*distance
				draw_colored_polygon(PackedVector2Array([
					origin+vector*13,origin-tangent*10,
					origin-vector*12,origin+tangent*8]),
					Color(accent,.54*fade))
		5:
			# Wind-Up: spring loops uncoil around eight staggered copper teeth.
			for coil in range(8):
				var theta:float=TAU*float(coil)/8.0+progress*2.1
				var vector:Vector2=Vector2.from_angle(theta)
				var origin:Vector2=vector*(30+progress*(reach-35))
				draw_arc(origin,8.0+3.0*sin(progress*TAU+coil),0,TAU,16,
					Color(accent,.62*fade),2.6,true)
				draw_line(origin,origin+vector*21,Color(1,.89,.63,.63*fade),3,true)
		4:
			# Parasite: pulsing split bio-veins and reaching thorn tips.
			for tendril in range(9):
				var theta:float=TAU*float(tendril)/9.0
				var direction:Vector2=Vector2.from_angle(theta)
				var bend:Vector2=direction.rotated(.24*sin(progress*TAU+tendril))
				var mid:Vector2=bend*(reach*.42)
				var end:Vector2=direction*(reach*(.43+.54*progress))
				draw_line(Vector2.ZERO,mid,Color(accent,.39*fade),5,true)
				draw_line(mid,end,Color(accent,.56*fade),3.5,true)
				draw_circle(end,5.0,Color(.86,1,.67,.64*fade))
		6:
			# Leviathan: nested crest lines of a rolling water swell.
			for crest in range(5):
				var radius:float=reach*(.27+.15*crest)+progress*13.0
				var start_angle:float=-PI*.7+crest*.15
				draw_arc(Vector2.ZERO,radius,start_angle,
					start_angle+PI*1.6,46,Color(accent,.48*fade),5.0-crest*.55,true)
				for bubble in range(7):
					var theta:float=TAU*float(bubble)/7.0+crest*.17
					var pos:Vector2=Vector2.from_angle(theta)*radius
					draw_circle(pos,2+float(bubble%3),Color(.86,1,1,.39*fade))
		7:
			# Spore: a radiating mycelial branching network with floating spores.
			for root in range(10):
				var theta:float=TAU*float(root)/10.0
				var direction:Vector2=Vector2.from_angle(theta)
				var mid:Vector2=direction*(reach*.51)
				var tip:Vector2=direction*(reach*(.55+.42*progress))
				draw_line(Vector2.ZERO,mid,Color(accent,.40*fade),4.5,true)
				draw_line(mid,tip,Color(accent,.60*fade),2.8,true)
				for branch in [-1.0,1.0]:
					var off:Vector2=direction.rotated(branch*.42)*(reach*.21)
					draw_line(mid,mid+off,Color(accent,.35*fade),2,true)
				draw_circle(tip,3.4,Color(.85,1,.72,.63*fade))
		8:
			# Gravity: three rings of compressed distortion and orbiting debris.
			for orbit in range(3):
				var orbit_radius:float=reach*(.31+.19*orbit)+progress*18.0
				draw_arc(Vector2.ZERO,orbit_radius,PI*.15+orbit*.5,
					TAU-PI*.2+orbit*.5,52,Color(accent,.31*fade),2.5,true)
				for rock in range(4):
					var theta:float=TAU*float(rock)/4.0+orbit*.5-progress*2.1
					var point:Vector2=Vector2.from_angle(theta)*orbit_radius
					draw_circle(point,4.0+float(orbit),Color(accent,.62*fade))
		10:
			# Chrono: converging clock hands and dial tick marks.
			var dial:float=reach*(.24+.64*progress)
			for tick in range(12):
				var theta:float=TAU*float(tick)/12.0
				var vector:Vector2=Vector2.from_angle(theta)
				draw_line(vector*(dial-13),vector*dial,
					Color(accent,.61*fade),3.0,true)
			for hand in range(2):
				var theta:float=-PI*.5+progress*(TAU if hand==0 else -TAU*.5)
				draw_line(Vector2.ZERO,Vector2.from_angle(theta)*dial*(.67 if hand==0 else .45),
					Color(accent,.59*fade),4.0,true)
		9:
			# Ink: curling calligraphy strokes ripple from a spilled seal.
			for stroke in range(8):
				var theta:float=TAU*float(stroke)/8.0+progress*.36
				var radius:float=reach*(.22+.71*progress)
				var origin:Vector2=Vector2.from_angle(theta)*radius
				var curl:Vector2=Vector2.from_angle(theta+PI*.62)*26.0
				draw_line(origin,origin+curl,Color(accent,.63*fade),6,true)
				draw_arc(origin+curl,13,theta,theta+PI*1.52,19,
					Color(accent,.42*fade),3,true)
		11:
			# Mirror: symmetrical reflected beams split around a glass axis.
			for facet in range(6):
				var theta:float=TAU*float(facet)/6.0+progress*.2
				var vector:Vector2=Vector2.from_angle(theta)
				var end:Vector2=vector*(reach*(.4+.56*progress))
				draw_line(Vector2.ZERO,end,Color(accent,.44*fade),3.5,true)
				draw_colored_polygon(PackedVector2Array([
					end+vector*18,end+vector.rotated(PI*.5)*14,
					end-vector*16,end-vector.rotated(PI*.5)*14]),
					Color(accent,.37*fade))
		12:
			# Glutton: concentric snapping teeth radiate from a circular maw.
			for tooth in range(16):
				var theta:float=TAU*float(tooth)/16.0
				var vector:Vector2=Vector2.from_angle(theta)
				var tangent:Vector2=vector.rotated(PI*.5)
				var radius:float=reach*(.6+.36*progress)
				var point:Vector2=vector*radius
				draw_colored_polygon(PackedVector2Array([
					point+vector*19,point-tangent*9,point+tangent*9]),
					Color(accent,.58*fade))
		13:
			# Bone: skeletal rib arcs fan outward and split into spikes.
			for rib in range(10):
				var theta:float=TAU*float(rib)/10.0
				var vector:Vector2=Vector2.from_angle(theta)
				var radius:float=reach*(.34+.6*progress)
				var point:Vector2=vector*radius
				draw_line(vector*35,point,Color(accent,.43*fade),5,true)
				draw_line(point,point+vector*22,
					Color(1,.96,.85,.57*fade),3,true)
				for branch in [-1.0,1.0]:
					draw_line(point-vector*19,
						point+vector.rotated(branch*.62)*15,
						Color(accent,.31*fade),2,true)
		14:
			# Molten: erupting radial fissures with sparks at each split.
			for crack in range(12):
				var theta:float=TAU*float(crack)/12.0
				var vector:Vector2=Vector2.from_angle(theta)
				var tangent:Vector2=vector.rotated(PI*.5)
				var radius:float=reach*(.27+.67*progress)
				var half:Vector2=vector*(radius*.55)+tangent*(9 if crack%2==0 else -9)
				var tip:Vector2=vector*radius
				draw_line(Vector2.ZERO,half,Color(accent,.53*fade),5,true)
				draw_line(half,tip,Color(1,.72,.3,.64*fade),4,true)
				draw_circle(tip,4+float(crack%3),Color(1,.96,.54,.72*fade))
		15:
			# Chimera: convergent triad of remembered morph energies.
			for strand in range(3):
				var theta:float=TAU*float(strand)/3.0-progress*.48
				var strand_color:Color=[
					Color("ffae78"),Color("9cedc5"),Color("cfadff")][strand]
				for step in range(5):
					var fraction:float=float(step)/5.0
					var radius:float=reach*(.28+fraction*.65)
					var a:Vector2=Vector2.from_angle(theta+fraction*.56)*radius
					var b:Vector2=Vector2.from_angle(theta+(fraction+.2)*.56)*(radius+reach*.12)
					draw_line(a,b,Color(strand_color,.52*fade),6.0-0.5*step,true)

func _draw() -> void:
	# A brief visible confirmation on healing/saving and on returning after
	# defeat. Both effects are purely cosmetic and avoid covering combat cues.
	if _checkpoint_flash_remaining>0.0:
		var strength:float=clampf(_checkpoint_flash_remaining/1.25,0.0,1.0)
		var reach:float=1.0-strength
		draw_arc(Vector2(0,-15),31.0+reach*34.0,0,TAU,40,
			Color(.46,1.0,.67,.72*strength),3.0,true)
		for i in range(5):
			var angle:float=TAU*float(i)/5.0+_visual_clock*.9
			var point:Vector2=Vector2(0,-15)+Vector2.from_angle(angle)*(34+reach*18)
			draw_circle(point,2.8,Color(.66,1.0,.77,.56*strength))
		draw_string(ThemeDB.fallback_font,Vector2(-76,-89-reach*8),
			"CHECKPOINT SAVED +20% HP",HORIZONTAL_ALIGNMENT_LEFT,-1,12,
			Color(.74,1.0,.82,strength))
	elif _respawn_flash_remaining>0.0:
		var strength:float=clampf(_respawn_flash_remaining/1.55,0.0,1.0)
		var reach:float=1.0-strength
		draw_arc(Vector2(0,-14),27.0+reach*54.0,0,TAU,42,
			Color(.58,.83,1.0,.62*strength),3.0,true)
		for i in range(6):
			var angle:float=TAU*float(i)/6.0-_visual_clock*.55
			var point:Vector2=Vector2(0,-14)+Vector2.from_angle(angle)*(35+reach*24)
			draw_circle(point,2.8,Color(.75,.88,1.0,.44*strength))
		draw_string(ThemeDB.fallback_font,Vector2(-71,-88-reach*8),
			"CHECKPOINT RECOVERED",HORIZONTAL_ALIGNMENT_LEFT,-1,12,
			Color(.76,.9,1.0,strength))
	# Wolf pounce streaks remain visible throughout the committed dash.
	if _form==1 and _wolf_pounce_time>0.0:
		var fade:float=clampf(_wolf_pounce_time/WOLF_POUNCE_DURATION,0,1)
		for i in range(4):
			var tail_x:float=-_wolf_pounce_facing*(25+i*18)
			var tail_y:float=-18+float(i%3)*16
			draw_line(Vector2(tail_x,tail_y),
				Vector2(tail_x-_wolf_pounce_facing*(35+i*5),tail_y+4),
				Color(.65,.84,1.0,.35*fade),4,true)
	# Visible local feedback: trapped clock hands wind down around the hero,
	# then a short golden burst signals that normal movement has returned.
	if temporal_slow_remaining>0.0:
		var fraction:float=clampf(temporal_slow_remaining/maxf(temporal_slow_total,.1),0,1)
		var halo:=Color(.99,.73,.32,.52+.23*sin(_visual_clock*11))
		draw_arc(Vector2(0,-13),40,-PI*.5,-PI*.5+TAU*fraction,44,halo,4,true)
		draw_circle(Vector2(0,-13),30,Color(.75,.48,.18,.13))
		for tick in range(8):
			var angle:float=TAU*float(tick)/8+_visual_clock*.4
			var a:=Vector2.from_angle(angle)
			draw_line(Vector2(0,-13)+a*30,Vector2(0,-13)+a*39,
				Color(.99,.85,.48,.71),3,true)
		draw_string(ThemeDB.fallback_font,Vector2(-24,-60),
			"%.1fs" % temporal_slow_remaining,HORIZONTAL_ALIGNMENT_LEFT,-1,14,
			Color("fbdc99"))
	elif temporal_release_flash>0:
		var amount:float=temporal_release_flash/.65
		draw_arc(Vector2(0,-13),42+(1-amount)*35,0,TAU,40,
			Color(.72,1,.82,.72*amount),4,true)
	var tint: Color = TINTS[_form]
	if _hurt_time > 0.0 and int(_hurt_time * 18.0) % 2 == 0:
		tint = Color.WHITE
	# Human's bright blue evasive trail and Morph Break emergency pulse.
	if _dodge_remaining>0.0:
		var strength := _dodge_remaining/DODGE_DURATION
		for i in range(4):
			var pos := Vector2(-_dodge_direction*(18.0+float(i)*20.0),-6)
			draw_circle(pos,13.0-float(i)*2.0,Color(.4,.8,1.0,strength*(.29-float(i)*.04)))
	if _form==0 and _dodge_remaining>0.0:
		var evasion:float=clampf(_dodge_remaining/DODGE_DURATION,0.0,1.0)
		var travel:float=1.0-evasion
		for echo in range(3):
			var x:float=-_dodge_direction*(20.0+float(echo)*17.0+travel*11.0)
			draw_arc(Vector2(x,-12),22.0+float(echo)*3.0,
				-PI*.54,PI*.54,22,Color(.61,.9,1.0,evasion*(.5-float(echo)*.11)),3.0,true)
		# The ending spark helps distinguish immunity from the cooldown.
		if evasion<.35:
			draw_arc(Vector2(0,-12),40.0+(1.0-evasion)*8.0,0,TAU,38,
				Color(.69,1.0,.97,(.35-evasion)*1.45),2.6,true)
	if morph_break_flash>0.0:
		var burst := 1.0-morph_break_flash/1.4
		for ring in range(3):
			draw_arc(Vector2(0,-6),40+burst*165+ring*25,0,TAU,48,
				Color(.63,.88,1.0,.62*(morph_break_flash/1.4)),5,true)
	if _form!=0 and can_cast_super():
		# A small moving perimeter reads READY without hiding the character.
		var glow:float=.43+.17*sin(_visual_clock*7.0)
		draw_arc(Vector2(0,-9),48.0,0,TAU,44,Color(tint,glow),3.0,true)
		for spark in range(4):
			var a:float=_visual_clock*.8+TAU*float(spark)/4.0
			draw_circle(Vector2(0,-9)+Vector2.from_angle(a)*48.0,
				3.0,Color(tint,.62))
	if _ready_super_pulse>0.0 and _form!=0:
		var ready_progress:float=1.0-_ready_super_pulse/.8
		draw_arc(Vector2(0,-9),40+ready_progress*45,0,TAU,40,
			Color(tint,(1-ready_progress)*.72),5,true)
	if _morph_burst_remaining>0.0:
		var fraction:float=1.0-_morph_burst_remaining/.55
		for burst in range(10):
			var angle:float=TAU*float(burst)/10.0
			var dir:Vector2=Vector2.from_angle(angle)
			var inner:float=22.0+fraction*52.0
			draw_line(dir*inner+Vector2(0,-10),
				dir*(inner+12)+Vector2(0,-10),
				Color(tint,(1-fraction)*.65),3,true)
	if morph_lock_remaining>0.0:
		draw_string(ThemeDB.fallback_font,Vector2(-55,-74),
			"LAST STAND %.0fs" % ceilf(morph_lock_remaining),
			HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("d0f6ff"))
	# Motion arcs sit behind the creature, with a readable direction and speed.
	_draw_kinetic_trails(tint)
	# Different silhouettes and strong colors make form changes clear without art assets.
	match _form:
		0:
			_draw_human_sprite()
			_draw_human_morning_star()
		1:
			_draw_wolf_sprite()
		2:
			_draw_golem_sprite()
		3:
			_draw_phoenix_sprite()
		4:
			_draw_parasite_sprite()
		15:
			_draw_chimera_prime_art(tint)
		14:
			_draw_molten_juggernaut_art(tint)
		13:
			_draw_bone_colossus_art(tint)
		12:
			_draw_glutton_beast_art(tint)
		11:
			_draw_mirror_wraith_art(tint)
		10:
			_draw_chrono_phantom_art(tint)
		9:
			_draw_ink_demon_art(tint)
		8:
			_draw_gravity_sprite()
		7:
			_draw_spore_sprite()
		6:
			_draw_leviathan_sprite()
		5:
			_draw_windup_sprite()
		3:
			draw_colored_polygon(PackedVector2Array([Vector2(0,-11), Vector2(-29,-20), Vector2(-16,9), Vector2(0,18), Vector2(16,9), Vector2(29,-20)]), tint)
			draw_circle(Vector2(0,-11), 9, tint.lightened(0.4))
			draw_colored_polygon(PackedVector2Array([Vector2(-8,12),Vector2(0,28),Vector2(8,12)]), Color("fff0a0"))
	draw_circle(Vector2(_facing * 4,-14), 2.5, Color("152031"))
	if _attack_time > 0.0:
		var recovery:float=maxf(.001,_human_swing_duration if _form==0 else attack_recovery_duration())
		var attack_fraction:float=clampf(1.0-_attack_time/recovery,0.0,1.0)
		var trail_alpha:float=sin(PI*attack_fraction)
		var sweep_center:float=lerpf(-.72,.68,attack_fraction)
		var start_angle:float=sweep_center-.32 if _facing>0 else PI-sweep_center-.32
		var end_angle:float=sweep_center+.32 if _facing>0 else PI-sweep_center+.32
		draw_arc(Vector2.ZERO,float(REACH[_form])*.72,start_angle,end_angle,
			18,Color(tint.lightened(.35),.14+.72*trail_alpha),3.0+3.0*trail_alpha,true)
	if _super_time > 0.0 and _super_visual_reach>0.0:
		var progress:float=clampf(1.0-_super_time/.65,0,1)
		var fade:float=(1.0-progress)*(1.0-progress)
		var angle_start:float=0.0 if _super_visual_omni else (-PI*.5 if _super_visual_facing>0 else PI*.5)
		var angle_end:float=TAU if _super_visual_omni else (PI*.5 if _super_visual_facing>0 else PI*1.5)
		# Keep the original casting form's tint even if the player morphs
		# during the fade; the blast belongs to its origin form.
		draw_arc(Vector2.ZERO,_super_visual_reach,
			angle_start,angle_end,72,Color(_super_visual_tint,.48*fade),5,true)
		draw_arc(Vector2.ZERO,
			28.0+progress*(_super_visual_reach-28.0),
			angle_start,angle_end,72,Color(_super_visual_tint,.54*fade),7,true)
		if not _super_visual_omni:
			for a in [angle_start,angle_end]:
				draw_line(Vector2.ZERO,
					Vector2.from_angle(a)*_super_visual_reach,
					Color(_super_visual_tint,.16*fade),2,true)
		_draw_super_signature(progress,fade)
	if _morph_time > 0.0:
		draw_arc(Vector2.ZERO,35.0+clampf(1.0-_morph_time/.5,0,1)*38.0,
			0.0,TAU,36,Color(tint,clampf(_morph_time/.4,0,1)),5.0,true)
	_draw_combat_fx(tint)
	if _form==15 and _chimera_combo_flash>0:
		var glow:float=_chimera_combo_flash/.42
		var hue:Color=[Color("ffc891"),Color("ff944c"),Color("d4acff")][_chimera_last_style]
		draw_arc(Vector2(0,-15),54,0,TAU,40,Color(hue,glow*.72),5,true)
		for i in range(3):
			var angle:float=TAU*float(i)/3-PI*.5
			draw_circle(Vector2(0,-15)+Vector2.from_angle(angle)*54,5 if i==_chimera_last_style else 3,Color(hue,glow))
	if _form==4 and _parasite_lash_time>0:
		var fade:float=clampf(_parasite_lash_time/.34,0,1)
		for barb in range(_parasite_lash_stage):
			var tip:Vector2=Vector2(_facing*(125+barb*37),-33+(barb-1)*29)
			var mid:Vector2=Vector2(_facing*(59+barb*15),-45+sin(_visual_clock*17+barb)*12)
			draw_line(Vector2(_facing*16,-24),mid,Color(.39,.83,.42,.74*fade),7,true)
			draw_line(mid,tip,Color(.75,1,.52,.85*fade),5,true)
			draw_circle(tip,7,Color(.89,1,.64,.9*fade))
	_draw_transformation_chrysalis(tint)
	if _hit_confirm_remaining>0.0:
		# Brief impact sparks confirm hits without obscuring the foe or HUD.
		var contact:float=_hit_confirm_remaining/.24
		for spark in range(_hit_confirm_count*3):
			var a:float=TAU*float(spark)/maxf(1.0,float(_hit_confirm_count*3))
			var dir:Vector2=Vector2.from_angle(a)
			var radius:float=23+36*(1-contact)
			draw_circle(Vector2(0,-8)+dir*radius,
				2.0+2.0*contact,Color(1,.95,.55,contact*.8))
	if _impact_time > 0.0:
		var strength := _impact_time / 0.28
		for i in range(6):
			var angle := TAU * float(i)/6.0
			var direction := Vector2.from_angle(angle)
			draw_line(direction * 20.0, direction * (32.0 + 20.0 * (1.0 - strength)), Color(1.0,0.97,0.68,strength), 3.0, true)
	if _form == 4 and _aftershock_time > 0.0:
		var wave := 1.0 - _aftershock_time/0.6
		draw_arc(Vector2.ZERO, 90.0 + wave * 260.0, 0.0, TAU, 60, Color(0.61,1.0,0.28,0.7*(1.0-wave)), 9.0, true)
	if _form == 4 and evolution_flash > 0.0:
		for ring in range(3):
			draw_arc(Vector2.ZERO, 45.0 + ring * 26.0 + (1.2-evolution_flash) * 60.0, 0, TAU, 40, Color(0.68, 1.0, 0.35, evolution_flash / 1.2), 6.0, true)

# v12.3 — final four playable transformations, art only.
func _draw_glutton_beast_art(_tint:Color)->void:
	var t:float=_visual_clock
	var wobble:float=sin(t*4.7)*5.0
	var open:float=8.0+absf(sin(t*2.9))*14.0
	var frosting:Color=Color("f3a5d0")
	var candy:Color=Color("ffe7a3")
	var mouth:Color=Color("541f45")
	# Jiggling gumdrop legs keep the cute disguise visibly unstable.
	for side in [-1.0,1.0]:
		var step:float=sin(t*6.5+side)*6.0
		draw_line(Vector2(side*21,15+wobble),Vector2(side*30,39+step),
			Color("ad5187"),13,true)
		draw_circle(Vector2(side*30,39+step),11,Color("ffd17e"))
	# Candy tendrils have three-fingered pincers around each wrist.
	for side in [-1.0,1.0]:
		var wave:float=sin(t*5+side)*15.0
		draw_line(Vector2(side*31,-14+wobble),
			Vector2(side*52,2+wave+wobble),Color("e986b6"),11,true)
		for finger in range(3):
			draw_line(Vector2(side*52,2+wave+wobble),
				Vector2(side*(59+finger*7),9+wave+finger*5+wobble),
				candy,3.5,true)
	# Sweet icing shell melts over the edge of a swollen predator body.
	draw_circle(Vector2(0,-18+wobble),43,Color("ad4b8c"))
	draw_circle(Vector2(0,-23+wobble),39,frosting)
	for drip in range(7):
		var x:float=-31+float(drip)*10
		var drip_length:float=8+absf(sin(t*3+drip))*8
		draw_line(Vector2(x,-17+wobble),Vector2(x,-8+drip_length+wobble),
			Color("f6bad6"),5,true)
	# A cute expression sits above a mouth stretching impossibly wide.
	for side in [-1.0,1.0]:
		draw_circle(Vector2(side*15,-39+wobble),8,Color("fff5ea"))
		draw_circle(Vector2(side*15+_facing*2,-38+wobble),3.5,
			Color("43283f"))
	for cheek in [-1.0,1.0]:
		draw_circle(Vector2(cheek*27,-27+wobble),6,Color("e869a5"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-31,-16+wobble),Vector2(-28,-3-open*.25+wobble),
		Vector2(-20,9+open*.5+wobble),Vector2(0,15+open+wobble),
		Vector2(20,9+open*.5+wobble),Vector2(28,-3-open*.25+wobble),
		Vector2(31,-16+wobble)]),mouth)
	for tooth in range(7):
		var x:float=-25+float(tooth)*8.3
		draw_colored_polygon(PackedVector2Array([
			Vector2(x-4,-12+wobble),Vector2(x+5,-12+wobble),
			Vector2(x,-1+wobble)]),Color("fff7e3"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x-4,9+open*.4+wobble),
			Vector2(x+5,9+open*.4+wobble),
			Vector2(x,1+open*.4+wobble)]),Color("fff7e3"))
	# Rotating sprinkles give the shell personality without hiding the jaw.
	for sprinkle in range(9):
		var a:float=t*.65+TAU*float(sprinkle)/9.0
		var pos:Vector2=Vector2(0,-20+wobble)+Vector2.from_angle(a)*43
		draw_circle(pos,4.5,Color("ffe5a1") if sprinkle%2==0 else Color("87f3d4"))

func _draw_bone_colossus_art(_tint:Color)->void:
	var t:float=_visual_clock
	var rattle:float=sin(t*7.5)*2.8
	var bone:Color=Color("e9e4cb")
	var shadow:Color=Color("9daea7")
	var hollow:Color=Color("293536")
	# Jointed legs and wide three-toed skeletal feet.
	for side in [-1.0,1.0]:
		var gait:float=sin(t*4+side)*6
		draw_line(Vector2(side*14,14),Vector2(side*24,32+gait),
			shadow,12,true)
		draw_circle(Vector2(side*24,32+gait),8,bone)
		for toe in range(3):
			draw_line(Vector2(side*24,32+gait),
				Vector2(side*(31+toe*6),43+gait),bone,3.5,true)
	# Two shoulders unfold into massive articulated bone claws.
	for side in [-1.0,1.0]:
		var swing:float=sin(t*4.8+side)*13
		draw_circle(Vector2(side*27,-36+rattle),14,shadow)
		draw_line(Vector2(side*27,-36+rattle),
			Vector2(side*43,-4+swing),bone,12,true)
		draw_circle(Vector2(side*43,-4+swing),7,shadow)
		draw_line(Vector2(side*43,-4+swing),
			Vector2(side*56,23+swing),bone,11,true)
		for claw in range(4):
			draw_line(Vector2(side*56,23+swing),
				Vector2(side*(61+claw*6),35+swing+claw*4),
				Color("fff8e2"),3,true)
	# Spinal column and hollow, expanding rib cage.
	for vertebra in range(6):
		var yy:float=-46+vertebra*12
		draw_circle(Vector2(0,yy+rattle*.3),5.5,bone)
	for rib in range(5):
		var yy:float=-40+rib*11
		for side in [-1.0,1.0]:
			var exhale:float=sin(t*3.5+rib*.25)*4
			draw_arc(Vector2(0,yy+rattle),21+rib%2*5+exhale,
				PI*.05 if side>0 else PI*1.05,
				PI*.95 if side>0 else PI*1.95,22,bone,5,true)
			draw_circle(Vector2(side*24,yy+rattle),3.5,shadow)
	# Cracked animal skull, articulated jaw and swept horn fragments.
	var nod:float=sin(t*2.5)*3
	draw_colored_polygon(PackedVector2Array([
		Vector2(-28,-57+nod),Vector2(-24,-78+nod),
		Vector2(-9,-88+nod),Vector2(10,-87+nod),
		Vector2(27,-73+nod),Vector2(26,-54+nod),
		Vector2(16,-42+nod),Vector2(-17,-42+nod)]),bone)
	for horn in [-1.0,1.0]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(horn*19,-77+nod),Vector2(horn*41,-113+nod),
			Vector2(horn*29,-71+nod)]),shadow)
		draw_circle(Vector2(horn*11,-66+nod),9,hollow)
		draw_circle(Vector2(horn*12,-67+nod),3.5,Color("a7f7c6"))
	draw_line(Vector2(-16,-48+nod),Vector2(17,-48+nod),
		Color("80938a"),5,true)
	var jaw:float=sin(t*5.4)*4
	draw_line(Vector2(-15,-42+nod),Vector2(15,-42+nod+jaw),
		bone,6,true)
	for tooth in range(5):
		var x:float=-13+tooth*6
		draw_line(Vector2(x,-42+nod),Vector2(x,-37+nod+jaw),
			Color("fff8e2"),2,true)

func _draw_molten_juggernaut_art(_tint:Color)->void:
	var t:float=_visual_clock
	var heat:float=sin(t*5.2)*4
	var crust:Color=Color("302e38")
	var armor:Color=Color("51444a")
	var lava:Color=Color("ff8e40")
	# Heavy iron-shod boots and glowing joints.
	for side in [-1.0,1.0]:
		var stomp:float=sin(t*3.7+side)*3
		draw_line(Vector2(side*15,7),Vector2(side*21,29+stomp),
			armor,17,true)
		draw_rect(Rect2(side*22-17,22+stomp,34,14),crust)
		draw_line(Vector2(side*8,20+stomp),
			Vector2(side*27,21+stomp),lava,4,true)
	# Overlapping obsidian shoulders and piston fists.
	for side in [-1.0,1.0]:
		var lurch:float=sin(t*4.8+side)*8
		draw_colored_polygon(PackedVector2Array([
			Vector2(side*18,-50+heat),Vector2(side*34,-77+heat),
			Vector2(side*50,-58+heat),Vector2(side*42,-24+heat),
			Vector2(side*22,-24+heat)]),crust)
		draw_line(Vector2(side*39,-26+heat),
			Vector2(side*57,6+lurch),armor,16,true)
		draw_rect(Rect2(side*58-13,-1+lurch,27,26),crust)
		for seam in range(3):
			draw_line(Vector2(side*45+seam*side*8,13+lurch),
				Vector2(side*48+seam*side*8,20+lurch),lava,2.8,true)
	# Segmented mountain-sized shell, revealing a pulsing lava furnace.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-30,-58+heat),Vector2(-16,-78+heat),
		Vector2(0,-86+heat),Vector2(20,-74+heat),
		Vector2(34,-45+heat),Vector2(31,15),
		Vector2(-32,15)]),crust)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-23,-56+heat),Vector2(-13,-69+heat),
		Vector2(13,-64+heat),Vector2(24,-44+heat),
		Vector2(19,8),Vector2(-21,8)]),armor)
	draw_circle(Vector2(0,-26+heat*.3),23+heat*.5,lava)
	draw_circle(Vector2(0,-26+heat*.3),13+heat*.3,Color("ffd07a"))
	for crack in range(8):
		var angle:float=TAU*float(crack)/8+t*.13
		var v:Vector2=Vector2.from_angle(angle)
		draw_line(Vector2(0,-26)+v*18,Vector2(0,-26)+v*(36+sin(t+crack)*4),
			Color("ed6940"),3,true)
	# Furnace vents and visor stare from a molten rock crown.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-25,-69+heat),Vector2(-15,-96+heat),
		Vector2(0,-89+heat),Vector2(16,-98+heat),
		Vector2(27,-67+heat)]),crust)
	draw_line(Vector2(-19,-70+heat),Vector2(20,-70+heat),
		Color("ffbf66"),6,true)
	for eye in [-11.0,11.0]:
		draw_circle(Vector2(eye,-70+heat),3.5,Color("fff1ad"))
	for spark in range(10):
		var f:float=fposmod(t*.7+spark*.13,1)
		var x:float=-42+spark*9+sin(t*3+spark)*8
		draw_circle(Vector2(x,-52-f*72),3*(1-f)+1,
			Color(1,.57,.22,(1-f)*.58))

func _draw_chimera_prime_art(_tint:Color)->void:
	var t:float=_visual_clock
	var pulse:float=sin(t*4)*5
	var prime:Color=Color("463b65")
	var ether:Color=Color("cdb2fa")
	# No single animal can contain this body: four morph histories blend.
	# Leviathan tail and Phoenix wings establish a vast silhouette.
	var tail_wave:float=sin(t*5.5)*16
	draw_line(Vector2(-_facing*12,8),Vector2(-_facing*57,27+tail_wave),
		Color("397e92"),11,true)
	draw_line(Vector2(-_facing*57,27+tail_wave),
		Vector2(-_facing*81,11+tail_wave),Color("59cfc8"),7,true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-_facing*80,11+tail_wave),
		Vector2(-_facing*103,-9+tail_wave),
		Vector2(-_facing*102,34+tail_wave)]),Color("6bdad4"))
	for wing in [-1.0,1.0]:
		var flare:float=sin(t*7+wing)*14
		draw_colored_polygon(PackedVector2Array([
			Vector2(wing*22,-37+pulse),Vector2(wing*63,-67+flare),
			Vector2(wing*96,-90+flare),Vector2(wing*73,-18),
			Vector2(wing*31,-11)]),
			Color("be625e") if wing>0 else Color("7d659f"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(wing*31,-36+pulse),Vector2(wing*69,-57+flare),
			Vector2(wing*83,-72+flare),Vector2(wing*60,-23)]),
			Color("ffb878") if wing>0 else Color("92e5e8"))
	# Broad Golem forearms with Bone Colossus claw tips.
	for side in [-1.0,1.0]:
		var sweep:float=sin(t*4.5+side)*10
		draw_line(Vector2(side*30,-30+pulse),
			Vector2(side*52,12+sweep),Color("6d677a"),16,true)
		draw_circle(Vector2(side*52,12+sweep),12,
			Color("9c8da9"))
		for finger in range(4):
			draw_line(Vector2(side*52,12+sweep),
				Vector2(side*(58+finger*6),28+sweep+finger*4),
				Color("e5e6d6"),3,true)
	# Rooted body becomes a giant living multi-layered armored chest.
	for side in [-1.0,1.0]:
		draw_line(Vector2(side*15,18),Vector2(side*30,46+sin(t*4+side)*5),
			Color("66567c"),16,true)
		draw_line(Vector2(side*20,46),Vector2(side*43,47),
			Color("a3a6b9"),6,true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-34,-53+pulse),Vector2(-12,-85+pulse),
		Vector2(13,-84+pulse),Vector2(39,-52+pulse),
		Vector2(33,18),Vector2(0,34),Vector2(-34,18)]),prime)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-27,-47+pulse),Vector2(-5,-68+pulse),
		Vector2(-5,22),Vector2(-28,12)]),Color("73628c"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(7,-67+pulse),Vector2(31,-46+pulse),
		Vector2(27,12),Vector2(7,23)]),Color("56556f"))
	# Parasite tendrils ripple around the body's central heart.
	for tendril in range(8):
		var a:float=TAU*float(tendril)/8+t*.75
		var v:Vector2=Vector2.from_angle(a)
		draw_line(Vector2(0,-17)+v*20,
			Vector2(0,-17)+v*(33+sin(t*5+tendril)*4),
			Color("9fe9a0"),3,true)
	draw_circle(Vector2(0,-17),19,ether)
	draw_circle(Vector2(0,-17),11,Color("332443"))
	draw_circle(Vector2(0,-17),6+sin(t*5)*2,Color("d4ffb9"))
	# The final form carries the crown, horns and many glowing eyes.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-25,-71+pulse),Vector2(-11,-101+pulse),
		Vector2(0,-86+pulse),Vector2(14,-106+pulse),
		Vector2(27,-70+pulse)]),Color("9080b3"))
	for horn in [-1.0,1.0]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(horn*17,-90+pulse),Vector2(horn*44,-120+pulse),
			Vector2(horn*30,-80+pulse)]),Color("c8e1d7"))
	for eye in [-20.0,-7.0,7.0,20.0]:
		draw_circle(Vector2(eye,-58+pulse),4.5,
			Color("c7ffdd") if absf(eye)>10 else Color("ffddac"))
	# Reality splinters orbit its silhouette even while idle.
	for fragment in range(7):
		var angle:float=TAU*float(fragment)/7+t*.45
		var pt:Vector2=Vector2(0,-28)+Vector2.from_angle(angle)*78
		draw_colored_polygon(PackedVector2Array([
			pt+Vector2(-5,-7),pt+Vector2(6,-3),pt+Vector2(1,10)]),
			Color(.8,.7,1,.35))
# v12.2 — four supernatural bodies with different physical languages.
# Singular gravity core, orbiting fragments, jumping and attack states.
func _gravity_sprite_frame()->int:
	if _hurt_time>0:return 9
	if _attack_time>0:return 7 if _attack_time>.11 else 8
	if not is_on_floor() and absf(velocity.y)>90:return 6
	if absf(velocity.x)>35:return 2+int(floor(_visual_clock*8.0))%4
	return int(floor(_visual_clock*2.1))%2

func _draw_gravity_sprite()->void:
	var frame:int=_gravity_sprite_frame()
	var region:=Rect2(Vector2(float(frame)*GRAVITY_FRAME_SIZE.x,0),GRAVITY_FRAME_SIZE)
	draw_set_transform(Vector2.ZERO,0,Vector2(_facing,1))
	draw_texture_rect_region(GRAVITY_PIXEL_ATLAS,Rect2(-53,-77,106,110),region,Color.WHITE,false,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_gravity_beast_art(_tint:Color)->void:
	var t:float=_visual_clock
	var float_y:float=sin(t*3.4)*6
	var violet:Color=Color("7763ba")
	var bright:Color=Color("e2d7ff")
	var core:Vector2=Vector2(0,-25+float_y)
	# Rotating fragments are held in unstable orbits instead of limbs.
	for fragment in range(9):
		var angle:float=t*(.75 if fragment%2==0 else -.62)+TAU*float(fragment)/9
		var r:float=48+7*sin(t*2+fragment)
		var pos:Vector2=core+Vector2.from_angle(angle)*r
		var v:Vector2=Vector2.from_angle(angle)
		draw_colored_polygon(PackedVector2Array([
			pos-v*9+Vector2(-4,-7),pos+v*11,pos+Vector2(5,10)]),
			Color(.7,.51,1,.38+.24*sin(t*2+fragment)*sin(t*2+fragment)))
	# Two opposing, inverted leg stubs float away from the central chassis.
	for side in [-1.0,1.0]:
		var bend:float=sin(t*4+side)*8
		draw_line(Vector2(side*12,-2+float_y),
			Vector2(side*26,25+float_y+bend),violet,10,true)
		draw_circle(Vector2(side*26,25+float_y+bend),9,bright)
		var lift:float=sin(t*3.7+side)*17
		draw_line(Vector2(side*24,-32+float_y),
			Vector2(side*(49+lift),-66+float_y),violet,11,true)
		draw_circle(Vector2(side*(49+lift),-66+float_y),8,bright)
	# The silhouette expands like a floating double-ended hourglass.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-31,-51+float_y),Vector2(0,-84+float_y),
		Vector2(32,-51+float_y),Vector2(19,-8+float_y),
		Vector2(0,17+float_y),Vector2(-20,-8+float_y)]),
		Color("443b72"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-27,-51+float_y),Vector2(0,-75+float_y),
		Vector2(27,-51+float_y),Vector2(0,-40+float_y)]),violet)
	for crown in [-1.0,0.0,1.0]:
		var apex:float=-90 if crown==0 else -77
		draw_colored_polygon(PackedVector2Array([
			Vector2(crown*21-8,-56+float_y),
			Vector2(crown*21,apex+float_y),
			Vector2(crown*21+8,-56+float_y)]),bright)
	# Bright gravity well and inward-drifting rings.
	draw_circle(core,18,Color("a998f4"))
	draw_circle(core,12,Color("1f193a"))
	draw_circle(core,7+sin(t*5)*2,Color("f7f1ff"))
	for orbit in range(3):
		var phase:float=t*(1.2+orbit*.3)+float(orbit)*TAU/3
		var pt:Vector2=core+Vector2.from_angle(phase)*29
		draw_circle(pt,4.2,Color(.8,.68,1,.8))

func _draw_ink_demon_art(_tint:Color)->void:
	var t:float=_visual_clock
	var bob:float=sin(t*3.2)*4
	var ink:Color=Color("24223c")
	var shimmer:Color=Color("b9afe8")
	# Liquid strands crawl apart, drip and rejoin beneath the body.
	for trail in range(9):
		var x:float=-27+trail*7
		var drift:float=sin(t*4+trail)*10
		var tip:float=46+(trail%3)*9+sin(t*5+trail)*6
		draw_line(Vector2(x,7+bob),Vector2(x+drift*.5,tip),ink,6,true)
		draw_circle(Vector2(x+drift*.5,tip),2+trail%3,
			Color(.43,.39,.7,.8))
	for drop in range(7):
		var fraction:float=fposmod(t*.57+drop*.17,1.0)
		var x:float=-30+drop*10+sin(t+drop)*5
		draw_circle(Vector2(x,25+fraction*48),2.4+fraction,
			Color(.64,.59,.91,(1-fraction)*.64))
	# Broad fluid arms open into clawed fingers.
	for side in [-1.0,1.0]:
		var wave:float=sin(t*4.6+side)*15
		draw_line(Vector2(side*24,-29+bob),Vector2(side*44,2+wave+bob),
			Color("514a83"),11,true)
		for finger in range(4):
			draw_line(Vector2(side*44,2+wave+bob),
				Vector2(side*(48+finger*7),15+wave+finger*4+bob),
				shimmer.darkened(.35),3,true)
	# Ragged ink mantle floats as an inhuman hood.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-29,-53+bob),Vector2(-12,-74+bob),Vector2(4,-70+bob),
		Vector2(21,-81+bob),Vector2(34,-49+bob),
		Vector2(30,19+bob),Vector2(8,35+bob),Vector2(-32,20+bob)]),ink)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-22,-48+bob),Vector2(0,-65+bob),
		Vector2(21,-52+bob),Vector2(14,-22+bob),
		Vector2(-16,-22+bob)]),Color("40365f"))
	# White eyes break into script-like scratches; a writing rune spins.
	for eye in [-11.0,11.0]:
		draw_line(Vector2(eye-4,-41+bob),Vector2(eye+4,-38+bob),
			Color("f4efff"),4,true)
	for script in range(6):
		var angle:float=t*.8+TAU*script/6
		var pos:Vector2=Vector2(0,-17+bob)+Vector2.from_angle(angle)*20
		draw_line(pos,pos+Vector2(4,-6),shimmer,2,true)
		draw_line(pos+Vector2(4,-6),pos+Vector2(7,3),shimmer,1.5,true)

func _draw_chrono_phantom_art(_tint:Color)->void:
	var t:float=_visual_clock
	var bob:float=sin(t*2.8)*5
	var amber:Color=Color("ffd48a")
	var shadow:Color=Color("393345")
	# Floating broken clock shards orbit in opposing directions.
	for shard in range(8):
		var angle:float=t*(.7 if shard%2==0 else -.53)+TAU*shard/8
		var pos:Vector2=Vector2(0,-30+bob)+Vector2.from_angle(angle)*57
		draw_colored_polygon(PackedVector2Array([
			pos+Vector2(-7,-6),pos+Vector2(8,-4),pos+Vector2(2,10)]),
			Color(.98,.7,.3,.32))
	# Coattails fragment into oscillating clockwork cloth.
	for strip in range(6):
		var x:float=-24+strip*10
		var swing:float=sin(t*4.2+strip)*9
		draw_line(Vector2(x,8+bob),Vector2(x+swing,44+(strip%3)*7+bob),
			Color("80674f"),5,true)
	# Angular hood and giant ticking dial form the head and chest.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-29,-48+bob),Vector2(-4,-76+bob),Vector2(20,-66+bob),
		Vector2(32,-37+bob),Vector2(28,18+bob),
		Vector2(-25,19+bob)]),shadow)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-17,-50+bob),Vector2(0,-63+bob),
		Vector2(16,-51+bob),Vector2(0,-35+bob)]),
		Color("9e825e"))
	draw_circle(Vector2(0,-28+bob),25,Color("e6bb76"))
	draw_circle(Vector2(0,-28+bob),21,Color("3a3344"))
	draw_circle(Vector2(0,-28+bob),17,Color("6e5a4b"))
	for hour in range(12):
		var angle:float=TAU*hour/12-PI/2
		var pt:Vector2=Vector2(0,-28+bob)+Vector2.from_angle(angle)*17
		draw_circle(pt,1.8,amber)
	var needle:float=-PI*.5+t*1.9
	draw_line(Vector2(0,-28+bob),
		Vector2(0,-28+bob)+Vector2.from_angle(needle)*16,amber,3,true)
	draw_line(Vector2(0,-28+bob),
		Vector2(0,-28+bob)+Vector2.from_angle(-needle*.28)*11,
		Color("f3eac7"),2,true)
	draw_circle(Vector2(0,-28+bob),3.5,Color("fff6d9"))
	# Looping energy behind the clock face is purely decorative.
	draw_arc(Vector2(0,-28+bob),32,0,TAU,40,
		Color(.97,.68,.28,.32+.12*sin(t*6)),2.5,true)
	for hand in [-1.0,1.0]:
		var bend:float=sin(t*5+hand)*8
		draw_line(Vector2(hand*27,-30+bob),
			Vector2(hand*46,-5+bend+bob),Color("a68a66"),8,true)
		draw_circle(Vector2(hand*46,-5+bend+bob),6,amber)

func _draw_mirror_wraith_art(_tint:Color)->void:
	var t:float=_visual_clock
	var y:float=sin(t*3.6)*5
	var pale:Color=Color("d1f6ff")
	var deep:Color=Color("25435c")
	# Faded offset outlines follow the phantom and overlap as it shifts.
	for echo in range(3):
		var drift:float=sin(t*2.7+echo*1.6)*8+echo*8
		draw_colored_polygon(PackedVector2Array([
			Vector2(-26-drift,-36+y),
			Vector2(-4-drift,-73+y),Vector2(29-drift,-37+y),
			Vector2(28-drift,17+y),Vector2(-6-drift,41+y),
			Vector2(-28-drift,11+y)]),
			Color(.52,.85,1,.07+echo*.024))
	# Several glass shards remain separated from the reflective torso.
	for shard in range(8):
		var a:float=t*(.58 if shard%2==0 else -.38)+TAU*shard/8
		var pos:Vector2=Vector2(0,-20+y)+Vector2.from_angle(a)*(48+sin(t*2+shard)*6)
		draw_colored_polygon(PackedVector2Array([
			pos+Vector2(-6,-7),pos+Vector2(7,-2),pos+Vector2(-1,10)]),
			Color(.52,.84,1,.43))
	# Shattered, faceted legs and arms with opposing reflections.
	for side in [-1.0,1.0]:
		var stride:float=sin(t*5+side)*9
		draw_line(Vector2(side*13,5+y),Vector2(side*24,32+stride+y),
			Color("558ba6"),9,true)
		draw_colored_polygon(PackedVector2Array([
			Vector2(side*20,-34+y),Vector2(side*39,-12+y),
			Vector2(side*49,12+stride+y),
			Vector2(side*27,-5+y)]),Color("7aaec9"))
		draw_line(Vector2(side*48,12+stride+y),
			Vector2(side*58,22+stride+y),pale,3,true)
	# Faceted torso split down the middle by a luminous mirrored seam.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-27,-48+y),Vector2(-5,-75+y),Vector2(28,-46+y),
		Vector2(31,12+y),Vector2(0,39+y),Vector2(-31,9+y)]),deep)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-24,-42+y),Vector2(-4,-69+y),
		Vector2(-3,30+y),Vector2(-27,10+y)]),Color("6694b2"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(1,-65+y),Vector2(24,-42+y),
		Vector2(26,9+y),Vector2(1,31+y)]),Color("3c698b"))
	draw_line(Vector2(0,-65+y),Vector2(0,29+y),pale,3,true)
	for crack in range(7):
		var x:float=-19+crack*6.5
		draw_line(Vector2(x,-35+y),Vector2(-x*.6,18+y),
			Color(.72,.94,1,.44),1.5,true)
	for eye in [-11.0,11.0]:
		var flicker:float=sin(t*7+eye)*1.3
		draw_circle(Vector2(eye,-34+y+flicker),5.3,pale)
		draw_circle(Vector2(eye+_facing,-34+y+flicker),2,Color("193b56"))
# v12.1 — striking second set of transformations, all artwork-only.
# Three original parasite evolution rows; each has ten action poses.
func _parasite_sprite_frame()->int:
	if _hurt_time>0:return 9
	if _attack_time>0:return 7 if _attack_time>.11 else 8
	if not is_on_floor() and absf(velocity.y)>90:return 6
	if absf(velocity.x)>35:return 2+int(floor(_visual_clock*9.0))%4
	return int(floor(_visual_clock*2.4))%2

func _draw_parasite_sprite()->void:
	var frame:int=_parasite_sprite_frame()
	var stage:int=clampi(parasite_stage,1,PARASITE_STAGES)
	var region:=Rect2(Vector2(float(frame)*PARASITE_FRAME_SIZE.x,float(stage-1)*PARASITE_FRAME_SIZE.y),PARASITE_FRAME_SIZE)
	draw_set_transform(Vector2.ZERO,0,Vector2(_facing,1))
	draw_texture_rect_region(PARASITE_PIXEL_ATLAS,Rect2(-44,-61,88,91),region,Color.WHITE,false,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_parasite_art(_tint:Color)->void:
	var t:float=_visual_clock
	var stage:int=clampi(parasite_stage,1,3)
	var radius:float=14+stage*8+sin(t*3.4+stage)*2.2
	var flesh:Color=Color("3e7857") if stage==1 else (Color("364d45") if stage==2 else Color("362944"))
	var glow:Color=Color("9ee76f") if stage<3 else Color("ccfa65")
	var limb_count:int=4+stage*3
	# Staggered living tendrils, suckers and claw-like moving endpoints.
	for i in range(limb_count):
		var angle:float=TAU*float(i)/limb_count+sin(t*2.2+i)*.11
		var v:Vector2=Vector2.from_angle(angle)
		var length:float=23+stage*19
		var base:Vector2=v*(radius*.67)+Vector2(0,-10)
		var joint:Vector2=v*(length*.65)+Vector2(sin(t*4+i)*6,-10)
		var tip:Vector2=v*(length+sin(t*3+i)*6)+Vector2(sin(t*5+i)*6,-10)
		draw_line(base,joint,flesh.lightened(.24),5+stage,true)
		draw_line(joint,tip,glow.darkened(.25),3.3+stage*.5,true)
		draw_circle(tip,2.5+stage,glow)
		if stage>=2:
			draw_line(tip,tip+v*10,Color("e1f2a4"),2,true)
	# Ribs visibly inhale as the living torso expands.
	draw_circle(Vector2(0,-12),radius+4,glow.darkened(.42))
	draw_circle(Vector2(0,-12),radius,flesh)
	for rib in range(3+stage):
		var x:float=-radius*.7+float(rib)*radius*1.4/(2+stage)
		draw_line(Vector2(x,-28),Vector2(x+sin(t*3+rib)*3,4),
			Color("88be77"),2.4,true)
	# The creature evolves from larva to horned predator to crown beast.
	if stage>=2:
		for side in [-1.0,1.0]:
			draw_colored_polygon(PackedVector2Array([
				Vector2(side*radius*.55,-27),Vector2(side*(radius+13),-67-stage*6),
				Vector2(side*(radius+.9),-21)]),glow)
	if stage==3:
		for spike in range(5):
			var x:float=-28+spike*14
			draw_colored_polygon(PackedVector2Array([
				Vector2(x-7,-37),Vector2(x,-76-(2-abs(spike-2))*9),
				Vector2(x+7,-36)]),Color("c9ff62"))
	for eye in range(2+stage*2):
		var x:float=(float(eye)-(1+stage*2)*.5)*8
		var y:float=-15+sin(float(eye)*1.8)*6
		draw_circle(Vector2(x,y),3.5,Color("ebff9d"))
		draw_circle(Vector2(x+_facing,y),1.3,Color("1e3927"))
	if stage==3:
		draw_arc(Vector2(0,-12),radius+13,0,TAU,42,
			Color(.7,1,.39,.36+.17*sin(t*4)),3,true)

# Clockwork idle, stride, spring jump, gauntlet punch, and impact poses.
func _windup_sprite_frame()->int:
	if _hurt_time>0:return 9
	if _attack_time>0:return 7 if _attack_time>.11 else 8
	if not is_on_floor() and absf(velocity.y)>90:return 6
	if absf(velocity.x)>35:return 2+int(floor(_visual_clock*9.0))%4
	return int(floor(_visual_clock*2.0))%2

func _draw_windup_sprite()->void:
	var frame:int=_windup_sprite_frame()
	var region:=Rect2(Vector2(float(frame)*WINDUP_FRAME_SIZE.x,0),WINDUP_FRAME_SIZE)
	draw_set_transform(Vector2.ZERO,0,Vector2(_facing,1))
	draw_texture_rect_region(WINDUP_PIXEL_ATLAS,Rect2(-43,-64,86,96),region,Color.WHITE,false,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_windup_art(_tint:Color)->void:
	var t:float=_visual_clock
	var bounce:float=sin(t*12.5)*(.8+_spring_time*6)
	var brass:Color=Color("d6aa69")
	var steel:Color=Color("bfc6d2")
	var shadow:Color=Color("4e3b50")
	# Spring coils flex separately from the body.
	for side in [-1.0,1.0]:
		var leg_x:float=side*12
		for coil in range(5):
			var y:float=13+coil*3+bounce*.15
			draw_line(Vector2(leg_x-5,y),Vector2(leg_x+5,y+2),steel,2.5,true)
		draw_rect(Rect2(leg_x-10,27+bounce*.2,20,8),shadow)
		draw_line(Vector2(leg_x-12,34+bounce*.2),
			Vector2(leg_x+11,34+bounce*.2),brass,3,true)
	# Oversized articulated punch arms.
	for side in [-1.0,1.0]:
		var pump:float=sin(t*9+side)*5
		draw_circle(Vector2(side*22,-10),10,shadow)
		draw_circle(Vector2(side*22,-10),6,brass)
		draw_line(Vector2(side*25,-8),Vector2(side*42,4+pump),steel,8,true)
		draw_rect(Rect2(side*42-12,-4+pump,24,18),brass)
		for rivet in range(3):
			draw_circle(Vector2(side*42-8+rivet*8,2+pump),1.9,shadow)
	# Round brass torso and rotating clockwork core.
	draw_rect(Rect2(-20,-33+bounce,40,48),shadow)
	draw_rect(Rect2(-16,-29+bounce,32,41),brass)
	draw_circle(Vector2(0,-7+bounce),13,shadow)
	draw_circle(Vector2(0,-7+bounce),10,steel)
	for tooth in range(8):
		var angle:float=t*3.8+TAU*tooth/8
		var pt:Vector2=Vector2(0,-7+bounce)+Vector2.from_angle(angle)*8
		draw_circle(pt,2,Color("e7be83"))
	draw_circle(Vector2(0,-7+bounce),3,Color("e86363"))
	# Key coils around a stem high above a toy-like metal face.
	draw_circle(Vector2(0,-41+bounce),16,shadow)
	draw_circle(Vector2(0,-41+bounce),12,Color("edc993"))
	draw_circle(Vector2(_facing*6,-44+bounce),3.4,Color("a43b52"))
	draw_line(Vector2(0,-55+bounce),Vector2(0,-70+bounce),steel,5,true)
	var key_angle:float=t*2.7
	for side in [-1.0,1.0]:
		var v:Vector2=Vector2.from_angle(key_angle+PI*.5*side)*13
		draw_circle(Vector2(0,-72+bounce)+v,6,steel)
		draw_circle(Vector2(0,-72+bounce)+v,3,shadow)

# Wide original abyssal manta-dragon poses; keeps swimming rules untouched.
func _leviathan_sprite_frame()->int:
	if _hurt_time>0:return 9
	if _attack_time>0:return 7 if _attack_time>.11 else 8
	if not is_on_floor() and absf(velocity.y)>90:return 6
	if absf(velocity.x)>35 or (water_swimming and velocity.length()>35):
		return 2+int(floor(_visual_clock*7.0))%4
	return int(floor(_visual_clock*1.8))%2

func _draw_leviathan_sprite()->void:
	var frame:int=_leviathan_sprite_frame()
	var region:=Rect2(Vector2(float(frame)*LEVIATHAN_FRAME_SIZE.x,0),LEVIATHAN_FRAME_SIZE)
	draw_set_transform(Vector2.ZERO,0,Vector2(_facing,1))
	draw_texture_rect_region(LEVIATHAN_PIXEL_ATLAS,Rect2(-66,-64,132,96),region,Color.WHITE,false,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_leviathan_art(_tint:Color)->void:
	var t:float=_visual_clock
	var wave:float=sin(t*6.2)
	var dark:Color=Color("123949")
	var teal:Color=Color("2fc1c4")
	var shine:Color=Color("8af9e8")
	# Sweeping manta fins move like enormous underwater wings.
	for side in [-1.0,1.0]:
		var lift:float=wave*13*side
		draw_colored_polygon(PackedVector2Array([
			Vector2(side*11,-29),Vector2(side*52,-60+lift),
			Vector2(side*90,-48+lift),Vector2(side*42,4+lift*.3),
			Vector2(side*16,10)]),Color("14556b"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(side*19,-27),Vector2(side*55,-50+lift),
			Vector2(side*69,-40+lift),Vector2(side*37,-8)]),teal)
		for gill in range(4):
			draw_line(Vector2(side*11,-15+gill*7),
				Vector2(side*27,-12+gill*7),shine,2,true)
	# Eel tail snakes around behind the torso.
	var tail_tip:Vector2=Vector2(-_facing*84,20+sin(t*5.3)*19)
	draw_line(Vector2(-_facing*9,18),Vector2(-_facing*45,39+wave*10),dark,12,true)
	draw_line(Vector2(-_facing*45,39+wave*10),tail_tip,teal,8,true)
	draw_colored_polygon(PackedVector2Array([
		tail_tip,tail_tip+Vector2(-_facing*26,-20),
		tail_tip+Vector2(-_facing*25,18)]),Color("2bb1ae"))
	# Scaled fish torso with a glowing chest and cruel angler-like brow.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-23,-39),Vector2(0,-56),Vector2(24,-38),
		Vector2(22,14),Vector2(0,31),Vector2(-23,14)]),dark)
	for scale in range(7):
		var x:float=-13+(scale%4)*9
		var y:float=-22+(scale/4)*16
		draw_arc(Vector2(x,y),7,0,PI,12,Color("2d7484"),2,true)
	draw_circle(Vector2(0,-10),13,teal)
	draw_circle(Vector2(0,-10),6,shine)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-18,-43),Vector2(0,-67),Vector2(19,-44),
		Vector2(16,-27),Vector2(-16,-27)]),Color("1b6979"))
	for side in [-1.0,1.0]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(side*9,-54),Vector2(side*20,-80),
			Vector2(side*24,-50)]),shine)
		draw_circle(Vector2(side*10,-47),4.5,shine)
		draw_circle(Vector2(side*11+_facing,-47),2,Color("152d45"))
	# Several bright teeth are still visible at 1x game zoom.
	for tooth in range(5):
		var x:float=-13+tooth*7
		draw_line(Vector2(x,-30),Vector2(x+2,-24),
			Color("d6fffb"),2,true)
	for bubble in range(5):
		var v:float=fposmod(t*.55+bubble*.19,1)
		draw_circle(Vector2(-31+bubble*13+sin(t+bubble)*4,18-80*v),
			2.2,Color(.64,1,.98,(1-v)*.45))

# Authored mushroom titan breathing, roots, spore jump and slam poses.
func _spore_sprite_frame()->int:
	if _hurt_time>0:return 9
	if _attack_time>0:return 7 if _attack_time>.11 else 8
	if not is_on_floor() and absf(velocity.y)>90:return 6
	if absf(velocity.x)>35:return 2+int(floor(_visual_clock*7.0))%4
	return int(floor(_visual_clock*1.9))%2

func _draw_spore_sprite()->void:
	var frame:int=_spore_sprite_frame()
	var region:=Rect2(Vector2(float(frame)*SPORE_FRAME_SIZE.x,0),SPORE_FRAME_SIZE)
	draw_set_transform(Vector2.ZERO,0,Vector2(_facing,1))
	draw_texture_rect_region(SPORE_PIXEL_ATLAS,Rect2(-53,-75,106,109),region,Color.WHITE,false,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_spore_titan_art(_tint:Color)->void:
	var t:float=_visual_clock
	var inhale:float=sin(t*3.1)*5
	var bark:Color=Color("355e50")
	var pale:Color=Color("c3ee8c")
	var cap:Color=Color("865493")
	# Root legs branch out from beneath an enormous fungal torso.
	for side in [-1.0,1.0]:
		for root in range(3):
			var x:float=side*(10+root*7)
			draw_line(Vector2(side*15,10),Vector2(x,40+root*2),
				Color("4f8965"),4+root*.5,true)
		var sway:float=sin(t*4+side)*8
		draw_line(Vector2(side*24,-21),
			Vector2(side*38,5+sway),bark,15,true)
		draw_circle(Vector2(side*38,5+sway),11,Color("9fca6c"))
		for finger in range(3):
			draw_line(Vector2(side*38,5+sway),
				Vector2(side*(43+finger*5),14+sway+finger*3),pale,3,true)
	# Gills and breathing layers run under the mushroom cap.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-29-inhale*.3,-20),Vector2(-17,-51),
		Vector2(16,-51),Vector2(29+inhale*.3,-20),
		Vector2(25,22),Vector2(-26,22)]),bark)
	for gill in range(7):
		var x:float=-22+gill*7
		draw_line(Vector2(x,-43),Vector2(x+sin(t*2+gill)*3,-17),
			Color("97ca87"),3,true)
	for spot in range(6):
		var x:float=-19+(spot%3)*18
		var y:float=-14+(spot/3)*15
		draw_circle(Vector2(x,y),4,Color("d5f29b"))
	# A broad, breathing, ridged mushroom cap defines its silhouette.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-56,-41+inhale),Vector2(-43,-64+inhale),
		Vector2(-20,-77+inhale),Vector2(0,-84+inhale),
		Vector2(23,-76+inhale),Vector2(47,-60+inhale),
		Vector2(58,-40+inhale)]),cap)
	draw_line(Vector2(-55,-41+inhale),Vector2(57,-41+inhale),
		Color("e9baec"),6,true)
	for spot in range(8):
		var x:float=-38+(spot%4)*24
		var y:float=-53-(spot/4)*14+inhale
		draw_circle(Vector2(x,y),5+sin(t*2+spot)*.7,pale)
	for eye in [-12.0,12.0]:
		draw_circle(Vector2(eye,-29),5.6,Color("f0f9be"))
		draw_circle(Vector2(eye+_facing*1.5,-29),2,Color("21382b"))
	# Release drifting spores periodically, without adding damage.
	for spore in range(9):
		var age:float=fposmod(t*.42+spore*.16,1)
		draw_circle(Vector2(-48+spore*12+sin(t*3+spore)*5,-33-age*68),
			2.5+1.2*(1-age),Color(.78,1,.63,(1-age)*.53))

# v12.0 hero silhouettes — layered procedural sprites drawn in local space.
# These methods never affect collision geometry or gameplay state.
# v14.5: original authored pixel-art sprite frames (not procedural circles).
# The same stable 28x48 collision body remains untouched.
func _human_sprite_frame()->int:
	if _hurt_time>0:
		return 9
	if _attack_time>0:
		return 7 if _attack_time>.11 else 8
	if not is_on_floor() and absf(velocity.y)>90:
		return 6
	if absf(velocity.x)>35:
		return 2+int(floor(_visual_clock*10.0))%4
	return int(floor(_visual_clock*2.6))%2

# Visible spiked iron ball and individual chain links. The chain hangs from
# the off-hand when idle; three distinct arcs communicate combo timing.
# Normalize the visible chain arc to actual recovery, including temporal slow.
# This keeps the final strike from freezing at an incomplete angle.
func _human_swing_progress()->float:
	return clampf(1.0-_attack_time/maxf(.001,_human_swing_duration),0.0,1.0)

func _draw_human_morning_star()->void:
	var hand:=Vector2(_facing*13.0,-23.0)
	var head:=hand+Vector2(_facing*12.0,31.0)
	if _attack_time>0.0:
		var progress:float=_human_swing_progress()
		var swing_start:Array[float]=[-1.8,-1.35,-2.7]
		var swing_end:Array[float]=[.55,.05,.9]
		var eased:float=progress*progress*(3.0-2.0*progress)
		var angle:float=lerpf(swing_start[_human_last_swing],swing_end[_human_last_swing],eased)
		var distance:float=[66.0,83.0,99.0][_human_last_swing]
		head=hand+Vector2(cos(angle)*distance*_facing,sin(angle)*distance)
		# Three trailing positions show the direction of the iron ball without
		# misleading players about the damaging reach of the strike.
		for echo in range(3,0,-1):
			var earlier:float=maxf(0.0,progress-float(echo)*.085)
			var eased_echo:float=earlier*earlier*(3.0-2.0*earlier)
			var previous:float=lerpf(swing_start[_human_last_swing],swing_end[_human_last_swing],eased_echo)
			var point:Vector2=hand+Vector2(cos(previous)*distance*_facing,sin(previous)*distance)
			var alpha:float=(1.0-float(echo)*.22)*(.35+.65*sin(PI*progress))
			draw_circle(point,9.0,Color(.66,.83,1.0,alpha*.28))
			draw_arc(point,13.0,-.5,PI+.5,18,Color(.9,.95,1.0,alpha*.34),2.5,true)
	for link in range(10):
		var a:Vector2=hand.lerp(head,float(link)/10.0)
		var b:Vector2=hand.lerp(head,float(link+1)/10.0)
		draw_line(a,b,Color("3b4354"),4,true)
		draw_line(a,b,Color("d4d7cd"),1.6,true)
		draw_circle(a,1.9,Color("f1d4a0"))
	draw_circle(head,12,Color("1d2738"))
	draw_circle(head,9.5,Color("8596a2"))
	draw_circle(head+Vector2(-3,-3),3,Color("e0e7dc"))
	for spike in range(10):
		var angle:float=TAU*float(spike)/10.0+_visual_clock*.1
		var direction:Vector2=Vector2.from_angle(angle)
		var cross:Vector2=Vector2(-direction.y,direction.x)
		var a:Vector2=head+direction*8.0
		draw_colored_polygon(PackedVector2Array([
			a+cross*3.4,head+direction*18.0,a-cross*3.4
		]),Color("b9c5c9"))
	if _attack_time>0.0 and _human_last_swing==2:
		draw_arc(head,22,-.35,PI+.35,22,Color("f5d49c",.55),3,true)

func _draw_human_sprite()->void:
	# A tailored asymmetrical cloak becomes a second silhouette behind the
	# authored pixel sprite. Flutter responds to movement and dodging, while
	# keeping the collision capsule and actual sprite frames untouched.
	var motion:float=clampf(absf(velocity.x)/245.0,0.0,1.0)
	var flutter:float=sin(_visual_clock*(3.3+motion*7.4))*(2.0+motion*6.0)
	var dodge:float=clampf(_dodge_remaining/DODGE_DURATION,0.0,1.0)
	draw_set_transform(Vector2.ZERO,0,Vector2(_facing,1))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-9,-38),Vector2(-24-motion*10,-29+flutter*.2),
		Vector2(-32-motion*19-dodge*24,15+flutter),
		Vector2(-20-motion*20,31+flutter*.6),
		Vector2(-5,13),Vector2(8,-32)
	]),Color("34273c",.94))
	draw_line(Vector2(-15,-29),
		Vector2(-26-motion*18,22+flutter*.6),
		Color("b16a83",.48),3.0,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	var frame:int=_human_sprite_frame()
	var region:=Rect2(Vector2(float(frame)*HUMAN_FRAME_SIZE.x,0),HUMAN_FRAME_SIZE)
	# Facing mirrors artwork only; hitboxes, movement, VFX are unchanged.
	draw_set_transform(Vector2.ZERO,0,Vector2(_facing,1))
	draw_texture_rect_region(HUMAN_PIXEL_ATLAS,Rect2(-40,-59,80,100),
		region,Color.WHITE,false,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_human_art(tint:Color) -> void:
	var stride:float=sin(_visual_clock*11.0)*6.0 if absf(velocity.x)>24 else sin(_visual_clock*2.3)*1.3
	var sway:float=sin(_visual_clock*2.8)*1.5
	var plating:Color=Color("41586e")
	var steel:Color=Color("8ca8ba")
	# Distinct boots and jointed legs.
	for side in [-1.0,1.0]:
		var leg_step:float=stride*side
		draw_line(Vector2(side*6,6),Vector2(side*(8+leg_step*.25),21-absf(leg_step)*.25),plating,7,true)
		draw_line(Vector2(side*(8+leg_step*.25),21-absf(leg_step)*.25),
			Vector2(side*(10+leg_step*.5),28-absf(leg_step)*.35),steel,6,true)
		draw_line(Vector2(side*(10+leg_step*.5),28-absf(leg_step)*.35),
			Vector2(side*(18+leg_step*.4),28-absf(leg_step)*.35),Color("253b51"),4,true)
	# Segmented shoulder guards and determined, armored hands.
	for side in [-1.0,1.0]:
		var swing:float=-stride*side
		draw_line(Vector2(side*14,-9+sway),Vector2(side*20,2+swing*.4),plating,8,true)
		draw_circle(Vector2(side*14,-9+sway),6,steel)
		draw_line(Vector2(side*20,2+swing*.4),Vector2(side*23,13+swing),tint,6,true)
		draw_circle(Vector2(side*23,13+swing),3.8,Color("e6ded2"))
	# Asymmetric chest plate, chest light, scarf and visor.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-14,-13+sway),Vector2(0,-17+sway),Vector2(14,-13+sway),
		Vector2(11,10),Vector2(-11,10)]),Color("263c50"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12,-12+sway),Vector2(0,-14+sway),
		Vector2(0,7),Vector2(-10,8)]),steel)
	draw_circle(Vector2(0,-4),4.5,Color("66d8ff"))
	draw_arc(Vector2(0,-4),8,-PI*.35,PI*.65,13,Color("9feaff"),2,true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-10,-23+sway),Vector2(8,-24+sway),
		Vector2(11,-13+sway),Vector2(-9,-13+sway)]),Color("dabfac"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12,-26+sway),Vector2(7,-30+sway),
		Vector2(13,-23+sway),Vector2(10,-19+sway),
		Vector2(-10,-20+sway)]),Color("27374c"))
	draw_line(Vector2(-9,-20+sway),Vector2(10,-21+sway),
		Color("9deaff"),3,true)
	draw_line(Vector2(-14,-13+sway),Vector2(5,-9+sway),tint,3,true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-12,-13+sway),Vector2(-21,-12+sway),
		Vector2(-21,-5+sway),Vector2(-13,-5+sway)]),Color("c13b56"))

# Original wolf pixel frames map to the existing movement/attack states.
func _wolf_sprite_frame()->int:
	if _hurt_time>0:return 9
	if _attack_time>0:return 7 if _attack_time>.11 else 8
	if not is_on_floor() and absf(velocity.y)>90:return 6
	if absf(velocity.x)>35:return 2+int(floor(_visual_clock*13.0))%4
	return int(floor(_visual_clock*2.4))%2

func _draw_wolf_sprite()->void:
	var frame:int=_wolf_sprite_frame()
	var region:=Rect2(Vector2(float(frame)*WOLF_FRAME_SIZE.x,0),WOLF_FRAME_SIZE)
	draw_set_transform(Vector2.ZERO,0,Vector2(_facing,1))
	draw_texture_rect_region(WOLF_PIXEL_ATLAS,Rect2(-44,-62,88,85),region,Color.WHITE,false,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_wolf_art(tint:Color) -> void:
	var run:float=sin(_visual_clock*15.0)*8 if absf(velocity.x)>25 else sin(_visual_clock*2)*2
	var pant:float=sin(_visual_clock*5.1)*2.4
	var fur:Color=Color("24334f")
	var bone:Color=Color("e8ecfb")
	var ear:Color=Color("9cc9ff")
	# Digitigrade stance and sharp paws.
	for side in [-1.0,1.0]:
		var lift:float=run*side
		draw_line(Vector2(side*10,4),Vector2(side*17,16-lift*.4),fur,10,true)
		draw_line(Vector2(side*17,16-lift*.4),Vector2(side*12,27-lift*.5),tint,7,true)
		for claw in range(3):
			draw_line(Vector2(side*12,27-lift*.5),
				Vector2(side*(17+claw*4),30-lift*.5),bone,2.5,true)
	# Lashing tail, arched shoulders and long moving forearms.
	var wag:float=sin(_visual_clock*8)*13
	draw_line(Vector2(-_facing*9,8),Vector2(-_facing*31,-2+wag),fur,10,true)
	draw_line(Vector2(-_facing*31,-2+wag),Vector2(-_facing*45,-18+wag*.6),tint,7,true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-18,-8),Vector2(-14,-26-pant),
		Vector2(0,-31-pant),Vector2(17,-19),
		Vector2(20,11),Vector2(-17,15)]),fur)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-11,-21),Vector2(0,-28),Vector2(14,-17),
		Vector2(8,8),Vector2(-8,8)]),Color("536e9b"))
	for side in [-1.0,1.0]:
		var reach:float=sin(_visual_clock*10+side)*5
		draw_line(Vector2(side*16,-15),Vector2(side*26,2+reach),tint,9,true)
		draw_line(Vector2(side*26,2+reach),Vector2(side*33,19+reach),fur,8,true)
		for claw in range(3):
			draw_line(Vector2(side*33,19+reach),
				Vector2(side*(36+claw*4),29+reach),bone,2.5,true)
	# Aggressive wolf head, pointed ears, prominent fanged muzzle.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-19,-27-pant),Vector2(-21,-54-pant),
		Vector2(-8,-45-pant),Vector2(5,-52-pant),
		Vector2(19,-48-pant),Vector2(23,-30-pant),
		Vector2(12,-21-pant),Vector2(-12,-20-pant)]),tint)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-18,-49-pant),Vector2(-17,-58-pant),
		Vector2(-7,-46-pant)]),Color("e1a9c8"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(7,-47-pant),Vector2(20,-62-pant),
		Vector2(18,-44-pant)]),ear)
	draw_colored_polygon(PackedVector2Array([
		Vector2(_facing*4,-32-pant),Vector2(_facing*35,-29-pant),
		Vector2(_facing*28,-18-pant),
		Vector2(_facing*6,-22-pant)]),Color("aecff7"))
	draw_circle(Vector2(_facing*33,-29-pant),3.5,Color("192039"))
	draw_circle(Vector2(_facing*10,-36-pant),4.5,Color("ffdc81"))
	draw_circle(Vector2(_facing*11,-36-pant),2,Color("17243a"))
	for fang in range(3):
		draw_line(Vector2(_facing*(15+fang*6),-20-pant),
			Vector2(_facing*(18+fang*6),-16-pant),bone,2,true)

# Original frame-driven stone anatomy; unchanged resistance and hitbox.
func _golem_sprite_frame()->int:
	if _hurt_time>0:return 9
	if _attack_time>0:return 7 if _attack_time>.11 else 8
	if not is_on_floor() and absf(velocity.y)>90:return 6
	if absf(velocity.x)>35:return 2+int(floor(_visual_clock*7.5))%4
	return int(floor(_visual_clock*1.7))%2

func _draw_golem_sprite()->void:
	var frame:int=_golem_sprite_frame()
	var region:=Rect2(Vector2(float(frame)*GOLEM_FRAME_SIZE.x,0),GOLEM_FRAME_SIZE)
	draw_set_transform(Vector2.ZERO,0,Vector2(_facing,1))
	if _golem_head_flight_time>0:
		# Head is absent from the torso while the rolling projectile is active.
		var body_source:=Rect2(region.position+Vector2(0,43),Vector2(GOLEM_FRAME_SIZE.x,GOLEM_FRAME_SIZE.y-43))
		draw_texture_rect_region(GOLEM_PIXEL_ATLAS,Rect2(-46,-65+103*43/112.0,92,103*(112.0-43)/112.0),body_source,Color.WHITE,false,true)
	else:
		draw_texture_rect_region(GOLEM_PIXEL_ATLAS,Rect2(-46,-65,92,103),region,Color.WHITE,false,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_golem_art(tint:Color) -> void:
	var thud:float=sin(_visual_clock*3.1)*1.4
	var coal:Color=Color("433b44")
	var seam:Color=Color("674d52")
	var gold:Color=Color("ffd888")
	# Huge anchored feet and slab legs make the creature read as massive.
	for side in [-1.0,1.0]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(side*9,10),Vector2(side*25,10),
			Vector2(side*26,29),Vector2(side*6,29)]),coal)
		draw_rect(Rect2(side*18-12,19,18,9),tint.darkened(.24))
		draw_line(Vector2(side*7,28),Vector2(side*26,28),gold,2,true)
	# Boulder shoulders and separate articulated oversized fists.
	for side in [-1.0,1.0]:
		draw_colored_polygon(PackedVector2Array([
			Vector2(side*14,-25+thud),Vector2(side*31,-37+thud),
			Vector2(side*43,-22+thud),Vector2(side*33,-4+thud),
			Vector2(side*15,-8+thud)]),coal)
		draw_line(Vector2(side*33,-8+thud),Vector2(side*42,9+thud),seam,13,true)
		draw_rect(Rect2(side*42-11,4+thud,23,21),tint.darkened(.35))
		for finger in range(3):
			draw_line(Vector2(side*36+finger*side*7,19+thud),
				Vector2(side*36+finger*side*7,24+thud),gold,2,true)
	# Jagged armor plates with glowing rune fractures.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-20,-22+thud),Vector2(0,-31+thud),
		Vector2(21,-22+thud),Vector2(19,15),
		Vector2(-19,15)]),coal)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-17,-22+thud),Vector2(-2,-28+thud),
		Vector2(-7,7),Vector2(-19,12)]),tint)
	draw_line(Vector2(-8,-24+thud),Vector2(7,-13+thud),gold,3,true)
	draw_line(Vector2(7,-13+thud),Vector2(-2,3),gold,3,true)
	draw_line(Vector2(-2,3),Vector2(12,10),gold,2,true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-18,-33+thud),Vector2(-14,-47+thud),
		Vector2(0,-52+thud),Vector2(17,-43+thud),
		Vector2(18,-30+thud),Vector2(0,-25+thud)]),Color("6f6565"))
	draw_line(Vector2(-12,-38+thud),Vector2(12,-38+thud),gold,5,true)
	draw_circle(Vector2(0,-10),6,Color("fff2aa"))

# Authored wingbeat, glide, flame strike and damage poses.
func _phoenix_sprite_frame()->int:
	if _hurt_time>0:return 9
	if _attack_time>0:return 7 if _attack_time>.11 else 8
	if not is_on_floor() and absf(velocity.y)>90:return 6
	if absf(velocity.x)>35:return 2+int(floor(_visual_clock*8.0))%4
	return int(floor(_visual_clock*2.1))%2

func _draw_phoenix_sprite()->void:
	var frame:int=_phoenix_sprite_frame()
	var region:=Rect2(Vector2(float(frame)*PHOENIX_FRAME_SIZE.x,0),PHOENIX_FRAME_SIZE)
	draw_set_transform(Vector2.ZERO,0,Vector2(_facing,1))
	draw_texture_rect_region(PHOENIX_PIXEL_ATLAS,Rect2(-45,-62,90,90),region,Color.WHITE,false,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_phoenix_art(tint:Color) -> void:
	var flap:float=sin(_visual_clock*10.0)*12.0
	var rise:float=sin(_visual_clock*4)*2.5
	var ember:Color=Color("ffdc7c")
	var fire:Color=Color("d64545")
	var core:Color=Color("fff2ba")
	# Flame feathers and trailing plumage respond to flight.
	for tail in range(5):
		var x:float=-16+tail*8
		var flicker:float=sin(_visual_clock*13+tail)*9
		draw_colored_polygon(PackedVector2Array([
			Vector2(x,4),Vector2(x+5,30+flicker),
			Vector2(x+11,3)]),fire if tail%2==0 else Color("ff993e"))
	for side in [-1.0,1.0]:
		var wing_tip:float=-37-flap
		draw_colored_polygon(PackedVector2Array([
			Vector2(side*9,-15+rise),
			Vector2(side*43,-33+rise+flap*.2),
			Vector2(side*72,wing_tip+rise),
			Vector2(side*29,1+rise)]),fire)
		draw_colored_polygon(PackedVector2Array([
			Vector2(side*12,-12+rise),
			Vector2(side*34,-23+rise),
			Vector2(side*59,wing_tip+9+rise),
			Vector2(side*25,0+rise)]),Color("ffab54"))
		for feather in range(4):
			var t:float=float(feather)/4.0
			var a:Vector2=Vector2(side*(34+feather*9),-23+rise+t*(flap*.35))
			draw_line(a,a+Vector2(side*7,11),ember,2.5,true)
	# Bird-like golden chest, hooked beak and flame-crown crest.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-17,-20+rise),Vector2(0,-34+rise),
		Vector2(17,-19+rise),Vector2(13,12+rise),
		Vector2(0,19+rise),Vector2(-13,12+rise)]),Color("b94142"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(-11,-17+rise),Vector2(0,-27+rise),
		Vector2(11,-15+rise),Vector2(0,13+rise)]),ember)
	draw_circle(Vector2(0,-19+rise),7,core)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-16,-31+rise),Vector2(0,-43+rise),
		Vector2(16,-30+rise),Vector2(9,-20+rise),
		Vector2(-9,-20+rise)]),fire)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-8,-39+rise),Vector2(-2,-57+rise),
		Vector2(6,-41+rise),Vector2(10,-54+rise),
		Vector2(11,-36+rise)]),Color("ffbd4f"))
	draw_colored_polygon(PackedVector2Array([
		Vector2(_facing*7,-30+rise),Vector2(_facing*26,-26+rise),
		Vector2(_facing*8,-21+rise)]),ember)
	draw_circle(Vector2(_facing*7,-33+rise),3.5,core)
	for claw in [-1.0,1.0]:
		draw_line(Vector2(claw*7,13+rise),Vector2(claw*10,24+rise),Color("80504e"),3,true)
		draw_line(Vector2(claw*10,24+rise),Vector2(claw*19,25+rise),core,2,true)
	for spark in range(5):
		var t:float=fposmod(_visual_clock*.7+spark*.21,1.0)
		draw_circle(Vector2(-30+spark*15+sin(_visual_clock*3+spark)*8,
			22-t*80),2.2+1.5*(1-t),Color(1,.74,.31,(1-t)*.72))

# v14.1 — motion-only overlays; no change to collision, attacks, velocity,
# morph selection, timers, or super meter rules. Visual offsets are local.
func _draw_kinetic_trails(tint:Color)->void:
	var motion:float=clampf(absf(velocity.x)/maxf(SPEEDS[_form],1.0),0,1.6)
	var flying:bool=absf(velocity.y)>95.0
	if motion>.15:
		var backwards:float=-1.0 if velocity.x>=0 else 1.0
		var ribbons:int=3+int(motion*4)
		for i in range(ribbons):
			var t:float=float(i)/float(ribbons)
			var wiggle:float=sin(_visual_clock*10+float(i)*1.9)*2.7
			var x:float=backwards*(19+float(i)*13+motion*9)
			var y:float=-30+t*47+wiggle
			var length:float=11+motion*20*(1-t)
			var alpha:float=(.11+.24*motion)*(1-t*.65)
			var color:Color=Color(tint,alpha)
			match _form:
				1: color=Color(.64,.84,1,alpha)
				3: color=Color(1,.56,.27,alpha)
				4,7: color=Color(.72,1,.42,alpha)
				5,10,14: color=Color(1,.75,.39,alpha)
				6: color=Color(.38,1,.92,alpha)
				8,9,11,15: color=Color(.77,.61,1,alpha)
			draw_line(Vector2(x,y),Vector2(x+backwards*length,y+wiggle*.5),
				color,2.0+motion,true)
		if _form==1 or _form==15:
			# Ground-racing claws leave offset flashes; no extra collision hit.
			for claw in range(3):
				var x:float=backwards*(14+claw*13+motion*19)
				draw_line(Vector2(x,15-claw*9),
					Vector2(x+backwards*(10+motion*8),23-claw*9),
					Color(.79,.92,1,.28*motion),2.2,true)
	if flying:
		var rising:bool=velocity.y<0
		var direction:float=1.0 if rising else -1.0
		var speed:float=clampf(absf(velocity.y)/650.0,.12,1.0)
		for plume in range(5):
			var x:float=-23+float(plume)*12
			var y:float=25 if rising else -61
			var sway:float=sin(_visual_clock*6+plume*1.5)*5
			draw_line(Vector2(x,y),Vector2(x+sway,
				y+direction*(12+speed*29+plume%2*7)),
				Color(tint,.12+speed*.28),2.2,true)
		if _form==3 or _form==6:
			for spark in range(5):
				var x:float=-26+spark*13+sin(_visual_clock*7+spark)*3
				var y:float=(35 if rising else -73)+sin(_visual_clock*9+spark)*5
				draw_circle(Vector2(x,y),2.0+speed*1.8,
					Color(1,.68,.34,speed*.38) if _form==3 else Color(.37,1,.9,speed*.38))

func _draw_transformation_chrysalis(tint:Color)->void:
	if _morph_burst_remaining<=0.0:
		return
	var progress:float=clampf(1.0-_morph_burst_remaining/.55,0,1)
	var fading:float=1.0-progress
	# The new body emerges through multiple rotating split-shell arcs rather
	# than only an expanding ring. The shell dissolves before movement resumes.
	for shell in range(8):
		var angle:float=TAU*float(shell)/8+progress*.62
		var n:Vector2=Vector2.from_angle(angle)
		var radius:float=21+progress*61+shell%3*5
		var p:Vector2=Vector2(0,-9)+n*radius
		var tangent:Vector2=Vector2(-n.y,n.x)
		var length:float=12+fading*20
		draw_line(p-tangent*length*.5,p+tangent*length*.5,
			Color(tint,fading*.42),3+fading*2,true)
		if shell%2==0:
			draw_colored_polygon(PackedVector2Array([
				p+n*5+tangent*4,p+n*(14+fading*9),
				p+n*5-tangent*4]),Color(tint,fading*.31))
	# Staggered echo silhouettes pulse as a transformation completes.
	for echo in range(3):
		var spread:float=(1-progress)*(13+echo*13)
		var y:float=-9+sin(_visual_clock*12+echo)*3
		draw_arc(Vector2(0,y),33+spread,PI*.16,PI*.84,20,
			Color(tint,fading*(.3-echo*.07)),2.3,true)

func _draw_combat_fx(tint: Color) -> void:
	# Every morph has its own readable visual signature during attacks and supers.
	if _morph_time > 0.0:
		var wave := clampf(1.0-_morph_time/.5,0.0,1.0)*1.35
		for i in range(12):
			var angle := TAU * float(i) / 12.0 + wave * 2.0
			var start := Vector2.from_angle(angle) * (23.0 + wave * 36.0)
			var finish := start + Vector2.from_angle(angle) * (12.0 + wave * 23.0)
			draw_line(start, finish, Color(tint,clampf(_morph_time/.4,0,1)),3.0,true)
	if _attack_time > 0.0:
		match _form:
			1: # Wolf claws
				for i in range(3):
					var x := _facing * (32.0 + float(i) * 9.0)
					draw_line(Vector2(x, -26), Vector2(x + _facing * 19.0, 13), Color("b9d9ff"), 3.0, true)
			2: # Golem shock fractures
				for i in range(4):
					var x := _facing * (28.0 + float(i) * 15.0)
					draw_line(Vector2(x, 24), Vector2(x + _facing * 6.0, 9 - float(i % 2) * 9.0), Color("f2c887"), 4.0, true)
			4: # Parasite tendrils
				for i in range(4):
					var x := _facing * (30.0 + i * 14.0)
					draw_arc(Vector2(x, -4.0), 13.0, -PI/2.0, PI/2.0, 12, Color("c7ff79"), 3.0, true)
			15: # Final morph fires alternating prismatic claws.
				for i in range(8):
					var x:float=_facing*(31+float(i)*19)
					draw_line(Vector2(x,-38),Vector2(x+_facing*13,28),
						Color("c2a4f4"),5,true)
			14: # Molten hammer punches the air.
				for i in range(7):
					var x:float=_facing*(30+float(i)*20)
					draw_circle(Vector2(x,sin(_visual_clock*7+i)*18),
						8,Color("ffae65"))
			13: # Bone claws smash forward.
				for i in range(6):
					var x:float=_facing*(34+float(i)*21)
					draw_line(Vector2(x,-32),Vector2(x+_facing*12,29),
						Color("e5efdf"),5,true)
			12: # Sugar teeth burst forward with exaggerated chomps.
				for i in range(6):
					var x:float=_facing*(30+float(i)*18)
					draw_line(Vector2(x,-25),Vector2(x+_facing*11,13),
						Color("fff0ce"),4,true)
			11: # Mirror Wraith scatters reflective blade cuts.
				for i in range(5):
					var x:float=_facing*(31+float(i)*19)
					draw_line(Vector2(x,-31),Vector2(x+_facing*17,22),
						Color(.65,.95,1,.83),3,true)
			9: # Ink-written slash tears across the enemy.
				for i in range(4):
					draw_line(Vector2(_facing*(30+i*21),-30),
						Vector2(_facing*(47+i*21),20),Color("d2c3ff"),3,true)
			8: # Gravitational tear on heavy melee.
				for i in range(4):
					var pos:=Vector2(_facing*(35+float(i)*23),-7)
					draw_arc(pos,16,0,TAU,24,Color("ebceff"),3,true)
			7: # Spore Titan's thorned fungal strike.
				for i in range(5):
					var x := _facing*(25.0+float(i)*22.0)
					draw_line(Vector2(x,14),Vector2(x+_facing*12,-16.0-float(i%3)*9),
						Color("c9ff91"),5,true)
			6: # Fanged current of bioluminescent water.
				for i in range(5):
					var x := _facing*(30.0+float(i)*21.0)
					draw_arc(Vector2(x,-5.0),17.0,PI*0.7,PI*1.85,18,Color("80fff1"),4.0,true)
			5: # Whipping brass gear and spring strike.
				for i in range(5):
					var x := _facing * (26.0 + float(i) * 14.0)
					draw_circle(Vector2(x, -7.0 + sin(_visual_clock*19.0 + float(i))*9.0), 6.0, Color("f9ca71"))
			3: # Phoenix embers
				for i in range(6):
					var x := _facing * (30.0 + float(i) * 13.0)
					draw_circle(Vector2(x, -17.0 + sin(float(i) * 2.0) * 14.0), 4.0, Color("ffb457"))
	if _super_time > 0.0:
		var power := _super_time / 0.65
		match _form:
			1:
				for i in range(5):
					draw_line(Vector2(-_facing * (12.0 + i * 12.0), -30 + i * 12), Vector2(-_facing * (58.0 + i * 17.0), -30 + i * 12), Color(0.45, 0.76, 1.0, power), 4.0, true)
			2:
				for i in range(8):
					var a := TAU * float(i) / 8.0
					draw_line(Vector2.from_angle(a) * 50.0, Vector2.from_angle(a) * 155.0, Color(0.96, 0.72, 0.4, power), 6.0, true)
			4:
				for i in range(4):
					draw_arc(Vector2.ZERO, 65.0 + i * 38.0, 0.0, TAU, 48, Color(0.58, 1.0, 0.31, power * (1.0 - float(i) * 0.13)), 7.0, true)
			15:
				# Fleshshiftosis becomes a halo of all the previous powers.
				for i in range(18):
					var a:float=TAU*float(i)/18+_visual_clock
					var origin:=Vector2.from_angle(a)*(60+470*(1-power))
					draw_circle(origin,11,
						[Color(1,.69,.43,.9*power),Color(.48,.89,.85,.9*power),
						 Color(.79,.64,1,.9*power)][i%3])
			14:
				# Starfall meteor rings.
				for i in range(16):
					var a:float=TAU*float(i)/16+_visual_clock
					var origin:=Vector2.from_angle(a)*(55+410*(1-power))
					draw_circle(origin,9,Color(1,.64,.27,.8*power))
			13:
				# Grave Awakening: a radial halo of giant ribs.
				for i in range(14):
					var a:float=TAU*float(i)/14
					var start:=Vector2.from_angle(a)*(55+410*(1-power))
					var tip:=start+Vector2.from_angle(a)*33
					draw_line(start,tip,Color(.82,.94,.83,.84*power),8,true)
			12:
				# Sugar Rush candy storm: expanding jaw-shaped confetti.
				for i in range(16):
					var a:float=TAU*float(i)/16+_visual_clock*3
					var pos:=Vector2.from_angle(a)*(45+370*(1-power))
					draw_circle(pos,5+7*power,Color(1,.69,.81,.8*power))
			11:
				# Shatterstorm: twelve expanding crystalline slivers.
				for i in range(12):
					var angle:float=TAU*float(i)/12+_visual_clock*.5
					var start:=Vector2.from_angle(angle)*(55+330*(1-power))
					draw_colored_polygon(PackedVector2Array([
						start,start+Vector2.from_angle(angle+.18)*26,
						start+Vector2.from_angle(angle-.15)*35
					]),Color(.60,.94,1,.84*power))
			9:
				for i in range(9):
					var a:float=TAU*float(i)/9
					var pos:=Vector2.from_angle(a)*(60+300*(1-power))
					draw_rect(Rect2(pos,Vector2(22,7)),Color(.76,.64,1,.7*power))
			8:
				for i in range(7):
					draw_arc(Vector2(0,-8),50+float(i)*46*(1-power),0,TAU,50,
						Color(.77,.57,1,.66*power),5,true)
			7:
				# Broad erupting roots, luminous spores and expanding mycelium.
				for i in range(14):
					var angle := TAU*float(i)/14.0
					var start := Vector2.from_angle(angle)*45.0
					var finish := Vector2.from_angle(angle)*(350.0*(1.0-power)+80.0)
					draw_line(start,finish,Color(0.52,1.0,0.44,power*.78),7.0,true)
					draw_circle(finish,8.0*power+3.0,Color(0.78,1.0,0.53,power))
			6:
				for i in range(7):
					var radius := 48.0+float(i)*28.0+120.0*(1.0-power)
					draw_arc(Vector2(0,-5),radius,PI*0.12,PI*1.88,45,Color(0.37,0.98,0.94,power*(1.0-float(i)*0.09)),7,true)
			5:
				for i in range(16):
					var a := TAU * float(i) / 16.0 + _visual_clock * 5.0
					var pos := Vector2.from_angle(a) * (45.0 + 150.0 * (1.0-power))
					draw_circle(pos, 5.0 + 3.0*power, Color(0.95,0.72,0.32,power))
			3:
				for i in range(12):
					var a := TAU * float(i) / 12.0
					var pos := Vector2.from_angle(a) * (60.0 + 40.0 * (1.0 - power))
					draw_circle(pos, 8.0 * power + 2.0, Color(1.0, 0.44 + float(i % 3) * 0.1, 0.12, power))
