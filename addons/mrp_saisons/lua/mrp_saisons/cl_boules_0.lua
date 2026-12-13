-- oink.industries
-- lua source: addons/mrp_saisons/lua/mrp_saisons/cl_boules.lua










local S = MRP_Saisons

local FLAKE = Material("particle/snow")
local PUFF = Material("particle/smokesprites_0001")

 
 
 

local EFFECT = {}

function EFFECT:Init(data)
	local pos, normal = data:GetOrigin(), data:GetNormal()

	if normal:IsZero() then normal = Vector(0, 0, 1) end

	local em = ParticleEmitter(pos, false)
	if not em then return end

	for _ = 1, 14 do
		local p = em:Add(FLAKE, pos)

		if p then
			local dir = (normal + VectorRand() * 0.8):GetNormalized()
			local size = math.Rand(1.2, 2.6)

			p:SetVelocity(dir * math.Rand(60, 160))
			p:SetGravity(Vector(0, 0, -400))
			p:SetAirResistance(40)
			p:SetDieTime(math.Rand(0.5, 1))
			p:SetStartAlpha(255)
			p:SetEndAlpha(0)
			p:SetStartSize(size)
			p:SetEndSize(size * 0.6)
			p:SetCollide(true)
			p:SetBounce(0.1)
		end
	end

	for _ = 1, 3 do
		local p = em:Add(PUFF, pos + normal * 2)

		if p then
			p:SetVelocity((normal + VectorRand() * 0.5):GetNormalized() * math.Rand(15, 40))
			p:SetDieTime(math.Rand(0.4, 0.7))
			p:SetStartAlpha(150)
			p:SetEndAlpha(0)
			p:SetStartSize(4)
			p:SetEndSize(math.Rand(12, 18))
			p:SetRoll(math.Rand(0, 360))
			p:SetColor(245, 248, 255)
		end
	end

	em:Finish()
end

function EFFECT:Think() return false end
function EFFECT:Render() end

effects.Register(EFFECT, "mrp_boule_neige")

 
 
 

local flashEnd, flashLen = 0, 1

net.Receive(S.NetFlash, function()
	flashLen = math.Clamp(net.ReadFloat(), 0.1, 5)
	flashEnd = RealTime() + flashLen

	surface.PlaySound("player/footsteps/snow" .. math.random(1, 6) .. ".wav")
end)

 
 
hook.Add("HUDPaintBackground", "MRP_Saisons.Flash", function()
	local left = flashEnd - RealTime()
	if left <= 0 then return end

	local k = left / flashLen
	local white = MRP.Color and MRP.Color.Paper or color_white

	surface.SetDrawColor(white.r, white.g, white.b, 240 * k ^ 0.6)
	surface.DrawRect(0, 0, ScrW(), ScrH())
end)






local suieEnd, suieLen, taches = 0, 3, {}

net.Receive(S.NetSuie, function()
	suieLen = math.Clamp(net.ReadFloat(), 0.5, 8)
	suieEnd = RealTime() + suieLen
	taches = {}

	for i = 1, 18 do
		taches[i] = { x = math.Rand(0, 1), y = math.Rand(0, 1), r = math.Rand(0.06, 0.18), k = math.Rand(0.6, 1) }
	end
end)

hook.Add("HUDPaintBackground", "MRP_Saisons.Suie", function()
	local left = suieEnd - RealTime()
	if left <= 0 then return end

	local k = left / suieLen
	local ink = MRP.Color and MRP.Color.Ink or Color(15, 15, 20)
	local w, h = ScrW(), ScrH()

	 
	surface.SetDrawColor(ink.r, ink.g, ink.b, 235 * math.Clamp((k - 0.55) / 0.45, 0, 1))
	surface.DrawRect(0, 0, w, h)

	 
	draw.NoTexture()
	for _, t in ipairs(taches) do
		local a = 220 * t.k * math.Clamp(k * 1.4, 0, 1)
		if a > 2 then
			surface.SetDrawColor(ink.r, ink.g, ink.b, a)
			local r = t.r * h
			local cx, cy = t.x * w, t.y * h + (1 - k) * h * 0.08
			local poly = {}
			for q = 0, 11 do
				local an = q / 12 * math.pi * 2
				local rr = r * (0.8 + 0.2 * math.sin(an * 3 + t.x * 10))
				poly[#poly + 1] = { x = cx + math.cos(an) * rr, y = cy + math.sin(an) * rr }
			end
			surface.DrawPoly(poly)
		end
	end
end)

 
 
 

net.Receive(S.NetHint, function()
	MRP.Notify(net.ReadString(), "info", 3)
end)

