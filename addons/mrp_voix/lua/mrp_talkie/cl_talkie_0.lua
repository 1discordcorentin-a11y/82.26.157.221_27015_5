-- oink.industries
-- lua source: addons/mrp_voix/lua/mrp_talkie/cl_talkie.lua
















local T = MRP_Talkie
local Draw = MRP.Draw

 
 
 

local GROUP = "Radio"

if MRP.Keys then
	MRP.Keys.Register({
		id = "talkie_ptt", group = GROUP, order = 10,
		label = "Parler à la radio",
		help = "Maintenir pour émettre sur son canal",
		convar = "mrp_talkie_key_ptt",
		 
		 
		visible = function() return T.PushToTalk() end,
	})

	MRP.Keys.Register({
		id = "talkie_toggle", group = GROUP, order = 5,
		label = "Allumer / éteindre la radio",
		help = "Allumée, votre voix part aussi sur le canal de votre métier",
		convar = "mrp_talkie_key_toggle",
		default = KEY_N,
	})

	 
	 
	MRP.Keys.Register({
		id = "talkie_mute", group = GROUP, order = 7,
		label = "Couper mon micro radio",
		help = "Vous ne parlez plus dans la radio, seulement autour de vous, et vous l'entendez toujours",
		convar = "mrp_talkie_key_mute",
		default = KEY_P,
	})

	 
	 
	 
	 
	local mark = CreateClientConVar("mrp_talkie_mute_defaut", "0", true, false)
	local cv = GetConVar("mrp_talkie_key_mute")

	if mark:GetInt() < 2 then
		local code = cv and cv:GetInt() or 0
		if code <= 0 or code == KEY_M then RunConsoleCommand("mrp_talkie_key_mute", tostring(KEY_P)) end
		RunConsoleCommand("mrp_talkie_mute_defaut", "2")
	end

	MRP.Keys.Register({
		id = "talkie_menu", group = GROUP, order = 20,
		label = "Ouvrir la radio",
		help = "Changer de canal, de fréquence, régler le scanner",
		convar = "mrp_talkie_key_menu",
	})

	MRP.Keys.Register({
		id = "talkie_urgence", group = GROUP, order = 30,
		label = "Bouton d'urgence",
		help = "Radio de service : alerte son canal avec sa position",
		convar = "mrp_talkie_key_urgence",
	})
end

local function keyOf(id)
	return MRP.Keys and MRP.Keys.Get(id) or 0
end

 
 
 
 
 
 

 
 
local SOUNDS = {
	MyOn    = { T.Sound.On,  "npc/combine_soldier/vo/on2.wav",  "buttons/blip1.wav" },
	MyOff   = { T.Sound.Off, "npc/combine_soldier/vo/off2.wav", "buttons/blip2.wav" },
	OtherOn = { T.Sound.On,  "npc/combine_soldier/vo/on1.wav",  "buttons/blip1.wav" },
	OtherOff= { T.Sound.Off, "npc/combine_soldier/vo/off1.wav", "buttons/blip2.wav" },
	Urgence = { T.Sound.Urgence, "ambient/alarms/warningbell1.wav", "buttons/button17.wav" },
}

 
 
local ALWAYS = { Urgence = true }

local resolved = {}

