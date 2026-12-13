-- oink.industries
-- lua source: addons/mrp_glide/lua/mrp_glide/sh_fuel.lua
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Glide = MRP_Glide or {}
local GL = MRP_Glide

GL.Fuel = GL.Fuel or {}
local Fuel = GL.Fuel

 
 
 
 
 
Fuel.PricePerLitre = 20

 
 
 
 
 
 
 
 
Fuel.MaxCredit = 200

 
 
 
 
 
 
Fuel.MaxPurchase = 100

 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
Fuel.RefValue = 60000
Fuel.MaxMult = 15

 
 
 
Fuel.PricePerKWh = 12

 
 
Fuel.KWhPerMass = 0.075

 
 
Fuel.MaxCreditKWh = 250
Fuel.MaxPurchaseKWh = 125

 
 
Fuel.ChargeSeconds = 30

Fuel.Default = {
	 
	 
	capacity = 55,

	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	autonomy = 25 * 60,

	 
	 
	 
	idleShare = 0.12,

	 
	loadBonus = 0.8,
}

 
 
 

 
 
 
 
 
 
 
 
 
function Fuel.Capacity( mass, electric )
	mass = tonumber( mass ) or 0

	if electric then
		if mass <= 0 then return math.Round( Fuel.Default.capacity * Fuel.KWhPerMass / 0.06 ) end
		return math.Clamp( math.Round( mass * Fuel.KWhPerMass ), 10, 175 )
	end

	if mass <= 0 then return Fuel.Default.capacity end

	return math.Clamp( math.Round( mass * 0.06 ), 8, 140 )
end

 
 
 
 
 
 
function Fuel.Profile( mass, electric )
	local p = table.Copy( Fuel.Default )
	p.autonomy = nil
	p.electric = electric == true
	p.capacity = Fuel.Capacity( mass, p.electric )
	return p
end

 
 
 

local function setting( key, default )
	local S = MRP and MRP.Settings
	local v = S and S.Get and S.Get( "mrp_glide", key )
	return isnumber( v ) and v or default
end

 
 
Fuel.NW_ELECTRIC = "MRPElectric"

function Fuel.IsElectric( veh )
	if not IsValid( veh ) then return false end
	if SERVER then return veh.MRPElectric == true end
	return veh:GetNW2Bool( Fuel.NW_ELECTRIC, false )
end

 
function Fuel.Autonomy( electric )
	local minutes = setting( electric and "ev_minutes" or "fuel_minutes", Fuel.Default.autonomy / 60 )
	return math.max( minutes, 1 ) * 60
end

 
 
function Fuel.UnitPrice( electric, mult )
	local base = electric and setting( "ev_price", Fuel.PricePerKWh ) or setting( "fuel_price", Fuel.PricePerLitre )
	return base * math.max( tonumber( mult ) or 1, 1 )
end

 
 
 

 
 
 
 
 
 
 
 
 
function Fuel.Mult( value, capacity, electric )
	value = tonumber( value )
	if not value or value <= 0 then return 1 end

	local ref = math.max( setting( "fuel_ref_value", Fuel.RefValue ), 1 )
	local max = math.max( setting( "fuel_mult_max", Fuel.MaxMult ), 1 )
	local cap = math.max( tonumber( capacity ) or 0, 1 )

	local mult = 1 + ( math.sqrt( math.max( value, ref ) / ref ) - 1 ) * Fuel.Capacity( 0, electric ) / cap

	return math.Clamp( mult, 1, max )
end

 
 
Fuel.NW_MULT = "MRPFuelMult"

 
 
if CLIENT then
	function Fuel.MultOf( veh )
		if not IsValid( veh ) then return 1 end
		return math.max( veh:GetNW2Float( Fuel.NW_MULT, 1 ), 1 )
	end
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local function vehicleType( veh )
	local kind = veh.VehicleType
	return isnumber( kind ) and kind or 0
end

 
function Fuel.Motorized( veh )
	if not ( IsValid( veh ) and veh.IsGlideVehicle ) then return false end

	local undefined = Glide and Glide.VEHICLE_TYPE and Glide.VEHICLE_TYPE.UNDEFINED or 0

	return vehicleType( veh ) ~= undefined
end

 
function Fuel.IsTrailer( veh )
	return IsValid( veh ) and veh.IsGlideVehicle == true and not Fuel.Motorized( veh )
end

 
 
 
 
function Fuel.TractorOf( trailer, depth )
	if not Fuel.IsTrailer( trailer ) then return nil end
	if isfunction( trailer.GetIsAttached ) and not trailer:GetIsAttached() then return nil end

	 
	 
	 
	local plug

	for _, s in ipairs( trailer.Sockets or {} ) do
		if istable( s ) and not s.isReceptacle and isvector( s.offset ) then plug = s.offset break end
	end

	if not plug then plug = Vector( trailer:OBBMaxs().x, 0, 0 ) end

	local at = trailer:LocalToWorld( plug )
	local best, bestD = nil, 96 * 96

	for _, veh in MRP.EachWith( "IsGlideVehicle" ) do
		if veh ~= trailer then
			local d = veh:NearestPoint( at ):DistToSqr( at )

			if d < bestD then best, bestD = veh, d end
		end
	end

	 
	if Fuel.IsTrailer( best ) and ( depth or 0 ) < 3 then return Fuel.TractorOf( best, ( depth or 0 ) + 1 ) end

	return Fuel.Motorized( best ) and best or nil
