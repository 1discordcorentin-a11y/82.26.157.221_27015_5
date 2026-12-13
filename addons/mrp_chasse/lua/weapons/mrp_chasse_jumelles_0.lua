-- oink.industries
-- lua source: addons/mrp_chasse/lua/weapons/mrp_chasse_jumelles.lua




















AddCSLuaFile()

local C = MRP_Chasse

SWEP.PrintName = "Jumelles de chasse"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic droit : regarder dans les jumelles. Clic gauche : marquer la bête visée."
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 0
SWEP.SlotPos = 7
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/weapons/c_arms.mdl"
 
 
SWEP.WorldModel = "models/modernlyrp/metiers/chasse/jumelles.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.HoldType = "passive"

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local function modele() return C and C.Models and C.Models.jumelles end
local function zoom() return (C and C.Num and C.Num("jumelles_zoom")) or 6 end

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "AuxYeux")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

 
local function repos(self)
	local owner = self:GetOwner()
	local vm = IsValid(owner) and owner:GetViewModel()
	if not IsValid(vm) then return end
	local seq = vm:LookupSequence("fists_idle_01")
	if seq and seq >= 0 then vm:SendViewModelMatchingSequence(seq) end
end

function SWEP:Deploy()
	self:SetAuxYeux(false)
	self:SetHoldType("passive")
	repos(self)
	return true
end

function SWEP:Holster()
	self:SetAuxYeux(false)
	if CLIENT and IsValid(self.mrpVue) then self.mrpVue:Remove() end
	return true
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.35)
	local yeux = not self:GetAuxYeux()
	self:SetAuxYeux(yeux)
	self:SetHoldType(yeux and "camera" or "passive")
	if CLIENT and IsFirstTimePredicted() then
		LocalPlayer():EmitSound("modernlyrp/chasse/jumelles_" .. (yeux and "lever" or "baisser") .. "_01.ogg", 0, 100, 0.5, CHAN_STATIC)
	end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.4)
	if not self:GetAuxYeux() then return end
	if SERVER and C and C.Marquer then C.Marquer(self:GetOwner()) end
end

function SWEP:Reload() end

function SWEP:TranslateFOV(fov)
	if self:GetAuxYeux() then return fov / zoom() end
	return fov
end

function SWEP:AdjustMouseSensitivity()
	if self:GetAuxYeux() then return 1 / zoom() end
end

if not CLIENT then return end

 
C.MesMarques = C.MesMarques or {}  

net.Receive("mrp_chasse.Marques", function()
	local n = net.ReadUInt(5)
	local now = CurTime()
	local t = {}
	for _ = 1, n do
		local ent = net.ReadEntity()
		local reste = net.ReadFloat()
		if IsValid(ent) then t[ent] = now + reste end
	end
	C.MesMarques = t
end)