local function play(key)
	if not ALWAYS[key] and not T.Opt("beeps") then return end

	local path = resolved[key]

	if not path then
		for i, candidate in ipairs(SOUNDS[key]) do
			if file.Exists("sound/" .. candidate, "GAME") then
				path = candidate
				 
				if i == 1 then resolved[key] = path end
				break
			end
		end
		path = path or SOUNDS[key][#SOUNDS[key]]
	end

	surface.PlaySound(path)
end

 
 
 

local ptt = {
	key  = false,    
	cmd  = false,    
	open = false,    
}

 
local function inputFree(me)
	if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return false end
	if IsValid(vgui.GetKeyboardFocus()) then return false end
	if me:IsTyping() then return false end

	return true
end

local function startTalk(voix)
	local me = LocalPlayer()

	 
	 
	 
	if not T.ChannelOf(me) or T.Muted(me) then return end

	ptt.open = true
	ptt.voix = voix == true
	RunConsoleCommand("mrp_talkie_tx", "1")
	 
	if not ptt.voix then permissions.EnableVoiceChat(true) end
	play("MyOn")
end

local function stopTalk()
	if not ptt.open then return end

	ptt.open = false
	RunConsoleCommand("mrp_talkie_tx", "0")
	if not ptt.voix then permissions.EnableVoiceChat(false) end
	ptt.voix = false
	play("MyOff")
end

concommand.Add("+mrp_talkie", function()
	ptt.cmd = true
	if not ptt.open then startTalk() end
end)

concommand.Add("-mrp_talkie", function()
	ptt.cmd = false
	if not ptt.key then stopTalk() end
end)

concommand.Add("mrp_talkie_menu", function() if T.OpenMenu then T.OpenMenu() end end)









 
local edges = {}

local function pressed(id, free)
	local code = keyOf(id)
	local down = free and code > 0 and input.IsButtonDown(code)
	local was = edges[id]

	edges[id] = down

	return down and not was
end

hook.Add("Think", "MRP_Talkie.Input", function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local free = inputFree(me)
	local code = T.PushToTalk() and keyOf("talkie_ptt") or 0
	local down = code > 0 and input.IsButtonDown(code)

	 
	 
	if down and not ptt.key and free then
		ptt.key = true
		if not ptt.open then startTalk() end
	elseif not down and ptt.key then
		ptt.key = false
		if not ptt.cmd then stopTalk() end
	end

	 
	if not T.PushToTalk() then
		local speaking = me:IsSpeaking() == true

		if speaking and not ptt.open and T.ChannelOf(me) and not T.Muted(me) and me:Alive() then
			startTalk(true)
		elseif not speaking and ptt.open and ptt.voix then
			stopTalk()
		end
	end

	 
	 
	if ptt.open and (not me:Alive() or not T.ChannelOf(me) or T.Muted(me)) then stopTalk() end

	if pressed("talkie_toggle", free) and T.HasTalkie(me) then RunConsoleCommand("mrp_talkie_toggle") end
	if pressed("talkie_mute", free) and T.ChannelOf(me) then RunConsoleCommand("mrp_talkie_mute") end
	if pressed("talkie_menu", free) and T.OpenMenu then T.OpenMenu() end
	if pressed("talkie_urgence", free) then RunConsoleCommand("mrp_talkie_urgence") end
end)

hook.Add("ShutDown", "MRP_Talkie.Release", function()
	if ptt.open then permissions.EnableVoiceChat(false) end
end)

 
 
 
 
 
 

net.Receive("mrp_talkie.Air", function()
	if net.ReadUInt(1) == 0 then
		local who = net.ReadEntity()
		local id = net.ReadString()

		if IsValid(who) then T.Air[who] = id ~= "" and id or nil end
		return
	end

	table.Empty(T.Air)

	for _ = 1, net.ReadUInt(8) do
		local who = net.ReadEntity()
		local id = net.ReadString()

		if IsValid(who) and id ~= "" then T.Air[who] = id end
	end
end)

hook.Add("EntityRemoved", "MRP_Talkie.Air", function(ent)
	if T.Air[ent] then T.Air[ent] = nil end
end)

 
 
 
 
 
 
 

local onAir = {}        







local static

local function updateStatic(on)
	on = on and T.Opt("static_bed") == true

	if on then
		if not static then
			static = CreateSound(LocalPlayer(), T.Sound.Static)
			if static then static:SetSoundLevel(0) end
		end
		if static then
			if not static:IsPlaying() then static:PlayEx(0, 100) end
			static:ChangeVolume(math.Clamp(tonumber(T.Opt("static_volume")) or 0.35, 0, 1), 0.08)
		end
	elseif static and static:IsPlaying() then
		static:Stop()
	end
end
local onAirList = {}    









T.Virtual = T.Virtual or {}

function T.SetVirtual(key, def)
	if not isstring(key) then return end
	T.Virtual[key] = istable(def) and def or nil
end

local virtOnAir = {}    

timer.Create("MRP_Talkie.OnAir", 0.1, 0, function()
	local me = LocalPlayer()
	if not IsValid(me) then return end

	local seen = {}

	for _, ply in player.Iterator() do
		if ply ~= me and T.Hears(me, ply) then
			seen[ply] = true
			if not onAir[ply] then play("OtherOn") end
		end
	end

	for ply in pairs(onAir) do
		if not seen[ply] then play("OtherOff") end
	end

	onAir = seen

	local virt = {}
	for key in pairs(T.Virtual) do
		virt[key] = true
		if not virtOnAir[key] then play("OtherOn") end
	end
	for key in pairs(virtOnAir) do
		if not virt[key] then play("OtherOff") end
	end
	virtOnAir = virt

	updateStatic(next(onAir) ~= nil or next(virt) ~= nil)

	table.Empty(onAirList)
	for ply in pairs(onAir) do onAirList[#onAirList + 1] = ply end
	table.sort(onAirList, function(a, b) return a:EntIndex() < b:EntIndex() end)
end)

 
 
 

T.Urgences = T.Urgences or {}

net.Receive("mrp_talkie.Urgence", function()
	local who = net.ReadEntity()
	local pos = net.ReadVector()
	local id = net.ReadString()
	local life = net.ReadUInt(9)

	local name = IsValid(who) and who:Nick() or "Un agent"

	 
	for i = #T.Urgences, 1, -1 do
		if T.Urgences[i].who == who then table.remove(T.Urgences, i) end
	end

	table.insert(T.Urgences, {
		who = who, pos = pos, name = name, chan = id,
		born = CurTime(), dies = CurTime() + life,
	})

	 
	 
	play("Urgence")

	MRP.Notify({
		title = "Urgence - " .. T.LabelOf(id),
		text = name .. " demande du renfort",
		kind = "danger", icon = "warning", life = 10, silent = true,
	})
end)

 
 
 






local R = {
	Width   = 210,      
	Head    = 32,
	Row     = 20,
	PadX    = MRP.Space.SM,
	PadY    = MRP.Space.XS,
	Icon    = 16,
	Gutter  = MRP.Space.SM,
	MaxRows = 4,
	Margin  = 28,

	Marker  = 34,      
	Edge    = 48,      
}

local hud = { y = nil, alpha = 0 }

local function fade(col, a)
	return ColorAlpha(col, col.a * a)
end

local function deviceIcon()
	return MRP.HasIcon and MRP.HasIcon("radio") and "radio" or "mic"
end

local function rowLine(x, y, w, h, text, sub, col, alpha)
	local font = MRP.Font.HudText
	local subFont = MRP.Font.HudMicro

	local dot = MRP.SH(5)
	Draw.RoundedBox(x, y + (h - dot) / 2, dot, dot, dot / 2, fade(col, alpha))

	local tx = x + dot + MRP.SH(MRP.Space.XS)
	local name = MRP.Truncate(text, font, w * 0.6)
	Draw.Text(name, font, tx, y + h / 2, fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if sub and sub ~= "" then
		local nw = MRP.TextWidth(name, font)
		local rest = x + w - (tx + nw + MRP.SH(MRP.Space.XS))
		Draw.Text(MRP.Truncate(sub, subFont, rest), subFont, x + w, y + h / 2,
			fade(MRP.Color.OverlayMuted, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end







local function stickers()
	local St = MRP.Sticker

	return St and St.Icon and St.Pill and St.Text and St.Since and St or nil
end

local TX_KEY = "mrp_talkie.tx"

local function stickerRow(St, x, y, w, h, text, sub, col, alpha)
	local font = MRP.Font.HudText
	local subFont = MRP.Font.HudMicro
	local dot = MRP.SH(3.5)

	St.Circle(x + dot, y + h / 2, dot, col, alpha)

	local tx = x + dot * 2 + MRP.SH(MRP.Space.XS)
	local name = MRP.Truncate(text, font, w * 0.6)
	St.Text(name, font, tx, y + h / 2, MRP.Fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if sub and sub ~= "" then
		local nw = MRP.TextWidth(name, font)
		local rest = x + w - (tx + nw + MRP.SH(MRP.Space.XS))
		St.Text(MRP.Truncate(sub, subFont, rest), subFont, x + w, y + h / 2,
			MRP.Fade(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

 
 
local NBSP = "\194\160"

local function whoName(ply)
	local mat = ply:GetNW2Int("mrp_matricule", 0)
	if mat > 0 then return "N°" .. NBSP .. mat .. " " .. ply:Nick() end

	return ply:Nick()
end

 
 
local function whoSub(ply)
	local J = MRP_JobRanks
	local rang = J and J.Rang and J.Rang(ply)
	local nom = istable(rang) and rang.nom

	if isstring(nom) and nom ~= "" then return nom end

	return team.GetName(ply:Team())
end

local function paintCardStickers(St, x, y, w, headH, rowH, a, tx, chan, scan, lines)
	local iconD = MRP.SH(24)
	local icx, icy = x + iconD / 2, y + headH / 2
	local accent = tx and MRP.Color.Primary or MRP.Color.OverlayBg

	local age = St.Since(TX_KEY)
	local ip = St.Push(icx, icy, 1 + 0.35 * St.Bounce(age, 0.35))

	St.Icon(deviceIcon(), icx, icy, iconD, accent, a)

	St.Pop(ip)

	if age < 0.5 and MRP.Vif and MRP.Vif.Burst then
		MRP.Vif.Burst(icx, icy, age / 0.5, iconD * 0.75, MRP.Color.Primary, 7)
	end

	local cx = x + iconD + MRP.SH(MRP.Space.XS)
	local cy = icy
	local mainId = chan or scan

	local label = chan and T.LabelOf(chan) or ("Scanner - " .. T.LabelOf(scan))
	St.Text(MRP.Upper(label), MRP.Font.HudMicro, cx, cy, MRP.Fade(MRP.Color.OverlaySoft, a),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local right = x + w

	if tx then
		local pill = MRP.Upper("Émission")
		local pw = MRP.TextWidth(pill, MRP.Font.HudMicro) + MRP.SH(MRP.Space.SM) * 2
		local ph = MRP.SH(16)
		local py = math.Round(cy - ph / 2)

		St.Pill(right - pw, py, pw, ph, MRP.Color.Primary, a)
		Draw.Text(pill, MRP.Font.HudMicro, math.Round(right - pw / 2), math.Round(cy),
			MRP.Fade(St.InkOn(MRP.Color.Primary), a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	elseif chan and T.Muted(LocalPlayer()) then
		local pill = MRP.Upper("Micro coupé")
		local pw = MRP.TextWidth(pill, MRP.Font.HudMicro) + MRP.SH(MRP.Space.SM) * 2
		local ph = MRP.SH(16)
		local py = math.Round(cy - ph / 2)

		St.Pill(right - pw, py, pw, ph, MRP.Color.OverlayBg, a)
		Draw.Text(pill, MRP.Font.HudMicro, math.Round(right - pw / 2), math.Round(cy),
			MRP.Fade(MRP.Color.OverlayText, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		St.Text(MRP.StreamerHide(T.FreqOf(mainId)), MRP.Font.HudStrong, right, cy, MRP.Fade(MRP.Color.OverlayText, a),
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local ly = y + headH

	for _, line in ipairs(lines) do
		if line.kind == "scan" then
			stickerRow(St, x, ly, w, rowH, "Scanner",
				T.LabelOf(scan) .. " " .. MRP.StreamerHide(T.FreqOf(scan)), MRP.Color.OverlayMuted, a)
		elseif line.kind == "virt" then
			stickerRow(St, x, ly, w, rowH, line.v.name or "?", line.v.sub, line.v.col or MRP.Color.Primary, a)
		else
			local ply = line.ply
			local on = T.TransmittingOn(ply)
			local via = (on and on ~= chan) and ("scanner - " .. MRP.StreamerHide(T.FreqOf(on))) or whoSub(ply)

			stickerRow(St, x, ly, w, rowH, whoName(ply), via, MRP.Color.Primary, a)
		end

		ly = ly + rowH
	end
end

 
 
local function anchor(h)
	local vr = MRP_HUD and MRP_HUD.VoiceRect
	local rect = MRP_HUD and MRP_HUD.Rect
	local gutter = MRP.SH(R.Gutter)

	if vr and vr.visible and vr.w > 0 then
		return vr.x, vr.y - gutter - h
	elseif rect and rect.visible and rect.w > 0 then
		return rect.x, rect.y - gutter - h
	end

	return MRP.SH(R.Margin), ScrH() - MRP.SH(R.Margin) - h
end

local function paintCard(me)
	local chan = T.ChannelOf(me)
	local scan = T.ScanOf(me)
	local show = T.Enabled() and me:Alive() and (chan ~= nil or scan ~= nil)

	hud.alpha = MRP.Approach(hud.alpha, show and 1 or 0, show and MRP.Speed.Base or MRP.Speed.Fast)
	if hud.alpha < 0.01 then
		hud.y, hud.top = nil, nil
		return
	end

	local a = hud.alpha
	local tx = me:GetNW2Bool(T.NW_TX, false)

	 
	if tx and not hud.tx then
		local St = stickers()
		if St then St.Mark(TX_KEY) end
	end
	hud.tx = tx

	local w = MRP.SH(R.Width)
	local headH = MRP.SH(R.Head)
	local rowH = MRP.SH(R.Row)
	local padX = MRP.SH(R.PadX)
	local padY = MRP.SH(R.PadY)

	local lines = {}

	if chan and scan then
		lines[#lines + 1] = { kind = "scan" }
	end

	for _, key in ipairs(table.GetKeys(T.Virtual)) do
		if #lines >= R.MaxRows then break end
		lines[#lines + 1] = { kind = "virt", v = T.Virtual[key] }
	end

	for i, ply in ipairs(onAirList) do
		if #lines >= R.MaxRows then break end
		if IsValid(ply) then lines[#lines + 1] = { kind = "air", ply = ply } end
	end

	local h = headH + (#lines > 0 and (#lines * rowH + padY) or 0)

	local x, y = anchor(h)

	 
	hud.y = hud.y and Lerp(math.min(1, FrameTime() * 12), hud.y, y) or y
	y = math.floor(hud.y + MRP.SH(14) * (1 - MRP.Ease.OutCubic(a)))

	 
	hud.top, hud.x = y, x

	local St = stickers()

	if St then return paintCardStickers(St, x, y, w, headH, rowH, a, tx, chan, scan, lines) end

	local r = MRP.SH(MRP.Radius.LG)

	Draw.RoundedBox(x, y, w, h, r, fade(MRP.Color.OverlayGlass, a))
	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), fade(MRP.Color.OverlayBorder, a))

	 
	local iconS = MRP.SH(R.Icon)
	local cx = x + padX
	local cy = y + headH / 2

	local mainId = chan or scan
	local accent = tx and MRP.Color.Primary or MRP.Color.OverlaySoft

	MRP.Icon(deviceIcon(), cx, cy - iconS / 2, iconS, fade(accent, a))
	cx = cx + iconS + MRP.SH(MRP.Space.XS)

	local label = chan and T.LabelOf(chan) or ("Scanner - " .. T.LabelOf(scan))
	Draw.Text(MRP.Upper(label), MRP.Font.HudMicro, cx, cy, fade(MRP.Color.OverlayMuted, a),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local right = x + w - padX

	if tx then
		local pill = MRP.Upper("Émission")
		local pw = MRP.TextWidth(pill, MRP.Font.HudMicro) + MRP.SH(MRP.Space.SM) * 2
		local ph = MRP.SH(16)

		Draw.RoundedBox(right - pw, cy - ph / 2, pw, ph, ph / 2, fade(MRP.Color.Primary, a))
		Draw.Text(pill, MRP.Font.HudMicro, right - pw / 2, cy, fade(MRP.Color.OverlayInk, a),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	elseif chan and T.Muted(me) then
		local pill = MRP.Upper("Micro coupé")
		local pw = MRP.TextWidth(pill, MRP.Font.HudMicro) + MRP.SH(MRP.Space.SM) * 2
		local ph = MRP.SH(16)

		Draw.RoundedBox(right - pw, cy - ph / 2, pw, ph, ph / 2, fade(MRP.Color.OverlayBg, a))
		Draw.Text(pill, MRP.Font.HudMicro, right - pw / 2, cy, fade(MRP.Color.OverlayText, a),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		Draw.Text(MRP.StreamerHide(T.FreqOf(mainId)), MRP.Font.HudStrong, right, cy, fade(MRP.Color.OverlayText, a),
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	 
	local ly = y + headH

	for _, line in ipairs(lines) do
		if line.kind == "scan" then
			rowLine(x + padX, ly, w - padX * 2, rowH, "Scanner",
				T.LabelOf(scan) .. " " .. MRP.StreamerHide(T.FreqOf(scan)), MRP.Color.OverlayMuted, a)
		elseif line.kind == "virt" then
			rowLine(x + padX, ly, w - padX * 2, rowH, line.v.name or "?", line.v.sub, line.v.col or MRP.Color.Primary, a)
		else
			local ply = line.ply
			local on = T.TransmittingOn(ply)
			local via = (on and on ~= chan) and ("scanner - " .. MRP.StreamerHide(T.FreqOf(on))) or whoSub(ply)

			rowLine(x + padX, ly, w - padX * 2, rowH, whoName(ply), via, MRP.Color.Primary, a)
		end

		ly = ly + rowH
	end
end

 
 
local function paintUrgence(me, u, now)
	local ent = u.who
	local pos = (IsValid(ent) and not ent:IsDormant()) and ent:GetPos() or u.pos
	if IsValid(ent) then u.pos = pos end

	local world = pos + Vector(0, 0, 80)
	local scr = world:ToScreen()

	local size = MRP.SH(R.Marker)
	local edge = MRP.SH(R.Edge)
	local sw, sh = ScrW(), ScrH()

	local x, y = scr.x, scr.y
	local inView = scr.visible and x > edge and x < sw - edge and y > edge and y < sh - edge

	if not inView then
		 
		local dir = (world - EyePos()):GetNormalized()
		local ang = EyeAngles()
		local dx = dir:Dot(ang:Right())
		local dy = -dir:Dot(ang:Up())

		if dx == 0 and dy == 0 then dy = 1 end

		local hw, hh = sw / 2 - edge, sh / 2 - edge
		local k = math.min(hw / math.max(math.abs(dx), 1e-4), hh / math.max(math.abs(dy), 1e-4))

		x, y = sw / 2 + dx * k, sh / 2 + dy * k
	end

	 
	local age = now - u.born
	local life = u.dies - now
	local alpha = math.Clamp(life, 0, 1)
	local pulse = age < 3 and (0.6 + 0.4 * math.abs(math.sin(age * 6))) or 1

	local col = MRP.Color.Danger
	local dist = math.floor(me:GetPos():Distance(pos) * 0.01905)
	local ty = y + size / 2 + MRP.SH(MRP.Space.XXS)

	 
	 
	local St = stickers()

	if St then
		local p = St.Push(x, y, 1 + 0.4 * St.Bounce(age, 0.4))

		St.Icon("warning", x, y, size, col, alpha * pulse)

		St.Pop(p)

		if age < 0.5 and MRP.Vif and MRP.Vif.Burst then
			MRP.Vif.Burst(x, y, age / 0.5, size * 0.75, col, 8)
		end

		St.Text(u.name, MRP.Font.HudStrong, x, ty + MRP.SH(2), MRP.Fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		St.Text(dist .. " m", MRP.Font.HudText, x, ty + MRP.SH(18), MRP.Fade(MRP.Color.OverlaySoft, alpha),
			TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		return
	end

	Draw.RoundedBox(x - size / 2, y - size / 2, size, size, size / 2, fade(col, alpha * pulse))
	MRP.Icon("warning", x - size * 0.3, y - size * 0.3, size * 0.6, fade(MRP.Color.OverlayText, alpha))

	Draw.Text(u.name, MRP.Font.HudStrong, x, ty, fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	Draw.Text(dist .. " m", MRP.Font.HudText, x, ty + MRP.SH(16), fade(MRP.Color.OverlayMuted, alpha),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end








local keysHud = { alpha = 0, y = nil }

local function keyLabel(id)
	local code = keyOf(id)
	if code <= 0 then return nil end

	local name = MRP.Keys and MRP.Keys.Name and MRP.Keys.Name(code)
	return name and name ~= "" and MRP.Upper(name) or nil
end

local function paintKeys(me)
	local show = me:Alive() and T.ShowsKeys(me)

	keysHud.alpha = MRP.Approach(keysHud.alpha, show and 1 or 0, show and MRP.Speed.Base or MRP.Speed.Fast)
	if keysHud.alpha < 0.01 then
		keysHud.y = nil
		return
	end

	local a = keysHud.alpha
	local on = T.ChannelOf(me) ~= nil
	local muted = on and T.Muted(me)

	local rows = {
		{ key = keyLabel("talkie_toggle"), on = on,
		  text = on and "Éteindre la radio" or "Allumer la radio" },
		{ key = keyLabel("talkie_mute"), on = muted,
		  text = muted and "Rouvrir mon micro radio" or "Couper mon micro radio" },
	}

	local rowH = MRP.SH(R.Row + 2)
	local h = #rows * rowH
	local gutter = MRP.SH(R.Gutter)

	local x, y
	if hud.top and hud.alpha > 0.01 then
		x, y = hud.x, hud.top - gutter - h
	else
		x, y = anchor(h)
	end

	keysHud.y = keysHud.y and Lerp(math.min(1, FrameTime() * 12), keysHud.y, y) or y
	y = math.floor(keysHud.y)

	local St = stickers()
	local font = MRP.Font.HudText
	local keyFont = MRP.Font.HudStrong
	local inner = MRP.SH(MRP.Space.XS)

	for i, row in ipairs(rows) do
		local cy = y + (i - 0.5) * rowH
		local cx = x
		local key = row.key or "?"
		local text = row.key and row.text or (row.text .. " : à choisir dans Échap › Touches")

		if St then
			cx = cx + St.Key(key, cx, cy, row.on, MRP.Color.Primary, a) + inner
			St.Text(text, font, cx, cy, MRP.Fade(row.on and MRP.Color.OverlayText or MRP.Color.OverlaySoft, a),
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			local kh = MRP.SH(18)
			local kw = MRP.TextWidth(key, keyFont) + MRP.SH(6) * 2
			local fill = row.on and MRP.Color.Primary or MRP.Color.OverlayBg

			Draw.RoundedBox(cx, cy - kh / 2, kw, kh, kh / 2, fade(fill, a))
			Draw.Text(key, keyFont, cx + kw / 2, cy, fade(row.on and MRP.Color.OverlayInk or MRP.Color.OverlayText, a),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cx = cx + kw + inner
			Draw.Text(text, font, cx, cy, fade(row.on and MRP.Color.OverlayText or MRP.Color.OverlayMuted, a),
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end

local function paintAll(me)
	paintCard(me)
	paintKeys(me)

	local now = CurTime()

	for i = #T.Urgences, 1, -1 do
		if T.Urgences[i].dies < now then table.remove(T.Urgences, i) end
	end

	for _, u in ipairs(T.Urgences) do paintUrgence(me, u, now) end
end

hook.Add("HUDPaint", "MRP_Talkie.Paint", function()
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	 
	local screen = MRP.Draw.Screen

	if screen then screen(paintAll, me) else paintAll(me) end
end)

 
 
 

local hinted = false

timer.Create("MRP_Talkie.Hint", 2, 0, function()
	if hinted then return end

	local me = LocalPlayer()
	if not IsValid(me) or not T.Enabled() or not T.HasAny(me) then return end

	hinted = true
	 
	if not T.PushToTalk() or keyOf("talkie_ptt") > 0 then return end

	MRP.Notify({
		title = "Radio",
		text = "Choisissez votre touche pour parler à la radio : {touche:gm_showspare2} › Actions rapides › Touches, section Radio.",
		kind = "info", icon = "mic", life = 10,
	})
end)

