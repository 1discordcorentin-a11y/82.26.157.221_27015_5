-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/cl_core.lua






local F = MRP_Fentanyl

 
 
 
 
local S = F.ClientState or {}
F.ClientState = S

function F.Send(ent, id)
	net.Start("mrp_fentanyl.Act")
		net.WriteEntity(ent)
		MRP.Net.WriteString(id, 24)
	net.SendToServer()
end






function F.DrawWithFallback(ent, draw)
	local now = CurTime()
	if (ent.mrpModelCheck or 0) < now then
		ent.mrpModelCheck = now + 5
		ent.mrpModelOK = util.IsValidModel(ent:GetModel())
	end

	if ent.mrpModelOK then
		if IsValid(ent.mrpFallback) then ent.mrpFallback:Remove() end
		if draw then draw(ent) else ent:DrawModel() end
		return
	end

	local fb = F.FallbackModels[ent.Kind or ""]
	if not fb then return ent:DrawModel() end

	if not IsValid(ent.mrpFallback) then
		ent.mrpFallback = ClientsideModel(fb, RENDERGROUP_OPAQUE)
		if not IsValid(ent.mrpFallback) then return end
		ent.mrpFallback:SetNoDraw(true)
	end

	ent.mrpFallback:SetPos(ent:GetPos())
	ent.mrpFallback:SetAngles(ent:GetAngles())
	ent.mrpFallback:SetupBones()
	ent.mrpFallback:DrawModel()
end

function F.RemoveFallback(ent)
	if IsValid(ent.mrpFallback) then ent.mrpFallback:Remove() end
end

 
 
 

net.Receive("mrp_fentanyl.Gesture", function()
	local ply = net.ReadEntity()
	local act = net.ReadUInt(16)
	if IsValid(ply) and ply:IsPlayer() then
		ply:AnimRestartGesture(GESTURE_SLOT_CUSTOM, act, true)
	end
end)

 
 
 
 

 
function F.MyTaskOn(ent)
	local me = LocalPlayer()
	if not IsValid(me) or me:GetNW2Entity(F.NW_TASKENT) ~= ent then return nil end

	local label = me:GetNW2String(F.NW_TASK, "")
	local a, b = me:GetNW2Float(F.NW_TASKSTART, 0), me:GetNW2Float(F.NW_TASKEND, 0)
	if label == "" or b <= a then return nil end

	return math.Clamp((CurTime() - a) / (b - a), 0, 1), label
end

 
 
 

local ALERT_LIFE = 90

S.alerts = S.alerts or {}

