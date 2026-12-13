-- oink.industries
-- lua source: addons/mrp_glide/lua/entities/mrp_glide_charger/cl_init.lua
include( "shared.lua" )

 
 
 
 
 
 

local BaseClass = baseclass.Get( "mrp_glide_pump" )
local S = MRP.Screen

 
 
 

 
 
local function nearestCar( station )
	 
	if station.NearestVehicle and MRP_Glide.Fuel.Nearest then return station:NearestVehicle() end

	local Fuel = MRP_Glide.Fuel
	local pos = station:GetPos()
	local best, bestD = nil, station.HoseLength ^ 2

	for _, veh in MRP.EachWith( "IsGlideVehicle" ) do
		if Fuel.IsElectric( veh ) then
			local d = veh:GetPos():DistToSqr( pos )
			if d < bestD then best, bestD = veh, d end
		end
	end

	return best
end

 
function ENT:MenuHint( kwh )
	local veh = nearestCar( self )
	local fuel = IsValid( veh ) and MRP_Glide.Fuel.Read( veh ) or nil

	if not fuel then return "Gare un véhicule électrique à côté pour voir ce que ça représente." end

	local missing = math.max( fuel.capacity - fuel.level, 0 )

	if missing < 0.5 then
		return ( "%s : batterie pleine" ):format( veh.PrintName or "Ton véhicule" )
	end

	local gain = math.min( kwh, missing ) / fuel.capacity * 100

	return ( "%s : %d %% → %d %%" ):format( veh.PrintName or "Ton véhicule",
		math.floor( fuel.fraction * 100 ), math.floor( fuel.fraction * 100 + gain ) )
end

 
 
 
 
 
 
 
 
 

local SURFS = {
	{ origin = Vector( 10.53, -9.5, 75.725 ), right = Vector( 0, 1, 0 ), down = Vector( 0, 0, -1 ), width = 19, height = 14.25 },
	{ origin = Vector( -10.53, 9.5, 75.725 ), right = Vector( 0, -1, 0 ), down = Vector( 0, 0, -1 ), width = 19, height = 14.25 },
}
local W = 480
local H = math.floor( W * 14.25 / 19 )

local function money( v )
	return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney( v ) or ( v .. " $" )
end

local function paint( ent, tier )
	S.Begin( ent, nil, nil, tier )

	local Fuel = MRP_Glide.Fuel
	local Col = S.Col
	local target = ent:GetTarget()
	local holder = ent:GetHolder()
	local fuel = IsValid( target ) and Fuel.Read( target ) or nil

	local state, tone
	if fuel then
		state, tone = "En charge", MRP.Color.Info
	elseif IsValid( holder ) then
		state, tone = "Prise décrochée", MRP.Color.Warning
	else
		state, tone = "Libre", MRP.Color.Success
	end

	S.Rect( 0, 0, W, H, MRP.Radius.None, Col( "Bg" ) )
	S.Rect( 0, 0, W, 6, MRP.Radius.None, tone )

	S.Text( "Recharge", MRP.Font.Title, 24, 34, Col( "Text" ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	S.Text( state, MRP.Font.BodyStrong, W - 24, 34, tone, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )

	if fuel then
		 
		local pct = math.floor( fuel.fraction * 100 )
		local credit = ent:GetCredit() / Fuel.MultOf( target )
		local missing = math.min( math.max( fuel.capacity - fuel.level, 0 ), credit )
		local secs = math.ceil( missing / math.max( fuel.capacity, 1 ) * Fuel.ChargeTime() )

		S.Text( pct .. " %", MRP.Font.Display, W / 2, 128, Col( "Text" ),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		S.Bar( 24, 192, W - 48, 16, fuel.fraction, MRP.Grad.Ruban )
		S.Text( fuel.fraction >= 0.999 and "Batterie pleine" or ( "Encore %d s" ):format( secs ),
			MRP.Font.H3, W / 2, 238, Col( "Soft" ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		S.Text( S.Fit( target.PrintName or "", MRP.Font.Small, W - 48 ), MRP.Font.Small, W / 2, 270,
			Col( "Muted" ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	elseif IsValid( holder ) then
		S.Wrap( "Vise la trappe du véhicule et maintiens le clic gauche. Moteur coupé.",
			MRP.Font.Body, 24, 96, W - 48, Col( "Soft" ), 4 )
	else
		S.Wrap( ( "Appuie sur %s pour acheter de l'électricité, puis prends la prise." ):format( MRP.Keys.Bind( "+use" ) ),
			MRP.Font.Body, 24, 96, W - 48, Col( "Soft" ), 4 )
	end

	 
	S.Rect( 0, H - 56, W, 1, MRP.Radius.None, Col( "Track" ) )
	 
	 
	local mult = IsValid( target ) and Fuel.MultOf( target ) or 1

	S.Text( ( "%.0f kWh en réserve" ):format( ent:GetCredit() / mult ), MRP.Font.Small, 24, H - 28,
		Col( "Muted" ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	S.Text( ( IsValid( target ) and "%s le kWh" or "Dès %s le kWh" ):format( money( math.Round( ent:UnitPrice( target ) ) ) ), MRP.Font.Small, W - 24, H - 28,
		Col( "Muted" ), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )

	S.End()
end

function ENT:Draw()
	BaseClass.Draw( self )

	 
	if self:GetModel() ~= self.Model then return end

	local eye = EyePos()
	if eye:DistToSqr( self:GetPos() ) > MRP.Device.DrawDist ^ 2 then return end

	for _, surf in ipairs( SURFS ) do
		local o, ang, right, _, normal = S.Place( self, surf )

		if ( eye - o ):Dot( normal ) > 0 then
			local tier = S.Resolution and S.Resolution( self, o, right, surf.width, W ) or 1

			cam.Start3D2D( o, ang, S.Scale( surf.width, W, tier ) )
				paint( self, tier )
			cam.End3D2D()
		end
	end
end

 
 
 
 
 
 

