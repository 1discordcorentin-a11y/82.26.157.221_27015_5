-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/entities/mw2tfa_warhead/shared.lua
 
 
 
 
ENT.Base = "base_entity"
ENT.Type = "anim"

ENT.Spawnable = false
ENT.AdminOnly = false

ENT.DefaultModel = "models/zeron/projectile_rpapa7_missile.mdl"

game.AddParticles("particles/explosion_fx_ins.pcf")
game.AddParticles("particles/ins_rockettrail.pcf")
PrecacheParticleSystem("rockettrail")
PrecacheParticleSystem("Generic_explo_vhigh")

function ENT:SetupDataTables()
	 
	 
	self:NetworkVar("Bool", 0, "Exploded")
end

