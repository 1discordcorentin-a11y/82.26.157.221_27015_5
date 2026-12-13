-- oink.industries
-- lua source: addons/mrp_glide/lua/weapons/mrp_glide_jerrycan/cl_init.lua
include( "shared.lua" )

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
local TUNE = {
	hand = { 60, 40, 10 },
	bar = { -1, 0, 0.6 },
	lift = { 6, 13, 4, 60 },
	tilt = { 30, 55 },

	 
	 
	 
	 
	grip = { 0, 1.5, 14.4 },

	wm = { 0, 0, 0, 0, 180, 0, 0.6 },
	wgrip = { 0, 3, 13.5 },
}

 
 
local FIST = { 1.62, -0.87, -1.0 }

 
local TILT = Vector( -0.11, -0.24, 0.96 ):GetNormalized()
local HIDE = { "ValveBiped.Grenade_body", "ValveBiped.Pin" }

 
 
 
 
local FINGERS = { 0.71, -0.70, -0.09 }

 
local function vdot( a, b ) return a[1] * b[1] + a[2] * b[2] + a[3] * b[3] end
local function vcross( a, b ) return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] } end
local function vnorm( a ) local l = math.sqrt( vdot( a, a ) ) return { a[1] / l, a[2] / l, a[3] / l } end

 
 
local FOREARM = vnorm( { 10.4, -1.4, 4.6 } )
local WRIST = { 23.92, 8.02, -7.27 }

 
local function spin( v, u, c, s )
	local d, x = vdot( u, v ), vcross( u, v )
	return { v[1] * c + x[1] * s + u[1] * d * ( 1 - c ),
		v[2] * c + x[2] * s + u[2] * d * ( 1 - c ),
		v[3] * c + x[3] * s + u[3] * d * ( 1 - c ) }
end

 
local function world( ang, v )
	return ang:Forward() * v[1] + ang:Right() * v[2] + ang:Up() * v[3]
end

local models = {}
local scaleMat, scaleVec = Matrix(), Vector( 1, 1, 1 )

 
local function canModel( path, s )
	local m = models[path]

	if not IsValid( m ) then
		m = ClientsideModel( path, RENDERGROUP_OPAQUE )
		if not IsValid( m ) then return end
		m:SetNoDraw( true )
		models[path] = m
	end

	scaleVec.x, scaleVec.y, scaleVec.z = s, s, s
	scaleMat:Identity()
	scaleMat:Scale( scaleVec )
	m:EnableMatrix( "RenderMultiply", scaleMat )

	return m, s
end

 
 
local function tiltOf( wep )
	wep.mrpTilt = MRP.Approach( wep.mrpTilt or 0, wep:GetPouring() and 1 or 0, MRP.Speed.Base )
	return wep.mrpTilt
end

 
 
local function modelPoint( g, x, y, z, s )
	return ( x * g[1] + y * g[2] + z * g[3] ) * s
end

 
 
 
local function place( m, s, hand, side, up, t, tilt )
	local ang = side:AngleEx( up )

	ang:RotateAroundAxis( ang:Up(), t[5] )
	ang:RotateAroundAxis( ang:Right(), t[4] )
	ang:RotateAroundAxis( ang:Forward(), t[6] )

	if tilt ~= 0 then ang:RotateAroundAxis( ang:Forward(), tilt ) end

	local pos = hand + side * t[1] + side:Cross( up ) * t[2] + up * t[3]
		- modelPoint( TUNE.wgrip, ang:Forward(), -ang:Right(), ang:Up(), s )

	m:SetPos( pos )
	m:SetAngles( ang )
	m:SetupBones()
	m:DrawModel()
end

 
 
 

 
 
 
 
local leftArm = {}

