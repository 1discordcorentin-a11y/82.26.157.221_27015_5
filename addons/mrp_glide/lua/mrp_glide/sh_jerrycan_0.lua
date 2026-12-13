-- oink.industries
-- lua source: addons/mrp_glide/lua/mrp_glide/sh_jerrycan.lua
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Glide = MRP_Glide or {}
local GL = MRP_Glide

GL.Jerrycan = GL.Jerrycan or {}
local J = GL.Jerrycan

J.Class = "mrp_glide_jerrycan"

 
J.Default = {
	capacity = 20,     
	pour = 2,          
	reach = 110,       
}

local function setting( key, default )
	local S = MRP and MRP.Settings
	local v = S and S.Get and S.Get( "mrp_glide", key )
	return isnumber( v ) and v or default
end

 
function J.Capacity()
	return math.max( setting( "can_capacity", J.Default.capacity ), 1 )
end

 
function J.PourRate()
	return math.max( setting( "can_pour", J.Default.pour ), 0.1 )
end

function J.Reach()
	return J.Default.reach
end

 
 
 
function J.Target( ply )
	if not IsValid( ply ) then return nil end

	local tr = util.TraceLine( {
		start = ply:EyePos(),
		endpos = ply:EyePos() + ply:GetAimVector() * J.Reach(),
		filter = ply,
		mask = MASK_SOLID,
	} )

	local ent = tr.Entity
	if not IsValid( ent ) then return nil end

	if ent.IsMRPFuelStation then return ent, "station" end

	local Fuel = GL.Fuel
	local veh = Fuel and Fuel.Served and Fuel.Served( ent )

	if IsValid( veh ) then return veh, "vehicle" end
end

 
 
 

if MRP and MRP.Settings and MRP.Settings.Register then
	local S = MRP.Settings

	S.Section( "mrp_glide", "jerrycan", "Jerrycan",
		"Il se remplit à la pompe (on achète du carburant, puis on vise la pompe et on maintient le clic) et se vide "
		.. "dans un véhicule, moteur coupé. Il se vend chez l'épicier : son prix se règle dans le catalogue." )

	S.Register( "mrp_glide", {
		key = "can_capacity", type = "number", default = J.Default.capacity,
		min = 5, max = 100, decimals = 0, suffix = " L",
		label = "Contenance",
		help = "Les litres qu'il emporte, au prix plancher. Un véhicule plus cher en boit plus par litre versé, "
			.. "comme à la pompe : 20 L remplissent 20 L d'une citadine, 5 L d'un véhicule d'indice 4.",
	} )

	S.Register( "mrp_glide", {
		key = "can_pour", type = "number", default = J.Default.pour,
		min = 0.2, max = 20, decimals = 1, suffix = " L/s",
		label = "Débit du versement",
		help = "Ce qui coule du jerrycan dans le réservoir chaque seconde où l'on tient le clic. La pompe, elle, "
			.. "remplit le jerrycan à son propre débit.",
	} )
end

