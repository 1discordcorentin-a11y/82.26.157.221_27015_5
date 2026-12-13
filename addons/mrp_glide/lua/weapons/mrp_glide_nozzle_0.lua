-- oink.industries
-- lua source: addons/mrp_glide/lua/weapons/mrp_glide_nozzle.lua
AddCSLuaFile()

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

SWEP.PrintName = "Pistolet de pompe"
SWEP.Author = "ModernlyRP"
SWEP.Purpose = "Vise le réservoir d'un véhicule et maintiens pour faire le plein."

SWEP.Spawnable = false
SWEP.AdminSpawnable = false
 
SWEP.AptNoReturn = true
SWEP.Category = "ModernlyRP"

SWEP.Slot = 5
SWEP.SlotPos = 0
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

 
 
 
 
 
 
SWEP.WorldModel = "models/fuel_nozzle/green_nozzle.mdl"
SWEP.ViewModel = "models/fuel_nozzle/green_nozzle.mdl"

 
 
 
SWEP.UseHands = false

 
SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

 
 
SWEP.Reach = 150

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
local TUNE = {
	 
	 
	 
	vm = { 28, 8, -9, 0, 90, 0, 70 },

	 
	wm = { 2, 0, -1, 0, 90, 0 },
}

 
 
 
 
 
local INLET = Vector( 0, 7.5, -3 )

 
 
SWEP.Tune = TUNE
SWEP.Inlet = INLET
SWEP.StationClass = "mrp_glide_pump"
SWEP.Electric = false
SWEP.AimHint = "Vise le véhicule à remplir."

 
 
local function toWorld( pos, ang, v )
	return pos + ang:Forward() * v.x - ang:Right() * v.y + ang:Up() * v.z
end

 
local function place( t, pos, ang )
	local a = Angle( ang.p, ang.y, ang.r )

	a:RotateAroundAxis( a:Up(), t[5] )
	a:RotateAroundAxis( a:Right(), t[4] )
	a:RotateAroundAxis( a:Forward(), t[6] )

	return pos + ang:Forward() * t[1] + ang:Right() * t[2] + ang:Up() * t[3], a
end

function SWEP:Initialize()
	self:SetHoldType( "pistol" )
end

 
 
function SWEP:GetPump()
	local pump = self.mrpPump
	return IsValid( pump ) and pump or nil
end

function SWEP:SetPump( pump )
	self.mrpPump = pump
end

 
function SWEP:FindVehicle()
	local ply = self:GetOwner()
	if not IsValid( ply ) then return end

	local tr = util.TraceLine( {
		start = ply:EyePos(),
		endpos = ply:EyePos() + ply:GetAimVector() * self.Reach,
		filter = ply,
		mask = MASK_SOLID,
	} )

	 
	 
	 
	 
	local ent = tr.Entity
	local Fuel = MRP_Glide and MRP_Glide.Fuel

	if Fuel and Fuel.Served then return Fuel.Served( ent ) end
	if IsValid( ent ) and ent.IsGlideVehicle then return ent end
end

function SWEP:PrimaryAttack()
	 
	 
	self:SetNextPrimaryFire( CurTime() + 0.05 )

	if not SERVER then return end

	local ply = self:GetOwner()
	local pump = self:GetPump()

	if not ( IsValid( ply ) and pump ) then return end

	local veh = self:FindVehicle()

	if not IsValid( veh ) then
		pump:Tell( ply, self.AimHint, "warning" )
		return
	end

	 
	 
	local now = CurTime()
	local dt = math.Clamp( now - ( self.mrpLast or now ), 0, 0.2 )
	self.mrpLast = now

	if dt > 0 then pump:Serve( ply, veh, dt ) end
end

function SWEP:SecondaryAttack()
	if not SERVER then return end

	 
	local pump = self:GetPump()
	if pump then pump:ReturnNozzle() end
end

function SWEP:Reload() end

 
 
function SWEP:Holster()
	if SERVER then
		local pump = self:GetPump()
		if pump then timer.Simple( 0, function() if IsValid( pump ) then pump:ReturnNozzle() end end ) end
	end
	return true
end

