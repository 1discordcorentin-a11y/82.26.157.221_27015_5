-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_screen.lua





































MRP.Screen = MRP.Screen or {}

local Screen = MRP.Screen
local Draw = MRP.Draw

Screen.Anim = Screen.Anim or {}

local K = 1                  
local F = 1                  
local active = false         
local cx, cy = -1, -1        
local owner = nil            

 
 
 

 
 
 
function Screen.Place(ent, surf)
	local pos, ang = ent:GetPos(), ent:GetAngles()

	local right = LocalToWorld(surf.right, angle_zero, vector_origin, ang)
	local down = LocalToWorld(surf.down, angle_zero, vector_origin, ang)
	local normal = down:Cross(right)
	normal:Normalize()

	 
	local origin = LocalToWorld(surf.origin, angle_zero, pos, ang) + normal * MRP.Device.Lift

	return origin, right:AngleEx(normal), right, down, normal
end

 
 
function Screen.Scale(width, canvasW, factor)
	return width / canvasW / MRP.S(1) / (factor or 1)
end

















local TIERS = { { up = 1.35, down = 1.15 }, { up = 2.4, down = 2.1 } }

function Screen.Resolution(ent, origin, right, width, canvasW)
	local a, b = origin:ToScreen(), (origin + right * width):ToScreen()
	local last = IsValid(ent) and ent.mrpScreenTier or 1

	if not a.visible and not b.visible then return last end

	local ratio = math.sqrt((b.x - a.x) ^ 2 + (b.y - a.y) ^ 2) / canvasW / MRP.S(1)

	local tier = 1
	for i, t in ipairs(TIERS) do
		if ratio > (last > i and t.down or t.up) then tier = i + 1 end
	end

	if IsValid(ent) then ent.mrpScreenTier = tier end

	return tier
end

 
local function fnt(font)
	if F <= 1 then return font end

	local role = MRP.FontRole and MRP.FontRole[font]

	return role and MRP.FontAt(role, F) or font
end

 
 
 
 
 
 
 
 
 
function Screen.Aim(ent, origin, right, down, normal, width, canvasW, canvasH)
	 
	 
	if Screen.FocusEnt == ent then
		return Screen.CursorOn(origin, right, down, width, canvasW, canvasH)
	end

	local eye = EyePos()
	local dir = EyeVector()

	 
	if dir:Dot(normal) >= -0.05 then return nil end

	local hit = util.IntersectRayWithPlane(eye, dir, origin, normal)
	if not hit then return nil end

	local reach = MRP.Device.Reach
	if hit:DistToSqr(eye) > reach * reach then return nil end

	local unit = width / canvasW
	local rel = hit - origin
	local x, y = rel:Dot(right) / unit, rel:Dot(down) / unit

	if x < 0 or y < 0 or x > canvasW or y > canvasH then return nil end

	local tr = util.TraceLine({
		start = eye,
		endpos = hit - dir * 0.5,
		filter = { LocalPlayer(), ent },
		mask = MASK_SHOT,
	})

	if tr.Hit then return nil end

	return x, y
end

 
 
 

Screen.Click = false   
Screen.HotEnt = nil    
Screen.HotFrame = 0
Screen.HotID = nil
Screen.Pending = nil   

 
 
 
 
function Screen.Begin(ent, cursorX, cursorY, factor)
	F = factor or 1
	K = MRP.S(1) * F
	owner = ent
	active = cursorX ~= nil
	cx, cy = cursorX or -1, cursorY or -1

	 
	 
	 
	 
	 
	if Screen.Pending and FrameNumber() - (Screen.PendingFrame or 0) > 2 then Screen.Pending = nil end

	Screen.Click = active and Screen.Pending == ent

	if Screen.Click then Screen.Pending = nil end
end

 
 
 
 
 
 
 
function Screen.End()
	if active and Screen.FocusEnt ~= owner then
		local r = MRP.Device.Pointer

		Screen.Circle(cx, cy, r + 1.5, MRP.Alpha(MRP.Color.Black, 170))
		Screen.Circle(cx, cy, r, MRP.Color.White)
	end

	Screen.Click = false
	active = false
	owner = nil
end

function Screen.K() return K end

function Screen.Cursor() return cx, cy, active end

 
 
 

