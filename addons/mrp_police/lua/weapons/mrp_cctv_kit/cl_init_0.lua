-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_cctv_kit/cl_init.lua
include("shared.lua")












local C = MRP_CCTV

local ghost
local turn = 0

local function verdict(ply)
	local eye = ply:EyePos()
	local tr = util.TraceLine({ start = eye, endpos = eye + ply:GetAimVector() * C.KitReach, filter = ply })

	return C.Placement(tr, ply, nil, turn)
end

local function holdingKit(ply)
	local wep = IsValid(ply) and ply:GetActiveWeapon()
	return IsValid(wep) and wep:GetClass() == C.KitClass
end

 
hook.Add("PlayerBindPress", "mrp_cctv.kit", function(ply, bind, pressed)
	if not pressed or not holdingKit(ply) then return end

	local step = input.IsKeyDown(KEY_LSHIFT) and C.TurnFine or C.TurnStep

	if bind:find("invnext", 1, true) then
		turn = math.NormalizeAngle(turn - step)
		return true
	elseif bind:find("invprev", 1, true) then
		turn = math.NormalizeAngle(turn + step)
		return true
	elseif bind:find("+reload", 1, true) then
		turn = 0
		return true
	end
end)

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
	if not IsFirstTimePredicted() then return end

	local cam = self:GetCamera()
	if not IsValid(cam) then return end

	net.Start(C.Net.Act)
	MRP.Net.WriteString("place", 16)
	net.WriteEntity(cam)
	net.WriteFloat(turn)
	net.SendToServer()
end

function SWEP:Deploy()
	turn = 0
	return true
end

function SWEP:Think()
	local ply = self:GetOwner()
	if ply ~= LocalPlayer() then return end

	self.mrpPos, self.mrpWhy = verdict(ply)
	if self.mrpPos then self.mrpAng, self.mrpWhy = self.mrpWhy, nil end
end

function SWEP:DrawWorldModel() end

hook.Add("PostDrawTranslucentRenderables", "mrp_cctv.kit", function(depth, sky)
	if depth or sky then return end

	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()

	if not IsValid(wep) or wep:GetClass() ~= C.KitClass then
		if IsValid(ghost) then ghost:Remove() ghost = nil end
		return
	end

	local pos, ang = wep.mrpPos, wep.mrpAng

	if not pos then
		 
		if IsValid(ghost) then ghost:SetNoDraw(true) end
		return
	end

	if not IsValid(ghost) then
		ghost = ClientsideModel(C.CameraModel, RENDERGROUP_TRANSLUCENT)
		if not IsValid(ghost) then return end
		ghost:SetNoDraw(true)
	end

	ghost:SetPos(pos)
	ghost:SetAngles(ang)

	local col = MRP.Color.Success
	render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
	render.SetBlend(0.55)
	ghost:DrawModel()
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)

	 
	local eye, dir = C.EyeAt(pos, ang)
	render.DrawLine(eye, eye + dir * 90, col, true)
end)

function SWEP:DrawHUD()
	local x, y = ScrW() / 2, ScrH() / 2 + MRP.SH(28)

	if self.mrpWhy then
		MRP.Draw.TextShadow(self.mrpWhy, MRP.Font.HudStrong, x, y, MRP.Color.Danger, TEXT_ALIGN_CENTER)
	else
		MRP.Draw.TextShadow("Clic gauche : fixer ici", MRP.Font.HudStrong, x, y, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	end

	MRP.Draw.TextShadow("Molette : pivoter (Maj : finement), {touche:+reload} : remettre, clic droit : poser au sol", MRP.Font.HudText, x, y + MRP.SH(20), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER)
end

function SWEP:OnRemove()
	if IsValid(ghost) then ghost:Remove() ghost = nil end
end