end

 
 
function Fuel.Served( ent, depth )
	if not IsValid( ent ) or ( depth or 0 ) > 3 then return nil end

	if ent.IsGlideVehicle then
		if Fuel.Motorized( ent ) then return ent end

		return Fuel.TractorOf( ent )
	end

	local parent = ent:GetParent()

	if IsValid( parent ) then return Fuel.Served( parent, ( depth or 0 ) + 1 ) end
end

 
 
 
local function near( veh, pos, maxDist )
	local r = maxDist + veh:BoundingRadius()

	return veh:GetPos():DistToSqr( pos ) <= r * r
end

 
 
function Fuel.Reach( veh, pos, maxDist )
	if not IsValid( veh ) then return math.huge end

	maxDist = maxDist or 2000

	local best = veh:NearestPoint( pos ):Distance( pos )

	for _, other in MRP.EachWith( "IsGlideVehicle" ) do
		if other ~= veh and Fuel.IsTrailer( other ) and near( other, pos, maxDist )
			and Fuel.TractorOf( other ) == veh then
			best = math.min( best, other:NearestPoint( pos ):Distance( pos ) )
		end
	end

	return best
end

 
 
 
function Fuel.Nearest( pos, maxDist, electric )
	local best, bestD

	for _, veh in MRP.EachWith( "IsGlideVehicle" ) do
		if near( veh, pos, maxDist ) then
			local target = Fuel.Motorized( veh ) and veh or Fuel.TractorOf( veh )

			if target and Fuel.IsElectric( target ) == ( electric == true ) then
				local d = veh:NearestPoint( pos ):Distance( pos )

				if d <= maxDist and ( not bestD or d < bestD ) then best, bestD = target, d end
			end
		end
	end

	return best, bestD
end

 
function Fuel.ChargeTime()
	return math.max( setting( "ev_seconds", Fuel.ChargeSeconds ), 1 )
end

 
function Fuel.Unit( electric )
	return electric and "kWh" or "L"
end

 
 
 

 
 
 
 
 
 
 
function Fuel.Load( throttle, rpmFraction )
	throttle = math.Clamp( tonumber( throttle ) or 0, 0, 1 )
	rpmFraction = math.Clamp( tonumber( rpmFraction ) or 0, 0, 1 )

	return throttle * ( 0.35 + 0.65 * rpmFraction )
end

 
 
function Fuel.Rate( profile, running, load )
	if not running then return 0 end

	profile = profile or Fuel.Default

	local autonomy = profile.autonomy or Fuel.Autonomy( profile.electric )
	if autonomy <= 0 then return 0 end

	local capacity = profile.capacity or Fuel.Default.capacity
	local idle = profile.idleShare or Fuel.Default.idleShare
	local bonus = profile.loadBonus or Fuel.Default.loadBonus

	local factor = idle + ( 1 - idle + bonus ) * math.Clamp( load or 0, 0, 1 )

	return capacity * factor / autonomy
end

 
 
 
 
 
 
function Fuel.Burn( profile, dt, state )
	profile = profile or Fuel.Default
	state = state or { level = profile.capacity }
	dt = math.max( tonumber( dt ) or 0, 0 )

	local capacity = profile.capacity or Fuel.Default.capacity
	local before = math.Clamp( tonumber( state.level ) or 0, 0, capacity )

	local used = Fuel.Rate( profile, state.running, state.load ) * dt
	local after = math.Clamp( before - used, 0, capacity )

	state.level = after

	return state, before - after, ( before > 0 and after <= 0 )
end

 
 
 

 
 
function Fuel.Price( litres, electric, mult )
	return math.max( tonumber( litres ) or 0, 0 ) * Fuel.UnitPrice( electric, mult )
end

 
function Fuel.Affordable( money, electric, mult )
	local price = Fuel.UnitPrice( electric, mult )
	if price <= 0 then return 0 end
	return math.max( tonumber( money ) or 0, 0 ) / price
end

 
function Fuel.Missing( profile, level )
	local capacity = ( profile or Fuel.Default ).capacity or Fuel.Default.capacity
	return math.max( capacity - ( tonumber( level ) or 0 ), 0 )
end

 
 
 

 
 
 
Fuel.NW_LEVEL = "MRPFuel"
Fuel.NW_CAPACITY = "MRPFuelMax"

 
 
 
 
 
 
 
 
 
 
