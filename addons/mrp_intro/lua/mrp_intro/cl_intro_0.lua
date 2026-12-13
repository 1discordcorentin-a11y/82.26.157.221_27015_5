-- oink.industries
-- lua source: addons/mrp_intro/lua/mrp_intro/cl_intro.lua




























MRP_Intro = MRP_Intro or {}

local CFG = MRP_Intro.Config
local Path = MRP_Intro.Path

local Clamp = math.Clamp

 
local state = nil

 
 
 

local function smooth(t)
	t = Clamp(t, 0, 1)

	return t * t * (3 - 2 * t)
end

local function outCubic(t)
	t = Clamp(t, 0, 1)

	return 1 - (1 - t) ^ 3
end

 
local function elapsed()
	if not state then return 0 end

	return (Path.FilmTime(state.timeline, state.start, state.resume, CurTime()))
end

 
local function waiting()
	if not state or not state.timeline.holdEnd then return false end

	return not state.resume or CurTime() < state.resume
end

 
local function canSkip()
	if not state or waiting() then return false end
	if state.replay or state.preview then return true end

	return elapsed() >= state.timeline.skipAt
end

 
 
local function blackAt(t)
	local cinema = MRP.Cinema
	local timeline = state.timeline

	 
	 
	local alpha = 1 - (CurTime() - state.start) / cinema.Open

	local shot = Path.ShotAt(timeline, t)
	local looping = waiting()

	if shot then
		local within = t - shot._start

		 
		if shot.fade and shot._index > 1 then
			alpha = math.max(alpha, 1 - within / cinema.Fade)
		end

		 
		local following = timeline.shots[shot._index + 1]

		 
		if following and following.fade and not (looping and shot._finish >= timeline.holdEnd) then
			alpha = math.max(alpha, 1 - (shot._finish - t) / cinema.Fade)
		end
	end

	 
	if state.resume and CurTime() < state.resume then
		alpha = math.max(alpha, 1 - (state.resume - CurTime()) / CFG.ResumeDelay)
	end

	 
	alpha = math.max(alpha, 1 - (timeline.total - t) / cinema.Close)

	if state.closing then
		alpha = math.max(alpha, (SysTime() - state.closing) / cinema.Close)
	end

	return smooth(alpha)
end

 
 
 
local function textAt(shot, t)
	local cinema = MRP.Cinema
	local within = t - shot._start

	local arrive = outCubic((within - cinema.TextDelay) / cinema.TextIn)
	local leave = smooth((shot._finish - t) / cinema.TextOut)

	return math.min(arrive, leave), (1 - arrive) * MRP.S(cinema.Drift)
end

 
 
 
 
 
 
 
 
 
 
 
local freeze = {}

 
local function freezeTarget()
	if not freeze.rt then
		freeze.rt = GetRenderTargetEx("mrp_intro_fondu", ScrW(), ScrH(),
			RT_SIZE_FULL_FRAME_BUFFER, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGB888)

		freeze.mat = CreateMaterial("mrp_intro_fondu", "UnlitGeneric", {
			["$basetexture"] = freeze.rt:GetName(),
			["$ignorez"] = 1,
			["$vertexcolor"] = 1,
			["$vertexalpha"] = 1,
		})
	end

	return freeze
end

 
 
local CAPTURE = 0.2

 
 
 
 
local function joined(shot, following)
	if shot._joined == nil then
		local x1, y1, z1 = Path.Evaluate(shot, 1)
		local x2, y2, z2 = Path.Evaluate(following, 0)

		shot._joined = (x1 - x2) ^ 2 + (y1 - y2) ^ 2 + (z1 - z2) ^ 2 < 64 ^ 2
	end

	return shot._joined
end

 
 
 
 
local function dissolve(shot, t, w, h)
	local duration = MRP.Cinema.Dissolve or 0.6

	if duration <= 0 then return end

	local following = state.timeline.shots[shot._index + 1]

	if following and not following.fade and shot._finish - t < CAPTURE
		and not joined(shot, following) then
		render.CopyRenderTargetToTexture(freezeTarget().rt)
		freeze.from = shot._index
		freeze.token = state

		return
	end

	local within = t - shot._start

	if freeze.token ~= state or freeze.from ~= shot._index - 1 or within >= duration then return end

	surface.SetMaterial(freeze.mat)
	surface.SetDrawColor(255, 255, 255, 255 * (1 - smooth(within / duration)))
	surface.DrawTexturedRect(0, 0, w, h)
