-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/sh_wounds.lua























local M = MRP_Medic
local NW = M.NW

 
 
 

M.Zones = {
	{ id = "tete",    label = "Tête" },
	{ id = "torse",   label = "Torse" },
	{ id = "bras_g",  label = "Bras gauche" },
	{ id = "bras_d",  label = "Bras droit" },
	{ id = "jambe_g", label = "Jambe gauche" },
	{ id = "jambe_d", label = "Jambe droite" },
}

M.ZoneLabel = {}
for _, z in ipairs(M.Zones) do M.ZoneLabel[z.id] = z.label end

M.WoundKinds = {
	balle      = { label = "Balle logée",      game = "extraire",   bleeds = true },
	hemorragie = { label = "Hémorragie",       game = "compresser", bleeds = true },
	brulure    = { label = "Brûlure",          game = "compresser" },
	noyade     = { label = "Noyade",           game = "massage" },
	membre     = { label = "Plaie qui saigne", game = "garrot",     bleeds = true },
	plaie      = { label = "Plaie ouverte",    game = "suturer",    bleeds = true },
	fracture   = { label = "Fracture",         game = "attelle" },
}

M.MaxWounds = 3

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

M.MouseSpan = 700

M.Games = {
	compresser = { mech = "pression", label = "Compresser",        hint = "maintenir, la souris vers le bas appuie",
		goal = "Appuyez sur la plaie et gardez la pression dans le vert.",
		need = 3.0, lo = 0.52, hi = 0.80, decay = 0.30, gain = 1.6, wobble = 0.35 },
	massage    = { mech = "rythme",   label = "Massage cardiaque", hint = "sur chaque battement",
		goal = "Appuyez sur le sternum à chaque battement, en rythme.",
		beats = 6, period = 0.6, tol = 0.16, lead = 0.9 },
	garrot     = { mech = "tourner",  label = "Garrot",            hint = "maintenir, va-et-vient pour tourner la tige, relâcher dans le vert",
		goal = "Tournez la tige jusqu'au vert, puis relâchez pour bloquer le garrot.",
		turns = 6, swing = 0.22, over = 1 },
	extraire   = { mech = "pince",    label = "Extraire la balle", hint = "sur la balle pour la saisir, maintenir et tirer doucement vers le bas",
		goal = "Saisissez la balle avec la pince, puis tirez-la doucement vers le bas.",
		radius = 0.075, pull = 0.42, maxSpeed = 1.5 },
	suturer    = { mech = "trace",    label = "Suturer",           hint = "maintenir, l'aiguille de point en point",
		goal = "Recousez la plaie en passant d'un point corail au suivant.",
		marks = 5, radius = 0.06, slack = 0.13, shape = "zigzag" },
	attelle    = { mech = "aligner",  label = "Poser l'attelle",   hint = "aligner l'os, maintenir, relâcher dans le vert",
		goal = "Remettez l'os dans l'axe, puis posez l'attelle en relâchant dans le vert.",
		tol = 0.05, fill = 1.3, lo = 0.70, hi = 0.90 },
}

 
M.Bloc = {
	{ mech = "trace",    label = "Inciser",  hint = "maintenir, suivre la ligne au scalpel",
		goal = "Suivez la ligne au scalpel, d'un point corail au suivant.",
		marks = 4, radius = 0.05, slack = 0.08, shape = "ligne" },
	{ mech = "pression", label = "Réparer",  hint = "maintenir, la souris vers le bas appuie",
		goal = "Gardez la pression dans le vert le temps de réparer.",
		need = 2.5, lo = 0.58, hi = 0.80, decay = 0.34, gain = 1.6, wobble = 0.45 },
	{ mech = "trace",    label = "Refermer", hint = "maintenir, l'aiguille de point en point",
		goal = "Refermez en passant d'un point corail au suivant.",
		marks = 6, radius = 0.05, slack = 0.11, shape = "zigzag" },
}

local MOUSE = { tourner = true, pince = true, trace = true, pression = true, aligner = true }

 
function M.GameUsesMouse(def) return def ~= nil and MOUSE[def.mech] == true end













