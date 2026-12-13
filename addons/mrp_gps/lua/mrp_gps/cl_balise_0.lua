-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/cl_balise.lua































local G = MRP_GPS

local UNIT_M = 0.01905
local LIFE = 600         
local ARRIVE = 150       

G.BaliseCourante = G.BaliseCourante or nil

 
local function phone()
	local P = MRP_Phone
	return P and P.SetWaypoint and P or nil
end

 
 
 
 
 
 
 
function G.SetBalise(pos, label, id, opts)
	opts = istable(opts) and opts or {}

	local b
	local P = phone()

	if P then
		P.SetWaypoint(isvector(pos) and Vector(pos) or nil, isstring(label) and label or nil, id, opts)
		b = P.Waypoint
		G.BaliseCourante = nil
	elseif isvector(pos) then
		b = { pos = Vector(pos), label = isstring(label) and label or nil, id = id, born = RealTime() }
		G.BaliseCourante = b
	else
		G.BaliseCourante = nil
	end

	 
	 
	if b and isvector(pos) and opts.job and not b.job and IsValid(LocalPlayer()) then
		b.job, b.team = true, LocalPlayer():Team()
	end

	if b and isvector(pos) then
		b.life = tonumber(opts.life) or b.life
		b.radius = math.Clamp(tonumber(opts.radius) or ARRIVE, 32, 4000)
		b.quiet = opts.quiet == true
	end

	hook.Run("MRP_GPS.BaliseChanged", isvector(pos) and b or nil)

	return isvector(pos) and b or nil
end

 
function G.Balise()
	local P = phone()
	if P then return P.Waypoint end
	return G.BaliseCourante
end

 
function G.ClearBalise(id)
	local b = G.Balise()
	if not b then return end
	if id ~= nil and b.id ~= id then return end

	G.SetBalise(nil)
end







G.BALISE_ON_LABEL = "Y aller"
G.BALISE_OFF_LABEL = "Retirer le point GPS"

local SAME_PLACE = 96    

 
function G.BaliseOn(pos)
	local b = G.Balise()
	if not (b and isvector(b.pos) and isvector(pos)) then return false end

	return b.pos:DistToSqr(pos) <= SAME_PLACE * SAME_PLACE
end

 
function G.BaliseButtonLabel(pos)
	return G.BaliseOn(pos) and G.BALISE_OFF_LABEL or G.BALISE_ON_LABEL
end

 
function G.ZoneRadius(poi)
	local z = istable(poi) and poi.zone
	if not z then return nil end
	if z.r then return z.r end
	if z.mins and z.maxs then return math.max(z.maxs[1] - z.mins[1], z.maxs[2] - z.mins[2]) / 2 end
	return nil
end

 
 
 
function G.ToggleBalise(pos, label, id, opts)
	if G.BaliseOn(pos) then
		G.SetBalise(nil)
		MRP.Notify("Point GPS retiré.", "info", 3)
		return false
	end

	G.SetBalise(pos, label, id, opts)
	MRP.Notify(("Point GPS posé : %s."):format(label or "le lieu"), "success", 3)
	return true
end









local JOB_BALISE = "mrp_gps.metier"

local function setting(key, fallback)
	local v = MRP.Settings and MRP.Settings.Get("mrp_gps", key)
	if v == nil then return fallback end
	return v
end

local function jobExcluded(cmd)
	for _, piece in ipairs(string.Explode(",", tostring(setting("job_balise_sans", "citoyen") or ""))) do
		if string.lower(string.Trim(piece)) == string.lower(cmd or "") then return true end
	end
	return false
end

 
local function bureauHint()
	local M = MRP.Metiers
	if not (M and M.BureauDe and M.BureauDe(LocalPlayer())) then return nil end

	local K = MRP.Keys
	local code = K and K.Get and K.Get("metier_bureau") or 0
	if code > 0 then return ("Touche %s : « Mon métier »."):format(K.Name(code, true)) end

	return ("« Mon métier » : %s, ou la roue %s."):format(
		K and K.Bind and K.Bind("gm_showspare2", "F4") or "F4", K and K.Bind and K.Bind("+menu_context", "C") or "C")
