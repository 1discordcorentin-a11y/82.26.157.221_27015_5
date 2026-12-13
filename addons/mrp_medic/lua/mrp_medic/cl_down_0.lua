-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/cl_down.lua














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

 
 
 

local camDist = 0

 
 
local camAng

hook.Add("InputMouseApply", "MRP_Medic.Down", function(cmd, mx, my)
	local me = LocalPlayer()
	if not IsValid(me) or not M.IsDown(me) or me:InVehicle() then return end

	camAng = camAng or Angle(25, me:EyeAngles().y, 0)

	local sens = GetConVar("sensitivity"):GetFloat() * 0.022
	camAng.p = math.Clamp(camAng.p + my * sens, -10, 80)
	camAng.y = camAng.y - mx * sens

	cmd:SetMouseX(0)
	cmd:SetMouseY(0)

	return true
end)











local CAM_HULL = 6
local CAM_DIST = 90
local camTrace = { mins = Vector(-CAM_HULL, -CAM_HULL, -CAM_HULL), maxs = Vector(CAM_HULL, CAM_HULL, CAM_HULL), mask = MASK_SOLID }
local camLen = 0
local camBody

local function camBlocks(ent)
	if not IsValid(ent) then return true end
	if ent == camBody or ent == LocalPlayer() then return false end
	if ent:IsPlayer() or ent:IsWeapon() or ent:IsNPC() or ent:IsRagdoll() then return false end

	return true
end

local function camCast(from, to)
	camTrace.start, camTrace.endpos, camTrace.filter = from, to, camBlocks

	return util.TraceHull(camTrace)
end

 
local function camPivot(body)
	local head = body:LookupBone("ValveBiped.Bip01_Head1")
	local headPos = head and body:GetBonePosition(head)
	local center = body:WorldSpaceCenter()
	local base = center + Vector(0, 0, 4)

	if not camCast(base, base).StartSolid then
		 
		if headPos then
			local tr = camCast(base, headPos + Vector(0, 0, 8))
			return tr.StartSolid and base or tr.HitPos
		end

		return base
	end

	 
	for _, up in ipairs({ 16, 32, 48 }) do
		local p = center + Vector(0, 0, up)
		if not camCast(p, p).StartSolid then return p end
	end

	return base
end

hook.Add("CalcView", "MRP_Medic.Down", function(ply, origin, _, fov)
	if not M.IsDown(ply) or ply:InVehicle() then
		camDist = 0
		camLen = 0
		camAng = nil
		return
	end

	local angles = camAng or Angle(25, ply:EyeAngles().y, 0)

	local body = M.BodyOf(ply)
	if not body then return end

	camBody = body

	 
	camDist = Lerp(FrameTime() * 3, camDist, CAM_DIST)

	local pivot = camPivot(body)
	local back = -angles:Forward()
	local tr = camCast(pivot, pivot + back * camDist)
	local allowed = tr.StartSolid and 0 or camDist * tr.Fraction

	if allowed < camLen then
		camLen = allowed
	else
		camLen = Lerp(math.min(FrameTime() * 5, 1), camLen, allowed)
	end

	return { origin = pivot + back * camLen, angles = angles, fov = fov, drawviewer = false }
end)








local function hideFirstPerson()
	local me = LocalPlayer()
	if IsValid(me) and (not me:Alive() or M.IsDown(me)) then return true end
end

hook.Add("PreDrawViewModel", "MRP_Medic.Down", hideFirstPerson)
hook.Add("PreDrawPlayerHands", "MRP_Medic.Down", hideFirstPerson)







hook.Add("Think", "MRP_Medic.DownOverlay", function()
	local O = MRP.Overlay
	if not (O and O.Has) then return end

	local me = LocalPlayer()
	local down = IsValid(me) and me:Alive() and M.IsDown(me)

	if down then
		if not O.Has(DOWN_OVERLAY) then O.Enter(DOWN_OVERLAY) end
	elseif O.Has(DOWN_OVERLAY) then
		O.Leave(DOWN_OVERLAY)
	end
end)

hook.Add("HUDShouldDraw", "MRP_Medic.Down", function(name)
	if name ~= "CHudCrosshair" and name ~= "CHudWeaponSelection" then return end

	local me = LocalPlayer()
	if IsValid(me) and M.IsDown(me) then return false end
end)

 
 
 

