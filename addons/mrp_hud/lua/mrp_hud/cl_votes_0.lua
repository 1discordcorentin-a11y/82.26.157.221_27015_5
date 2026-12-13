-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_votes.lua































local Draw = MRP.Draw
local fade = MRP.Fade

local V = MRP_HUD.Votes or {}
MRP_HUD.Votes = V

 
 
V.Cards = V.Cards or {}

local function cfg() return MRP_HUD.Config.Votes or {} end

 
 
 

local M = {
	Width   = 330,
	Pad     = MRP.Space.MD,
	Tile    = 28,
	Glyph   = 14,
	Gap     = MRP.Space.SM,    
	Stack   = MRP.Space.SM,    
	Bar     = 4,
	Button  = 34,
	KeyPad  = MRP.Space.XS,
	Slide   = 24,              
}

 
 
 
 
 
 
 

 
local function patternOf(template)
	local escaped = template:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")

	return "^" .. escaped:gsub("%%%%s", "(.-)") .. "$"
end

local KINDS

local function kinds()
	if KINDS then return KINDS end
	if not DarkRP or not DarkRP.getPhrase then return {} end

	local function phrase(name, ...)
		local ok, text = pcall(DarkRP.getPhrase, name, ...)

		return ok and isstring(text) and text or nil
	end

	KINDS = {}

	local function add(template, def)
		if template then
			def.pattern = patternOf(template)
			KINDS[#KINDS + 1] = def
		end
	end

	add(phrase("wants_to_be", "%s", "%s"), {
		title = "Candidature", icon = "briefcase",
		text = function(name, job) return ("%s veut devenir %s."):format(name, job) end,
	})

	local demote = phrase("demote_vote_text", "%s")
	add(demote and ("%s:\n" .. demote), {
		title = "Rétrogradation", icon = "warning",
		text = function(name, reason) return ("Rétrograder %s ? Motif : %s"):format(name, reason) end,
	})

	local gun = phrase("gunlicense_remove_vote_text2", "%s")
	add(gun and ("%s:\n" .. gun), {
		title = "Permis d'arme", icon = "license",
		text = function(name, reason) return ("Retirer le permis de %s ? Motif : %s"):format(name, reason) end,
	})

	return KINDS
end

 
local function describe(kind, question)
	if DarkRP and DarkRP.deLocalise then question = DarkRP.deLocalise(question) end

	for _, def in ipairs(kinds()) do
		local a, b = question:match(def.pattern)

		if a then
			return def.title, def.icon, def.text(string.Trim(a), string.Trim(b or ""))
		end
	end

	 
	local text = string.Trim((question:gsub("%s*\n%s*", " ")))

	if kind == "vote" then return "Vote", "users", text end

	return "Question", "message", text
end

 
 
 

if MRP.Keys then
	MRP.Keys.Register({
		id = "vote_yes", group = "Votes", order = 10,
		label = "Voter pour",
		help = "Répond « Oui » au plus ancien vote affiché",
		convar = "mrp_hud_vote_yes",
	})

	MRP.Keys.Register({
		id = "vote_no", group = "Votes", order = 20,
		label = "Voter contre",
		help = "Répond « Non » au plus ancien vote affiché",
		convar = "mrp_hud_vote_no",
	})
end

local function keyOf(id)
	return MRP.Keys and MRP.Keys.Get(id) or 0
end

local function keyName(id)
	local code = keyOf(id)

	return code > 0 and MRP.Keys.Name(code) or nil
end

 
local function cursorKey()
	return MRP.Keys.Bind("gm_showspare1")
end

 
 
 

local function answer(card, yes)
	if card.choice ~= nil or card.closing then return end

	card.choice = yes

	if card.kind == "vote" then
		RunConsoleCommand("vote", tostring(card.id), yes and "yea" or "nay")
	else
		RunConsoleCommand("ans", card.id, yes and "1" or "0")
	end

	MRP.Play(yes and "Select" or "Click", true)

	 
	card.closeAt = RealTime() + (cfg().Linger or 0.8)
end

local function close(card)
	card.closing = true
end

local function find(kind, id)
	for _, card in ipairs(V.Cards) do
		if card.kind == kind and card.id == id then return card end
	end
end

 
 
 

local S = MRP.S

local function textX() return S(M.Pad) + S(M.Tile) + S(M.Gap) end

 
local function layout(card)
	local w = S(M.Width)

	card.lines = MRP.WrapText(card.text, MRP.Font.WorldBody, w - textX() - S(M.Pad))

	local head = math.max(S(M.Tile),
		MRP.LineHeight("PlateTitle", 1.25) + #card.lines * MRP.LineHeight("WorldBody", 1.3))

	card.headH = head

	local h = S(M.Pad) + head + S(M.Gap) + S(M.Bar) + S(M.Gap) + S(M.Button) + S(M.Pad)

	if card.hint then h = h + MRP.LineHeight("WorldBody", 1.3) end

	card.w, card.h = w, h
	card.scrW, card.scrH = ScrW(), ScrH()
end

 
local function buttons(card)
	local pad = S(M.Pad)
	local by = pad + card.headH + S(M.Gap) + S(M.Bar) + S(M.Gap)
	local bw = (card.w - pad * 2 - S(M.Gap)) / 2
	local bh = S(M.Button)

	return pad, by, bw, bh, pad + bw + S(M.Gap)
end

 
 
 

local function drawButton(x, y, w, h, label, key, primary, hovered, alpha)
	local r = S(MRP.Radius.MD)
	local ink

	if primary then
		surface.SetAlphaMultiplier(alpha)
		Draw.GradientRounded(x, y, w, h, r, hovered and MRP.Grad.ActionHover or MRP.Grad.Brand)
		surface.SetAlphaMultiplier(1)

		 
		ink = fade(MRP.Color.OverlayInk, alpha)
	else
		Draw.RoundedBox(x, y, w, h, r, fade(MRP.Color.OverlayRaise, alpha))

		if hovered then
			Draw.Outline(x, y, w, h, r, S(MRP.Stroke.Hair), fade(MRP.Color.OverlayTrack, alpha))
		end

		ink = fade(MRP.Color.OverlayText, alpha)
	end

	if not key then
		Draw.Text(label, MRP.Font.WorldBodyStrong, x + w / 2, y + h / 2, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	 
	local lw = MRP.TextWidth(label, MRP.Font.WorldBodyStrong)
	local kw = math.max(S(20), MRP.TextWidth(key, MRP.Font.WorldMicro) + S(M.KeyPad) * 2)
	local kh = S(20)
	local gap = S(MRP.Space.SM)
	local sx = x + (w - lw - gap - kw) / 2

	Draw.Text(label, MRP.Font.WorldBodyStrong, sx, y + h / 2, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local kx, ky = sx + lw + gap, y + (h - kh) / 2

	Draw.Outline(kx, ky, kw, kh, S(MRP.Radius.SM), S(MRP.Stroke.Hair), ink)
	Draw.Text(key, MRP.Font.WorldMicro, kx + kw / 2, ky + kh / 2, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function paintCard(pnl, card, alpha)
	local w, h = card.w, card.h
	local r = S(MRP.Radius.LG)
	local pad = S(M.Pad)

	Draw.RoundedBox(0, 0, w, h, r, fade(MRP.Color.OverlayBg, alpha))
	Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair), fade(MRP.Color.OverlayBorder, alpha))

	 
	local tile = S(M.Tile)

	Draw.RoundedBox(pad, pad, tile, tile, S(MRP.Radius.MD), fade(MRP.Color.OverlayRaise, alpha))
	MRP.Icon(card.icon, pad + (tile - S(M.Glyph)) / 2, pad + (tile - S(M.Glyph)) / 2, S(M.Glyph),
		fade(MRP.Brand.Peach, alpha))

	local tx = textX()
	local ty = pad

	Draw.Text(card.title, MRP.Font.PlateTitle, tx, ty, fade(MRP.Color.OverlayText, alpha))

	local left = math.max(0, card.deadline - CurTime())

	Draw.Text(MRP.Clock(math.ceil(left)), MRP.Font.WorldBodyStrong, w - pad, ty + MRP.LineHeight("PlateTitle", 1.25) / 2,
		fade(left < 5 and MRP.Color.Danger or MRP.Brand.Peach, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	ty = ty + MRP.LineHeight("PlateTitle", 1.25)

	for _, line in ipairs(card.lines) do
		Draw.Text(line, MRP.Font.WorldBody, tx, ty, fade(MRP.Color.OverlaySoft, alpha))
		ty = ty + MRP.LineHeight("WorldBody", 1.3)
	end

	 
	local barY = pad + card.headH + S(M.Gap)
	local barW = w - pad * 2
	local barH = S(M.Bar)
	local frac = math.Clamp(left / card.duration, 0, 1)

	Draw.RoundedBox(pad, barY, barW, barH, barH / 2, fade(MRP.Color.OverlayTrack, alpha))

	if frac > 0 then
		Draw.RoundedBox(pad, barY, math.max(barW * frac, barH), barH, barH / 2, fade(MRP.Color.OverlayText, alpha))
	end

	 
	local yx, by, bw, bh, nx = buttons(card)

	if card.choice ~= nil then
		 
		local label = card.choice and "Vous avez voté pour" or "Vous avez voté contre"

		if card.kind ~= "vote" then label = card.choice and "Vous avez accepté" or "Vous avez refusé" end

		Draw.RoundedBox(yx, by, w - pad * 2, bh, S(MRP.Radius.MD), fade(MRP.Color.OverlayRaise, alpha))
		MRP.Icon(card.choice and "check" or "close", yx + S(MRP.Space.SM), by + (bh - S(M.Glyph)) / 2, S(M.Glyph),
			fade(card.choice and MRP.Color.Success or MRP.Color.Danger, alpha))
		Draw.Text(label, MRP.Font.WorldBodyStrong, yx + S(MRP.Space.SM) * 2 + S(M.Glyph), by + bh / 2,
			fade(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		local mx, my = pnl:CursorPos()
		local over = vgui.CursorVisible() and pnl:IsHovered()
		local hoverYes = over and mx >= yx and mx <= yx + bw and my >= by and my <= by + bh
		local hoverNo = over and mx >= nx and mx <= nx + bw and my >= by and my <= by + bh

		drawButton(yx, by, bw, bh, "Oui", keyName("vote_yes"), true, hoverYes, alpha)
		drawButton(nx, by, bw, bh, "Non", keyName("vote_no"), false, hoverNo, alpha)
	end

	 
	if card.hint then
		Draw.Text(("%s : curseur pour voter"):format(cursorKey()), MRP.Font.WorldBody, w / 2, by + bh + pad / 2,
			fade(MRP.Color.OverlayMuted, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

 
 
 
 
 
 
 

local function createPanel(card)
	local pnl = vgui.Create("EditablePanel")

	pnl:SetMouseInputEnabled(true)
	pnl:SetKeyboardInputEnabled(false)
	pnl:SetPaintedManually(false)
	pnl:SetDrawOnTop(false)

	function pnl:Paint()
		if MRP.Overlay and MRP.Overlay.Active() then return true end

		local alpha = MRP.Ease.OutCubic(card.anim)

		paintCard(self, card, alpha)

		return true
	end

	function pnl:OnMousePressed(code)
		if code ~= MOUSE_LEFT or card.choice ~= nil then return end

		local mx, my = self:CursorPos()
		local yx, by, bw, bh, nx = buttons(card)

		if my < by or my > by + bh then return end

		if mx >= yx and mx <= yx + bw then
			answer(card, true)
		elseif mx >= nx and mx <= nx + bw then
			answer(card, false)
		end
	end

	pnl:SetCursor("hand")

	return pnl
end

 
 
 

local function open(kind, id, question, duration)
	if not IsValid(LocalPlayer()) then return end

	 
	local old = find(kind, id)
	if old then close(old) end

	local title, icon, text = describe(kind, question)

	if duration <= 0 then duration = 100 end

	local card = {
		kind = kind, id = id,
		title = title, icon = icon, text = text,
		duration = duration,
		deadline = CurTime() + duration,
		anim = 0, y = nil,
	}

	card.hint = keyOf("vote_yes") <= 0 and keyOf("vote_no") <= 0

	layout(card)
	card.panel = createPanel(card)
	card.panel:SetSize(card.w, card.h)

	V.Cards[#V.Cards + 1] = card

	 
	 
	LocalPlayer():EmitSound("Town.d1_town_02_elevbell1", 100, 100)
end

 
 
 

local edges = {}

local function pressed(id, free)
	local code = keyOf(id)
	local down = free and code > 0 and input.IsButtonDown(code)
	local was = edges[id]

	edges[id] = down

	return down and not was
end

local function inputFree(me)
	if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return false end
	if IsValid(vgui.GetKeyboardFocus()) then return false end
	if me:IsTyping() then return false end

	return true
end

hook.Add("Think", "MRP_HUD.Votes", function()
	local cards = V.Cards
	local me = LocalPlayer()

	if not IsValid(me) then return end

	 
	local free = inputFree(me)
	local yes, no = pressed("vote_yes", free), pressed("vote_no", free)

	if yes or no then
		for _, card in ipairs(cards) do
			if card.choice == nil and not card.closing then
				answer(card, yes)
				break
			end
		end
	end

	if #cards == 0 then return end

	local now, real = CurTime(), RealTime()
	local c = cfg()
	local x0 = S(c.MarginX or 28)
	local y = math.floor(ScrH() * (c.Top or 0.26))
	local hidden = MRP.Overlay and MRP.Overlay.Active()

	for i = #cards, 1, -1 do
		local card = cards[i]

		if card.deadline <= now or (card.closeAt and card.closeAt <= real) then
			card.closing = true
		end

		card.anim = MRP.Approach(card.anim, card.closing and 0 or 1, MRP.Speed.Base)

		if card.closing and card.anim <= 0.01 then
			if IsValid(card.panel) then card.panel:Remove() end
			table.remove(cards, i)
		elseif not IsValid(card.panel) then
			table.remove(cards, i)
		end
	end

	for _, card in ipairs(cards) do
		if card.scrW ~= ScrW() or card.scrH ~= ScrH() then
			layout(card)
			card.panel:SetSize(card.w, card.h)
		end

		 
		card.y = card.y and Lerp(math.min(1, FrameTime() * MRP.Speed.Base), card.y, y) or y

		local slide = S(M.Slide) * (1 - MRP.Ease.OutCubic(card.anim))

		card.panel:SetPos(x0 - slide, math.floor(card.y))
		card.panel:SetMouseInputEnabled(not hidden and card.choice == nil)

		y = y + card.h * MRP.Ease.OutCubic(card.anim) + S(M.Stack)
	end
end)

hook.Add("MRP.ScreenChanged", "MRP_HUD.Votes", function()
	for _, card in ipairs(V.Cards) do card.scrW = nil end
end)

 
 
 
 
 
 
 
 

local function install()
	if not cfg().Enabled then return end

	usermessage.Hook("DoVote", function(msg)
		local question = msg:ReadString()
		local id = msg:ReadShort()
		local timeleft = msg:ReadFloat()

		open("vote", id, question, timeleft)
	end)

	usermessage.Hook("KillVoteVGUI", function(msg)
		local card = find("vote", msg:ReadShort())
		if card then close(card) end
	end)

	usermessage.Hook("DoQuestion", function(msg)
		local question = msg:ReadString()
		local id = msg:ReadString()
		local timeleft = msg:ReadFloat()

		open("question", id, question, timeleft)
	end)

	usermessage.Hook("KillQuestionVGUI", function(msg)
		local card = find("question", msg:ReadString())
		if card then close(card) end
	end)

	 
	concommand.Add("rp_vote", function(_, _, args)
		if not args[1] then return end

		local a = string.lower(args[1])
		local yes = a == "1" or a == "yes" or a == "true" or a == "oui"

		for _, card in ipairs(V.Cards) do
			if card.choice == nil and not card.closing then
				answer(card, yes)
				return
			end
		end
	end)
end

hook.Add("Initialize", "MRP_HUD.Votes", function() install() end)

if GAMEMODE then install() end

 
 
concommand.Add("mrp_hud_vote_test", function()
	local name = IsValid(LocalPlayer()) and LocalPlayer():Nick() or "Joueur"
	local phrase = DarkRP and DarkRP.getPhrase and DarkRP.getPhrase("wants_to_be", name, "Policier")
		or (name .. "\nwants to be\nPolicier")

	open("vote", -1, phrase, 20)
end)

