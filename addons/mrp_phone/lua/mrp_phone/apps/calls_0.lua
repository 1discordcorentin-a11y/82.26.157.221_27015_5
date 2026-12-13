-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/calls.lua
























local P = MRP_Phone
local S = P.Social

local app = P.RegisterApp("calls", {
	name = "Téléphone",
	icon = "phone",
	accent = "menthe",
	order = 9,
	dock = true,
	desc = "Appeler ses contacts : les voix sont reliées à toute distance.",
	available = function() return MRP_ID ~= nil and MRP_Voice ~= nil and MRP_Voice.LinkOf ~= nil end,
	rates = { dial = 2, answer = 0.5, decline = 0.5, hangup = 0.5, dialSOS = 2, camera = 0.5, flip = 0.5, dialPNJ = 2 },
})

local RING_TIME = 30

 
app.RING_TIME = RING_TIME

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/calls.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

P.CallState = P.CallState or nil

local backPatch

local function stopBack()
	if backPatch then backPatch:Stop() backPatch = nil end
end

local REASONS = {
	hangup = "Appel terminé",
	declined = "Appel refusé",
	missed = "Pas de réponse",
	lost = "Appel interrompu",
}

 
function P.Call(id, name, video)
	if isstring(id) and string.sub(id, 1, 4) == "pnj:" and P.CallPNJ then return P.CallPNJ(id, name) end

	P.Request("calls", "dial", { to = id, video = video == true or nil }, function(ok, msg)
		if not ok then
			P.Sfx("hangup")
			P.OS.Toast(msg or "Appel impossible.", "warning")
		end
	end)
end

P.Listen("calls", "state", function(d)
	if d.kind == "outgoing" then
		P.CallState = { phase = "out", id = d.id, name = d.name, avatar = d.avatar, at = RealTime(), video = d.video }
		stopBack()
		if P.Loops.back and file.Exists("sound/" .. P.Loops.back, "GAME") then
			backPatch = CreateSound(LocalPlayer(), P.Loops.back)
			backPatch:PlayEx(0.6, 100)
		end
	elseif d.kind == "incoming" then
		P.CallState = { phase = "in", id = d.id, name = d.name, avatar = d.avatar, at = RealTime(), video = d.video }

		if not (P.OS and P.OS.IsVisible()) then
			MRP.Notify({ title = d.video and "Appel vidéo entrant" or "Appel entrant", text = d.name .. " : sortez votre téléphone pour répondre.", kind = "brand", icon = "phone", silent = true, life = RING_TIME })
		end
	elseif d.kind == "connected" then
		stopBack()
		if P.CallState and P.CallState.id == d.id then
			P.CallState.phase = "on"
			P.CallState.since = RealTime()
		end
		P.Sfx("connect")
	elseif d.kind == "video" then
		local st = P.CallState
		if st and st.id == d.id then
			st.mine, st.theirs, st.peer = d.mine, d.theirs, d.peer
			st.mineBack, st.theirsBack = d.mineBack == true, d.theirsBack == true
			st.videoAt = RealTime()
		end
	elseif d.kind == "ended" then
		stopBack()
		if P.CallState and P.CallState.id == d.id then
			P.CallState.phase = "ended"
			P.CallState.reason = REASONS[d.reason] or "Appel terminé"
			P.CallState.endedAt = RealTime()
		end
		P.Sfx("hangup")
	end
end)










local PNJ_VOIX = "https://modernlyrp.fr/pnj/voix/2/"
local PNJ_RING = 2.2

P.PNJMarks = P.PNJMarks or {}
local pnjSeq, pnjCanal = 0, nil

local function pnjEnd(reason)
	local st = P.CallState
	if not (st and st.pnj) or st.phase == "ended" then return end

	stopBack()
	if IsValid(pnjCanal) then pnjCanal:Stop() end
	pnjCanal = nil

	st.phase, st.reason, st.endedAt = "ended", reason or "Appel terminé", RealTime()
	P.Sfx("hangup")
