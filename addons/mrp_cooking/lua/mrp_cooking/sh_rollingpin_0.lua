-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/sh_rollingpin.lua


















local C = MRP_Cooking

C.PinClass = "mrp_cooking_rouleau"
C.PinModel = C.Kit("rouleau")

if SERVER then util.PrecacheModel(C.PinModel) end

local SWEP = { Primary = {}, Secondary = {} }

SWEP.PrintName = "Rouleau à pâtisserie"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Posez une boule de pâte sur la planche, visez-la et faites clic gauche pour l'étaler."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = C.PinModel
SWEP.ViewModelFOV = 58
SWEP.HoldType = "slam"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

 
function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.6)
	if CLIENT then return end

	local ply = self:GetOwner()
	if not IsValid(ply) then return end

	local board = C.AimedBoard(ply)
	if not board then
		return MRP.NotifyPlayer(ply, "Visez la pâte posée sur votre planche.", "info", 3)
	end

	local ok, why = C.StartRoll(ply, board)
	if not ok and why then MRP.NotifyPlayer(ply, why, "warning", 3) end
end

function SWEP:SecondaryAttack() end

if CLIENT then
	 
	 
	local HAND_BONE = "ValveBiped.Bip01_R_Hand"
	local HAND_AXIS_POINT = Vector(2.89, -1.46, 0.65)
	local HAND_AXIS_DIR = Vector(0.212, -0.017, -0.977)

	 
	 
	 
	C.PinTune = C.PinTune or {
		along = 6.8,
		ang = Angle(0, 0, 0),
		view = Vector(-10, 2, 10),
	}

	local function drawInHand(wep, ent)
		local bone = ent:LookupBone(HAND_BONE)
		local matrix = bone and ent:GetBoneMatrix(bone)
		if not matrix then return false end

		if not IsValid(wep.mrpToolModel) then
			wep.mrpToolModel = ClientsideModel(C.PinModel, RENDERGROUP_OPAQUE)
			if not IsValid(wep.mrpToolModel) then return false end
			wep.mrpToolModel:SetNoDraw(true)
		end

		local tune = C.PinTune
		local up = Vector(1, 0, 0) - HAND_AXIS_DIR * HAND_AXIS_DIR:Dot(Vector(1, 0, 0))
		up:Normalize()
		local lang = HAND_AXIS_DIR:AngleEx(up)
		lang:RotateAroundAxis(lang:Forward(), tune.ang.r)
		lang:RotateAroundAxis(lang:Up(), tune.ang.y)
		lang:RotateAroundAxis(lang:Right(), tune.ang.p)
		local lpos = HAND_AXIS_POINT + HAND_AXIS_DIR * tune.along

		local pos, ang = LocalToWorld(lpos, lang, matrix:GetTranslation(), matrix:GetAngles())
		pos, ang = LocalToWorld(Vector(), Angle(0, -90, 0), pos, ang)

		local model = wep.mrpToolModel
		model:SetPos(pos)
		model:SetAngles(ang)
		model:SetupBones()
		model:DrawModel()
		return true
	end

	function SWEP:GetViewModelPosition(pos, ang)
		local o = C.PinTune.view
		return pos + ang:Forward() * o.x - ang:Right() * o.y + ang:Up() * o.z, ang
	end

	function SWEP:PreDrawViewModel(vm)
		if not IsValid(vm) then return true end
		vm:SetupBones()
		local hands = LocalPlayer():GetHands()
		if IsValid(hands) then
			hands:SetupBones()
			hands:DrawModel()
		end
		drawInHand(self, vm)
		return true
	end

	function SWEP:DrawWorldModel()
		local owner = self:GetOwner()
		if IsValid(owner) and drawInHand(self, owner) then return end
		self:DrawModel()
	end

	function SWEP:OnRemove()
		if IsValid(self.mrpToolModel) then self.mrpToolModel:Remove() end
	end

	





	concommand.Add("mrp_cooking_pin_tune", function(_, _, args)
		local t = C.PinTune
		local n = {}
		for i = 2, 4 do n[#n + 1] = tonumber(args[i]) or 0 end
		if args[1] == "along" then t.along = n[1]
		elseif args[1] == "ang" then t.ang = Angle(n[1], n[2], n[3])
		elseif args[1] == "view" then t.view = Vector(n[1], n[2], n[3]) end
		print(("rouleau : along %.2f | ang %.1f %.1f %.1f | view %.1f %.1f %.1f"):format(t.along, t.ang.p, t.ang.y, t.ang.r, t.view.x, t.view.y, t.view.z))
	end)
end

weapons.Register(SWEP, C.PinClass)

