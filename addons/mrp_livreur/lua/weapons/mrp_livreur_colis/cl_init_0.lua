-- oink.industries
-- lua source: addons/mrp_livreur/lua/weapons/mrp_livreur_colis/cl_init.lua
include("shared.lua")







local L = MRP_Livreur

local function parcelModel(self)
	if not (L and L.Booted) then return nil end
	local mdl = L.Model("colis")
	if not IsValid(self.mrpCsModel) or self.mrpCsModel:GetModel() ~= mdl then
		if IsValid(self.mrpCsModel) then self.mrpCsModel:Remove() end
		self.mrpCsModel = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
		if IsValid(self.mrpCsModel) then self.mrpCsModel:SetNoDraw(true) end
	end
	 
	if IsValid(self.mrpCsModel) then
		local scale = self:ParcelKind() == "encombrant" and 1.2 or 0.7
		if self.mrpCsScale ~= scale then
			self.mrpCsScale = scale
			self.mrpCsModel:SetModelScale(scale, 0)
		end
	end
	return self.mrpCsModel
end

function SWEP:PostDrawViewModel(vm, wep, ply)
	if not self:HasParcel() then return end
	local m = parcelModel(self)
	if not IsValid(m) then return end

	local eye, ang = EyePos(), EyeAngles()
	 
	local back = self:Power() * 6
	local pos = eye + ang:Forward() * (24 - back) + ang:Right() * 3 - ang:Up() * (13 - back * 0.3)
	if self:ParcelKind() == "encombrant" then pos = eye + ang:Forward() * 30 - ang:Up() * 20 end

	m:SetPos(pos)
	m:SetAngles(Angle(ang.p * 0.3, ang.y + 90, 0))
	m:DrawModel()
end

function SWEP:DrawWorldModel()
	local ply = self:GetOwner()
	if not IsValid(ply) or not self:HasParcel() then return end

	local m = parcelModel(self)
	if not IsValid(m) then return end

	local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local pos, ang
	if bone then pos, ang = ply:GetBonePosition(bone) end
	if not pos then pos, ang = ply:GetPos() + Vector(0, 0, 40), ply:GetAngles() end

	m:SetPos(pos + ply:GetForward() * 6 + ply:GetRight() * -6)
	m:SetAngles(Angle(0, ply:EyeAngles().y + 90, 0))
	m:DrawModel()
end

function SWEP:OnRemove()
	if IsValid(self.mrpCsModel) then self.mrpCsModel:Remove() end
end

function SWEP:DrawHUD()
	if L and L.Booted and L.DrawChargeGauge then L.DrawChargeGauge(self) end
end

