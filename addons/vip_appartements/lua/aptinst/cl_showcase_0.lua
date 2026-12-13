-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/cl_showcase.lua



















local Showcase = {}
AptInst.Showcase = Showcase

local HOLD = 5.5           
local ZOOM = 0.07          
local PHOTO_RATIO = 16 / 9

 














local photos = {}  
local thumbs = {}  
local queue, queued = {}, {}

local function enqueue(kind, style, path, front)
	local key = kind .. ":" .. path
	if queued[key] then return end
	queued[key] = true
	local job = { kind = kind, style = style, path = path }
	if front then table.insert(queue, 1, job) else queue[#queue + 1] = job end
end

local function photoFiles(style)
	local files = file.Find("materials/aptinst/photos/" .. style .. "_*.jpg", "GAME") or {}
	table.sort(files, function(a, b)
		return (tonumber(a:match("_(%d+)%.jpg$")) or 0) < (tonumber(b:match("_(%d+)%.jpg$")) or 0)
	end)
	return files
end

 
function Showcase.Photos(style)
	local p = photos[style]
	if not p then
		p = { mats = {}, files = photoFiles(style) }
		photos[style] = p
		for i, f in ipairs(p.files) do enqueue("photo", style, f, i == 1) end
	end
	return p.mats
end

 
function Showcase.Thumb(style)
	local t = thumbs[style]
	if t == nil then
		enqueue("thumb", style, style .. ".jpg", true)
		return nil
	end
	return t or nil
end

hook.Add("Think", "AptInst.Showcase", function()
	local job = table.remove(queue, 1)
	if not job then return end

	if job.kind == "thumb" then
		local mat = file.Exists("materials/aptinst/thumbs/" .. job.path, "GAME")
			and Material("aptinst/thumbs/" .. job.path, "smooth mips") or nil
		thumbs[job.style] = (mat and not mat:IsError()) and mat or false
	else
		local p = photos[job.style]
		local mat = Material("aptinst/photos/" .. job.path, "smooth")
		if p and mat and not mat:IsError() then p.mats[#p.mats + 1] = mat end
	end
end)

 
local nextScan = 0
hook.Add("Think", "AptInst.ShowcasePreload", function()
	if RealTime() < nextScan then return end
	nextScan = RealTime() + 2
	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	for _, t in ipairs(ents.FindByClass("aptinst_terminal")) do
		if t:GetPos():DistToSqr(lp:GetPos()) < 700 * 700 then
			for _, s in ipairs(AptInst.Config.Styles) do Showcase.Thumb(s.id) end
			hook.Remove("Think", "AptInst.ShowcasePreload")
			return
		end
	end
end)

 
function Showcase.Reset()
	photos, thumbs, queue, queued = {}, {}, {}, {}
end

 
 
 
local function drawCover(mat, x, y, w, h, zoom, pan, alpha)
	local boxRatio = w / h
	local uw, vh = 1, 1
	if boxRatio > PHOTO_RATIO then vh = PHOTO_RATIO / boxRatio else uw = boxRatio / PHOTO_RATIO end

	uw, vh = uw / (1 + zoom), vh / (1 + zoom)
	local u0 = (1 - uw) / 2 * (1 + (pan or 0))
	local v0 = (1 - vh) / 2

	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, alpha or 255)
	surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u0 + uw, v0 + vh)
end








 
 
local function drawPlaceholder(x, y, w, h)
	MRP.Draw.Box(x, y, w, h, MRP.Color.OverlayRaise)
	local s = math.min(w, h) * 0.28
	MRP.Icon("home", x + (w - s) / 2, y + (h - s) / 2, s, MRP.Alpha(MRP.Color.OverlayText, 90))
end






local function drawPill(x, y, w, h, tone)
	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayGlass)
	if tone then MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Alpha(tone, 40)) end
	return tone or MRP.Color.OverlayText
end

 
local function drawVeil(x, y, w, h, from)
	local top = y + h * (from or 0.45)
	MRP.Draw.PaintGradient(x, top, w, y + h - top, MRP.Grad.Veil, MRP.Grad.Veil.angle)
