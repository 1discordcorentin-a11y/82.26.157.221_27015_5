-- oink.industries
-- lua source: addons/mrp_classement/lua/entities/mrp_classement_ecran/cl_init.lua
include("shared.lua")











 
local matiere

local function vec(c, k)
	k = k or 1

	return ("[%.3f %.3f %.3f]"):format(c.r / 255 * k, c.g / 255 * k, c.b / 255 * k)
end

local function cadre()
	if matiere ~= nil then return matiere end

	local peche = MRP and MRP.Brand and MRP.Brand.Peach

	if not peche then return nil end

	 
	 
	matiere = CreateMaterial("mrp_classement_cadre_peche2", "VertexLitGeneric", {
		["$basetexture"] = "models/debug/debugwhite",
		["$bumpmap"] = "dev/flat_normal",
		["$color2"] = vec(peche, 2.6),
		["$phong"] = 1,
		["$phongboost"] = 1.5,
		["$phongexponent"] = 12,
		["$phongtint"] = vec(peche),
		["$phongfresnelranges"] = "[0.3 0.6 1]",
		["$surfaceprop"] = "plastic",
		["$model"] = 1,
	})

	return matiere
end

function ENT:Initialize()
	self:DrawShadow(false)
end

function ENT:Draw()
	local mat = cadre()

	if mat and not mat:IsError() then
		render.MaterialOverride(mat)
		self:DrawModel()
		render.MaterialOverride()
	end

	if MRP and MRP.Screen and MRP_Classement and MRP_Classement.DrawEcran then
		MRP_Classement.DrawEcran(self)
	end
end