function Screen.Rect(x, y, w, h, r, col)
	Draw.RoundedBox(x * K, y * K, w * K, h * K, (r or 0) * K, col)
end

function Screen.Grad(x, y, w, h, r, grad, angle)
	Draw.GradientRounded(x * K, y * K, w * K, h * K, (r or 0) * K, grad, angle)
end

function Screen.Outline(x, y, w, h, r, t, col)
	Draw.Outline(x * K, y * K, w * K, h * K, (r or 0) * K, math.max(1, t * K), col)
end

function Screen.GradOutline(x, y, w, h, r, t, grad, angle)
	Draw.GradientOutline(x * K, y * K, w * K, h * K, (r or 0) * K, math.max(1, t * K), grad, angle)
end

function Screen.Circle(x, y, radius, col)
	Draw.Circle(x * K, y * K, radius * K, col)
end

function Screen.Arc(x, y, radius, t, a1, a2, col)
	Draw.Arc(x * K, y * K, radius * K, t * K, a1, a2, col)
end

function Screen.Text(text, font, x, y, col, ax, ay)
	Draw.Text(text, fnt(font), x * K, y * K, col, ax, ay)
end

function Screen.TextGrad(text, font, x, y, grad, ax, ay)
	Draw.TextGradient(text, fnt(font), x * K, y * K, grad, ax, ay)
end

function Screen.TextW(text, font)
	return MRP.TextWidth(text, fnt(font)) / K
end

function Screen.Fit(text, font, maxW)
	return MRP.Truncate(text, fnt(font), maxW * K)
end

function Screen.Icon(name, x, y, size, col)
	return MRP.Icon(name, x * K, y * K, size * K, col)
end

 
 
 
 
 
 
 
 
 
function Screen.Bar(x, y, w, h, frac, grad, track)
	frac = math.Clamp(frac or 0, 0, 1)

	Screen.Rect(x, y, w, h, h / 2, track or Screen.Col("Track"))

	if frac <= 0 then return end

	if not grad or IsColor(grad) or grad.r then
		Screen.Rect(x, y, math.max(h, w * frac), h, h / 2, grad or Screen.Col("Text"))
		return
	end

	Draw.Clip(x * K, y * K, w * K, h * K, h / 2 * K,
		Draw.GradientBox, x * K, y * K, math.max(h, w * frac) * K, h * K, grad, 0)
end

 
 
 
 
 
 
 

local ROLE = {
	Bg = "Base", Raise = "Surface", Track = "ControlBgHover", Border = "Border",
	Text = "Text", Soft = "TextSoft", Muted = "TextMuted",
}

function Screen.Col(role)
	return MRP.Color[ROLE[role] or role] or MRP.Color.Text
end

local Col = Screen.Col

 
 
 

function Screen.Hover(x, y, w, h)
	return active and cx >= x and cx <= x + w and cy >= y and cy <= y + h
end

 
function Screen.Motion(key, target, speed)
	local v = Screen.Anim[key] or target
	v = MRP.Approach(v, target, speed or MRP.Speed.Fast)
	Screen.Anim[key] = v
	return v
end







Screen.PressedAt = Screen.PressedAt or {}

local POP_MAT, POP_VEC, POP_ONE = Matrix(), Vector(), Vector()

local function vifOn() return MRP.Vif ~= nil and MRP.Vif.On() end

 
local function pushPop(id, x, y, w, h, t)
	if not vifOn() then return false end

	local u = (RealTime() - (Screen.PressedAt[id] or 0)) / 0.3
	local bump = u < 1 and 0.09 * math.sin(math.pi * u) * (1 - u) or 0
	local scale = 1 + 0.03 * t - bump

	if math.abs(scale - 1) < 0.001 then return false end

	POP_VEC:SetUnpacked((x + w / 2) * K, (y + h / 2) * K, 0)
	POP_ONE:SetUnpacked(scale, scale, 1)

	POP_MAT:Identity()
	POP_MAT:Translate(POP_VEC)
	POP_MAT:Scale(POP_ONE)
	POP_VEC:Mul(-1)
	POP_MAT:Translate(POP_VEC)

	cam.PushModelMatrix(POP_MAT, true)

	return true
end

 
local function claim(id)
	if Screen.HotID ~= id and Screen.HotFrame < FrameNumber() - 1 then MRP.Play("Hover") end

	Screen.HotEnt = owner
	Screen.HotID = id
	Screen.HotFrame = FrameNumber()
