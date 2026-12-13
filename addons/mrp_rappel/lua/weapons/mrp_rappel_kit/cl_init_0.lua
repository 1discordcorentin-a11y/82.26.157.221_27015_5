-- oink.industries
-- lua source: addons/mrp_rappel/lua/weapons/mrp_rappel_kit/cl_init.lua
include("shared.lua")

















local R = MRP_Rappel

 
local VM_BONE = "ValveBiped.base"
local VM_BONE_POS, VM_BONE_ANG = Vector(20.644, -6.514, -3.815), Angle(-0.008, 90.005, 90.035)
local VM_GUN_POS = Vector(18, -6.45, -3.3)
local VM_LPOS, VM_LANG = WorldToLocal(VM_GUN_POS, angle_zero, VM_BONE_POS, VM_BONE_ANG)

 
local W_HAND = "ValveBiped.Bip01_R_Hand"
local W_HAND_POS, W_HAND_ANG = Vector(-10.172, -0.268, -2.588), Angle(10.888, 2.502, -176.257)
local W_GUN_POS = Vector(-8, 1.47, 2.29)
local W_LPOS, W_LANG = WorldToLocal(W_GUN_POS, angle_zero, W_HAND_POS, W_HAND_ANG)

 
local function fired(owner)
	return IsValid(owner) and R.OwnRope(owner) ~= nil
end

function SWEP:LauncherModel(view)
	local key = view and "mrpRapVM" or "mrpRapWM"
	local m = self[key]

	if not IsValid(m) then
		m = ClientsideModel(R.LauncherModel, view and RENDERGROUP_VIEWMODEL or RENDERGROUP_OPAQUE)
		if not IsValid(m) then return nil end
		m:SetNoDraw(true)
		self[key] = m
	end

	m:SetBodygroup(m:FindBodygroupByName("grappin"), fired(self:GetOwner()) and 1 or 0)
	return m
end

local function drawAt(m, pos, ang)
	m:SetPos(pos)
	m:SetAngles(ang)
	m:SetupBones()
	m:DrawModel()
end

 
function SWEP:PreDrawViewModel(vm)
	 
	render.SetBlend(0)
	render.OverrideDepthEnable(true, false)
end

function SWEP:PostDrawViewModel(vm)
	render.OverrideDepthEnable(false)
	render.SetBlend(1)

	local m = self:LauncherModel(true)
	if not m then return end

	local bone = vm:LookupBone(VM_BONE)
	local mat = bone and vm:GetBoneMatrix(bone)
	if not mat then return end

	local pos, ang = LocalToWorld(VM_LPOS, VM_LANG, mat:GetTranslation(), mat:GetAngles())
	drawAt(m, pos, ang)
end

function SWEP:DrawWorldModel()
	local m = self:LauncherModel(false)
	if not m then return end

	local owner = self:GetOwner()

	if IsValid(owner) then
		local bone = owner:LookupBone(W_HAND)
		local mat = bone and owner:GetBoneMatrix(bone)

		if mat then
			local pos, ang = LocalToWorld(W_LPOS, W_LANG, mat:GetTranslation(), mat:GetAngles())
			drawAt(m, pos, ang)
			return
		end
	end

	drawAt(m, self:GetPos(), self:GetAngles())
end

function SWEP:OnRemove()
	if IsValid(self.mrpRapVM) then self.mrpRapVM:Remove() end
	if IsValid(self.mrpRapWM) then self.mrpRapWM:Remove() end
end