hook.Add("PreDrawHalos", "MRP_Chasse.Marques", function()
	if not next(C.MesMarques) then return end
	local now = CurTime()
	local l = {}
	for ent, fin in pairs(C.MesMarques) do
		if IsValid(ent) and fin > now then l[#l + 1] = ent else C.MesMarques[ent] = nil end
	end
	if #l == 0 then return end
	local col = (MRP.Brand and MRP.Brand.Coral) or (MRP.Color and MRP.Color.Accent) or Color(237, 107, 82)
	halo.Add(l, col, 2, 2, 1, true, true)
end)

 
local function obtenir(self, cle)
	local mdl = modele()
	 
	 
	if not (mdl and file.Exists(mdl, "GAME")) then return nil end
	local m = self[cle]
	if not IsValid(m) then
		m = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return nil end
		m:SetNoDraw(true)
		self[cle] = m
	end
	return m
end

function SWEP:Levee()
	local cible = self:GetAuxYeux() and 1 or 0
	self.mrpLevee = Lerp(math.min(FrameTime() * 9, 1), self.mrpLevee or 0, cible)
	return self.mrpLevee
end














local OBJ = {
	bas = { pos = Vector(19, 0, -4.4), ang = Angle(26, 0, 0) },
	haut = { pos = Vector(4.5, 0, -0.4), ang = Angle(0, 0, 0) },
}
 
local PRISE = {
	R = { centre = Vector(0.3, -2.05, 0), phalanges = Vector(1, 0, 0), doigts = Vector(0, 0.3, 1), a = 2.2, b = 2.5 },
	L = { centre = Vector(0.3, 2.05, 0), phalanges = Vector(1, 0, 0), doigts = Vector(0, -0.3, 1), a = 2.2, b = 2.5 },
}
local COUDE = { R = Vector(0, -1, -1.2), L = Vector(0, 1, -1.2) }
local OUVERTURE = { 10, 45, 30 }  
C.JumellesReglage = { OBJ = OBJ, PRISE = PRISE, COUDE = COUDE, OUVERTURE = OUVERTURE }

 
function SWEP:ObjetVue(vm)
	local t = self.mrpLevee or 0
	local lp = LerpVector(t, OBJ.bas.pos, OBJ.haut.pos)
	local la = LerpAngle(t, OBJ.bas.ang, OBJ.haut.ang)
	return LocalToWorld(lp, la, vm:GetPos(), vm:GetAngles())
end

 
 
 
function SWEP:GetViewModelPosition(pos, ang) return pos, ang end

function SWEP:PriseMains(vm)
	local op, oa = self:ObjetVue(vm)
	local va = vm:GetAngles()
	local out = {}
	for s, pr in pairs(PRISE) do
		local poignet, ang = C.Prise.Main(op, oa, pr, s == "L")
		out[s] = {
			poignet = poignet, ang = ang,
			coude = LocalToWorld(COUDE[s], angle_zero, vector_origin, va),
			doigts = OUVERTURE,
		}
	end
	return out
end

function SWEP:PreDrawViewModel(vm)
	self:Levee()
	if C.Prise then C.Prise.Brancher(vm) end
	if (self.mrpLevee or 0) > 0.85 then return true end  
end

function SWEP:ViewModelDrawn(vm)
	if (self.mrpLevee or 0) > 0.85 then return end
	local mdl = obtenir(self, "mrpVue")
	if not mdl then return end
	local p, a = self:ObjetVue(vm)
	mdl:SetPos(p)
	mdl:SetAngles(a)
	mdl:SetupBones()
	mdl:DrawModel()
end

 
hook.Add("PreDrawPlayerHands", "MRP_Chasse.Jumelles", function(hands, vm, ply, wep)
	if IsValid(wep) and wep:GetClass() == "mrp_chasse_jumelles" and (wep.mrpLevee or 0) > 0.85 then return true end
end)






local MILIEU = Vector(0.3, 0, 0)  
local AUX_YEUX = Vector(4.5, 0, -0.5)  

 
function SWEP:PoseMonde(owner)
	if not (C.Prise and C.Prise.Monde) then return nil end
	 
	 
	if self:GetAuxYeux() and C.Prise.Visage then
		return C.Prise.Visage(owner, MILIEU, AUX_YEUX, OBJ.haut.ang)
	end
	return C.Prise.Monde(owner, MILIEU, OBJ.bas.ang, false)
end

function SWEP:DrawWorldModel(flags)
	local owner = self:GetOwner()
	local m = obtenir(self, "mrpMonde")
	if not m then return end
	local pos, ang
	if IsValid(owner) then pos, ang = self:PoseMonde(owner) end
	m:SetPos(pos or self:GetPos())
	m:SetAngles(ang or self:GetAngles())
	m:SetupBones()
	m:DrawModel(flags)
end

function SWEP:OnRemove()
	if IsValid(self.mrpVue) then self.mrpVue:Remove() end
	if IsValid(self.mrpMonde) then self.mrpMonde:Remove() end
end

 
 
 
local function disque(cx, cy, r, n)
	local pts = {}
	for i = 0, n - 1 do
		local a = math.rad(i / n * 360)
		pts[#pts + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
	end
	return pts
end

 
local function stickerAide()
	local St = MRP.Sticker
	local font = MRP.Font.Small or MRP.Font.HudText
	local txt = "regarder dans les jumelles"
	local kw = MRP.TextWidth("Clic droit", MRP.Font.HudStrong) + MRP.SH(6) * 2
	local gap = MRP.SH(8)
	local x = math.floor(ScrW() / 2 - (kw + gap + MRP.TextWidth(txt, font)) / 2)
	local cy = ScrH() - MRP.S(110) + MRP.SH(12)

	St.Key("Clic droit", x, cy, false)
	St.Text(txt, font, x + kw + gap, cy, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "MRP_Chasse.Jumelles", function()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	local wep = lp:GetActiveWeapon()
	if not (IsValid(wep) and wep:GetClass() == "mrp_chasse_jumelles") then return end
	local t = wep.mrpLevee or 0
	if t < 0.85 then
		if MRP.Sticker and MRP.Draw and MRP.Draw.Screen then
			MRP.Draw.Screen(stickerAide)
		elseif MRP.Draw and MRP.Font and MRP.Color then
			local txt = "Clic droit : regarder dans les jumelles"
			local font = MRP.Font.Small or MRP.Font.HudText
			surface.SetFont(font)
			local tw, th = surface.GetTextSize(txt)
			local pad = MRP.S(12)
			local w, h = tw + pad * 2, th + MRP.S(10)
			local x, y = math.floor(ScrW() / 2 - w / 2), ScrH() - MRP.S(110)
			MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayGlass)
			draw.SimpleText(txt, font, x + pad, y + h / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		return
	end

	local W, H = ScrW(), ScrH()
	local r = H * 0.42
	local cx, cy = W / 2, H / 2

	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.OverrideColorWriteEnable(true, false)
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(disque(cx - r * 0.62, cy, r, 64))
	surface.DrawPoly(disque(cx + r * 0.62, cy, r, 64))
	render.OverrideColorWriteEnable(false)
	render.SetStencilCompareFunction(STENCIL_NOTEQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, W, H)
	render.SetStencilEnable(false)

	 
	local ink = MRP.Color and MRP.Color.OverlayText or color_white
	surface.SetDrawColor(ink.r, ink.g, ink.b, 140)
	surface.DrawRect(cx - MRP.S(40), cy, MRP.S(80), 1)
	surface.DrawRect(cx, cy - MRP.S(40), 1, MRP.S(80))

	 
	local best, bd
	local eye, dir = lp:EyePos(), lp:GetAimVector()
	for _, ent in MRP.EachOfClass(C.Classes.animal) do
		if IsValid(ent) and ent.GetEspece then
			local v = ent:WorldSpaceCenter() - eye
			local d = v:Length()
			local tol = math.cos(math.rad(1.5) + math.atan(math.max(ent:BoundingRadius() * 0.6, 8) / math.max(d, 1)))
			if dir:Dot(v / d) > tol and (not bd or d < bd) then best, bd = ent, d end
		end
	end
	if best and MRP.Font then
		local e = C.ParId[best:GetEspece()]
		local marquee = C.MesMarques[best] ~= nil
		local l1 = (e and e.nom or "Bête") .. " - " .. math.Round(bd * 0.01905) .. " m"
		local l2 = marquee and "Marquée : son contour la suit" or "Clic gauche : la marquer"
		local txt = MRP.Sticker and MRP.Sticker.Text or draw.SimpleText
		txt(l1, MRP.Font.HudText or MRP.Font.Body, cx, cy + MRP.S(60), ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		txt(l2, MRP.Font.Small or MRP.Font.Body, cx, cy + MRP.S(90),
			marquee and (MRP.Color.Success or ink) or (MRP.Color.OverlaySoft or ink), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end)

