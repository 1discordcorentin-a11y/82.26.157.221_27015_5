-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/cl_plates.lua
















local F = MRP_Fentanyl

local FX_RANGE = 2500         
local FX_FADE = 500           
local PARTICLE_RANGE = 900    
local ITEM_PLATE = 130        
local SCALE_FULL = 100        

local function pct(q) return ("%d %%"):format(math.floor(q + 0.5)) end

 
 
 

local function buildActions(kind, police)
	local out = {}

	for _, def in ipairs(F.Actions[kind] or {}) do
		if (def.police == true) == police then
			out[#out + 1] = {
				def = def, label = def.label, icon = def.icon, tone = def.tone,
				enabled = function(ent) return (def.ready(ent, LocalPlayer())) == true end,
				 
				why = function(ent) return select(2, def.ready(ent, LocalPlayer())) end,
				onUse = function(ent) F.Send(ent, def.id) end,
			}
		end
	end

	return out
end

local function refreshActions(plate, ent)
	local police = F.IsPolice(LocalPlayer())

	if plate.mrpPolice ~= police or not plate.actions then
		plate.mrpPolice = police
		plate.actions = buildActions(ent.Kind, police)
	end

	 
	 
	for _, act in ipairs(plate.actions) do
		act.label = F.ActionLabel(act.def, ent)
	end
end

 
 
 

 
 
local function goes(kind)
	local def = F.Items[kind]
	return def and def.goes and (", " .. def.goes) or ""
end








local function drainRank(e)
	local left = e:GetSolv()
	if left > (e.mrpDrainLeft or 0) then e.mrpDrainTotal = left end
	e.mrpDrainLeft = left

	local total = math.max(e.mrpDrainTotal or 0, left, 1)
	e.mrpDrainTotal = total

	 
	local rank = total - left + (e:GetAnimKind() == F.A_EJECT and 0 or 1)
	return math.Clamp(rank, 1, total), total
end

local function drainForget(e)
	e.mrpDrainTotal, e.mrpDrainLeft = nil, nil
end

 
local function pending(e)
	if e:GetNW2String(F.NW_MPEND, "") == "" then return nil end
	return math.Clamp(e:GetNW2Float(F.NW_MAMT, 0) + e:GetNW2Float(F.NW_MSPILL, 0), 0, 1)
end

local function pendingText(e)
	local part = pending(e)
	return part and (" (%d %% déjà versés)"):format(math.floor(part * 100 + 0.5)) or ""
end

local Describe = {}

function Describe.reactor(p, e)
	local s = e:GetState()
	p.subtitle = F.ReactorLabel[s]
	p.tone = "default"
	p.progress, p.progressLabel = nil, nil

	if s ~= F.R_DRAINING then drainForget(e) end

	local n = e:GetSolv()
	if s == F.R_IDLE then
		if e:GetPrec() > n then
			p.subtitle = ("Charge %d/%d : amenez le solvant contre le réacteur"):format(e:GetPrec(), F.MaxCharges) .. pendingText(e)
		elseif pending(e) then
			 
			p.subtitle, p.tone = ("Charge %d/%d : finissez de verser les précurseurs"):format(n + 1, F.MaxCharges) .. pendingText(e), "warning"
		elseif n == 0 then
			p.subtitle = "Amenez des précurseurs contre le réacteur"
		elseif n < F.MaxCharges then
			p.subtitle, p.tone = ("%d/%d charges : lancez la chauffe, ou ajoutez une charge"):format(n, F.MaxCharges), "success"
		else
			p.subtitle, p.tone = ("Plein (%d charges) : lancez la chauffe"):format(n), "success"
		end
	elseif s == F.R_HEATING or s == F.R_REACTING then
		p.subtitle = ("%s, %d charge%s"):format(p.subtitle, n, n > 1 and "s" or "")
		p.progress = e:StepProgress()
		p.progressLabel = MRP.Clock(math.max(0, e:GetStateEnd() - CurTime()))
		if not e:GetHooded() then
			p.subtitle = p.subtitle .. " (sans hotte : vapeurs)"
			p.tone = "warning"
		end
	elseif s == F.R_READY then
		 
		p.subtitle = "Prêt : vidangez. Les bacs se remplissent sur l'étagère"
		p.tone = "success"
		p.progress = 1 - (e:StepProgress() or 0)
		p.progressLabel = "Qualité " .. pct(e:GetQuality())
	elseif s == F.R_OVERDONE then
		p.tone = "warning"
		p.progress = math.Clamp((e:GetQuality() - 50) / 50, 0, 1)
		p.progressLabel = "Qualité " .. pct(e:GetQuality())
	elseif s == F.R_RUINED then
		p.tone = "danger"
	elseif s == F.R_DRAINING then
		p.subtitle = ("Vidange : bac %d/%d, sur l'étagère"):format(drainRank(e))
		 
		if not e:IsBusy() then
			p.subtitle, p.tone = p.subtitle .. ". Reprenez la vidange", "warning"
		end
	end