end







function G.JobMainPOI()
	local list = G.JobPOIs and G.JobPOIs() or {}
	return list[1]
end

 
function G.JobBalise(force)
	if not force and setting("job_balise_on", true) == false then return nil, "off" end

	local me = LocalPlayer()
	local job = IsValid(me) and me.getJobTable and me:getJobTable()
	if not istable(job) then return nil, "job" end
	if not force and jobExcluded(job.command) then return nil, "excluded" end

	 
	local b = G.Balise()
	if b and b.id ~= nil and b.id ~= JOB_BALISE and b.id ~= "mrp_gps.guide" then return nil, "busy" end

	 
	 
	local seenKey = ("mrp_gps_metier_vu_%s_%s"):format(
		tostring(MRP_Char and MRP_Char.GetId and MRP_Char.GetId(me) or 0), string.lower(job.command or "?"))
	if not force and setting("job_balise_premiere", true) ~= false and cookie.GetNumber(seenKey, 0) == 1 then
		return nil, "seen"
	end
	if not force then cookie.Set(seenKey, 1) end

	local poi = G.JobMainPOI()
	local hint = bureauHint()

	if not poi then
		if hint then MRP.Notify(hint, "info", 6) end
		return nil, "nopoi"
	end

	local radius = G.ZoneRadius(poi)
	if me:GetPos():Distance(poi.pos) < math.max(radius or 0, ARRIVE) then
		if hint then MRP.Notify(hint, "info", 6) end
		return nil, "here"
	end

	G.SetBalise(poi.pos, poi.name, JOB_BALISE, { radius = radius, job = true })

	local text = ("Point GPS posé : %s."):format(poi.name or "votre lieu de travail")
	if hint then text = text .. " " .. hint end
	MRP.Notify(text, "info", 7)

	return poi
end

local JW = G.JobBaliseWatch or {}
G.JobBaliseWatch = JW

timer.Create("MRP_GPS.Balise.Metier", 0.5, 0, function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local id = MRP_Char and MRP_Char.GetId and MRP_Char.GetId(me) or 0
	local team = me:Team()

	 
	if id ~= JW.char then
		JW.char, JW.team, JW.arrived = id, team, RealTime()
		return
	end
	if team == JW.team then return end

	JW.team = team
	if JW.arrived and RealTime() - JW.arrived < 20 then return end

	 
	timer.Create("MRP_GPS.Balise.Metier.Pose", 1, 1, function() G.JobBalise() end)
end)






timer.Create("MRP_GPS.Balise.Arrivee", 0.25, 0, function()
	local b = G.Balise()
	if not (b and isvector(b.pos) and b.radius and b.radius > ARRIVE) then return end

	local me = LocalPlayer()
	if not IsValid(me) or me:GetPos():Distance(b.pos) >= b.radius then return end

	G.SetBalise(nil)
	if not b.quiet then
		MRP.Notify({ title = b.label or "Balise", text = "Vous êtes arrivé.", kind = "success", icon = "pin" })
	end
end)

 
net.Receive("mrp_gps.Balise", function()
	local on = net.ReadBool()
	local id = net.ReadString()

	if not on then return G.ClearBalise(id ~= "" and id or nil) end

	local pos = net.ReadVector()
	local label = net.ReadString()
	local life = net.ReadUInt(16)
	local radius = net.ReadUInt(12)
	local job = net.ReadBool()

	G.SetBalise(pos, label ~= "" and label or nil, id ~= "" and id or nil,
		{ life = life > 0 and life or nil, radius = radius > 0 and radius or nil, job = job })
end)
















local RETRAIT_HOLD = 0.5     
local RETRAIT_AIM = 32       

local R = G.Retrait or {}
G.Retrait = R

