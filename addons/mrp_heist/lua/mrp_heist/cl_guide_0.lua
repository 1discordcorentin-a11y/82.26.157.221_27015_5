-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/cl_guide.lua


























MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

local frame

local function play(name)
	local me = LocalPlayer()
	if IsValid(me) and me.EmitSound then me:EmitSound(name) end
end

local function pageText(page)
	local t = page.text

	if isfunction(t) then
		local ok, res = pcall(t)
		t = ok and res or ""
	end

	return t or ""
end

local function S(px) return MRP.S(px) end

 
 
 

 
local function buildEntries()
	local out = {}

	for _, chapter in ipairs(H.GuideChapterList()) do
		for i, page in ipairs(chapter.pages) do
			out[#out + 1] = { chapter = chapter, page = page, n = i, first = i == 1 }
		end
	end

	return out
end

local function firstOf(entries, chapterId)
	for i, e in ipairs(entries) do
		if e.chapter.id == chapterId then return i end
	end

	return nil
end

 
 
 

local function box(x, y, w, h, col)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	surface.DrawRect(math.floor(x), math.floor(y), math.ceil(w), math.ceil(h))
end






local function paper(x, y, w, h, side)
	local B = MRP.Book

	box(x, y, w, h, B.Page)

	local band = S(B.GutterBand)

	for i, col in ipairs(B.Gutter) do
		local bw = band * (#B.Gutter - i + 1) / #B.Gutter * 1.4

		if side == 1 then
			box(x + w - bw, y, bw, h, col)
		else
			box(x, y, bw, h, col)
		end
	end
end

 
local function rules(x, y, w, h, top, gap, marginX)
	local B = MRP.Book

	surface.SetDrawColor(B.Rule.r, B.Rule.g, B.Rule.b, 255)

	local ly = top

	while ly < y + h - S(B.PagePad) * 0.6 do
		surface.DrawRect(x + S(B.GutterBand) * 1.6, math.floor(ly), w - S(B.GutterBand) * 2.2, 1)
		ly = ly + gap
	end

	if marginX then
		surface.SetDrawColor(B.Margin.r, B.Margin.g, B.Margin.b, 255)
		surface.DrawRect(math.floor(marginX), y, math.max(1, S(1.5)), h)
	end
end

 
local function corner(x, y, side, hot)
	local B = MRP.Book
	local c = S(B.Corner) * (hot and 1.25 or 1)

	 
	local fold

	if side == 1 then
		fold = { { x = x - c, y = y }, { x = x, y = y - c }, { x = x - c, y = y - c } }
	else
		fold = { { x = x, y = y - c }, { x = x + c, y = y }, { x = x + c, y = y - c } }
	end

	 
	 
	draw.NoTexture()

	local under = side == 1 and { { x = x - c, y = y }, { x = x, y = y }, { x = x, y = y - c } }
		or { { x = x, y = y }, { x = x + c, y = y }, { x = x, y = y - c } }

	surface.SetDrawColor(B.PageBlock.r, B.PageBlock.g, B.PageBlock.b, 255)
	surface.DrawPoly(under)

	local col = hot and B.Hover or B.PageAged
	surface.SetDrawColor(col.r, col.g, col.b, 255)
	surface.DrawPoly(fold)
end

local function drawText(text, font, x, y, col, align)
	draw.SimpleText(text, font, x, y, col, align or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

 
 
 

local imgCache = {}

local function illustration(name)
	if not name then return nil end

	local m = imgCache[name]

	if m == nil then
		m = Material(H.GuideImages .. name, "smooth mips")
		if not m or m:IsError() then m = false end
		imgCache[name] = m
	end

	return m or nil
end





local function paintLeft(book, entry, x, y, w, h, number)
	local B = MRP.Book
	local pad = S(B.PagePad)

	paper(x, y, w, h, 1)

	if not entry then return end

	drawText(MRP.Upper(entry.chapter.title), MRP.Font.Micro, x + pad, y + pad * 0.55, B.InkFaint)

	local capH = S(40)
	local ix, iy = x + pad, y + pad * 1.15
	local iw, ih = w - pad * 2, h - pad * 2.1 - capH
	local mat = illustration(entry.page.image)

	if mat then
		 
		local ratio = mat:Width() / math.max(1, mat:Height())
		local dw, dh = iw, iw / ratio

		if dh > ih then dh, dw = ih, ih * ratio end

		local dx, dy = ix + (iw - dw) / 2, iy + (ih - dh) / 2

		 
		render.OverrideBlend(true, BLEND_DST_COLOR, BLEND_ZERO, BLENDFUNC_ADD)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(mat)
			surface.DrawTexturedRect(dx, dy, dw, dh)
		render.OverrideBlend(false)
	end

	local caption = "- " .. (entry.page.title or "")
	drawText(caption, MRP.Font.Small, x + w / 2, y + h - pad - capH * 0.75, B.InkSoft, TEXT_ALIGN_CENTER)

	drawText(tostring(number), MRP.Font.Micro, x + pad, y + h - pad * 0.7, B.InkFaint)

	if book.index > 1 and not book.turn then corner(x, y + h, -1, book.hot == "left") end
end

 
local function layoutText(book, entry, w)
	local key = entry.chapter.id .. "/" .. entry.n .. "/" .. math.floor(w)
	local cache = book.layout[key]
	if cache then return cache end

	local B = MRP.Book
	local text = pageText(entry.page)
	local avail = book.textH

	local out

	for _, try in ipairs({ { font = MRP.Font.Body, gap = S(B.RuleGap) }, { font = MRP.Font.Small, gap = S(B.RuleGap) * 0.86 } }) do
		local lines = MRP.WrapText(text, try.font, w)
		out = { font = try.font, gap = try.gap, lines = lines }

		if #lines * try.gap <= avail then break end
	end

	book.layout[key] = out

	return out
end





local function paintRight(book, entry, x, y, w, h, number)
	local B = MRP.Book
	local pad = S(B.PagePad)

	paper(x, y, w, h, -1)

	if not entry then return end

	local titleY = y + pad * 1.15
	local textTop = titleY + S(B.RuleGap) * 2
	local textX = x + pad
	local textW = w - pad * 2

	book.textH = y + h - pad * 1.2 - textTop

	local L = layoutText(book, entry, textW)

	 
	 
	local lineH = draw.GetFontHeight and draw.GetFontHeight(L.font) or S(20)
	local firstRule = textTop + L.gap - math.max(0, (L.gap - lineH) * 0.35)

	rules(x, y, w, h, firstRule, L.gap, x + pad * 0.62)

	drawText("Carnet du braqueur", MRP.Font.Micro, x + w - pad, y + pad * 0.55, B.InkFaint, TEXT_ALIGN_RIGHT)

	drawText(entry.page.title or "", MRP.Font.H2, textX, titleY, B.Ink)

	for i, line in ipairs(L.lines) do
		drawText(line, L.font, textX, firstRule - lineH - S(2) + (i - 1) * L.gap, B.InkSoft)
	end

	drawText(tostring(number), MRP.Font.Micro, x + w - pad, y + h - pad * 0.7, B.InkFaint, TEXT_ALIGN_RIGHT)

	if book.index < #book.entries and not book.turn then corner(x + w, y + h, 1, book.hot == "right") end
end

 
 
 

local PANEL = {}

function PANEL:Init()
	self:SetPos(0, 0)
	self:SetSize(ScrW(), ScrH())
	self:SetMouseInputEnabled(true)
	self:SetKeyboardInputEnabled(true)

	self.entries = buildEntries()
	self.index = 1
	self.layout = {}
	self.opening = 0
	self.textH = S(500)
end

 
function PANEL:PerformLayout(w, h)
	local B = MRP.Book

	local bw, bh = S(B.Width), S(B.Height)
	local extraTop, extraBottom = S(B.TabHeight + 6), S(B.RibbonDrop)

	 
	local k = math.min(1, w * 0.94 / bw, h * 0.94 / (bh + extraTop + extraBottom))

	bw, bh = bw * k, bh * k

	local bx = (w - bw) / 2
	local by = (h - bh - extraTop * k - extraBottom * k) / 2 + extraTop * k

	local pad = S(B.CoverPad) * k
	local spine = S(B.Spine) * k
	local block = S(B.BlockStep) * B.BlockCount * k
	local pw = (bw - pad * 2 - spine) / 2 - block
	local ph = bh - pad * 2 - block

	self.k = k
	self.cover = { x = bx, y = by, w = bw, h = bh }
	self.left = { x = bx + pad + block, y = by + pad, w = pw, h = ph }
	self.right = { x = bx + bw / 2 + spine / 2, y = by + pad, w = pw, h = ph }
	self.spineX = bx + bw / 2

	 
	self.tabs = {}

	local tx = self.right.x + S(16) * k
	local th = S(B.TabHeight) * k

	for _, c in ipairs(H.GuideChapterList()) do
		surface.SetFont(MRP.Font.SmallStrong)
		local tw = select(1, surface.GetTextSize(c.title)) + S(56) * k

		self.tabs[#self.tabs + 1] = { id = c.id, title = c.title, icon = c.icon or "info", x = tx, y = by - th, w = tw, h = th }
		tx = tx + tw + S(B.TabGap) * k
	end
end

 
 
 

function PANEL:GoTo(index)
	index = math.Clamp(index, 1, #self.entries)

	if index == self.index then return end

	 
	if self.turn then self.index = self.turn.to self.turn = nil end

	if index == self.index then return end

	self.turn = { from = self.index, to = index, dir = index > self.index and 1 or -1, start = RealTime() }
	self.index = index

	play("MRPHeist.PageTurn")
end

function PANEL:Turn(delta) self:GoTo(self.index + delta) end

function PANEL:OpenChapter(id)
	local i = firstOf(self.entries, id)
	if i then self:GoTo(i) end
end

function PANEL:CurrentChapter()
	local e = self.entries[self.turn and self.turn.to or self.index]

	return e and e.chapter.id
end

 
 
 

local function inside(r, x, y)
	return r and x >= r.x and x <= r.x + r.w and y >= r.y and y <= r.y + r.h
end

function PANEL:HitTest(mx, my)
	for _, t in ipairs(self.tabs or {}) do
		if inside(t, mx, my) then return "tab", t end
	end

	if inside(self.right, mx, my) then return "right" end
	if inside(self.left, mx, my) then return "left" end
	if inside(self.cover, mx, my) then return "cover" end

	return nil
end

function PANEL:Think()
	if self.closing then return end

	local mx, my = self:CursorPos()
	local what, tab = self:HitTest(mx, my)

	if what == "right" and self.index >= #self.entries then what = nil end
	if what == "left" and self.index <= 1 then what = nil end

	self.hot = what
	self.hotTab = tab and tab.id or nil

	self:SetCursor((what == "right" or what == "left" or (what == "tab" and tab.id ~= self:CurrentChapter())) and "hand" or "arrow")

	if self.turn and RealTime() - self.turn.start >= MRP.Book.Turn then self.turn = nil end
end

function PANEL:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local mx, my = self:CursorPos()
	local what, tab = self:HitTest(mx, my)

	if what == "tab" then
		if tab.id ~= self:CurrentChapter() then self:OpenChapter(tab.id) end
	elseif what == "right" then
		self:Turn(1)
	elseif what == "left" then
		self:Turn(-1)
	elseif what == nil then
		 
		self:Close()
	end
end

function PANEL:OnMouseWheeled(delta)
	self:Turn(delta < 0 and 1 or -1)
	return true
end

function PANEL:OnKeyCodePressed(key)
	if key == KEY_RIGHT or key == KEY_D then self:Turn(1) return true end
	if key == KEY_LEFT or key == KEY_A or key == KEY_Q then self:Turn(-1) return true end
	if key == KEY_ESCAPE or key == KEY_E then self:Close() return true end
end

 
 
 

function PANEL:Open()
	self:MakePopup()
	self.opening = 0

	MRP.Tween(MRP.Duration.Slow, MRP.Ease.OutExpo, function(v)
		if IsValid(self) then self.opening = v end
	end, nil, self)

	play("MRPHeist.BookOpen")
end

function PANEL:Close()
	if self.closing then return end

	self.closing = true
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)

	play("MRPHeist.BookClose")

	MRP.Tween(MRP.Duration.Fast, MRP.Ease.OutQuad, function(v)
		if IsValid(self) then self.opening = 1 - v end
	end, function()
		if IsValid(self) then self:Remove() end
	end, self)
end

 
 
 

local function paintCover(self)
	local B = MRP.Book
	local c = self.cover
	local k = self.k
	local r = S(MRP.Radius.LG) * k

	MRP.Draw.RoundedBox(c.x, c.y, c.w, c.h, r, B.Cover)

	 
	local inset = S(8) * k
	local dash, gap = S(7) * k, S(6) * k
	local t = math.max(1, S(1.5) * k)

	surface.SetDrawColor(B.Stitch.r, B.Stitch.g, B.Stitch.b, 255)

	for sx = c.x + inset, c.x + c.w - inset - dash, dash + gap do
		surface.DrawRect(sx, c.y + inset, dash, t)
		surface.DrawRect(sx, c.y + c.h - inset - t, dash, t)
	end

	for sy = c.y + inset, c.y + c.h - inset - dash, dash + gap do
		surface.DrawRect(c.x + inset, sy, t, dash)
		surface.DrawRect(c.x + c.w - inset - t, sy, t, dash)
	end

	 
	local spine = S(B.Spine) * k
	box(self.spineX - spine / 2, c.y, spine, c.h, B.CoverEdge)
end

 
local function paintBlock(self)
	local B = MRP.Book
	local step = S(B.BlockStep) * self.k

	for i = B.BlockCount, 1, -1 do
		local o = step * i
		local col = i % 2 == 0 and B.PageBlock or B.PageAged

		box(self.left.x - o, self.left.y + o * 0.6, self.left.w, self.left.h, col)
		box(self.right.x + o, self.right.y + o * 0.6, self.right.w, self.right.h, col)
	end
end

local function paintTabs(self)
	local B = MRP.Book
	local current = self:CurrentChapter()
	local r = S(MRP.Radius.SM) * self.k

	for _, t in ipairs(self.tabs) do
		local active = t.id == current
		local hot = self.hotTab == t.id and not active

		 
		 
		local y = active and t.y or t.y + S(6) * self.k
		local h = active and (self.right.y - t.y) or (t.h - S(6) * self.k)
		local col = active and B.Page or (hot and B.Page or B.PageAged)

		MRP.Draw.RoundedBoxEx(t.x, y, t.w, h, r, r, 0, 0, col)

		 
		local ink = active and B.Ink or (hot and B.Hover or B.InkSoft)
		local icon = S(18) * self.k
		local cx = t.x + S(16) * self.k
		local cy = t.y + S(6) * self.k + (t.h - S(6) * self.k) / 2
		local fh = draw.GetFontHeight and draw.GetFontHeight(MRP.Font.SmallStrong) or S(18)

		MRP.Icon(t.icon, cx, cy - icon / 2, icon, ink)
		drawText(t.title, MRP.Font.SmallStrong, cx + icon + S(8) * self.k, cy - fh / 2, ink)
	end
end

 
local function paintRibbon(self)
	local B = MRP.Book
	local k = self.k
	local rw = S(B.Ribbon) * k
	 
	local x = self.spineX - rw / 2
	local y0 = self.cover.y - S(4) * k
	local y1 = self.cover.y + self.cover.h + S(B.RibbonDrop) * k
	local notch = rw * 0.6

	local clipped = DisableClipping(true)

	MRP.Draw.GradientBox(x, y0, rw, y1 - y0 - notch, MRP.Grad.Brand, 90)

	 
	draw.NoTexture()
	local col = MRP.Brand.Coral
	surface.SetDrawColor(col.r, col.g, col.b, 255)
	surface.DrawPoly({ { x = x, y = y1 - notch }, { x = x + rw / 2, y = y1 - notch * 0.2 }, { x = x, y = y1 } })
	surface.DrawPoly({ { x = x + rw / 2, y = y1 - notch * 0.2 }, { x = x + rw, y = y1 - notch }, { x = x + rw, y = y1 } })

	DisableClipping(clipped)
end









local function paintTurn(self, t)
	local turn = self.turn
	local B = MRP.Book
	local L, R = self.left, self.right
	local fromE, toE = self.entries[turn.from], self.entries[turn.to]
	local nFrom, nTo = turn.from * 2, turn.to * 2

	local e = MRP.Ease and MRP.Ease.InOutQuad and MRP.Ease.InOutQuad(t) or t
	local first = e < 0.5
	local f = first and (1 - e * 2) or ((e - 0.5) * 2)    

	 
	if turn.dir == 1 then
		paintLeft(self, fromE, L.x, L.y, L.w, L.h, nFrom)
		paintRight(self, toE, R.x, R.y, R.w, R.h, nTo + 1)
	else
		paintLeft(self, toE, L.x, L.y, L.w, L.h, nTo)
		paintRight(self, fromE, R.x, R.y, R.w, R.h, nFrom + 1)
	end

	 
	 
	local onRight = (turn.dir == 1) == first
	local page = onRight and R or L
	local vis = page.w * f

	if vis < 1 then return end

	local sx = onRight and page.x or (page.x + page.w - vis)

	render.SetScissorRect(sx, page.y - S(2), sx + vis, page.y + page.h + S(2), true)

	if onRight then
		paintRight(self, turn.dir == 1 and fromE or toE, R.x, R.y, R.w, R.h, (turn.dir == 1 and nFrom or nTo) + 1)
	else
		paintLeft(self, turn.dir == 1 and toE or fromE, L.x, L.y, L.w, L.h, turn.dir == 1 and nTo or nFrom)
	end

	render.SetScissorRect(0, 0, 0, 0, false)

	 
	 
	local band = S(B.GutterBand) * self.k * (0.6 + (1 - f) * 0.8)
	local edgeX = onRight and (sx + vis) or sx

	for i, col in ipairs(B.Gutter) do
		local bw = band * (#B.Gutter - i + 1) / #B.Gutter

		if onRight then
			box(edgeX - bw, page.y, bw, page.h, col)
		else
			box(edgeX, page.y, bw, page.h, col)
		end
	end
end

function PANEL:Paint(w, h)
	if not self.cover then return end

	local a = self.opening or 1
	if a <= 0.01 then return end

	 
	surface.SetAlphaMultiplier(a)

	local lift = (1 - a) * S(18)

	if lift > 0.5 then
		for _, r in ipairs({ self.cover, self.left, self.right }) do r.y = r.y + lift end
		for _, t in ipairs(self.tabs) do t.y = t.y + lift end
	end

	paintCover(self)
	paintBlock(self)
	paintTabs(self)

	local L, R = self.left, self.right
	local turn = self.turn

	if turn then
		paintTurn(self, math.Clamp((RealTime() - turn.start) / MRP.Book.Turn, 0, 1))
	else
		local e = self.entries[self.index]

		paintLeft(self, e, L.x, L.y, L.w, L.h, self.index * 2)
		paintRight(self, e, R.x, R.y, R.w, R.h, self.index * 2 + 1)
	end

	paintRibbon(self)

	 
	MRP.Draw.Spark(self.cover.x, self.cover.y)

	if lift > 0.5 then
		for _, r in ipairs({ self.cover, self.left, self.right }) do r.y = r.y - lift end
		for _, t in ipairs(self.tabs) do t.y = t.y - lift end
	end

	surface.SetAlphaMultiplier(1)
end

vgui.Register("MRPHeistBook", PANEL, "EditablePanel")

 
 
 

 
 
function H.OpenGuide(chapterId)
	if IsValid(frame) then frame:Remove() end

	if #H.GuideChapterList() == 0 then return end

	frame = vgui.Create("MRPHeistBook")
	frame:InvalidateLayout(true)

	if chapterId then
		local i = firstOf(frame.entries, chapterId)
		if i then frame.index = i end
	end

	frame:Open()

	return frame
end

 
 
concommand.Add("mrp_heist_guide", function()
	local me = LocalPlayer()
	if IsValid(me) and me:HasWeapon(H.GuideClass) then H.OpenGuide() end
end)