end





function Showcase.DrawSlides(mats, state, x, y, w, h)
	if #mats == 0 then return drawPlaceholder(x, y, w, h) end

	local now = RealTime()
	state.start = state.start or now
	local n = #mats
	local elapsed = now - state.start
	local fade = MRP.Cinema.Fade

	if n > 1 and elapsed > HOLD then
		state.index = (state.index or 1) % n + 1
		state.start = now
		elapsed = 0
	end

	local i = state.index or 1
	local function plan(k, t)
		 
		return ZOOM * math.Clamp(t / (HOLD + fade), 0, 1), (k % 2 == 0) and 0.6 or -0.6
	end

	 
	if n > 1 and elapsed < fade and state.shown then
		local p = (i - 2) % n + 1
		local z, pan = plan(p, HOLD + elapsed)
		drawCover(mats[p], x, y, w, h, z, pan, 255)
	end

	 
	 
	if not state.shown then
		state.firstAt = state.firstAt or now
		drawPlaceholder(x, y, w, h)
	end

	local z, pan = plan(i, elapsed)
	local a
	if not state.shown then
		a = math.Clamp((now - state.firstAt) / fade, 0, 1) * 255
		if a >= 255 then state.shown = true end
	else
		a = n > 1 and math.Clamp(elapsed / fade, 0, 1) * 255 or 255
	end
	drawCover(mats[i], x, y, w, h, z, pan, a)
end

 
function Showcase.Next(state, count)
	if count < 2 then return end
	state.index = (state.index or 1) % count + 1
	state.start = RealTime()
end

 






local CARD = {}

function CARD:Init()
	self:SetCursor("hand")
	self:SetText("")
	self.m_style = nil
	self.m_title = ""
	self.m_meta = nil
	self.m_metaTone = nil
	self.m_icon = nil
	self.m_selected = false
	self.m_muted = false
	self.m_ratio = 0.62
end

function CARD:SetStyle(style) self.m_style = style end
function CARD:SetTitle(text) self.m_title = tostring(text or "") end
 
function CARD:SetMeta(text, tone) self.m_meta, self.m_metaTone = text, tone end
function CARD:SetIcon(icon) self.m_icon = icon end
function CARD:SetSelected(on) self.m_selected = on == true end
function CARD:SetMuted(on) self.m_muted = on == true end

function CARD:PerformLayout(w, h)
	local want = math.floor(w * self.m_ratio)
	if want > 0 and h ~= want then self:SetTall(want) end
end

function CARD:OnCursorEntered() MRP.Play("Hover") end

function CARD:Paint(w, h)
	local r = MRP.S(MRP.Radius.MD)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local thumb = self.m_style and Showcase.Thumb(self.m_style)
	local shown = MRP.Motion(self, "shown", thumb and 1 or 0, MRP.Speed.Base)

	MRP.Draw.Clip(0, 0, w, h, r, function()
		if thumb then
			drawPlaceholder(0, 0, w, h)
			drawCover(thumb, 0, 0, w, h, 0.04 * hover, 0, 255 * shown)
		else
			drawPlaceholder(0, 0, w, h)
		end
		drawVeil(0, 0, w, h, 0.35)
		if self.m_muted then
			surface.SetDrawColor(MRP.Alpha(MRP.Color.OverlayInk, 150))
			surface.DrawRect(0, 0, w, h)
		end
	end)

	local pad = MRP.S(MRP.Space.SM)

	 
	if self.m_meta then
		surface.SetFont(MRP.Font.Micro)
		local tw, th = surface.GetTextSize(self.m_meta)
		local iconS = self.m_icon and MRP.S(14) or 0
		local bw = tw + MRP.S(MRP.Space.SM) * 2 + (iconS > 0 and iconS + MRP.S(MRP.Space.XXS) or 0)
		local bh = MRP.S(24)
		local ink = drawPill(pad, pad, bw, bh, self.m_metaTone)
		local tx = pad + MRP.S(MRP.Space.SM)
		if iconS > 0 then
			MRP.Icon(self.m_icon, tx, pad + (bh - iconS) / 2, iconS, ink)
			tx = tx + iconS + MRP.S(MRP.Space.XXS)
		end
		MRP.Draw.Text(self.m_meta, MRP.Font.Micro, tx, pad + bh / 2, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	MRP.Draw.Text(MRP.Truncate(self.m_title, MRP.Font.Title, w - pad * 2), MRP.Font.Title,
		pad, h - pad, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	 
	 
	if self.m_selected then
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
	elseif hover > 0.02 then
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin),
			MRP.Mix(MRP.Color.BorderStrong, MRP.Color.Text, hover * 0.6))
	else
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	end
end