end

function Describe.hood(p, e)
	p.subtitle = e:GetOn() and "En marche" or "À l'arrêt"
	p.tone = e:GetOn() and "success" or "default"
end

function Describe.dryer(p, e)
	p.progress, p.progressLabel, p.tone = nil, nil, "default"
	local free, run, done = e:SlotCounts()

	if run == 0 and done == 0 then
		p.subtitle = ("Rack vide (%d étages) : amenez un bac de pâte contre l'étuve"):format(F.DryerSlots)
		return
	end

	local parts = {}
	if run > 0 then parts[#parts + 1] = run .. " en séchage" end
	if done > 0 then parts[#parts + 1] = done .. (done > 1 and " secs" or " sec") end
	if free > 0 then parts[#parts + 1] = free .. (free > 1 and " libres" or " libre") end
	p.subtitle = "Plateaux : " .. table.concat(parts, ", ")

	if done > 0 then
		p.tone = "success"
		 
		if done > 1 then p.subtitle = p.subtitle .. ". Un plateau sort à chaque geste" end
	end

	 
	local best, left
	for i = 1, F.DryerSlots do
		local st, frac = e:SlotState(i)
		if st == e.SLOT_RUN then
			local remain = e["GetSlotEnd" .. i](e) - CurTime()
			if not left or remain < left then best, left = frac, remain end
		end
	end
	if best then
		p.progress = best
		p.progressLabel = MRP.Clock(math.max(0, left))
	end
end

function Describe.scale(p, e)
	local jar = e:GetHeld()
	p.progress, p.progressLabel, p.tone = nil, nil, "default"

	if e:GetAnimKind() == F.A_POUR then
		local M = F.ManualState and F.ManualState(e) or nil
		p.subtitle = ("Pesée : %.1f g"):format(SCALE_FULL * (M and math.min(1, M.amount or 0) or F.PourFrac(e:AnimProgress())))
		p.tone = "warning"
	elseif not IsValid(jar) then
		p.subtitle = "Posez un bocal vide sur le plateau"
	elseif jar.Kind == "jar" then
		p.subtitle, p.tone = "Bocal en place : amenez le plateau de poudre sèche" .. pendingText(e), "success"
	else
		 
		p.subtitle, p.tone = "Bocal rempli : il reste sur le plateau, reprenez-le", "success"
	end
end

function Describe.press(p, e)
	local s = e:GetState()
	local dose = F.Doses[e:GetDose()] and F.Doses[e:GetDose()].name or "?"
	dose = ("%s (%d cachets par bocal)"):format(string.lower(dose), F.PillsPerJar(e:GetDose()))
	p.progress, p.progressLabel, p.tone = nil, nil, "default"

	if s == F.S_EMPTY then
		if pending(e) then
			p.subtitle, p.tone = "Finissez le versement commencé" .. pendingText(e), "warning"
		elseif not e:GetLoadA() then
			p.subtitle = "Amenez un bocal de poudre secouée contre la presse. Le dosage se règle presse chargée"
		elseif not e:GetLoadB() then
			p.subtitle = "Amenez le liant contre la presse. Le dosage se règle presse chargée"
		else
			p.subtitle = "Chargée, dosage " .. dose .. " : lancez le pressage, ou changez le dosage"
			if e:GetDose() == F.DOSE_HIGH then p.tone = "warning" end
		end
	elseif s == F.S_RUN then
		p.subtitle = "Pressage, dosage " .. dose
		p.progress = e:StepProgress()
		p.progressLabel = MRP.Clock(math.max(0, e:GetStateEnd() - CurTime()))
	else
		p.subtitle = "Pressage fini : amenez une boîte de sachets contre la presse"
		p.tone = "success"
	end
end

local function charges(p, e)
	local n = e:GetUnits()
	if n < 1 then
		p.subtitle = "Vide"
	else
		p.subtitle = (n > 1 and (n .. " charges") or "1 charge") .. goes(e.Kind)
	end
end

Describe.crate = charges
Describe.solvent = charges
Describe.binder = charges

function Describe.ppe(p)
	p.subtitle = "Masque, gants, combinaison"
end

function Describe.paste(p, e)
	p.subtitle = "Qualité " .. pct(e:GetQuality()) .. goes("paste")
end

 
 
function Describe.powder(p, e)
	if e:GetShaken() then
		p.subtitle, p.tone = "Qualité " .. pct(e:GetQuality()) .. ", secoué" .. goes("powder"), "success"
	else
		p.subtitle, p.tone = "Tenez le bocal et secouez la souris", "warning"
		p.progress = e:GetShakeProgress()
		p.progressLabel = e:GetShakeEnd() > CurTime() and "Secouez !" or "Secousse"
	end
end

function Describe.bags(p, e)
	local n = e:GetUnits()
	if n < 1 then
		p.subtitle = "Vide"
	else
		p.subtitle = (n > 1 and (n .. " sachets") or "1 sachet") .. goes("bags")
	end
end

function Describe.jar(p)
	p.subtitle = "Vide" .. goes("jar")
end

function Describe.drytray(p, e)
	p.subtitle = "Qualité " .. pct(e:GetQuality()) .. goes("drytray")
	p.tone = "danger"
end

function Describe.pills(p, e)
	local dose = F.Doses[e:GetDose()] and F.Doses[e:GetDose()].name or "?"
	p.subtitle = ("%d cachets, dosage %s, qualité %s"):format(e:GetUnits(), string.lower(dose), pct(e:GetQuality())) .. goes("pills")
	p.tone = e:GetDose() == F.DOSE_HIGH and "warning" or "default"
end

local function oldVersion()
	return ("Ancienne version : rachetez l'appareil au menu %s"):format(MRP.Keys.Bind("gm_showspare2"))
end

 
 
 
 
 
 
 

local Gesture = {}

function Gesture.reactor(e, anim, p)
	if anim == F.A_POUR then
		local item = e:GetAnimEnt()
		local kind = IsValid(item) and item.Kind or nil

		 
		if kind == "crate" then
			return "Versement des précurseurs", ("charge %d/%d"):format(math.min(e:GetPrec() + 1, F.MaxCharges), F.MaxCharges), p
		end
		if kind == "solvent" then
			return "Versement du solvant", ("charge %d/%d"):format(math.min(e:GetSolv() + 1, F.MaxCharges), F.MaxCharges), p
		end
		return "Versement", nil, p
	end

	if (anim == F.A_DRAIN or anim == F.A_EJECT) and e:GetState() == F.R_DRAINING then
		 
		 
		local rank, total = drainRank(e)
		local part = anim == F.A_DRAIN and p or 1
		return "Vidange", ("bac %d/%d"):format(rank, total), (rank - 1 + part) / total
	end
end

function Gesture.dryer(e, anim, p)
	if anim == F.A_INSERT then return "Enfournement", ("étage %d"):format(e:GetAnimSlot()), p end
	if anim == F.A_EJECT then return "Sortie d'un plateau sec", ("étage %d"):format(e:GetAnimSlot()), p end
end

function Gesture.scale(e, anim, p)
	if anim == F.A_POUR then
		return "Remplissage du bocal", ("pesée %.1f g"):format(SCALE_FULL * F.PourFrac(p)), p
	end
end

function Gesture.press(e, anim, p)
	if anim == F.A_BAG then
		return "Ensachage", ("%d cachets"):format(F.PillsPerJar(e:GetDose())), p
	end

	if anim == F.A_POUR then
		local item = e:GetAnimEnt()
		local kind = IsValid(item) and item.Kind or nil

		if kind == "powder" then return "Versement de la poudre", "dans la trémie", p end
		if kind == "binder" then return "Versement du liant", "dans la trémie", p end
		return "Versement", nil, p
	end
end

local scratch = {}

 
 
 
function F.FocusText(e)
	if not IsValid(e) then return nil end

	local kind = e.Kind
	local def = F.Stations[kind] or F.Items[kind]
	if not def then return nil end

	if e.MRPFentanylStation then
		if not e.GetPrec then return def.name, oldVersion(), nil end

		local gesture = Gesture[kind]
		if gesture and e:IsBusy() then
			local title, detail, frac = gesture(e, e:GetAnimKind(), e:AnimProgress() or 0)
			if title then return title, detail, frac end
		end
	end

	scratch.subtitle = nil
	if Describe[kind] then Describe[kind](scratch, e) end
	return def.name, scratch.subtitle, nil
end

 
 
 

 
local function running(e)
	if not e.MRPFentanylStation or not e.GetPrec then return false end
	if e:IsBusy() then return true end
	local s = e:GetState()
	if e.Kind == "reactor" then return s ~= F.R_IDLE end
	if e.Kind == "dryer" then
		local _, run = e:SlotCounts()
		return run > 0
	end
	if e.Kind == "press" then return s == F.S_RUN end
	return false
end











F.PlateEnts = F.PlateEnts or setmetatable({}, { __mode = "k" })

hook.Add("Think", "MRP_Fentanyl.PlateVisibility", function()
	 
	 
	local focus = not (MRP.Overlay and MRP.Overlay.Active()) and MRP.World.Focus or nil
	local now = CurTime()

	for e in pairs(F.PlateEnts) do
		if not IsValid(e) then
			F.PlateEnts[e] = nil
		else
			local opts = MRP.World.Get(e)
			 
			 
			if not opts then
				F.AttachPlate(e)
				opts = MRP.World.Get(e)
			end
			if opts then
				local docked = e.MRPFentanylItem and IsValid(e:GetDock())
				opts.maxDist = docked and 1 or e.mrpPlateDist
				opts.hideDist = docked and 1 or nil
				opts.always = not docked and (running(e) or F.MyTaskOn(e) ~= nil)
				 
				if e == focus then e.mrpLookT = now end
			end
		end
	end
end)

local ANIM_LABEL = {
	[F.A_POUR] = "Versement", [F.A_INSERT] = "Enfournement",
	[F.A_EJECT] = "Sortie", [F.A_DRAIN] = "Vidange", [F.A_BAG] = "Ensachage",
}

function F.AttachPlate(ent)
	local kind = ent.Kind
	local station = F.Stations[kind] ~= nil
	local def = F.Stations[kind] or F.Items[kind]
	if not def then return end

	 
	 
	local dist = station and F.PlateRange or ITEM_PLATE
	ent.mrpPlateDist = dist
	F.PlateEnts[ent] = true

	MRP.World.Attach(ent, {
		maxDist = dist,    
		 
		 
		 
		select = station,
		title = def.name,
		icon = def.icon,
		speed = 4,
		offset = station and 10 or 6,
		update = function(plate, e)
			plate.progress, plate.progressLabel = nil, nil
			if e.MRPFentanylStation and not e.GetPrec then
				plate.subtitle, plate.tone, plate.actions = oldVersion(), "warning", nil
				return
			end
			refreshActions(plate, e)
			if Describe[kind] then Describe[kind](plate, e) end

			 
			 
			if e.MRPFentanylStation and e:IsBusy() then
				local M = F.ManualState and F.ManualState(e) or nil
				if M then
					local kind = e:GetAnimKind()
					local pour = kind == F.A_POUR or kind == F.A_DRAIN or kind == F.A_BAG
					plate.progress = pour and math.Clamp((M.amount or 0) + (kind == F.A_POUR and (M.spill or 0) or 0), 0, 1) or nil
					plate.progressLabel = (ANIM_LABEL[kind] or "Geste") .. " à la main"
				else
					plate.progress = e:AnimProgress()
					plate.progressLabel = ANIM_LABEL[e:GetAnimKind()]
				end
			end

			 
			local tp, tl = F.MyTaskOn(e)
			if tp then plate.progress, plate.progressLabel = tp, tl end
		end,
	})
end

 
 
 
 
 
 
 
 
 
 
 

local HINT_PERIOD = 0.3
local HINT_DRAW = 600
local hintGlow = Material("sprites/light_glow02_add")

local handy, handyT = {}, 0

 
 
 
 
local function handyItems(now)
	if now < handyT then return handy end
	handyT = now + HINT_PERIOD
	handy = {}

	local me = LocalPlayer()
	if not IsValid(me) then return handy end

	for it in pairs(F.PlateEnts) do
		if IsValid(it) and it.MRPFentanylItem and not IsValid(it:GetDock())
			and it:GetNW2Entity(F.NW_HOLDER) == me then
			handy[#handy + 1] = it
		end
	end

	return handy
end

local function findHints(e, now)
	local found
	local range = F.HintRange * F.HintRange

	for _, sock in ipairs(F.Sockets[e.Kind]) do
		local at = F.Point(e, sock.target)

		for _, it in ipairs(handyItems(now)) do
			if sock.accepts[it.Kind] and at:DistToSqr(it:GetPos()) <= range and F.Accepts(e, sock, it) then
				found = found or {}
				found[#found + 1] = { sock = sock, item = it }
				break
			end
		end
	end

	return found
end

 
function F.DrawSocketHints(e)
	if not F.Sockets[e.Kind] or not e.GetPrec then return end
	if EyePos():DistToSqr(e:GetPos()) > HINT_DRAW * HINT_DRAW then return end

	 
	 
	if e:IsBusy() then
		e.mrpHints = nil
		return
	end

	local now = CurTime()
	if (e.mrpHintT or 0) <= now then
		e.mrpHintT = now + HINT_PERIOD
		e.mrpHints = findHints(e, now)
	end

	local hints = e.mrpHints
	if not hints then return end

	 
	local wave = (now * 1.2) % 1
	local col = MRP.Color.Success

	render.SetMaterial(hintGlow)
	for _, h in ipairs(hints) do
		local at = IsValid(h.item) and F.PourTarget(e, h.sock, h.item) or F.Point(e, h.sock.target)
		render.DrawSprite(at, 9, 9, MRP.Alpha(col, 230))
		render.DrawSprite(at, 9 + 22 * wave, 9 + 22 * wave, MRP.Alpha(col, 170 * (1 - wave)))
	end
end

 
 
 
 
 
 

local LIGHT = {
	heat    = { 255, 120, 40 },
	ready   = { 60, 230, 120 },
	over    = { 255, 140, 20 },
	ruined  = { 255, 110, 30 },
	dryer   = { 255, 150, 60 },
}

local SMOKE = {
	steam   = { 225, 228, 232 },
	fumes   = { 196, 190, 120 },
	ruined  = { 40, 42, 38 },
	exhaust = { 160, 162, 160 },
}

local LOOP_FADE = 0.3      
local LOOP_GLIDE = 0.15    

 
local HOOD_IDLE_PITCH = 55
local HOOD_IDLE_GAIN = 1 / 3
 
 
local MOTOR_IN = { 0.5, 1.5 }

local function emitter(ent)
	if not ent.mrpEmitter then ent.mrpEmitter = ParticleEmitter(ent:GetPos()) end
	ent.mrpEmitter:SetPos(ent:GetPos())
	return ent.mrpEmitter
end

 
 
 
local function patch(ent, key, def)
	local set = ent.mrpLoops
	if not set then
		set = {}
		ent.mrpLoops = set
	end

	local snd = set[key]
	if not snd then
		snd = CreateSound(ent, def[1])
		set[key] = snd
	end

	 
	local level = F.SoundLevel(def.level)
	if snd:GetSoundLevel() ~= level then snd:SetSoundLevel(level) end

	return snd
end

 
 
 
 
F.FxLooping = F.FxLooping or {}









local function loop(ent, key, gain, pitch)
	local def = key and F.Sounds[key] or nil
	if not def then key = nil end

	local cur = ent.mrpLoopKey
	if cur ~= key then
		if cur then ent.mrpLoops[cur]:FadeOut(LOOP_FADE) end
		ent.mrpLoopKey = key
		ent.mrpLoopVol, ent.mrpLoopPitch = nil, nil
	end
	if not def then
		F.FxLooping[ent] = nil
		return
	end

	local vol = math.Clamp(F.SoundVolume(def.volume) * (gain or 1) * (ent.mrpSndGain or 1), 0, 1)
	pitch = pitch or def.pitch[1]

	local snd = patch(ent, key, def)
	F.FxLooping[ent] = ent.mrpLoops

	 
	 
	if not ent.mrpLoopVol or not snd:IsPlaying() then
		snd:PlayEx(vol, pitch)
		ent.mrpLoopVol, ent.mrpLoopPitch = vol, pitch
		return
	end

	if math.abs(vol - ent.mrpLoopVol) > 0.01 then
		snd:ChangeVolume(vol, LOOP_GLIDE)
		ent.mrpLoopVol = vol
	end
	if math.abs(pitch - ent.mrpLoopPitch) > 0.5 then
		snd:ChangePitch(pitch, LOOP_GLIDE)
		ent.mrpLoopPitch = pitch
	end
end

local function near(pos)
	return EyePos():DistToSqr(pos) <= PARTICLE_RANGE * PARTICLE_RANGE
end

local function puff(ent, pos, col, size, alpha, rise, life, spread)
	if not near(pos) then return end
	local p = emitter(ent):Add("particle/smokesprites_000" .. math.random(1, 9), pos + VectorRand() * (spread or 3))
	if not p then return end

	p:SetVelocity(Vector(math.Rand(-8, 8), math.Rand(-8, 8), rise))
	p:SetDieTime(life)
	p:SetStartAlpha(alpha)
	p:SetEndAlpha(0)
	p:SetStartSize(size)
	p:SetEndSize(size * 4)
	p:SetRoll(math.Rand(0, 360))
	p:SetRollDelta(math.Rand(-0.6, 0.6))
	p:SetColor(col[1], col[2], col[3])
	p:SetAirResistance(40)
end

local function glow(ent, pos, col, brightness, size)
	if not near(pos) then return end
	local l = DynamicLight(ent:EntIndex())
	if not l then return end
	l.pos = pos
	l.r, l.g, l.b = col[1], col[2], col[3]
	l.brightness = brightness
	l.decay = 800
	l.size = size
	l.dietime = CurTime() + 0.2
end

 
 
local function exhaust(ent, pos, dir, regime)
	if not near(pos) then return end
	local p = emitter(ent):Add("particle/smokesprites_000" .. math.random(1, 9), pos + VectorRand() * 2)
	if not p then return end

	local col = SMOKE.exhaust
	p:SetVelocity(dir * (math.Rand(45, 70) * (0.35 + 0.65 * regime)) + VectorRand() * 6)
	p:SetAirResistance(60)
	p:SetGravity(Vector(0, 0, 12))
	p:SetDieTime(math.Rand(2.2, 3.4))
	p:SetStartAlpha(120 * regime)
	p:SetEndAlpha(0)
	p:SetStartSize(5)
	p:SetEndSize(26)
	p:SetRoll(math.Rand(0, 360))
	p:SetRollDelta(math.Rand(-0.5, 0.5))
	p:SetColor(col[1], col[2], col[3])
end

 
 
local function hoodRegime(ent, now)
	local r = F.HoodRegime and F.HoodRegime(ent, now)
	if not isnumber(r) then return ent:GetOn() and 1 or 0 end
	return math.Clamp(r, 0, 1)
end

local FX = {}

function FX.reactor(ent, now, gain)
	local s = ent:GetState()
	if s ~= F.R_DRAINING then drainForget(ent) end

	if s == F.R_IDLE or s == F.R_DRAINING then return loop(ent, nil) end

	local head = F.Point(ent, "steam")
	local lamp = F.Point(ent, "light")

	if s == F.R_RUINED then
		loop(ent, "ruined", gain)
		if now >= (ent.mrpNextPuff or 0) then
			ent.mrpNextPuff = now + 0.08
			puff(ent, head, SMOKE.ruined, 10, 190, math.Rand(30, 55), math.Rand(3, 5), 6)
		end
		glow(ent, head, LIGHT.ruined, 1 + math.random(), 120)
		return
	end

	if s == F.R_OVERDONE then
		loop(ent, "overheat", gain)
	else
		loop(ent, "boil", gain * (s == F.R_HEATING and 0.7 or 1))
	end

	 
	local rate = (s == F.R_HEATING) and 0.35 or 0.15
	if now >= (ent.mrpNextPuff or 0) then
		ent.mrpNextPuff = now + rate
		puff(ent, head, SMOKE.steam, 4, 90, math.Rand(25, 40), math.Rand(1.6, 2.6))
	end

	 
	if not ent:GetHooded() and now >= (ent.mrpNextHaze or 0) then
		ent.mrpNextHaze = now + 0.4
		local around = ent:GetPos() + Vector(math.Rand(-60, 60), math.Rand(-60, 60), math.Rand(20, 50))
		puff(ent, around, SMOKE.fumes, 18, 35, math.Rand(2, 6), math.Rand(4, 6), 10)
	end

	 
	if s == F.R_READY then
		glow(ent, lamp, LIGHT.ready, 1.2, 60)
	elseif s == F.R_OVERDONE then
		if math.floor(now * 3) % 2 == 0 then glow(ent, lamp, LIGHT.over, 2, 70) end
	else
		glow(ent, lamp, LIGHT.heat, 0.8 + 0.4 * math.sin(now * 2), 50)
	end
end

function FX.hood(ent, now, gain)
	 
	local on = ent:GetOn()
	if on and not ent.mrpWasOn then ent.mrpRingStart = now end
	ent.mrpWasOn = on

	 
	local regime = hoodRegime(ent, now)
	if regime <= 0.01 then
		ent.mrpExhaust = nil
		return loop(ent, nil)
	end
	loop(ent, "hood", gain * Lerp(regime, HOOD_IDLE_GAIN, 1), Lerp(regime, HOOD_IDLE_PITCH, F.Sounds.hood.pitch[1]))

	 
	 
	local due = (ent.mrpExhaust or 0) + regime
	if due >= 1 then
		due = due - 1
		local dir = F.Dir(ent, "exhaust")
		exhaust(ent, F.Point(ent, "exhaust"), dir, regime)
	end
	ent.mrpExhaust = due
end

function FX.dryer(ent, now, gain)
	local _, run = ent:SlotCounts()
	if run < 1 then return loop(ent, nil) end

	loop(ent, "dryer", gain)
	glow(ent, F.Point(ent, "light"), LIGHT.dryer, 0.9 + 0.2 * math.sin(now * 4), 50)
end

function FX.press(ent, now, gain)
	if ent:GetState() ~= F.S_RUN then return loop(ent, nil) end

	local since = now - ent:GetStateStart()
	loop(ent, "motor", gain * math.Clamp((since - MOTOR_IN[1]) / (MOTOR_IN[2] - MOTOR_IN[1]), 0, 1))
end

 
function F.StationFX(ent)
	local fx = FX[ent.Kind]
	if not fx then return end

	ent.mrpFxSeen = CurTime()

	local dist = EyePos():Distance(ent:GetPos())
	if dist > FX_RANGE then return loop(ent, nil) end

	 
	ent.mrpSndGain = math.Clamp((F.SoundReach() - dist) / FX_FADE, 0, 1)

	fx(ent, CurTime(), math.Clamp((FX_RANGE - dist) / FX_FADE, 0, 1))
end

 
function F.StopFX(ent)
	for _, snd in pairs(ent.mrpLoops or {}) do snd:Stop() end
	ent.mrpLoops, ent.mrpLoopKey = nil, nil
	F.FxLooping[ent] = nil

	if ent.mrpEmitter then
		ent.mrpEmitter:Finish()
		ent.mrpEmitter = nil
	end
end










local FX_STALE = 0.6    

timer.Create("MRP_Fentanyl.FxWatch", 0.5, 0, function()
	local now = CurTime()

	for e, loops in pairs(F.FxLooping) do
		if not IsValid(e) then
			for _, snd in pairs(loops) do snd:Stop() end
			F.FxLooping[e] = nil
		elseif e:IsDormant() or now - (e.mrpFxSeen or 0) > FX_STALE then
			loop(e, nil)
		end
	end
end)

 
 
 

function F.AttachNpcPlate(ent)
	MRP.World.Attach(ent, {
		icon = "user",
		offset = 12,
		update = function(p, e)
			 
			if not F.CanProduce(LocalPlayer()) then
				p.title, p.subtitle, p.tone, p.progress = "Passant", nil, "default", nil
			else
				p.title = "Acheteur"
				p.subtitle = "Posez vos sachets devant lui"
				p.tone = "default"
				p.progress = e:CurrentDemand() / F.Num("demand_max")
				p.progressLabel = ("Demande : %d"):format(math.floor(e:CurrentDemand()))
			end
		end,
	})
end

 
 
 
 
 
 
 
 

local RING_TIME = 6
local ringGlow = Material("sprites/light_glow02_add")

local function ringAlpha(e, now)
	local a = 0
	if e.mrpRingStart then
		local t = now - e.mrpRingStart
		if t < RING_TIME then a = math.min(1, t * 4) * math.Clamp((RING_TIME - t) / 1.5, 0, 1) end
	end
	if e.mrpLookT and now - e.mrpLookT < 1.5 then a = math.max(a, 0.45) end
	return a
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Fentanyl.HoodRings", function(depth, sky)
	if depth or sky then return end
	local now = CurTime()

	for e in pairs(F.PlateEnts) do
		 
		 
		local owner = IsValid(e) and e.Getowning_ent and e:Getowning_ent()
		if not IsValid(owner) and IsValid(e) and e.CPPIGetOwner then owner = e:CPPIGetOwner() end

		if IsValid(e) and e.Kind == "hood" and owner == LocalPlayer() and EyePos():DistToSqr(e:GetPos()) < 1500 * 1500 then
			local a = ringAlpha(e, now)
			if a > 0.01 then
				local on = e:GetOn()
				local col = on and MRP.Color.Success or MRP.Color.Warning
				local base = e:GetPos() + Vector(0, 0, 1.5)

				cam.Start3D2D(base, Angle(0, 0, 0), 1)
					MRP.Draw.Circle(0, 0, F.HoodRange, MRP.Alpha(col, 22 * a))
					MRP.Draw.Arc(0, 0, F.HoodRange, 3, 0, 360, MRP.Alpha(col, 220 * a))
					 
					local wave = (now * 0.8) % 1
					MRP.Draw.Arc(0, 0, F.HoodRange * wave, 2, 0, 360, MRP.Alpha(col, 120 * a * (1 - wave)))
				cam.End3D2D()

				 
				if on then
					render.SetMaterial(ringGlow)
					for _, r in MRP.EachOfClass("mrp_fentanyl_reactor") do
						if r:GetPos():DistToSqr(e:GetPos()) <= F.HoodRange * F.HoodRange then
							local top = r:LocalToWorld(Vector(0, 0, r:OBBMaxs().z + 6))
							render.DrawSprite(top, 22, 22, MRP.Alpha(col, 200 * a))
						end
					end
				end
			end
		end
	end
end)

 
 
 
 
 
 

local KIND_OF = {}

hook.Add("MRP.Inventory.ItemDetail", "MRP_Fentanyl", function(item)
	if not next(KIND_OF) then
		for kind, def in pairs(F.Items) do KIND_OF[def.class] = kind end
	end

	local kind = KIND_OF[item.class]
	if not kind then return end

	local d = istable(item.data) and item.data or {}
	local u, q = math.floor(tonumber(d.u) or 0), tonumber(d.q) or 0

	if kind == "crate" or kind == "solvent" or kind == "binder" then
		return u < 1 and "Vide" or (u > 1 and (u .. " charges") or "1 charge")
	elseif kind == "bags" then
		return u < 1 and "Vide" or (u > 1 and (u .. " sachets") or "1 sachet")
	elseif kind == "jar" then
		return "Vide"
	elseif kind == "ppe" then
		return "Masque, gants, combinaison"
	elseif kind == "powder" then
		return "Qualité " .. pct(q) .. (d.s and ", secoué" or "")
	elseif kind == "pills" then
		local dose = F.Doses[tonumber(d.d) or 0]
		return ("%d cachets - %s - %s"):format(u, dose and string.lower(dose.name) or "?", pct(q))
	end

	return "Qualité " .. pct(q)
end)

 
 
timer.Simple(0, function()
	for _, e in ipairs(ents.GetAll()) do
		if e.MRPFentanylStation or e.MRPFentanylItem then
			F.AttachPlate(e)

			 
			 
			if e.mrpLoop then
				e.mrpLoop:Stop()
				e.mrpLoop, e.mrpLoopPath = nil, nil
			end
		end
	end
end)