end

 
 
 

local Screen = {}

 
 
 
local function barHeight(w, h)
	return math.max(0, math.floor((h - w / MRP.Cinema.RatioShow) / 2))
end

 
local function wrap(text, font, width, maxLines)
	if not text or text == "" then return {} end

	local lines = {}

	for _, paragraph in ipairs(string.Explode("\n", text)) do
		for _, line in ipairs(MRP.WrapText(paragraph, font, width)) do
			lines[#lines + 1] = line

			if #lines >= maxLines then return lines end
		end
	end

	return lines
end

 
 
 
 
 
 
function Screen.Title(shot, w, h, bar, offset)
	local left = MRP.S(96)
	local width = math.min(MRP.S(900), w - left * 2)

	 
	local lines = wrap(shot.line == "" and shot.text or "", MRP.Font.BodyLarge, width, 3)
	local lineH = MRP.LineHeight("BodyLarge")

	local heroH = MRP.LineHeight("Hero")
	local captionH = MRP.LineHeight("Label")

	local block = (shot.caption ~= "" and captionH + MRP.S(14) or 0)
		+ (shot.title ~= "" and heroH or 0)
		+ (#lines > 0 and MRP.S(10) + #lines * lineH or 0)

	local y = h - bar - MRP.S(64) - block + offset

	 
	 
	local shadeH = math.floor(h * 0.45)
	MRP.Draw.GradientBox(0, h - bar - shadeH, w, shadeH, MRP.Grad.CinemaShade)

	if shot.caption ~= "" then
		MRP.Draw.GradientRounded(left, y + captionH / 2 - MRP.S(1), MRP.S(34), MRP.S(3),
			MRP.Radius.Pill, MRP.Grad.Brand)
		MRP.Draw.Text(MRP.Upper(shot.caption), MRP.Font.Label,
			left + MRP.S(48), y, MRP.Brand.Peach)

		y = y + captionH + MRP.S(14)
	end

	if shot.title ~= "" then
		MRP.Draw.TextShadow(shot.title, MRP.Font.Hero, left, y, MRP.Color.OverlayText,
			nil, nil, MRP.S(2))

		y = y + heroH
	end

	if #lines > 0 then
		y = y + MRP.S(10)

		for _, line in ipairs(lines) do
			MRP.Draw.TextShadow(line, MRP.Font.BodyLarge, left, y, MRP.Color.OverlaySoft)

			y = y + lineH
		end
	end
end

 
 
 
 
 
function Screen.Logo(shot, w, h, bar, offset)
	local logoH = MRP.S(170)
	local logoW = MRP.Logo.WordWidth(logoH)

	local captionH = MRP.LineHeight("Label")
	local titleH = MRP.LineHeight("H2")

	local cx = w / 2
	local y = h / 2 - logoH / 2 - MRP.S(40) + offset

	if logoW > 0 then
		MRP.Logo.DrawWord(cx - logoW / 2, y, logoH, nil, true)

		y = y + logoH + MRP.S(8)
	elseif shot.title ~= "" then
		 
		 
		MRP.Draw.TextShadow(shot.title, MRP.Font.Hero, cx, y + logoH / 2, MRP.Color.OverlayText,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, MRP.S(2))

		y = y + logoH + MRP.S(8)
	end

	if shot.caption ~= "" then
		MRP.Draw.Text(MRP.Upper(shot.caption), MRP.Font.Label, cx, y,
			MRP.Brand.Peach, TEXT_ALIGN_CENTER)

		y = y + captionH + MRP.S(10)
	end

	if logoW > 0 and shot.title ~= "" then
		MRP.Draw.TextShadow(shot.title, MRP.Font.H2, cx, y, MRP.Color.OverlayText,
			TEXT_ALIGN_CENTER, nil, MRP.S(2))

		y = y + titleH
	end

	for _, line in ipairs(wrap(shot.line == "" and shot.text or "", MRP.Font.Body, MRP.S(760), 2)) do
		MRP.Draw.TextShadow(line, MRP.Font.Body, cx, y + MRP.S(6), MRP.Color.OverlaySoft,
			TEXT_ALIGN_CENTER)

		y = y + MRP.LineHeight("Body")
	end
end

 
 
 
 
local function head(text, n)
	local out, count = {}, 0

	for char in string.gmatch(text, utf8.charpattern) do
		count = count + 1

		if not n or count <= n then out[count] = char end
	end

	return table.concat(out), count
end

 
 
 
 
 
 
 
 
 
function Screen.Subtitle(shot, w, h, bar, t)
	if shot.line == "" then return end

	local cinema = MRP.Cinema
	local within = t - shot._start
	local typing = within - cinema.TextDelay

	if typing <= 0 then return end

	local font, nameFont = MRP.Font.H2, MRP.Font.Label
	local lineH, nameH = MRP.LineHeight("H2"), MRP.LineHeight("Label")
	local gap = MRP.S(6)

	local width = math.min(MRP.S(1200), w - MRP.S(400) * 2)
	local lines = wrap(shot.line, font, width, 2)
	local block = nameH + gap + #lines * lineH

	 
	local total = 0
	for _, line in ipairs(lines) do total = total + select(2, head(line)) end

	local span = math.min(total / (cinema.TypeRate or 30),
		math.max(shot.duration - cinema.TextDelay - 1, 0.1))
	local shown = math.floor(total * Clamp(typing / span, 0, 1) + 0.5)

	local alpha = math.min(outCubic(typing / cinema.TextIn),
		smooth((shot._finish - t) / cinema.TextOut))

	if alpha <= 0 then return end

	 
	 
	local inBar = bar >= block + MRP.S(24)
	local y = inBar and h - bar + math.floor((bar - block) / 2) or h - MRP.S(32) - block
	local draw = inBar and MRP.Draw.Text or MRP.Draw.TextShadow
	local cx = math.floor(w / 2)

	surface.SetAlphaMultiplier(alpha)

	draw(MRP.Upper(CFG.Speaker or ""), nameFont, cx, y, MRP.Brand.Peach, TEXT_ALIGN_CENTER)

	y = y + nameH + gap

	for _, line in ipairs(lines) do
		if shown <= 0 then break end

		local part, count = head(line, shown)

		draw(part, font, cx - math.floor(MRP.TextWidth(line, font) / 2), y, MRP.Color.OverlayText)

		shown = shown - count
		y = y + lineH
	end

	surface.SetAlphaMultiplier(1)
end

 
 
 
 
 
 
 
function Screen.Marker(shot, alpha)
	local marker = shot.marker

	if not marker then return end

	local screen = Vector(marker[1], marker[2], marker[3]):ToScreen()

	if not screen.visible then return end

	local x, y = screen.x, screen.y

	local pulse = (math.sin(RealTime() * 3) + 1) / 2
	local ring = MRP.SH(12) + pulse * MRP.SH(4.5)

	MRP.Draw.Arc(x, y, ring, MRP.SH(1.5), 0, 360,
		MRP.Alpha(MRP.Color.OverlayText, 150 * (1 - pulse * 0.5)))
	MRP.Draw.Circle(x, y, MRP.SH(4.5), MRP.Color.OverlayText)

	 
	local label = marker[4]
	local font = MRP.Font.HudStrong

	local tw = MRP.TextWidth(label, font)
	local pillH = MRP.SH(25)
	local pillW = tw + MRP.SH(MRP.Space.LG)

	local px = x - pillW / 2
	local py = y - MRP.SH(58) - pillH

	MRP.Draw.Stroke(x, y - MRP.SH(7), x, py + pillH, MRP.SH(1.5), MRP.Alpha(MRP.Color.OverlayText, 160))
	MRP.Draw.RoundedBox(px, py, pillW, pillH, MRP.Radius.Pill, MRP.Color.OverlayBg)
	MRP.Draw.Outline(px, py, pillW, pillH, MRP.Radius.Pill, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	MRP.Draw.Text(label, font, x, py + pillH / 2, MRP.Color.OverlayText,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

 
 
 
function Screen.SkipHint(w, h, bar, label)
	local hold = not label and state.holdStart
		and Clamp((RealTime() - state.holdStart) / MRP.Cinema.Hold, 0, 1) or 0

	local font = MRP.Font.Micro
	local capW = MRP.TextWidth("ESPACE", font) + MRP.S(24)
	local capH = MRP.S(28)

	label = label or (state.skipSent and "Un instant…" or "Maintenir pour passer")
	local labelW = MRP.TextWidth(label, MRP.Font.Small)

	local right = w - MRP.S(56)
	local cy = bar > capH + MRP.S(16) and h - bar / 2 or h - MRP.S(40)

	local capX = right - labelW - MRP.S(12) - capW
	local capY = cy - capH / 2

	MRP.Draw.RoundedBox(capX, capY, capW, capH, MRP.S(MRP.Radius.SM), MRP.Color.OverlayRaise)

	 
	 
	if hold > 0 then
		MRP.Draw.RoundedBox(capX, capY, math.max(MRP.S(8), capW * hold), capH,
			MRP.S(MRP.Radius.SM), MRP.Color.OverlayText)
	end

	MRP.Draw.Outline(capX, capY, capW, capH, MRP.S(MRP.Radius.SM), MRP.S(MRP.Stroke.Hair),
		MRP.Color.OverlayBorder)
	MRP.Draw.Text("ESPACE", font, capX + capW / 2, cy,
		hold > 0.5 and MRP.Color.OverlayInk or MRP.Color.OverlayText,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	MRP.Draw.Text(label, MRP.Font.Small, right, cy, MRP.Color.OverlaySoft,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

function Screen.Paint(w, h)
	if not state then return end

	local t = elapsed()

	 
	if state.revealed then
		local alpha = 1 - smooth((SysTime() - state.revealed) / MRP.Cinema.Fade)

		surface.SetAlphaMultiplier(alpha)
		MRP.Draw.Box(0, 0, w, h, MRP.Color.Cinema)
		surface.SetAlphaMultiplier(1)

		return
	end

	local shot = Path.ShotAt(state.timeline, t)

	if shot then dissolve(shot, t, w, h) end

	local bar = barHeight(w, h)

	if shot then
		local alpha, offset = textAt(shot, t)

		if alpha > 0 then
			surface.SetAlphaMultiplier(alpha)

			Screen.Marker(shot, alpha)

			if shot.layout == "title" then
				Screen.Title(shot, w, h, bar, offset)
			elseif shot.layout == "logo" then
				Screen.Logo(shot, w, h, bar, offset)
			end

			surface.SetAlphaMultiplier(1)
		end
	end

	if bar > 0 then
		MRP.Draw.Box(0, 0, w, bar, MRP.Color.Cinema)
		MRP.Draw.Box(0, h - bar, w, bar, MRP.Color.Cinema)
	end

	if shot then Screen.Subtitle(shot, w, h, bar, t) end

	local black = blackAt(t)

	if black > 0 then
		surface.SetAlphaMultiplier(black)
		MRP.Draw.Box(0, 0, w, h, MRP.Color.Cinema)
		surface.SetAlphaMultiplier(1)
	end

	 
	 
	if canSkip() and not state.closing then
		local since = state.preview and t or (t - (state.replay and 0 or state.timeline.skipAt))

		surface.SetAlphaMultiplier(smooth(since / MRP.Cinema.TextIn))
		Screen.SkipHint(w, h, bar)
		surface.SetAlphaMultiplier(1)
	end

	 
	 
	if waiting() and not state.resume and not state.closing then
		local since = CurTime() - state.start - MRP.Cinema.Open

		surface.SetAlphaMultiplier(smooth(since / MRP.Cinema.TextIn))
		Screen.SkipHint(w, h, bar, state.continueSent and "Un instant…" or "Appuyer pour commencer")
		surface.SetAlphaMultiplier(1)
	end
end

MRP_Intro.Screen = Screen

local PANEL = {}

function PANEL:Init()
	self:SetPos(0, 0)
	self:SetSize(ScrW(), ScrH())
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)
	self:SetZPos(30000)
	self:ParentToHUD()
end

function PANEL:Think()
	if self:GetWide() ~= ScrW() or self:GetTall() ~= ScrH() then
		self:SetSize(ScrW(), ScrH())
	end
end

function PANEL:Paint(w, h)
	Screen.Paint(w, h)
end

vgui.Register("MRPIntroScreen", PANEL, "Panel")

 
 
 

 
 
 
 

local function openMusic(path, key, loop)
	local token = state

	 
	 
	MRP_Intro.OpenSound(path, "noplay noblock", function(channel)
		if not IsValid(channel) then return end

		 
		if state ~= token or state.closing then
			channel:Stop()
			return
		end

		channel:SetVolume(0)
		if loop then channel:EnableLooping(true) end

		state[key] = channel
	end)
end

local function startMusic()
	if state.timeline.holdEnd then openMusic(CFG.MusicWait, "musicWait", true) end

	openMusic(CFG.Music, "music", false)
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local function loadVoices()
	local token = state

	for _, shot in ipairs(state.timeline.shots) do
		local path = shot.voice

		 
		 
		if path then
			MRP_Intro.OpenSound(path, "noplay noblock", function(channel)
				if not IsValid(channel) then return end

				if state ~= token or state.closing then
					channel:Stop()
					return
				end

				channel:SetVolume(MRP_Intro.VoiceVolume())

				shot._voice = channel
			end)
		end
	end
end

 
local function voiceSpeaking()
	for _, shot in ipairs(state.timeline.shots) do
		local channel = shot._voice

		if IsValid(channel) and channel:GetState() == GMOD_CHANNEL_PLAYING then return true end
	end

	return false
end

local function updateVoices()
	local t = elapsed()
	local shot = Path.ShotAt(state.timeline, t)

	 
	 
	if state.lastVoiceT and t < state.lastVoiceT - 1 then
		for _, other in ipairs(state.timeline.shots) do
			if other.hold and other._voiceStarted then
				other._voiceStarted = nil

				local channel = other._voice

				if IsValid(channel) then
					channel:Pause()
					channel:SetTime(0)
				end
			end
		end
	end

	state.lastVoiceT = t

	local fall = 1

	if state.closing then
		fall = 1 - Clamp((SysTime() - state.closing) / MRP.Cinema.Close, 0, 1)
	end

	for _, other in ipairs(state.timeline.shots) do
		local channel = other._voice

		if IsValid(channel) then
			channel:SetVolume(MRP_Intro.VoiceVolume() * fall)

			 
			 
			if other ~= shot and other._voiceStarted and channel:GetState() == GMOD_CHANNEL_PLAYING
				and t > other._finish + 0.25 then
				 
				 
				channel:Pause()
			end
		end
	end

	if state.closing or not shot then return end

	local channel = shot._voice

	if not IsValid(channel) or shot._voiceStarted then return end

	local into = t - shot._start - MRP_Intro.Config.VoiceDelay

	if into < 0 then return end

	shot._voiceStarted = true

	 
	if into >= channel:GetLength() - 0.3 then return end

	if into > 0.25 then channel:SetTime(into) end

	channel:Play()
end

 
 
local function updateMusic()
	local target = MRP_Intro.MusicVolume()

	local rise = Clamp((CurTime() - state.start) / MRP.Cinema.Open, 0, 1)
	local fall = 1

	if state.closing then
		fall = 1 - Clamp((SysTime() - state.closing) / (MRP.Cinema.Close * 2), 0, 1)
	end

	local duckTarget = voiceSpeaking() and MRP_Intro.MusicUnderVoice() or 1

	state.duck = MRP.Approach(state.duck or 1, duckTarget, 3)

	local volume = target * rise * fall * state.duck

	 
	 
	local wait = state.musicWait

	if IsValid(wait) then
		if waiting() then
			local out = 1

			if state.resume then
				out = Clamp((state.resume - CurTime()) / CFG.ResumeDelay, 0, 1)
			end

			if wait:GetState() ~= GMOD_CHANNEL_PLAYING then wait:Play() end

			wait:SetVolume(volume * out)
		else
			wait:Stop()
			state.musicWait = nil
		end
	end

	local channel = state.music

	if not IsValid(channel) then return end

	 
	 
	 
	if not state.musicStarted then
		if waiting() then return end

		state.musicStarted = true

		local into = elapsed() - (state.timeline.holdEnd or 0)

		if into >= channel:GetLength() - 0.5 then return end
		if into > 0.25 then channel:SetTime(into) end

		channel:Play()
	end

	channel:SetVolume(volume)
end

 
 
 

 
local ALLOWED_BINDS = {
	toggleconsole = true,
	screenshot = true,
	jpeg = true,
}

local function installHooks()
	hook.Add("CalcView", "MRP_Intro.View", function()
		if not state or state.revealed then return end

		local pos, ang, fov = Path.CameraAt(state.timeline, elapsed())

		if not pos then return end

		return { origin = pos, angles = ang, fov = fov, drawviewer = false }
	end)

	 
	hook.Add("PreDrawViewModel", "MRP_Intro.Hide", function()
		if state and not state.revealed then return true end
	end)

	hook.Add("PreDrawPlayerHands", "MRP_Intro.Hide", function()
		if state and not state.revealed then return true end
	end)

	 
	 
	 
	hook.Add("HUDShouldDraw", "MRP_Intro.Hide", function()
		if state and not state.revealed then return false end
	end)

	hook.Add("PlayerBindPress", "MRP_Intro.Block", function(_, bind)
		if not state or state.revealed then return end

		local command = string.match(string.lower(bind or ""), "^%s*(%S+)")

		if command and ALLOWED_BINDS[command] then return end

		return true
	end)

	 
	 
	hook.Add("CreateMove", "MRP_Intro.Freeze", function(cmd)
		if not state or state.revealed then return end

		cmd:ClearMovement()
		cmd:ClearButtons()
		cmd:SetViewAngles(state.eyes)
	end)

	hook.Add("Think", "MRP_Intro.Think", function()
		if not state then return end

		updateVoices()
		updateMusic()

		 
		 
		if waiting() and not state.resume and not state.closing
			and not gui.IsGameUIVisible() and not IsValid(vgui.GetKeyboardFocus())
			and (input.IsKeyDown(KEY_SPACE) or input.IsKeyDown(KEY_ENTER)
				or input.IsMouseDown(MOUSE_LEFT))
			and (not state.continueSent or RealTime() - state.continueSent > 1.5)
			and CurTime() - state.start > MRP.Cinema.Open then
			state.continueSent = RealTime()
			state.released = false

			if state.preview then
				state.resume = CurTime() + CFG.ResumeDelay
			else
				net.Start("mrp_intro.Continue")
				net.SendToServer()
			end
		end

		 
		local holding = canSkip() and not state.closing
			and input.IsKeyDown(KEY_SPACE)
			and not gui.IsGameUIVisible()
			and not IsValid(vgui.GetKeyboardFocus())

		 
		 
		if state.continueSent and not state.released then
			state.released = not input.IsKeyDown(KEY_SPACE)
			holding = false
		end

		if holding then
			state.holdStart = state.holdStart or RealTime()

			if not state.skipSent and RealTime() - state.holdStart >= MRP.Cinema.Hold then
				state.skipSent = RealTime()

				if state.preview then
					MRP_Intro.Finish("skip")
				else
					net.Start("mrp_intro.Skip")
					net.SendToServer()
				end
			end
		else
			state.holdStart = nil
		end

		 
		 
		if state.skipSent and not state.closing and RealTime() - state.skipSent > 1.5 then
			state.skipSent = nil
		end

		 
		 
		 
		 
		if not state.closing and elapsed() >= state.timeline.total + (state.preview and 0 or 3) then
			MRP_Intro.Finish("end")
		end

		if state.closing and not state.revealed
			and SysTime() - state.closing >= MRP.Cinema.Close then
			MRP_Intro.Reveal()
		end

		if state.revealed and SysTime() - state.revealed >= MRP.Cinema.Fade then
			MRP_Intro.Teardown()
		end
	end)
end

local function removeHooks()
	hook.Remove("CalcView", "MRP_Intro.View")
	hook.Remove("PreDrawViewModel", "MRP_Intro.Hide")
	hook.Remove("PreDrawPlayerHands", "MRP_Intro.Hide")
	hook.Remove("HUDShouldDraw", "MRP_Intro.Hide")
	hook.Remove("PlayerBindPress", "MRP_Intro.Block")
	hook.Remove("CreateMove", "MRP_Intro.Freeze")
	hook.Remove("Think", "MRP_Intro.Think")
end

 
 
 

 
function MRP_Intro.Playing()
	return state ~= nil
end

 
 
 
 
 
 
function MRP_Intro.Play(shots, start, opts)
	opts = opts or {}

	if state then MRP_Intro.Teardown() end

	local timeline = Path.Timeline(MRP_Intro.CleanShots(shots))

	if #timeline.shots == 0 then return false end

	local ply = LocalPlayer()

	state = {
		timeline = timeline,
		start = start or CurTime(),
		replay = opts.replay == true,
		preview = opts.preview == true,
		onDone = opts.onDone,
		eyes = IsValid(ply) and ply:EyeAngles() or Angle(),
	}

	 
	 
	for _, shot in ipairs(timeline.shots) do Path.Prepare(shot) end

	if IsValid(MRP_Intro.Panel) then MRP_Intro.Panel:Remove() end

	MRP_Intro.Panel = vgui.Create("MRPIntroScreen")

	if MRP.Overlay then MRP.Overlay.Enter("mrp_intro") end

	installHooks()
	startMusic()
	loadVoices()

	return true
end

 
 
function MRP_Intro.Finish(reason)
	if not state or state.closing then return end

	state.closing = SysTime()
	state.reason = reason
end

 
 
 
function MRP_Intro.Reveal()
	if not state or state.revealed then return end

	state.revealed = SysTime()

	if MRP.Overlay then MRP.Overlay.Leave("mrp_intro") end
end

 
function MRP_Intro.Teardown()
	if not state then return end

	local current = state

	if not current.revealed then
		if MRP.Overlay then MRP.Overlay.Leave("mrp_intro") end
	end

	if IsValid(current.music) then current.music:Stop() end
	if IsValid(current.musicWait) then current.musicWait:Stop() end

	for _, shot in ipairs(current.timeline.shots) do
		if IsValid(shot._voice) then shot._voice:Stop() end
	end

	state = nil

	removeHooks()

	if IsValid(MRP_Intro.Panel) then MRP_Intro.Panel:Remove() end

	if current.onDone then current.onDone(current.reason) end

	if current.replay and current.reason == "damage" then
		MRP.Notify("Intro interrompue : vous êtes pris pour cible.", "warning")
	end
end

 
 
 
 
function MRP_Intro.Preview(shots, onDone)
	return MRP_Intro.Play(shots, CurTime(), { preview = true, onDone = onDone })
end

 
 
 

net.Receive("mrp_intro.Start", function()
	local shots = MRP.Net.ReadTable()
	local start = net.ReadDouble()
	local replay = net.ReadBool()

	if not istable(shots) then return end

	MRP_Intro.Play(shots, start, { replay = replay })
end)

net.Receive("mrp_intro.Resume", function()
	local resume = net.ReadDouble()

	if state and not state.resume then state.resume = resume end
end)

net.Receive("mrp_intro.Stop", function()
	local reason = net.ReadString()

	if not state or state.preview then return end

	MRP_Intro.Finish(reason)
end)

 
 
 

 
 
removeHooks()

if IsValid(MRP_Intro.Panel) then MRP_Intro.Panel:Remove() end

if MRP.Overlay then MRP.Overlay.Leave("mrp_intro") end

 
concommand.Add("mrp_intro_clear", function()
	MRP_Intro.Teardown()
end, nil, "Rend l'ecran si la cinematique d'arrivee reste bloquee")