end
P.EndPNJCall = pnjEnd

 
local function pnjVoice(d, onDone)
	local on, vol = GetConVar("mrp_pnj_voix"), GetConVar("mrp_pnj_voix_volume")
	local line = isstring(d.line) and string.match(d.line, "^tel_%d%d$")
	local timbre = isstring(d.timbre) and string.match(d.timbre, "^[hf][12]$")

	if (on and not on:GetBool()) or not line or not timbre then return onDone(3) end

	local done = false
	local function finish(len)
		if done then return end
		done = true
		onDone(len)
	end

	 
	timer.Simple(4, function() finish(3) end)

	sound.PlayURL(PNJ_VOIX .. line .. "_" .. timbre .. ".mp3", "noblock", function(ch)
		local st = P.CallState
		if not IsValid(ch) then return finish(3) end
		if done or not (st and st.seq == d.seq and st.phase == "on") then ch:Stop() return end

		if IsValid(pnjCanal) then pnjCanal:Stop() end
		pnjCanal = ch
		ch:SetVolume(math.Clamp(vol and vol:GetFloat() or 0.8, 0, 1))
		ch:Play()

		local len = ch:GetLength()
		finish(len and len > 0 and len or 3)
	end)
end

 
function P.PNJShare(id, d)
	if not (istable(d.pos) and isnumber(d.pos.x) and isnumber(d.pos.y) and isnumber(d.pos.z)) then return end

	local pos = Vector(d.pos.x, d.pos.y, d.pos.z)
	local life = math.Clamp(tonumber(d.life) or 600, 30, 14400)

	P.SetWaypoint(pos, d.name, id)
	 
	if P.Waypoint then P.Waypoint.life, P.Waypoint.departs = life, d.departs == true end

	P.PNJMarks[id] = { pos = pos, label = d.name, place = d.place, untilT = RealTime() + life }

	MRP.Notify({ title = d.name or "Position reçue", text = d.place and ("Position reçue : " .. d.place .. ".") or "Position reçue sur le GPS.",
		kind = "success", icon = "pin" })
end

function P.CallPNJ(id, name)
	if P.CallState and P.CallState.phase ~= "ended" then
		return P.OS.Toast("Vous êtes déjà en ligne.", "warning")
	end

	pnjSeq = pnjSeq + 1
	local seq = pnjSeq

	P.CallState = { phase = "out", id = id, name = name, avatar = id, at = RealTime(), pnj = true, seq = seq }

	stopBack()
	if P.Loops.back and file.Exists("sound/" .. P.Loops.back, "GAME") then
		backPatch = CreateSound(LocalPlayer(), P.Loops.back)
		backPatch:PlayEx(0.6, 100)
	end

	P.Request("calls", "dialPNJ", { to = id }, function(ok, msg, d)
		local st = P.CallState
		if not (st and st.seq == seq and st.phase == "out") then return end
		if not ok or not istable(d) then return pnjEnd(msg or "Appel impossible") end

		d.seq = seq
		if isstring(d.name) and d.name ~= "" then st.name = d.name end

		timer.Simple(math.max(0, PNJ_RING - (RealTime() - st.at)), function()
			local s2 = P.CallState
			if not (s2 and s2.seq == seq and s2.phase == "out") then return end

			stopBack()
			s2.phase, s2.since = "on", RealTime()
			s2.line = isstring(d.text) and d.text or nil
			P.Sfx("connect")

			pnjVoice(d, function(len)
				 
				if d.status == "present" then
					timer.Simple(math.min(len * 0.7, 2.5), function()
						local s3 = P.CallState
						if s3 and s3.seq == seq then P.PNJShare(id, d) end
					end)
				end

				timer.Simple(len + 0.9, function()
					local s3 = P.CallState
					if s3 and s3.seq == seq and s3.phase == "on" then
						pnjEnd(d.status == "police" and "Il a raccroché" or "Appel terminé")
					end
				end)
			end)
		end)
	end)
end

 
hook.Add("MRP_GPS.MapMarkers", "mrp_phone.PNJ", function(add)
	local now = RealTime()

	for id, m in pairs(P.PNJMarks) do
		if now > m.untilT then
			P.PNJMarks[id] = nil
		else
			add({ pos = m.pos, label = m.label, icon = "pin", col = MRP.Color.Danger, showLabel = true, ptypeLabel = m.place or "Contact" })
		end
	end
end)

 
 
 
 
 
 