local PAUSE_TEXT = {
	stable    = "Stabilisé : le saignement est suspendu",
	transport = "En ambulance : votre état se stabilise",
	bed       = "Sur un lit d'hôpital : soins en cours",
}

 
local function hint(x, y, key, label, muted)
	local keyFont, font = MRP.Font.HudStrong, MRP.Font.HudText
	local kw = MRP.TextWidth(key, keyFont)

	MRP.Draw.Text(key, keyFont, x, y, muted and MRP.Color.OverlayMuted or MRP.Brand.Peach)
	MRP.Draw.Text(label, font, x + kw + MRP.SH(MRP.Space.XS), y, muted and MRP.Color.OverlayMuted or MRP.Color.OverlaySoft)

	return kw + MRP.SH(MRP.Space.XS) + MRP.TextWidth(label, font)
end







local FIGHT_TOL = 0.2

local function fightActive(me, pause)
	if not M.FightOn() or pause ~= "" then return false end
	if CurTime() < me:GetNW2Float(NW.FightT0, 0) - FIGHT_TOL then return false end

	return me:GetNW2Float(NW.Gained, 0) < M.FightMax()
end

 
local function drawFight(me, x, y, w, lineH)
	local now = CurTime()
	local t0 = me:GetNW2Float(NW.FightT0, 0)
	local period = M.FightPeriod()
	local k = math.floor((now - t0) / period + 0.5)
	local dt = now - t0 - k * period
	local near = math.abs(dt) <= FIGHT_TOL

	 
	local base = MRP.SH(18)
	local size = base * (1 + 0.35 * math.max(0, 1 - math.abs(dt) / 0.15))
	local hy = y + lineH / 2

	if near then MRP.Draw.Circle(x + base / 2, hy, base * 0.85, MRP.Alpha(MRP.Color.Danger, 60)) end
	MRP.Icon("heart", x + (base - size) / 2, hy - size / 2, size, near and MRP.Color.Danger or MRP.Color.OverlaySoft)

	 
	local need = M.FightStreak()
	local got = me:GetNW2Int(NW.Fight, 0)
	local dot = MRP.SH(7)
	local dx = x + base + MRP.SH(MRP.Space.SM)

	for i = 1, need do
		MRP.Draw.Circle(dx + dot / 2, hy, dot / 2, i <= got and MRP.Color.Success or MRP.Color.OverlayTrack)
		dx = dx + dot + MRP.SH(4)
	end

	dx = dx + MRP.SH(MRP.Space.SM)
	hint(dx, y, "Clic", "sur chaque battement")

	 
	local gained = me:GetNW2Float(NW.Gained, 0)
	local recent = CurTime() - (M.FxEvents and M.FxEvents.gain or -10) < 1.5

	if gained > 0 then
		MRP.Draw.Text(("+%d s"):format(gained), MRP.Font.HudStrong, x + w, y,
			recent and MRP.Color.Success or MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT)
	end

	return lineH
end








local K_STATUS, K_GAIN = "medic.down.status", "medic.down.gain"
local lastStatus

local function SH(n) return MRP.SH(n) end

local function keyW(key) return MRP.TextWidth(key, MRP.Font.HudStrong) + SH(6) * 2 end

 
local function stHint(x, y, lineH, key, label, muted)
	local St = MRP.Sticker
	local font = MRP.Font.HudText
	local kw = keyW(key)
	local a = muted and 0.55 or 1

	St.Key(key, x, y + lineH / 2, false, nil, a)
	St.Text(label, font, x + kw + SH(MRP.Space.XS), y, muted and MRP.Color.OverlayMuted or MRP.Color.OverlaySoft)

	return kw + SH(MRP.Space.XS) + MRP.TextWidth(label, font)
end