function CARD:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end
	MRP.Play("Click")
	if self.DoClick then self:DoClick() end
end

vgui.Register("AptPhotoCard", CARD, "DButton")

 





local SHOW = {}

function SHOW:Init()
	self.m_state = {}
	self:SetCursor("hand")

	self.Buy = vgui.Create("MRPButton", self)
	self.Buy:SetVariant("primary")

	self.Visit = vgui.Create("MRPButton", self)
	self.Visit:SetVariant("secondary")
	self.Visit:SetIcon("eye")
end





function SHOW:Setup(opts)
	if self.m_opts and self.m_opts.style ~= opts.style then self.m_state = {} end
	self.m_opts = opts

	self.Buy:SetLabel(opts.buyLabel or "Acheter")
	self.Buy:SetIcon(opts.vip and "vip" or "key")
	self.Buy:SizeToLabel()
	self.Buy:SetEnabled(opts.canBuy == true)
	self.Buy.DoClick = opts.onBuy

	self.Visit:SetVisible(opts.visitLabel ~= nil)
	self.Visit:SetLabel(opts.visitLabel or "")
	self.Visit:SizeToLabel()
	self.Visit:SetEnabled(opts.canVisit == true)
	self.Visit.DoClick = opts.onVisit

	self:InvalidateLayout()
end

function SHOW:PerformLayout(w, h)
	local want = math.floor(w * 0.5)
	if want > 0 and h ~= want then self:SetTall(want) end

	local pad = MRP.S(MRP.Space.LG)
	local x = w - pad
	local by = h - pad - self.Buy:GetTall()
	self.Buy:SetPos(x - self.Buy:GetWide(), by)
	x = x - self.Buy:GetWide() - MRP.S(MRP.Space.SM)
	if self.Visit:IsVisible() then self.Visit:SetPos(x - self.Visit:GetWide(), by) end
end

