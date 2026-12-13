-- oink.industries
-- lua source: addons/mrp_eboueur/lua/weapons/mrp_eboueur_gants/cl_init.lua
include("shared.lua")







local function E() return MRP_Eboueur end

local function bagModel(self)
	if IsValid(self.mrpBag) then return self.mrpBag end
	if not E() then return end
	local m = ClientsideModel(E().Model("sac"), RENDERGROUP_OPAQUE)
	if not IsValid(m) then return end
	m:SetNoDraw(true)
	m:SetModelScale(0.85)
	self.mrpBag = m
	return m
end

function SWEP:OnRemove()
	if IsValid(self.mrpBag) then self.mrpBag:Remove() end
end

function SWEP:PostDrawViewModel(vm, wep, ply)
	local n = self:Carried()
	if n <= 0 then return end
	local m = bagModel(self)
	if not IsValid(m) then return end

	local eye, ang = EyePos(), EyeAngles()
	local charge = self:CurrentCharge()
	 
	local back = charge and (6 + charge * 10) or 0

	for i = 1, n do
		local side = (i - 1) * -9
		local pos = eye + ang:Forward() * (24 - back) + ang:Right() * (10 + side) - ang:Up() * (14 - (charge and charge * 6 or 0))
		m:SetPos(pos)
		m:SetAngles(ang + Angle(10, 30 + i * 12, 0))
		m:DrawModel()
	end
end

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()
	if not IsValid(owner) or self:Carried() <= 0 then return end
	local m = bagModel(self)
	if not IsValid(m) then return end

	local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
	if not bone then return end
	local pos, ang = owner:GetBonePosition(bone)
	if not pos then return end

	m:SetPos(pos + ang:Forward() * 4 + ang:Right() * 2 - ang:Up() * 12)
	m:SetAngles(ang)
	m:DrawModel()
end

function SWEP:DrawHUD()
	if E() and E().DrawGlovesHUD then E().DrawGlovesHUD(self) end
end