function SWEP:OnRemove()
	if CLIENT and IsValid( self.mrpProp ) then self.mrpProp:Remove() end

	if SERVER then
		local pump = self:GetPump()
		if pump and pump.NozzleUser == self:GetOwner() then
			timer.Simple( 0, function() if IsValid( pump ) then pump:ReturnNozzle() end end )
		end
	end
end

function SWEP:OnDrop()
	if SERVER then self:Remove() end
end

if CLIENT then

 
 
 
function SWEP:GetViewModelPosition( pos, ang )
	 
	 
	self.ViewModelFOV = self.Tune.vm[7] or 62

	return place( self.Tune.vm, pos, ang )
end

 
 
 
 
 
 
 

 
local function inHand( wep, ply )
	if not IsValid( ply ) then return end

	local id = ply.LookupAttachment and ply:LookupAttachment( "anim_attachment_RH" )
	local att = id and id > 0 and ply:GetAttachment( id ) or nil
	if not att then return end

	return place( wep.Tune.wm, att.Pos, att.Ang )
end

 
function SWEP:WorldInlet()
	local pos, ang = inHand( self, self:GetOwner() )
	if not pos then return end

	return toWorld( pos, ang, self.Inlet )
end

 
 
 
 
 
 
 
 
 
 
 
 
 
function SWEP:WorldProp()
	if not IsValid( self.mrpProp ) then
		self.mrpProp = ClientsideModel( self.WorldModel, RENDERGROUP_OPAQUE )
		if not IsValid( self.mrpProp ) then return end
		self.mrpProp:SetNoDraw( true )
	end

	return self.mrpProp
end

function SWEP:DrawWorldModel()
	local pos, ang = inHand( self, self:GetOwner() )

	 
	if not pos then
		self:DrawModel()
		return
	end

	local prop = self:WorldProp()
	if not prop then return end

	prop:SetPos( pos )
	prop:SetAngles( ang )
	prop:SetupBones()
	prop:DrawModel()
end

 
 
 
 
 
 
 
function SWEP:ViewInlet()
	local ply = self:GetOwner()
	if not ( IsValid( ply ) and ply == LocalPlayer() ) then return end
	if ply:ShouldDrawLocalPlayer() then return end

	local vm = ply:GetViewModel()
	if not IsValid( vm ) then return end

	local eye, ang = EyePos(), EyeAngles()
	local d = vm:LocalToWorld( self.Inlet ) - eye

	local f = d:Dot( ang:Forward() )
	if f <= 0 then return end

	local world = math.tan( math.rad( ply:GetFOV() ) * 0.5 )
	local view = math.tan( math.rad( self.ViewModelFOV or 62 ) * 0.5 )
	if view <= 0 then return end

	local k = world / view

	return eye + ang:Forward() * f
		+ ang:Right() * d:Dot( ang:Right() ) * k
		+ ang:Up() * d:Dot( ang:Up() ) * k
end

 
function SWEP:HoseInlet()
	return self:ViewInlet() or self:WorldInlet()
end

 
 
 
 
 
 
 
concommand.Add( "mrp_nozzle_tune", function( _, _, args )
	local which = args[1]
	local wep = LocalPlayer():GetActiveWeapon()
	local T = IsValid( wep ) and istable( wep.Tune ) and wep.Tune or TUNE

	if T[which] and #args >= 7 then
		for i = 1, 6 do T[which][i] = tonumber( args[i + 1] ) or T[which][i] end
	end

	for nom, t in pairs( T ) do
		MsgC( Color( 0, 200, 255 ), ( "\t%s = { %s },\n" ):format(
			nom, table.concat( t, ", " ) ) )
	end
end )

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local G = {
	 
	Radius = 55,
	Ring = 9,
	Gap = 5,
	OuterRing = 4,
	CenterY = 0.60,
}

 
 
local START = -90

local gauge = { intro = 0, level = 0, credit = 0 }

 
 
 
 
 
 
 
local function pumpOf( wep, ply )
	for _, e in MRP.EachOfClass( wep.StationClass ) do
		if e:GetHolder() == ply then return e end
	end
end

