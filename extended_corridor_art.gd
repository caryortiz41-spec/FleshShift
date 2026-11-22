extends Node2D
## Atmospheric arches and moving particles for the new long traversal segments.
var span:float=1700.0
var gap_lefts:Array=[440.0,950.0]
var gap_widths:Array=[110.0,110.0]
var region_color:Color=Color("#8192ba")
var biome:String="ruins"
var elapsed:float=0.0

func _process(delta:float)->void:
    elapsed+=delta
    queue_redraw()

func _draw()->void:
    # Layered backdrop continues beyond the original illustration.
    draw_rect(Rect2(0,-205,span,740),Color(region_color.darkened(.88),.95))
    draw_rect(Rect2(0,535,span,180),Color(region_color.darkened(.65)))
    draw_line(Vector2(0,535),Vector2(span,535),region_color,6,true)
    for i in range(9):
        var x:float=95+float(i)*190
        var high:float=-125+float(i%3)*22
        draw_line(Vector2(x,-170),Vector2(x+sin(elapsed*.7+i)*10,535),Color(region_color,.14),11,true)
        draw_arc(Vector2(x,180),47,PI,TAU,24,Color(region_color,.27),4,true)
        draw_circle(Vector2(x,182),14,Color(region_color,.16))
        for j in range(3):
            var sy:float=high+float(j)*105+sin(elapsed*1.3+i+j)*13
            draw_circle(Vector2(x+float(j)*24,sy),3,Color(region_color,.37))
    # Biome-specific landmarks vary the rhythm of each 1,700-unit section.
    # These never create hidden collision or block the jump routes.
    _draw_biome_landmarks()
    # Pit geometry is configured by each chapter, and must stay a precise
    # visual match for the collision floor. Rim light communicates where the
    # jump starts without introducing damage or invisible ledges.
    for i in range(gap_lefts.size()):
        _draw_pit(gap_lefts[i],gap_widths[i],i)

func _draw_pit(left:float,width:float,index:int)->void:
    var right:float=left+width
    var pulse:float=.5+.5*sin(elapsed*2.15+float(index)*1.3)
    var rim:Color=region_color.lightened(.32)
    var deep:Color=region_color.darkened(.84)
    # Faint depth bands are entirely within the open hole; they never paint
    # fake floor at y=535 or hide a gap under the player's feet.
    draw_rect(Rect2(left,531,width,255),Color("#101222"))
    for band in range(6):
        var depth_y:float=544.0+float(band)*38.0
        var band_alpha:float=.16*(1.0-float(band)/6.0)
        draw_rect(Rect2(left+3.0,depth_y,width-6.0,13.0),
            Color(deep,band_alpha))
        var offset:float=sin(elapsed*.9+float(band)*1.4+index)*6.0
        draw_line(Vector2(left+8,depth_y+9),
            Vector2(right-8,depth_y+offset+14),
            Color(region_color,.12*(1.0-float(band)/6.0)),1.5,true)
    # Solid ground is still unbroken up to the exact left/right boundaries.
    draw_line(Vector2(left-44,535),Vector2(left,535),
        Color(rim,.5+.25*pulse),5,true)
    draw_line(Vector2(right,535),Vector2(right+44,535),
        Color(rim,.5+.25*pulse),5,true)
    for edge in [left,right]:
        var side:float=-1.0 if edge==left else 1.0
        draw_line(Vector2(edge,529),Vector2(edge,598),
            Color(rim,.72+.26*pulse),5.0,true)
        draw_line(Vector2(edge+side*6,535),Vector2(edge+side*6,572),
            Color(region_color,.25+.25*pulse),2.5,true)
        for mark in range(3):
            var length:float=13.0+float(mark)*7.0
            var y:float=544.0+float(mark)*16.0
            draw_line(Vector2(edge+side*3.0,y),
                Vector2(edge+side*(length+3.0),y+4.0),
                Color(rim,.50-.12*mark+.16*pulse),2.0,true)
    # A muted descending glimmer suggests depth rather than an invisible
    # bridge. It never covers the safety-critical open top of the pit.
    for mote in range(7):
        var phase:float=fposmod(elapsed*.35+float(mote)*.19+index*.37,1.0)
        var pos:Vector2=Vector2(
            left+9.0+fposmod(float(mote)*37.0,width-18.0),
            570.0+phase*175.0)
        draw_circle(pos,1.5+float(mote%2),
            Color(rim,(1.0-phase)*(.17+.13*pulse)))