local FACE_W, FACE_H = 480, 960
local SELF_W, SELF_H = 240, 420
P.VideoClock = { face = 0, self = 0 }    
local clock = P.VideoClock

 
function P.CallPeer()
	local st = P.CallState
	if not st or st.phase ~= "on" or not st.theirs then return nil end

	local peer = Entity(st.peer or 0)
	if IsValid(peer) and peer:IsPlayer() and not peer:IsDormant() then return peer end
end

local function videoVisible()
	local st = P.CallState
	return st and st.phase == "on" and (st.theirs or st.mine) and P.OS and P.OS.state ~= "hidden"
end

hook.Add("PostRender", "mrp_phone.Video", function()
	if not videoVisible() or not P.RenderCam or not P.CamView then return end

	local st, now = P.CallState, RealTime()
	local root = P.OS.Root()
	local sw, sh = FACE_W, FACE_H
	if root and IsValid(root.Screen) then sw, sh = root.Screen:GetSize() end

	local peer = P.CallPeer()
	if peer and now >= clock.face then
		clock.face = now + 1 / 24
		st.faceW = math.Clamp(math.floor(FACE_H * sw / math.max(sh, 1)), 64, FACE_W)
		 
		 
		 
		P.RenderCam(P.ScreenRT("facetime", FACE_W, FACE_H), P.CamView(peer, st.theirsBack and "back" or "front", st.faceW, FACE_H), true)
	end

	if st.mine and now >= clock.self then
		clock.self = now + 1 / 12
		P.RenderCam(P.ScreenRT("facetime_self", SELF_W, SELF_H), P.CamView(LocalPlayer(), st.mineBack and "back" or "front", SELF_W, SELF_H), not st.mineBack)
	end
end)

 
function P.ToggleCallCamera()
	local st = P.CallState
	if not st or st.phase ~= "on" then return end

	P.Request("calls", "camera", { on = not st.mine }, function(ok, msg)
		if not ok and msg then P.OS.Toast(msg, "warning") end
	end)
end

 
function P.FlipCallCamera()
	local st = P.CallState
	if not st or st.phase ~= "on" or not st.mine then return end

	P.Request("calls", "flip", { back = not st.mineBack }, function(ok, msg)
		if not ok and msg then P.OS.Toast(msg, "warning") end
	end)
end

local CALLUI = {}

function CALLUI:Init()
	self.t = P.SpringAt(0)
	self:SetZPos(9)
end

function CALLUI:Buttons(w, h)
	local st = P.CallState
	local s = P.S(64)
	local y = h - P.S(T.HomeBar) - P.S(40) - s

	 
	 
	if st and st.phase == "in" then
		return {
			{ id = "decline", x = w * 0.28 - s / 2, y = y, s = s, col = MRP.Color.Danger, ink = T.OnWall, icon = "close", label = "Refuser" },
			{ id = "answer", x = w * 0.72 - s / 2, y = y, s = s, col = MRP.Color.Success, ink = T.OnWall, icon = "phone", label = "Répondre", bounce = true },
		}
	elseif st and st.phase == "on" and st.pnj then
		return { { id = "hangup", x = (w - s) / 2, y = y, s = s, col = MRP.Color.Danger, ink = T.OnWall, icon = "phone", label = "Raccrocher", rot = true } }
	elseif st and st.phase == "on" then
		local accent = P.Accent()
		local camera = { id = "camera", x = w * 0.26 - s / 2, y = y, s = s, col = st.mine and accent.col or T.Glass, ink = st.mine and accent.ink or T.OnWall,
			icon = "camera", label = st.mine and "Caméra allumée" or "Caméra" }
		local hangup = { id = "hangup", x = w * 0.74 - s / 2, y = y, s = s, col = MRP.Color.Danger, ink = T.OnWall, icon = "phone", label = "Raccrocher", rot = true }

		 
		if st.mine then
			camera.x, hangup.x = w * 0.2 - s / 2, w * 0.8 - s / 2
			return { camera, { id = "flip", x = (w - s) / 2, y = y, s = s, col = T.Glass, ink = T.OnWall, icon = "refresh", label = "Retourner" }, hangup }
		end

		return { camera, hangup }
	elseif st and st.phase == "out" then
		return { { id = "hangup", x = (w - s) / 2, y = y, s = s, col = MRP.Color.Danger, ink = T.OnWall, icon = "phone", label = "Raccrocher", rot = true } }
	end

	return {}