function SHOW:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self.m_opts then return end
	Showcase.Next(self.m_state, #Showcase.Photos(self.m_opts.style))
end

function SHOW:Paint(w, h)
	local o = self.m_opts
	if not o then return end

	local r = MRP.S(MRP.Radius.LG)
	local mats = Showcase.Photos(o.style)

	MRP.Draw.Clip(0, 0, w, h, r, function()
		Showcase.DrawSlides(mats, self.m_state, 0, 0, w, h)
		drawVeil(0, 0, w, h, 0.3)
	end)
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	local pad = MRP.S(MRP.Space.LG)

	 
	local bx, bh = pad, MRP.S(28)
	local function pill(text, tone, icon)
		surface.SetFont(MRP.Font.SmallStrong)
		local tw = surface.GetTextSize(text)
		local iconS = icon and MRP.S(16) or 0
		local bw = tw + MRP.S(MRP.Space.MD) * 2 + (icon and iconS + MRP.S(MRP.Space.XS) or 0)
		local ink = drawPill(bx, pad, bw, bh, tone)
		local tx = bx + MRP.S(MRP.Space.MD)
		if icon then
			MRP.Icon(icon, tx, pad + (bh - iconS) / 2, iconS, ink)
			tx = tx + iconS + MRP.S(MRP.Space.XS)
		end
		MRP.Draw.Text(text, MRP.Font.SmallStrong, tx, pad + bh / 2, ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		bx = bx + bw + MRP.S(MRP.Space.XS)
	end
	pill(o.kind or "")
	if o.vip then pill("VIP", MRP.Color.Rarity[5], "vip") end

	 
	if #mats > 1 then
		local dot, gap = MRP.S(7), MRP.S(MRP.Space.XS)
		local dx = w - pad - (#mats * dot + (#mats - 1) * gap)
		for k = 1, #mats do
			local on = k == (self.m_state.index or 1)
			MRP.Draw.Circle(dx + dot / 2, pad + bh / 2, dot / 2,
				MRP.Alpha(MRP.Color.OverlayText, on and 255 or 90))
			dx = dx + dot + gap
		end
	end

	 
	local room = w - pad * 2 - (self.Buy:GetWide() + (self.Visit:IsVisible() and self.Visit:GetWide() + MRP.S(MRP.Space.SM) or 0)) - MRP.S(MRP.Space.MD)
	local y = h - pad

	if o.note then
		MRP.Draw.Text(MRP.Truncate(o.note, MRP.Font.Small, room), MRP.Font.Small, pad, y,
			o.noteColor or MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		surface.SetFont(MRP.Font.Small)
		y = y - select(2, surface.GetTextSize("Ag")) - MRP.S(MRP.Space.XXS)
	end

	if o.price then
		 
		 
		local _, th = MRP.Draw.Text(o.price, MRP.Font.H2, pad, y,
			o.vip and MRP.Color.Rarity[5] or MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		y = y - (th or MRP.S(30)) - MRP.S(MRP.Space.XS)
	end

	if o.desc and o.desc ~= "" then
		MRP.Draw.Text(MRP.Truncate(o.desc, MRP.Font.Body, room + self.Buy:GetWide()), MRP.Font.Body, pad, y,
			MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		surface.SetFont(MRP.Font.Body)
		y = y - select(2, surface.GetTextSize("Ag")) - MRP.S(MRP.Space.XXS)
	end

	MRP.Draw.Text(MRP.Truncate(o.name or "", MRP.Font.H1, w - pad * 2), MRP.Font.H1, pad, y,
		MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

vgui.Register("AptShowcase", SHOW, "Panel")

 








local tourEnds, tourTotal = 0, 1

net.Receive("AptInst.Tour", function()
	tourEnds = net.ReadFloat()
	tourTotal = math.max(1, tourEnds - CurTime())
end)

hook.Add("HUDPaint", "AptInst.Tour", function()
	if tourEnds <= 0 then return end
	local left = tourEnds - CurTime()
	if left <= 0 or LocalPlayer():GetNW2Int("AptInstID", 0) == 0 then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local shell = AptInst.CurrentShell and AptInst.CurrentShell()
	local name = shell and AptInst.StyleName(shell:GetStyle()) or ""
	local text = ("Visite de %s"):format(name)
	local secs = ("%d s"):format(math.ceil(left))

	surface.SetFont(MRP.Font.HudTitle)
	local tw = surface.GetTextSize(text)
	surface.SetFont(MRP.Font.HudStrong)
	local sw = surface.GetTextSize(secs)

	local padX, h = MRP.SH(MRP.Space.MD), MRP.SH(34)
	local w = tw + sw + padX * 2 + MRP.SH(MRP.Space.MD)
	local x, y = (ScrW() - w) / 2, MRP.SH(MRP.Space.LG)
	local r = MRP.SH(MRP.Radius.LG)

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	MRP.Draw.Clip(x, y, w, h, r, function()
		local frac = math.Clamp(left / tourTotal, 0, 1)
		MRP.Draw.Box(x, y + h - MRP.SH(2), w * frac, MRP.SH(2), MRP.Color.OverlayText)
	end)
	MRP.Draw.Text(text, MRP.Font.HudTitle, x + padX, y + h / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(secs, MRP.Font.HudStrong, x + w - padX, y + h / 2, MRP.Brand.Peach, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end)

