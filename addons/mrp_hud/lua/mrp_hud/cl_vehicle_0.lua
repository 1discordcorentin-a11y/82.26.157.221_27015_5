-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_vehicle.lua




































































 
MRP_HUD.Mark = MRP_HUD.Mark or function() end
MRP_HUD.Since = MRP_HUD.Since or function() return 99 end
MRP_HUD.PushAt = MRP_HUD.PushAt or function() return false end
MRP_HUD.PopAt = MRP_HUD.PopAt or function() end
MRP_HUD.Bounce = MRP_HUD.Bounce or function() return 0 end

local Draw = MRP.Draw
local fade = MRP.Fade

 
local VehicleRect = { y = 0, frame = -1 }
MRP_HUD.VehicleRect = VehicleRect

 
 
for key, old in pairs( {
	dash_engine    = "tuning_camshaft.png",
	dash_body      = "tuning_armor.png",
	dash_tyre      = "tuning_tyres.png",
	dash_fire      = "warning_triangle.png",
	dash_water     = "warning_triangle.png",
	dash_fuel      = "gauge_dial.png",
	dash_battery   = "gauge_dial.png",
	dash_handbrake = "warning_triangle.png",
	dash_lowbeam   = "ic26_sun.png",
	dash_highbeam  = "ic26_sun.png",
} ) do
	MRP.IconImage( key, MRP.IconFile( key, old ) )
end

 
 
 

local M = {
	MarginY  = 12,
	Speedo   = 108,              
	Tacho    = 92,               
	Fuel     = 70,               
	Drop     = 0.85,             
	Bezel    = 0.8,              
	Tick     = 6,                
	Inset    = 3,                
	Hub      = 5,                
	Telltale = 15,               
	Seat     = 12,               
	MaxSeatIcons = 8,            
	Gap      = MRP.Space.XS,
	FuelH    = 4,
	Dot      = 5,                
	KeyGap   = MRP.Space.SM,     
	Edge     = 0.8,              
	Gear     = 0.27,             
}

 
 
local FACE = 0.8

 
 
 
local SWEEP_FROM, SWEEP = 150, 240

 
local FUEL_FROM, FUEL_SWEEP = 210, 120

local TO_KMH = 3600 * 0.0000254 * 0.75

local NW_VMAX = "MRPHud.Vmax"

local GEARS = { [-1] = "R", [0] = "N" }

local state = { intro = 0, speed = 0, lastPos = nil, lastTime = 0, peak = 0, springs = {} }












local DIAL_ORDER = { speed = 0, rpm = 1, fuel = 2 }

local function needle(key, target)
	local sp = state.springs[key]

	if not sp then
		sp = { v = target, vel = 0 }
		state.springs[key] = sp
	end

	local dt = math.min(FrameTime(), 0.05)

	sp.vel = sp.vel + ((target - sp.v) * 170 - sp.vel * 17) * dt
	sp.v = sp.v + sp.vel * dt

	return math.Clamp(sp.v, 0, 1.03)
end

 
 
local PROF

local function mark( name )
	if not PROF then return end

	local now = SysTime()

	PROF[name] = ( PROF[name] or 0 ) + ( now - PROF.t )
	PROF.t = now
end

 
 
 

 
local function currentVehicle()
	local veh = Glide and Glide.currentVehicle
	if IsValid( veh ) and veh.IsGlideVehicle then return veh end
end








local SHOW_KEYS = { "vehicle_dash", "vehicle_telltales" }
local showCache = {}
local NONE = {}

hook.Add( "MRP.SettingChanged", "MRP_HUD.VehicleShows", function( addon )
	if addon == "mrp_hud" then showCache = {} end
end )

local function hidden( veh )
	if not ( MRP.Settings and MRP.Settings.Get ) then return NONE end

	local class = string.lower( veh:GetClass() )
	local out = showCache[class]
	if out then return out end

	out = {}

	for _, key in ipairs( SHOW_KEYS ) do
		local rows = MRP.Settings.Get( "mrp_hud", key )

		if istable( rows ) then
			for _, row in ipairs( rows ) do
				if istable( row ) and row.key == class then
					for k, v in pairs( row ) do
						if k ~= "key" and v == false then out[k] = true end
					end

					break
				end
			end
		end
	end

	showCache[class] = out

	return out
end

MRP_HUD.VehicleHidden = hidden

 
local NW_NOFUEL = "MRPHud.NoFuel"

 
local function measureSpeed( veh )
	local now = RealTime()
	local pos = veh:GetPos()

	local dt = now - ( state.lastTime or now )
	state.lastTime = now

	if state.lastPos and dt > 0 then
		local raw = state.lastPos:Distance( pos ) / dt
		 
		state.speed = MRP.Approach( state.speed, raw, MRP.Speed.Base )
	end

	state.lastPos = pos

	return state.speed
end

 
local function glideKey( group, action )
	local binds = Glide and Glide.Config and Glide.Config.binds
	local code = binds and binds[group] and binds[group][action]

	return isnumber( code ) and code or 0
end

local function keyName( code )
	if not code or code <= 0 then return nil end

	return MRP.Keys and MRP.Keys.Name and MRP.Keys.Name( code ) or input.GetKeyName( code )