end

 
 
 
function CALLUI:Step()
	local st = P.CallState
	local want = st ~= nil and not (st.phase == "ended" and RealTime() - (st.endedAt or 0) > 1.6)

	if st and st.phase == "ended" and RealTime() - (st.endedAt or 0) > 1.6 then P.CallState = nil end

	local t = P.Spring(self.t, want and 1 or 0, T.Spring)
	local visible = t > 0.01 or want

	if self:IsVisible() ~= visible then self:SetVisible(visible) end
	if visible then self:MoveToFront() end
end

function CALLUI:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local mx, my = self:CursorPos()

	for _, b in ipairs(self:Buttons(self:GetSize())) do
		if (mx - b.x - b.s / 2) ^ 2 + (my - b.y - b.s / 2) ^ 2 <= (b.s / 2) ^ 2 then
			MRP.Play("Click")

			if b.id == "hangup" and P.CallState and P.CallState.pnj then return pnjEnd("Appel terminé") end
			if b.id == "hangup" and P.CallState and P.CallState.phase == "out" then stopBack() end
			if b.id == "camera" then return P.ToggleCallCamera() end
			if b.id == "flip" then return P.FlipCallCamera() end

			P.Request("calls", b.id, nil, function(ok, msg)
				if not ok and msg then P.OS.Toast(msg, "warning") end
			end)
			return
		end
	end
end

local function fmt(sec)
	sec = math.max(0, math.floor(sec))
	return ("%02d:%02d"):format(math.floor(sec / 60), sec % 60)
end

function CALLUI:Paint(w, h)
	local st = P.CallState
	local t = self.t.x
	if not st and t < 0.01 then return end
	st = st or {}

	surface.SetAlphaMultiplier(math.Clamp(t, 0, 1))

	 
	if st.phase == "on" and (st.theirs or st.mine) then
		self:PaintVideo(w, h, st)
		surface.SetAlphaMultiplier(1)
		return
	end

	 
	P.DrawWall(0, 0, w, h, P.Wall())
	Draw.Box(0, 0, w, h, MRP.Alpha(MRP.Color.Black, 170))

	local cy = h * 0.32 + (1 - t) * P.S(30)
	local s = P.S(104)
	local id = st.avatar or "?"

	 
	 
	if st.phase == "in" or st.phase == "out" then
		for i = 0, 2 do
			local k = ((RealTime() * 0.8 + i / 3) % 1)
			Draw.Arc(w / 2, cy, s / 2 + k * P.S(60), MRP.S(MRP.Stroke.Thin), 0, 360, MRP.Alpha(T.OnWall, 120 * (1 - k)))
		end
	end

	if string.sub(id, 1, 4) == "sos:" then
		local sv = P.SOSById and P.SOSById[string.sub(id, 5)]
		local accent = P.AccentOf(sv and sv.accent or "corail")
		Draw.Circle(w / 2, cy, s / 2, accent.col)
		MRP.Icon(sv and sv.icon or "warning", w / 2 - s * 0.3, cy - s * 0.3, s * 0.6, accent.ink)
	else
		S.DrawAvatar(w / 2 - s / 2, cy - s / 2, s, id, st.name or "")
	end

	Draw.TextShadow(st.name or "", P.F("big"), w / 2, cy + s / 2 + P.S(18), T.OnWall, TEXT_ALIGN_CENTER)

	local status
	if st.phase == "in" then status = st.video and "Appel vidéo entrant" or "Appel entrant"
	elseif st.phase == "out" then status = (st.video and "Appel vidéo" or "Appel en cours") .. string.rep(".", math.floor(RealTime() * 2) % 4)
	elseif st.phase == "on" then status = fmt(RealTime() - (st.since or RealTime()))
	elseif st.phase == "ended" then status = st.reason or "Appel terminé" end

	Draw.TextShadow(status or "", P.F("sub"), w / 2, cy + s / 2 + P.S(18) + draw.GetFontHeight(P.F("big")), T.OnWallSoft, TEXT_ALIGN_CENTER)

	 
	if st.pnj and st.line and (st.phase == "on" or st.phase == "ended") then
		local font = P.F("title")
		local ly = cy + s / 2 + P.S(30) + draw.GetFontHeight(P.F("big")) + draw.GetFontHeight(P.F("sub"))
		local lh = draw.GetFontHeight(font)

		for i, l in ipairs(MRP.WrapText("« " .. st.line .. " »", font, w - P.S(T.Pad) * 2)) do
			if i > 4 then break end
			Draw.TextShadow(l, font, w / 2, ly + (i - 1) * lh, T.OnWall, TEXT_ALIGN_CENTER)
		end
	end

	for _, b in ipairs(self:Buttons(w, h)) do
		local by = b.y
		if b.bounce then by = by - math.abs(math.sin(RealTime() * 4)) * P.S(6) end

		Draw.Circle(b.x + b.s / 2, by + b.s / 2, b.s / 2, b.col)
		MRP.Icon(b.icon, b.x + b.s * 0.25, by + b.s * 0.25, b.s * 0.5, b.ink)
		Draw.TextShadow(b.label, P.F("caption"), b.x + b.s / 2, b.y + b.s + P.S(8), T.OnWallSoft, TEXT_ALIGN_CENTER)
	end

	surface.SetAlphaMultiplier(1)
