-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/cl_screen.lua

























MRP_Bank.UI = MRP_Bank.UI or {}

local UI = MRP_Bank.UI
local Draw = MRP.Draw

UI.Fields = UI.Fields or {}
UI.Anim = UI.Anim or {}

local K = 1                  
local surfaceActive = false  
local cx, cy = -1, -1        

 
 
 

 
 
local function homography(src, dst) return MRP.Screen.Homography(src, dst) end

local function apply(h, x, y)
	local w = h[7] * x + h[8] * y + h[9]
	if math.abs(w) < 1e-9 then return -1, -1 end

	return (h[1] * x + h[2] * y + h[3]) / w, (h[4] * x + h[5] * y + h[6]) / w
end

 
 
 
function UI.CursorOn(origin, right, down, widthUnits, canvasW, canvasH)
	local scale = widthUnits / canvasW
	local corners = {
		origin,
		origin + right * (canvasW * scale),
		origin + right * (canvasW * scale) + down * (canvasH * scale),
		origin + down * (canvasH * scale),
	}

	local src = {}

	for i, p in ipairs(corners) do
		local s = p:ToScreen()
		if not s.visible then return nil end
		src[i] = { s.x, s.y }
	end

	local h = homography(src, { { 0, 0 }, { canvasW, 0 }, { canvasW, canvasH }, { 0, canvasH } })
	if not h then return nil end

	local mx, my = input.GetCursorPos()

	return apply(h, mx, my)
end

 
 
 

UI.Click = false          
UI.Hot = nil              

 
 
function UI.Begin(cursorX, cursorY)
	K = MRP.S(1)
	surfaceActive = cursorX ~= nil
	cx, cy = cursorX or -1, cursorY or -1
end

 
function UI.Scale(width, canvasW)
	return width / canvasW / MRP.S(1)
end

function UI.K() return K end

function UI.Cursor() return cx, cy, surfaceActive end

 
 
 

function UI.Rect(x, y, w, h, r, col)
	Draw.RoundedBox(x * K, y * K, w * K, h * K, (r or 0) * K, col)
end

function UI.RectEx(x, y, w, h, tl, tr, br, bl, col)
	Draw.RoundedBoxEx(x * K, y * K, w * K, h * K, tl * K, tr * K, br * K, bl * K, col)
end

function UI.Grad(x, y, w, h, r, grad, angle)
	Draw.GradientRounded(x * K, y * K, w * K, h * K, (r or 0) * K, grad, angle)
end

function UI.Outline(x, y, w, h, r, t, col)
	Draw.Outline(x * K, y * K, w * K, h * K, (r or 0) * K, math.max(1, t * K), col)
end

function UI.GradOutline(x, y, w, h, r, t, grad, angle)
	Draw.GradientOutline(x * K, y * K, w * K, h * K, (r or 0) * K, math.max(1, t * K), grad, angle)
end

function UI.Circle(x, y, radius, col)
	Draw.Circle(x * K, y * K, radius * K, col)
end

function UI.Arc(x, y, radius, t, a1, a2, col)
	Draw.Arc(x * K, y * K, radius * K, t * K, a1, a2, col)
end

function UI.Text(text, font, x, y, col, ax, ay)
	Draw.Text(text, font, x * K, y * K, col, ax, ay)
end

function UI.TextGrad(text, font, x, y, grad, ax, ay)
	Draw.TextGradient(text, font, x * K, y * K, grad, ax, ay)
end

function UI.TextW(text, font)
	return MRP.TextWidth(text, font) / K
end

function UI.Fit(text, font, maxW)
	return MRP.Truncate(text, font, maxW * K)
end

function UI.Icon(name, x, y, size, col)
	return MRP.Icon(name, x * K, y * K, size * K, col)
end

function UI.Clip(x, y, w, h, r, fn)
	Draw.Clip(x * K, y * K, w * K, h * K, (r or 0) * K, fn)
end

 
 
 

function UI.Hover(x, y, w, h)
	return surfaceActive and cx >= x and cx <= x + w and cy >= y and cy <= y + h
end

 
function UI.Pressed(x, y, w, h)
	if UI.Click and UI.Hover(x, y, w, h) then
		UI.Click = false
		return true
	end

	return false
