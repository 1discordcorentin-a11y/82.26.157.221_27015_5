-- oink.industries
-- lua source: addons/mrp_permis/lua/mrp_permis/cl_fly.lua































MRP_Permis = MRP_Permis or {}

local flying = false
local camPos, camAng = Vector(), Angle()
local course                 
local lastAttack, lastAttack2 = false, false

local SPEED = 420            
local FAST  = 3              
local SLOW  = 0.25           








local draftZone = { yaw = 0, pitch = 0, radius = 160, stop = false, speed = 50, cue = nil }

 
local function nextCue()
	local list = MRP_Permis.Cues
	local at = 0

	for i, name in ipairs(list) do
		if name == draftZone.cue then at = i end
	end

	draftZone.cue = list[at + 1]
end









local SPEED_STEP = 10

local function stepSpeed(dir)
	local cfg = MRP_Permis.Config

	draftZone.speed = math.Clamp(draftZone.speed + dir * SPEED_STEP, cfg.MinSpeed, cfg.MaxSpeed)
end

 
 
 

function MRP_Permis.Flying() return flying end

 
 
 
 
 
 
 
 
 
 
local function closeEverything()
	local world = vgui.GetWorldPanel()

	if not IsValid(world) then return end

	for _, panel in ipairs(world:GetChildren()) do
		if IsValid(panel) then
			if panel.Close and panel.SetSubtitle and panel.Open then
				 
				 
				if IsValid(panel.m_backdrop) then panel.m_backdrop:Remove() end

				panel:Close()
			elseif panel.MRPFadeOut and panel.m_frame ~= nil then
				panel:Remove()
			end
		end
	end

	gui.EnableScreenClicker(false)
end

 
function MRP_Permis.StartFly(courseIndex)
	local ply = LocalPlayer()

	if not IsValid(ply) then return end

	closeEverything()

	course = courseIndex
	flying = true

	 
	 
	 
	if MRP.Overlay then MRP.Overlay.Enter("mrp_permis_fly") end

	 
	 
	camPos = ply:EyePos()
	camAng = ply:EyeAngles()

	lastAttack, lastAttack2 = true, true    

	MRP.Notify("Mode éditeur : clic pour poser, T pour un stop, R pour revenir.",
		"info", 6)
end

 
function MRP_Permis.StopFly(reopen)
	if not flying then return end

	flying = false
	course = nil

	if MRP.Overlay then MRP.Overlay.Leave("mrp_permis_fly") end

	if reopen ~= false and MRP_Permis.OpenEditor then
		 
		 
		 
		MRP_Permis.OpenEditor(true)
	end
end

concommand.Add("mrp_permis_fly", function()
	if flying then return MRP_Permis.StopFly() end

	MRP.Notify("Ouvrez l'éditeur et choisissez un parcours pour voler.", "info")
end)

 
 
 

hook.Add("CalcView", "MRP_Permis.Fly", function(ply, _, _, fov)
	if not flying then return end

	 
	 
	if not IsValid(ply) or not ply:Alive() then
		MRP_Permis.StopFly()

		return
	end

	return {
		origin = camPos,
		angles = camAng,
		fov = fov,
		drawviewer = true,    
	}
end)

 
 
 

 
local function aim()
	local trace = util.TraceLine({
		start = camPos,
		endpos = camPos + camAng:Forward() * 8192,
		filter = LocalPlayer(),
	})

	if not trace.Hit then return nil end

	 
	 
	local ang = MRP_Permis.GroundAngle(trace.HitNormal,
		MRP_Permis.CapDirection(camAng.y))

	 
	 
	ang:RotateAroundAxis(ang:Up(), draftZone.yaw)
	ang:RotateAroundAxis(ang:Right(), draftZone.pitch)

	return trace.HitPos, ang
end

 
 
 
 
 
 
 