end

function CALLUI:PaintButtons(w, h)
	for _, b in ipairs(self:Buttons(w, h)) do
		Draw.Circle(b.x + b.s / 2, b.y + b.s / 2, b.s / 2, b.col)
		MRP.Icon(b.icon, b.x + b.s * 0.25, b.y + b.s * 0.25, b.s * 0.5, b.ink)
		Draw.TextShadow(b.label, P.F("caption"), b.x + b.s / 2, b.y + b.s + P.S(8), T.OnWallSoft, TEXT_ALIGN_CENTER)
	end
end

function CALLUI:PaintVideo(w, h, st)
	local peer = P.CallPeer()

	if peer then
		local _, mat = P.ScreenRT("facetime", FACE_W, FACE_H)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(mat)
		surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, (st.faceW or FACE_W) / FACE_W, 1)
	else
		 
		 
		P.DrawWall(0, 0, w, h, P.Wall())
		Draw.Box(0, 0, w, h, MRP.Alpha(MRP.Color.Black, 170))

		local s = P.S(96)
		S.DrawAvatar(w / 2 - s / 2, h * 0.34 - s / 2, s, st.avatar or "?", st.name or "")
		Draw.TextShadow(st.theirs and "Connexion de la vidéo..." or "Caméra de votre correspondant éteinte", P.F("sub"),
			w / 2, h * 0.34 + s / 2 + P.S(16), T.OnWallSoft, TEXT_ALIGN_CENTER)
	end

	 
	Draw.GradientBox(0, 0, w, P.S(110), { angle = 90, { col = MRP.Alpha(MRP.Color.Black, 160), pos = 0 }, { col = MRP.Alpha(MRP.Color.Black, 0), pos = 1 } })
	Draw.GradientBox(0, h - P.S(190), w, P.S(190), { angle = 90, { col = MRP.Alpha(MRP.Color.Black, 0), pos = 0 }, { col = MRP.Alpha(MRP.Color.Black, 180), pos = 1 } })

	local top = P.S(T.StatusBar) + P.S(10)
	Draw.TextShadow(st.name or "", P.F("title"), P.S(T.Pad), top, T.OnWall)
	Draw.TextShadow(fmt(RealTime() - (st.since or RealTime())), P.F("caption"), P.S(T.Pad), top + draw.GetFontHeight(P.F("title")), T.OnWallSoft)

	 
	if st.mine then
		local pw = math.floor(w * 0.3)
		local ph = math.floor(pw * SELF_H / SELF_W)
		local px, py = w - pw - P.S(12), top
		local r = P.S(MRP.Radius.LG)
		local _, mat = P.ScreenRT("facetime_self", SELF_W, SELF_H)

		Draw.RoundedBox(px - P.S(2), py - P.S(2), pw + P.S(4), ph + P.S(4), r + P.S(2), MRP.Alpha(T.OnWall, 200))
		Draw.MaskStart()
			Draw.RoundedBox(px, py, pw, ph, r, color_white)
		Draw.MaskContent()
			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(mat)
			surface.DrawTexturedRect(px, py, pw, ph)
		Draw.MaskEnd()
	end

	self:PaintButtons(w, h)
