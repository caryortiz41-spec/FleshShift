extends Node2D
const LIVING_FADE_WIDTH:=320.0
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
    if biome=="living":
        # The previous opaque fill began abruptly at the original painting's
        # right edge. Feather this region in over the 320px mirrored texture
        # bridge from LivingWorld instead of covering it with a hard rectangle.
        var fade_width:float=minf(LIVING_FADE_WIDTH,span)
        var step:float=8.0
        for column in range(int(ceil(fade_width/step))):
            var xx:float=float(column)*step
            var width:float=minf(step,fade_width-xx)
            var blend:float=clampf((xx+width*.5)/fade_width,0.0,1.0)
            blend=blend*blend*(3.0-2.0*blend)
            draw_rect(Rect2(xx,-205,width+0.5,740),
                Color(region_color.darkened(.88),.95*blend))
            draw_rect(Rect2(xx,535,width+0.5,180),
                Color(region_color.darkened(.65),blend))
        if span>fade_width:
            draw_rect(Rect2(fade_width,-205,span-fade_width,740),
                Color(region_color.darkened(.88),.95))
            draw_rect(Rect2(fade_width,535,span-fade_width,180),
                Color(region_color.darkened(.65)))
        draw_line(Vector2(fade_width,535),Vector2(span,535),region_color,6,true)
    else:
        draw_rect(Rect2(0,-205,span,740),Color(region_color.darkened(.88),.95))
        draw_rect(Rect2(0,535,span,180),Color(region_color.darkened(.65)))
        draw_line(Vector2(0,535),Vector2(span,535),region_color,6,true)
    for i in range(9):
        var x:float=95+float(i)*190
        var high:float=-125+float(i%3)*22
        if biome=="living":
            # Differentiate each organ from the clean industrial arches in
            # other worlds: crooked muscle columns, broken ribs, sleepy cores.
            var sway:float=sin(elapsed*.43+i*.73)*(8.0+float(i%3)*5.0)
            var shoulder:Vector2=Vector2(x+sway,-60.0+float(i%3)*30.0)
            var foot:Vector2=Vector2(x+float(i%2)*22.0,530)
            draw_line(foot,shoulder,Color("4d293e",.31),
                29.0+float(i%3)*5.0,true)
            draw_line(foot+Vector2(4,0),shoulder+Vector2(3,0),
                Color("bd657f",.14),4.0,true)
            var knot:Vector2=Vector2(x,170+float(i%4)*25)
            var beat:float=.66+.34*sin(elapsed*1.15+i*1.7)
            draw_circle(knot,37.0+float(i%3)*6.0,
                Color(.48,.17,.32,.13*beat))
            draw_arc(knot,29.0+float(i%3)*5.0,PI*.24,PI*1.77,
                32,Color(.78,.37,.52,.24*beat),3.2,true)
            draw_circle(knot,8.0+3.0*beat,Color(.98,.42,.54,.15*beat))
        else:
            draw_line(Vector2(x,-170),Vector2(x+sin(elapsed*.7+i)*10,535),Color(region_color,.14),11,true)
            draw_arc(Vector2(x,180),47,PI,TAU,24,Color(region_color,.27),4,true)
            draw_circle(Vector2(x,182),14,Color(region_color,.16))
        for j in range(3):
            var sy:float=high+float(j)*105+sin(elapsed*1.3+i+j)*13
            draw_circle(Vector2(x+float(j)*24,sy),3,
                Color(region_color,.19 if biome=="living" else .37))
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
                # A different anatomy in each cluster: tendon-rooted sacs,
                # off-axis membranes and tiny slow-beating eye-like organs.
                var sway:float=11.0*pulse
                var top:Vector2=Vector2(x+sway,402.0-14.0*pulse)
                var foot:Vector2=Vector2(x+12,531)
                draw_line(foot,top,Color("51293f",.74),18,true)
                draw_line(foot+Vector2(-4,0),top+Vector2(-5,0),
                    Color("be6a80",.35),4,true)
                var wing:float=47.0+float(i%3)*8.0
                draw_colored_polygon(PackedVector2Array([
                    top+Vector2(-wing,-6),
                    top+Vector2(-wing*.5,-40-float(i%2)*18),
                    top+Vector2(11,-23),
                    top+Vector2(wing*.85,-48),
                    top+Vector2(wing,5),
                    top+Vector2(13,21)]),
                    Color("8a4565",.32))
                draw_arc(top+Vector2(0,-10),wing*.63,PI*.10,PI*.91,30,
                    Color("d78a9c",.27),3.2,true)
                var heartbeat:float=.7+.3*sin(elapsed*2.1+i*.9)
                draw_circle(top+Vector2(2,-7),15.0+heartbeat*3.0,
                    Color(.95,.37,.52,.15*heartbeat))
                draw_circle(top+Vector2(2,-7),5.0,Color("cf718b",.52))
                for bud in range(4):
                    var pos:Vector2=top+Vector2(-wing*.6+float(bud)*wing*.41,
                        -20+sin(elapsed*.8+bud+i)*5)
                    draw_circle(pos,3.2,Color("eaa0a7",.28+.12*heartbeat))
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
                # Crowded bookcases with floating manuscript pages. The
                # airborne paper cannot be mistaken for a solid platform.
                var shelf:Rect2=Rect2(x-35,387,70,146)
                draw_rect(shelf,ink)
                draw_rect(shelf,Color(pale,.45),false,3.0)
                for row in range(4):
                    var base_y:float=405.0+row*32.0
                    draw_line(Vector2(x-31,base_y+17),
                        Vector2(x+31,base_y+17),Color(pale,.65),3.5,true)
                    for book in range(5):
                        var width:float=6.0+float((book+row)%3)*1.7
                        var bh:float=17.0+float((row+book)%3)*4.0
                        var bx:float=x-28.0+float(book)*12.0
                        draw_rect(Rect2(bx,base_y+17.0-bh,width,bh),
                            Color(region_color,.28+.10*((book+row)%3)))
                        draw_line(Vector2(bx+2,base_y+16-bh),
                            Vector2(bx+2,base_y+12-bh),Color(pale,.57),1.2,true)
                for page in range(3):
                    var drift:float=sin(elapsed*.8+i+page*2.0)*13.0
                    var py:float=337.0+float(page)*25.0+sin(elapsed*.6+page)*9.0
                    var px:float=x+47.0+float(page)*19.0+drift
                    draw_colored_polygon(PackedVector2Array([
                        Vector2(px,py),Vector2(px+12,py-5),
                        Vector2(px+14,py+8),Vector2(px+3,py+12)
                    ]),Color(pale,.26+.13*(.5+.5*pulse)))
                    draw_line(Vector2(px+4,py+4),Vector2(px+11,py+2),
                        Color(ink,.55),1.3,true)
            "sugar":
                # Candy stems, coiled ribbon and bobbing frosting droplets
                # establish a playful silhouette before the malicious sweets.
                var sway:float=8.0*pulse
                var candy_center:Vector2=Vector2(x+sway,443)
                draw_line(Vector2(x,535),candy_center,
                    Color(pale,.75),9.0,true)
                draw_circle(candy_center,47.0,ink)
                draw_arc(candy_center,44,0,TAU,48,Color(pale,.62),5,true)
                for spiral in range(4):
                    var arc_radius:float=10.0+spiral*9.0
                    var start_angle:float=elapsed*.28+spiral*.81
                    draw_arc(candy_center,arc_radius,start_angle,
                        start_angle+PI*1.45,28,Color(region_color,.6),4.0,true)
                for drop in range(4):
                    var py:float=365.0+float(drop)*26.0
                    var px:float=x+83.0+sin(elapsed*.95+drop*1.5)*12.0
                    draw_circle(Vector2(px,py),4.5+float(drop%2)*2.0,
                        Color(pale,.27+.10*absf(pulse)))
                var bow:Vector2=Vector2(x,519)
                draw_arc(bow+Vector2(-14,0),13,PI*.3,PI*1.7,16,
                    Color(region_color,.66),3,true)
                draw_arc(bow+Vector2(14,0),13,-PI*.7,PI*.7,16,
                    Color(region_color,.66),3,true)
            "graveyard":
                # Crooked memorial stones, a swinging censer, and a tiny
                # spectral candle bring the dead architecture to life.
                var crooked:float=8.0*pulse
                draw_colored_polygon(PackedVector2Array([
                    Vector2(x-34,533),Vector2(x-34+crooked,440),
                    Vector2(x-18+crooked,412),Vector2(x+18+crooked,412),
                    Vector2(x+34+crooked,440),Vector2(x+34,533)]),ink)
                draw_arc(Vector2(x+crooked,438),27,PI,TAU,28,
                    Color(pale,.48),3,true)
                draw_line(Vector2(x-17+crooked,465),
                    Vector2(x+17+crooked,465),Color(pale,.25),2,true)
                draw_line(Vector2(x+crooked,449),
                    Vector2(x+crooked,489),Color(pale,.31),4,true)
                draw_line(Vector2(x-13+crooked,462),
                    Vector2(x+13+crooked,462),Color(pale,.31),3,true)
                var flame:Vector2=Vector2(x+58,455+5.0*sin(elapsed*1.7+i))
                draw_circle(flame,12.0,Color(region_color,.13))
                draw_colored_polygon(PackedVector2Array([
                    flame+Vector2(0,-17),flame+Vector2(-8,1),
                    flame+Vector2(0,10),flame+Vector2(8,1)]),
                    Color(pale,.30+.20*absf(pulse)))
                var chain_start:Vector2=Vector2(x-65,338)
                var chain_end:Vector2=chain_start+Vector2(
                    13.0*sin(elapsed*.65+i),113)
                draw_line(chain_start,chain_end,Color(region_color,.42),2,true)
                draw_arc(chain_end,16,0,TAU,24,Color(pale,.35),4,true)
            "forge":
                # Industrial crucible with rising embers, orange slag and
                # mechanical venting instead of an anonymous triangular flame.
                var furnace:Rect2=Rect2(x-44,428,88,105)
                draw_rect(furnace,ink)
                draw_rect(furnace,Color(pale,.42),false,5,true)
                draw_rect(Rect2(x-27,458,54,65),
                    Color(.12,.06,.09,.82))
                var firelight:float=.45+.32*absf(pulse)
                draw_colored_polygon(PackedVector2Array([
                    Vector2(x-22,517),Vector2(x-10,486-10*pulse),
                    Vector2(x+1,505),Vector2(x+15,474-13*pulse),
                    Vector2(x+24,517)]),Color(region_color,firelight))
                draw_circle(Vector2(x+3,502),11,
                    Color(pale,.3+.2*absf(pulse)))
                for rivet in range(6):
                    var side:float=-1.0 if rivet%2==0 else 1.0
                    var yy:float=437.0+float(rivet/2)*40.0
                    draw_circle(Vector2(x+side*36,yy),3,Color(pale,.6))
                for ember in range(8):
                    var f:float=fposmod(elapsed*(.26+.02*(ember%3))+
                        float(ember)*.17+i*.06,1.0)
                    var ex:float=x-31+float((ember*23)%63)
                    var ey:float=445.0-f*170.0
                    draw_circle(Vector2(ex+sin(elapsed+ember)*8.0,ey),
                        1.8+float(ember%2),Color(pale,(1.0-f)*.62))
            _:
                draw_line(Vector2(x-24,535),Vector2(x,410),ink,10)
                draw_line(Vector2(x,410),Vector2(x+24,535),pale,4)
