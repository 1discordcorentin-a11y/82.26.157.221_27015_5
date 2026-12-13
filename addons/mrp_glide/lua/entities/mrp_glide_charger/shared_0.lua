-- oink.industries
-- lua source: addons/mrp_glide/lua/entities/mrp_glide_charger/shared.lua
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local BaseClass = baseclass.Get( "mrp_glide_pump" )

ENT.Type = "anim"
ENT.Base = "mrp_glide_pump"
ENT.PrintName = "Borne de recharge"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = true
ENT.AdminOnly = true

 
 
ENT.Model = "models/modernlyrp/glide/borne_recharge.mdl"
ENT.FallbackModel = "models/seven_eleven/pump.mdl"

ENT.Electric = true
ENT.Tool = "mrp_glide_plug"
ENT.Icon = "gauge"

 
 
ENT.HoseLength = 260
ENT.HoseWidth = 3.4

 
 
 
ENT.SoundTake = "modernlyrp/glide/prise_clac_01.ogg"
ENT.SoundReturn = "modernlyrp/glide/prise_clac_01.ogg"
ENT.SoundLoop = "modernlyrp/glide/recharge_loop_01.wav"
ENT.SoundDone = "modernlyrp/hangar/bip_01.ogg"
ENT.SoundLoopVolume = 0.45

ENT.Words = {
	busy = "Quelqu'un tient déjà la prise.",
	take = "Vise le véhicule et maintiens le clic gauche.",
	near = "Approche-toi de la borne.",
	no_vehicle = "Gare ton véhicule électrique près de la borne : le prix du kWh dépend du véhicule.",
	full_credit = "La borne a déjà tout le crédit qu'elle peut tenir.",
	far = "Le véhicule est trop loin de la borne.",
	engine = "Coupe le moteur avant de recharger.",
	exempt = "Ce véhicule ne se recharge pas.",
	wrong = "Ce véhicule roule à l'essence : fais le plein à la pompe.",
	full = "La batterie est pleine.",
	empty = "Plus de crédit. Achète de l'électricité sur la borne.",
	stretched = "Le câble s'est détendu.",
	plate_free = "{touche:+use} pour acheter de l'électricité",
	plate_mine = "Tu tiens la prise",
	slider = "kWh à acheter",
	grab = "Prendre la prise",
	hang = "Raccrocher la prise",
}

 
 
ENT.SkinFree, ENT.SkinCharging, ENT.SkinTaken = 0, 1, 2

 
 
local OUTLET = Vector( 0, 15.8, 86 )

function ENT:HosePos( target )
	if self:GetModel() ~= self.Model then
		return BaseClass.HosePos( self, target )
	end

	return self:LocalToWorld( OUTLET )
end

 
function ENT:FlowRate( state )
	local Fuel = MRP_Glide.Fuel
	return state.profile.capacity / Fuel.ChargeTime()
end

 
function ENT:PlayDone()
	self:EmitSound( self.SoundDone, 62, 105, 0.8 )

	timer.Simple( 0.22, function()
		if IsValid( self ) then self:EmitSound( self.SoundDone, 62, 105, 0.8 ) end
	end )
end

