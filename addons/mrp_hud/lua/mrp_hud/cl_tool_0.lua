-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_tool.lua



















 
MRP_HUD.Mark = MRP_HUD.Mark or function() end
MRP_HUD.Since = MRP_HUD.Since or function() return 99 end
MRP_HUD.PushAt = MRP_HUD.PushAt or function() return false end
MRP_HUD.PopAt = MRP_HUD.PopAt or function() end
MRP_HUD.Bounce = MRP_HUD.Bounce or function() return 0 end

local Draw = MRP.Draw

local fade = MRP.Fade

 
 
 

local M = {
	Tile    = 40,
	Icon    = 18,
	PadX    = MRP.Space.MD,
	PadR    = MRP.Space.MD,
	PadY    = MRP.Space.SM,

	LineGap = MRP.Space.XXS,   
	TitleGap = MRP.Space.XS,   
	KeyPadX = MRP.Space.XS,    
	KeyGap  = MRP.Space.SM,    

	KeyH    = 20,              
	KeyGapY = 6,               

	MaxBody = 420,             
}

 
local KEYS = {
	{ "left",   "CLIC G" },
	{ "right",  "CLIC D" },
	{ "reload", "+reload" },
	{ "use",    "+use" },
}

 
local ICON_KEYS = {
	["gui/lmb.png"] = "CLIC G",
	["gui/rmb.png"] = "CLIC D",
	["gui/r.png"]   = "+reload",
	["gui/e.png"]   = "+use",
}

 
local function keyLabel(k)
	if k and k:sub(1, 1) == "+" then return MRP.Upper(MRP.Keys.Bind(k)) end

	return k
end

local state = { intro = 0, last = nil }

 
 
 

local function phrase(key)
	key = tostring(key or "")
	if key:sub(1, 1) == "#" then key = key:sub(2) end

	return language.GetPhrase(key)
end

local function keyOf(v)
	local key = v.icon and ICON_KEYS[v.icon]

	if not key then
		for _, k in ipairs(KEYS) do
			if string.StartsWith(v.name, k[1]) then key = k[2] break end
		end
	end

	 
	if v.name ~= "use" and not string.StartsWith(v.name, "use")
		and string.EndsWith(v.name, "use") and key then
		key = keyLabel("+use") .. " + " .. keyLabel(key)
	end

	return keyLabel(key)
