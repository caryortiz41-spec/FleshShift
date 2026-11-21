extends SceneTree
const SCENES=["toybox","ocean","spore","gravity"]
func _initialize()->void:call_deferred("_run")
func _run()->void:
    for scene in SCENES:
        var stage:Node2D=(load("res://%s.tscn"%scene) as PackedScene).instantiate()
        root.add_child(stage)
        current_scene=stage
        await process_frame
        stage.set_process(false)
        var panels:Array=[]
        var labels:Array=[]
        _gather(stage,panels,labels)
        var found:bool=false
        for p in panels:
            var style:StyleBox=p.get_theme_stylebox("panel")
            if style is StyleBoxFlat and style.bg_color.a>.85 and style.border_width_left==1:
                found=true
        assert(found)
        var readable:int=0
        for label in labels:
            if label.autowrap_mode==TextServer.AUTOWRAP_WORD_SMART and label.get_theme_font_size("font_size")<=12:
                readable+=1
        assert(readable>=2)
        print("CHAPTER HUD %s: COHESIVE PANEL AND WRAPPING LABELS: PASS"%scene)
        current_scene=null
        stage.queue_free()
        await process_frame
    quit(0)
func _gather(node:Node,panels:Array,labels:Array)->void:
    if node is PanelContainer:panels.append(node)
    if node is Label:labels.append(node)
    for child in node.get_children():_gather(child,panels,labels)
