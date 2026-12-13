-- oink.industries
-- lua source: addons/mrp_cascadeur/lua/weapons/mrp_cascadeur_carnet/cl_init.lua
include("shared.lua")

function SWEP:PrimaryAttack() self:SetNextPrimaryFire(CurTime() + 0.6) end
function SWEP:SecondaryAttack() self:SetNextSecondaryFire(CurTime() + 1.5) end

 
function SWEP:DrawWorldModel()
	local owner = self:GetOwner()
	if not IsValid(owner) then return self:DrawModel() end

	local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
	local m = bone and owner:GetBoneMatrix(bone)
	if not m then return end

	local pos, ang = LocalToWorld(Vector(4, -2, 0), Angle(0, 90, 180), m:GetTranslation(), m:GetAngles())
	self:SetRenderOrigin(pos)
	self:SetRenderAngles(ang)
	self:SetModelScale(0.6, 0)
	self:DrawModel()
	self:SetRenderOrigin()
	self:SetRenderAngles()
end

