-- oink.industries
-- lua source: addons/mrp_egouts/lua/mrp_egouts/sh_bouches.lua









local E = MRP_Egouts
local B = E.Bouches or {}
E.Bouches = B

B.CLASS = "mrp_egouts_bouche"
B.KIND = "mrp_egouts.bouche"
B.DEF = {
	ouvert = true,     
	maintien = 2.5,    
	ouverte = 5,       
	delai = 30,        
}

local function setting(key)
	local v = MRP.Settings and MRP.Settings.Get and MRP.Settings.Get("mrp_egouts", key)
	if v == nil then return B.DEF[key] end
	return v
end

B.Cfg = {
	Ouvert = function() return setting("ouvert") ~= false end,
	Maintien = function() return math.Clamp(tonumber(setting("maintien")) or B.DEF.maintien, 0.5, 8) end,
	Ouverte = function() return math.Clamp(tonumber(setting("ouverte")) or B.DEF.ouverte, 2, 20) end,
	Delai = function() return math.Clamp(tonumber(setting("delai")) or B.DEF.delai, 0, 600) end,
}

 
function B.Sorties()
	local out = {}
	for _, lb in ipairs(E.Geo and E.Geo.labels or {}) do
		if lb.kind == "bouche" then out[lb.num] = lb end
	end
	return out
end

 
function B.Nearest(pos)
	local best, bd
	for num, lb in pairs(B.Sorties()) do
		if lb.city then
			local d = (pos.x - lb.city[1]) ^ 2 + (pos.y - lb.city[2]) ^ 2
			if not bd or d < bd then best, bd = num, d end
		end
	end
	return best or 1
end

function B.SortieChoices()
	local out = { { value = 0, label = "Automatique (selon l'emplacement)" } }
	local s = B.Sorties()
	for num = 1, 32 do
		if s[num] then out[#out + 1] = { value = num, label = ("%d - %s"):format(num, s[num].name) } end
	end
	return out
end

 
 
function B.Aimed(ply)
	local eye, dir = ply:EyePos(), ply:GetAimVector()
	if dir.z > -0.1 then return nil end
	local best, bd
	for _, e in MRP.EachOfClass(B.CLASS) do
		local p = e:GetPos()
		if p:DistToSqr(eye) < 140 * 140 then
			local t = (p.z - eye.z) / dir.z
			if t > 0 and t < 170 then
				local d = (eye + dir * t):DistToSqr(p)
				if d < 30 * 30 and (not bd or d < bd) then best, bd = e, d end
			end
		end
	end
	return best
end

local function rayHitsBox(orig, dir, mins, maxs, maxDist)
	local tmin, tmax = 0, maxDist
	for _, ax in ipairs({ "x", "y", "z" }) do
		local o, d = orig[ax], dir[ax]
		if math.abs(d) < 1e-6 then
			if o < mins[ax] or o > maxs[ax] then return false end
		else
			local t1, t2 = (mins[ax] - o) / d, (maxs[ax] - o) / d
			if t1 > t2 then t1, t2 = t2, t1 end
			tmin, tmax = math.max(tmin, t1), math.min(tmax, t2)
			if tmin > tmax then return false end
		end
	end
	return true
end

 
function B.AimedLadder(ply, shellPos)
	local orig = ply:EyePos() - shellPos
	local dir = ply:GetAimVector()
	for _, ex in ipairs(E.Geo and E.Geo.exits or {}) do
		local mn = Vector(ex.mins[1] - 6, ex.mins[2] - 6, ex.mins[3])
		local mx = Vector(ex.maxs[1] + 6, ex.maxs[2] + 6, ex.maxs[3])
		if rayHitsBox(orig, dir, mn, mx, 90) then return ex.num end
	end
	return nil
end

 
if not MRP.Settings then return end

MRP.Settings.PoseButton("mrp_egouts",
	"Les bouches d'égout se posent au sol dans l'éditeur de pose ({touche:@mrp_pose}). Chacune mène à la sortie souterraine " ..
	"la plus proche, ou à celle choisie dans sa fiche.")

MRP.Settings.Section("mrp_egouts", "bouches", "Bouches d'égout")
local function reg(def) MRP.Settings.Register("mrp_egouts", def) end
reg({ key = "ouvert", type = "bool", default = B.DEF.ouvert, label = "Ouvertes à tous",
	help = "Coupé : seul le staff peut descendre par une bouche." })
reg({ key = "maintien", type = "number", default = B.DEF.maintien, min = 0.5, max = 8, decimals = 1, suffix = " s",
	label = "Soulever la plaque", help = "Temps de {touche:+use} tenu pour ouvrir une bouche." })
reg({ key = "ouverte", type = "number", default = B.DEF.ouverte, min = 2, max = 20, decimals = 0, suffix = " s",
	label = "Plaque ouverte", help = "Pendant ce temps, d'autres peuvent suivre sans la soulever." })
reg({ key = "delai", type = "number", default = B.DEF.delai, min = 0, max = 600, decimals = 0, suffix = " s",
	label = "Entre deux descentes", help = "Délai pour un même joueur." })

