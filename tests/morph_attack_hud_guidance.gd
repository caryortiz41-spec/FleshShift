extends SceneTree
## Every form exposes useful basic attack instructions across the campaign.
const SCENES=["main","toybox","ocean","spore","gravity","library","clockwork","mirror","sugar","graveyard","forge","void"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for name in SCENES:
        var stage:Node2D=(load("res://"+name+".tscn") as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        var hero:CharacterBody2D=stage.player
        hero.set_physics_process(false)
        assert(hero.BASIC_ATTACK_HINTS.size()==16)
        for form in range(16):
            hero._form=form
            var hint:String=hero.basic_attack_hint()
            assert(hint.length()>12)
            assert(hint.contains("J "))
            if form>0:
                assert(hint.contains("L SUPER"))
            if form==4:
                hero.parasite_stage=3
                assert(hero.basic_attack_hint().contains("ASCENSION"))
            if form==15:
                assert(hint.contains("CLEAVE") and hint.contains("GRAVITY"))
        print("WORLD %-11s ALL 16 FORM ATTACK HINTS VALID: PASS" % name.to_upper())
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
