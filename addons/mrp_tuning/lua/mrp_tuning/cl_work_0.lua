-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_work.lua















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local NW = T.NW

 
 
 







local SOUNDS = {
	stroke = { files = { "modernlyrp/tuning/cliquet_01.ogg", "modernlyrp/tuning/cliquet_02.ogg",
		"modernlyrp/tuning/cliquet_03.ogg" }, fallback = "physics/metal/metal_solid_impact_soft%d.wav" },
	done = { files = { "modernlyrp/tuning/serrage_01.ogg" }, fallback = "buttons/lever6.wav" },
	draw = { files = { "modernlyrp/tuning/cle_sortie_01.ogg" }, fallback = "physics/metal/weapon_impact_soft%d.wav" },

	 
	 
	 
	 
	hit = { files = {
		"modernlyrp/tuning/cle_anglaise_coup_01.ogg", "modernlyrp/tuning/cle_anglaise_coup_02.ogg",
		"modernlyrp/tuning/cle_anglaise_coup_04.ogg", "modernlyrp/tuning/cle_anglaise_coup_05.ogg",
		"modernlyrp/tuning/cle_anglaise_coup_06.ogg", "modernlyrp/tuning/cle_anglaise_coup_07.ogg",
		"modernlyrp/tuning/cle_anglaise_coup_08.ogg",
	}, fallback = "physics/metal/metal_solid_impact_hard%d.wav" },
	fixed = { files = { "modernlyrp/tuning/reparation_finie_01.ogg" }, fallback = "buttons/lever7.wav" },
	draw2 = { files = { "modernlyrp/tuning/cle_anglaise_sortie_01.ogg" }, fallback = "physics/metal/weapon_impact_soft%d.wav" },
}

local present = {}

local lastPick = {}