end

 
function UI.Anim_(key, target, speed)
	local v = UI.Anim[key] or target
	v = MRP.Approach(v, target, speed or MRP.Speed.Fast)
	UI.Anim[key] = v
	return v
end







local ROLE = {
	Bg = "Base", Raise = "Surface", Track = "ControlBgHover", Border = "Border",
	Text = "Text", Soft = "TextSoft", Muted = "TextMuted",
}

function UI.Col(role)
	return MRP.Color[ROLE[role] or role] or MRP.Color.Text
end

local Ov = UI.Col

 
 
 
 
function UI.Button(id, x, y, w, h, label, opts)
	opts = opts or {}

	local variant = opts.variant or "ghost"
	local disabled = opts.disabled == true
	local hover = not disabled and UI.Hover(x, y, w, h)
	local t = UI.Anim_(id, hover and 1 or 0)
	local r = opts.radius or MRP.Radius.MD

	local ink = disabled and Ov("Muted") or Ov("Text")

	if disabled and (variant == "primary" or variant == "success" or variant == "danger") then
		UI.Rect(x, y, w, h, r, Ov("Track"))
	elseif variant == "primary" then
		 
		UI.Grad(x, y, w, h, r, hover and MRP.Grad.ActionHover or MRP.Grad.Action)
		ink = MRP.Color.TextOnBrand
	elseif variant == "success" or variant == "danger" then
		 
		 
		local col = variant == "success" and MRP.Color.Success or MRP.Color.Danger
		local soft = variant == "success" and MRP.Color.SuccessSoft or MRP.Color.DangerSoft

		UI.Rect(x, y, w, h, r, Ov("Raise"))
		UI.Rect(x, y, w, h, r, MRP.Alpha(soft, soft.a * (1 + t * 0.8)))
		ink = col
	elseif opts.selected then
		 
		 
		UI.Rect(x, y, w, h, r, MRP.Color.SurfaceHover)
		UI.Outline(x, y, w, h, r, MRP.Stroke.Thin, Ov("Text"))
	else
		UI.Rect(x, y, w, h, r, MRP.Mix(Ov("Raise"), Ov("Track"), t))
		UI.Outline(x, y, w, h, r, 1, MRP.Mix(Ov("Border"), MRP.Color.BorderStrong, t))
	end

	local font = opts.font or MRP.Font.BodyStrong

	if variant == "tile" then
		 
		local pad, dot = 16, 44

		if opts.icon then
			UI.Rect(x + pad, y + h / 2 - dot / 2, dot, dot, MRP.Radius.MD, MRP.Alpha(MRP.Color.Accent, 40 + 30 * t))
			UI.Icon(opts.icon, x + pad + 11, y + h / 2 - 11, 22, disabled and Ov("Muted") or MRP.Color.Accent)
		end

		local tx = x + pad + (opts.icon and dot + 14 or 0)
		local tw = w - (tx - x) - pad

		UI.Text(UI.Fit(label, MRP.Font.Title, tw), MRP.Font.Title, tx, y + h / 2 - (opts.sub and 12 or 0), ink,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if opts.sub then
			UI.Text(UI.Fit(opts.sub, MRP.Font.Small, tw), MRP.Font.Small, tx, y + h / 2 + 14, Ov("Soft"),
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	else
		local tx = x + w / 2

		if opts.icon then
			local tw = UI.TextW(label, font) + 28
			local ix = x + (w - tw) / 2

			UI.Icon(opts.icon, ix, y + h / 2 - 10, 20, ink)
			tx = ix + 28 + (tw - 28) / 2
		end

		UI.Text(label, font, tx, y + h / 2, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if hover and UI.Click then
		UI.Click = false
		MRP.Play("Click")
		return true
	end

	if hover then
		if UI.Hot ~= id then MRP.Play("Hover") end

		UI.Hot = id
		UI.HotFrame = FrameNumber()
	end

	return false
end

 
 
 
 
 
 
 

UI.Focus = UI.Focus or nil

 
 
function UI.FieldDef(id, kind, max)
	local f = UI.Fields[id]

	if not f then
		f = { value = "", kind = kind or "text", max = max or 32 }
		UI.Fields[id] = f
	end

	f.kind, f.max = kind or f.kind, max or f.max

	return f
end

function UI.Value(id) return UI.Fields[id] and UI.Fields[id].value or "" end

function UI.SetValue(id, value)
	local f = UI.Fields[id]
	if f then f.value = value end

	if UI.Focus == id and MRP_Bank.Interact then MRP_Bank.Interact.SyncEntry() end
end

function UI.FocusField(id)
	if UI.Focus == id then return end

	UI.Focus = id

	if MRP_Bank.Interact then MRP_Bank.Interact.SyncEntry() end
end

function UI.ClearFields(prefix)
	for id in pairs(UI.Fields) do
		if not prefix or id:sub(1, #prefix) == prefix then UI.Fields[id] = nil end
	end

	if UI.Focus and not UI.Fields[UI.Focus] then UI.Focus = nil end
end

 
function UI.Clean(f, text)
	if f.kind == "text" then
		text = text:gsub("[%c]", "")
		return MRP.Cut and MRP.Cut(text, f.max) or text:sub(1, f.max)
	end

	text = text:gsub("%D", "")

	if f.kind == "amount" then text = text:gsub("^0+", "") end

	return text:sub(1, f.max)
end

 
function UI.KeyDigit(d)
	local f = UI.Focus and UI.Fields[UI.Focus]
	if not f then return end

	UI.SetValue(UI.Focus, UI.Clean(f, f.value .. d))
end

function UI.KeyBack()
	local f = UI.Focus and UI.Fields[UI.Focus]
	if not f or f.value == "" then return end

	local chars = MRP.Chars and MRP.Chars(f.value) or {}
	table.remove(chars)

	UI.SetValue(UI.Focus, table.concat(chars))
end

 
local function groupDigits(s)
	if s == "" then return "" end

	return MRP.Number(tonumber(s) or 0)
end

 
 
function UI.Field(id, x, y, w, h, kind, opts)
	opts = opts or {}

	local f = UI.FieldDef(id, kind, opts.max or (kind == "pin" and 4 or kind == "digits" and 8 or kind == "amount" and 10 or 32))
	local focused = UI.Focus == id
	local hover = UI.Hover(x, y, w, h)

	if hover and UI.Click then
		UI.Click = false
		UI.FocusField(id)
		focused = true
	end

	if opts.label then
		UI.Text(MRP.Upper(opts.label), MRP.Font.Label, x, y - 24, Ov("Soft"))
	end

	UI.Rect(x, y, w, h, MRP.Radius.MD, Ov("Bg"))

	 
	 
	if focused then
		UI.Outline(x, y, w, h, MRP.Radius.MD, MRP.Stroke.Thin, MRP.Color.Primary)
	else
		UI.Outline(x, y, w, h, MRP.Radius.MD, 1, hover and MRP.Color.BorderStrong or Ov("Border"))
	end

	local shown

	if kind == "pin" then
		shown = nil

		local n = f.max
		local gap = 34
		local start = x + w / 2 - (n - 1) * gap / 2

		for i = 1, n do
			local filled = i <= #f.value

			if filled then
				UI.Circle(start + (i - 1) * gap, y + h / 2, 9, Ov("Text"))
			else
				UI.Circle(start + (i - 1) * gap, y + h / 2, 9, Ov("Track"))
			end
		end
	elseif kind == "amount" then
		shown = f.value ~= "" and (groupDigits(f.value) .. " $") or nil
	elseif kind == "digits" and f.max == 8 then
		shown = f.value ~= "" and (#f.value > 4 and (f.value:sub(1, 4) .. " " .. f.value:sub(5)) or f.value) or nil
	else
		shown = f.value ~= "" and f.value or nil
	end

	if kind ~= "pin" then
		local font = opts.font or (kind == "amount" and MRP.Font.MoneyMedium or MRP.Font.BodyLarge)
		local text = shown or opts.placeholder or ""
		local col = shown and Ov("Text") or Ov("Muted")

		UI.Text(UI.Fit(text, font, w - 36), font, x + 18, y + h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if focused and math.floor(RealTime() * 2) % 2 == 0 then
			local tw = shown and UI.TextW(shown, font) or 0
			UI.Rect(x + 20 + tw, y + h * 0.25, 2, h * 0.5, 0, MRP.Color.Primary)
		end
	end

	return f.value
end