end

 
local function readTool(wep, tool, mode)
	local lines = {}

	if not tool.Information then
		local help = tool.GetHelpText and tool:GetHelpText()
		if help and help ~= "" then lines[1] = { text = phrase(help) } end
	else
		local stage = wep.GetStage and wep:GetStage()
		local op = tool.GetOperation and tool:GetOperation()

		for _, v in pairs(tool.Information) do
			if isstring(v) then v = { name = v } end

			local name = v.name

			if name and not (v.stage and v.stage ~= stage) and not (v.op and v.op ~= op) then
				local text = name == "info" and tool:GetHelpText()
					or ("tool." .. mode .. "." .. name)

				lines[#lines + 1] = { key = keyOf(v), text = phrase(text) }
			end
		end
	end

	return phrase("tool." .. mode .. ".name"), lines
end

 
 
 

local function keyWidth(key, St)
	 
	if St then return MRP.TextWidth(key, MRP.Font.HudStrong) + MRP.SH(6) * 2 end

	return MRP.TextWidth(key, MRP.Font.HudMicro) + MRP.SH(M.KeyPadX) * 2
end





local pressAt = { ["CLIC G"] = 0, ["CLIC D"] = 0 }
local wasDown = {}
local isDown = {}

local function pollPresses()
	local now = RealTime()

	isDown["CLIC G"] = input.IsMouseDown(MOUSE_LEFT)
	isDown["CLIC D"] = input.IsMouseDown(MOUSE_RIGHT)
	local lp = LocalPlayer()
	isDown[keyLabel("+reload")] = IsValid(lp) and lp:KeyDown(IN_RELOAD)
	isDown[keyLabel("+use")] = IsValid(lp) and lp:KeyDown(IN_USE)

	for k, d in pairs(isDown) do
		if d and not wasDown[k] then pressAt[k] = now end
		wasDown[k] = d
	end
end

 
local function pressAge(label)
	local best = 99

	 
	for k in string.gmatch(label .. " + ", "(.-) %+ ") do
		local t = pressAt[k]
		if t and t > 0 then best = math.min(best, RealTime() - t) end
	end

	return best
end







local function paintToolStickers(St, title, lines, x, y, w, h, tile, padX, innerH, titleH, lineH,
	lineGap, textX, bodyW, alpha)
	local C = MRP.Color
	local iconD = MRP.SH(34)
	local icx, icy = x + tile / 2, y + h / 2

	local swAge = MRP_HUD.Since("tool.switch")
	local spin = swAge < 0.45 and 360 * MRP.Ease.OutCubic(swAge / 0.45) or 0
	local iconPush = MRP_HUD.PushAt(icx, icy, 1 + 0.2 * MRP_HUD.Bounce(swAge, 0.45), spin)

	St.Icon("tool", icx, icy, iconD, MRP.Brand.Peach, alpha)

	MRP_HUD.PopAt(iconPush)

	local tx = x + tile + padX
	local ty = y + (h - innerH) / 2

	St.Text(MRP.Truncate(title, MRP.Font.HudTitle, bodyW), MRP.Font.HudTitle,
		tx, ty, fade(C.OverlaySoft, alpha))

	ty = ty + titleH + MRP.SH(M.TitleGap)

	for _, l in ipairs(lines) do
		local cy = ty + lineH / 2

		if l.key then
			local kw = keyWidth(l.key, St)
			local press = pressAge(l.key)
			local keyPush = MRP_HUD.PushAt(tx + kw / 2, cy, 1 + 0.25 * MRP_HUD.Bounce(press, 0.3))

			St.Key(l.key, tx, cy, press < 0.3, MRP.Brand.Coral, alpha)

			MRP_HUD.PopAt(keyPush)
		end

		St.Text(MRP.Truncate(l.text, MRP.Font.HudText, bodyW - textX), MRP.Font.HudText,
			tx + textX, cy, fade(C.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		ty = ty + lineH + lineGap
	end
end

local function paintTool(title, lines, alpha)
	local St = MRP.Sticker
	if not (St and St.Icon and St.Key and St.Text) then St = nil end

	local tile = MRP.SH(M.Tile)
	local padX = MRP.SH(M.PadX)
	local padR = St and 0 or MRP.SH(M.PadR)
	local padY = MRP.SH(M.PadY)
	local lineGap = St and math.max(MRP.SH(M.LineGap), MRP.SH(5)) or MRP.SH(M.LineGap)
	local keyGap = MRP.SH(M.KeyGap)

	 
	local keyCol = 0
	for _, l in ipairs(lines) do
		if l.key then keyCol = math.max(keyCol, keyWidth(l.key, St)) end
	end
	local textX = keyCol > 0 and (keyCol + keyGap) or 0

	local bodyW = MRP.TextWidth(title, MRP.Font.HudTitle)
	for _, l in ipairs(lines) do
		bodyW = math.max(bodyW, textX + MRP.TextWidth(l.text, MRP.Font.HudText))
	end
	bodyW = math.min(bodyW, MRP.SH(M.MaxBody))

	local titleH = select(2, MRP.TextSize(title, MRP.Font.HudTitle))
	local lineH = select(2, MRP.TextSize("Ag", MRP.Font.HudText))

	 
	 
	 
	if St then
		lineH = math.max(lineH, MRP.SH(M.KeyH))
		lineGap = math.max(lineGap, MRP.SH(M.KeyGapY))
	end

	local innerH = titleH
	if #lines > 0 then
		innerH = innerH + MRP.SH(M.TitleGap) + #lines * lineH + (#lines - 1) * lineGap
	end

	local w = tile + padX + bodyW + padR
	local h = math.max(tile, innerH + padY * 2)

	w = MRP.Motion(state, "w", w, MRP.Speed.Fast)
	h = MRP.Motion(state, "h", h, MRP.Speed.Fast)

	local CFG = MRP_HUD.Config
	local x = ScrW() - MRP.SH(CFG.Ammo.MarginX) - w
	local y = ScrH() - MRP.SH(CFG.Ammo.MarginY) - h

	y = y + MRP.SH(24) * (1 - MRP.Ease.OutCubic(alpha))

	if St then
		paintToolStickers(St, title, lines, x, y, w, h, tile, padX, innerH, titleH, lineH,
			lineGap, textX, bodyW, alpha)
		return
	end

	local r = MRP.SH(MRP.Radius.LG)
	local C = MRP.Color

	Draw.RoundedBox(x, y, w, h, r, fade(C.OverlayGlass, alpha))
	Draw.RoundedBoxEx(x, y, tile, h, r, 0, 0, r, fade(C.OverlayRaise, alpha))

	 
	local iconS = MRP.SH(M.Icon)
	local swAge = MRP_HUD.Since("tool.switch")
	local spin = swAge < 0.45 and 360 * MRP.Ease.OutCubic(swAge / 0.45) or 0
	local iconPush = MRP_HUD.PushAt(x + tile / 2, y + h / 2, 1 + 0.2 * MRP_HUD.Bounce(swAge, 0.45), spin)

	MRP.Icon("tool", x + (tile - iconS) / 2, y + (h - iconS) / 2, iconS,
		fade(C.OverlayText, alpha))

	MRP_HUD.PopAt(iconPush)

	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), fade(C.OverlayBorder, alpha))

	local tx = x + tile + padX
	local ty = y + (h - innerH) / 2

	Draw.Text(MRP.Truncate(title, MRP.Font.HudTitle, bodyW), MRP.Font.HudTitle,
		tx, ty, fade(C.OverlayMuted, alpha))

	ty = ty + titleH + MRP.SH(M.TitleGap)

	local kr = MRP.SH(MRP.Radius.XS)

	for _, l in ipairs(lines) do
		if l.key then
			local kw = keyWidth(l.key)

			 
			local press = MRP.Vif and pressAge(l.key) or 99
			local b = MRP_HUD.Bounce(press, 0.3)
			local keyPush = MRP_HUD.PushAt(tx + kw / 2, ty + lineH / 2, 1 + 0.25 * b)
			local lit = press < 0.3

			Draw.RoundedBox(tx, ty, kw, lineH, kr, lit
				and MRP.Mix(fade(C.OverlayRaise, alpha), fade(MRP.Brand.Coral, alpha), 1 - press / 0.3)
				or fade(C.OverlayRaise, alpha))
			Draw.Text(l.key, MRP.Font.HudMicro, tx + kw / 2, ty + lineH / 2,
				fade(lit and C.OverlayInk or C.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			MRP_HUD.PopAt(keyPush)
		end

		Draw.Text(MRP.Truncate(l.text, MRP.Font.HudText, bodyW - textX), MRP.Font.HudText,
			tx + textX, ty + lineH / 2, fade(C.OverlayText, alpha),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		ty = ty + lineH + lineGap
	end
end

 
 
 






local function toolOnlyDrawHUD(self)
	local tool = self:GetToolObject()
	if not tool then return end

	local ply = LocalPlayer()
	if IsValid(ply:GetVehicle()) and not ply:GetAllowWeaponsInVehicle() then return end

	tool:DrawHUD()
end

hook.Add("HUDPaint", "MRP_HUD.Tool", function()
	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()
	local isTool = IsValid(wep) and wep:GetClass() == "gmod_tool"

	local enabled = MRP_HUD.Opt("show_tool", true)

	if isTool then
		local want = enabled and toolOnlyDrawHUD or nil
		if rawget(wep:GetTable(), "DrawHUD") ~= want then wep.DrawHUD = want end
	end

	local show = enabled and isTool and MRP_HUD.Source.ShouldDraw(ply)
		and not (IsValid(ply:GetVehicle()) and not ply:GetAllowWeaponsInVehicle())
		and not (MRP.Overlay and MRP.Overlay.Active())

	local tool = show and wep.GetToolObject and wep:GetToolObject()

	if tool then
		local mode = wep.GetMode and wep:GetMode() or GetConVarString("gmod_toolmode")
		local title, lines = readTool(wep, tool, mode)

		local upper = MRP.Upper(title)

		if state.last and state.last.title ~= upper then MRP_HUD.Mark("tool.switch") end

		state.last = { title = upper, lines = lines }
		state.intro = MRP.Approach(state.intro, 1, MRP.Speed.Base)
	else
		state.intro = MRP.Approach(state.intro, 0, MRP.Speed.Fast)
	end

	if state.intro < 0.01 or not state.last then return end

	if MRP.Vif and not vgui.CursorVisible() then pollPresses() end

	 
	local screen = MRP.Draw.Screen

	if screen then
		screen(paintTool, state.last.title, state.last.lines, state.intro)
	else
		paintTool(state.last.title, state.last.lines, state.intro)
	end
end)