hook.Add("CreateMove", "MRP_Permis.Fly", function(cmd)
	if not flying then return end

	camAng = cmd:GetViewAngles()

	local fast = cmd:KeyDown(IN_SPEED)
	local slow = cmd:KeyDown(IN_WALK)
	local speed = SPEED * FrameTime()

	if fast then speed = speed * FAST end
	if slow then speed = speed * SLOW end

	 
	 
	local move = camAng:Forward() * (cmd:GetForwardMove() / 10000)
		+ camAng:Right() * (cmd:GetSideMove() / 10000)

	if cmd:KeyDown(IN_JUMP) then move = move + Vector(0, 0, 1) end
	if cmd:KeyDown(IN_DUCK) then move = move - Vector(0, 0, 1) end

	if move:LengthSqr() > 0 then
		move:Normalize()

		camPos = camPos + move * speed
	end

	






	local wheel = cmd:GetMouseWheel()

	if wheel ~= 0 then
		 
		 
		 
		local notch = wheel > 0 and 1 or -1

		if slow then
			draftZone.radius = math.Clamp(draftZone.radius + wheel * 16,
				MRP_Permis.Config.MinRadius, MRP_Permis.Config.MaxRadius)
		elseif fast then
			draftZone.pitch = math.Clamp(math.Round(draftZone.pitch / 5) * 5 + notch * 5, -90, 90)
		else
			draftZone.yaw = (math.Round(draftZone.yaw / 5) * 5 + notch * 5) % 360
		end

		cmd:SetMouseWheel(0)
	end

	 
	 
	local attack = cmd:KeyDown(IN_ATTACK)
	local attack2 = cmd:KeyDown(IN_ATTACK2)

	if attack and not lastAttack then MRP_Permis.FlyPlace("point") end
	if attack2 and not lastAttack2 then MRP_Permis.FlyPlace("start") end

	lastAttack, lastAttack2 = attack, attack2

	if cmd:KeyDown(IN_RELOAD) then MRP_Permis.StopFly() end

	cmd:ClearMovement()
	cmd:ClearButtons()
end)

 
 
 
 
 
function MRP_Permis.FlyPlace(kind)
	if not flying or not course then return end

	MRP_Permis.AskPick(kind, course, 0, camPos, camAng:Forward(), {
		yaw = draftZone.yaw,
		pitch = draftZone.pitch,
		radius = draftZone.radius,
		stop = draftZone.stop,
		speed = draftZone.speed,
		cue = draftZone.cue,
	}, camAng.y)
end

 
 
 
 
 
 
 
hook.Add("PlayerBindPress", "MRP_Permis.Fly", function(_, bind)
	if not flying then return end

	bind = string.lower(bind or "")

	if bind == "invnext" or bind == "invprev" or bind == "lastinv"
		or bind:StartWith("slot") or bind:StartWith("phys_swap") then
		return true
	end
end)

 
 
 
 
 
 
 

local function removeAimed()
	if not flying or not course then return end

	local pos = aim()

	if not pos then return end

	local index = MRP_Permis.DraftZoneAt and MRP_Permis.DraftZoneAt(course, pos)

	if not index then
		return MRP.Notify("Visez une zone à retirer.", "warning")
	end

	if MRP_Permis.DraftRemoveZone(course, index) then
		MRP.Notify(("Zone %d retirée."):format(index), "success")
	end
end

