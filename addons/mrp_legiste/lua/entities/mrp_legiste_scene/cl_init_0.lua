-- oink.industries
-- lua source: addons/mrp_legiste/lua/entities/mrp_legiste_scene/cl_init.lua
include("shared.lua")








local L = MRP_Legiste
local VUE = 2200 * 2200
local POTEAUX = 8
local HAUT = 36
local TEXTE = "CRIME SCENE   DO NOT CROSS   "

function ENT:Initialize()
	self:SetRenderBounds(Vector(-L.RubanMax, -L.RubanMax, -64), Vector(L.RubanMax, L.RubanMax, 64))
end

 
function ENT:Poteaux(r)
	if self.legR == r and self.legPts then return self.legPts end

	local pts, c = {}, self:GetPos()

	for i = 0, POTEAUX - 1 do
		local a = i / POTEAUX * math.pi * 2
		local p = c + Vector(math.cos(a) * r, math.sin(a) * r, 0)
		local tr = util.TraceLine({ start = p + Vector(0, 0, 60), endpos = p - Vector(0, 0, 160), mask = MASK_SOLID_BRUSHONLY })
		pts[#pts + 1] = tr.Hit and tr.HitPos or p
	end

	self.legR, self.legPts = r, pts
	return pts
end

local function bande(a, b, t, font)
	local dir = b - a
	local len = dir:Length2D()
	if len < 1 then return end

	local ang = dir:Angle()
	ang = Angle(0, ang.y, 90)
	local mid = (a + b) / 2 + Vector(0, 0, HAUT)
	local ech = 0.1
	local w, h = len / ech, 40

	for _, face in ipairs({ ang, Angle(0, ang.y + 180, 90) }) do
		cam.Start3D2D(mid, face, ech)
			surface.SetDrawColor(t.bande)
			surface.DrawRect(-w / 2, -h / 2, w, h)
			local x = -w / 2 + 10
			local tw = MRP.TextWidth(TEXTE, font)
			while x < w / 2 - 10 and tw > 0 do
				draw.SimpleText(TEXTE, font, x, 0, t.encre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				x = x + tw
			end
		cam.End3D2D()
	end
end

local function poteau(p, t)
	for _, yaw in ipairs({ 0, 90 }) do
		cam.Start3D2D(p + Vector(0, 0, HAUT + 4), Angle(0, yaw, 90), 0.5)
			surface.SetDrawColor(t.poteau)
			surface.DrawRect(-2, 0, 4, (HAUT + 4) * 2)
		cam.End3D2D()
	end
end

function ENT:Draw() end

function ENT:DrawTranslucent()
	local r = self:GetNW2Float(L.NW.Ruban, 0)
	if r <= 0 or EyePos():DistToSqr(self:GetPos()) > VUE then return end

	local t = MRP.Legiste.Ruban
	local font = MRP.FontCustom(MRP.Legiste.RubanTexte, "extrabold")
	local pts = self:Poteaux(r)

	render.SetColorMaterial()

	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		bande(a, b, t, font)
		poteau(a, t)
	end
end

