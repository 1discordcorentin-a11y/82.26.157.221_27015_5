-- oink.industries
-- lua source: addons/mrp_npcstore/lua/weapons/mrp_npcstore_carton/cl_init.lua
include("shared.lua")






local function cartonModel(self)
	local K = MRP_NPCStore and MRP_NPCStore.Clerk
	local mdl = K and K.Models and K.Models.Carton

	if not mdl then return nil end

	if not IsValid(self.mrpCsModel) then
		self.mrpCsModel = ClientsideModel(mdl, RENDERGROUP_OPAQUE)

		if IsValid(self.mrpCsModel) then
			self.mrpCsModel:SetNoDraw(true)
			self.mrpCsModel:SetModelScale(0.8, 0)
		end
	end

	return self.mrpCsModel
end

function SWEP:PostDrawViewModel()
	if self:Articles() <= 0 then return end

	local m = cartonModel(self)

	if not IsValid(m) then return end

	local eye, ang = EyePos(), EyeAngles()

	m:SetPos(eye + ang:Forward() * 22 - ang:Up() * 17)
	m:SetAngles(Angle(ang.p * 0.3, ang.y + 90, 0))
	m:DrawModel()
end

function SWEP:DrawWorldModel()
	local ply = self:GetOwner()

	if not IsValid(ply) or self:Articles() <= 0 then return end

	local m = cartonModel(self)

	if not IsValid(m) then return end

	local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local pos

	if bone then pos = ply:GetBonePosition(bone) end
	if not pos then pos = ply:GetPos() + Vector(0, 0, 40) end

	m:SetPos(pos + ply:GetForward() * 4 + ply:GetRight() * -5 - Vector(0, 0, 6))
	m:SetAngles(Angle(0, ply:EyeAngles().y + 90, 0))
	m:DrawModel()
end

function SWEP:OnRemove()
	if IsValid(self.mrpCsModel) then self.mrpCsModel:Remove() end
end