end

 
local function held( code )
	if code <= 0 then return false end
	if gui.IsGameUIVisible() or vgui.GetKeyboardFocus() or vgui.CursorVisible() then return false end

	local ply = LocalPlayer()
	if IsValid( ply ) and ply.IsTyping and ply:IsTyping() then return false end

	return input.IsButtonDown( code )
end

 
local function pulse()
	return 0.65 + 0.35 * math.abs( math.sin( RealTime() * 3 ) )
end



















local function telltales( veh, fuel, hide )
	local C = MRP.Color
	local out = {}

	local function add( icon, col, alert )
		out[#out + 1] = { icon = icon, col = col, alert = alert }
	end

	 
	if not hide.engine then
		local e = veh.GetEngineHealth and veh:GetEngineHealth() or 1
		add( "dash_engine", e < 0.25 and C.Danger or ( e < 0.6 and C.Warning or nil ) )
	end

	if not hide.body then
		local c = 1
		if veh.GetChassisHealth and ( veh.MaxChassisHealth or 0 ) > 0 then
			c = veh:GetChassisHealth() / veh.MaxChassisHealth
		end
		add( "dash_body", c < 0.18 and C.Danger or ( c < 0.5 and C.Warning or nil ) )
	end

	if not hide.tyre then
		local blown = false
		for _, w in ipairs( veh:GetChildren() ) do
			if w.IsBlown and w:IsBlown() then blown = true break end
		end
		add( "dash_tyre", blown and C.Danger or nil )
	end

	if not hide.fire then
		local fire = veh.GetIsEngineOnFire and veh:GetIsEngineOnFire()
		add( "dash_fire", fire and C.Danger or nil, fire )
	end

	if not hide.water then
		local water = veh.GetWaterState and veh:GetWaterState() or 0
		add( "dash_water", water >= 2 and C.Danger or nil )
	end

	if fuel then
		add( fuel.electric and "dash_battery" or "dash_fuel",
			fuel.fraction <= 0.05 and C.Danger or ( fuel.fraction <= 0.2 and C.Warning or nil ),
			fuel.fraction <= 0.05 )
	end

	local belt = MRP_Glide and MRP_Glide.Belt

	if not hide.belt and belt and belt.Applies and belt.Applies( veh ) then
		local warn = belt.Warning and belt.Warning( veh )
		add( "vehicle_seatbelt", not belt.IsFastened() and C.Danger or nil, warn and warn.danger )
	end

	if not hide.handbrake and veh.GetGear then
		add( "dash_handbrake", held( glideKey( "land_controls", "handbrake" ) ) and C.Danger or nil )
	end

	if not hide.beam then
		local beam = veh.GetHeadlightState and veh:GetHeadlightState() or 0
		add( beam == 2 and "dash_highbeam" or "dash_lowbeam",
			beam == 2 and C.Info or ( beam == 1 and C.Success or nil ) )
	end

	return out
end







local function keys( veh, gear )
	local out = {}
	local C = MRP.Color

	local belt = MRP_Glide and MRP_Glide.Belt

	if belt and belt.Applies and belt.Applies( veh ) then
		local warn = belt.Warning and belt.Warning( veh )

		out[#out + 1] = {
			label = "ceinture", key = MRP.Keys and MRP.Keys.Get and MRP.Keys.Get( "glide_belt" ) or 0,
			on = belt.IsFastened(), col = C.Success, alert = warn and warn.danger,
		}
	end

	if veh.GetGear then
		local hb = glideKey( "land_controls", "handbrake" )

		out[#out + 1] = { label = "frein à main", key = hb, on = held( hb ), col = C.Warning }

		 
		 
		if Glide.Config and Glide.Config.manualGearShifting then
			out[#out + 1] = {
				label = "point mort", key = glideKey( "land_controls", "shift_neutral" ),
				on = gear == 0, col = C.Info,
			}
		end
	end

	local shown = {}

	for _, k in ipairs( out ) do
		k.name = keyName( k.key )
		if k.name then shown[#shown + 1] = k end
	end

	return shown
end

 
 
 
 
 
 
 

local function floatText( str, font, x, y, col, ax, ay )
	return Draw.TextShadow( str, font, x, y, col, ax, ay, MRP.SH( 1 ) )
end

local function floatIcon( name, x, y, size, col )
	local off = MRP.SH( 1 )

	MRP.Icon( name, x + off, y + off, size, MRP.Alpha( MRP.Color.Black, col.a * 0.62 ) )

	return MRP.Icon( name, x, y, size, col )
end

 
 
local function paper( a ) return fade( MRP.Brand.Paper, a * 0.85 ) end

local function inkOn( col )
	return ( 0.299 * col.r + 0.587 * col.g + 0.114 * col.b ) > 140 and MRP.Brand.Ink or MRP.Brand.Paper
end

local function stickerCircle( cx, cy, r, fill, alpha )
	local b = MRP.SH( M.Edge )

	Draw.Circle( cx, cy, r, fade( fill, alpha ) )
	Draw.Arc( cx, cy, r + b, b, 0, 360, paper( alpha ) )
end

local function stickerPill( x, y, w, h, fill, alpha )
	local b = MRP.SH( M.Edge ) * 0.75

	Draw.RoundedBox( x, y, w, h, h / 2, fade( fill, alpha ) )
	Draw.Outline( x - b, y - b, w + b * 2, h + b * 2, h / 2 + b, b, paper( alpha ) )
end

 
local evKeys = {}

local function evKey( prefix, name )
	local t = evKeys[prefix]
	if not t then t = {} evKeys[prefix] = t end

	local k = t[name]
	if not k then k = prefix .. name t[name] = k end

	return k
end

state.lit = state.lit or {}

 
 
 

local rad, cos, sin = math.rad, math.cos, math.sin

 
local function majorStep( max, steps, most )
	for _, s in ipairs( steps ) do
		if max / s <= most then return s end
	end

	return steps[#steps]
end

 
local function paintFace( cx, cy, r, alpha )
	local C = MRP.Color

	Draw.Circle( cx, cy, r, fade( C.OverlayBg, alpha * FACE ) )
	Draw.Arc( cx, cy, r, MRP.SH( M.Bezel ), 0, 360, paper( alpha ) )
end

 
local function paintNeedle( cx, cy, ang, len, alpha )
	local C = MRP.Color
	local a = rad( ang )
	local ca, sa = cos( a ), sin( a )
	local tail = MRP.SH( M.Hub ) * 1.6

	Draw.Stroke( cx - ca * tail, cy - sa * tail, cx + ca * len, cy + sa * len,
		MRP.SH( 2 ), fade( C.Accent, alpha ), true )

	Draw.Circle( cx, cy, MRP.SH( M.Hub ), fade( C.OverlayInk, alpha ) )
	Draw.Arc( cx, cy, MRP.SH( M.Hub ), MRP.SH( 1.5 ), 0, 360, fade( C.Accent, alpha ) )
end

local function angleAt( d, f ) return d.from + d.sweep * math.Clamp( f, 0, 1 ) end

local function inRed( d, f )
	local red = d.red

	return red and f >= red[1] - 0.001 and f <= red[2] + 0.001
end

 
 
 
 
local function paintStatic( cx, cy, r, d, alpha )
	local C    = MRP.Color
	local edge = r - MRP.SH( M.Bezel ) - MRP.SH( M.Inset )
	local red  = d.red

	paintFace( cx, cy, r, alpha )

	 
	if red then
		Draw.Arc( cx, cy, edge, MRP.SH( 2.5 ), angleAt( d, red[1] ), angleAt( d, red[2] ), fade( C.Danger, alpha * 0.85 ) )
	end

	 
	local count = math.floor( d.max / d.step + 0.5 )
	local labelR = edge - MRP.SH( M.Tick ) - MRP.SH( 7 )

	 
	 
	local every = 1

	if d.label then
		local spacing = labelR * rad( d.sweep / math.max( count, 1 ) )
		local widest = MRP.TextWidth( d.label( d.max ), MRP.Font.HudMicro )
		every = math.max( 1, math.ceil( widest * 1.8 / math.max( spacing, 1 ) ) )
	end

	for i = 0, count * 2 do
		local v = d.step * i / 2
		if v > d.max + 0.01 then break end

		local major = i % 2 == 0
		local f = v / d.max
		local a = rad( angleAt( d, f ) )
		local ca, sa = cos( a ), sin( a )
		local len = MRP.SH( major and M.Tick or M.Tick * 0.5 )
		local hot = inRed( d, f )

		Draw.Stroke( cx + ca * edge, cy + sa * edge,
			cx + ca * ( edge - len ), cy + sa * ( edge - len ), MRP.SH( major and 1.5 or 1 ),
			fade( hot and C.Danger or ( major and C.OverlayText or C.OverlayMuted ), alpha ) )

		local text = major and ( i / 2 ) % every == 0 and d.label and d.label( v )

		if text then
			Draw.Text( text, MRP.Font.HudMicro, cx + ca * labelR, cy + sa * labelR,
				fade( hot and C.Danger or C.OverlaySoft, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
	end
end




































local DIAL_CACHE = CreateClientConVar( "mrp_hud_dial_cache", "1", true, false,
	"Compteur : fond des cadrans en texture (1 : au maillage, 2 : par surface, 0 : redessiné à chaque image).", 0, 2 )

local DIAL_REDRAW = 2
local DIAL_PAD = 4           

MRP_HUD.DialCache = MRP_HUD.DialCache or {}

local dials = MRP_HUD.DialCache    

local function sameDial( e, size, d )
	local a, b = e.d, d
	local ra, rb = a.red, b.red

	return e.size == size and a.max == b.max and a.step == b.step and a.from == b.from and a.sweep == b.sweep
		and ( ra ~= nil ) == ( rb ~= nil )
		and ( not ra or ( math.abs( ra[1] - rb[1] ) < 0.001 and math.abs( ra[2] - rb[2] ) < 0.001 ) )
end

local function buildDial( e )
	e.dirty = nil
	e.next = RealTime() + DIAL_REDRAW

	local size = e.size
	local name = ( "mrp_hud_dial_%s_%d" ):format( e.key, size )

	if e.name ~= name then
		e.name = name
		e.ready = nil
		 
		e.rt = GetRenderTargetEx( name, size, size, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 8 + 256 + 512, 0,
			IMAGE_FORMAT_RGBA8888 )
		e.mat = CreateMaterial( name, "UnlitGeneric", {
			["$basetexture"] = e.rt:GetName(),
			["$translucent"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
			["$gammacolorread"] = 1, ["$linearwrite"] = 1,
		} )
	end

	if not ( e.rt and e.mat ) then return end

	render.PushRenderTarget( e.rt )

	local ok, err = pcall( function()
		render.OverrideAlphaWriteEnable( true, true )
		render.Clear( 0, 0, 0, 0 )

		cam.Start2D()
			render.OverrideBlend( true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD,
				BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD )
			paintStatic( size / 2, size / 2, e.r, e.d, 1 )
		cam.End2D()
	end )

	render.OverrideBlend( false )
	render.OverrideAlphaWriteEnable( false )
	render.PopRenderTarget()

	if ok then
		e.ready = true
	else
		 
		e.broken = true
		ErrorNoHalt( "[mrp_hud] cache des cadrans : " .. tostring( err ) .. "\n" )
	end
end

hook.Add( "PreRender", "MRP_HUD.DialCache", function()
	if not DIAL_CACHE:GetBool() then return end

	local now = RealTime()

	for _, e in pairs( dials ) do
		 
		if not e.broken and now - ( e.seen or 0 ) < 1 and ( e.dirty or now >= ( e.next or 0 ) ) then buildDial( e ) end
	end
end )

hook.Add( "MRP.ScreenChanged", "MRP_HUD.DialCache", function()
	for _, e in pairs( dials ) do e.dirty, e.ready = true, nil end
end )

local QA, QB, QC, QD = Vector(), Vector(), Vector(), Vector()

 
 
 
local function blitDial( cx, cy, r, d, alpha )
	if not DIAL_CACHE:GetBool() then return false end

	local size = ( math.ceil( r ) + DIAL_PAD ) * 2
	local e = dials[d.key]

	if not e then
		e = { key = d.key }
		dials[d.key] = e
	end

	e.seen = RealTime()

	if e.broken then return false end

	if not e.d or not sameDial( e, size, d ) then
		 
		e.d = { key = d.key, max = d.max, step = d.step, from = d.from, sweep = d.sweep, label = d.label,
			red = d.red and { d.red[1], d.red[2] } or nil }
		e.size, e.r = size, r
		e.dirty, e.ready = true, nil
	end

	if not e.ready then return false end

	local x, y = cx - size / 2, cy - size / 2
	local v = 255 * alpha

	QA.x, QA.y = x, y
	QB.x, QB.y = x + size, y
	QC.x, QC.y = x + size, y + size
	QD.x, QD.y = x, y + size

	render.OverrideBlend( true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD )

	if DIAL_CACHE:GetInt() == 2 then
		surface.SetMaterial( e.mat )
		surface.SetDrawColor( v, v, v, v )
		surface.DrawTexturedRect( x, y, size, size )
		draw.NoTexture()

		render.OverrideBlend( false )

		return true
	end

	render.SetMaterial( e.mat )

	mesh.Begin( MATERIAL_QUADS, 1 )
		mesh.Position( QA ) mesh.TexCoord( 0, 0, 0 ) mesh.Color( v, v, v, v ) mesh.AdvanceVertex()
		mesh.Position( QB ) mesh.TexCoord( 0, 1, 0 ) mesh.Color( v, v, v, v ) mesh.AdvanceVertex()
		mesh.Position( QC ) mesh.TexCoord( 0, 1, 1 ) mesh.Color( v, v, v, v ) mesh.AdvanceVertex()
		mesh.Position( QD ) mesh.TexCoord( 0, 0, 1 ) mesh.Color( v, v, v, v ) mesh.AdvanceVertex()
	mesh.End()

	render.OverrideBlend( false )

	return true
end

 
 
 
 
 
 
 
 
 
 
local function paintDial( cx, cy, diameter, d, alpha, center )
	local r     = MRP.SH( diameter ) / 2
	local edge  = r - MRP.SH( M.Bezel ) - MRP.SH( M.Inset )

	 
	cx, cy = math.floor( cx + 0.5 ), math.floor( cy + 0.5 )

	 
	local enter = MRP.Vif and state.vifAt and ( RealTime() - state.vifAt - ( DIAL_ORDER[d.key] or 0 ) * 0.07 ) / 0.34 or 1
	local dialPush = enter < 1 and MRP_HUD.PushAt( cx, cy, enter <= 0 and 0.6 or ( 0.6 + 0.4 * MRP.Vif.Ease.pop( enter ) ) )

	if blitDial( cx, cy, r, d, alpha ) then
		mark( "fond des cadrans (texture)" )
	else
		paintStatic( cx, cy, r, d, alpha )
		mark( "fond des cadrans (dessin direct)" )
	end

	 
	 
	local shown
	if MRP.Vif then
		shown = needle( d.key, math.Clamp( d.frac, 0, 1 ) )
	else
		shown = MRP.Motion( state, d.key, math.Clamp( d.frac, 0, 1 ), MRP.Speed.Fast )
	end

	local hot = inRed( d, shown ) and shown > 0

	center( cx, cy, r, hot )
	mark( "chiffres au centre" )

	 
	local ang = angleAt( d, shown )
	if hot and MRP.Vif and d.key == "rpm" then ang = ang + math.sin( RealTime() * 95 ) * 1.4 end

	paintNeedle( cx, cy, ang, edge - MRP.SH( 1 ), alpha )
	mark( "aiguilles" )

	MRP_HUD.PopAt( dialPush )
end

 
 
 
local function speedDial( veh, ups )
	local kmh = ups * TO_KMH
	state.peak = math.max( state.peak, kmh )

	local vmax = veh:GetNW2Float( NW_VMAX, 0 )
	if vmax <= 0 then vmax = 160 end

	local top = math.max( vmax * 1.08, state.peak * 1.02, 60 )
	local step = majorStep( top, { 20, 40, 50, 100 }, 8 )
	local max = math.ceil( top / step ) * step

	return {
		key = "speed", max = max, step = step, kmh = kmh, frac = kmh / max,
		from = SWEEP_FROM, sweep = SWEEP,
		label = function( v ) return tostring( math.Round( v ) ) end,
	}
end

 
local function tachDial( veh )
	local maxRPM = veh.GetMaxRPM and veh:GetMaxRPM() or 0
	if maxRPM <= 0 then return nil end

	local rpm = veh.GetEngineRPM and veh:GetEngineRPM() or 0
	local top = math.ceil( maxRPM * 1.1 / 1000 ) * 1000
	local step = majorStep( top, { 1000, 2000, 5000 }, 9 )
	local max = math.ceil( top / step ) * step

	return {
		key = "rpm", max = max, step = step, frac = rpm / max,
		from = SWEEP_FROM, sweep = SWEEP, red = { maxRPM / max, 1 },
		label = function( v ) return tostring( math.Round( v / 1000 ) ) end,
	}
end

 
local function fuelDial( fuel )
	return {
		key = "fuel", max = 1, step = 0.5, frac = fuel.fraction,
		from = FUEL_FROM, sweep = FUEL_SWEEP, red = { 0, 0.2 },
	}
end

 
 
 

 
 
local function telltalesWidth( n, arrows )
	local sz = MRP.SH( M.Telltale )
	local gap = MRP.SH( M.Gap ) * 1.5

	if not arrows then return n * sz + math.max( n - 1, 0 ) * gap end

	return ( n + 2 ) * sz + ( n + 3 ) * gap
end

local function paintTelltales( veh, list, cx, y, alpha, arrows )
	local C = MRP.Color
	local sz = MRP.SH( M.Telltale )
	local gap = MRP.SH( M.Gap ) * 1.5

	 
	 
	local signal = veh.GetTurnSignalState and veh:GetTurnSignalState() or 0
	local cycle = veh.TurnSignalCycle or 0.8
	local blink = signal > 0 and ( CurTime() % cycle ) > cycle * 0.5

	 
	 
	local row = {}
	if arrows then row[1] = { icon = "arrowleft", col = blink and ( signal == 1 or signal == 3 ) and C.Success or nil } end
	for _, t in ipairs( list ) do row[#row + 1] = t end
	if arrows then row[#row + 1] = { icon = "arrowright", col = blink and ( signal == 2 or signal == 3 ) and C.Success or nil } end

	local total = #row * sz + ( #row - 1 ) * gap
	local x = cx - total / 2

	for i, t in ipairs( row ) do
		 
		if arrows and ( i == 2 or i == #row ) then x = x + gap end

		 
		 
		local key = evKey( "veh.tt.", t.icon )
		local on = t.col ~= nil
		local arrow = arrows and ( i == 1 or i == #row )

		if on and not state.lit[key] and not arrow then MRP_HUD.Mark( key ) end
		state.lit[key] = on

		if on then
			local a = alpha * ( t.alert and pulse() or 1 )
			local cx2, cy2 = x + sz / 2, y + sz / 2
			local pushed = MRP_HUD.PushAt( cx2, cy2, 1 + 0.4 * MRP_HUD.Bounce( MRP_HUD.Since( key ), 0.4 ) )

			 
			stickerCircle( cx2, cy2, sz * 0.66, t.col, a )
			MRP.Icon( t.icon, x + sz * 0.12, y + sz * 0.12, sz * 0.76, fade( inkOn( t.col ), a ) )

			MRP_HUD.PopAt( pushed )
		else
			 
			MRP.Icon( t.icon, x, y, sz, fade( C.OverlayTrack, alpha * 1.4 ) )
		end

		x = x + sz + gap
	end

	return total
end

 
local function capWidth( k )
	return MRP.TextWidth( k.name, MRP.Font.HudStrong ) + MRP.SH( 6 ) * 2
end

 
local function keyWidth( k )
	local gap = MRP.SH( M.Gap )

	return capWidth( k ) + gap + MRP.TextWidth( k.label, MRP.Font.HudMicro )
end

local function keysWidth( list )
	local kgap = MRP.SH( M.KeyGap )
	local total = 0

	for i, k in ipairs( list ) do
		total = total + keyWidth( k ) + ( i > 1 and kgap or 0 )
	end

	return total
end

local function paintKeys( list, cx, y, alpha )
	local C = MRP.Color
	local gap = MRP.SH( M.Gap )
	local kgap = MRP.SH( M.KeyGap )

	local total = 0
	for i, k in ipairs( list ) do
		total = total + keyWidth( k ) + ( i > 1 and kgap or 0 )
	end

	local x = cx - total / 2
	local capH = MRP.SH( 18 )

	for _, k in ipairs( list ) do
		local a = alpha * ( k.alert and pulse() or 1 )
		local tint = k.alert and C.Danger or ( k.on and k.col or nil )

		 
		 
		local key = evKey( "veh.key.", k.label )
		local on = tint ~= nil

		if on and not state.lit[key] then MRP_HUD.Mark( key ) end
		state.lit[key] = on

		local cw = capWidth( k )
		local fill = tint or C.OverlayBg
		local pushed = MRP_HUD.PushAt( x + cw / 2, y, 1 - 0.18 * MRP_HUD.Bounce( MRP_HUD.Since( key ), 0.3 ) )

		stickerPill( x, y - capH / 2, cw, capH, fill, a )
		Draw.Text( k.name, MRP.Font.HudStrong, math.Round( x + cw / 2 ), math.Round( y ),
			fade( tint and inkOn( tint ) or C.OverlayText, a ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

		MRP_HUD.PopAt( pushed )
		x = x + cw + gap

		floatText( k.label, MRP.Font.HudMicro, x, y,
			fade( tint and C.OverlayText or C.OverlayMuted, a ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		x = x + MRP.TextWidth( k.label, MRP.Font.HudMicro ) + kgap
	end

	return total
end

 
 
local function paintNitro( nitro, x, y, w, alpha )
	local C = MRP.Color
	local gap = MRP.SH( M.Gap ) * 1.5
	local h = MRP.SH( M.FuelH )

	local right = nitro.active and "poussée"
		or ( nitro.fraction >= 0.999 and "pleine" or ( "%d %%" ):format( math.floor( nitro.fraction * 100 ) ) )
	local textCol = fade( nitro.active and C.Info or C.OverlayMuted, alpha )

	local lw = MRP.TextWidth( "NOS", MRP.Font.HudMicro )
	local rw = MRP.TextWidth( right, MRP.Font.HudMicro )
	local bx = x + lw + gap
	local bw = math.max( w - lw - rw - gap * 2, 0 )

	floatText( "NOS", MRP.Font.HudMicro, x, y, textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

	 
	local ph = h * 1.6
	stickerPill( bx, y - ph / 2, bw, ph, C.OverlayBg, alpha )

	local shown = MRP.Motion( state, "nitro", math.Clamp( nitro.fraction, 0, 1 ), MRP.Speed.Base )
	local inner = bw - ph * 0.3

	if shown > 0.003 and inner > 0 then
		Draw.RoundedBox( bx + ph * 0.15, y - ph * 0.35, math.max( inner * shown, ph * 0.7 ), ph * 0.7, ph * 0.35,
			fade( C.Info, alpha * ( nitro.active and pulse() or 1 ) ) )
	end
	floatText( right, MRP.Font.HudMicro, x + w, y, textCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
end

 
local function paintSeats( veh, cx, bottom, alpha )
	local seats = veh.seats
	if not seats or #seats < 2 then return end

	local C = MRP.Color
	local me = LocalPlayer()
	local sz = MRP.SH( M.Seat )
	local gap = MRP.SH( M.Gap )
	local y = bottom - sz

	local function colorOf( ply )
		if ply == me then return C.Primary end
		if IsValid( ply ) then return C.OverlayText end

		return nil
	end

	if #seats > M.MaxSeatIcons then
		local taken = 0
		for _, seat in ipairs( seats ) do
			if IsValid( seat ) and IsValid( seat:GetDriver() ) then taken = taken + 1 end
		end

		local label = ( "%d/%d" ):format( taken, #seats )
		local tw = MRP.TextSize( label, MRP.Font.HudMicro )
		local x = cx - ( sz + gap + tw ) / 2

		floatIcon( "user", x, y, sz, fade( C.OverlayText, alpha ) )
		floatText( label, MRP.Font.HudMicro, x + sz + gap, y + sz / 2, fade( C.OverlaySoft, alpha ),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		return
	end

	local x = cx - ( #seats * sz + ( #seats - 1 ) * gap ) / 2

	for _, seat in ipairs( seats ) do
		local col = colorOf( IsValid( seat ) and seat:GetDriver() or nil )

		if col then
			 
			stickerCircle( x + sz / 2, y + sz / 2, sz * 0.62, col, alpha )
			MRP.Icon( "user", x + sz * 0.15, y + sz * 0.15, sz * 0.7, fade( inkOn( col ), alpha ) )
		else
			MRP.Icon( "user", x, y, sz, fade( C.OverlayTrack, alpha * 1.4 ) )
		end

		x = x + sz + gap
	end
end

local function paintVehicle( veh, alpha )
	local C      = MRP.Color
	local gap    = MRP.SH( M.Gap )
	local _, microH = MRP.TextSize( "0", MRP.Font.HudMicro )

	if PROF then PROF.t = SysTime() PROF.frames = ( PROF.frames or 0 ) + 1 end

	 
	 
	 
	 
	local hide = hidden( veh )
	local fuel = not hide.fuel and not veh:GetNW2Bool( NW_NOFUEL, false )
		and MRP_Glide and MRP_Glide.Fuel and MRP_Glide.Fuel.Read( veh ) or nil
	local nitro = not hide.nitro and MRP_Tuning and MRP_Tuning.NitroRead and MRP_Tuning.NitroRead( veh ) or nil

	mark( "lecture carburant et nitro" )

	local tach = not hide.rpm and tachDial( veh ) or nil
	local speed = speedDial( veh, measureSpeed( veh ) )

	mark( "lecture vitesse et régime" )

	local gear = veh.GetGear and veh:GetGear() or 0
	local list = not hide.keys and MRP_HUD.Opt( "vehicle_keys", true ) and keys( veh, gear ) or {}

	mark( "lecture des touches" )

	local lights = telltales( veh, fuel, hide )
	local arrows = not hide.signals
	local hasRow = arrows or #lights > 0

	mark( "lecture des voyants" )

	local rS = MRP.SH( M.Speedo ) / 2
	local rT = MRP.SH( M.Tacho ) / 2
	local rF = MRP.SH( M.Fuel ) / 2
	local ttH = MRP.SH( M.Telltale )

	local h = rS * 2 + ( hasRow and ( gap * 1.5 + ttH ) or 0 )
		+ ( nitro and ( gap + microH ) or 0 )
		+ ( #list > 0 and ( gap + microH ) or 0 )

	local top = ScrH() - h - MRP.SH( M.MarginY )

	 
	top = top + MRP.SH( 12 ) * ( 1 - MRP.Ease.OutCubic( alpha ) )

	local cy = top + rS

	 
	 
	local function beside( r )
		local dy = ( rS - r ) * M.Drop

		return math.sqrt( ( rS + r ) ^ 2 - dy ^ 2 ), cy + dy
	end

	 
	 
	local reach = fuel and ( beside( rF ) + rF ) or rS
	reach = math.max( reach, hasRow and telltalesWidth( #lights, arrows ) / 2 or 0, keysWidth( list ) / 2 )

	local cx = MRP_HUD.Right() - reach

	if tach then
		local off, ty = beside( rT )
		local tx = cx - off

		paintDial( tx, ty, M.Tacho, tach, alpha, function( dx, dy, r, hot )
			 

			 
			if gear ~= state.lastGear then
				if state.lastGear then MRP_HUD.Mark( "veh.gear" ) end
				state.lastGear = gear
			end

			 
			 
			 
			 
			local gy = dy + r * 0.58
			local age = MRP_HUD.Since( "veh.gear" )
			local wiggle = age < 0.4 and 12 * math.sin( age * 35 ) * ( 1 - age / 0.4 ) or 0
			local gearPush = MRP_HUD.PushAt( dx, gy, 1 + 0.45 * MRP_HUD.Bounce( age, 0.3 ), wiggle )
			local fill = gear == -1 and C.Warning or ( hot and C.Danger or ( gear == 0 and C.OverlaySoft or MRP.Brand.Coral ) )

			stickerCircle( dx, gy, r * M.Gear, fill, alpha )
			Draw.Text( GEARS[gear] or tostring( gear ), MRP.Font.HudValue, math.Round( dx ), math.Round( gy ),
				fade( inkOn( fill ), alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

			MRP_HUD.PopAt( gearPush )
			Draw.Text( "×1000", MRP.Font.HudMicro, dx, dy - r * 0.32,
				fade( C.OverlayMuted, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end )
	end

	if fuel then
		local off, fy = beside( rF )
		local fx = cx + off

		paintDial( fx, fy, M.Fuel, fuelDial( fuel ), alpha, function( dx, dy, r )
			local low = fuel.fraction <= 0.2
			local edge = r - MRP.SH( M.Bezel ) - MRP.SH( M.Inset ) - MRP.SH( M.Tick ) - MRP.SH( 5 )

			 
			local ends = fuel.electric and { "0", "100" } or { "E", "F" }

			for i, end_ in ipairs( { { FUEL_FROM, ends[1] }, { FUEL_FROM + FUEL_SWEEP, ends[2] } } ) do
				local a = rad( end_[1] )
				Draw.Text( end_[2], MRP.Font.HudMicro, dx + cos( a ) * edge, dy + sin( a ) * edge + MRP.SH( 4 ),
					fade( i == 1 and C.Danger or C.OverlaySoft, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			end

			 
			 
			 
			local isz = MRP.SH( 11 )
			MRP.Icon( fuel.electric and "dash_battery" or "dash_fuel", dx - isz / 2, dy + r * 0.22, isz,
				fade( low and C.Warning or C.OverlayMuted, alpha ) )

			local range = fuel.electric and ( "%d %%" ):format( math.floor( fuel.fraction * 100 ) )
				or ( fuel.range < math.huge and ( "%d min" ):format( math.floor( fuel.range / 60 ) )
				or ( "%.0f L" ):format( fuel.level ) )

			Draw.Text( range, MRP.Font.HudMicro, dx, dy + r * 0.72,
				fade( low and C.Warning or C.OverlaySoft, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end )
	end

	 
	 
	paintDial( cx, cy, M.Speedo, speed, alpha, function( dx, dy, r )
		Draw.Text( tostring( math.floor( speed.kmh ) ), MRP.Font.HudValue, dx, dy + r * 0.5,
			fade( C.OverlayText, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		Draw.Text( "km/h", MRP.Font.HudMicro, dx, dy + r * 0.76,
			fade( C.OverlayMuted, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end )

	 
	if not hide.seats then paintSeats( veh, cx, top - gap, alpha ) end

	 
	local seatsH = not hide.seats and veh.seats and #veh.seats >= 2 and ( MRP.SH( M.Seat ) + gap ) or 0
	VehicleRect.y, VehicleRect.frame = top - seatsH, FrameNumber()

	 
	local cursor = cy + rS

	mark( "mise en page" )

	 
	local rowW = rS * 2

	if hasRow then
		cursor = cursor + gap * 1.5
		rowW = paintTelltales( veh, lights, cx, cursor, alpha, arrows )
		cursor = cursor + ttH
	end

	mark( "dessin des voyants" )

	if nitro then
		cursor = cursor + gap + microH / 2
		paintNitro( nitro, cx - rowW / 2, cursor, rowW, alpha )
		cursor = cursor + microH / 2
	end

	 
	if #list > 0 then
		paintKeys( list, cx, cursor + gap + microH / 2, alpha )
	end

	mark( "dessin de la nitro et des touches" )
end







concommand.Add( "mrp_hud_vehicle_prof", function()
	if PROF then return print( "[mrp_hud] mesure déjà en cours." ) end

	PROF = { t = SysTime() }

	timer.Simple( 5, function()
		local prof = PROF
		PROF = nil

		local n = math.max( prof.frames or 0, 1 )
		local rows, total = {}, 0

		for name, t in pairs( prof ) do
			if name ~= "t" and name ~= "frames" then
				rows[#rows + 1] = { name, t }
				total = total + t
			end
		end

		table.sort( rows, function( a, b ) return a[2] > b[2] end )

		local out = { ( "[mrp_hud] compteur - %d dessins en 5 s, %.3f ms par dessin, cache réglé sur %d" ):format(
			prof.frames or 0, total / n * 1000, DIAL_CACHE:GetInt() ) }

		for _, r in ipairs( rows ) do
			out[#out + 1] = ( "  %6.3f ms  %s" ):format( r[2] / n * 1000, r[1] )
		end

		for key, e in pairs( dials ) do
			out[#out + 1] = ( "  cadran %s : %s, texture %s px" ):format( tostring( key ),
				e.broken and "EN ERREUR (dessin direct)" or ( e.ready and "en texture" or "pas encore prêt" ), tostring( e.size ) )
		end

		if prof.frames == nil then out[#out + 1] = "  aucun dessin : il faut être au volant d'un véhicule." end

		local text = table.concat( out, "\n" )

		print( text )
		file.Write( "mrp_hud_vehicle_prof.txt", text )
		SetClipboardText( text )

		if MRP.Notify then MRP.Notify( "Mesure du compteur terminée : résultat dans le presse-papiers.", "success" ) end
	end )
end )

 
 
 

 
 
 
 
 
local function silenceGlideDial()
	if not ( Glide and Glide.Config ) then return end
	if Glide.Config.showHUD == false then return end

	Glide.Config.showHUD = false
end

 
 
hook.Add( "Glide_CanDrawHUDSeats", "MRP_HUD.Vehicle", function()
	if MRP_HUD.Opt( "show_vehicle", true ) then return false end
end )

hook.Add( "HUDPaint", "MRP_HUD.Vehicle", function()
	if MRP.Overlay and MRP.Overlay.Active() then return end


	local veh = MRP_HUD.Opt( "show_vehicle", true ) and currentVehicle() or nil

	 
	 
	if veh then
		silenceGlideDial()
		if hidden( veh ).hud then veh = nil end
	end

	 
	if veh and state.intro < 0.02 then state.vifAt = RealTime() end

	state.intro = MRP.Approach( state.intro, veh and 1 or 0, MRP.Speed.Base )

	if state.intro < 0.01 then
		 
		 
		state.lastPos = nil
		state.peak = 0
		return
	end

	 
	 
	veh = veh or state.last
	if not IsValid( veh ) then return end

	if state.last ~= veh then state.peak = 0 end
	state.last = veh

	 
	 
	 
	 
	if Draw.Screen then
		Draw.Screen( paintVehicle, veh, state.intro )
	else
		paintVehicle( veh, state.intro )
	end
end )