end

vgui.Register("MRPPhoneCall", CALLUI, "Panel")

 
hook.Add("Think", "mrp_phone.CallUI", function()
	local root = P.OS and P.OS.Root()
	if not root then return end

	 
	if IsValid(root.CallUI) and not root.CallUI.Step then root.CallUI:Remove() end

	if not IsValid(root.CallUI) then
		root.CallUI = vgui.Create("MRPPhoneCall", root.Screen)
		root.CallUI:SetVisible(false)
	end

	local sw, sh = root.Screen:GetSize()
	if root.CallUI:GetWide() ~= sw or root.CallUI:GetTall() ~= sh then root.CallUI:SetSize(sw, sh) end

	root.CallUI:Step()
end)

 
 
 

local RECENT = {}

function RECENT:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(P.S(58))
end

 
local function onVideoChip(pnl)
	local mx = pnl:CursorPos()
	return mx > pnl:GetWide() - P.S(46)
end

function RECENT:DoClick()
	MRP.Play("Click")
	P.Call(self.r.id, self.r.name, onVideoChip(self))
end

function RECENT:Paint(w, h)
	local r = self.r
	if not r then return end

	local hover = MRP.Motion(self, "h", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	if hover > 0.01 then Draw.RoundedBox(0, 0, w, h, P.S(MRP.Radius.XL), MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end

	local s = P.S(40)
	S.DrawAvatar(P.S(8), (h - s) / 2, s, r.id, r.name, r.on)

	local x = P.S(8) + s + P.S(12)
	local fh = draw.GetFontHeight(P.F("title"))
	local top = (h - fh - draw.GetFontHeight(P.F("sub"))) / 2

	Draw.Text(MRP.Truncate(r.name, P.F("title"), w - x - P.S(60)), P.F("title"), x, top, r.missed and MRP.Color.Danger or MRP.Color.Text)

	local sub = (r.missed and "Manqué" or r.out and "Sortant" or "Entrant") .. (r.dur > 0 and (", " .. fmt(r.dur)) or "")
	Draw.Text(sub, P.F("sub"), x, top + fh, MRP.Color.TextMuted)

	Draw.Text(P.Ago(r.at), P.F("caption"), w - P.S(52), h / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	 
	local cs = P.S(34)
	local vh = self:IsHovered() and onVideoChip(self) and 1 or 0
	Draw.Circle(w - P.S(8) - cs / 2, h / 2, cs / 2, MRP.Alpha(P.AccentOf("menthe").col, 40 + 60 * vh))
	MRP.Icon("camera", w - P.S(8) - cs / 2 - cs * 0.28, h / 2 - cs * 0.28, cs * 0.56, P.AccentOf("menthe").col)
end

vgui.Register("MRPPhoneRecent", RECENT, "DButton")

function app.build(page, A)
	page:Section("Récents")

	local recents = page:Add("MRPColumn")
	recents:SetGap(0)

	local state = recents:Add("MRPPhoneState")
	state:SetTall(P.S(110))
	state:Setup("loading")

	page:Section("Appeler un contact")

	A:Request("fetch", nil, function(ok, msg, d)
		if not IsValid(page) then return end

		if not ok or #d.recents == 0 then
			state:Setup("empty", ok and "Aucun appel pour l'instant." or (msg or "Pas de réseau."), "phone")
			return
		end

		state:Remove()

		for _, r in ipairs(d.recents) do
			recents:Add("MRPPhoneRecent").r = r
		end

		recents:InvalidateLayout(true)
		page:InvalidateLayout(true)
	end)

	S.BuildList(page, A, "contacts", function(c) P.Call(c.id, c.name) end)
end

