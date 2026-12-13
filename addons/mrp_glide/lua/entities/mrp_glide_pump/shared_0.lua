-- oink.industries
-- lua source: addons/mrp_glide/lua/entities/mrp_glide_pump/shared.lua
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pompe à carburant"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = true
ENT.AdminOnly = true

 
 
 
 
 
 
ENT.Model = "models/seven_eleven/pump.mdl"
ENT.FallbackModel = "models/props_wasteland/gaspump001a.mdl"

 
 
ENT.HoseLength = 400

 
 
 
ENT.Flow = 3.5

 
 
 
 
 
 
 

 
 
ENT.IsMRPFuelStation = true

 
 
ENT.Electric = false

 
ENT.Tool = "mrp_glide_nozzle"

ENT.Icon = "gauge"
ENT.HoseWidth = 2

 
 
ENT.SoundTake = "physics/metal/metal_canister_impact_soft2.wav"
ENT.SoundReturn = "physics/metal/metal_canister_impact_soft1.wav"
ENT.SoundLoop = "modernlyrp/vehicle/fuel_fill_loop_01.wav"
ENT.SoundDone = nil

 
 
ENT.Words = {
	busy = "Quelqu'un tient déjà le pistolet.",
	take = "Vise le véhicule et maintiens le clic gauche.",
	near = "Approche-toi de la pompe.",
	no_vehicle = "Gare ton véhicule près de la pompe, ou viens avec ton jerrycan : le prix du litre dépend du véhicule.",
	full_credit = "La pompe a déjà tout le crédit qu'elle peut tenir.",
	far = "Le véhicule est trop loin de la pompe.",
	engine = "Coupe le moteur avant de faire le plein.",
	exempt = "Ce véhicule ne prend pas de carburant.",
	wrong = "Ce véhicule est électrique : recharge-le à une borne.",
	full = "Le réservoir est plein.",
	empty = "Plus de crédit. Achète du carburant sur la pompe.",
	stretched = "Le tuyau s'est détendu.",
	plate_free = "{touche:+use} pour acheter du carburant",
	plate_mine = "Tu tiens le pistolet",
	slider = "Litres à acheter",
	grab = "Prendre le pistolet",
	hang = "Raccrocher le pistolet",
}

 
function ENT:Unit()
	return MRP_Glide.Fuel.Unit( self.Electric )
end

 
function ENT:UnitPrice( veh )
	local Fuel = MRP_Glide.Fuel
	return Fuel.UnitPrice( self.Electric, IsValid( veh ) and Fuel.MultOf( veh ) or 1 )
end

 
 
 
 
 
 
 
 
function ENT:NearestVehicle()
	local Fuel = MRP_Glide.Fuel

	if not Fuel.Nearest then return nil end

	return ( Fuel.Nearest( self:GetPos(), self.HoseLength, self.Electric ) )
end

function ENT:MaxCredit()
	local Fuel = MRP_Glide.Fuel
	return self.Electric and Fuel.MaxCreditKWh or ( Fuel.MaxCredit or 200 )
end

function ENT:MaxPurchase()
	local Fuel = MRP_Glide.Fuel
	return self.Electric and Fuel.MaxPurchaseKWh or ( Fuel.MaxPurchase or 100 )
end

function ENT:SetupDataTables()
	 
	 
	self:NetworkVar( "Entity", 0, "Holder" )

	 
	 
	 
	 
	self:NetworkVar( "Float", 0, "Credit" )

	 
	 
	self:NetworkVar( "Entity", 1, "Target" )
end

 
 
 
 
ENT.NetMenu = "mrp_glide.PumpMenu"
ENT.NetBuy = "mrp_glide.PumpBuy"
ENT.NetNozzle = "mrp_glide.PumpNozzle"

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
function ENT:HosePos( target )
	local mins, maxs = self:OBBMins(), self:OBBMaxs()

	 
	 
	local z = mins.z + ( maxs.z - mins.z ) * 0.6
	local side = maxs.y * 0.95

	if isvector( target ) or IsValid( target ) then
		local pos = isvector( target ) and target or target:GetPos()
		if self:WorldToLocal( pos ).y < 0 then side = -side end
	end

	return self:LocalToWorld( Vector( 0, side, z ) )
end

