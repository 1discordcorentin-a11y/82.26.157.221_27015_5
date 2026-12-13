-- oink.industries
-- lua source: addons/mrp_weaponselect/lua/mrp_weaponselect/cl_paint.lua






























local W = MRP_WeaponSelect
local S = W.State

local Draw = MRP.Draw
local fade = MRP.Fade

 
 
 






local anim = {}

local paint = {
	alpha = 0,
	slot = 0,       
	pos = 1,
	visible = false,
}





local WKEY, SELKEY, NUM = {}, {}, {}

for i = 1, 16 do
	WKEY[i] = "w" .. i
	NUM[i] = tostring(i)

	SELKEY[i] = {}

	for j = 1, 24 do
		SELKEY[i][j] = "s" .. i .. "_" .. j
	end
end

 
W.Rect = W.Rect or { x = 0, y = 0, w = 0, h = 0, visible = false }

 
 
 

 
 
 
 
local function ammoText(ply, wep)
	local kind = wep:GetPrimaryAmmoType()
	if not kind or kind <= 0 then return nil end

	local reserve = ply:GetAmmoCount(kind)
	local clip = wep:Clip1()

	if clip and clip >= 0 then
		return clip .. " / " .. reserve
	end

	return tostring(reserve)
end

 
 
 

 
 
 
 
 
 
 
 
 














local function paintBox(x, y, w, h, fill, alpha, edge)
	local r = MRP.SH(MRP.Radius.SM)
	local b = math.max(1, math.Round(MRP.S(MRP.Stroke.Hair)))

	Draw.RoundedBox(x, y, w, h, r, fade(fill, alpha))
	Draw.Outline(x, y, w, h, r, b, fade(edge or MRP.Color.OverlayTrack, alpha))
end

