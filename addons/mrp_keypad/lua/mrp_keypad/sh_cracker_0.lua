-- oink.industries
-- lua source: addons/mrp_keypad/lua/mrp_keypad/sh_cracker.lua



















local K = MRP_Keypad

local MODEL = "models/modernlyrp/heist/cracker.mdl"

 
 
local DEPLOY_POS = Vector(1.4 + 3.3, 0, -2.4)
local DEPLOY_ANG = Angle(90, 0, 0)

 
local DRAW = { "CrackerObject", "DrawCracker", "DrawWorldModel", "GetViewModelPosition",
	"PreDrawViewModel", "PostDrawViewModel", "ViewModelDrawn", "OnRemove" }

local function ecran(self)
	if not self.IsCracking or not self.Finish then
		return "EN ATTENTE", MRP.Brand.Peach
	end

	local def = self.MRPCrackerDef
	local total = def and def.cracktime or 10
	local t = math.Clamp(1 - (self.Finish - CurTime()) / total, 0, 1)
	local col = t > 0.9 and MRP.Color.Success or (t > 0.3 and MRP.Color.Warning or MRP.Color.Danger)

	return "CRACKAGE " .. math.floor(t * 100) .. " %", col
end

 
function K.HabillerCrackers()
	local modele = weapons.GetStored("mrp_heist_cracker")
	if not modele or not (sKeypad and sKeypad.config and istable(sKeypad.config.keypads)) then return false end

	for _, def in pairs(sKeypad.config.keypads) do
		local w = isstring(def.classname) and weapons.GetStored(def.classname)

		if w and not w.MRPHabille then
			w.MRPHabille = true
			w.MRPCrackerDef = def
			w.ViewModel = modele.ViewModel
			w.WorldModel = MODEL
			w.UseHands = true
			w.ViewModelFOV = modele.ViewModelFOV

			if CLIENT then
				for _, k in ipairs(DRAW) do w[k] = modele[k] end
				w.CrackerScreen = ecran
			end
		end
	end

	local pose = scripted_ents.GetStored("s_deployable_cracker")
	pose = pose and pose.t

	if SERVER and pose and not pose.MRPHabille then
		pose.MRPHabille = true

		local init, setData = pose.Initialize, pose.setData

		function pose:Initialize()
			init(self)
			self:SetModel(MODEL)
			self:PhysicsInit(SOLID_VPHYSICS)

			local phys = self:GetPhysicsObject()
			if IsValid(phys) then phys:EnableMotion(false) end
		end

		function pose:setData(keypad, cracker)
			setData(self, keypad, cracker)

			if IsValid(keypad) then
				self:SetPos(keypad:LocalToWorld(DEPLOY_POS))
				self:SetAngles(keypad:LocalToWorldAngles(DEPLOY_ANG))
			end
		end
	end

	return true
end

function K.CrackersHabilles()
	if not weapons.GetStored("mrp_heist_cracker") then return true end

	for _, def in pairs(sKeypad and sKeypad.config and sKeypad.config.keypads or {}) do
		local w = isstring(def.classname) and weapons.GetStored(def.classname)
		if w and not w.MRPHabille then return false end
	end

	return true
end

