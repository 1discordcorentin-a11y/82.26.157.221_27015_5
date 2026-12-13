-- oink.industries
-- lua source: addons/mrp_saisons/lua/entities/mrp_boule_neige_proj/cl_init.lua
include("shared.lua")

local SNOW

function ENT:Draw()
	SNOW = SNOW or CreateMaterial("mrp_saisons_boule", "VertexLitGeneric", {
		["$basetexture"] = "nature/snowfloor002a",
		["$model"] = 1,
	})

	render.MaterialOverride(SNOW)
	self:DrawModel()
	render.MaterialOverride()
end