local function paintTileSticker(St, x, y, w, tile, num, count, on, alpha, pop)
	local fill = MRP.Mix(MRP.Color.OverlayBg, MRP.Brand.Peach, on)
	local p = St.Push(x + tile / 2, y + tile / 2, 1 + 0.18 * pop)

	paintBox(x, y, w, tile, fill, alpha)

	local rest = count > 0 and MRP.Color.OverlayText or MRP.Color.OverlayMuted
	local dim = count > 0 and 1 or MRP.Opacity.Disabled

	Draw.Text(num, MRP.Font.HudValue, math.Round(x + tile / 2), math.Round(y + tile / 2),
		fade(MRP.Mix(rest, MRP.Brand.Ink, on), alpha * (dim + (1 - dim) * on)),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	St.Pop(p)

	if count == 0 or on > 0.99 then return end

	local dot = MRP.SH(2)
	local gap = MRP.SH(3)
	local n = math.min(count, 4)
	local total = n * dot + (n - 1) * gap
	local dx = x + (tile - total) / 2
	local dy = y + tile - MRP.SH(7)

	for i = 1, n do
		Draw.RoundedBox(dx + (i - 1) * (dot + gap), dy, dot, dot, dot / 2,
			fade(MRP.Color.OverlaySoft, alpha * 0.55 * (1 - on)))
	end
end

local function paintTile(x, y, w, tile, num, count, on, alpha, St, pop)
	if St then return paintTileSticker(St, x, y, w, tile, num, count, on, alpha, pop or 0) end

	local r = MRP.SH(MRP.Radius.MD)

	Draw.Shadow(x, y, w, tile, r, MRP.Elevation.World)
	Draw.RoundedBox(x, y, w, tile, r, fade(MRP.Color.OverlayGlass, alpha))
	Draw.Outline(x, y, w, tile, r, MRP.S(MRP.Stroke.Hair),
		fade(MRP.Color.OverlayBorder, alpha))

	 
	 
	 
	 
	local rest = count > 0 and MRP.Color.OverlaySoft or MRP.Color.OverlayMuted
	local dim = count > 0 and 1 or MRP.Opacity.Disabled

	Draw.Text(num, MRP.Font.HudValue, x + tile / 2, y + tile / 2,
		fade(MRP.Mix(rest, MRP.Brand.Peach, on), alpha * (dim + (1 - dim) * on)),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	






	if count == 0 or on > 0.99 then return end

	local dot = MRP.SH(2)
	local gap = MRP.SH(3)
	local n = math.min(count, 4)
	local total = n * dot + (n - 1) * gap
	local dx = x + (tile - total) / 2
	local dy = y + tile - MRP.SH(7)

	for i = 1, n do
		Draw.RoundedBox(dx + (i - 1) * (dot + gap), dy, dot, dot, dot / 2,
			fade(MRP.Color.OverlaySoft, alpha * 0.55 * (1 - on)))
	end
end

 
 
 
local function paintItemSurface(x, y, w, h, sel, alpha, St)
	local rest = alpha * (1 - sel)
	if rest <= 0.01 then return end

	 
	if St then return paintBox(x, y, w, h, MRP.Color.OverlayGlass, rest) end

	Draw.RoundedBox(x, y, w, h, MRP.SH(MRP.Radius.SM), fade(MRP.Color.OverlayGlass, rest))
end

 
 
 
 
 
 
 
local function paintItemText(ply, wep, x, y, w, h, sel, alpha, St)
	if alpha <= 0.01 then return end

	 
	local text = St and St.Text or Draw.Text

	local padX = MRP.SH(MRP.Space.SM)
	local tx = x + padX + MRP.SH(W.Metrics.Nudge) * sel
	local ty = y + h / 2

	local avail = w - padX * 2 - MRP.SH(W.Metrics.Nudge)
	local ammo = W.Opt("show_ammo", W.Config.ShowAmmo) and ammoText(ply, wep) or nil

	if ammo then
		local soft = MRP.Mix(MRP.Color.OverlaySoft, MRP.Color.OverlayText, sel)

		text(ammo, MRP.Font.HudStrong, x + w - padX, ty,
			fade(soft, alpha * (0.72 + 0.28 * sel)),
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		avail = avail - MRP.TextWidth(ammo, MRP.Font.HudStrong) - MRP.SH(MRP.Space.SM)
	end

	local col = fade(MRP.Color.OverlayText, alpha)

	





	local icon = W.Icon(wep)

	if icon then
		local s = MRP.SH(W.Metrics.Icon)

		if MRP.Icon(icon, tx, ty - s / 2, s, col) then
			local step = s + MRP.SH(MRP.Space.XS)

			tx = tx + step
			avail = avail - step
		end
	end

	local name = MRP.Truncate(W.Name(wep), MRP.Font.HudTitle, avail)

	text(name, MRP.Font.HudTitle, tx, ty, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
 
 
 
local function paintCursor(x, y, w, h, alpha, St, pop)
	if alpha <= 0.01 or w <= 1 or h <= 1 then return end

	 
	 
	if St then
		local p = St.Push(x + w / 2, y + h / 2, 1 + 0.05 * (pop or 0))

		paintBox(x, y, w, h, MRP.Color.OverlayRaise, alpha, MRP.Color.OverlaySoft)

		St.Pop(p)
		return
	end

	local r = MRP.SH(MRP.Radius.SM)

	Draw.RoundedBox(x, y, w, h, r, fade(MRP.Color.OverlayRaise, alpha))
	Draw.Outline(x, y, w, h, r, MRP.S(MRP.Stroke.Thin), fade(MRP.Color.OverlayText, alpha))
end

 
 
 












local xs, ys, born, sels = {}, {}, {}, {}

local function draw()
	local CFG, M = W.Config, W.Metrics
	local ply = LocalPlayer()

	local St = MRP.Sticker
	if not (St and St.Pill and St.Text and St.Push and St.Since) then St = nil end

	 
	 
	local tilePop, selPop = 0, 0

	if St then
		if paint.lastSlot ~= paint.slot then
			if paint.lastSlot then St.Mark("mrp_weaponselect.slot") end
			paint.lastSlot = paint.slot
		end

		if paint.lastPos ~= paint.pos then
			if paint.lastPos then St.Mark("mrp_weaponselect.sel") end
			paint.lastPos = paint.pos
		end

		tilePop = St.Bounce(St.Since("mrp_weaponselect.slot"), 0.3)
		selPop = St.Bounce(St.Since("mrp_weaponselect.sel"), 0.25)
	end

	local alpha = paint.alpha
	local slots = CFG.Slots

	local tile = MRP.SH(M.Tile)
	local gap = MRP.SH(M.Gap)
	local itemH = MRP.SH(M.Item)
	local itemGap = MRP.SH(M.ItemGap)
	local openW = MRP.SH(M.Open)

	local active = paint.slot

	 
	





	local widths = anim.widths

	if not widths then
		widths = {}
		anim.widths = widths
	end

	local total = 0

	for i = 1, slots do
		local target = (i == active and paint.visible) and openW or tile

		widths[i] = MRP.Motion(anim, WKEY[i] or "w", target, MRP.Speed.Fast)
		total = total + widths[i] + (i > 1 and gap or 0)
	end

	local anchor = W.Opt("anchor", CFG.Anchor)
	local x0 = MRP.SH(CFG.MarginX)

	if anchor == "topcenter" then
		x0 = (ScrW() - total) / 2
	elseif anchor == "topright" then
		x0 = ScrW() - MRP.SH(CFG.MarginX) - total
	end

	





	local top = MRP.SH(CFG.MarginY)

	if anchor == "topleft" and MRP_HUD and MRP_HUD.TopLeftBottom then
		local column = MRP_HUD.TopLeftBottom(x0, x0 + total)

		if column then top = math.max(top, column + MRP.SH(MRP.Space.SM)) end
	end

	 
	local y0 = top - MRP.SH(M.Rise) * (1 - MRP.Ease.OutCubic(alpha))

	 
	local x = x0
	local openX, openTile = x0, tile

	for i = 1, slots do
		local w = widths[i]
		local bucket = S.list[i]
		local count = bucket and #bucket or 0

		






		local on = math.Clamp((w - tile) / math.max(openW - tile, 1), 0, 1)

		paintTile(x, y0, w, tile, NUM[i] or tostring(i), count, on, alpha, St, i == active and tilePop or 0)

		if i == active then
			openX, openTile = x, w
		end

		x = x + w + gap
	end

	 
	local bucket = S.list[active]
	local count = bucket and #bucket or 0
	local height = tile

	if count == 0 then
		local rect = W.Rect
		rect.x, rect.y, rect.w, rect.h = x0, y0, total, height
		rect.visible = alpha > 0.01

		return
	end

	local keys = SELKEY[active]
	local now = RealTime()
	local sel = paint.pos
	local curY, curH = y0 + tile, 0

	for j = 1, count do
		local y = y0 + tile + itemGap + (j - 1) * (itemH + itemGap)

		




		ys[j] = y
		born[j] = MRP.Ease.OutCubic(math.Clamp((now - S.opened - (j - 1) * 0.03) / 0.16, 0, 1))
		sels[j] = MRP.Motion(anim, keys and keys[j] or "sel", j == sel and 1 or 0, MRP.Speed.Fast)

		 
		 
		xs[j] = openX - MRP.SH(M.Slide) * (1 - born[j])

		paintItemSurface(xs[j], y, openTile, itemH, sels[j], alpha * born[j], St)

		if j == sel then
			curY, curH = y, itemH
		end

		height = y + itemH - y0
	end

	 
	








	if not paint.snapped then
		MRP.MotionSet(anim, "cx", openX)
		MRP.MotionSet(anim, "cy", curY)
		MRP.MotionSet(anim, "cw", openTile)
		MRP.MotionSet(anim, "ch", curH)

		paint.snapped = true
	end

	paintCursor(
		MRP.Motion(anim, "cx", openX, MRP.Speed.Fast),
		MRP.Motion(anim, "cy", curY, MRP.Speed.Base),
		MRP.Motion(anim, "cw", openTile, MRP.Speed.Fast),
		MRP.Motion(anim, "ch", curH, MRP.Speed.Fast),
		alpha, St, selPop)

	 
	 
	 
	for j = 1, count do
		local wep = bucket[j]

		if IsValid(wep) then
			paintItemText(ply, wep, xs[j], ys[j], openTile, itemH,
				sels[j], alpha * born[j], St)
		end
	end

	local rect = W.Rect
	rect.x, rect.y, rect.w, rect.h = x0, y0, total, height
	rect.visible = alpha > 0.01
end

 
 
 

hook.Add("HUDPaint", "MRP_WeaponSelect.Paint", function()
	 
	if MRP.Overlay and MRP.Overlay.Active() then return end

	 
	 
	S = W.State

	local show = W.Enabled() and S.open and W.Available() ~= nil

	if show then
		 
		 
		 
		paint.slot, paint.pos = S.slot, S.pos
		paint.visible = true
		paint.alpha = MRP.Approach(paint.alpha, 1, MRP.Speed.Base)
	else
		paint.visible = false
		paint.alpha = MRP.Approach(paint.alpha, 0, MRP.Speed.Fast)

		if paint.alpha < 0.01 then
			




			paint.snapped = false
			W.Rect.visible = false

			return
		end
	end

	if paint.slot < 1 then return end

	 
	if paint.alpha < 0.05 then paint.lastSlot, paint.lastPos = nil, nil end

	 
	local screen = MRP.Draw.Screen

	if screen then screen(draw) else draw() end
end)

