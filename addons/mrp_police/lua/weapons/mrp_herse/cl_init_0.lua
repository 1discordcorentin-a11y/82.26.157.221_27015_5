-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_herse/cl_init.lua
include("shared.lua")









local H = MRP_Herse
local M = H.Model

local ghost, held

 
local function posedBy(ply)
	for _, ent in MRP.EachOfClass(H.Class) do
		 
		 
		if ent.GetAgent and ent:GetAgent() == ply and ent:GetFoldStart() <= 0 then return ent end
	end
end

 
 
hook.Remove("PlayerBindPress", "mrp_herse.turn")

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
	if not IsFirstTimePredicted() then return end

	if self.mrpPos then
		net.Start("mrp_herse.Place")
		net.SendToServer()
	elseif self.mrpWhy then
		surface.PlaySound("buttons/button10.wav")
	end
end

function SWEP:Think()
	local ply = self:GetOwner()
	if ply ~= LocalPlayer() then return end

	 
	if posedBy(ply) then
		self.mrpPos, self.mrpAng, self.mrpWhy = nil, nil, "Reprenez d'abord votre herse posée ({touche:+use} maintenu dessus)."
		return
	end

	local pos, ang = H.Placement(ply)
	self.mrpPos, self.mrpAng, self.mrpWhy = pos, pos and ang or nil, not pos and ang or nil
end

 
 
 

local function model(theta)
	local m = ClientsideModel(H.ModelPath, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end

	m:SetNoDraw(true)
	m:SetupBones()
	H.ApplyFold(m, theta)

	return m
end

local function folded()
	if not IsValid(held) then held = model(M.THETA_PLIE) end
	return held
end

hook.Add("PostDrawTranslucentRenderables", "mrp_herse.ghost", function(depth, sky)
	if depth or sky then return end

	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()

	if not IsValid(wep) or wep:GetClass() ~= H.Weapon or not wep.mrpPos then
		if IsValid(ghost) then ghost:Remove() ghost = nil end
		return
	end

	if not IsValid(ghost) then
		ghost = model(M.THETA0)
		if not IsValid(ghost) then return end
	end

	ghost:SetPos(wep.mrpPos)
	ghost:SetAngles(wep.mrpAng)
	ghost:SetupBones()

	local col = MRP.Color.Success
	render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
	render.SetBlend(0.5)
	ghost:DrawModel()
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
end)

 
function SWEP:DrawWorldModel()
	local ply = self:GetOwner()
	if not IsValid(ply) then return end
	if posedBy(ply) then return end

	local m = folded()
	if not IsValid(m) then return end

	local r = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local l = ply:LookupBone("ValveBiped.Bip01_L_Hand")
	local rp = r and ply:GetBonePosition(r)
	local lp = l and ply:GetBonePosition(l)
	if not (rp and lp) then return end

	local yaw = ply:GetRenderAngles().y
	m:SetPos((rp + lp) / 2 - Vector(0, 0, 3))
	m:SetAngles(Angle(0, yaw + 90, 0))
	m:SetupBones()
	m:DrawModel()
end

function SWEP:PostDrawViewModel(vm, _, ply)
	if posedBy(ply) then return end

	local m = folded()
	if not IsValid(m) then return end

	local eye = EyeAngles()
	local base = Angle(0, eye.y, 0)
	local fwd, right = base:Forward(), base:Right()
	local bob = math.Clamp(eye.p, -30, 60) * 0.15

	m:SetPos(EyePos() + fwd * (26 - bob * 0.3) + right * 2 - Vector(0, 0, 24 + bob))
	m:SetAngles(Angle(-12, eye.y + 90, 0))
	m:SetupBones()
	m:DrawModel()
end

function SWEP:DrawHUD()
	local x, y = ScrW() / 2, ScrH() / 2 + MRP.SH(28)

	if self.mrpWhy and self.mrpWhy ~= "" then
		MRP.Draw.TextShadow(self.mrpWhy, MRP.Font.HudStrong, x, y, MRP.Color.Danger, TEXT_ALIGN_CENTER)
	else
		MRP.Draw.TextShadow("Clic gauche : lancer la herse devant vous",
			MRP.Font.HudStrong, x, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	end

	MRP.Draw.TextShadow("{touche:+use} maintenu sur une herse posée : la reprendre",
		MRP.Font.HudText, x, y + MRP.SH(20), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)
end

function SWEP:OnRemove()
	if IsValid(ghost) then ghost:Remove() ghost = nil end
end

function SWEP:Holster()
	if IsValid(ghost) then ghost:Remove() ghost = nil end
	return true
end