end

 
 
 
 
 
 
function Screen.Button(id, x, y, w, h, label, opts)
	opts = opts or {}

	 
	 
	id = (IsValid(owner) and owner:EntIndex() or 0) .. ":" .. id

	local variant = opts.variant or "ghost"
	local disabled = opts.disabled == true
	local hover = Screen.Hover(x, y, w, h)
	local lit = hover and not disabled
	local t = Screen.Motion(id, lit and 1 or 0)
	local r = opts.radius or MRP.Radius.MD
	local popped = pushPop(id, x, y, w, h, t)

	 
	 
	local tint = not disabled and not opts.grad
		and (variant == "success" and MRP.Color.Success or variant == "danger" and MRP.Color.Danger)
		or nil

	if disabled then
		Screen.Rect(x, y, w, h, r, Col("Track"))
	elseif variant == "ghost" then
		Screen.Rect(x, y, w, h, r, MRP.Mix(Col("Raise"), Col("Track"), t))
		Screen.Outline(x, y, w, h, r, 1, Col("Border"))
	elseif tint then
		Screen.Rect(x, y, w, h, r, MRP.Alpha(tint, 40 + 30 * t))
	else
		Screen.Grad(x, y, w, h, r, opts.grad or (lit and MRP.Grad.ActionHover or MRP.Grad.Action))

		 
		if vifOn() and MRP.Vif.Glint and not opts.grad then
			MRP.Vif.Glint(x * K, y * K, w * K, h * K, r * K, (#id % 7) * 0.4)
		end
	end

	 
	 
	 
	if t > 0.05 then
		local plain = variant == "ghost" or tint or disabled
		Screen.Outline(x, y, w, h, r, 2, plain and MRP.Color.Primary or Col("Text"))
	end

	local onFill = not disabled and variant ~= "ghost" and not tint
	local ink = disabled and Col("Muted") or tint or onFill and MRP.Color.TextOnBrand or Col("Text")
	local font = opts.font or MRP.Font.BodyStrong
	local cyMid = y + h / 2 - (opts.sub and 10 or 0)

	local tx = x + w / 2

	if opts.icon then
		local iw = 22
		local tw = Screen.TextW(label, font) + iw + 10
		local ix = x + (w - tw) / 2

		Screen.Icon(opts.icon, ix, cyMid - iw / 2, iw, ink)
		tx = ix + iw + 10 + (tw - iw - 10) / 2
	end

	Screen.Text(Screen.Fit(label, font, w - 16), font, tx, cyMid, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if opts.sub then
		Screen.Text(Screen.Fit(opts.sub, MRP.Font.Small, w - 16), MRP.Font.Small, x + w / 2, y + h / 2 + 14,
			onFill and MRP.Alpha(MRP.Color.TextOnBrand, 210) or tint or Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if popped then cam.PopModelMatrix() end

	if hover then claim(id) end

	if hover and Screen.Click then
		Screen.Click = false

		if disabled then
			MRP.Play("ToggleOff")
			return false
		end

		Screen.PressedAt[id] = RealTime()
		MRP.Play("Click")
		return true
	end

	return false
end

 
 
 
 
function Screen.IconButton(id, x, y, w, h, icon, opts)
	opts = opts or {}

	local key = (IsValid(owner) and owner:EntIndex() or 0) .. ":" .. id
	local disabled = opts.disabled == true
	local hover = Screen.Hover(x, y, w, h)
	local lit = (hover or opts.active) and not disabled
	local t = Screen.Motion(key, lit and 1 or 0)
	local r = MRP.Radius.MD
	local popped = pushPop(key, x, y, w, h, hover and not disabled and t or 0)

	Screen.Rect(x, y, w, h, r, MRP.Mix(Col("Raise"), Col("Track"), t))

	 
	if t > 0.05 then
		Screen.Outline(x, y, w, h, r, 2, MRP.Color.Primary)
	else
		Screen.Outline(x, y, w, h, r, 1, Col("Border"))
	end

	local size = math.min(w, h) * (opts.size or 0.5)

	Screen.Icon(icon, x + (w - size) / 2, y + (h - size) / 2, size,
		disabled and Col("Muted") or lit and MRP.Color.Accent or Col("Text"))

	if popped then cam.PopModelMatrix() end

	if hover then claim(key) end

	if hover and Screen.Click then
		Screen.Click = false

		if disabled then return false end

		Screen.PressedAt[key] = RealTime()
		MRP.Play(opts.sound or "Click")
		return true
	end

	return false
end

 
 
 
function Screen.Arrow(id, x, y, w, h, dir, disabled)
	return Screen.IconButton(id, x, y, w, h, dir == "left" and "chevronleft" or "chevronright",
		{ disabled = disabled, sound = "Tab" })
end

 
 
 
 
function Screen.Dots(cx, cy, index, count)
	if count <= 1 then return end

	local dot, wide, gap = 6, 18, 6
	local total = (count - 1) * (dot + gap) + wide
	local x = cx - total / 2

	for i = 1, count do
		if i == index then
			Screen.Rect(x, cy - dot / 2, wide, dot, dot / 2, Col("Text"))
			x = x + wide + gap
		else
			Screen.Rect(x, cy - dot / 2, dot, dot, dot / 2, Col("Track"))
			x = x + dot + gap
		end
	end
end

 
 
 
local wrapCache, wrapCount = {}, 0

function Screen.Wrap(text, font, x, y, w, col, maxLines, lineH)
	 
	 
	local key = text .. "\0" .. font .. "\0" .. math.floor(w * K)
	local lines = wrapCache[key]

	if not lines then
		if wrapCount > 256 then wrapCache, wrapCount = {}, 0 end

		lines = MRP.WrapText(text, fnt(font), w * K)
		wrapCache[key] = lines
		wrapCount = wrapCount + 1
	end
	lineH = lineH or (select(2, MRP.TextSize("Ag", fnt(font))) / K)

	local n = math.min(#lines, maxLines or #lines)

	for i = 1, n do
		local line = lines[i]
		if i == n and #lines > n then line = Screen.Fit(line .. "…", font, w) end

		Screen.Text(line, font, x, y + (i - 1) * lineH, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	return n * lineH
end

 
 
 

hook.Add("PlayerBindPress", "MRP.Screen", function(ply, bind, pressed)
	if not pressed or bind ~= "+use" then return end

	local ent = Screen.HotEnt

	if not IsValid(ent) or Screen.HotFrame < FrameNumber() - 1 then return end

	 
	 
	Screen.Pending = ent
	Screen.PendingFrame = FrameNumber()

	return true
end)

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

Screen.FocusEnt = Screen.FocusEnt or nil

 
 
 
local function homography(src, dst)
	local A = {}

	for i = 1, 4 do
		local x, y, u, v = src[i][1], src[i][2], dst[i][1], dst[i][2]

		A[#A + 1] = { x, y, 1, 0, 0, 0, -u * x, -u * y, u }
		A[#A + 1] = { 0, 0, 0, x, y, 1, -v * x, -v * y, v }
	end

	for col = 1, 8 do
		local best, bestVal = col, math.abs(A[col][col])

		for row = col + 1, 8 do
			if math.abs(A[row][col]) > bestVal then best, bestVal = row, math.abs(A[row][col]) end
		end

		if bestVal < 1e-9 then return nil end

		A[col], A[best] = A[best], A[col]

		for row = 1, 8 do
			if row ~= col then
				local f = A[row][col] / A[col][col]

				if f ~= 0 then
					for k = col, 9 do A[row][k] = A[row][k] - f * A[col][k] end
				end
			end
		end
	end

	local h = {}
	for i = 1, 8 do h[i] = A[i][9] / A[i][i] end
	h[9] = 1

	return h
end

 
Screen.Homography = homography

 
 
 
function Screen.CursorOn(origin, right, down, width, canvasW, canvasH)
	if not vgui.CursorVisible() then return nil end

	local unit = width / canvasW
	local corners = {
		origin,
		origin + right * (canvasW * unit),
		origin + right * (canvasW * unit) + down * (canvasH * unit),
		origin + down * (canvasH * unit),
	}

	local src = {}

	for i, p in ipairs(corners) do
		local sc = p:ToScreen()
		if not sc.visible then return nil end
		src[i] = { sc.x, sc.y }
	end

	local h = homography(src, { { 0, 0 }, { canvasW, 0 }, { canvasW, canvasH }, { 0, canvasH } })
	if not h then return nil end

	local mx, my = input.GetCursorPos()
	local w = h[7] * mx + h[8] * my + h[9]
	if math.abs(w) < 1e-9 then return nil end

	local x, y = (h[1] * mx + h[2] * my + h[3]) / w, (h[4] * mx + h[5] * my + h[6]) / w

	if x < 0 or y < 0 or x > canvasW or y > canvasH then return nil end

	return x, y
end

function Screen.Focused(ent)
	if ent then return Screen.FocusEnt == ent end
	return IsValid(Screen.FocusEnt)
end

 
 
 
function Screen.Focus(ent, surf)
	if not IsValid(ent) or not MRP.Cam then return end

	local origin, _, right, down, normal = Screen.Place(ent, surf)
	local center = origin + right * (surf.width / 2) + down * (surf.height / 2)

	 
	 
	 
	local fov = MRP.Device.FocusFov
	local vfov = 2 * math.atan(math.tan(math.rad(fov) / 2) * 3 / 4)
	local hfov = 2 * math.atan(math.tan(vfov / 2) * ScrW() / ScrH())
	local margin = MRP.Device.FocusMargin

	local dist = math.max(
		surf.height * margin / 2 / math.tan(vfov / 2),
		surf.width * margin / 2 / math.tan(hfov / 2))

	Screen.FocusEnt = ent
	Screen.FocusSurf = surf

	MRP.Cam.Take({
		pos = center + normal * dist,
		ang = (-normal):AngleEx(-down),
		fov = fov,
		duration = MRP.Duration.Slow,
		drawviewer = false,
		hidePlayers = true,
	})

	gui.EnableScreenClicker(true)

	 
	input.SetCursorPos(ScrW() / 2, ScrH() / 2)
end

function Screen.Unfocus(instant)
	if not Screen.FocusEnt then return end

	Screen.FocusEnt = nil
	Screen.FocusSurf = nil

	gui.EnableScreenClicker(false)

	if MRP.Cam and MRP.Cam.Active() then
		MRP.Cam.Release(instant and { instant = true } or { duration = MRP.Duration.Base })
	end
end

 
function Screen.ToggleFocus(ent, surf)
	if Screen.FocusEnt == ent then return Screen.Unfocus() end

	Screen.Unfocus(true)
	Screen.Focus(ent, surf)
end

 
hook.Add("GUIMousePressed", "MRP.Screen.Focus", function(code)
	local ent = Screen.FocusEnt
	if not IsValid(ent) then return end

	if code == MOUSE_RIGHT then return Screen.Unfocus() end

	if code == MOUSE_LEFT and Screen.HotEnt == ent and Screen.HotFrame >= FrameNumber() - 1 then
		Screen.Pending = ent
		Screen.PendingFrame = FrameNumber()
	end
end)

 
 
 
hook.Add("PlayerBindPress", "MRP.Screen.Focus", function(ply, bind, pressed)
	if not pressed or not Screen.FocusEnt then return end

	if string.find(bind, "+jump", 1, true) then
		Screen.Unfocus()
		return true
	end
end)

 
hook.Add("OnPauseMenuShow", "MRP.Screen.Focus", function()
	if Screen.FocusEnt then
		Screen.Unfocus()
		return false
	end
end)

 
hook.Add("CreateMove", "MRP.Screen.Focus", function(cmd)
	if not Screen.FocusEnt then return end

	cmd:ClearMovement()
	cmd:RemoveKey(IN_ATTACK)
	cmd:RemoveKey(IN_ATTACK2)
	cmd:RemoveKey(IN_JUMP)
	cmd:RemoveKey(IN_DUCK)
	cmd:RemoveKey(IN_USE)
end)

hook.Add("Think", "MRP.Screen.Focus", function()
	local ent = Screen.FocusEnt
	if not ent then return end

	local ply = LocalPlayer()
	local reach = MRP.Device.Reach * 1.5

	 
	 
	if input.IsKeyDown(KEY_SPACE) and not vgui.GetKeyboardFocus() then
		return Screen.Unfocus()
	end

	if not IsValid(ent) or not IsValid(ply) or not ply:Alive()
		or ply:EyePos():DistToSqr(ent:GetPos()) > reach * reach
		or (MRP.Cam and not MRP.Cam.Active()) then
		Screen.Unfocus(true)
	end
end)