function G.PointVise(id, x, y, retirer)
	if not (isnumber(x) and isnumber(y) and isfunction(retirer)) then return end

	local cx, cy = ScrW() / 2, ScrH() / 2
	local d2 = (x - cx) ^ 2 + (y - cy) ^ 2
	local lim = MRP.SH(RETRAIT_AIM)
	if d2 > lim * lim then return end

	local f = FrameNumber()
	local c = R.cand
	if c and c.frame == f and c.d2 <= d2 then return end

	R.cand = { id = id, x = x, y = y, retirer = retirer, d2 = d2, frame = f }
end

 
local function aimed()
	local c = R.cand
	if c and FrameNumber() - c.frame <= 1 then return c end
	return nil
end

hook.Add("Think", "MRP_GPS.Retrait", function()
	local c = aimed()
	local me = LocalPlayer()

	local holding = c and IsValid(me) and me:KeyDown(IN_USE)
		and not vgui.GetKeyboardFocus() and not gui.IsGameUIVisible()

	if not holding or (R.hold and R.hold.id ~= c.id) then
		R.hold = nil
		if not holding then return end
	end

	R.hold = R.hold or { id = c.id, t0 = RealTime() }
	if RealTime() - R.hold.t0 < RETRAIT_HOLD then return end

	R.hold, R.cand = nil, nil
	c.retirer()
	MRP.Notify("Point GPS retiré.", "info", 3)
end)

 
 
local function paintRetrait(c, prog)
	local St = MRP.Sticker
	local font = MRP.Font.WorldText
	local txt = ("Maintenir %s : retirer"):format(MRP.Keys and MRP.Keys.Bind and MRP.Keys.Bind("+use", "E") or "E")

	local tw, th = MRP.TextSize(txt, font)
	local x = math.Round(c.x)
	local y = math.Round(c.y - MRP.SH(13))
	local ay = TEXT_ALIGN_BOTTOM
	if y - th < MRP.SH(4) then y, ay = math.Round(c.y + MRP.SH(46)), TEXT_ALIGN_TOP end

	if St and St.Text then
		St.Text(txt, font, x, y, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, ay)
	else
		MRP.Draw.Text(txt, font, x, y, MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, ay)
	end

	if prog > 0 then
		local lh = math.max(1, math.Round(MRP.SH(1.2)))
		local ly = ay == TEXT_ALIGN_BOTTOM and (y + 1) or (y + th + 1)
		MRP.Draw.RoundedBox(math.Round(x - tw / 2), ly, math.max(lh, math.Round(tw * prog)), lh, 0, MRP.Color.Danger)
	end
end

 
hook.Add("HUDPaint", "MRP_GPS.Retrait.Aide", function()
	local c = aimed()
	if not c then return end
	if MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active() then return end

	local prog = R.hold and R.hold.id == c.id and math.Clamp((RealTime() - R.hold.t0) / RETRAIT_HOLD, 0, 1) or 0

	if MRP.Draw.Screen then MRP.Draw.Screen(paintRetrait, c, prog) else paintRetrait(c, prog) end
end)

 
 
 








