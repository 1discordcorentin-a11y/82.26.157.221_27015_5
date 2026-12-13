-- oink.industries
-- lua source: mw2tfa/atts/base/att_magazine_dual.lua
 
 
ATTACHMENT.Base = "att_magazine"

ATTACHMENT.VElement2 = {
	Bone = "j_mag2",
	Position = Vector(),
	Angles = Angle(),
	Offsets = {}
}

local BaseClass = MW2TFA.GetAttachmentBaseClass(ATTACHMENT.Base)

function ATTACHMENT:CreateSecondModel(weapon)
	if SERVER or IsValid(self.m_Model2) then return end

	self.m_Model2 = ClientsideModel(self.Model, RENDERGROUP_VIEWMODEL)
	self.m_Model2:SetNoDraw(true)
	self.m_Model2:SetMoveType(MOVETYPE_NONE)
end

 
 
function ATTACHMENT:PlaceSecondModel(weapon)
	local vm = weapon:GetViewModel()
	if not IsValid(vm) or not IsValid(self.m_Model2) then return false end

	local bone = MW2TFA.Utils.LookupBoneCached(vm, self.VElement2.Bone)
	local mat = bone and vm:GetBoneMatrix(bone)
	if not mat then return false end

	local p = self.VElement2.Position or vector_origin
	local a = self.VElement2.Angles or angle_zero
	local ang = Angle()
	ang:RotateAroundAxis(ang:Forward(), a.r)
	ang:RotateAroundAxis(ang:Right(), a.y)
	ang:RotateAroundAxis(ang:Up(), a.p)

	local pos = Vector()
	MW2TFA.Math.VectorAddAndMul(pos, ang:Forward(), p.y)
	MW2TFA.Math.VectorAddAndMul(pos, ang:Right(), p.x)
	MW2TFA.Math.VectorAddAndMul(pos, ang:Up(), p.z)

	pos, ang = LocalToWorld(pos, ang, mat:GetTranslation(), mat:GetAngles())
	self.m_Model2:SetPos(pos)
	self.m_Model2:SetAngles(ang)
	self.m_Model2:InvalidateBoneCache()
	return true
end

function ATTACHMENT:OnRemove(weapon)
	BaseClass.OnRemove(self, weapon)

	if CLIENT and IsValid(self.m_Model2) then
		self.m_Model2:Remove()
	end
end

function ATTACHMENT:Render(weapon, model, flags)
	BaseClass.Render(self, weapon, model, flags)

	self:CreateSecondModel(weapon)

	if self:PlaceSecondModel(weapon) then
		self.m_Model2:DrawModel(flags)
	end
end

