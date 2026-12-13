-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_charge_breche/cl_init.lua
include("shared.lua")







if MRP and MRP.Keys and MRP.Keys.Fill then
	SWEP.Instructions = MRP.Keys.Fill("{touche:+attack} maintenu sur une porte : poser la charge.")
end

local ghost

function SWEP:PrimaryAttack()
	 
	self:SetNextPrimaryFire(CurTime() + 0.25)
end

function SWEP:Think()
	if self:GetOwner() ~= LocalPlayer() then return end

	local porte, tr = self:Cible()

	self.mrpPorte, self.mrpTrace = porte, tr
	self.mrpPourquoi = self:RefusVisible(porte)
end

hook.Add("PostDrawTranslucentRenderables", "mrp_charge_breche.apercu", function(depth, sky)
	if depth or sky then return end

	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()

	if not IsValid(wep) or wep:GetClass() ~= "mrp_charge_breche" or not IsValid(wep.mrpPorte) or not wep.mrpTrace then
		if IsValid(ghost) then ghost:Remove() ghost = nil end
		return
	end

	if not IsValid(ghost) then
		ghost = ClientsideModel(wep.WorldModel, RENDERGROUP_TRANSLUCENT)
		if not IsValid(ghost) then return end
		ghost:SetNoDraw(true)
	end

	local pos, ang = wep:Placement(wep.mrpTrace)
	ghost:SetPos(pos)
	ghost:SetAngles(ang)

	local col = wep.mrpPourquoi and MRP.Color.Danger or MRP.Color.Success
	local pose = wep:GetPoseDebut() > 0

	render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
	render.SetBlend(pose and 0.75 or 0.45)
	ghost:DrawModel()
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
end)

















local ECHELLE_MAIN = 0.6
local VM_OS = "Slam_base"
local VM_ORIGINE = Vector(-0.794, 61.46, 23.41)

 
 
 
local TP_ATTACHE = "anim_attachment_RH"
local TP_AVANT = 1.1
local CENTRE = Vector(-0.44, -0.91, 1.9)  

function SWEP:MRPObjet()
	local mdl = self.mrpObjet

	if not IsValid(mdl) then
		mdl = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
		if not IsValid(mdl) then return nil end

		mdl:SetNoDraw(true)
		self.mrpObjet = mdl
	end

	return mdl
end

local function dessiner(mdl, pos, ang, echelle)
	mdl:SetModelScale(echelle)
	mdl:SetPos(pos)
	mdl:SetAngles(ang)
	mdl:SetupBones()
	mdl:DrawModel()
end

function SWEP:DrawWorldModel(flags)
	local owner = self:GetOwner()

	 
	if not IsValid(owner) then
		self:DrawModel(flags)
		return
	end

	 
	if self:Charges() <= 0 and self:GetPoseDebut() <= 0 then return end

	local id = owner:LookupAttachment(TP_ATTACHE)
	local att = id and id > 0 and owner:GetAttachment(id)
	local mdl = att and self:MRPObjet()
	if not mdl then return end

	local a = att.Ang
	local ang = (-a:Up()):AngleEx(a:Right())
	local s = ECHELLE_MAIN * owner:GetModelScale()

	 
	local c = CENTRE * s
	local pos = att.Pos + a:Forward() * TP_AVANT
		- ang:Forward() * c.x + ang:Right() * c.y - ang:Up() * c.z

	dessiner(mdl, pos, ang, s)
end






local LEFT_ARM = {}
local VEC0, ONE = Vector(0, 0, 0), Vector(1, 1, 1)

local function leftArm(vm)
	local key = vm:GetModel()
	local arm = LEFT_ARM[key]

	if not arm then
		arm = { all = {}, roots = {} }
		local left = {}

		for i = 0, vm:GetBoneCount() - 1 do
			local name = vm:GetBoneName(i)
			if name and string.find(name, "_L_", 1, true) then left[i] = true; arm.all[#arm.all + 1] = i end
		end

		for _, i in ipairs(arm.all) do
			if not left[vm:GetBoneParent(i)] then arm.roots[#arm.roots + 1] = i end
		end

		LEFT_ARM[key] = arm
	end

	return arm
end

local function hideLeftArm(vm, on)
	local arm = leftArm(vm)

	for _, id in ipairs(arm.all) do vm:ManipulateBoneScale(id, on and VEC0 or ONE) end

	for _, id in ipairs(arm.roots) do
		local off = Vector(0, 0, 0)
		local pm = on and vm:GetBoneMatrix(vm:GetBoneParent(id))

		if pm then
			local eye = EyeAngles()
			local away = -eye:Forward() * 80 - eye:Up() * 40
			off = WorldToLocal(away, angle_zero, vector_origin, pm:GetAngles())
		end

		vm:ManipulateBonePosition(id, off)
	end
end

 
 
 
function SWEP:PreDrawViewModel(vm, _, ply)
	if not IsValid(vm) then return true end
	if self:Charges() <= 0 and self:GetPoseDebut() <= 0 then return true end

	hideLeftArm(vm, true)

	vm:InvalidateBoneCache()
	vm:SetupBones()

	local hands = IsValid(ply) and ply:GetHands()

	if IsValid(hands) then
		hands:InvalidateBoneCache()
		hands:SetupBones()
		hands:DrawModel()
	end

	hideLeftArm(vm, false)

	local bone = vm:LookupBone(VM_OS)
	local m = bone and vm:GetBoneMatrix(bone)
	local mdl = m and self:MRPObjet()
	if not mdl then return true end

	local a = m:GetAngles()
	local pos = LocalToWorld(VM_ORIGINE, angle_zero, m:GetTranslation(), a)

	 
	dessiner(mdl, pos, (-a:Forward()):AngleEx(-a:Right()), ECHELLE_MAIN)

	return true
end

function SWEP:DrawHUD()
	local x, y = ScrW() / 2, ScrH() / 2 + MRP.SH(28)
	local debut = self:GetPoseDebut()

	if debut > 0 then
		local duree = MRP_Police and MRP_Police.BrechePose and MRP_Police.BrechePose() or 2.5
		local frac = math.Clamp((CurTime() - debut) / duree, 0, 1)
		local w, h = MRP.SH(220), MRP.SH(8)

		MRP.Draw.TextShadow("Pose de la charge…", MRP.Font.HudStrong, x, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
		MRP.Draw.RoundedBox(x - w / 2, y + MRP.SH(26), w, h, h / 2, MRP.Color.OverlayTrack)
		MRP.Draw.RoundedBox(x - w / 2, y + MRP.SH(26), math.max(h, w * frac), h, h / 2, MRP.Color.Danger)
		return
	end

	if self.mrpPourquoi then
		if IsValid(self.mrpPorte) or self:Charges() <= 0 then
			MRP.Draw.TextShadow(self.mrpPourquoi, MRP.Font.HudStrong, x, y, MRP.Color.Danger, TEXT_ALIGN_CENTER)
		end
	else
		MRP.Draw.TextShadow("{touche:+attack} maintenu : poser la charge", MRP.Font.HudStrong, x, y,
			MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	end

	MRP.Draw.TextShadow(("%d charge%s"):format(self:Charges(), self:Charges() > 1 and "s" or ""), MRP.Font.HudText,
		x, y + MRP.SH(20), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)
end

function SWEP:OnRemove()
	if IsValid(ghost) then ghost:Remove() ghost = nil end
	if IsValid(self.mrpObjet) then self.mrpObjet:Remove() end
end

