-- oink.industries
-- lua source: addons/mrp_radio/lua/entities/mrp_radio_poste/shared.lua












ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Poste de radio"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:Station() return self:GetNW2String("MRPRadio", "") end
function ENT:Range() return self:GetNW2Int("MRPRadioRange", 600) end

