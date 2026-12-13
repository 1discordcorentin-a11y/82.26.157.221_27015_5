-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/entities/ent_molotovnade/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Molotov"
ENT.Spawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "BurnEnd")
end