net.Receive("mrp_fentanyl.Alert", function()
	S.alerts[#S.alerts + 1] = { pos = net.ReadVector(), untilT = CurTime() + ALERT_LIFE }
	MRP.Play("Danger")
end)






local function stickerAlerts(alerts, now)
	local St = MRP.Sticker
	local d = MRP.SH(24)

	for i = #alerts, 1, -1 do
		local a = alerts[i]
		if now <= a.untilT then
			local sp = (a.pos + Vector(0, 0, 40)):ToScreen()
			if sp.visible then
				local fade = math.Clamp((a.untilT - now) / 10, 0, 1)
				local dist = math.floor(LocalPlayer():GetPos():Distance(a.pos) * 0.01905)
				if a.mrpDist ~= dist then a.mrpDist, a.mrpText = dist, ("Overdose à %d m"):format(dist) end

				local mul = surface.GetAlphaMultiplier()
				surface.SetAlphaMultiplier(mul * fade)
				St.Icon("warning", sp.x, sp.y, d, MRP.Color.Danger)
				St.Text(a.mrpText, MRP.Font.HudStrong, sp.x, sp.y + d / 2 + MRP.SH(4), MRP.Color.OverlayText,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
				surface.SetAlphaMultiplier(mul)
			end
		end
	end
end

hook.Add("HUDPaint", "MRP_Fentanyl.Alerts", function()
	local alerts = S.alerts
	if #alerts == 0 then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	if MRP.Sticker and MRP.Draw.Screen then
		local now = CurTime()
		for i = #alerts, 1, -1 do
			if now > alerts[i].untilT then table.remove(alerts, i) end
		end
		MRP.Draw.Screen(stickerAlerts, alerts, now)
		return
	end

	local now = CurTime()
	 
	local size = MRP.SH(16)

	for i = #alerts, 1, -1 do
		local a = alerts[i]

		if now > a.untilT then
			table.remove(alerts, i)
		else
			local sp = (a.pos + Vector(0, 0, 40)):ToScreen()

			if sp.visible then
				local fade = math.Clamp((a.untilT - now) / 10, 0, 1)
				local dist = math.floor(LocalPlayer():GetPos():Distance(a.pos) * 0.01905)

				MRP.Icon("warning", sp.x - size / 2, sp.y - size / 2, size, MRP.Alpha(MRP.Color.Danger, 255 * fade))
				MRP.Draw.TextShadow(("Overdose à %d m"):format(dist), MRP.Font.HudStrong,
					sp.x, sp.y + size / 2 + MRP.SH(2), MRP.Alpha(MRP.Color.OverlayText, 255 * fade),
					TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			end
		end
	end
end)

 
 
 

local function bodyOf(me)
	local rag = me:GetNW2Entity(F.NW_RAG)
	return IsValid(rag) and rag or nil
end

hook.Add("Think", "MRP_Fentanyl.ODState", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local now = F.InOverdose(me)
	if now == (S.inOD == true) then return end
	S.inOD = now

	 
	 
	 
	if now then
		 
		 
		if F.FocusClose then F.FocusClose(true) end
		MRP.Overlay.Enter("mrp_fentanyl")
	else
		MRP.Overlay.Leave("mrp_fentanyl")
	end
end)

hook.Add("CalcView", "MRP_Fentanyl.OD", function(ply, _, _, fov)
	if not S.inOD then return end

	local rag = bodyOf(ply)
	if not rag then return end

	local center = rag:WorldSpaceCenter()
	local yaw = (CurTime() * 6) % 360
	local dir = Angle(55, yaw, 0):Forward()
	local wanted = center - dir * 110

	local tr = util.TraceLine({ start = center, endpos = wanted, filter = { rag, ply }, mask = MASK_SOLID_BRUSHONLY })

	return {
		origin = tr.HitPos + tr.HitNormal * 4,
		angles = (center - tr.HitPos):Angle(),
		fov = fov,
		drawviewer = false,
	}
end)

local SK_OD = "mrp_fentanyl.od"
local odText = { s = -1, text = "" }

hook.Add("HUDPaint", "MRP_Fentanyl.OD", function()
	if not S.inOD then return end

	local me = LocalPlayer()
	local left = math.max(0, me:GetNW2Float(F.NW_OD, 0) - CurTime())
	local w, h = ScrW(), ScrH()

	 
	local total = F.Num("od_time")
	local closing = 1 - math.Clamp(left / total, 0, 1)
	surface.SetDrawColor(MRP.Alpha(MRP.Color.OverlayInk, 90 + 140 * closing))
	surface.DrawRect(0, 0, w, h)

	 
	local cy = h * 0.72

	 
	 
	local St = MRP.Sticker
	if St then
		local s = math.ceil(left)
		if s ~= odText.s then
			if odText.s >= 0 then St.Mark(SK_OD) end
			odText.s, odText.text = s, ("Il vous reste %d s. Quelqu'un doit vous administrer de la Naloxone."):format(s)
		end
		local p = St.Push(w / 2, cy - MRP.SH(16), 1 + 0.12 * St.Bounce(St.Since(SK_OD), 0.25))
		St.Text("Overdose", MRP.Font.HudNumber, w / 2, cy, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
		St.Pop(p)
		St.Text(odText.text, MRP.Font.HudText, w / 2, cy + MRP.SH(MRP.Space.XS), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		return
	end

	MRP.Draw.TextShadow("Overdose", MRP.Font.HudNumber, w / 2, cy, MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	MRP.Draw.TextShadow(("Il vous reste %d s. Quelqu'un doit vous administrer de la Naloxone."):format(math.ceil(left)),
		MRP.Font.HudText, w / 2, cy + MRP.SH(MRP.Space.XS), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end)

 
hook.Add("HUDShouldDraw", "MRP_Fentanyl.OD", function(name)
	if S.inOD and name ~= "CHudGMod" then return false end
end)

