-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/cl_hud.lua




















MRP_Quests = MRP_Quests or {}

 
 
 

local cvShow = CreateClientConVar("mrp_quests_hud", "1", true, false,
	"Affiche le suivi des quêtes à l'écran")


 
 
 
 
 
 
 

local state = {}

local cvHidden = CreateClientConVar("mrp_quests_hud_hidden", "0", true, false,
	"Suivi des quêtes masqué (le menu des quêtes le fait revenir)")

function MRP_Quests.HUDHidden()
	return cvHidden:GetBool()
end

 
function MRP_Quests.ToggleHUD()
	if cvHidden:GetBool() then
		RunConsoleCommand("mrp_quests_hud_hidden", "0")
	else
		RunConsoleCommand("mrp_quests_hud_hidden", "1")
		MRP.Notify("Suivi des quêtes masqué - le menu des quêtes le réaffiche", "info", 5)
	end
end

 
 
 
 
 
 
 

local MAX_LINES = 4
local KEEP_DONE = 8

local shown, shownAt = {}, 0

 
local recent = {}

local function refresh()
	local out = {}

	 
	 
	for _, kind in ipairs({ "story", "daily", "weekly", "gang" }) do
		for _, view in ipairs(MRP_Quests.List(kind)) do
			if MRP_Quests.IsPinned(view.def.id) and not (kind == "story" and view.done
				and not (recent and recent[view.def.id])) then
				out[#out + 1] = view
			end
		end
	end

	table.sort(out, function(a, b)
		if a.done ~= b.done then return b.done end
		if a.frac ~= b.frac then return a.frac > b.frac end

		return a.def.id < b.def.id
	end)

	shown = out
end

hook.Add("MRP_Quests.StateChanged", "MRP_Quests.HUD", refresh)
hook.Add("MRP_Quests.CatalogChanged", "MRP_Quests.HUD", refresh)


hook.Add("MRP_Quests.Finished", "MRP_Quests.HUD", function(packet)
	if packet.step then return end

	recent[packet.id] = RealTime() + KEEP_DONE

	MRP.MotionSet(state, "flash", 1)
end)

 
 
 

 
 
local function hasSub(view)
	return view.steps ~= nil or view.def.where ~= nil
end









local TITLE_LH = 13
local titleCache = {}

local function rightOf(view)
	local obj = MRP_Quests.NextObjective(view)
	local right = view.steps and view.steps > 1 and ("Étape %d/%d"):format(view.step, view.steps)
		or MRP_Quests.ObjCounter(obj)

	return right, obj
end

local function titleLines(view, w)
	local title = MRP_Quests.Title(view.def) or ""
	local right = rightOf(view)
	right = isstring(right) and right or ""

	local textW = w - MRP.SH(18) - MRP.SH(6)
	local avail = textW - (right ~= "" and (MRP.TextWidth(right, MRP.Font.HudMicro) + MRP.SH(8)) or 0)
	local key = title .. "\1" .. right .. "\1" .. math.floor(avail)
	local c = titleCache[view.def.id]

	if c and c.key == key then return c.lines end

	local lines = (MRP.WrapText and MRP.WrapText(title, MRP.Font.HudStrong, avail)) or { title }

	if #lines == 0 then lines = { title } end
	if #lines > 2 then lines = { lines[1], table.concat(lines, " ", 2) } end

	for i, l in ipairs(lines) do lines[i] = MRP.Truncate(l, MRP.Font.HudStrong, avail) end

	titleCache[view.def.id] = { key = key, lines = lines }

	return lines
end

local function lineHeight(view, w)
	local extra = w and (#titleLines(view, w) - 1) * TITLE_LH or 0

	return MRP.SH((hasSub(view) and 33 or 22) + extra)
end

 
local function distanceTo(where)
	local pos = MRP_Quests.WherePos(where)
	local me = LocalPlayer()

	if not pos or not IsValid(me) then return nil end

	return MRP_Quests.Distance(me:GetPos():Distance(pos) * 0.01905)
end

local function drawLine(view, x, y, w, alpha)
	local def = view.def
	local title = MRP_Quests.Title(def)
	local iconSize = MRP.SH(12)

	local fresh = recent[def.id] and recent[def.id] > RealTime()
	local tone = view.done and MRP.Color.Success or MRP.Color.OverlayText

	MRP.Icon(def.icon, x, y + MRP.SH(1.5), iconSize, MRP.Alpha(tone, 200 * alpha))

	local textX = x + iconSize + MRP.SH(4.5)
	local textW = w - iconSize - MRP.SH(4.5)

	local right, obj = rightOf(view)
	local rightW = isstring(right) and (MRP.TextWidth(right, MRP.Font.HudMicro) + MRP.SH(8)) or 0

	 
	draw.SimpleText(MRP.Truncate(title, MRP.Font.HudStrong, textW - rightW),
		MRP.Font.HudStrong, textX, y, MRP.Alpha(tone, 255 * alpha),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	draw.SimpleText(right or "", MRP.Font.HudMicro, x + w, y + MRP.SH(1),
		MRP.Alpha(MRP.Color.OverlayMuted, 255 * alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	 
	 
	local barOffset = 14

	if hasSub(view) and not view.done then
		local sub = obj.label or ""
		local far = distanceTo(obj.where)
		local tail = (view.steps and view.steps > 1 or #(view.objectives or {}) > 1)
			and MRP_Quests.ObjCounter(obj) or nil

		if far then tail = tail and (tail .. " - " .. far) or far end

		local tailW = tail and (MRP.TextWidth(tail, MRP.Font.HudMicro) + MRP.SH(6)) or 0

		draw.SimpleText(MRP.Truncate(sub, MRP.Font.HudMicro, textW - tailW), MRP.Font.HudMicro,
			textX, y + MRP.SH(13), MRP.Alpha(MRP.Color.OverlayMuted, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		if tail then
			draw.SimpleText(tail, MRP.Font.HudMicro, x + w, y + MRP.SH(13),
				MRP.Alpha(MRP.Color.OverlaySoft, 255 * alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		end

		barOffset = 25
	end

	 
	 
	local barY = y + MRP.SH(barOffset)
	local barH = MRP.SH(3)
	local frac = MRP.Motion(state, "bar" .. def.id, view.frac, MRP.Speed.Base)

	MRP.Draw.RoundedBox(x, barY, w, barH, barH * 0.5,
		MRP.Alpha(MRP.Color.OverlayTrack, 255 * alpha))

	




	if frac > 0 then
		local fill = view.done and MRP.Color.Success or MRP.Color.OverlayText
		local beat = fresh and (0.7 + 0.3 * math.abs(math.sin(RealTime() * 3))) or 1

		MRP.Draw.RoundedBox(x, barY, math.max(barH, w * frac), barH, barH * 0.5,
			MRP.Alpha(fill, 255 * alpha * beat))
	end
end









 
local keys = {}

local function keysOf(id)
	local k = keys[id]

	if not k then
		k = { bar = "bar" .. id, ev = "mrp_quests.q." .. tostring(id) }
		keys[id] = k
	end

	return k
end

local lastFrac = {}

local function drawLineSticker(St, view, x, y, w, alpha)
	local def = view.def
	local k = keysOf(def.id)
	local iconD = MRP.SH(18)

	local fresh = recent[def.id] and recent[def.id] > RealTime()

	 
	local prev = lastFrac[def.id]
	if prev and view.frac > prev then St.Mark(k.ev) end
	lastFrac[def.id] = view.frac

	local age = St.Since(k.ev)
	local icx, icy = x + iconD / 2, y + iconD / 2 - MRP.SH(1)
	local wiggle = (view.done and age < 0.45) and 14 * math.sin(age * 32) * (1 - age / 0.45) or 0
	local ip = St.Push(icx, icy, 1 + 0.35 * St.Bounce(age, 0.35), wiggle)

	if view.done then
		St.Icon("check", icx, icy, iconD, MRP.Color.Success, alpha)
	else
		St.Icon(def.icon, icx, icy, iconD, MRP.Color.OverlayBg, alpha)
	end

	St.Pop(ip)

	if age < 0.5 and MRP.Vif and MRP.Vif.Burst then
		MRP.Vif.Burst(icx, icy, age / 0.5, iconD * 0.75, view.done and MRP.Color.Success or MRP.Brand.Peach, 7)
	end

	local textX = x + iconD + MRP.SH(6)
	local textW = w - iconD - MRP.SH(6)
	local tone = view.done and MRP.Color.Success or MRP.Color.OverlayText

	local tlines = titleLines(view, w)

	for i, l in ipairs(tlines) do
		St.Text(l, MRP.Font.HudStrong, textX, y + MRP.SH(TITLE_LH) * (i - 1), MRP.Fade(tone, alpha))
	end

	 
	local extra = MRP.SH(TITLE_LH) * (#tlines - 1)
	local right, obj = rightOf(view)

	if right then
		St.Text(right, MRP.Font.HudMicro, x + w, y + MRP.SH(1),
			MRP.Fade(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end

	local barOffset = 14

	if hasSub(view) and not view.done then
		local sub = obj.label or ""
		local far = distanceTo(obj.where)
		local tail = (view.steps and view.steps > 1 or #(view.objectives or {}) > 1)
			and MRP_Quests.ObjCounter(obj) or nil

		if far then tail = tail and (tail .. " - " .. far) or far end

		local tailW = tail and (MRP.TextWidth(tail, MRP.Font.HudMicro) + MRP.SH(6)) or 0

		St.Text(MRP.Truncate(sub, MRP.Font.HudMicro, textW - tailW), MRP.Font.HudMicro,
			textX, y + MRP.SH(13) + extra, MRP.Fade(MRP.Color.OverlaySoft, alpha))

		if tail then
			St.Text(tail, MRP.Font.HudMicro, x + w, y + MRP.SH(13) + extra,
				MRP.Fade(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		end

		barOffset = 25
	end

	 
	 
	local frac = MRP.Motion(state, k.bar, view.frac, MRP.Speed.Base)
	local beat = fresh and (0.7 + 0.3 * math.abs(math.sin(RealTime() * 3))) or 1

	St.Bar(textX, y + MRP.SH(barOffset) + extra, textW, MRP.SH(5), frac,
		view.done and MRP.Color.Success or MRP.Color.OverlayText, alpha * beat)
end

local function paintStickers(St, x, y, w, h, pad, headH, lines, done, total, reveal)
	local hx, hy = x + pad, y + pad * 0.6
	local iconD = MRP.SH(18)

	St.Icon("calendar", hx + iconD / 2, hy + iconD / 2 - MRP.SH(2), iconD, MRP.Brand.Peach)

	St.Text("QUÊTES", MRP.Font.HudMicro, hx + iconD + MRP.SH(6), hy + MRP.SH(1.5), MRP.Color.OverlayText)

	local tally = ("%d/%d"):format(done, total)
	local streak = MRP_Quests.Me.streak
	local rx = x + w + pad

	if streak > 1 then
		local mult = ("×%.1f"):format(MRP_Quests.Me.mult)
		local mh = MRP.SH(16)
		local mw = MRP.TextWidth(mult, MRP.Font.HudMicro) + MRP.SH(MRP.Space.XS) * 2
		local my = math.Round(hy + MRP.SH(1.5) + (select(2, MRP.TextSize(mult, MRP.Font.HudMicro)) - mh) / 2)

		St.Pill(rx - mw, my, mw, mh, MRP.Color.Warning)
		MRP.Draw.Text(mult, MRP.Font.HudMicro, math.Round(rx - mw / 2), math.Round(my + mh / 2),
			St.InkOn(MRP.Color.Warning), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		rx = rx - mw - MRP.SH(6)
	end

	St.Text(tally, MRP.Font.HudMicro, rx, hy + MRP.SH(1.5), MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	if reveal <= 0.02 then return end

	render.SetScissorRect(x - MRP.SH(8), y + headH, x + w + pad * 2 + MRP.SH(4), y + h + pad, true)

	local ly = y + headH + MRP.SH(4)

	for index = 1, lines do
		local view = shown[index]

		if view then
			drawLineSticker(St, view, x + pad, ly, w, reveal)

			ly = ly + lineHeight(view, w) + MRP.SH(3)
		end
	end

	render.SetScissorRect(0, 0, 0, 0, false)
end

local function paint()
	if not cvShow:GetBool() or cvHidden:GetBool() then return end
	if not MRP_Quests.ShowHUD() then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ply = LocalPlayer()

	if not IsValid(ply) or not ply:Alive() then return end

	local reveal = MRP.Motion(state, "open", 1, MRP.Speed.Base)

	local done, total = MRP_Quests.Tally("daily")

	 
	 
	local lines = math.min(#shown, ScrH() < 900 and 3 or MAX_LINES)

	if total == 0 and lines == 0 then return end

	local pad = MRP.SH(8)
	local w = math.min(MRP.SH(170), ScrW() * 0.16)
	local headH = MRP.SH(19)
	local linesH = 0

	for index = 1, lines do linesH = linesH + lineHeight(shown[index], w) end

	local h = headH + (linesH + pad) * reveal
	 
	 
	 
	local x = ScrW() - w - MRP.SH(14) - pad * 2
	local y = math.max(MRP.SH(67), ScrH() * 0.26)

	 
	local St = MRP.Sticker
	local sticker = St and St.Icon and St.Bar and St.Text and St.Since

	if sticker then h = headH + (linesH + lines * MRP.SH(3) + pad) * reveal end

	 
	 
	MRP_Quests.HudBox = { x = x, y = y, w = w + pad * 2, bottom = y + h + pad, frame = FrameNumber() }

	if sticker then

		local screen = MRP.Draw.Screen

		if screen then
			screen(paintStickers, St, x, y, w, h, pad, headH, lines, done, total, reveal)
		else
			paintStickers(St, x, y, w, h, pad, headH, lines, done, total, reveal)
		end

		return
	end

	 
	 
	local radius = MRP.SH(MRP.Radius.LG)

	MRP.Draw.RoundedBox(x, y, w + pad * 2, h + pad, radius, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w + pad * 2, h + pad, radius, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	 
	local hx, hy = x + pad, y + pad * 0.6

	MRP.Icon("calendar", hx, hy + MRP.SH(1), MRP.SH(11), MRP.Color.OverlaySoft)

	draw.SimpleText("QUÊTES", MRP.Font.HudMicro, hx + MRP.SH(15.5), hy + MRP.SH(1.5),
		MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local tally = ("%d/%d"):format(done, total)
	local streak = MRP_Quests.Me.streak

	if streak > 1 then
		local sx = x + w + pad
		local sw = MRP.TextWidth(("×%.1f"):format(MRP_Quests.Me.mult), MRP.Font.HudMicro)

		draw.SimpleText(("×%.1f"):format(MRP_Quests.Me.mult), MRP.Font.HudMicro,
			sx, hy + MRP.SH(1.5), MRP.Color.Warning, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

		draw.SimpleText(tally, MRP.Font.HudMicro, sx - sw - MRP.SH(6), hy + MRP.SH(1.5),
			MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	else
		draw.SimpleText(tally, MRP.Font.HudMicro, x + w + pad, hy + MRP.SH(1.5),
			MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
	end

	 
	if reveal <= 0.02 then return end

	render.SetScissorRect(x, y + headH, x + w + pad * 2, y + h + pad, true)

	local ly = y + headH + MRP.SH(1.5)

	for index = 1, lines do
		local view = shown[index]

		if view then
			drawLine(view, x + pad, ly, w, reveal)

			ly = ly + lineHeight(view)
		end
	end

	render.SetScissorRect(0, 0, 0, 0, false)
end

hook.Add("HUDPaint", "MRP_Quests.HUD", paint)

 
hook.Remove("PlayerButtonDown", "MRP_Quests.Keys")

concommand.Add("mrp_quests_hud_toggle", MRP_Quests.ToggleHUD,
	nil, "Montre ou cache le suivi des quêtes")