local function paintSticker(b, x, y, dist)
	local St = MRP.Sticker
	local Draw = MRP.Draw
	local d = MRP.SH(18)
	local age = RealTime() - (b.born or 0)
	local alpha = math.Clamp(age * 6, 0, 1)

	local wiggle = age < 0.45 and 10 * math.sin(age * 30) * (1 - age / 0.45) or 0
	local pushed = St.Push(x, y, 1 + 0.3 * St.Bounce(age, 0.4), wiggle)

	St.Icon("pin", x, y, d, MRP.Color.Danger, alpha)

	St.Pop(pushed)

	local meters = math.floor(dist * UNIT_M)
	if b.shownM ~= meters then
		b.shownM = meters
		b.shownTxt = meters .. " m"
	end

	local font, labelFont = MRP.Font.HudMicro, MRP.Font.HudText
	local ph = MRP.SH(13)
	local pw = MRP.TextWidth(b.shownTxt, font) + MRP.SH(5) * 2
	local gap = MRP.SH(4)
	local _, lh = MRP.TextSize("Ag", labelFont)

	 
	local leave = G.BaliseDepart(b)
	local lines = leave and 2 or 1
	local below = y + d / 2 + gap + ph + lh * lines + MRP.SH(4) < ScrH()

	local py = below and (y + d / 2 + gap) or (y - d / 2 - gap - ph)

	St.Pill(x - pw / 2, py, pw, ph, MRP.Color.OverlayBg, alpha)
	Draw.Text(b.shownTxt, font, math.Round(x), math.Round(py + ph / 2),
		MRP.Fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local ly = below and (py + ph + MRP.SH(2)) or (py - MRP.SH(2))
	local ay = below and TEXT_ALIGN_TOP or TEXT_ALIGN_BOTTOM
	St.Text(b.label or "Balise", labelFont, x, ly, MRP.Fade(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_CENTER, ay)

	if leave then
		local col = leave.soon and MRP.Color.Danger or MRP.Color.OverlaySoft
		St.Text(leave.text, MRP.Font.HudMicro, x, below and (ly + lh) or (ly - lh), MRP.Fade(col, alpha), TEXT_ALIGN_CENTER, ay)
	end
end









function G.BaliseDepart(b)
	if not (b and b.departs and b.life and b.born) then return nil end

	local left = math.max(0, math.ceil(b.life - (RealTime() - b.born)))
	if b.leftS ~= left then
		b.leftS = left
		if left >= 120 then
			b.leftTxt = ("Part dans %d min"):format(math.ceil(left / 60))
		elseif left >= 60 then
			b.leftTxt = ("Part dans 1 min %02d s"):format(left - 60)
		else
			b.leftTxt = ("Part dans %d s"):format(left)
		end
	end

	return { text = b.leftTxt, soon = left < 60 }
end

 
G.PaintSticker = paintSticker

hook.Add("HUDPaint", "MRP_GPS.Balise", function()
	if phone() then return end

	local b = G.BaliseCourante
	if not b then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	 
	if b.job and (not ply:Alive() or ply:Team() ~= b.team) then
		G.SetBalise(nil)
		return
	end

	local dist = ply:GetPos():Distance(b.pos)

	 
	if dist < (b.radius or ARRIVE) or RealTime() - b.born > (b.life or LIFE) then
		G.SetBalise(nil)

		if dist < (b.radius or ARRIVE) then
			if not b.quiet then
				MRP.Notify({ title = b.label or "Balise", text = "Vous êtes arrivé.", kind = "success", icon = "pin" })
			end
		elseif b.life then
			MRP.Notify({ title = b.label or "Balise", text = "Il est reparti : la balise s'efface.", kind = "info", icon = "pin" })
		end

		return
	end

	if MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active() then return end

	local sp = (b.pos + Vector(0, 0, 40)):ToScreen()
	local sw, sh = ScrW(), ScrH()
	local x, y = sp.x, sp.y

	 
	 
	if not sp.visible or x < 0 or x > sw or y < 0 or y > sh then return end

	local m = MRP.SH(30)
	x, y = math.Clamp(x, m, sw - m), math.Clamp(y, m, sh - m)

	local Draw = MRP.Draw

	G.PointVise("balise", x, y, function() G.SetBalise(nil) end)

	if MRP.Sticker and Draw.Screen then
		Draw.Screen(paintSticker, b, x, y, dist)
		return
	end

	local s = MRP.SH(22)

	Draw.Circle(x, y, s / 2, MRP.Color.Danger)
	MRP.Icon("pin", x - s * 0.3, y - s * 0.3, s * 0.6, MRP.Color.OverlayText)

	Draw.TextShadow(("%s, %d m"):format(b.label or "Balise", math.floor(dist * UNIT_M)), MRP.Font.HudStrong,
		x, y + s * 0.75, MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
end)

