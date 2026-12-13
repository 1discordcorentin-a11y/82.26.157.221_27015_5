-- oink.industries
-- lua source: addons/mrp_legiste/lua/entities/mrp_legiste_indice/cl_init.lua
include("shared.lua")











local L = MRP_Legiste
local VUE = 1400 * 1400

local function T() return MRP.Legiste end

function ENT:Initialize()
	self:SetRenderBounds(Vector(-48, -48, -4), Vector(48, 48, 32))
end

 
 
local CONTOUR = {
	{ 20, 6 }, { 22, 14 }, { 30, 24 }, { 34, 22 }, { 26, 10 }, { 28, 6 },
	{ 28, -6 }, { 26, -10 }, { 34, -22 }, { 30, -24 }, { 22, -14 }, { 20, -6 },
	{ 4, -7 }, { -2, -6 }, { -30, -12 }, { -36, -10 }, { -34, -5 }, { -6, -1 },
	{ -6, 1 }, { -34, 5 }, { -36, 10 }, { -30, 12 }, { -2, 6 }, { 4, 7 },
}

local blanc = Material("vgui/white")

local function trait(x1, y1, x2, y2, ep, col)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	if len <= 0 then return end
	surface.SetDrawColor(col)
	surface.SetMaterial(blanc)
	surface.DrawTexturedRectRotated((x1 + x2) / 2, (y1 + y2) / 2, len + ep, ep, -math.deg(math.atan2(dy, dx)))
end

local ECH = 0.25    

local function contour(ent)
	 
	for _, e in ipairs(ents.FindInSphere(ent:GetPos(), 48)) do
		if e:GetClass() == "prop_ragdoll" then return end
	end

	local pos = ent:GetPos() + Vector(0, 0, 0.6)
	local ang = Angle(0, ent:GetAngles().y, 0)
	local col = T().Craie
	local k = 1 / ECH

	cam.Start3D2D(pos, ang, ECH)
		local n = #CONTOUR
		for i = 1, n do
			local a, b = CONTOUR[i], CONTOUR[i % n + 1]
			trait(a[1] * k, -a[2] * k, b[1] * k, -b[2] * k, 5, col)
		end

		 
		local hx, r = 36 * k, 8 * k
		for i = 0, 15 do
			local a1, a2 = i / 16 * math.pi * 2, (i + 1) / 16 * math.pi * 2
			trait(hx + math.cos(a1) * r, math.sin(a1) * r, hx + math.cos(a2) * r, math.sin(a2) * r, 5, col)
		end
	cam.End3D2D()
end

 
 
local function flaque(ent)
	local t = T()
	local graine = ent:EntIndex() * 7
	cam.Start3D2D(ent:GetPos() + Vector(0, 0, 0.5), Angle(0, graine % 360, 0), 0.25)
		for i = 0, 5 do
			local a = (graine + i * 61) % 360
			local d = (i == 0) and 0 or (14 + (graine * (i + 3)) % 18)
			local r = (i == 0) and 30 or (12 + (graine * (i + 1)) % 14)
			local x, y = math.cos(math.rad(a)) * d, math.sin(math.rad(a)) * d
			draw.RoundedBox(r, x - r - 2, y - r - 2, (r + 2) * 2, (r + 2) * 2, t.SangBord)
			draw.RoundedBox(r, x - r, y - r, r * 2, r * 2, t.Sang)
		end
	cam.End3D2D()
end

local function cavalier(ent, n)
	local t = T().Cavalier
	local base = ent:GetPos() + ent:GetRight() * 10
	local yaw = (EyePos() - base):Angle().y

	cam.Start3D2D(base + Vector(0, 0, 9), Angle(0, yaw + 90, 90), 0.1)
		local w, h = 70, 86
		draw.RoundedBox(6, -w / 2 - 3, -h / 2 - 3, w + 6, h + 6, t.bord)
		draw.RoundedBox(6, -w / 2, -h / 2, w, h, t.fond)
		draw.SimpleText(tostring(n), MRP.FontCustom(T().CavalierTexte, "extrabold"), 0, 0, t.encre,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

local function anneau(ent, fait)
	local col = fait and T().AnneauFait or T().Anneau
	local pulse = fait and 0 or (math.sin(RealTime() * 4) + 1) * 0.5
	local r = 52 + pulse * 14

	cam.Start3D2D(ent:GetPos() + Vector(0, 0, 0.8), Angle(0, 0, 0), 0.25)
		for i = 0, 3 do surface.DrawCircle(0, 0, r + i, col.r, col.g, col.b, col.a * (1 - i * 0.2)) end
	cam.End3D2D()
end

function ENT:Draw()
	if EyePos():DistToSqr(self:GetPos()) > VUE then return end

	local typ = self:GetNW2String(L.NW.Type, "")

	if typ == "douille" or typ == "arme" or typ == "objet" then
		 
		if self:GetNW2Int(L.NW.Etape, 0) < 2 then self:DrawModel() end
	elseif typ == "corps" then
		contour(self)
	elseif typ == "sang" then
		flaque(self)
	end
end

function ENT:DrawTranslucent()
	if EyePos():DistToSqr(self:GetPos()) > VUE then return end

	local n = self:GetNW2Int(L.NW.Num, 0)
	if n > 0 then cavalier(self, n) end

	local me = LocalPlayer()
	if not L.EstLegiste or not L.EstLegiste(me) or not L.MalletteEnMain(me) then return end

	anneau(self, L.GesteIndice(self) == nil)
end