function Fuel.Read( veh )
	if not IsValid( veh ) then return nil end

	local capacity, level, electric

	if SERVER then
		local state = veh.mrpGlideFuel
		if not state then return nil end

		capacity = state.profile.capacity
		level = state.level
		electric = state.profile.electric == true
	else
		capacity = veh:GetNW2Float( Fuel.NW_CAPACITY, 0 )
		if capacity <= 0 then return nil end

		level = veh:GetNW2Float( Fuel.NW_LEVEL, 0 )
		electric = veh:GetNW2Bool( Fuel.NW_ELECTRIC, false )
	end

	if not capacity or capacity <= 0 then return nil end

	level = math.Clamp( level or 0, 0, capacity )

	 
	 
	local profile = table.Copy( Fuel.Default )
	profile.autonomy = nil
	profile.capacity = capacity
	profile.electric = electric

	return {
		level = level,
		capacity = capacity,
		fraction = level / capacity,
		 
		electric = electric,
		 
		 
		 
		range = Fuel.Range( profile, level, 0.5 ),
		 
		 
		refill = Fuel.Price( Fuel.Missing( profile, level ), electric, Fuel.MultOf and Fuel.MultOf( veh ) or 1 ),
	}
end

 
 
 
function Fuel.Range( profile, level, load )
	local rate = Fuel.Rate( profile, true, load or 0.5 )
	if rate <= 0 then return math.huge end

	return math.max( tonumber( level ) or 0, 0 ) / rate
end

 
 
 
 
 
 
 
 
 
 
if MRP and MRP.Settings and MRP.Settings.PoseButton then
	local S = MRP.Settings

	S.Addon( "mrp_glide", "Véhicules",
		"Les pompes à carburant et les bornes de recharge de la map, leurs prix, et le calage du moteur au choc.", "gauge" )

	S.PoseButton( "mrp_glide",
		"Les pompes et les bornes de recharge se posent, se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}), "
		.. "enregistrées pour cette map à chaque geste. Les commandes mrp_glide_pump_* restent en secours." )

	S.Section( "mrp_glide", "energie", "Carburant et recharge",
		"Ce que coûte le plein, et combien de temps il tient. Un véhicule électrique se recharge à la borne, "
		.. "les autres font le plein à la pompe ; il se règle par modèle dans l'atelier (Moteur)." )

	S.Register( "mrp_glide", {
		key = "fuel_price", type = "number", default = Fuel.PricePerLitre,
		min = 1, max = 500, decimals = 0, suffix = " $/L",
		label = "Prix du litre (plancher)",
		help = "Ce que coûte un litre pour un véhicule bon marché. Une berline emporte une cinquantaine de litres. "
			.. "Un véhicule plus cher paie son litre davantage (indice de carburant, ci-dessous).",
	} )

	S.Register( "mrp_glide", {
		key = "fuel_ref_value", type = "number", default = Fuel.RefValue,
		min = 1000, max = 50000000, decimals = 0, suffix = " $",
		label = "Indice de carburant : prix de référence",
		help = "Jusqu'à ce prix de concession, un véhicule paie le plancher. Au-delà, l'heure de conduite coûte "
			.. "en plus environ 2 600 $ × (racine(prix / référence) - 1) : 4 fois le prix de référence, +2 600 $ "
			.. "de l'heure ; 100 fois, +23 800 $. Vaut aussi pour la borne. Les véhicules de service paient le plancher.",
	} )

	S.Register( "mrp_glide", {
		key = "fuel_mult_max", type = "number", default = Fuel.MaxMult,
		min = 1, max = 50, decimals = 1, suffix = " ×",
		label = "Indice de carburant : plafond",
		help = "Le prix du litre (ou du kWh) ne dépasse jamais le plancher multiplié par ce nombre. 1 : un seul prix pour tous.",
	} )

	S.Register( "mrp_glide", {
		key = "fuel_minutes", type = "number", default = Fuel.Default.autonomy / 60,
		min = 5, max = 180, decimals = 0, suffix = " min",
		label = "Autonomie d'un plein",
		help = "Minutes de conduite soutenue avant la panne sèche, quel que soit le véhicule. "
			.. "Au ralenti, à l'arrêt, il ne coule presque rien.",
	} )

	S.Register( "mrp_glide", {
		key = "ev_price", type = "number", default = Fuel.PricePerKWh,
		min = 1, max = 500, decimals = 0, suffix = " $/kWh",
		label = "Prix du kWh",
		help = "Ce que coûte un kWh à la borne. Une berline électrique emporte une soixantaine de kWh : "
			.. "à 12 $, l'heure de conduite coûte un quart de moins qu'à l'essence à 20 $.",
	} )

	S.Register( "mrp_glide", {
		key = "ev_minutes", type = "number", default = Fuel.Default.autonomy / 60,
		min = 5, max = 180, decimals = 0, suffix = " min",
		label = "Autonomie d'une batterie pleine",
		help = "Minutes de conduite soutenue avant la batterie à plat.",
	} )

	S.Register( "mrp_glide", {
		key = "ev_seconds", type = "number", default = Fuel.ChargeSeconds,
		min = 5, max = 600, decimals = 0, suffix = " s",
		label = "Durée d'une recharge complète",
		help = "Le temps qu'il faut, prise tenue sur le véhicule, pour aller de 0 à 100 %, quelle que soit la batterie.",
	} )
end

