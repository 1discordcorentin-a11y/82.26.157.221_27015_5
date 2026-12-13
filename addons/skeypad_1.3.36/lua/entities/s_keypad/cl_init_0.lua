-- oink.industries
-- lua source: addons/skeypad_1.3.36/lua/entities/s_keypad/cl_init.lua
include("shared.lua")

local keycardMat = Material("skeypad/mdl_keycard.png", "noclamp smooth")
local logo_col = Color(200,200,200)

local function drawHandeling(ent)
	if !sKeypad then return end
	
	if ent:GetBodygroup(2) == 0 then
		sKeypad.DrawKeypad(ent)
	end
	
	sKeypad.DrawScreen(ent)

	if ent:GetBodygroup(2) == 2 then
		local pos = ent:LocalToWorld(Vector(1.164121, 0.010070, -2.142578))
		local ang = ent:LocalToWorldAngles(Angle(90,0,0))
		local size = 158
	
		cam.Start3D2D(pos, ang, .03)
			surface.SetDrawColor(logo_col)
			surface.SetMaterial(keycardMat)
			surface.DrawTexturedRect(-(size * .5),-(size * .5),size,size)
		cam.End3D2D()
	end
end

function ENT:GetHoveredElement()
	return false
end

function ENT:Draw()
	if util.IsValidModel("models/sterling/stromic_skeypad.mdl") then
		self:DrawModel()
	else
		local pos, ang, mins, maxs = self:GetPos(), self:GetAngles(), self:OBBMins(), self:OBBMaxs()
		if !pos or !ang or !mins or !maxs then return end
		render.DrawBox(pos, ang, mins, maxs - Vector(.25,0,0), color_white)
	end

	drawHandeling(self)
end
