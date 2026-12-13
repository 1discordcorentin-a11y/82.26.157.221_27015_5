-- oink.industries
-- lua source: addons/mrp_deratiseur/lua/entities/mrp_deratiseur_piege/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Piège à nuisibles"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Sprung")

	 
	if SERVER then
		self:NetworkVarNotify("Sprung", function(ent, _, _, sprung)
			local bg = ent:FindBodygroupByName("etat")
			if bg and bg >= 0 then ent:SetBodygroup(bg, sprung and 1 or 0) end
		end)
	end
end

