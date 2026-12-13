-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/cl_fumee.lua




























 
 
 
local FUMEES = {
	{ "^zmlab2_poison_gas$",      base = 1,   plafond = 1 },
	{ "^zmlab2_mixer_exhaust",    base = 1,   plafond = 2.5 },
	{ "^zmlab2_mixer_liquid",     base = 1,   plafond = 1.5 },
	{ "^zmlab2_filter_exhaust$",  base = 1,   plafond = 1.8 },
	{ "^zmlab2_vent_",            base = 0.5, plafond = 0.9 },
	{ "^zmlab2_frozen_gas$",      base = 1,   plafond = 2 },
}

local regle = {}    

local function fumee(nom)
	local v = regle[nom]
	if v ~= nil then return v end

	v = false
	for _, r in ipairs(FUMEES) do
		if string.find(nom, r[1]) then v = r break end
	end

	regle[nom] = v
	return v
end

local function reglage(cle)
	local v = MRP and MRP.Settings and tonumber(MRP.Settings.Get("mrp_methlab", "fumee_" .. cle))
	return v or MRP_METHLAB.FUMEE_DEFAUT[cle]
end

MRP_METHLAB.Fumee = MRP_METHLAB.Fumee or { dernier = {}, gardees = 0, ecartees = 0 }
local F = MRP_METHLAB.Fumee
F.dernier = F.dernier or {}

 
 
local function cleSource(nom, pos, ent)
	if IsValid(ent) and ent:EntIndex() > 0 then return nom .. "#" .. ent:EntIndex() end
	return string.format("%s@%d,%d,%d", nom, pos.x / 16, pos.y / 16, pos.z / 16)
end

local function ecarter() F.ecartees = F.ecartees + 1 return false end

 
local function garder(nom, pos, ent)
	local r = fumee(nom)
	if not r then return true end

	local densite = math.Clamp(reglage("densite"), 0, 100) / 100
	if densite <= 0 then return ecarter() end

	local ply = LocalPlayer()
	if IsValid(ply) and pos then
		 
		local oeil, vise
		if F.oeil then oeil, vise = F.oeil() else oeil, vise = ply:EyePos(), ply:GetAimVector() end

		local d = pos - oeil
		local dist = d:Length()

		if dist > reglage("distance") then return ecarter() end

		 
		 
		if dist > 250 and d:Dot(vise) < -0.35 * dist then return ecarter() end
	end

	 
	 
	local ecart = math.min(r.base / densite, math.max(r.base, r.plafond))
	local cle = cleSource(nom, pos or vector_origin, ent)
	local t = CurTime()
	local der = F.dernier[cle]

	if der and t - der < ecart - 0.05 then return ecarter() end

	F.dernier[cle] = t
	F.gardees = F.gardees + 1
	return true
end

MRP_METHLAB.FumeeGarder = garder

 
timer.Create("MRP_METHLAB.Fumee.Menage", 30, 0, function()
	local limite = CurTime() - 30
	for cle, t in pairs(F.dernier) do
		if t < limite then F.dernier[cle] = nil end
	end
end)

 
local function visualiser(data)
	local P = zmlab2.PollutionSystem
	local cfg = zmlab2.config.PollutionSystem

	local count = math.Clamp(math.Round(data.amount / 10), 1, 10)
	local rad = 30 * count
	local impact = P.GetSize() + rad
	local nuages = math.Clamp(math.floor(reglage("nuages")), 1, 11)

	 
	local surCercle = math.min(count, nuages - 1)

	if nuages == 1 or count < 2 then surCercle = 0 end

	for i = 0, surCercle - 1 do
		 
		local ang = (360 / surCercle) * i
		local cercle = Vector(math.cos(ang) * rad, math.sin(ang) * rad, 1)

		if cfg.UseTraces == true then
			local tr = zclib.util.TraceLine({
				start = data.pos + cercle + Vector(0, 0, 50),
				endpos = data.pos + cercle - Vector(0, 0, 5000),
				mask = MASK_SOLID_BRUSHONLY,
			}, "PollutionSystem")

			if tr and tr.Hit and tr.HitPos then
				zclib.Effect.ParticleEffect("zmlab2_poison_gas", tr.HitPos, angle_zero)
			end
		else
			zclib.Effect.ParticleEffect("zmlab2_poison_gas", data.pos + cercle, angle_zero)
		end
	end

	zclib.Effect.ParticleEffect("zmlab2_poison_gas", data.pos, angle_zero)

	 
	local ply = LocalPlayer()
	if zclib.util.InDistance(ply:GetPos(), data.pos, impact) and cfg.ImmunityCheck(ply) ~= true then
		if cfg.UseTraces == true then
			local tr = zclib.util.TraceLine({
				start = data.pos + Vector(0, 0, 50),
				endpos = ply:GetPos() + Vector(0, 0, 10),
				mask = MASK_SOLID_BRUSHONLY,
			}, "PollutionSystem")

			if tr and tr.Fraction >= 0.9 then P.ScreenEffect_Add() end
		else
			P.ScreenEffect_Add()
		end
	end
end

function MRP_METHLAB.PoserFumee()
	local E = zclib.Effect
	local origEffet = MRP_METHLAB.Garder("zclib.Effect.ParticleEffect", E.ParticleEffect)
	local origAttache = MRP_METHLAB.Garder("zclib.Effect.ParticleEffectAttach", E.ParticleEffectAttach)

	MRP_METHLAB.Remplacer("zclib.Effect.ParticleEffect", E, "ParticleEffect", function(effet, pos, ang, ent)
		if isstring(effet) and isvector(pos) and not garder(effet, pos, ent) then return end
		return origEffet(effet, pos, ang, ent)
	end)

	MRP_METHLAB.Remplacer("zclib.Effect.ParticleEffectAttach", E, "ParticleEffectAttach", function(effet, type, ent, attache)
		if isstring(effet) and IsValid(ent) and not garder(effet, ent:GetPos(), ent) then return end
		return origAttache(effet, type, ent, attache)
	end)

	if zmlab2.PollutionSystem and zmlab2.PollutionSystem.Visualize then
		MRP_METHLAB.Remplacer("zmlab2.PollutionSystem.Visualize", zmlab2.PollutionSystem, "Visualize", visualiser)
	end
end