local function removeLast()
	if not flying or not course then return end

	local data = MRP_Permis.DraftCourse(course)

	if not data or #(data.points or {}) == 0 then
		return MRP.Notify("Aucune zone à annuler.", "warning")
	end

	if MRP_Permis.DraftRemoveZone(course, #data.points) then
		MRP.Notify("Dernière zone annulée.", "success")
	end
end

 
 
 

 
hook.Add("PostDrawTranslucentRenderables", "MRP_Permis.FlyZones", function(_, sky)
	if sky or not flying then return end

	local data = MRP_Permis.DraftCourse and MRP_Permis.DraftCourse(course)

	if not data or not MRP_Permis.DrawZone then return end

	if data.hasstart then
		MRP_Permis.DrawStart(Vector(data.sx, data.sy, data.sz), data.syaw or 0,
			MRP.Alpha(MRP.Color.Success, 220))
	end

	local col = MRP_Permis.TintColor(data.tint)

	 
	 
	for _, point in ipairs(data.points or {}) do
		local pos, ang = Vector(point.px, point.py, point.pz), MRP_Permis.ZoneAngle(point)

		 
		MRP_Permis.DrawZone(pos, point.radius or 160, point.stop and MRP.Color.Danger or col, 26, ang)

		 
		 
		 
		if point.stop and MRP_Permis.DrawStopSign then
			MRP_Permis.DrawStopSign(pos, point.radius or 160, ang, 255)
		end
	end

	 
	local pos, ang = aim()

	if not pos then return end

	 
	 
	MRP_Permis.DrawZone(pos, draftZone.radius,
		MRP.Alpha(draftZone.stop and MRP.Color.Danger or col, 110), 8, ang)

	if draftZone.stop and MRP_Permis.DrawStopSign then
		MRP_Permis.DrawStopSign(pos, draftZone.radius, ang, 120)
	end
end)

 
 
 
 
 
 
 
local hintsCache, hintsAt = nil, 0

local function hintRows()
	if hintsCache and RealTime() - hintsAt < 1 then return hintsCache end

	local B = MRP.Keys.Bind
	local dirs = { B("+forward"), B("+moveleft"), B("+back"), B("+moveright") }
	local single = true
	for _, k in ipairs(dirs) do if utf8.len(k) ~= 1 then single = false end end

	local speed, walk = B("+speed"), B("+walk")

	hintsCache, hintsAt = {
		{
			{ "Clic G", "poser" }, { "Clic D", "départ" }, { "T", "stop / passage" }, { "G", "consigne" },
			{ "E", "retirer" }, { "Retour", "annuler" }, { B("+reload"), "quitter" },
		},
		{
			{ "Molette", "cap" }, { walk .. "+molette", "rayon" }, { speed .. "+molette", "inclinaison" },
			{ "Pg préc / suiv", "limite" },
			{ table.concat(dirs, single and "" or " ") .. " " .. B("+jump") .. " " .. B("+duck"), "voler" },
			{ speed .. " / " .. walk, "vite, lent" },
		},
	}, RealTime()

	return hintsCache
end










local function sticker() return MRP.Sticker ~= nil and MRP.Sticker.Key ~= nil end

local function shadowText(text, font, x, y, col, ax, ay)
	if MRP.Sticker then return MRP.Sticker.Text(text, font, x, y, col, ax, ay) end

	return draw.SimpleText(text, font, x, y, col, ax, ay)
end

local kindSeen = nil

local function hintRowWidth(row)
	local gap, inner = MRP.SH(MRP.Space.MD), MRP.SH(MRP.Space.XS)
	local keyPad = sticker() and MRP.SH(6) * 2 or 0
	local total = 0

	for i, h in ipairs(row) do
		total = total + MRP.TextWidth(h[1], MRP.Font.HudStrong) + keyPad + inner
			+ MRP.TextWidth(h[2], MRP.Font.HudText) + (i > 1 and gap or 0)
	end

	return total
end

local function drawHintRow(row, x, y)
	local gap, inner = MRP.SH(MRP.Space.MD), MRP.SH(MRP.Space.XS)

	for i, h in ipairs(row) do
		if i > 1 then x = x + gap end

		if sticker() then
			x = x + MRP.Sticker.Key(h[1], x, y, false) + inner
		else
			draw.SimpleText(h[1], MRP.Font.HudStrong, x, y, MRP.Brand.Peach, 0, TEXT_ALIGN_CENTER)
			x = x + MRP.TextWidth(h[1], MRP.Font.HudStrong) + inner
		end

		shadowText(h[2], MRP.Font.HudText, x, y, MRP.Color.OverlaySoft, 0, TEXT_ALIGN_CENTER)
		x = x + MRP.TextWidth(h[2], MRP.Font.HudText)
	end
end

local function drawBar(w, h, data)
	local pad = MRP.SH(MRP.Space.SM)
	local line = MRP.SH(17)
	local cellsH = MRP.SH(34)
	local HINTS = hintRows()

	local bw = math.max(hintRowWidth(HINTS[1]), hintRowWidth(HINTS[2]), MRP.SH(330)) + pad * 2
	 
	local rowH = sticker() and MRP.SH(23) or line
	local bh = pad + line + MRP.SH(4) + cellsH + MRP.SH(6) + rowH * 2 + MRP.SH(14) + pad
	local x, y = w / 2 - bw / 2, h - bh - MRP.SH(MRP.Space.LG)
	local r = MRP.SH(MRP.Radius.MD)

	if not sticker() then
		MRP.Draw.RoundedBox(x, y, bw, bh, r, MRP.Color.OverlayGlass)
		MRP.Draw.Outline(x, y, bw, bh, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	end

	 
	local cy = y + pad + line / 2
	local count = data and #data.points or 0
	local stops = 0

	for _, point in ipairs(data and data.points or {}) do
		if point.stop then stops = stops + 1 end
	end

	local title = ("%s - %d zone(s)%s"):format(data and data.name or "Parcours", count,
		stops > 0 and (", dont %d stop(s)"):format(stops) or "")

	shadowText(MRP.Truncate(title, MRP.Font.HudStrong, bw * 0.62), MRP.Font.HudStrong,
		x + pad, cy, MRP.Color.OverlayText, 0, TEXT_ALIGN_CENTER)

	 
	local kind = draftZone.stop and "STOP" or "PASSAGE"
	local tone = draftZone.stop and MRP.Color.Danger or MRP.Color.OverlaySoft
	local kw = MRP.TextWidth(kind, MRP.Font.HudStrong) + MRP.SH(14)
	local kh = line
	local kx = x + bw - pad - kw

	if sticker() then
		local St = MRP.Sticker
		local stop = draftZone.stop == true

		if stop ~= kindSeen then
			if kindSeen ~= nil then St.Mark("mrp_permis.kind") end
			kindSeen = stop
		end

		local fill = stop and MRP.Color.Danger or MRP.Color.OverlayBg
		local pushed = St.Push(kx + kw / 2, cy, 1 + 0.35 * St.Bounce(St.Since("mrp_permis.kind"), 0.35))

		St.Pill(kx, cy - kh / 2, kw, kh, fill)
		draw.SimpleText(kind, MRP.Font.HudStrong, math.Round(kx + kw / 2), math.Round(cy),
			stop and St.InkOn(fill) or MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		St.Pop(pushed)
	else
		MRP.Draw.RoundedBox(kx, cy - kh / 2, kw, kh, kh / 2, MRP.Alpha(tone, draftZone.stop and 255 or 40))
		draw.SimpleText(kind, MRP.Font.HudStrong, kx + kw / 2, cy,
			draftZone.stop and MRP.Color.OverlayText or MRP.Color.OverlaySoft,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	 
	local top = y + pad + line + MRP.SH(4)
	local values = {
		{ "RAYON", ("%d u"):format(draftZone.radius) },
		{ "CAP", ("%d°"):format(draftZone.yaw) },
		{ "INCLINAISON", ("%d°"):format(draftZone.pitch) },
		{ "LIMITE", ("%d km/h"):format(draftZone.speed) },
		{ "CONSIGNE", MRP_Permis.CueShort(draftZone.cue) },
	}
	local cell = (bw - pad * 2) / #values

	for index, value in ipairs(values) do
		local vx = x + pad + cell * (index - 0.5)

		shadowText(value[1], MRP.Font.HudMicro, vx, top, MRP.Sticker and MRP.Color.OverlaySoft or MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER)
		shadowText(value[2], MRP.Font.HudTitle, vx, top + cellsH, MRP.Color.OverlayText,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end

	 
	local hy = top + cellsH + MRP.SH(6)

	for index, row in ipairs(HINTS) do
		drawHintRow(row, x + (bw - hintRowWidth(row)) / 2, hy + rowH * (index - 0.5))
	end

	 
	shadowText("Rien n'est enregistré avant « Enregistrer » dans l'éditeur.",
		MRP.Font.HudMicro, x + bw / 2, y + bh - pad, MRP.Color.OverlayMuted,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end

 
 
 
 
 
 
 
 
local said = false

 
local LABEL_RANGE = 4000

 
 
 
 
 
 
local function drawLimits(data)
	if not data then return end

	local font = MRP.Font.HudStrong

	for _, point in ipairs(data.points or {}) do
		local pos = Vector(point.px, point.py, point.pz)

		if pos:DistToSqr(camPos) < LABEL_RANGE * LABEL_RANGE then
			local ang = MRP_Permis.ZoneAngle(point)
			local screen = (pos + ang:Up() * 48):ToScreen()

			if screen.visible then
				local text = ("%d km/h"):format(point.speed or 50)

				 
				if point.cue then text = text .. " - " .. MRP_Permis.CueShort(point.cue) end
				local tw = MRP.TextWidth(text, font) + MRP.SH(12)
				local th = MRP.SH(20)

				if MRP.Sticker then
					MRP.Sticker.Pill(screen.x - tw / 2, screen.y - th / 2, tw, th, MRP.Color.OverlayBg)
				else
					MRP.Draw.RoundedBox(screen.x - tw / 2, screen.y - th / 2, tw, th, th / 2,
						MRP.Color.OverlayGlass)
				end
				draw.SimpleText(text, font, screen.x, screen.y, MRP.Color.OverlayText,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end
end

local function paint()
	local data = MRP_Permis.DraftCourse and MRP_Permis.DraftCourse(course)

	drawLimits(data)
	drawBar(ScrW(), ScrH(), data)

	 
	local pos = aim()

	if not pos then return end

	local screen = pos:ToScreen()

	if not screen.visible then return end

	local r = MRP.SH(4)
	local ink = MRP.Color.OverlayText

	surface.SetDrawColor(ink.r, ink.g, ink.b, 190)
	surface.DrawRect(screen.x - r, screen.y - 1, r * 2, 2)
	surface.DrawRect(screen.x - 1, screen.y - r, 2, r * 2)
end

hook.Add("HUDPaint", "MRP_Permis.Fly", function()
	if not flying then return end

	local ok, err = pcall(paint)

	if ok or said then return end

	said = true

	ErrorNoHalt("[mrp_permis] HUD du mode éditeur : " .. tostring(err) .. "\n")
end)

 
 
 

 
 
hook.Add("OnContextMenuOpen", "MRP_Permis.Fly", function()
	if flying then MRP_Permis.StopFly() end
end)

hook.Add("PlayerButtonDown", "MRP_Permis.Fly", function(_, button)
	if not flying then return end

	if button == KEY_ESCAPE then return MRP_Permis.StopFly() end

	 
	if button == KEY_T then
		draftZone.stop = not draftZone.stop

		return surface.PlaySound("buttons/lightswitch2.wav")
	end
	if button == KEY_PAGEUP or button == KEY_PAD_PLUS then
		if IsFirstTimePredicted() then stepSpeed(1) end

		return
	end
	if button == KEY_PAGEDOWN or button == KEY_PAD_MINUS then
		if IsFirstTimePredicted() then stepSpeed(-1) end

		return
	end
	if button == KEY_G then
		if IsFirstTimePredicted() then nextCue() end

		return surface.PlaySound("buttons/lightswitch2.wav")
	end
	 
	if button == KEY_E or button == KEY_DELETE then return removeAimed() end
	if button == KEY_BACKSPACE then return removeLast() end
end)