func _draw_biome_landmarks()->void:
    var ink:Color=region_color.darkened(.48)
    var pale:Color=region_color.lightened(.37)
    for i in range(7):
        var x:float=140.0+float(i)*225.0
        var pulse:float=sin(elapsed*1.5+float(i)*1.3)
        match biome:
            "living":
                # Arterial vegetation bends in rhythm with the beating world.
                var stalk_top:Vector2=Vector2(x,410.0-18.0*pulse)
                draw_line(Vector2(x+12,535),stalk_top,ink,13,true)
                draw_arc(stalk_top,37.0,PI,TAU,24,pale,6,true)
                for bud in range(4):
                    draw_circle(stalk_top+Vector2(-24+bud*16,-7+sin(elapsed+bud)*4),4,region_color)
            "spore":
                # Oversized mushroom caps with gills and a drifting spore veil.
                # Growths sway, but never create platforms or collision shapes.
                var sway:float=11.0*pulse
                var stem:Vector2=Vector2(x+sway,419.0)
                draw_line(Vector2(x+13.0,535.0),stem,ink,21.0,true)
                draw_line(Vector2(x+5.0,528.0),stem,Color(pale,.45),5.0,true)
                var cap:PackedVector2Array=PackedVector2Array([
                    stem+Vector2(-74,-4),stem+Vector2(-48,-33),
                    stem+Vector2(-8,-57),stem+Vector2(39,-44),
                    stem+Vector2(73,-7),stem+Vector2(32,8),
                    stem+Vector2(-40,8)])
                draw_colored_polygon(cap,ink)
                draw_arc(stem+Vector2(0,-4),72.0,PI,TAU,40,
                    Color(pale,.72),6.0,true)
                for gill in range(5):
                    var spread:float=(float(gill)-2.0)*22.0
                    draw_line(stem+Vector2(spread,-1),
                        stem+Vector2(spread*.68,18),
                        Color(region_color,.47),2.5,true)
                for mote in range(9):
                    var cycle:float=fposmod(elapsed*(.18+.018*(mote%3))
                        +float(mote)*.143+i*.16,1.0)
                    var spot:Vector2=stem+Vector2(
                        sin(float(mote)*2.35+elapsed*.31)*88.0,
                        -cycle*165.0+12.0)
                    draw_circle(spot,1.6+float(mote%3)*.6,
                        Color(pale,(1.0-cycle)*.43))
            "toybox":
                # Whimsical hanging wooden dolls and striped wind-up springs.
                var bounce:float=sin(elapsed*1.9+i*.63)*9.0
                var doll_center:Vector2=Vector2(x,453.0+bounce)
                draw_line(Vector2(x,-170),doll_center+Vector2(0,-60),
                    Color(pale,.31),2.0,true)
                draw_circle(doll_center+Vector2(0,-28),26.0,ink)
                draw_arc(doll_center+Vector2(0,-28),19.0,PI*.15,PI*.85,
                    19,Color(pale,.62),3.0,true)
                draw_circle(doll_center+Vector2(-9,-33),2.7,pale)
                draw_circle(doll_center+Vector2(9,-33),2.7,pale)
                draw_rect(Rect2(doll_center+Vector2(-23,1),Vector2(46,43)),ink)
                for stripe in range(4):
                    var yy:float=doll_center.y+8.0+stripe*9.0
                    draw_line(Vector2(x-20,yy),Vector2(x+20,yy),
                        Color(pale,.28+.11*(stripe%2)),2.0,true)
                for side in [-1.0,1.0]:
                    draw_line(doll_center+Vector2(side*22,9),
                        doll_center+Vector2(side*44,30+bounce*.25),
                        Color(region_color,.54),6.0,true)
                    draw_line(doll_center+Vector2(side*12,43),
                        doll_center+Vector2(side*22,73),
                        Color(region_color,.54),6.0,true)
            "clockwork":
                # Massive precision gears with moving hands and pendulum
                # weights, deliberately unlike the hanging toy dolls.
                var center:Vector2=Vector2(x,449)
                draw_circle(center,43,ink)
                draw_arc(center,36,0,TAU,42,
                    Color(pale,.48),5.0,true)
                for tooth in range(12):
                    var angle:float=TAU*float(tooth)/12.0+elapsed*.21
                    var outer:Vector2=Vector2.from_angle(angle)
                    draw_line(center+outer*37.0,center+outer*48.0,
                        Color(region_color,.72),7.0,true)
                var hand:Vector2=Vector2.from_angle(-PI*.5+elapsed*.27)
                draw_line(center,center+hand*28.0,pale,5.0,true)
                draw_line(center,center-hand.rotated(.55)*17.0,
                    Color(region_color,.85),3.0,true)
                draw_circle(center,8,region_color)
                var pendulum_angle:float=.32*sin(elapsed*1.3+i*.52)
                var anchor:Vector2=Vector2(x,-118)
                var weight:Vector2=anchor+Vector2(
                    93.0*sin(pendulum_angle),93.0*cos(pendulum_angle))
                draw_line(anchor,weight,Color(pale,.34),3.0,true)
                draw_circle(weight,13.0,Color(region_color,.54))
            "gravity":
                # Heavy stone masses hang in a local gravity well. Orbiting
                # chips travel in the opposite direction to the suspended slab.
                var rise:float=13.0*pulse
                var center:Vector2=Vector2(x,454+rise)
                draw_colored_polygon(PackedVector2Array([
                    center+Vector2(-48,-18),center+Vector2(8,-48),
                    center+Vector2(49,-12),center+Vector2(30,32),
                    center+Vector2(-26,44)]),ink)
                draw_line(center+Vector2(-27,-13),center+Vector2(6,-37),
                    pale,3,true)
                draw_line(center+Vector2(5,-37),center+Vector2(28,-9),
                    region_color,2.5,true)
                draw_arc(center,71,PI*.15,PI*1.85,42,
                    Color(region_color,.25+.11*pulse),2.5,true)
                for rock in range(3):
                    var angle:float=TAU*float(rock)/3.0-elapsed*.23+i*.4
                    var fragment:Vector2=center+Vector2.from_angle(angle)*73
                    draw_colored_polygon(PackedVector2Array([
                        fragment+Vector2(-8,-5),fragment+Vector2(6,-9),
                        fragment+Vector2(9,4),fragment+Vector2(-5,7)]),pale.darkened(.26))
            "mirror":
                # Narrow fractured glass spires create razor-edged reflections,
                # with a second offset reflection that changes as the shards sway.
                var tilt:float=9.0*pulse
                var top:Vector2=Vector2(x+tilt,374)
                var bottom:Vector2=Vector2(x-tilt*.6,529)
                draw_colored_polygon(PackedVector2Array([
                    top,bottom+Vector2(28,0),bottom+Vector2(-23,0)
                ]),ink)
                draw_colored_polygon(PackedVector2Array([
                    top,top+Vector2(11,40),bottom+Vector2(28,0)
                ]),Color(pale,.48))
                draw_line(top,bottom+Vector2(-23,0),
                    Color(region_color,.65),3.0,true)
                for copy in range(3):
                    var drift:float=sin(elapsed*.48+copy+i)*9.0
                    var reflection:Vector2=Vector2(x+65+copy*12+drift,427+copy*26)
                    draw_line(reflection,reflection+Vector2(15,-40),
                        Color(pale,.17+.1*(2-copy)),2.0,true)
            "void":
                # Deliberately irregular gaps in a fading silhouette; the
                # central absence is darker than the distant region backdrop.
                var fade:float=.58+.26*pulse
                var hollow:Vector2=Vector2(x,450+14.0*pulse)
                draw_circle(hollow,59,Color(.02,.015,.05,.61*fade))
                draw_arc(hollow,48,PI*.23,PI*1.57,38,
                    Color(region_color,.32*fade),4.0,true)
                draw_arc(hollow,65,PI*1.05,PI*1.93,34,
                    Color(pale,.21*fade),3.0,true)
                for shard in range(5):
                    var angle:float=float(shard)*TAU/5.0+elapsed*.12
                    var point:Vector2=hollow+Vector2.from_angle(angle)*83.0
                    var ray:Vector2=Vector2.from_angle(angle+.37)
                    draw_line(point,point+ray*(17+float(shard%3)*8.0),
                        Color(region_color,.38*fade),3.0,true)
            "library":
                draw_rect(Rect2(x-27,407,54,124),ink)
                for book in range(5):
                    var by:float=416+book*22
                    draw_line(Vector2(x-23,by),Vector2(x+24,by),pale,3)
                    draw_rect(Rect2(x-17+book%2*10,by-15,7,13),region_color)
            "sugar":
                draw_circle(Vector2(x,468),34,ink)
                draw_arc(Vector2(x,468),34,PI,TAU,24,pale,8)
                draw_line(Vector2(x,500),Vector2(x,536),pale,7)
                for candy in range(4):
                    var angle:float=TAU*float(candy)/4.0+elapsed*.22
                    draw_circle(Vector2(x,465)+Vector2.from_angle(angle)*19,5,region_color)
            "graveyard":
                draw_rect(Rect2(x-15,462,30,70),ink)
                draw_line(Vector2(x-5,466),Vector2(x-5,430),pale,7)
                draw_line(Vector2(x-22,450),Vector2(x+12,450),pale,5)
                draw_arc(Vector2(x,536),32,PI,TAU,20,ink,5)
            "forge":
                draw_colored_polygon(PackedVector2Array([
                    Vector2(x-27,532),Vector2(x-15,455+pulse*12),
                    Vector2(x+6,487),Vector2(x+19,438-pulse*12),
                    Vector2(x+29,532)]),region_color)
                draw_circle(Vector2(x+6,472+pulse*8),8,pale)
            _:
                draw_line(Vector2(x-24,535),Vector2(x,410),ink,10)
                draw_line(Vector2(x,410),Vector2(x+24,535),pale,4)
