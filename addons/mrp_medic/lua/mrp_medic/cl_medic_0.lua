-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/cl_medic.lua

















local M = MRP_Medic
local NW = M.NW

 
 
local DOWN_OVERLAY = "mrp_medic.down"

local function hidden()
	if not MRP.Draw then return true end

	local O = MRP.Overlay
	if not (O and O.Active()) then return false end
	if not (O.Has and O.Has(DOWN_OVERLAY)) then return true end

	for _, name in ipairs(O.List()) do
		if name ~= DOWN_OVERLAY then return true end
	end

	return false
end








timer.Create("MRP_Medic.ScaleWatch", 0.1, 0, function()
	for _, ply in player.Iterator() do
		if not ply:Alive() then
			local rag = ply:GetRagdollEntity()

			if IsValid(rag) and IsValid(ply:GetNW2Entity("MRPMed.Corpse")) and not rag:GetNoDraw() then
				rag:SetNoDraw(true)
			end
		end
	end
end)

 
 
 

function M.Act(action, ent)
	net.Start(M.Net.Act)
	MRP.Net.WriteString(action, 16)
	net.WriteEntity(IsValid(ent) and ent or NULL)
	net.SendToServer()
end

local function me() return LocalPlayer() end

 
 
 
local function busy()
	local ply = me()
	return M.GestureOf(ply) ~= nil or M.DefibOf(ply) ~= nil or M.GameOf(ply) ~= nil
end

 
local function treatAction(target, free)
	return {
		label = "Soigner", icon = "medkit",
		enabled = function(ent)
			local p = target(ent)
			return free(ent) and IsValid(p) and M.NextWound(p) ~= nil
		end,
		why = function(ent)
			local p = target(ent)
			if IsValid(p) and not M.NextWound(p) then return "Blessures soignées." end
			return "Pas maintenant."
		end,
		onUse = function(ent) M.Act("treat", ent) end,
	}
end

local function treatLabel(action, patient)
	if not action or not IsValid(patient) then return end

	local _, w = M.NextWound(patient)
	action.label = w and M.WoundAction(w) or "Blessures soignées"
end

 
 
 
 
 
 
 

local function bodyTitle(patient)
	return M.IsGrave(patient) and "Blessé grave" or "Blessé"
end