local function leftBones( hands )
	local mdl = hands:GetModel() or ""
	if leftArm[mdl] then return leftArm[mdl] end

	local list = {}
	for i = 0, hands:GetBoneCount() - 1 do
		if ( hands:GetBoneName( i ) or "" ):find( "Bip01_L_", 1, true ) then list[#list + 1] = i end
	end

	leftArm[mdl] = list
	return list
end

local function showGrenade( vm, scale )
	if not IsValid( vm ) then return end

	for _, name in ipairs( HIDE ) do
		local id = vm:LookupBone( name )
		if id then vm:ManipulateBoneScale( id, scale ) end
	end

	local owner = vm:GetOwner()
	local hands = IsValid( owner ) and owner.GetHands and owner:GetHands()

	if IsValid( hands ) then
		for _, id in ipairs( leftBones( hands ) ) do hands:ManipulateBoneScale( id, scale ) end
	end
end

local ZERO, ONE = Vector( 0, 0, 0 ), Vector( 1, 1, 1 )

function SWEP:PreDrawViewModel( vm )
	 
	 
	showGrenade( vm, ZERO )
end

function SWEP:Holster()
	local owner = self:GetOwner()
	if IsValid( owner ) and owner.GetViewModel then showGrenade( owner:GetViewModel(), ONE ) end
	return true
end

function SWEP:OnRemove()
	local owner = self:GetOwner()
	if IsValid( owner ) and owner.GetViewModel then showGrenade( owner:GetViewModel(), ONE ) end
end

 
 
 
 
 
 
 
local RIGHT, UP = { 0, 1, 0 }, { 0, 0, 1 }

function SWEP:GetViewModelPosition( pos, ang )
	local l, h = TUNE.lift, TUNE.hand
	self.ViewModelFOV = l[4] or 54
	local a = math.rad( h[1] + TUNE.tilt[1] * ( self.mrpTilt or 0 ) )
	local c, s = math.cos( a ), math.sin( a )
	local g, yw = math.rad( h[2] or 0 ), math.rad( h[3] or 0 )
	local cg, sg, cy, sy = math.cos( g ), math.sin( g ), math.cos( yw ), math.sin( yw )

	local function rot( v )
		return spin( spin( spin( v, FOREARM, c, s ), RIGHT, cg, sg ), UP, cy, sy )
	end

	local f, u = rot( { 1, 0, 0 } ), rot( { 0, 0, 1 } )
	 
	local w = rot( WRIST )
	local o = { WRIST[1] - w[1], WRIST[2] - w[2], WRIST[3] - w[3] }

	return pos + world( ang, o ) + ang:Forward() * l[1] + ang:Right() * l[2] + ang:Up() * l[3],
		world( ang, f ):AngleEx( world( ang, u ) )
end

function SWEP:PostDrawViewModel( vm )
	local bone = vm:LookupBone( "ValveBiped.Grenade_body" )
	local mat = bone and vm:GetBoneMatrix( bone )
	if not mat then return end

	local b = TUNE.bar
	local m, s = canModel( self.WorldModel, b[3] )
	if not m then return end

	tiltOf( self )

	local va = vm:GetAngles()
	local fist = mat:GetTranslation() + va:Up() * FIST[1] + va:Right() * FIST[2] + va:Forward() * FIST[3]

	 
	 
	local axis = ( va:Forward() * TILT.x + va:Right() * TILT.y + va:Up() * TILT.z ):GetNormalized()
	local y = axis * ( b[1] < 0 and -1 or 1 )

	local fw = va:Forward() * FINGERS[1] + va:Right() * FINGERS[2] + va:Up() * FINGERS[3]
	local z = -( fw - axis * fw:Dot( axis ) ):GetNormalized()
	if b[2] ~= 0 then
		local r = math.rad( b[2] )
		z = z * math.cos( r ) + y:Cross( z ) * math.sin( r )
	end
	local x = y:Cross( z )

	m:SetPos( fist - modelPoint( TUNE.grip, x, y, z, s ) )
	m:SetAngles( x:AngleEx( z ) )
	m:SetupBones()
	m:DrawModel()
end

 
 
 

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()

	 
	if not IsValid( owner ) then
		self:DrawModel()
		return
	end

	local id = owner:LookupAttachment( "anim_attachment_RH" )
	local at = id and id > 0 and owner:GetAttachment( id )
	if not at then return end

	local t = TUNE.wm
	local m, s = canModel( self.WorldModel, t[7] * owner:GetModelScale() )
	if not m then return end

	 
	 
	 
	 
	local yaw = Angle( 0, owner:GetRenderAngles().y, 0 )

	place( m, s, at.Pos, yaw:Right(), vector_up, t, -TUNE.tilt[2] * tiltOf( self ) )
end

 
 
 
 
 
 
 
 
 
 
 
 

local G = { Radius = 55, Ring = 9, Gap = 5, OuterRing = 4, CenterY = 0.60 }
local START = -90
local gauge = { intro = 0, inner = 0, outer = 0 }

local function label( v, unit )
	return ( "%.0f %s" ):format( v, unit )
end

function SWEP:DrawHUD()
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local Draw, fade = MRP.Draw, MRP.Fade
	local Fuel = MRP_Glide.Fuel
	local J = MRP_Glide.Jerrycan

	gauge.intro = MRP.Approach( gauge.intro, 1, MRP.Speed.Base )
	local alpha = gauge.intro

	local r, ring = MRP.SH( G.Radius ), MRP.SH( G.Ring )
	local cx, cy = ScrW() * 0.5, ScrH() * G.CenterY

	local cap = self:Capacity()
	local litres = self:GetLitres()
	local target, kind = J.Target( LocalPlayer() )

	local inner, outer, big, small, foot, warn

	if kind == "vehicle" then
		local fuel = Fuel.Read( target )

		if fuel and not fuel.electric then
			local mult = Fuel.MultOf( target )

			inner = fuel.fraction
			outer = litres / cap
			big = ( "%.0f" ):format( fuel.level )
			small = ( "/ %.0f L" ):format( fuel.capacity )
			foot = label( litres / mult, "L dans le jerrycan" )
			warn = litres < 0.5
		end
	elseif kind == "station" and not target.Electric then
		local maxCredit = isfunction( target.MaxCredit ) and target:MaxCredit() or 200

		inner = litres / cap
		outer = target:GetCredit() / maxCredit
		big = ( "%.0f" ):format( litres )
		small = ( "/ %.0f L" ):format( cap )
		foot = label( target:GetCredit(), "L sur la pompe" )
		warn = target:GetCredit() < 1
	end

	if not inner then
		inner = litres / cap
		big = ( "%.0f" ):format( litres )
		small = ( "/ %.0f L" ):format( cap )
		foot = "Vise une pompe ou un véhicule"
	end

	gauge.inner = MRP.Approach( gauge.inner, math.Clamp( inner, 0, 1 ), MRP.Speed.Base )

	Draw.Arc( cx, cy, r, ring, 0, 360, fade( MRP.Color.OverlayTrack, alpha * 0.9 ) )

	if gauge.inner > 0.001 then
		Draw.Arc( cx, cy, r, ring, START, START + 360 * gauge.inner,
			fade( gauge.inner <= 0.2 and MRP.Color.Danger or MRP.Color.Success, alpha ) )
	end

	Draw.Text( big, MRP.Font.HudNumber, cx, cy - MRP.SH( 8 ), fade( MRP.Color.OverlayText, alpha ),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	Draw.Text( small, MRP.Font.HudText, cx, cy + MRP.SH( 16 ), fade( MRP.Color.OverlayMuted, alpha ),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	local outR = r + ring * 0.5 + MRP.SH( G.Gap )

	if outer then
		local outRing = MRP.SH( G.OuterRing )
		gauge.outer = MRP.Approach( gauge.outer, math.Clamp( outer, 0, 1 ), MRP.Speed.Base )

		Draw.Arc( cx, cy, outR, outRing, 0, 360, fade( MRP.Color.OverlayTrack, alpha * 0.7 ) )

		if gauge.outer > 0.001 then
			Draw.Arc( cx, cy, outR, outRing, START, START + 360 * gauge.outer, fade( MRP.Color.Primary, alpha ) )
		end
	else
		gauge.outer = 0
	end

	Draw.Text( foot, MRP.Font.HudText, cx, cy + outR + MRP.SH( 18 ),
		fade( warn and MRP.Color.Warning or MRP.Color.OverlayMuted, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

 
function SWEP:DoDrawCrosshair( x, y )
	local hit = MRP_Glide.Jerrycan.Target( LocalPlayer() )

	local size = MRP.SH( 6 )
	surface.SetDrawColor( hit and MRP.Color.Success or MRP.Alpha( MRP.Color.OverlayText, 160 ) )
	surface.DrawLine( x - size, y, x + size, y )
	surface.DrawLine( x, y - size, x, y + size )

	return true
end

 
 
 
 
 
 
concommand.Add( "mrp_jerrycan_tune", function( _, _, args )
	local t = TUNE[args[1] or ""]

	if t then
		for i = 1, #t do t[i] = tonumber( args[i + 1] ) or t[i] end
	end

	for _, k in ipairs( { "bar", "hand", "lift", "tilt", "grip", "wm", "wgrip" } ) do
		MsgC( Color( 0, 200, 255 ), ( "\t%s = { %s },\n" ):format( k, table.concat( TUNE[k], ", " ) ) )
	end
end )

