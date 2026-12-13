-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/cl_home.lua

















local P = MRP_Phone
local Draw = MRP.Draw
local T = MRP.Phone

 
 
 

 
local function badge(n, x, y, s)
	if n <= 0 then return end

	local label = n > 9 and "9+" or tostring(n)
	local bs = s * 0.36
	local bw = math.max(bs, MRP.TextWidth(label, MRP.Font.Micro) + bs * 0.5)
	local bx, by = x + s - bw * 0.7, y - bs * 0.3

	 
	Draw.RoundedBox(bx, by, bw, bs, bs / 2, MRP.Color.Danger)
	Draw.Text(label, MRP.Font.Micro, bx + bw / 2, by + bs / 2, MRP.Color.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end














local ATLAS, CELL, BAKE_MAX = 1024, 130, 128
local COLS = math.floor(ATLAS / CELL)
local CELLS = COLS * COLS

local atlasRT, atlasMat
local baked, nextCell = {}, 1    

local function atlas()
	if atlasRT then return atlasRT, atlasMat end

	atlasRT = GetRenderTargetEx("mrp_phone_icons", ATLAS, ATLAS, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)   
	atlasMat = CreateMaterial("mrp_phone_icons", "UnlitGeneric", {
		["$basetexture"] = atlasRT:GetName(),
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$ignorez"] = 1,
	})

	return atlasRT, atlasMat
end

local function cellOrigin(cell)
	return ((cell - 1) % COLS) * CELL + 1, math.floor((cell - 1) / COLS) * CELL + 1
end

 
local function bake(cell, icon, grad, ink, bs)
	local rt = atlas()
	local cx, cy = cellOrigin(cell)

	local alpha = surface.GetAlphaMultiplier()
	surface.SetAlphaMultiplier(1)

	 
	 
	 
	 
	local clip = DisableClipping(true)
	local masked = Draw.InMask and Draw.InMask()
	if masked then render.SetStencilEnable(false) end

	render.PushRenderTarget(rt)
	 
	 
	 
	render.ClearDepth()
	render.SetScissorRect(cx - 1, cy - 1, cx + bs + 1, cy + bs + 1, true)
	cam.Start2D()
		 
		 
		 
		 
		 
		 
		 
		 
		render.OverrideAlphaWriteEnable(true, true)
		Draw.PaintGradient(cx - 1, cy - 1, bs + 2, bs + 2, grad)
		Draw.PaintGradient(cx, cy, bs, bs, grad)
		render.OverrideAlphaWriteEnable(true, false)
		MRP.Icon(icon, cx + bs * 0.24, cy + bs * 0.24, bs * 0.52, ink)
		render.OverrideAlphaWriteEnable(false)
	cam.End2D()
	render.SetScissorRect(0, 0, 0, 0, false)
	render.PopRenderTarget()

	if masked then render.SetStencilEnable(true) end
	DisableClipping(clip)

	surface.SetAlphaMultiplier(alpha)
end

local function cellFor(icon, grad, ink, bs)
	local a = baked[icon]
	if not a then a = {} baked[icon] = a end

	local b = a[grad]
	if not b then b = {} a[grad] = b end

	local ik = ink.r + ink.g * 256 + ink.b * 65536 + ink.a * 16777216
	local c = b[ik]
	if not c then c = {} b[ik] = c end

	local cell = c[bs]
	if cell then return cell end

	if nextCell > CELLS then
		baked, nextCell = {}, 1
		return cellFor(icon, grad, ink, bs)
	end

	cell = nextCell
	nextCell = nextCell + 1
	bake(cell, icon, grad, ink, bs)
	c[bs] = cell

	return cell
end

 
 
 
local function drawCell(x, y, cell, bs)
	local _, mat = atlas()
	local cx, cy = cellOrigin(cell)
	local px, py = math.floor(x + 0.5) - 1, math.floor(y + 0.5) - 1

	P.Blit(mat, px, py, bs + 2, bs + 2,
		(cx - 1) / ATLAS, (cy - 1) / ATLAS, (cx + bs + 1) / ATLAS, (cy + bs + 1) / ATLAS)
end

 
local function drawBaked(app, grad, ink, x, y, s, r)
	if not P.CacheCvar or not P.CacheCvar:GetBool() then return false end
	if render.GetRenderTarget() ~= nil then return false end

	local bs = math.floor(s + 0.5)
	if bs < 8 or bs > BAKE_MAX then return false end

	local cell = cellFor(app.icon, grad, ink, bs)

	Draw.GradientHalo(x, y, s, s, r, grad)
	Draw.Clip(x, y, s, s, r, drawCell, x, y, cell, bs)

	return true
end

 
hook.Add("MRP.ScreenChanged", "MRP_Phone.IconAtlas", function() baked, nextCell = {}, 1 end)

 
 
 
 
function P.DrawAppIcon(app, x, y, s, style, alpha, noBadge)
	style = style or P.Prefs.icons
	local r = s * P.ShapeRadius()

	if alpha then surface.SetAlphaMultiplier(alpha) end

	if style == "glass" then
		Draw.RoundedBox(x, y, s, s, r, T.Glass)
		Draw.Outline(x, y, s, s, r, MRP.S(1), T.GlassEdge)
		MRP.Icon(app.icon, x + s * 0.24, y + s * 0.24, s * 0.52, T.OnWall)
	else
		local accent = style == "accent" and P.Accent() or P.AccentOf(app.accent)

		if not drawBaked(app, accent.grad, accent.ink, x, y, s, r) then
			Draw.GradientRounded(x, y, s, s, r, accent.grad)
			MRP.Icon(app.icon, x + s * 0.24, y + s * 0.24, s * 0.52, accent.ink)
		end
	end

	 
	if not noBadge then badge(P.UnreadOf and P.UnreadOf(app.id) or 0, x, y, s) end

	if alpha then surface.SetAlphaMultiplier(1) end
end

 
 
 
function P.DrawFolderIcon(item, x, y, s, alpha)
	local r = s * P.ShapeRadius()

	if alpha then surface.SetAlphaMultiplier(alpha) end

	Draw.RoundedBox(x, y, s, s, r, T.Glass)
	Draw.Outline(x, y, s, s, r, MRP.S(1), T.GlassEdge)

	local pad = s * 0.12
	local gap = s * 0.05
	local mini = (s - pad * 2 - gap * 2) / 3
	local unread = 0

	for i, id in ipairs(item.apps or {}) do
		local app = P.Apps[id]
		if app then
			if i <= 9 then
				local cx, cy = (i - 1) % 3, math.floor((i - 1) / 3)
				P.DrawAppIcon(app, x + pad + cx * (mini + gap), y + pad + cy * (mini + gap), mini, nil, nil, true)
			end
			unread = unread + (P.UnreadOf and P.UnreadOf(id) or 0)
		end
	end

	badge(unread, x, y, s)

	if alpha then surface.SetAlphaMultiplier(1) end
end

 
 
 

 
function P.WidgetCard(x, y, w, h)
	local r = P.S(T.Card)
	Draw.RoundedBox(x, y, w, h, r, T.Glass)
	Draw.Outline(x, y, w, h, r, MRP.S(1), T.GlassEdge)
end

 
 
 

local HOME = {}

function HOME:Init()
	self.scroll = P.SpringAt(0)
	self.page = 1
	self.edit = false
	self.editT = P.SpringAt(0)
	self.wdata = {}
	self.wnext = {}
	self.serial = -1
	self.rects = {}
	self:Rebuild()
end

 
function HOME:Rebuild()
	if IsValid(self.nameEntry) then self.nameEntry:Remove() self.nameEntry = nil end
	self.pages, self.dock = P.Layout()
	self.page = math.Clamp(self.page, 1, #self.pages)
	self.folder = nil
	self.serial = P.PrefsSerial
	self.signature = self:Signature()
end

 
function HOME:Signature()
	local ply = LocalPlayer()
	if not IsValid(ply) then return "" end

	local ids = {}
	for _, a in ipairs(P.AppsFor(ply)) do ids[#ids + 1] = a.id end

	return table.concat(ids, ",")
end

function HOME:Save()
	 
	while #self.pages > 1 and #self.pages[#self.pages] == 0 do
		self.pages[#self.pages] = nil
	end

	self.page = math.Clamp(self.page, 1, #self.pages)

	P.SetLayout(table.Copy(self.pages), table.Copy(self.dock))
	self.serial = P.PrefsSerial
end

function HOME:SetEdit(on)
	if self.edit == on then return end

	self.edit = on
	MRP.Play(on and "Open" or "Close")

	if not on then
		self:CloseFolder()
		self:Save()
		self.sheet = nil
	end
end

 
 
 

function HOME:Metrics()
	local w, h = self:GetWide(), self:GetTall()
	local grid = P.Grid()

	local top = P.S(T.StatusBar) + P.S(12)
	local dockH = P.S(T.Dock)
	local dockY = h - P.S(T.HomeBar) - dockH
	local dotsY = dockY - P.S(16)
	local padX = P.S(10)

	local gh = dotsY - P.S(8) - top
	local cw = (w - padX * 2) / grid.cols
	local ch = gh / grid.rows

	local label = P.Prefs.labels and draw.GetFontHeight(MRP.Font.Micro) or 0
	local icon = math.min(P.S(T.Icon) * (grid.cols == 5 and 0.84 or 1), cw * 0.78, ch - label - P.S(8))

	return {
		w = w, h = h, grid = grid, top = top, padX = padX,
		cw = cw, ch = ch, icon = icon, label = label,
		dockX = P.S(10), dockY = dockY, dockW = w - P.S(20), dockH = dockH, dotsY = dotsY,
	}
end

 
local function itemRect(m, it)
	local x = m.padX + (it.x - 1) * m.cw
	local y = m.top + (it.y - 1) * m.ch
	local w = (it.w or 1) * m.cw
	local h = (it.h or 1) * m.ch

	return x, y, w, h
end

local function dockSlot(m, i, n)
	local slot = m.dockW / math.max(n, 1)
	local x = m.dockX + (i - 1) * slot + (slot - m.icon) / 2
	local y = m.dockY + (m.dockH - m.icon) / 2

	return x, y
end

 
 
 

local function jiggle(seed, on)
	if on <= 0.01 then return 0, 0 end

	local t = RealTime() * T.JiggleSpeed + seed * 1.7
	local a = MRP.S(T.Jiggle) * on

	return math.sin(t) * a, math.cos(t * 1.3) * a * 0.6
end







local function iconAt(app, x, y, s, h, alpha)
	local k = 1 + (h > 0 and 0.09 or 0.06) * h
	local size = s * k
	local lift = math.max(h, 0) * P.S(3)
	local ix, iy = x - (size - s) / 2, y - (size - s) / 2 - lift

	if app.t == "f" then
		P.DrawFolderIcon(app, ix, iy, size, alpha)
	else
		P.DrawAppIcon(app, ix, iy, size, nil, alpha)
	end

	return ix, iy, size
end

function HOME:DrawApp(app, x, y, m, seed, edit, alpha, h)
	local jx, jy = jiggle(seed, edit)
	h = h or 0

	iconAt(app, x + jx, y + jy, m.icon, h, alpha)

	if P.Prefs.labels and m.label > 0 then
		surface.SetAlphaMultiplier(alpha or 1)
		Draw.TextShadow(MRP.Truncate(app.name, MRP.Font.Micro, m.cw - MRP.S(4)), MRP.Font.Micro,
			x + jx + m.icon / 2, y + jy + m.icon + P.S(4) + math.max(h, 0) * P.S(2),
			MRP.Mix(T.OnWallSoft, T.OnWall, 0.6 + 0.4 * math.max(h, 0)), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		surface.SetAlphaMultiplier(1)
	end
end

 
function HOME:HoverOf(key)
	self.hk = self.hk or {}
	local st = self.hk[key]
	if not st then st = P.SpringAt(0) self.hk[key] = st end

	local target = 0
	if not self.drag and not self.pageDrag and not self.sheet then
		if self.pressKey == key then target = -1
		elseif self.hoverKey == key and not self.edit then target = 1 end
	end

	return P.Spring(st, target, T.Spring)
end

local function inside(r, x, y)
	return r and x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h
end

local function keyOf(r)
	if not r then return nil end
	return r.where == "dock" and ("d" .. r.index) or ("p" .. r.page .. ":" .. r.index)
end

function HOME:DrawWidget(it, x, y, w, h, seed, edit, hov)
	local def = P.Widgets[it.id]
	if not def then return end

	local jx, jy = jiggle(seed, edit * 0.5)
	local pad = P.S(6)
	hov = hov or 0

	 
	local grow = hov * P.S(hov > 0 and 3 or 2)
	x, y, w, h = x + pad + jx - grow, y + pad + jy - grow - math.max(hov, 0) * P.S(2), w - pad * 2 + grow * 2, h - pad * 2 + grow * 2

	P.WidgetCard(x, y, w, h)

	if hov > 0.02 then
		Draw.Outline(x, y, w, h, P.S(T.Card), MRP.S(1.5), MRP.Alpha(T.OnWall, 110 * hov))
	end

	if def.draw then
		local ok, err = pcall(def.draw, x, y, w, h, def.app and self.wdata[def.app], it)
		if not ok then
			ErrorNoHalt("[mrp_phone] widget " .. it.id .. " : " .. tostring(err) .. "\n")
			def.draw = nil
		end
	end

	 
	if edit > 0.01 then
		local s = P.S(22)
		surface.SetAlphaMultiplier(edit)
		Draw.Circle(x + MRP.S(2), y + MRP.S(2), s / 2, MRP.Color.Danger)
		Draw.Box(x + MRP.S(2) - s * 0.25, y + MRP.S(2) - MRP.S(1), s * 0.5, MRP.S(2), MRP.Color.White)
		surface.SetAlphaMultiplier(1)
	end
end

function HOME:Paint(w, h)
	 
	 
	if P.OS and P.OS.LockCovers and P.OS.LockCovers() then return end

	if self.serial ~= P.PrefsSerial and not self.drag and not self.edit then self:Rebuild() end

	local m = self:Metrics()
	self.m = m

	 
	 
	local scroll = self.pageDrag and self.scroll.x or P.Spring(self.scroll, self.page - 1, T.Spring)

	local edit = P.Spring(self.editT, self.edit and 1 or 0, T.Spring)
	local rects = {}

	 
	self.hoverKey = nil
	if self:IsHovered() and not self.folder then
		local mx, my = self:CursorPos()
		self.hoverKey = keyOf(self:HitTest(mx, my))
	end
	self.pressKey = self.press and not self.edit and keyOf(self.press.hit) or nil

	 
	for p, page in ipairs(self.pages) do
		local ox = (p - 1 - scroll) * w

		if ox > -w and ox < w then
			for i, it in ipairs(page) do
				local dragging = self.drag and self.drag.src.where == "page" and self.drag.src.page == p and self.drag.src.index == i

				if not dragging then
					local x, y, iw, ih = itemRect(m, it)
					x = x + ox

					if it.t == "a" or it.t == "f" then
						local app = it.t == "f" and it or P.Apps[it.id]
						if app then
							local ax = x + (iw - m.icon) / 2
							local ay = y + (ih - m.icon - m.label - P.S(4)) / 2
							self:DrawApp(app, ax, ay, m, p * 31 + i, edit, nil, self:HoverOf("p" .. p .. ":" .. i))
							rects[#rects + 1] = { where = "page", page = p, index = i, x = ax, y = ay, w = m.icon, h = m.icon, item = it }
						end
					else
						self:DrawWidget(it, x, y, iw, ih, p * 31 + i, edit, self:HoverOf("p" .. p .. ":" .. i))
						rects[#rects + 1] = { where = "page", page = p, index = i, x = x, y = y, w = iw, h = ih, item = it, widget = true }
					end
				end
			end
		end
	end

	 
	if self.drag and self.drag.target and self.drag.target.where == "page" and self.drag.target.ok then
		local tgt = self.drag.target
		local it = self.drag.item
		local x, y, iw, ih = itemRect(m, { x = tgt.x, y = tgt.y, w = it.w, h = it.h })
		Draw.RoundedBox(x + P.S(4), y + P.S(4), iw - P.S(8), ih - P.S(8), P.S(T.Card), MRP.Alpha(T.OnWall, 26))
	end

	 
	local n = #self.pages
	if n > 1 or self.edit then
		local d = P.S(7)
		local gap = P.S(8)
		local total = n * d + (n - 1) * gap
		local x0 = (w - total) / 2

		for p = 1, n do
			local on = 1 - math.Clamp(math.abs(scroll - (p - 1)), 0, 1)
			Draw.Circle(x0 + (p - 1) * (d + gap) + d / 2, m.dotsY, d / 2 * (1 + on * 0.25),
				MRP.Alpha(T.OnWall, 90 + 165 * on))
		end
	end

	 
	 
	local dockR = P.S(T.ScreenRadius) - m.dockX
	Draw.RoundedBox(m.dockX, m.dockY, m.dockW, m.dockH, dockR, T.Glass)
	Draw.Outline(m.dockX, m.dockY, m.dockW, m.dockH, dockR, MRP.S(1), T.GlassEdge)

	local dockCount = #self.dock
	if self.drag and self.drag.target and self.drag.target.where == "dock" and self.drag.src.where ~= "dock" and #self.dock < P.Limits.Dock then
		dockCount = dockCount + 1
	end

	local slot = 0
	for i, id in ipairs(self.dock) do
		local dragging = self.drag and self.drag.src.where == "dock" and self.drag.src.index == i
		local app = P.Apps[id]

		if app and not dragging then
			slot = slot + 1

			if self.drag and self.drag.target and self.drag.target.where == "dock" and self.drag.target.index == slot
				and self.drag.src.where ~= "dock" and #self.dock < P.Limits.Dock then
				slot = slot + 1
			end

			local x, y = dockSlot(m, slot, math.max(dockCount, 1))
			local jx, jy = jiggle(i * 13, edit)
			iconAt(app, x + jx, y + jy, m.icon, self:HoverOf("d" .. i))
			rects[#rects + 1] = { where = "dock", index = i, x = x, y = y, w = m.icon, h = m.icon, item = { t = "a", id = id } }
		end
	end

	self.rects = rects

	 
	if edit > 0.01 then
		surface.SetAlphaMultiplier(edit)
		local bh = P.S(28)
		local by = P.S(T.StatusBar) + P.S(2) - (1 - edit) * P.S(20)
		local fw = MRP.S(MRP.Space.SM)

		 
		 
		local br = P.S(MRP.Radius.MD)
		local addW = bh
		Draw.RoundedBox(P.S(12), by, addW, bh, br, T.Glass)
		MRP.Icon("plus", P.S(12) + bh * 0.22, by + bh * 0.22, bh * 0.56, T.OnWall)
		self.addRect = { x = P.S(12), y = by, w = addW, h = bh }

		local label = "OK"
		local okW = MRP.TextWidth(label, P.F("title")) + fw * 2.4
		local okX = w - P.S(12) - okW
		Draw.GradientRounded(okX, by, okW, bh, br, P.Accent().grad)
		Draw.Text(label, P.F("title"), okX + okW / 2, by + bh / 2, P.Accent().ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		self.okRect = { x = okX, y = by, w = okW, h = bh }
		surface.SetAlphaMultiplier(1)
	else
		self.addRect, self.okRect = nil, nil
	end

	 
	if self.drag then
		local mx, my = self:CursorPos()
		local d = self.drag
		local lift = P.Spring(d.lift, 1, T.Spring)
		local s = 1 + 0.12 * lift

		if d.item.t == "a" then
			local app = P.Apps[d.item.id]
			if app then
				local size = m.icon * s
				P.DrawAppIcon(app, mx - d.grabX * s, my - d.grabY * s, size)
			end
		elseif d.item.t == "f" then
			P.DrawFolderIcon(d.item, mx - d.grabX * s, my - d.grabY * s, m.icon * s)
		else
			local _, _, iw, ih = itemRect(m, d.item)
			surface.SetAlphaMultiplier(0.92)
			self:DrawWidget(d.item, mx - d.grabX, my - d.grabY, iw, ih, 0, 0)
			surface.SetAlphaMultiplier(1)
		end
	end

	if self.folder then self:PaintFolder(w, h) end
	if self.sheet then self:PaintSheet(w, h) end
end

 
 
 
 
 
 
 
 

function HOME:OpenFolder(page, item)
	self.folder = { page = page, item = item, t = P.SpringAt(0) }
	self.folderPress = nil
	MRP.Play("Open")
end

function HOME:CloseFolder()
	self:EndRename()

	if self.folder and not self.folder.closing then
		self.folder.closing = true
		self.folderPress = nil
		MRP.Play("Close")
	end
end

function HOME:PaintFolder(w, h)
	local f = self.folder
	local t = P.Spring(f.t, f.closing and 0 or 1, T.Spring)

	if f.closing and t < 0.02 then self.folder = nil return end

	local a = math.Clamp(t, 0, 1)
	local m = self.m
	local apps = f.item.apps

	surface.SetAlphaMultiplier(a)
	P.DrawWall(0, 0, w, h, P.Wall(), P.OwnWallURL())
	Draw.Box(0, 0, w, h, T.Scrim)
	surface.SetAlphaMultiplier(1)

	local cols = 3
	local pad = P.S(14)
	local cardW = w - P.S(36)
	local cellW = (cardW - pad * 2) / cols
	local cellH = m.icon + m.label + P.S(14)
	local rows = math.max(1, math.ceil(#apps / cols))
	local cardH = pad * 2 + rows * cellH
	local cardX = (w - cardW) / 2
	local cardY = math.max(P.S(T.StatusBar) + P.S(70), h * 0.42 - cardH / 2) + (1 - a) * P.S(24)
	local r = P.S(T.Card)

	 
	 
	local fh = draw.GetFontHeight(P.F("head"))
	local ty = cardY - P.S(16) - fh
	f.titleRect = nil

	surface.SetAlphaMultiplier(a)
	if not IsValid(self.nameEntry) then
		Draw.TextShadow(f.item.name, P.F("head"), w / 2, cardY - P.S(16), T.OnWall, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

		if self.edit then
			local tw = MRP.TextWidth(f.item.name, P.F("head"))
			local is = fh * 0.62
			MRP.Icon("edit", w / 2 + tw / 2 + P.S(8), ty + (fh - is) / 2, is, T.OnWallSoft)
			f.titleRect = { x = w / 2 - tw / 2 - P.S(8), y = ty - P.S(4), w = tw + is + P.S(24), h = fh + P.S(8) }
		end
	end
	f.nameY, f.nameH = ty - P.S(4), fh + P.S(8)
	if self.edit then
		Draw.TextShadow("Touchez le nom pour le changer, une application pour la sortir", P.F("caption"), w / 2, cardY + cardH + P.S(14), T.OnWallSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
	Draw.RoundedBox(cardX, cardY, cardW, cardH, r, T.Glass)
	Draw.Outline(cardX, cardY, cardW, cardH, r, MRP.S(1), T.GlassEdge)
	surface.SetAlphaMultiplier(1)

	local hover
	if self:IsHovered() and not f.closing then
		local mx, my = self:CursorPos()
		for i, rr in pairs(f.rects or {}) do
			if inside(rr, mx, my) then hover = i end
		end
	end

	local edit = self.edit and 1 or 0
	f.rects = {}
	f.card = { x = cardX, y = cardY, w = cardW, h = cardH }

	for i, id in ipairs(apps) do
		local app = P.Apps[id]
		if app then
			local cx, cy = (i - 1) % cols, math.floor((i - 1) / cols)
			local x = cardX + pad + cx * cellW + (cellW - m.icon) / 2
			local y = cardY + pad + cy * cellH + P.S(4)

			self.hk = self.hk or {}
			local st = self.hk["f:" .. i] or P.SpringAt(0)
			self.hk["f:" .. i] = st
			local target = (self.folderPress == i and -1) or (hover == i and 1) or 0
			local hv = P.Spring(st, target, T.Spring)

			self:DrawApp(app, x, y, m, 900 + i, edit, a, hv)
			f.rects[i] = { x = x, y = y, w = m.icon, h = m.icon, id = id }

			 
			if self.edit then
				local bs = P.S(20)
				surface.SetAlphaMultiplier(a)
				Draw.Circle(x + MRP.S(2), y + MRP.S(2), bs / 2, MRP.Color.Danger)
				Draw.Box(x + MRP.S(2) - bs * 0.25, y + MRP.S(2) - MRP.S(1), bs * 0.5, MRP.S(2), MRP.Color.White)
				surface.SetAlphaMultiplier(1)
			end
		end
	end
end






function HOME:StartRename()
	local f = self.folder
	if not f or IsValid(self.nameEntry) then return end

	local w = self:GetWide()
	local e = vgui.Create("MRPTextEntry", self)
	e:SetSize(w - P.S(60), math.max(f.nameH or P.S(36), P.S(36)))
	e:SetPos(P.S(30), (f.nameY or P.S(120)) + ((f.nameH or 0) - e:GetTall()) / 2)
	e:SetValue(f.item.name)
	e:SetMaximumCharCount(P.Limits.FolderName)
	e.OnEnter = function() self:EndRename() end
	e.OnLoseFocus = function() self:EndRename() end

	self.nameEntry = e
	e:RequestFocus()
	MRP.Play("Select")
end

function HOME:EndRename()
	local e = self.nameEntry
	if not IsValid(e) then return end
	self.nameEntry = nil

	local f = self.folder
	if f then
		local name = P.CleanFolderName(e:GetValue() or "")
		if name ~= f.item.name then
			f.item.name = name
			self:Save()
		end
	end

	e:Remove()
end

 
local function freeCell(page, grid)
	for y = 1, grid.rows do
		for x = 1, grid.cols do
			local taken = false
			for _, it in ipairs(page) do
				if x >= it.x and x < it.x + (it.w or 1) and y >= it.y and y < it.y + (it.h or 1) then taken = true break end
			end
			if not taken then return x, y end
		end
	end
end

 
function HOME:TakeOut(index)
	local f = self.folder
	local item = f.item
	local id = item.apps[index]
	if not id then return end

	local grid = P.Grid()
	local where, x, y

	for p = self.page, P.Limits.Pages do
		self.pages[p] = self.pages[p] or {}
		x, y = freeCell(self.pages[p], grid)
		if x then where = p break end
	end

	if not where then
		MRP.Play("Warning")
		return P.OS.Toast("Plus de place sur l'accueil.", "warning")
	end

	table.remove(item.apps, index)
	table.insert(self.pages[where], { t = "a", id = id, x = x, y = y })

	 
	 
	if #item.apps <= 1 then
		local page = self.pages[f.page] or {}
		for i, it in ipairs(page) do
			if it == item then
				if item.apps[1] then
					page[i] = { t = "a", id = item.apps[1], x = item.x, y = item.y }
				else
					table.remove(page, i)
				end
				break
			end
		end
		self:CloseFolder()
	end

	MRP.Play("Select")
	self:Save()
end

 
function HOME:NewFolderId()
	local used = P.FoldersOf(self.pages)
	local n = 1
	while used["f" .. n] do n = n + 1 end
	return "f" .. n
end

 
 
 

function HOME:SheetEntries()
	local list = {}
	local grid = P.Grid()

	for _, def in ipairs(P.WidgetList) do
		if not def.app or P.CanUseApp(LocalPlayer(), def.app) then
			for _, s in ipairs(def.sizes) do
				if s[1] <= grid.cols and s[2] <= grid.rows then
					list[#list + 1] = { def = def, w = s[1], h = s[2] }
				end
			end
		end
	end

	return list
end

function HOME:PaintSheet(w, h)
	local t = P.Spring(self.sheet.t, self.sheet.closing and 0 or 1, T.Spring)

	if self.sheet.closing and t < 0.02 then self.sheet = nil return end

	 
	 

	local entries = self:SheetEntries()
	local rowH = P.S(T.Row)
	local sh = P.S(64) + #entries * rowH + P.S(T.HomeBar)
	local y = h - sh * t

	local sr = P.S(T.Card)
	Draw.RoundedBoxEx(0, y, w, sh + P.S(40), sr, sr, 0, 0, MRP.Color.Base)
	Draw.RoundedBox(w / 2 - P.S(20), y + P.S(8), P.S(40), P.S(5), P.S(5) / 2, MRP.Color.BorderStrong)
	Draw.Text("Ajouter un widget", P.F("head"), P.S(T.Pad), y + P.S(22), MRP.Color.Text)

	self.sheet.rows = {}
	local ry = y + P.S(58)
	local mx, my = self:CursorPos()

	for _, e in ipairs(entries) do
		local hover = mx >= 0 and mx <= w and my >= ry and my < ry + rowH
		if hover then Draw.Box(0, ry, w, rowH, MRP.Color.HoverWash) end

		local s = P.S(30)
		P.WidgetCard(P.S(T.Pad), ry + (rowH - s) / 2, s * (e.w / e.h), s)

		local tx = P.S(T.Pad) + s * 2.2 + MRP.S(MRP.Space.SM)
		Draw.Text(e.def.name, P.F("title"), tx, ry + rowH / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local size = e.w .. " × " .. e.h
		if e.def.vip then size = (P.VIP and "VIP, " or "Réservé VIP, ") .. size end
		Draw.Text(size, P.F("sub"), w - P.S(T.Pad), ry + rowH / 2, e.def.vip and not P.VIP and MRP.Color.TextDisabled or MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		self.sheet.rows[#self.sheet.rows + 1] = { y = ry, h = rowH, entry = e }
		ry = ry + rowH
	end

	self.sheet.top = y
end

 
function HOME:AddWidget(e)
	local grid = P.Grid()

	if e.def.vip and not P.VIP then
		MRP.Play("Warning")
		if P.OS then P.OS.Toast("Réservé aux rangs VIP.", "warning") end
		return false
	end

	local function free(page, x, y, w, h)
		if x + w - 1 > grid.cols or y + h - 1 > grid.rows then return false end
		for _, it in ipairs(page) do
			local ax, ay, aw, ah = it.x, it.y, it.w or 1, it.h or 1
			if x < ax + aw and ax < x + w and y < ay + ah and ay < y + h then return false end
		end
		return true
	end

	for p = self.page, P.Limits.Pages do
		self.pages[p] = self.pages[p] or {}

		for y = 1, grid.rows do
			for x = 1, grid.cols do
				if free(self.pages[p], x, y, e.w, e.h) then
					table.insert(self.pages[p], { t = "w", id = e.def.id, x = x, y = y, w = e.w, h = e.h })
					self.page = p
					MRP.Play("Success")
					return true
				end
			end
		end
	end

	MRP.Play("Warning")
	P.OS.Toast("Plus de place pour ce widget.", "warning")
	return false
end

 
 
 

function HOME:StartDrag(rect)
	local mx, my = self:CursorPos()
	local item = rect.item

	self.drag = {
		src = { where = rect.where, page = rect.page, index = rect.index },
		item = table.Copy(item),
		grabX = mx - rect.x, grabY = my - rect.y,
		lift = P.SpringAt(0),
		edgeSince = nil,
	}

	MRP.Play("Select")
end

 
 
function HOME:DropTarget()
	local m = self.m
	if not m then return nil end

	local d = self.drag
	local mx, my = self:CursorPos()

	 
	if my >= m.dockY - P.S(6) and d.item.t == "a" then
		local n = #self.dock + ((d.src.where ~= "dock" and #self.dock < P.Limits.Dock) and 1 or 0)
		local slotW = m.dockW / math.max(n, 1)
		local i = math.Clamp(math.floor((mx - m.dockX) / slotW) + 1, 1, math.max(n, 1))

		return { where = "dock", index = i, ok = true }
	end

	local cx, cy

	if d.item.t == "a" then
		cx = math.floor((mx - m.padX) / m.cw) + 1
		cy = math.floor((my - m.top) / m.ch) + 1
	else
		cx = math.floor((mx - d.grabX + m.cw / 2 - m.padX) / m.cw) + 1
		cy = math.floor((my - d.grabY + m.ch / 2 - m.top) / m.ch) + 1
	end

	local w, h = d.item.w or 1, d.item.h or 1
	local grid = m.grid

	if cx < 1 or cy < 1 or cx + w - 1 > grid.cols or cy + h - 1 > grid.rows then
		return { where = "page", page = self.page, x = cx, y = cy, ok = false }
	end

	 
	local page = self.pages[self.page] or {}
	local hits = {}

	for i, it in ipairs(page) do
		local self_ = d.src.where == "page" and d.src.page == self.page and d.src.index == i

		if not self_ then
			local ax, ay, aw, ah = it.x, it.y, it.w or 1, it.h or 1
			if cx < ax + aw and ax < cx + w and cy < ay + ah and ay < cy + h then hits[#hits + 1] = i end
		end
	end

	if #hits == 0 then return { where = "page", page = self.page, x = cx, y = cy, ok = true } end

	local other = #hits == 1 and page[hits[1]]

	if other and d.item.t == "a" then
		 
		if other.t == "f" then
			return { where = "page", page = self.page, x = cx, y = cy, ok = #other.apps < P.Limits.Folder, into = true }
		end

		 
		 
		if other.t == "a" then
			local ox, oy, ow, oh = itemRect(m, other)
			local dist = math.max(math.abs(mx - (ox + ow / 2)), math.abs(my - (oy + oh / 2)))
			local merge = dist < m.icon * 0.32

			return { where = "page", page = self.page, x = cx, y = cy, ok = true, swap = not merge and hits[1] or nil, merge = merge }
		end
	end

	 
	if other and d.item.t == "f" and other.t ~= "w" then
		return { where = "page", page = self.page, x = cx, y = cy, ok = true, swap = hits[1] }
	end

	return { where = "page", page = self.page, x = cx, y = cy, ok = false }
end

function HOME:Drop()
	local d = self.drag
	self.drag = nil

	local tgt = d.target
	if not tgt or not tgt.ok then MRP.Play("Close") return end

	local src = d.src
	local item = d.item

	 
	local origin

	if src.where == "page" then
		origin = table.remove(self.pages[src.page], src.index)
	else
		table.remove(self.dock, src.index)
	end

	if tgt.where == "dock" then
		if #self.dock < P.Limits.Dock then
			table.insert(self.dock, math.Clamp(tgt.index, 1, #self.dock + 1), item.id)
		else
			 
			local idx = math.Clamp(tgt.index, 1, #self.dock)
			local out = self.dock[idx]
			self.dock[idx] = item.id

			if origin then
				table.insert(self.pages[src.page], { t = "a", id = out, x = origin.x, y = origin.y })
			end
		end
	elseif tgt.into or tgt.merge then
		local page = self.pages[tgt.page]
		local other
		for _, it in ipairs(page) do
			if it.t ~= "w" and it.x == tgt.x and it.y == tgt.y then other = it end
		end

		if other and other.t == "f" then
			table.insert(other.apps, item.id)
		elseif other and other.t == "a" then
			 
			local a, b = P.Apps[other.id], P.Apps[item.id]
			local def = a and b and a.folder and a.folder == b.folder and P.FolderDefs[a.folder]

			for i, it in ipairs(page) do
				if it == other then
					page[i] = { t = "f", id = self:NewFolderId(), name = def and def.name or "Dossier",
						apps = { other.id, item.id }, x = other.x, y = other.y }

					 
					self.renameNext = { page = tgt.page, item = page[i] }
					break
				end
			end
		end
	else
		local page = self.pages[tgt.page]

		if tgt.swap then
			 
			local other
			for _, it in ipairs(page) do
				if it.t ~= "w" and it.x == tgt.x and it.y == tgt.y then other = it end
			end

			if other then
				if src.where == "page" then
					other.x, other.y = origin.x, origin.y

					if src.page ~= tgt.page then
						for i, it in ipairs(page) do
							if it == other then table.remove(page, i) break end
						end
						table.insert(self.pages[src.page], other)
					end
				else
					 
					for i, it in ipairs(page) do
						if it == other then table.remove(page, i) break end
					end
					table.insert(self.dock, math.Clamp(src.index, 1, #self.dock + 1), other.id)
				end
			end
		end

		item.x, item.y = tgt.x, tgt.y
		table.insert(page, item)
	end

	MRP.Play("Select")
	self:Save()

	if self.renameNext then
		local r = self.renameNext
		self.renameNext = nil
		self:OpenFolder(r.page, r.item)
		self.folder.renameSoon = true
	end
end

 
 
 

function HOME:HitTest(x, y)
	for i = #self.rects, 1, -1 do
		local r = self.rects[i]
		if inside(r, x, y) then return r end
	end
end

function HOME:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local mx, my = self:CursorPos()

	if self.sheet then
		if my < (self.sheet.top or 0) then
			self.sheet.closing = true
			return
		end

		for _, row in ipairs(self.sheet.rows or {}) do
			if my >= row.y and my < row.y + row.h then
				self:AddWidget(row.entry)
				self.sheet.closing = true
				return
			end
		end

		return
	end

	if self.folder then
		local f = self.folder
		if f.closing then return end

		if IsValid(self.nameEntry) then return self:EndRename() end
		if self.edit and inside(f.titleRect, mx, my) then return self:StartRename() end

		for i, r in pairs(f.rects or {}) do
			if inside(r, mx, my) then self.folderPress = i return end
		end

		 
		if not inside(f.card, mx, my) then self:CloseFolder() end
		return
	end

	if self.edit then
		if inside(self.okRect, mx, my) then return self:SetEdit(false) end

		if inside(self.addRect, mx, my) then
			MRP.Play("Open")
			self.sheet = { t = P.SpringAt(0) }
			return
		end
	end

	self.press = { x = mx, y = my, t = RealTime(), hit = self:HitTest(mx, my), scroll = self.scroll.x }
	self:MouseCapture(true)
end

function HOME:OnMouseReleased(code)
	if code ~= MOUSE_LEFT then return end

	self:MouseCapture(false)

	if self.folder and self.folderPress then
		local i = self.folderPress
		self.folderPress = nil

		local f = self.folder
		local r = f.rects and f.rects[i]
		local mx, my = self:CursorPos()
		if not r or not inside(r, mx, my) then return end

		if self.edit then return self:TakeOut(i) end

		if P.Apps[r.id] then
			 
			 
			self.folder = nil
			P.OS.OpenApp(r.id, { x = r.x, y = r.y, w = r.w, h = r.h })
		end
		return
	end

	local press = self.press
	self.press = nil
	if not press then return end

	if self.drag then return self:Drop() end

	if self.pageDrag then
		self.pageDrag = false

		local mx = self:CursorPos()
		local dx = mx - press.x
		local w = self:GetWide()
		local target = self.page

		 
		if dx < -w * 0.18 or self.scroll.v > 2.2 then target = self.page + 1 end
		if dx > w * 0.18 or self.scroll.v < -2.2 then target = self.page - 1 end

		local max = #self.pages
		if self.edit and target > max and max < P.Limits.Pages and #self.pages[max] > 0 then
			self.pages[max + 1] = {}
			max = max + 1
		end

		self.page = math.Clamp(target, 1, max)
		return
	end

	local mx, my = self:CursorPos()
	local hit = press.hit

	if self.edit then
		 
		if hit and hit.widget then
			local s = P.S(22)
			if math.abs(mx - hit.x - P.S(6)) < s and math.abs(my - hit.y - P.S(6)) < s then
				table.remove(self.pages[hit.page], hit.index)
				MRP.Play("ToggleOff")
				return
			end
		end

		 
		if hit and hit.item.t == "f" then return self:OpenFolder(hit.page, hit.item) end

		 
		if not hit then self:SetEdit(false) end
		return
	end

	if hit and hit.item.t == "f" then return self:OpenFolder(hit.page, hit.item) end

	if hit then
		local id = hit.item.t == "a" and hit.item.id or (P.Widgets[hit.item.id] and P.Widgets[hit.item.id].app)

		if id and P.Apps[id] then
			P.OS.OpenApp(id, { x = hit.x, y = hit.y, w = hit.w, h = hit.h })
		end
	end
end

function HOME:Think()
	 
	 
	local f = self.folder
	if f and f.renameSoon and f.nameY and not f.closing then
		f.renameSoon = nil
		self:StartRename()
	end

	 
	if not self.edit and not self.drag then
		self.sigNext = self.sigNext or 0
		if RealTime() > self.sigNext then
			self.sigNext = RealTime() + 1
			local sig = self:Signature()
			if sig ~= self.signature then self:Rebuild() end
		end
	end

	self:RefreshWidgets()

	local press = self.press
	if not press then return end

	local mx, my = self:CursorPos()
	local dx, dy = mx - press.x, my - press.y
	local moved = math.abs(dx) > MRP.S(8) or math.abs(dy) > MRP.S(8)

	if not self.drag and not self.pageDrag then
		if self.edit and press.hit and moved then
			self:StartDrag(press.hit)
		elseif not self.edit and press.hit and not moved and RealTime() - press.t > T.LongPress then
			self:SetEdit(true)
			self:StartDrag(press.hit)
		elseif math.abs(dx) > MRP.S(10) and math.abs(dx) > math.abs(dy) and not (self.edit and press.hit) then
			self.pageDrag = true
		end
	end

	if self.pageDrag then
		local w = self:GetWide()
		local raw = press.scroll - dx / w
		local max = #self.pages - 1

		 
		if raw < 0 then raw = raw * 0.3 end
		if raw > max then raw = max + (raw - max) * 0.3 end

		local prev = self.scroll.x
		self.scroll.x = raw
		self.scroll.v = (raw - prev) / math.max(FrameTime(), 0.001)
	end

	if self.drag then
		self.drag.target = self:DropTarget()

		 
		local w = self:GetWide()
		local edge = MRP.S(18)
		local dir = (mx < edge and -1) or (mx > w - edge and 1) or 0

		if dir ~= 0 then
			self.drag.edgeSince = self.drag.edgeSince or RealTime()

			if RealTime() - self.drag.edgeSince > T.EdgeFlip then
				self.drag.edgeSince = RealTime()
				local target = self.page + dir

				if target > #self.pages and #self.pages < P.Limits.Pages then
					self.pages[#self.pages + 1] = {}
				end

				if target >= 1 and target <= #self.pages then
					self.page = target
					MRP.Play("Tab")
				end
			end
		else
			self.drag.edgeSince = nil
		end
	end
end





function HOME:RefreshWidgets()
	if not P.OS or not P.OS.HomeVisible() then return end

	local page = self.pages[self.page]
	if not page then return end

	local now = RealTime()

	for _, it in ipairs(page) do
		local def = it.t == "w" and P.Widgets[it.id]

		if def and def.app and P.CanUseApp(LocalPlayer(), def.app) and now >= (self.wnext[def.app] or 0) then
			self.wnext[def.app] = now + (def.interval or 15)

			P.Request(def.app, "fetch", { widget = true }, function(ok, _, data)
				if ok and IsValid(self) then self.wdata[def.app] = data end
			end)
		end
	end
end

 
function HOME:RectOf(id)
	for _, r in ipairs(self.rects) do
		if r.item.t == "a" and r.item.id == id then return r end
		if r.item.t == "f" and table.HasValue(r.item.apps, id) then return r end
	end
end

vgui.Register("MRPPhoneHome", HOME, "Panel")