local function bodyUpdate(plate, ent)
	local patient = M.PatientOf(ent)
	if not IsValid(patient) then return end

	local left, pause = M.TimeLeft(patient)
	local parts = { MRP.Clock(left) }

	if pause == "stable" then parts[#parts + 1] = "stabilisé"
	elseif pause == "bed" then parts[#parts + 1] = "soins en cours" end

	if M.IsGrave(patient) then parts[#parts + 1] = "à l'hôpital" end

	plate.title = bodyTitle(patient)
	plate.subtitle = table.concat(parts, ", ")
	plate.tone = pause ~= "" and "success" or (left < 30 and "danger" or "warning")

	if plate.mrpDefibAction then
		plate.mrpDefibAction.label = plate.mrpShocking(ent) and "Choquer" or "Réanimer"
	end

	treatLabel(plate.mrpTreatAction, patient)

	 
	local drag = plate.mrpDragAction
	if drag then
		if M.DraggedBy(me()) == patient then
			drag.label = "Lâcher le brancard"
		elseif M.StretcherUnder(patient) then
			drag.label = "Pousser le brancard"
		else
			drag.label = "Mettre sur un brancard"
		end
	end
end

local function compressAction()
	return {
		label = "Comprimer la plaie", icon = "medkit",
		enabled = function(ent)
			return not busy() and M.Bandages(me()) > 0 and not IsValid(M.DraggedBy(me()))
		end,
		why = function() return M.Bandages(me()) > 0 and "Pas maintenant." or "Il vous faut des bandages." end,
		onUse = function(ent) M.Act("bandage", ent) end,
	}
end

 
 
local function kitAction()
	return {
		label = "Stabiliser (kit de la police)", icon = "shield",
		visible = function() return M.Kits(me()) > 0 end,
		enabled = function(ent)
			local patient = M.PatientOf(ent)
			return IsValid(patient) and not busy() and M.Kits(me()) > 0 and not IsValid(M.DraggedBy(me()))
				and patient:GetNW2String(M.NW.Pause, "") == ""
		end,
		why = function(ent)
			local patient = M.PatientOf(ent)
			if IsValid(patient) and patient:GetNW2String(M.NW.Pause, "") ~= "" then return "Déjà stabilisé." end
			return "Pas maintenant."
		end,
		onUse = function(ent) M.Act("kit", ent) end,
	}
end

 
local function bodyPlate(medic, secours)
	local opts = {
		icon = "heart", title = "Blessé", center = true, offset = 18,
		maxDist = 170, speed = 9, select = (medic or secours) or nil,
		update = bodyUpdate,
	}

	if not medic and not secours then
		opts.select = true
		opts.actions = { kitAction(), compressAction() }
		return opts
	end

	local function free(ent)
		local patient = M.PatientOf(ent)
		return IsValid(patient) and not busy() and not IsValid(M.DraggedBy(me()))
			and patient:GetNW2String(M.NW.Pause, "") ~= "bed"
	end

	local drag = {
		label = "Mettre sur un brancard", icon = "arrowright",
		enabled = function(ent)
			local patient = M.PatientOf(ent)
			if not IsValid(patient) or busy() then return false end
			if M.DraggedBy(me()) == patient then return true end
			if IsValid(M.DraggedBy(me())) then return false end

			local carrier = patient:GetNW2Entity(M.NW.Carrier)
			return not IsValid(carrier) and patient:GetNW2String(M.NW.Pause, "") ~= "bed"
		end,
		why = function(ent)
			local patient = M.PatientOf(ent)
			if IsValid(patient) and IsValid(patient:GetNW2Entity(M.NW.Carrier)) then return "Un collègue pousse ce brancard." end
			return "Pas maintenant."
		end,
		onUse = function(ent) M.Act("drag", ent) end,
	}

	 
	 
	local function shocking(ent)
		local p = M.PatientOf(ent)
		return IsValid(p) and M.DefibOf(me()) == p
	end

	local defib = {
		label = "Réanimer", icon = "heart",
		enabled = function(ent)
			if shocking(ent) then return true end
			local p = M.PatientOf(ent)
			return free(ent) and IsValid(p) and not M.IsGrave(p) and M.WoundsLeft(p) == 0
		end,
		why = function(ent)
			local p = M.PatientOf(ent)
			if IsValid(p) and M.IsGrave(p) then
				return secours and "Blessure grave : il lui faut un médecin." or "Blessure grave : brancard, puis bloc opératoire."
			end
			if IsValid(p) and M.WoundsLeft(p) > 0 then return "Soignez d'abord ses blessures." end
			return "Pas maintenant."
		end,
		onUse = function(ent) M.Act(shocking(ent) and "strike" or "defib", ent) end,
	}

	local treat = treatAction(M.PatientOf, free)

	opts.mrpDefibAction = defib
	opts.mrpTreatAction = treat
	opts.mrpShocking = shocking

	 
	 
	 
	if secours then
		treat.visible = function() return M.Secouriste(me(), "treat") end
		defib.visible = function() return M.Secouriste(me(), "defib") end
		opts.actions = { treat, defib, kitAction(), compressAction() }
		return opts
	end

	opts.mrpDragAction = drag
	opts.actions = {
		treat,
		defib,
		drag,
		compressAction(),
	}

	return opts
end

 
 
local function victimPlate()
	local function itself(ent) return ent end
	local function free(ent) return M.IsVictim(ent) and not busy() and not IsValid(M.DraggedBy(me())) end
	local function shocking(ent) return M.DefibOf(me()) == ent end

	local treat = treatAction(itself, free)
	local defib = {
		label = "Réanimer", icon = "heart",
		enabled = function(ent) return shocking(ent) or (free(ent) and M.WoundsLeft(ent) == 0) end,
		why = function(ent) return M.WoundsLeft(ent) > 0 and "Soignez d'abord ses blessures." or "Pas maintenant." end,
		onUse = function(ent) M.Act(shocking(ent) and "strike" or "defib", ent) end,
	}

	return {
		icon = "heart", title = "Passant", center = true, offset = 18,
		maxDist = 170, speed = 9, select = true,
		update = function(plate, ent)
			local left = M.TimeLeftOf(ent)

			plate.title = ent:GetNW2String(M.NW.VName, "Passant")
			plate.subtitle = MRP.Clock(left) .. ", urgence de la ville"
			plate.tone = left < 30 and "danger" or "warning"

			treatLabel(treat, ent)
			defib.label = shocking(ent) and "Choquer" or "Réanimer"
		end,
		actions = { treat, defib },
	}
end

local function ambulancePlate()
	local function aboard(veh)
		 
		local pub = veh:GetNW2Int(M.NW.Aboard or "MRPMed.Aboard", -1)
		if pub >= 0 then return pub end

		local n = 0
		for _, ply in player.Iterator() do
			if M.IsDown(ply) and ply:InVehicle() and M.VehicleOf(ply:GetVehicle()) == veh then n = n + 1 end
		end
		return n
	end

	return {
		icon = "medkit", title = "Ambulance", center = true, offset = 50,
		maxDist = 260, speed = 9, select = true,
		update = function(plate, veh)
			local n = aboard(veh)
			plate.subtitle = n == 0 and "Aucun blessé à bord" or (n == 1 and "1 blessé à bord" or (n .. " blessés à bord"))
		end,
		actions = {
			{
				label = "Installer le blessé", icon = "arrowdown",
				enabled = function() return IsValid(M.DraggedBy(me())) and not busy() end,
				why = function() return "Poussez d'abord un blessé sur un brancard." end,
				onUse = function(veh) M.Act("load", veh) end,
			},
			{
				label = "Sortir le blessé", icon = "arrowup",
				enabled = function(veh) return not IsValid(M.DraggedBy(me())) and not busy() and aboard(veh) > 0 end,
				why = function(veh) return aboard(veh) == 0 and "Aucun blessé à bord." or "Lâchez d'abord votre brancard." end,
				onUse = function(veh) M.Act("unload", veh) end,
			},
		},
	}
end

 
function M.BedPlate(medic)
	local opts = {
		icon = "medkit", title = "Lit d'hôpital", offset = 30, maxDist = 220,
		update = function(plate, ent)
			local patient = ent:GetPatient()

			if IsValid(patient) and ent:GetNW2Bool("MRPMed.Op", false) then
				plate.subtitle = "Opération en cours"
				plate.tone = "info"
				plate.progress = nil
				plate.progressLabel = nil
			elseif IsValid(patient) and ent:GetFin() > 0 then
				local total = math.max(ent:GetDuree(), 0.1)
				local left = math.max(0, ent:GetFin() - CurTime())

				 
				local bloc = ent:GetNW2Bool("MRPMed.Bloc", M.BlocOn() and M.Severity())
				plate.subtitle = bloc and "Au bloc : à opérer" or "Soins en cours"
				plate.tone = bloc and "warning" or "info"
				plate.progress = 1 - left / total
				plate.progressLabel = ("%d s"):format(math.ceil(left))
			else
				plate.subtitle = "Libre"
				plate.tone = "default"
				plate.progress = nil
				plate.progressLabel = nil
			end
		end,
	}

	if medic then
		opts.speed = 9
		opts.select = true
		opts.actions = {
			{
				label = "Coucher le blessé", icon = "check",
				enabled = function(ent) return IsValid(M.DraggedBy(me())) and not IsValid(ent:GetPatient()) and not busy() end,
				why = function(ent) return IsValid(ent:GetPatient()) and "Ce lit est occupé." or "Poussez d'abord un blessé sur un brancard." end,
				onUse = function(ent) M.Act("bed", ent) end,
			},
			{
				label = "Opérer", icon = "medkit",
				 
				visible = function() return M.BlocOn() and M.Severity() end,
				enabled = function(ent)
					return M.BlocOn() and IsValid(ent:GetPatient()) and not ent:GetNW2Bool("MRPMed.Op", false)
						and ent:GetNW2Bool("MRPMed.Bloc", true)
						and not busy() and not IsValid(M.DraggedBy(me()))
				end,
				why = function(ent)
					if not M.BlocOn() then return "Le lit soigne seul." end
					if IsValid(ent:GetPatient()) and not ent:GetNW2Bool("MRPMed.Bloc", true) then return "Blessé léger : le lit le soigne seul." end
					if not IsValid(ent:GetPatient()) then return "Aucun patient." end
					if ent:GetNW2Bool("MRPMed.Op", false) then return "Un collègue opère." end
					return "Pas maintenant."
				end,
				onUse = function(ent) M.Act("operate", ent) end,
			},
		}
	end

	return opts
end

 
 
local plated = {}    

local function setPlate(ent, key, make)
	if plated[ent] == key then return end
	plated[ent] = key
	MRP.World.Attach(ent, make())
end

local function dropPlate(ent)
	if plated[ent] == nil then return end
	plated[ent] = nil
	if IsValid(ent) then MRP.World.Detach(ent) end
end

timer.Create("MRP_Medic.Plates", 0.25, 0, function()
	local ply = me()
	if not IsValid(ply) or not MRP.World then return end

	 
	local medic = M.IsMedic(ply) and not M.GameOf(ply)
	 
	local secours = not medic and not M.GameOf(ply) and M.Secouriste(ply)
	local seen = {}

	 
	 
	 
	if medic or secours then
		 
		for _, p in player.Iterator() do
			if p ~= ply and M.IsDown(p) then
				local body = M.BodyOf(p)
				if body then
					seen[body] = true
					setPlate(body, medic and "medic" or "secours", function() return bodyPlate(medic, secours) end)
				end
			end
		end
	end

	 
	if medic and not ply:InVehicle() then
		for _, veh in ipairs(ents.FindInSphere(ply:GetPos(), 600)) do
			if veh.IsGlideVehicle and M.IsAmbulance(veh) then
				seen[veh] = true
				setPlate(veh, "ambulance", ambulancePlate)
			elseif M.IsVictim(veh) then
				seen[veh] = true
				setPlate(veh, "victim", victimPlate)
			end
		end
	end

	 
	if medic then
		for _, bed in MRP.EachOfClass(M.Config.Class.Bed) do
			seen[bed] = true
			setPlate(bed, "bed", function() return M.BedPlate(true) end)
		end
	end

	for ent in pairs(plated) do
		if not seen[ent] then dropPlate(ent) end
	end
end)

 
 
 

local function SH(n) return MRP.SH(n) end

 
 
local function stickerHints(list)
	local St = MRP.Sticker
	local font, keyFont = MRP.Font.HudText, MRP.Font.HudStrong
	local gap, inner = SH(MRP.Space.MD), SH(MRP.Space.XS)

	local total = 0

	for i, h in ipairs(list) do
		h.kw = MRP.TextWidth(h[1], keyFont) + SH(6) * 2
		h.lw = MRP.TextWidth(h[2], font)
		total = total + h.kw + inner + h.lw + (i > 1 and gap or 0)
	end

	local cx = (ScrW() - total) / 2
	local cy = ScrH() - SH(111) - SH(12)

	for i, hnt in ipairs(list) do
		if i > 1 then cx = cx + gap end

		St.Key(hnt[1], cx, cy, false)
		cx = cx + hnt.kw + inner

		St.Text(hnt[2], font, cx, cy, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx + hnt.lw
	end
end

 
local function hints(list)
	if #list == 0 then return end
	if MRP.Sticker and MRP.Sticker.Key then return stickerHints(list) end

	local font, keyFont = MRP.Font.HudText, MRP.Font.HudStrong
	local gap, inner = MRP.SH(MRP.Space.MD), MRP.SH(MRP.Space.XS)

	surface.SetFont(keyFont)
	local _, th = surface.GetTextSize("M")

	local total = 0

	for i, h in ipairs(list) do
		h.kw = MRP.TextWidth(h[1], keyFont)
		h.lw = MRP.TextWidth(h[2], font)
		total = total + h.kw + inner + h.lw + (i > 1 and gap or 0)
	end

	local padX, padY = MRP.SH(MRP.Space.SM), MRP.SH(MRP.Space.XS)
	local w, h = total + padX * 2, th + padY * 2
	local x, y = (ScrW() - w) / 2, ScrH() - h - MRP.SH(111)
	local r = MRP.SH(MRP.Radius.MD)

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayGlass)
	MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	local cx = x + padX

	for i, hnt in ipairs(list) do
		if i > 1 then cx = cx + gap end

		MRP.Draw.Text(hnt[1], keyFont, cx, y + padY, MRP.Brand.Peach)
		cx = cx + hnt.kw + inner

		MRP.Draw.Text(hnt[2], font, cx, y + h / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx + hnt.lw
	end
end

 
local function useKey()
	return MRP.Keys.Bind("+use")
end













M.HintsId = "mrp_medic"

local DEFIB_HINTS = { { bind = "+use", text = "Choquer dans le vert" } }
local DRAG_HINTS = { { bind = "+use", text = "Installer (ambulance ou lit)" } }
local WHEEL_HINTS = { { keyText = "Molette", text = "Choisir l'action" } }

local function careHints(ply)
	if not IsValid(ply) or M.IsDown(ply) then return nil end
	if M.GameOf(ply) then return M.GameHints and M.GameHints(ply) or nil end
	if M.DefibOf(ply) then return DEFIB_HINTS end
	if IsValid(M.DraggedBy(ply)) then return DRAG_HINTS end
end

local function plateHints(ply)
	if not IsValid(ply) or not (M.IsMedic(ply) or M.Secouriste(ply)) or busy() then return nil end

	local W = MRP.World
	local ent = W and W.Hovered and W.Hovered()
	local kind = IsValid(ent) and plated[ent]
	if not kind then return nil end

	 
	if kind == "bed" and not (M.BlocOn() and M.Severity()) then return nil end

	return WHEEL_HINTS
end

local function hintsShown()
	return MRP.Hints and MRP.Hints.ShowsSource and MRP.Hints.ShowsSource(M.HintsId)
end

local function provideHints()
	local H = MRP.Hints
	if not (H and H.Provide) then return end

	H.Provide(M.HintsId, careHints, { priority = 5, vehicle = true })
	H.Provide(M.HintsId .. ".plaque", plateHints, { priority = -1 })
end

provideHints()
hook.Add("Initialize", "MRP_Medic.Hints", provideHints)

local GESTURE = { heal = "Soins", stable = "Stabilisation", bandage = "Bandage", kit = "Stabilisation" }

 
 
local gestureRing

local function drawGesture(ply)
	if not MRP.HoldRing then return false end

	local _, start, finish, kind = M.GestureOf(ply)
	gestureRing = gestureRing or MRP.HoldRing.New()

	return MRP.HoldRing.Paint(gestureRing, kind ~= nil, start or 0, finish or 0,
		GESTURE[kind] or "", { key = false })
end

local K_SHOCK = "medic.shock"
 
local DEFIB_GOAL = "Choquez quand le curseur passe dans le vert"
local lastHits = 0

local function drawDefib(ply)
	local NWK = M.NW
	local target = M.DefibOf(ply)
	local now = CurTime()

	local w, h = MRP.SH(360), MRP.SH(16)
	local x, y = (ScrW() - w) / 2, ScrH() / 2 + MRP.SH(70)
	local r = h / 2

	local zone, width = ply:GetNW2Float(NWK.DZone, 0.5), ply:GetNW2Float(NWK.DWidth, 0.2)
	local cursor = M.DefibCursor(ply:GetNW2Float(NWK.DStart, 0), ply:GetNW2Float(NWK.DPeriod, 1), now)

	 
	local need = M.DefibHits()
	local hits = ply:GetNW2Int(NWK.DHits, 0)

	 
	if IsValid(target) and M.DrawMonitor then
		local my = y - MRP.SH(26) - MRP.SH(118)
		local mh = M.DrawMonitor(target, x, my, w)
		local since = now - (M.FxEvents and M.FxEvents.shock or -10)

		if since < 0.35 then
			MRP.Draw.RoundedBox(x, my, w, mh, MRP.SH(MRP.Radius.MD), MRP.Alpha(MRP.Color.OverlayText, 110 * (1 - since / 0.35)))
		end
	end

	local St = MRP.Sticker

	if St and St.Bar then
		 
		 
		 
		if hits > (lastHits or 0) then St.Mark(K_SHOCK) end
		lastHits = hits

		St.Text("Réanimation", MRP.Font.HudStrong, x, y - SH(26), MRP.Color.OverlayText)

		local cw = SH(120)
		local cx = x + w - cw
		local ch = SH(10)
		local cy = y - SH(19) - SH(2)

		St.Text(("Charge %d/%d"):format(hits, need), MRP.Font.HudText, cx - SH(MRP.Space.SM), y - SH(26),
			MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)

		local pc = St.Push(cx + cw / 2, cy + ch / 2, 1 + 0.25 * St.Bounce(St.Since(K_SHOCK), 0.3))
		St.Bar(cx, cy, cw, ch, hits / math.max(need, 1), MRP.Brand.Coral)
		St.Pop(pc)

		St.Pill(x, y, w, h, MRP.Color.OverlayBg)

		local inset = h * 0.18
		local zx = x + w * (zone - width / 2)
		MRP.Draw.RoundedBox(zx, y + inset, w * width, h - inset * 2, (h - inset * 2) / 2, MRP.Alpha(MRP.Color.Success, 190))

		local inZone = math.abs(cursor - zone) <= width / 2
		local kx = x + w * cursor
		local kw = SH(5)

		MRP.Draw.RoundedBox(kx - kw / 2, y - SH(5), kw, h + SH(10), kw / 2,
			inZone and MRP.Color.Success or MRP.Brand.Paper)

		if IsValid(target) then
			local left = M.TimeLeftOf(target)
			St.Text(("Patient : %s"):format(MRP.Clock(left)), MRP.Font.HudText, x, y + h + SH(8),
				left < 30 and MRP.Color.Danger or MRP.Color.OverlaySoft)
		end

		St.Text(DEFIB_GOAL, MRP.Font.HudText, x + w, y + h + SH(8), MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)

		hints(hintsShown() and { { "S'éloigner", "Abandonner" } } or { { useKey(), "Choquer dans la zone" }, { "S'éloigner", "Abandonner" } })
		return
	end

	MRP.Draw.Text("Réanimation", MRP.Font.HudStrong, x, y - MRP.SH(26), MRP.Color.OverlayText)

	 
	local cw = MRP.SH(120)
	local cx = x + w - cw
	local ch = MRP.SH(6)

	MRP.Draw.Text(("Charge %d/%d"):format(hits, need), MRP.Font.HudText, cx - MRP.SH(MRP.Space.SM), y - MRP.SH(26),
		MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)
	MRP.Draw.RoundedBox(cx, y - MRP.SH(19), cw, ch, ch / 2, MRP.Color.OverlayTrack)

	if hits > 0 then
		MRP.Draw.GradientRounded(cx, y - MRP.SH(19), math.max(ch, cw * hits / math.max(need, 1)), ch, ch / 2, MRP.Grad.Brand)
	end

	 
	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayGlass)
	MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	local zx = x + w * (zone - width / 2)
	MRP.Draw.RoundedBox(zx, y, w * width, h, r, MRP.Alpha(MRP.Color.Success, 170))

	local inZone = math.abs(cursor - zone) <= width / 2
	local kx = x + w * cursor
	local kw = MRP.SH(4)

	MRP.Draw.RoundedBox(kx - kw / 2, y - MRP.SH(5), kw, h + MRP.SH(10), kw / 2,
		inZone and MRP.Color.Success or MRP.Color.OverlayText)

	 
	if IsValid(target) then
		local left = M.TimeLeftOf(target)
		MRP.Draw.Text(("Patient : %s"):format(MRP.Clock(left)), MRP.Font.HudText, x, y + h + MRP.SH(8),
			left < 30 and MRP.Color.Danger or MRP.Color.OverlaySoft)
	end

	MRP.Draw.Text(DEFIB_GOAL, MRP.Font.HudText, x + w, y + h + MRP.SH(8), MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT)

	hints(hintsShown() and { { "S'éloigner", "Abandonner" } } or { { useKey(), "Choquer dans la zone" }, { "S'éloigner", "Abandonner" } })
end


local function paintCare()
	if hidden() then return end

	local ply = me()
	if not IsValid(ply) or M.IsDown(ply) then return end

	if M.DefibOf(ply) then return drawDefib(ply) end
	lastHits = 0
	drawGesture(ply)
	if M.GestureOf(ply) then return end

	if IsValid(M.DraggedBy(ply)) and not hintsShown() then
		hints({ { useKey(), "Sur l'ambulance ou un lit : y installer" }, { useKey(), "Sur le blessé : lâcher" } })
	end
end

hook.Add("HUDPaint", "MRP_Medic.Care", function()
	if MRP.Draw.Screen then MRP.Draw.Screen(paintCare) else paintCare() end
end)

 
 
 

 
local function aimedHurt()
	local ply = me()
	local target = M.Aim(ply)

	if IsValid(target) and target:IsPlayer() and not M.IsDown(target) and target:Health() < target:GetMaxHealth() then
		return target
	end
end

local function selfHurt()
	local ply = me()
	return ply:Health() < ply:GetMaxHealth()
end

local function provide()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_medic.heal", {
		label = "Soigner", icon = "medkit", order = 20,
		canSee = function(ply) return M.IsMedic(ply) and not M.IsDown(ply) and (aimedHurt() ~= nil or selfHurt()) end,
		run = function() M.Act("heal", aimedHurt()) end,
	})

	 
	 
	 
	local function aimedDown()
		local target = M.Aim(me())
		if IsValid(target) and M.IsDown(target) then return target end
	end

	MRP_Context.Provide("mrp_medic.bandage", {
		label = "Bandage", icon = "medkit", order = 21,
		canSee = function(ply)
			return not M.IsMedic(ply) and not M.IsDown(ply) and M.Bandages(ply) > 0
				and (aimedDown() ~= nil or aimedHurt() ~= nil or selfHurt())
		end,
		run = function() M.Act("bandage", aimedDown() or aimedHurt()) end,
	})

	 
	MRP_Context.Provide("mrp_medic.treat_aboard", {
		label = "Soigner le blessé", icon = "medkit", order = 19,
		canSee = function(ply)
			if not M.IsMedic(ply) or M.IsDown(ply) or M.GameOf(ply) then return false end
			local p = M.PatientAboard and M.PatientAboard(ply)
			return p ~= nil and M.NextWound(p) ~= nil
		end,
		run = function() M.Act("treat", M.PatientAboard(me())) end,
	})
end

hook.Add("Initialize", "MRP_Medic.Context", function() timer.Simple(0, provide) end)
provide()

 
 
 

 
local function marker(x, y, text, tone)
	local font = MRP.Font.HudStrong
	local tw, th = MRP.TextSize(text, font)
	local icon = MRP.SH(13)
	local padX, padY = MRP.SH(MRP.Space.SM), MRP.SH(MRP.Space.XXS)
	local gap = MRP.SH(MRP.Space.XS)
	local w, h = padX * 2 + icon + gap + tw, math.max(th, icon) + padY * 2

	x = math.Clamp(x - w / 2, MRP.SH(8), ScrW() - w - MRP.SH(8))
	y = math.Clamp(y - h, MRP.SH(8), ScrH() - h - MRP.SH(8))

	local St = MRP.Sticker

	if St then
		 
		 
		local d = math.max(th, MRP.SH(22))
		St.Icon("heart", x + padX + d / 2, y + h / 2, d, tone)
		St.Text(text, font, x + padX + d + gap, y + h / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayBg)
	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Alpha(tone, 40))
	MRP.Draw.Outline(x, y, w, h, h / 2, MRP.SH(MRP.Stroke.Hair), tone)

	MRP.Icon("heart", x + padX, y + (h - icon) / 2, icon, tone)
	MRP.Draw.Text(text, font, x + padX + icon + gap, y + h / 2, tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
local victims = {}

timer.Create("MRP_Medic.Victims", 1, 0, function()
	victims = {}

	local ply = me()
	if not IsValid(ply) or not M.IsMedic(ply) then return end

	for _, rag in ipairs(ents.FindByClass("prop_ragdoll")) do
		if M.IsVictim(rag) then victims[rag] = true end
	end
end)

 
 
hook.Add("MRP_GPS.MapMarkers", "MRP_Medic.Victims", function(add)
	for rag in pairs(victims) do
		if IsValid(rag) and M.IsVictim(rag) then
			local place = rag:GetNW2String(NW.VPlace, "")

			add({
				pos = rag:GetPos(), icon = "medkit", col = MRP.Color.Danger,
				label = "Urgence - " .. (place ~= "" and place or rag:GetNW2String(NW.VName, "Passant")),
				showLabel = true,
			})
		end
	end
end)

local function paintMarkers()
	if hidden() then return end

	local me = LocalPlayer()
	if not IsValid(me) or M.IsDown(me) then return end

	 
	if not M.IsMedic(me) then return end

	local eye = me:EyePos()

	for _, ply in player.Iterator() do
		if ply == me or not M.IsDown(ply) then continue end

		local body = M.BodyOf(ply)
		local pos = (body and body:WorldSpaceCenter() or ply:WorldSpaceCenter()) + Vector(0, 0, 18)
		local distSqr = eye:DistToSqr(pos)

		 
		if body and distSqr < 170 * 170 then continue end

		local scr = pos:ToScreen()
		if not scr.visible then continue end

		local left, pause = M.TimeLeft(ply)
		local tone = pause ~= "" and MRP.Color.Success or (left < 30 and MRP.Color.Danger or MRP.Color.Warning)
		local text = ("%d m, %s"):format(math.floor(math.sqrt(distSqr) * 0.01905), MRP.Clock(left))
		if M.IsGrave(ply) then text = "Grave, " .. text end
		if pause == "stable" then text = text .. ", stabilisé" end

		marker(scr.x, scr.y, text, tone)
	end

	 
	for rag in pairs(victims) do
		if not IsValid(rag) or not M.IsVictim(rag) then continue end

		local pos = rag:WorldSpaceCenter() + Vector(0, 0, 18)
		local distSqr = eye:DistToSqr(pos)
		if distSqr < 170 * 170 then continue end

		local scr = pos:ToScreen()
		if not scr.visible then continue end

		local left = M.TimeLeftOf(rag)
		local text = ("Urgence, %d m, %s"):format(math.floor(math.sqrt(distSqr) * 0.01905), MRP.Clock(left))

		marker(scr.x, scr.y, text, left < 30 and MRP.Color.Danger or MRP.Color.Warning)
	end
end

hook.Add("HUDPaint", "MRP_Medic.Markers", function()
	if MRP.Draw.Screen then MRP.Draw.Screen(paintMarkers) else paintMarkers() end
end)








local function headHeight(ply)
	local b = ply:LookupBone("ValveBiped.Bip01_Head1")
	if not b then return nil end

	ply:SetupBones()

	local m = ply:GetBoneMatrix(b)

	return m and (m:GetTranslation().z - ply:GetPos().z) / math.max(ply:GetModelScale(), 0.1)
end

local pending = {}

local function check(ply, late)
	if not (IsValid(ply) and ply:IsPlayer()) or ply == LocalPlayer() or not ply:Alive() then return end

	 
	 
	if ply:IsDormant() then
		if not late then pending[ply] = true end
		return
	end

	 
	if late and M.IsDown and ply:GetNW2Bool(NW.Down, false) then return end

	local fixed = {}

	if ply:GetNW2Bool(NW.Down, false) then
		ply:SetNW2Bool(NW.Down, false)
		fixed[#fixed + 1] = "drapeau a terre"
	end

	if IsValid(ply:GetNW2Entity(NW.Rag)) then
		ply:SetNW2Entity(NW.Rag, NULL)
		fixed[#fixed + 1] = "lien au corps"
	end

	local parent = ply:GetParent()

	if IsValid(parent) and parent:GetClass() == "prop_ragdoll" then
		ply:SetParent(NULL)
		fixed[#fixed + 1] = "accroche au corps"
	end

	if ply:GetNoDraw() then
		ply:SetNoDraw(false)
		fixed[#fixed + 1] = "cache"
	end

	local why

	if #fixed > 0 then
		why = (late and "au retour dans le champ, repris : " or "repris : ") .. table.concat(fixed, ", ")
	elseif not ply:InVehicle() and not ply:Crouching() then
		local h = headHeight(ply)

		if h and h < 40 then
			why = ("corps bas (tete a %d), etat juste, sequence %s, allonge %s"):format(h,
				ply:GetSequenceName(ply:GetSequence()), tostring(ply:GetNW2Int("mrp_prone.at", 0)))
		end
	end

	if not why then return end

	net.Start("mrp_medic.report")
		net.WriteEntity(ply)
		net.WriteString(why)
	net.SendToServer()
end

net.Receive("mrp_medic.confirm", function()
	check(net.ReadEntity())
end)

 
 
hook.Add("NotifyShouldTransmit", "MRP_Medic.Confirm", function(ent, should)
	if not should or not pending[ent] then return end

	pending[ent] = nil

	timer.Simple(1, function() check(ent, true) end)
end)

hook.Add("EntityRemoved", "MRP_Medic.Confirm", function(ent)
	pending[ent] = nil
end)

