-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_digicode/shared.lua







ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Digicode de hangar"
ENT.Category = "Organisations"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.MRPHangarModel = "models/keypad/wall_keypad.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "ZoneCenter")
end

 
function ENT:ZoneRadius()
	return AptInst and AptInst.Cfg and AptInst.Cfg.ZoneRadius and AptInst.Cfg.ZoneRadius() or 26
end