local function eased(base, tol, len)
	local d = table.Copy(base)
	local function count(v, min) return math.max(min, math.floor(v * len + 0.5)) end
	local function widen(lo, hi, minLo, maxHi)
		local c, half = (lo + hi) / 2, (hi - lo) / 2 * tol
		return math.max(minLo, c - half), math.min(maxHi, c + half)
	end

	local m = d.mech

	if m == "rythme" then
		d.tol = math.min(d.tol * tol, d.period * 0.42)
		d.beats = count(d.beats, 3)
	elseif m == "tourner" then
		d.turns = count(d.turns, 2)
		d.over = math.Clamp(math.floor((d.over or 1) * tol + 0.5), 1, 3)
	elseif m == "pince" then
		d.radius = math.min(d.radius * tol, 0.2)
		d.maxSpeed = d.maxSpeed * tol
		 
		 
		d.pull = math.max(d.pull * len, d.maxSpeed * 0.16)
	elseif m == "trace" then
		d.marks = count(d.marks, 3)
		local step = 0.72 / math.max(d.marks - 1, 1)
		d.radius = math.min(d.radius * tol, step * 0.45)
		d.slack = d.slack * tol
	elseif m == "pression" then
		d.need = math.max(0.8, d.need * len)
		d.lo, d.hi = widen(d.lo, d.hi, 0.12, 0.94)
		d.wobble = (d.wobble or 0) / tol
	elseif m == "aligner" or m == "maintien" then
		if d.tol then d.tol = math.min(d.tol * tol, 0.2) end
		d.lo, d.hi = widen(d.lo, d.hi, 0.15, 1.25)
	elseif m == "precision" then
		d.zone = math.min((d.zone or 0.15) * tol, 0.6)
	elseif m == "points" then
		d.tol = d.tol * tol
		d.marks = count(d.marks or 3, 2)
	elseif m == "taps" then
		d.need = math.max(2, d.need * len)
	end

	return d
end

local easedCache, easedKey = {}, ""

 
 
