-- oink.industries
-- lua source: addons/mrp_gps/lua/weapons/mrp_gps_tracker_hand/cl_init.lua
include("shared.lua")

 
function SWEP:DrawHUD()
	local finish = self:GetPoseEnd()
	local w, h = MRP.SH(240), MRP.SH(8)
	local x, y = (ScrW() - w) / 2, ScrH() / 2 + MRP.SH(60)

	if finish > 0 then
		local len = math.max(self:GetPoseLen(), 0.01)
		local frac = math.Clamp(1 - (finish - CurTime()) / len, 0, 1)

		MRP.Draw.Text("Pose du traceur…", MRP.Font.HudStrong, ScrW() / 2, y - MRP.SH(8),
			MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayTrack)
		MRP.Draw.RoundedBox(x, y, w * frac, h, h / 2, MRP.Color.OverlayText)
	else
		MRP.Draw.Text(("Traceur GPS (%d) : clic gauche tenu sur un véhicule"):format(self:GetCharges()),
			MRP.Font.HudText, ScrW() / 2, y, MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end








local L_CHIP = Matrix({
	{ 0.2544, -0.597, -0.7608, 0.4185 },
	{ -0.8843, -0.4621, 0.0669, -0.0368 },
	{ -0.3915, 0.6558, -0.6455, 0.355 },
	{ 0, 0, 0, 1 },
})
local HAND_POS, HAND_ANG = Vector(3.896, -2.673, 0.9), Angle(23.05, -73.95, 134.55)

function SWEP:MRPChipModel(key)
	local ent = self[key]
	if IsValid(ent) then return ent end

	ent = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
	if not IsValid(ent) then return nil end

	ent:SetNoDraw(true)
	self[key] = ent

	return ent
end

local function poseFrac(wep)
	local finish = wep:GetPoseEnd()
	if finish <= 0 then return 0 end

	return math.Clamp(1 - (finish - CurTime()) / math.max(wep:GetPoseLen(), 0.01), 0, 1)
end

function SWEP:GetViewModelPosition(pos, ang)
	 
	local f = poseFrac(self)
	local reach = math.min(f * 4, 1)
	local shake = f > 0 and math.sin(CurTime() * 31) * 0.15 or 0

	pos = pos + ang:Up() * (2.5 - reach * 3 + shake) + ang:Forward() * (reach * 5) - ang:Right() * 1

	return pos, ang
end

function SWEP:PreDrawViewModel(vm, _, ply)
	if not IsValid(vm) then return true end

	vm:SetupBones()

	local hands = IsValid(ply) and ply:GetHands()

	if IsValid(hands) then
		hands:SetupBones()
		hands:DrawModel()
	end

	local bone = vm:LookupBone("ValveBiped.Grenade_body")
	local m = bone and vm:GetBoneMatrix(bone)
	local chip = m and self:MRPChipModel("MRPVMChip")

	if chip then
		m = m * L_CHIP
		chip:SetPos(m:GetTranslation())
		chip:SetAngles(m:GetAngles())
		chip:SetupBones()
		chip:DrawModel()
	end

	 
	return true
end

function SWEP:DrawWorldModel(flags)
	local owner = self:GetOwner()

	if not IsValid(owner) then return self:DrawModel(flags) end

	local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
	local m = bone and owner:GetBoneMatrix(bone)
	local chip = m and self:MRPChipModel("MRPChip")

	if not chip then return end

	local pos, ang = LocalToWorld(HAND_POS, HAND_ANG, m:GetTranslation(), m:GetAngles())

	chip:SetPos(pos)
	chip:SetAngles(ang)
	chip:SetupBones()
	chip:DrawModel(flags)
end

function SWEP:OnRemove()
	for _, key in ipairs({ "MRPChip", "MRPVMChip" }) do
		if IsValid(self[key]) then self[key]:Remove() end
	end
end