local function stFight(me, x, y, w, lineH)
	local St = MRP.Sticker
	local now = CurTime()
	local t0 = me:GetNW2Float(NW.FightT0, 0)
	local period = M.FightPeriod()
	local k = math.floor((now - t0) / period + 0.5)
	local dt = now - t0 - k * period
	local near = math.abs(dt) <= FIGHT_TOL

	 
	local base = SH(22)
	local size = base * (1 + 0.35 * math.max(0, 1 - math.abs(dt) / 0.15))
	local hy = y + lineH / 2

	St.Icon("heart", x + base / 2, hy, size, near and MRP.Color.Danger or MRP.Color.OverlayBg)

	 
	local need = M.FightStreak()
	local got = me:GetNW2Int(NW.Fight, 0)
	local dot = SH(8)
	local dx = x + base + SH(MRP.Space.SM)

	for i = 1, need do
		St.Circle(dx + dot / 2, hy, dot / 2, i <= got and MRP.Color.Success or MRP.Color.OverlayBg)
		dx = dx + dot + SH(5)
	end

	dx = dx + SH(MRP.Space.SM)
	stHint(dx, y, lineH, "Clic", "sur chaque battement")

	 
	local gained = me:GetNW2Float(NW.Gained, 0)
	local age = CurTime() - (M.FxEvents and M.FxEvents.gain or -10)

	if gained > 0 then
		local str = ("+%d s"):format(gained)
		local gw = MRP.TextWidth(str, MRP.Font.HudStrong)
		local pushed = St.Push(x + w - gw / 2, hy, 1 + 0.35 * St.Bounce(age, 0.35))

		St.Text(str, MRP.Font.HudStrong, x + w, y, age < 1.5 and MRP.Color.Success or MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT)
		St.Pop(pushed)
	end

	return lineH
end

local function paintDownSticker(me)
	local St = MRP.Sticker
	local now = CurTime()
	local left, pause = M.TimeLeft(me)
	local frac = math.Clamp(left / math.max(M.BleedTime(), 1), 0, 1)

	local w = SH(400)
	local pad = SH(MRP.Space.MD)
	local gap = SH(MRP.Space.SM)

	surface.SetFont(MRP.Font.HudNumber)
	local _, numH = surface.GetTextSize("0")
	surface.SetFont(MRP.Font.HudText)
	local _, lineH = surface.GetTextSize("M")

	local fight = fightActive(me, pause)
	local fightH = fight and (lineH + gap) or 0

	local barH = SH(10)
	local giveH = pause ~= "bed" and (gap + barH) or 0
	local h = pad * 2 + lineH + gap + numH + gap + barH + gap + lineH + gap + fightH + lineH + giveH
	local x, y = (ScrW() - w) / 2, ScrH() - h - SH(120)

	 
	if M.DrawWoundCard then M.DrawWoundCard(me, x - SH(MRP.Space.SM), y, { right = true, title = "Vos blessures" }) end

	local cx, cy = x + pad, y + pad
	local inner = w - pad * 2

	 
	local d = SH(22)
	St.Icon("heart", cx + d / 2, cy + lineH / 2, d, MRP.Color.Danger)
	St.Text("Vous êtes à terre", MRP.Font.HudStrong, cx + d + SH(8), cy, MRP.Color.OverlayText)

	local medics = M.MedicsOnline(me)
	local who = medics == 0 and "Aucun médecin en service"
		or (medics == 1 and "1 médecin en service" or ("%d médecins en service"):format(medics))

	St.Text(who, MRP.Font.HudText, x + w - pad, cy, MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT)
	cy = cy + lineH + gap

	 
	local clock = MRP.Clock(left)

	if pause ~= "" then
		St.Text(clock, MRP.Font.HudNumber, cx, cy, MRP.Color.OverlayText)
	else
		local o = SH(1)
		draw.SimpleText(clock, MRP.Font.HudNumber, math.Round(cx + o), math.Round(cy + o), MRP.Alpha(MRP.Color.Black, 170))
		MRP.Draw.TextGradient(clock, MRP.Font.HudNumber, math.Round(cx), math.Round(cy), MRP.Grad.Brand)
	end

	St.Text(pause ~= "" and "temps gelé" or "avant de succomber", MRP.Font.HudText,
		x + w - pad, cy + numH - lineH, MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT)
	cy = cy + numH + gap

	 
	St.Bar(cx, cy, inner, barH, frac, pause ~= "" and (MRP.Color.Info or MRP.Color.OverlayText) or MRP.Brand.Coral)
	cy = cy + barH + gap

	 
	local status

	if PAUSE_TEXT[pause] then
		status = PAUSE_TEXT[pause]
	elseif IsValid(me:GetNW2Entity(NW.Carrier)) then
		status = "Un médecin vous transporte"
	elseif me:GetNW2Bool(NW.Called, false) then
		status = "Les secours sont prévenus"
	else
		status = "Vous perdez du sang"
	end

	if status ~= lastStatus then
		if lastStatus then St.Mark(K_STATUS) end
		lastStatus = status
	end

	if M.IsGrave(me) and pause ~= "bed" then status = status .. ", blessure grave, il faudra l'hôpital" end

	local sage = St.Since(K_STATUS)
	local sp = St.Push(cx + SH(40), cy + lineH / 2, 1 + 0.12 * St.Bounce(sage, 0.3))
	St.Text(status, MRP.Font.HudText, cx, cy, pause ~= "" and MRP.Color.Success or MRP.Color.OverlaySoft)
	St.Pop(sp)
	cy = cy + lineH + gap

	if fight then cy = cy + stFight(me, cx, cy, inner, lineH) + gap end

	 
	local hx = cx

	if not me:GetNW2Bool(NW.Called, false) then
		hx = hx + stHint(hx, cy, lineH, MRP.Keys.Bind("+use"), "Appeler les secours") + SH(MRP.Space.LG)
	end

	if pause ~= "bed" then
		local giveUp = me:GetNW2Float(NW.GiveUp, 0)
		local hold = me:GetNW2Float(NW.Hold, 0)

		if now < giveUp then
			stHint(hx, cy, lineH, MRP.Keys.Bind("+jump"), ("Lâcher prise dans %d s"):format(math.ceil(giveUp - now)), true)
		elseif hold > 0 then
			local p = math.Clamp((now - hold) / M.GiveUpHold(), 0, 1)
			stHint(hx, cy, lineH, MRP.Keys.Bind("+jump"), ("Lâcher prise… relâchez pour rester (%d %%)"):format(math.floor(p * 100)))

			St.Bar(cx, cy + lineH + gap, inner, barH, p, MRP.Color.Danger)
		else
			stHint(hx, cy, lineH, MRP.Keys.Bind("+jump"), "Maintenir pour lâcher prise")
		end
	end