function M.GameDef(kind, step)
	local base
	if kind == "bloc" then
		step = math.Clamp(step or 1, 1, #M.Bloc)
		base = M.Bloc[step]
	else
		step = 1
		base = M.Games[kind]
	end

	if not base then return nil, kind end

	local tol = M.GameTolerance and M.GameTolerance() or 1
	local len = M.GameLength and M.GameLength() or 1
	if tol == 1 and len == 1 then return base, kind end

	local key = tol .. ":" .. len
	if key ~= easedKey then easedCache, easedKey = {}, key end

	local ck = kind .. ":" .. step
	local d = easedCache[ck]
	if not d or d.mrpBase ~= base then
		d = eased(base, tol, len)
		d.mrpBase = base
		easedCache[ck] = d
	end

	return d, kind
end

 
function M.SeedRand(seed, i)
	local x = math.sin((seed or 1) * 12.9898 + (i or 1) * 78.233) * 43758.5453

	return x - math.floor(x)
end

 
function M.GameZone(def, seed)
	local half = (def.zone or 0.15) / 2

	return half + 0.06 + M.SeedRand(seed, 1) * (1 - 2 * half - 0.12)
end

 
function M.GameMarks(def, seed)
	local n = def.marks or 3
	local out = {}

	for i = 1, n do
		local base = (i - 0.5) / n
		out[i] = math.Clamp(base + (M.SeedRand(seed, i + 3) - 0.5) * (0.5 / n), 0.08, 0.92)
	end

	return out
end

 
function M.GamePass(def, start, t)
	local x = (t - start - (def.lead or 0.6)) / math.max(def.dur or 2.5, 0.2)

	return x
end

 
function M.TraceMarks(def, seed)
	local n = def.marks or 4
	local out = {}

	for i = 1, n do
		local x = 0.14 + (i - 1) / math.max(n - 1, 1) * 0.72
		local j = (M.SeedRand(seed, i + 7) - 0.5)
		local y

		if def.shape == "ligne" then
			y = 0.5 + j * 0.16
		else
			y = (i % 2 == 1 and 0.34 or 0.66) + j * 0.08
		end

		out[i] = { x = x, y = y }
	end

	return out
end

 
function M.BulletSpot(seed)
	return 0.32 + M.SeedRand(seed, 11) * 0.36, 0.26 + M.SeedRand(seed, 12) * 0.2
end

 
function M.BoneOffset(seed)
	local a = 0.16 + M.SeedRand(seed, 13) * 0.16

	return M.SeedRand(seed, 14) < 0.5 and -a or a
end

 
function M.PressureDrift(def, seed, rel)
	local w = def.wobble or 0

	return -(def.decay or 0.3) + w * math.sin(rel * 2.3 + seed % 7) + w * 0.6 * math.sin(rel * 3.9 + seed % 5)
end

 
function M.SegDist(px, py, ax, ay, bx, by)
	local dx, dy = bx - ax, by - ay
	local l2 = dx * dx + dy * dy
	local t = l2 > 0 and math.Clamp(((px - ax) * dx + (py - ay) * dy) / l2, 0, 1) or 0
	local qx, qy = ax + dx * t - px, ay + dy * t - py

	return math.sqrt(qx * qx + qy * qy)
end

 
function M.GameBeat(def, start, t)
	local rel = t - start - (def.lead or 0.8)
	local k = math.floor(rel / def.period + 0.5)

	return k, rel - k * def.period
end

 
 
 

 
function M.DecodeWounds(raw)
	local out = {}

	for part in string.gmatch(raw or "", "[^;]+") do
		local zone, kind, done = string.match(part, "^([%w_]+):([%w_]+):([01])$")

		if zone and M.ZoneLabel[zone] and M.WoundKinds[kind] then
			out[#out + 1] = { zone = zone, kind = kind, done = done == "1" }
		end
	end

	return out
end

function M.EncodeWounds(list)
	local parts = {}

	for i, w in ipairs(list) do
		if i > M.MaxWounds then break end
		parts[#parts + 1] = ("%s:%s:%s"):format(w.zone, w.kind, w.done and "1" or "0")
	end

	return table.concat(parts, ";")
end

 
function M.Wounds(ent)
	if not IsValid(ent) then return {} end

	return M.DecodeWounds(ent:GetNW2String(NW.Wounds, ""))
end

 
function M.NextWound(ent)
	for i, w in ipairs(M.Wounds(ent)) do
		if not w.done then return i, w end
	end

	return nil
end

function M.WoundsLeft(ent)
	local n = 0

	for _, w in ipairs(M.Wounds(ent)) do
		if not w.done then n = n + 1 end
	end

	return n
end

 
function M.WoundAction(w)
	if not w then return "" end

	local kind = M.WoundKinds[w.kind]
	local game = kind and M.Games[kind.game]
	local verb = kind and kind.act or (game and game.label) or "Soigner"

	return ("%s (%s)"):format(verb, string.lower(M.ZoneLabel[w.zone] or w.zone))
end

 
 
 

function M.IsVictim(ent)
	return IsValid(ent) and ent:GetClass() == "prop_ragdoll" and ent:GetNW2String(NW.Victim, "") ~= ""
end

 
 
 
function M.TimeLeftOf(ent)
	if M.IsVictim(ent) then
		local pause = ent:GetNW2String(NW.Pause, "")

		if pause ~= "" then return math.max(0, ent:GetNW2Float(NW.Left, 0)), pause end

		return math.max(0, ent:GetNW2Float(NW.End, 0) - CurTime()), ""
	end

	return M.TimeLeft(ent)
end

 
function M.CareTarget(ent)
	if M.IsVictim(ent) then return ent end

	return M.PatientOf(ent)
end

 
 
 

 
function M.GameOf(ply)
	if not IsValid(ply) then return nil end

	local kind = ply:GetNW2String(NW.MG, "")
	if kind == "" then return nil end

	return kind, ply:GetNW2Entity(NW.MGTarget), ply:GetNW2Float(NW.MGStart, 0), ply:GetNW2Int(NW.MGSeed, 1),
		ply:GetNW2Int(NW.MGStep, 1)
end

 
 
M.GameKey = IN_USE

 
 
 

 
function M.Vitals(ent)
	if not IsValid(ent) then return 0, 0, "flat" end

	local left, pause = M.TimeLeftOf(ent)
	local total = math.max(M.BleedTime(), 1)
	local frac = math.Clamp(left / total, 0, 1)

	if left <= 0 then return 0, 0, "flat" end

	 
	local untreated = M.WoundsLeft(ent)
	local style = pause ~= "" and "ok" or (untreated > 0 and "chaos" or "weak")

	local bpm = pause ~= "" and (72 + math.floor(frac * 12)) or (128 - math.floor(frac * 40))
	local spo2 = math.floor(78 + frac * 20 + (pause ~= "" and 2 or 0))

	return bpm, math.min(spo2, 99), style
end

