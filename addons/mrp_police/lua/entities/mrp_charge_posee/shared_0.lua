-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_charge_posee/shared.lua








ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Charge de brèche"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.MRPModele = "models/jqueary/objects/phone_c4.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "Debut")
	self:NetworkVar("Float", 1, "Boum")
end

 
function ENT:Avance()
	local debut, boum = self:GetDebut(), self:GetBoum()
	if boum <= debut then return 0 end

	return math.Clamp((CurTime() - debut) / (boum - debut), 0, 1)
end