end

local function paintDown()
	local me = LocalPlayer()
	if not IsValid(me) or not M.IsDown(me) or hidden() then return end

	if MRP.Sticker and MRP.Sticker.Key then return paintDownSticker(me) end

	local now = CurTime()
	local left, pause = M.TimeLeft(me)
	local frac = math.Clamp(left / math.max(M.BleedTime(), 1), 0, 1)

	local w = MRP.SH(400)
	local pad = MRP.SH(MRP.Space.MD)
	local gap = MRP.SH(MRP.Space.SM)
	local r = MRP.SH(MRP.Radius.LG)

	surface.SetFont(MRP.Font.HudNumber)
	local _, numH = surface.GetTextSize("0")
	surface.SetFont(MRP.Font.HudText)
	local _, lineH = surface.GetTextSize("M")

	local fight = fightActive(me, pause)
	local fightH = fight and (lineH + gap) or 0

	local barH = MRP.SH(6)
	 
	 
	local giveH = pause ~= "bed" and (gap + barH) or 0
	local h = pad * 2 + lineH + gap + numH + gap + barH + gap + lineH + gap + fightH + lineH + giveH
	local x, y = (ScrW() - w) / 2, ScrH() - h - MRP.SH(120)

	 
	if M.DrawWoundCard then M.DrawWoundCard(me, x - MRP.SH(MRP.Space.SM), y, { right = true, title = "Vos blessures" }) end

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayGlass)
	MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	local cx, cy = x + pad, y + pad
	local inner = w - pad * 2

	 
	MRP.Icon("heart", cx, cy + (lineH - MRP.SH(14)) / 2, MRP.SH(14), MRP.Color.Danger)
	MRP.Draw.Text("Vous êtes à terre", MRP.Font.HudStrong, cx + MRP.SH(20), cy, MRP.Color.OverlayText)

	local medics = M.MedicsOnline(me)
	local who = medics == 0 and "Aucun médecin en service"
		or (medics == 1 and "1 médecin en service" or ("%d médecins en service"):format(medics))

	MRP.Draw.Text(who, MRP.Font.HudText, x + w - pad, cy, MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT)
	cy = cy + lineH + gap

	 
	local clock = MRP.Clock(left)

	if pause ~= "" then
		MRP.Draw.Text(clock, MRP.Font.HudNumber, cx, cy, MRP.Color.OverlayText)
	else
		MRP.Draw.TextGradient(clock, MRP.Font.HudNumber, cx, cy, MRP.Grad.Brand)
	end

	MRP.Draw.Text(pause ~= "" and "temps gelé" or "avant de succomber", MRP.Font.HudText,
		x + w - pad, cy + numH - lineH, MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT)
	cy = cy + numH + gap

	 
	MRP.Draw.RoundedBox(cx, cy, inner, barH, barH / 2, MRP.Color.OverlayTrack)

	if frac > 0 then
		if pause ~= "" then
			MRP.Draw.RoundedBox(cx, cy, math.max(barH, inner * frac), barH, barH / 2, MRP.Color.Info or MRP.Color.OverlayText)
		else
			MRP.Draw.GradientRounded(cx, cy, math.max(barH, inner * frac), barH, barH / 2, MRP.Grad.Brand)
		end
	end
	cy = cy + barH + gap

	 
	local status

	if PAUSE_TEXT[pause] then
		status = PAUSE_TEXT[pause]
	elseif IsValid(me:GetNW2Entity(NW.Carrier)) then
		status = "Un médecin vous transporte"
	elseif me:GetNW2Bool(NW.Called, false) then
		status = "Les secours sont prévenus"
	else
		status = "Vous perdez du sang"
	end

	if M.IsGrave(me) and pause ~= "bed" then status = status .. ", blessure grave, il faudra l'hôpital" end

	MRP.Draw.Text(status, MRP.Font.HudText, cx, cy, pause ~= "" and MRP.Color.Success or MRP.Color.OverlaySoft)
	cy = cy + lineH + gap

	if fight then cy = cy + drawFight(me, cx, cy, inner, lineH) + gap end

	 
	local hx = cx

	if not me:GetNW2Bool(NW.Called, false) then
		hx = hx + hint(hx, cy, MRP.Keys.Bind("+use"), "Appeler les secours") + MRP.SH(MRP.Space.LG)
	end

	if pause ~= "bed" then
		local giveUp = me:GetNW2Float(NW.GiveUp, 0)
		local hold = me:GetNW2Float(NW.Hold, 0)

		if now < giveUp then
			hint(hx, cy, MRP.Keys.Bind("+jump"), ("Lâcher prise dans %d s"):format(math.ceil(giveUp - now)), true)
		elseif hold > 0 then
			local p = math.Clamp((now - hold) / M.GiveUpHold(), 0, 1)
			hint(hx, cy, MRP.Keys.Bind("+jump"), ("Lâcher prise… relâchez pour rester (%d %%)"):format(math.floor(p * 100)))

			 
			local by = cy + lineH + gap
			MRP.Draw.RoundedBox(cx, by, inner, barH, barH / 2, MRP.Color.OverlayTrack)
			if p > 0 then MRP.Draw.RoundedBox(cx, by, math.max(barH, inner * p), barH, barH / 2, MRP.Color.Danger) end
		else
			hint(hx, cy, MRP.Keys.Bind("+jump"), "Maintenir pour lâcher prise")
		end
	end
end

hook.Add("HUDPaint", "MRP_Medic.Down", function()
	if MRP.Draw and MRP.Draw.Screen then MRP.Draw.Screen(paintDown) else paintDown() end
end)

 
 
 







hook.Add("DrawOverlay", "MRP_Medic.Wake", function()
	local me = LocalPlayer()
	if not IsValid(me) or me:Alive() or not MRP.Draw then return end

	local wake = me:GetNW2Float(NW.Wake, 0)
	local left = wake - CurTime()
	if wake <= 0 or left <= 0 then return end

	local cx, cy = ScrW() / 2, ScrH() / 2

	local T = MRP.Sticker and MRP.Sticker.Text or MRP.Draw.Text

	T("Vous êtes inconscient", MRP.Font.HudStrong, cx, cy - MRP.SH(MRP.Space.SM),
		MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	T(("Réveil à l'hôpital dans %s"):format(MRP.Clock(left)), MRP.Font.HudText, cx, cy,
		MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end)