local function soundFor(kind)
	local def = SOUNDS[kind]

	 
	 
	local idx = math.random(#def.files)

	if #def.files > 1 and idx == lastPick[kind] then idx = idx % #def.files + 1 end

	lastPick[kind] = idx

	local path = def.files[idx]

	if present[path] == nil then
		present[path] = file.Exists("sound/" .. path, "GAME")
	end

	if present[path] then return path end

	return def.fallback:format(math.random(1, 3))
end

local SPARK = Material("effects/spark")
local DUST = "particle/particle_smokegrenade"
local RING = Material("effects/select_ring")

local EFFECT = {}

function EFFECT:Init(data)
	local kind = data:GetFlags()
	local pos = data:GetOrigin()
	local normal = data:GetNormal()

	self.m_die = CurTime() + 0.4
	self:SetRenderBounds(Vector(-32, -32, -32), Vector(32, 32, 32))

	if normal:IsZero() then normal = Vector(0, 0, 1) end

	if kind == T.FX_DRAW or kind == T.FX_DRAW2 then
		sound.Play(soundFor(kind == T.FX_DRAW2 and "draw2" or "draw"), pos, 60, 100, 0.7)

		return
	end

	 
	 
	if kind == T.FX_HIT then kind = T.FX_STROKE self.m_hit = true end
	if kind == T.FX_FIXED then kind = T.FX_DONE self.m_fixed = true end

	local emitter = ParticleEmitter(pos)

	if kind == T.FX_STROKE then
		if self.m_hit then
			sound.Play(soundFor("hit"), pos, 70, 100, 0.9)
		else
			sound.Play(soundFor("stroke"), pos, 66, 100, 0.85)
		end

		 
		 
		 
		if emitter then
			for _ = 1, math.random(1, 3) do
				local p = emitter:Add(SPARK, pos)

				if p then
					p:SetVelocity(normal * math.Rand(15, 35) + VectorRand() * 18)
					p:SetGravity(Vector(0, 0, -300))
					p:SetDieTime(math.Rand(0.15, 0.3))
					p:SetStartAlpha(220)
					p:SetEndAlpha(0)
					p:SetStartSize(math.Rand(0.4, 0.8))
					p:SetEndSize(0)
					p:SetStartLength(math.Rand(1, 2))
					p:SetEndLength(0)
					p:SetColor(255, 236, 200)
				end
			end

			if math.random() < 0.4 then
				local p = emitter:Add(DUST, pos + normal * 2)

				if p then
					p:SetVelocity(normal * 8 + VectorRand() * 4)
					p:SetDieTime(math.Rand(0.6, 1))
					p:SetStartAlpha(40)
					p:SetEndAlpha(0)
					p:SetStartSize(1.5)
					p:SetEndSize(math.Rand(5, 8))
					p:SetRoll(math.Rand(0, 360))
					p:SetRollDelta(math.Rand(-1, 1))
					p:SetColor(150, 146, 140)
					p:SetAirResistance(40)
				end
			end
		end
	elseif kind == T.FX_POINT then
		 
		 
		sound.Play(soundFor("done"), pos, 66, 100, 0.55)

		if emitter then
			for _ = 1, 5 do
				local p = emitter:Add(SPARK, pos)

				if p then
					p:SetVelocity(normal * math.Rand(30, 70) + VectorRand() * 30)
					p:SetGravity(Vector(0, 0, -400))
					p:SetDieTime(math.Rand(0.2, 0.4))
					p:SetStartAlpha(240)
					p:SetEndAlpha(0)
					p:SetStartSize(math.Rand(0.6, 1))
					p:SetEndSize(0)
					p:SetStartLength(math.Rand(2, 4))
					p:SetEndLength(0)
					p:SetColor(255, 224, 170)
				end
			end
		end
	elseif kind == T.FX_DONE then
		sound.Play(soundFor(self.m_fixed and "fixed" or "done"), pos, 74, 100, 1)

		 
		 
		 
		if emitter then
			for _ = 1, 14 do
				local p = emitter:Add(SPARK, pos)

				if p then
					p:SetVelocity(normal * math.Rand(60, 140) + VectorRand() * 70)
					p:SetGravity(Vector(0, 0, -500))
					p:SetDieTime(math.Rand(0.3, 0.6))
					p:SetStartAlpha(255)
					p:SetEndAlpha(0)
					p:SetStartSize(math.Rand(0.8, 1.4))
					p:SetEndSize(0)
					p:SetStartLength(math.Rand(3, 6))
					p:SetEndLength(0)
					p:SetColor(255, 214, 150)
					p:SetCollide(true)
					p:SetBounce(0.3)
				end
			end

			for _ = 1, 3 do
				local p = emitter:Add(DUST, pos + normal * 3)

				if p then
					p:SetVelocity(normal * 20 + VectorRand() * 12)
					p:SetDieTime(math.Rand(0.8, 1.3))
					p:SetStartAlpha(60)
					p:SetEndAlpha(0)
					p:SetStartSize(3)
					p:SetEndSize(math.Rand(10, 14))
					p:SetRoll(math.Rand(0, 360))
					p:SetColor(160, 156, 150)
					p:SetAirResistance(60)
				end
			end
		end

		local light = DynamicLight(math.random(1e5, 1e6))

		if light then
			light.pos = pos + normal * 4
			light.r, light.g, light.b = 255, 226, 180
			light.brightness = 2
			light.decay = 600
			light.size = 110
			light.dietime = CurTime() + 0.3
		end

		local ent = data:GetEntity()
		local rarity = IsValid(ent) and ent:GetNW2Int(NW.Rarity, 1) or 1

		self.m_ring = {
			pos = pos + normal * 0.5,
			normal = normal,
			col = MRP.Color.Rarity and MRP.Color.Rarity[rarity] or MRP.Color.Primary,
			born = CurTime(),
		}
		self.m_die = CurTime() + 0.55
	end

	if emitter then emitter:Finish() end
end

function EFFECT:Think()
	return CurTime() < self.m_die
end

function EFFECT:Render()
	local ring = self.m_ring
	if not ring then return end

	local t = math.Clamp((CurTime() - ring.born) / 0.55, 0, 1)
	local ease = 1 - (1 - t) ^ 3
	local col = ring.col

	render.SetMaterial(RING)
	render.DrawQuadEasy(ring.pos, ring.normal, 4 + ease * 26, 4 + ease * 26,
		Color(col.r, col.g, col.b, 255 * (1 - t)), 0)
end

effects.Register(EFFECT, "mrp_tuning_work")

 
 
 

local function S(v) return MRP.S(v) end

 
function T.OrderOn(car)
	if not IsValid(car) then return nil end

	local label = car:GetNW2String(NW.Label, "")
	if label == "" then return nil end

	return {
		label = label,
		slot = car:GetNW2String(NW.Slot, ""),
		rarity = car:GetNW2Int(NW.Rarity, 1),
		duration = car:GetNW2Float(NW.Duration, 1),
		progress = car:GetNW2Float(NW.Progress, 0),
		mech = car:GetNW2Entity(NW.Mech),
		repair = car:GetNW2Bool(NW.Repair, false),
	}
end






local pointCache = setmetatable({}, { __mode = "k" })

function T.OrderPoints(car)
	if not IsValid(car) then return {} end

	local raw = T.PublishedPointsRaw(car)
	local c = pointCache[car]

	if not c or c.raw ~= raw then
		c = { raw = raw, points = T.DecodePoints(raw) }
		pointCache[car] = c
	end

	local progress = T.DecodeProgress(car:GetNW2String(NW.PointDone, ""))

	for i, p in ipairs(c.points) do
		p.done = progress[i] or 0
		p.need = 1
	end

	return c.points
end

 
 
 
function T.AimedPoint(wep, car)
	local ply = LocalPlayer()
	local points = T.OrderPoints(car)
	if #points == 0 then return nil end

	local target, tr = wep:TargetVehicle()
	if not tr or target ~= car then return nil end

	local hitPos = wep.AimAt and wep:AimAt(car, tr, points) or tr.HitPos

	return T.PointAt(car, points, hitPos, ply:GetAimVector())
end

 
 
function T.RecentDone(car, window)
	if not IsValid(car) then return nil end

	local at = car:GetNW2Float(NW.DoneAt, 0)
	if at <= 0 or CurTime() - at > (window or 2.5) then return nil end

	return car:GetNW2String(NW.DoneLabel, ""), CurTime() - at
end

local hud = { alpha = 0, shown = 0, car = nil }


















local function drawCard(a, state)
	local SH = MRP.SH
	local w, h = SH(312), SH(64)
	 
	 
	local x, y = math.floor(ScrW() / 2 - w / 2), math.floor(ScrH() - h - SH(118))
	local pad = SH(MRP.Space.SM)
	local tile = SH(40)
	local col = state.col or MRP.Color.OverlayText

	surface.SetAlphaMultiplier(a)

	MRP.Draw.RoundedBox(x, y, w, h, SH(MRP.Radius.LG), MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, SH(MRP.Radius.LG), SH(1), MRP.Color.OverlayBorder)

	local tx, ty = x + pad, y + (h - tile) / 2
	local grad = state.rarity and MRP.Grad.Rarity[state.rarity]

	if grad then
		MRP.Draw.GradientRounded(tx, ty, tile, tile, SH(MRP.Radius.MD), grad, 20)
		MRP.Icon(state.icon, tx + tile * 0.2, ty + tile * 0.2, tile * 0.6, MRP.Color.OverlayText)
	else
		MRP.Draw.RoundedBox(tx, ty, tile, tile, SH(MRP.Radius.MD), MRP.Alpha(col, 40))
		MRP.Icon(state.icon, tx + tile * 0.2, ty + tile * 0.2, tile * 0.6, col)
	end

	local cx = tx + tile + pad
	local cw = x + w - pad - cx

	 
	MRP.Draw.Text(state.title, MRP.Font.HudTitle, cx, y + pad - SH(2), MRP.Color.OverlayText,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	if state.percent then
		MRP.Draw.Text(state.percent, MRP.Font.HudTitle, x + w - pad, y + pad - SH(2), MRP.Color.OverlaySoft,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end

	 
	local bh = SH(6)
	local by = y + h / 2 - bh / 2 + SH(2)

	MRP.Draw.RoundedBox(cx, by, cw, bh, bh / 2, MRP.Color.OverlayTrack)

	local fill = math.Clamp(state.fraction, 0, 1) * cw

	if fill >= bh then
		MRP.Draw.RoundedBox(cx, by, fill, bh, bh / 2, col)
	end

	 
	MRP.Draw.Text(state.hint, MRP.Font.HudText, cx, y + h - pad + SH(2), state.hintColor or MRP.Color.OverlaySoft,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	surface.SetAlphaMultiplier(1)
end

 
local function cardState(wep)
	local car = wep:TargetVehicle()
	local me = LocalPlayer()

	 
	local doneCar = car or hud.car
	local doneLabel = T.RecentDone(doneCar, 2.2)

	if doneLabel and doneLabel ~= "" and IsValid(doneCar)
		and doneCar:GetNW2Entity(NW.Mech) == me then
		return {
			title = "Pièce montée",
			percent = "100 %",
			fraction = 1,
			col = MRP.Color.Success,
			icon = "check",
			hint = doneLabel,
		}
	end

	if not car then return nil end

	hud.car = car

	local order = T.OrderOn(car)

	if not order then
		 
		local cond = T.ReadCondition(car)

		if cond and T.NeedsRepair(cond) then
			return {
				title = T.DescribeCondition(cond),
				fraction = cond.chassis,
				percent = ("%d %%"):format(math.floor(cond.chassis * 100 + 0.5)),
				col = cond.engine <= 0 and MRP.Color.Danger or MRP.Color.Warning,
				icon = "warning",
				hint = "À réparer : ouvrez le pont (touche {touche:+menu_context}), rubrique « État de la voiture ».",
			}
		end

		return {
			title = "Aucune intervention sur cette voiture",
			fraction = 0,
			col = MRP.Color.OverlaySoft,
			icon = "tool",
			hint = "Faites un devis : sortez la tablette (application Atelier), ou cliquez la voiture avec le cliquet.",
		}
	end

	 
	local rarity = not order.repair and order.rarity or nil
	local col = rarity and MRP.Color.Rarity[rarity] or MRP.Color.OverlayText
	local icon = order.repair and "tool" or T.SlotIcon(order.slot)
	local spanner = wep.ToolKind == "spanner"

	 
	if order.mech == me and order.repair ~= spanner then
		return {
			title = order.label,
			fraction = order.progress,
			percent = ("%d %%"):format(math.floor(order.progress * 100)),
			col = col, rarity = rarity,
			icon = icon,
			hint = order.repair and "Une réparation se fait à la clé anglaise : changez d'outil."
				or "Une pièce se pose à la clé à cliquet : changez d'outil.",
			hintColor = MRP.Color.Warning,
		}
	end

	if order.mech ~= me then
		return {
			title = order.label,
			fraction = order.progress,
			percent = ("%d %%"):format(math.floor(order.progress * 100)),
			col = col, rarity = rarity,
			icon = icon,
			hint = ("Intervention de %s"):format(IsValid(order.mech) and order.mech:Nick() or "un autre mécanicien"),
		}
	end

	 
	 
	local working = wep:GetWorking()
	local target = order.progress

	if working then
		target = math.min(order.progress + FrameTime() / math.max(order.duration, 0.1), order.progress + T.WrenchStep / order.duration)
	end

	if hud.orderCar ~= car or hud.orderLabel ~= order.label then
		hud.orderCar, hud.orderLabel = car, order.label
		hud.shown = order.progress
	end

	hud.shown = math.Approach(hud.shown, target, FrameTime() * 2)
	hud.shown = math.max(hud.shown, order.progress - 0.02)

	local left = math.max(0, math.ceil((1 - order.progress) * order.duration))
	local hint, hintColor

	 
	local point, _, why = T.AimedPoint(wep, car)

	if working and point then
		hint = spanner and ("Réparation : %s, gardez le clic enfoncé"):format(point.name)
			or ("Serrage : %s, %d s restantes"):format(point.name, math.max(left, 1))
	elseif point then
		hint = ("%s : %s"):format((point.name:gsub("^%l", string.upper)), "maintenez le clic gauche")
	else
		local task = wep:GetTask()

		 
		if task ~= "" and task ~= order.label then
			hint, hintColor = task, MRP.Color.Warning
		else
			hint = why or ("Visez un point de serrage, environ %d s de travail"):format(math.max(left, 1))
			hintColor = why and why:find("pont", 1, true) and MRP.Color.Warning or nil
		end
	end

	return {
		title = order.label,
		fraction = hud.shown,
		percent = ("%d %%"):format(math.floor(hud.shown * 100)),
		col = col, rarity = rarity,
		icon = icon,
		hint = hint,
		hintColor = hintColor,
	}
end

 
function T.DrawWorkHUD(wep)
	if not MRP or not MRP.Draw then return end

	local state = cardState(wep)

	hud.alpha = math.Approach(hud.alpha, state and 1 or 0, FrameTime() * 6)

	if state then hud.last = state end
	if hud.alpha <= 0 or not hud.last then return end

	drawCard(hud.alpha, hud.last)
end

 
 
 










local plated = {}

local function holdingWrench(ply)
	local wep = IsValid(ply) and ply:GetActiveWeapon()
	if not IsValid(wep) then return false end

	local class = wep:GetClass()

	 
	 
	return class == T.WrenchClass or class == T.SpannerClass or class == T.SprayClass
end

 
local function shouldShow(car)
	local me = LocalPlayer()
	local order = T.OrderOn(car)
	local mech = order and order.mech or car:GetNW2Entity(NW.Mech)

	if not order and not T.RecentDone(car, 4) then return false end

	return not (mech == me and holdingWrench(me))
end

local function updatePlate(plate, car)
	local order = T.OrderOn(car)

	if order then
		plate.title = order.label
		plate.icon = T.SlotIcon(order.slot)
		plate.subtitle = IsValid(order.mech) and ("Mécanicien : %s"):format(order.mech:Nick()) or "Intervention en attente"
		plate.progress = order.progress
		plate.progressLabel = ("%d %%"):format(math.floor(order.progress * 100))
		plate.tone = "info"

		return
	end

	plate.title = "Pièce montée"
	plate.icon = "check"
	plate.subtitle = T.RecentDone(car, 4) or ""
	plate.progress = 1
	plate.progressLabel = nil
	plate.tone = "success"
end

local function detach(car)
	plated[car] = nil
	if MRP.World then MRP.World.Detach(car) end
end

local function attach(car)
	if plated[car] or not MRP.World or not shouldShow(car) then return end

	plated[car] = true

	local opts = {
		icon = "tool",
		title = "",
		offset = 18,
		maxDist = 420,
		update = function(plate, ent)
			 
			 
			if not shouldShow(ent) then return detach(ent) end

			updatePlate(plate, ent)
		end,
	}

	updatePlate(opts, car)
	MRP.World.Attach(car, opts)
end

 
hook.Add("EntityNetworkedVarChanged", "mrp_tuning.Plate", function(ent, name, _, new)
	if (name == NW.Label and new ~= "") or name == NW.DoneAt then
		timer.Simple(0, function()
			if IsValid(ent) then attach(ent) end
		end)
	end
end)

 
 
timer.Create("mrp_tuning.Plates", 1, 0, function()
	for car in pairs(plated) do
		if not IsValid(car) then
			plated[car] = nil
		elseif not shouldShow(car) then
			detach(car)
		end
	end

	for _, ent in MRP.EachWith("IsGlideVehicle") do
		if not plated[ent] and T.OrderOn(ent) then attach(ent) end
	end
end)

 
 
 







local nextGesture = {}

local function gesture(ply, wep, now)
	if wep.GetWorking and wep:GetWorking() and now >= (nextGesture[ply] or 0) then
		nextGesture[ply] = now + 1.1
		ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_PLACE, true)
	end
end

 
 
 
hook.Add("Think", "mrp_tuning.WrenchGesture", function()
	local now = CurTime()

	if MRP and MRP.EachOfClass then
		for _, wep in MRP.EachOfClass(T.WrenchClass) do
			local ply = wep:GetOwner()
			if IsValid(ply) and ply:IsPlayer() and ply:GetActiveWeapon() == wep then gesture(ply, wep, now) end
		end

		return
	end

	for _, ply in player.Iterator() do
		local wep = ply:GetActiveWeapon()
		if IsValid(wep) and wep:GetClass() == T.WrenchClass then gesture(ply, wep, now) end
	end
end)

 
 
 














local MAX_DIST = 500
local SCALE = 0.06








local MARKER_LIFT = 2

 
 
local function markerAngle()
	local a = EyeAngles()

	a:RotateAroundAxis(a:Up(), -90)
	a:RotateAroundAxis(a:Forward(), 90)

	return a
end









local ACTION = { spanner = "Frappez ici", spray = "Peignez ici" }
local ICON = { spanner = "tool", spray = "palette" }

local function drawMarker(pos, p, rarity, aimed, pass, hint, kind)
	local done = p.done >= 1
	local r = aimed and 76 or 58
	local col = MRP.Color.Rarity and MRP.Color.Rarity[rarity] or MRP.Color.Primary

	cam.Start3D2D(pos, markerAngle(), SCALE)
		if done then
			MRP.Draw.Circle(0, 0, r * 0.7, MRP.Color.Success)
			MRP.Icon("check", -r * 0.45, -r * 0.45, r * 0.9, MRP.Color.OverlayText)
		else
			 
			local t = (RealTime() * 1.1 + (p.phase or 0)) % 1
			local wave = r * (1 + t * 0.7)

			local am = surface.GetAlphaMultiplier()

			surface.SetAlphaMultiplier(am * (1 - t))
			MRP.Draw.Arc(0, 0, wave, 5, 0, 360, col)
			surface.SetAlphaMultiplier(am)

			MRP.Draw.Circle(0, 0, r, MRP.Color.OverlayBg)
			MRP.Draw.Arc(0, 0, r, 9, 0, 360, MRP.Color.OverlayTrack)

			if p.done > 0 then
				MRP.Draw.Arc(0, 0, r, 9, -90, -90 + 360 * p.done, col)
			end

			local ic = r * 0.95
			MRP.Icon(ICON[kind] or "tool", -ic / 2, -ic / 2, ic, aimed and MRP.Color.OverlayText or col)

			 
			 
			if pass == 2 and (aimed or hint) then
				local text = aimed and p.name or (ACTION[kind] or "Serrez ici")

				MRP.Draw.Text(text, MRP.Font.HudStrong, 0, r + 16, MRP.Color.OverlayText,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			end
		end
	cam.End3D2D()
end







hook.Add("PostDrawTranslucentRenderables", "mrp_tuning.WorkPoints", function(depth, sky)
	if depth or sky then return end

	local me = LocalPlayer()
	if not IsValid(me) or not holdingWrench(me) then return end

	local wep = me:GetActiveWeapon()
	local eye = EyePos()

	for _, car in MRP.EachWith("IsGlideVehicle") do
		if car:GetNW2Entity(NW.Mech) == me and T.OrderOn(car)
			and car:GetPos():DistToSqr(eye) < MAX_DIST * MAX_DIST then
			local points = T.OrderPoints(car)
			local rarity = car:GetNW2Int(NW.Rarity, 1)
			local _, aimedIdx = T.AimedPoint(wep, car)
			local kind = IsValid(wep) and wep.ToolKind or nil
			local aim = me:GetAimVector()
			local hintIdx, best = nil, -2

			 
			 
			for i, p in ipairs(points) do
				local wpos = car:LocalToWorld(p.pos)
					+ car:LocalToWorldAngles(p.normal:Angle()):Forward() * MARKER_LIFT

				p.wpos = wpos
				p.phase = p.phase or (i * 0.37) % 1

				if not aimedIdx and p.done < 1 then
					local d = wpos - eye
					d:Normalize()

					local dot = d:Dot(aim)
					if dot > best then hintIdx, best = i, dot end
				end
			end

			for pass = 1, 2 do
				cam.IgnoreZ(pass == 1)
				surface.SetAlphaMultiplier(pass == 1 and 0.28 or 1)

				for i, p in ipairs(points) do
					drawMarker(p.wpos, p, rarity, i == aimedIdx, pass, i == hintIdx, kind)
				end
			end

			surface.SetAlphaMultiplier(1)
			cam.IgnoreZ(false)
		end
	end
end)

