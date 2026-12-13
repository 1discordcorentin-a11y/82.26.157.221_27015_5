-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/sh_models.lua



















MRP_Bank.CanvasW, MRP_Bank.CanvasH = 640, 786     
MRP_Bank.KeypadW, MRP_Bank.KeypadH = 356, 294




















local SCREEN_DOWN = Vector(4.49, 0, -21.14):GetNormalized()
local SCREEN_NORMAL = SCREEN_DOWN:Cross(Vector(0, 1, 0))
local PAD_DOWN = Vector(4.38, 0, -1.42):GetNormalized()
local PAD_NORMAL = PAD_DOWN:Cross(Vector(0, 1, 0))

MRP_Bank.Models = {
	["models/sculpted_atm/sculpted_atm.mdl"] = {
		screen = {
			 
			 
			origin = Vector(5.32, -8.75, 68.24) + SCREEN_DOWN * 0.1 + SCREEN_NORMAL * 0.04,
			right = Vector(0, 1, 0),
			down = SCREEN_DOWN,
			width = 17.5,
		},
		keypad = {
			 
			origin = Vector(9.62, -3.56, 39.40) + PAD_NORMAL * 0.12,
			right = Vector(0, 1, 0),
			down = PAD_DOWN,
			width = 7.12,
			physical = true,
			 
			pitchX = 92.75, pitchY = 76.75, keyW = 78.5, keyH = 63,
		},
		cash = Vector(16.2, 0, 28),
		card = Vector(11.85, 5.8, 45.05),
		 
		 
		 
		view = {
			screen = { target = Vector(7.57, 0, 57.67), height = 23.5, pitch = 12 },
			keypad = { target = Vector(10, 0, 51.5), height = 36, pitch = 34 },
		},
	},
}

MRP_Bank.DefaultModel = "models/sculpted_atm/sculpted_atm.mdl"

function MRP_Bank.ModelDef(model)
	return MRP_Bank.Models[model or ""] or MRP_Bank.Models[MRP_Bank.DefaultModel]
end

 
 
 
 
 
 
 
 
 
 
 
 
function MRP_Bank.Surface(ent, surf, canvasW)
	local pos, ang = ent:GetPos(), ent:GetAngles()

	local right = LocalToWorld(surf.right, angle_zero, vector_origin, ang)
	local down = LocalToWorld(surf.down, angle_zero, vector_origin, ang)
	local normal = down:Cross(right)
	normal:Normalize()

	local origin = LocalToWorld(surf.origin, angle_zero, pos, ang)
	local drawAng = right:AngleEx(normal)

	return origin, drawAng, surf.width / canvasW, right, down, normal
end

 
function MRP_Bank.ModelPoint(ent, localPos)
	return LocalToWorld(localPos, angle_zero, ent:GetPos(), ent:GetAngles())
end