function SWEP:DrawHUD()
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local Draw, fade = MRP.Draw, MRP.Fade
	local ply = LocalPlayer()

	gauge.intro = MRP.Approach( gauge.intro, 1, MRP.Speed.Base )
	local alpha = gauge.intro

	local r = MRP.SH( G.Radius )
	local ring = MRP.SH( G.Ring )
	local cx = ScrW() * 0.5
	local cy = ScrH() * G.CenterY

	 
	 
	 
	Draw.Arc( cx, cy, r, ring, 0, 360, fade( MRP.Color.OverlayTrack, alpha * 0.9 ) )

	 
	 
	local veh = self:FindVehicle()
	local fuel = IsValid( veh ) and MRP_Glide.Fuel.Read( veh ) or nil

	local pump = pumpOf( self, ply )
	local credit = IsValid( pump ) and pump:GetCredit() or 0

	 
	 
	if fuel then credit = credit / MRP_Glide.Fuel.MultOf( veh ) end

	if fuel then
		 
		 
		gauge.level = MRP.Approach( gauge.level, fuel.fraction, MRP.Speed.Base )

		 
		 
		local col = self.Electric and MRP.Color.Info or MRP.Color.Success

		Draw.Arc( cx, cy, r, ring, START, START + 360 * gauge.level,
			fade( gauge.level <= 0.2 and MRP.Color.Danger or col, alpha ) )

		if self.Electric then
			local Fuel = MRP_Glide.Fuel
			local missing = math.min( math.max( fuel.capacity - fuel.level, 0 ), credit )
			local secs = missing / math.max( fuel.capacity, 1 ) * Fuel.ChargeTime()

			Draw.Text( ( "%.0f %%" ):format( fuel.fraction * 100 ), MRP.Font.HudNumber,
				cx, cy - MRP.SH( 8 ), fade( MRP.Color.OverlayText, alpha ),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

			Draw.Text( fuel.fraction >= 0.999 and "Pleine" or ( "%d s" ):format( math.ceil( secs ) ),
				MRP.Font.HudText, cx, cy + MRP.SH( 16 ), fade( MRP.Color.OverlayMuted, alpha ),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		else
			Draw.Text( ( "%.0f" ):format( fuel.level ), MRP.Font.HudNumber,
				cx, cy - MRP.SH( 8 ), fade( MRP.Color.OverlayText, alpha ),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

			Draw.Text( ( "/ %.0f L" ):format( fuel.capacity ), MRP.Font.HudText,
				cx, cy + MRP.SH( 16 ), fade( MRP.Color.OverlayMuted, alpha ),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
	else
		gauge.level = 0

		Draw.Text( "Vise un véhicule", MRP.Font.HudText, cx, cy,
			fade( MRP.Color.OverlayMuted, alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end

	 
	 
	 
	local maxCredit = IsValid( pump ) and isfunction( pump.MaxCredit ) and pump:MaxCredit() or ( MRP_Glide.Fuel.MaxCredit or 200 )

	local outR = r + ring * 0.5 + MRP.SH( G.Gap )
	local outRing = MRP.SH( G.OuterRing )

	gauge.credit = MRP.Approach( gauge.credit,
		math.Clamp( credit / maxCredit, 0, 1 ), MRP.Speed.Base )

	Draw.Arc( cx, cy, outR, outRing, 0, 360, fade( MRP.Color.OverlayTrack, alpha * 0.7 ) )

	if gauge.credit > 0.001 then
		Draw.Arc( cx, cy, outR, outRing, START, START + 360 * gauge.credit,
			fade( MRP.Color.Primary, alpha ) )
	end

	 
	 
	local left = ( "%.0f %s restant%s" ):format( credit, self.Electric and "kWh" or "L", credit >= 2 and "s" or "" )

	Draw.Text( left, MRP.Font.HudText, cx, cy + outR + MRP.SH( 18 ),
		fade( credit >= 1 and MRP.Color.OverlayMuted or MRP.Color.Warning, alpha ),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

 
function SWEP:DoDrawCrosshair( x, y )
	local hit = self:FindVehicle()

	local size = MRP.SH( 6 )
	local col = hit and MRP.Color.Success or MRP.Alpha( MRP.Color.OverlayText, 160 )

	surface.SetDrawColor( col )
	surface.DrawLine( x - size, y, x + size, y )
	surface.DrawLine( x, y - size, x, y + size )

	return true
end

end

