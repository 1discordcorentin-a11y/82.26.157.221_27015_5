-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_talents.lua




















local M = MRP_Miner

local function ranks() return M.MyTalents or {} end
local function level() return M.MyLevel() end

local function buy(id)
	net.Start("mrp_miner.TalentBuy")
		MRP.Net.WriteString(id, 24)
	net.SendToServer()
end

local function alpha(c, a) return Color(c.r, c.g, c.b, a) end







local function arc(cx, cy, r, th, a0, a1, col)
	local span = math.abs(a1 - a0)
	if span < 0.5 then return end
	local seg = math.max(3, math.ceil(span / 360 * math.Clamp(r * 0.7, 14, 56)))
	MRP.Draw.ArcRaw(cx, cy, r + 0.5, th + 1, a0, a1, col, 0.35, seg)
	MRP.Draw.ArcRaw(cx, cy, r, th, a0, a1, col, 1, seg)
end

 
local GLOW = Material("sprites/light_glow02_add")
local function glow(x, y, r, col)
	surface.SetMaterial(GLOW)
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	surface.DrawTexturedRect(x - r, y - r, r * 2, r * 2)
end

 
local function branchColor(b)
	local C = MRP.Color
	 
	return ({ C.Primary, C.Warning, C.Info, C.Success, C.Rarity and C.Rarity[4] })[b] or C.Primary
end

local icons = {}
local function icon(name)
	local m = icons[name]
	if m == nil then
		m = Material("mrp_miner/talents/" .. name .. ".png", "smooth mips")
		if not m or m:IsError() then m = false end
		icons[name] = m
	end
	return m or nil
end

local function drawIcon(name, cx, cy, size, col, fallback)
	local m = icon(name)
	if m then
		MRP.Draw.Image(m, math.floor(cx - size / 2 + 0.5), math.floor(cy - size / 2 + 0.5), size, size, col)
	elseif fallback then
		MRP.Draw.Text(fallback, MRP.Font.SmallStrong, cx, cy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
 
 

local TREE = {}

 
 
 
 
 
local ANGLES = { 198, 342, 126, 54, 270 }
local DIST = { 175, 275, 375, 470 }
local SPREAD = { 56, 76, 92 }
local HUB = 58
local CENTER_Y = 42           
 
local TITLES = { { -607, -192 }, { 607, -192 }, { -455, 405 }, { 455, 405 }, { 185, -470 } }

function TREE:Init()
	self.nodes, self.links = {}, {}
	self.hover = nil
	self.refused = nil
	self.panX, self.panY, self.zoom = 0, 0, 1
	self:SetCursor("sizeall")

	 
	self.stars = {}
	math.randomseed(1977)
	for i = 1, 110 do self.stars[i] = { math.random(), math.random(), math.Rand(0.6, 1.8), math.random(18, 60) } end
	math.randomseed(os.time())

	self:Build()
end

 
function TREE:Build()
	self.nodes, self.links, self.labels = {}, {}, {}
	local hub = { vx = 0, vy = 0, vr = HUB + 22, hub = true }
	self.hub = hub

	for b = 1, #M.TalentBranches do
		local a = math.rad(ANGLES[b])
		local dx, dy = math.cos(a), math.sin(a)
		local px, py = -dy, dx

		local byTier = {}
		for _, t in ipairs(M.Talents) do
			if t.branch == b then
				byTier[t.tier] = byTier[t.tier] or {}
				table.insert(byTier[t.tier], t)
			end
		end

		for tier = 1, 4 do
			local list = byTier[tier] or {}
			for k, t in ipairs(list) do
				local off = #list > 1 and (k == 1 and -1 or 1) * (SPREAD[tier] or 60) or 0
				local n = {
					t = t, b = b, tier = tier,
					vx = dx * DIST[tier] + px * off, vy = dy * DIST[tier] + py * off,
					vr = tier == 4 and 33 or 25,
				}
				self.nodes[#self.nodes + 1] = n
				t._node = n
			end
		end

		local tt = TITLES[b] or { dx * (DIST[4] + 168), dy * (DIST[4] + 150) }
		self.labels[b] = { vx = tt[1], vy = tt[2] }

		for _, t in ipairs(byTier[1] or {}) do table.insert(self.links, { a = hub, z = t._node, b = b }) end
		for tier = 1, 2 do
			for k, t in ipairs(byTier[tier] or {}) do
				local nxt = byTier[tier + 1] and (byTier[tier + 1][k] or byTier[tier + 1][1])
				if nxt then table.insert(self.links, { a = t._node, z = nxt._node, b = b }) end
			end
		end
		for _, t in ipairs(byTier[3] or {}) do
			local ult = byTier[4] and byTier[4][1]
			if ult then table.insert(self.links, { a = t._node, z = ult._node, b = b }) end
		end
	end
end

 
function TREE:PerformLayout(w, h)
	if self.fitted or w < 50 then return end
	self.fitted = true
	self.zoom = math.Clamp(math.min(w / MRP.S(1480), h / MRP.S(1040)), 0.55, 1)
end

 
function TREE:Project(w, h)
	local z = self.zoom
	self.cx, self.cy = w / 2 + self.panX, h / 2 + self.panY + MRP.S(CENTER_Y) * z
	local function put(n)
		n.x = self.cx + MRP.S(n.vx) * z
		n.y = self.cy + MRP.S(n.vy) * z
		n.r = MRP.S(n.vr or 0) * z
	end
	put(self.hub)
	for _, n in ipairs(self.nodes) do put(n) end
	for _, l in pairs(self.labels) do put(l) end
	self.hubR = MRP.S(HUB) * z
end

function TREE:NodeAt(mx, my)
	for _, n in ipairs(self.nodes) do
		if n.x then
			local dx, dy = mx - n.x, my - n.y
			if dx * dx + dy * dy <= (n.r + MRP.S(6)) ^ 2 then return n end
		end
	end
end

function TREE:OnCursorMoved(mx, my)
	if self.drag then
		local dx, dy = mx - self.drag.mx, my - self.drag.my
		if math.abs(dx) + math.abs(dy) > 4 then self.drag.moved = true end
		local w, h = self:GetSize()
		local lim = MRP.S(560) * self.zoom
		self.panX = math.Clamp(self.drag.px + dx, -lim, lim)
		self.panY = math.Clamp(self.drag.py + dy, -lim, lim)
		return
	end

	local n = self:NodeAt(mx, my)
	local t = n and n.t or nil
	if t ~= self.hover then
		self.hover = t
		self.refused = nil
		self:SetCursor(t and (M.TalentCanBuy(ranks(), level(), t.id, M.TalentBonus()) and "hand" or "arrow") or "sizeall")
	end
end

function TREE:OnCursorExited()
	self.hover = nil
end

function TREE:OnMouseWheeled(delta)
	self.zoom = math.Clamp(self.zoom + delta * 0.08, 0.6, 1.4)
	return true
end

function TREE:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end
	local mx, my = self:CursorPos()
	self.drag = { mx = mx, my = my, px = self.panX, py = self.panY, moved = false }
	self:MouseCapture(true)
end

function TREE:OnMouseReleased(code)
	if code ~= MOUSE_LEFT or not self.drag then return end
	local moved = self.drag.moved
	self.drag = nil
	self:MouseCapture(false)
	if moved or not self.hover then return end

	local ok, why = M.TalentCanBuy(ranks(), level(), self.hover.id, M.TalentBonus())
	if ok then
		buy(self.hover.id)
		self.pop = { id = self.hover.id, t = RealTime() }
		MRP.Play("Select")
	else
		self.refused = { id = self.hover.id, why = why, t = RealTime() }
		MRP.Play("Warning")
	end
end

 
function TREE:PaintNode(n, r, lvl)
	local C = MRP.Color
	local t = n.t
	local col = branchColor(n.b)
	local rank = r[t.id] or 0
	local full = rank >= t.max
	local gateOK = M.TalentSpent(r, t.branch) >= (M.TalentGates[t.tier] or 0)
	local can = M.TalentCanBuy(r, lvl, t.id, M.TalentBonus())
	local hov = self.hover == t

	local rad = n.r * (hov and 1.08 or 1)
	if self.pop and self.pop.id == t.id then
		local k = (RealTime() - self.pop.t) / 0.35
		if k < 1 then rad = rad * (1 + 0.18 * math.sin(k * math.pi)) end
	end

	 
	if full then
		glow(n.x, n.y, rad * 2.6, alpha(col, 120))
	elseif can then
		local pulse = 0.5 + 0.5 * math.sin(RealTime() * 3 + n.vx * 0.01)
		glow(n.x, n.y, rad * (2.1 + pulse * 0.5), alpha(col, 50 + pulse * 60))
	end

	 
	local fill = full and col or (rank > 0 and C.Elevated or (gateOK and C.Elevated or C.Surface))
	MRP.Draw.Circle(n.x, n.y, rad, fill)
	if not full then
		arc(n.x, n.y, rad, MRP.S(2), 0, 360, (rank > 0 or can) and col or alpha(C.Border, gateOK and 255 or 140))
	end

	 
	local ic = full and C.TextOnBrand or (rank > 0 and col or (gateOK and C.Text or alpha(C.TextMuted, 150)))
	drawIcon(t.id, n.x, n.y, rad * 1.05, ic, string.match(t.name, "^[%z\1-\127\194-\244][\128-\191]*"))

	 
	local ringR, gap = rad + MRP.S(7), t.max > 1 and 9 or 0
	local seg = 360 / t.max
	for k = 1, t.max do
		local a0 = -90 + (k - 1) * seg + gap / 2
		arc(n.x, n.y, ringR, MRP.S(3), a0, a0 + seg - gap, k <= rank and col or alpha(C.Border, gateOK and 200 or 90))
	end

	 
	if not gateOK then
		local s = MRP.S(14)
		MRP.Draw.Circle(n.x + rad * 0.72, n.y + rad * 0.72, s * 0.75, C.Surface)
		MRP.Icon("lock", n.x + rad * 0.72 - s / 2, n.y + rad * 0.72 - s / 2, s, C.TextMuted)
	end
end

 
function TREE:PaintCard(w, h, r, lvl)
	local t = self.hover
	local n = t and t._node
	if not n then return end

	local C = MRP.Color
	local col = branchColor(n.b)
	local rank = r[t.id] or 0
	local br = M.TalentBranches[t.branch]
	local cw = MRP.S(340)
	local pad = MRP.S(16)
	local inner = cw - pad * 2

	 
	 
	local refusedNow = self.refused and self.refused.id == t.id and RealTime() - self.refused.t < 2
	local key = t.id .. ":" .. rank .. ":" .. tostring(refusedNow) .. ":" .. lvl .. ":" .. M.TalentSpent(r)
	local cache = self.cardCache
	local blocks, ch
	if cache and cache.key == key then
		blocks, ch = cache.blocks, cache.ch
	else
		blocks = {}
		local function add(text, font, color, gapAfter)
			for _, line in ipairs(MRP.WrapText(text, font, inner)) do
				blocks[#blocks + 1] = { line, font, color }
			end
			blocks[#blocks + 1] = { false, gapAfter or MRP.S(6) }
		end

		add(t.name, MRP.Font.H3, C.Text, MRP.S(2))
		add(("%s - %s - %d rang%s"):format(br.name, t.tier == 4 and "ultime" or ("palier " .. t.tier), t.max, t.max > 1 and "s" or ""), MRP.Font.Caption, col, MRP.S(10))
		add(t.text, MRP.Font.Small, C.TextSoft or C.Text, MRP.S(12))
		add(("Rang actuel : %d / %d"):format(rank, t.max), MRP.Font.Caption, C.TextMuted, MRP.S(2))
		add(rank > 0 and t.eff(rank) or "Pas encore appris.", MRP.Font.Small, C.Text, MRP.S(10))
		if rank < t.max then
			add(("Au rang %d"):format(rank + 1), MRP.Font.Caption, C.TextMuted, MRP.S(2))
			add(t.eff(rank + 1), MRP.Font.Small, C.Accent, MRP.S(12))
		end

		local ok, why = M.TalentCanBuy(r, lvl, t.id, M.TalentBonus())
		if refusedNow then
			add(self.refused.why, MRP.Font.SmallStrong, C.Danger, 0)
		elseif rank >= t.max then
			add("Talent au maximum.", MRP.Font.SmallStrong, col, 0)
		else
			add(ok and "Clic : monter d'un rang (1 point)" or why, MRP.Font.SmallStrong, ok and C.Accent or C.TextMuted, 0)
		end

		ch = pad * 2 + MRP.S(4)
		for _, bl in ipairs(blocks) do
			ch = ch + (bl[1] and draw.GetFontHeight(bl[2]) or bl[2])
		end


		self.cardCache = { key = key, blocks = blocks, ch = ch }
	end

	 
	local x = n.x + n.r + MRP.S(22)
	if x + cw > w - MRP.S(8) then x = n.x - n.r - MRP.S(22) - cw end
	local y = math.Clamp(n.y - ch / 2, MRP.S(8), h - ch - MRP.S(8))

	DisableClipping(true)
	MRP.Draw.RoundedBox(x, y, cw, ch, MRP.Radius.LG, C.Elevated)
	MRP.Draw.Outline(x, y, cw, ch, MRP.Radius.LG, 1, alpha(col, 160))
	MRP.Draw.RoundedBoxEx(x, y, cw, MRP.S(4), MRP.Radius.LG, MRP.Radius.LG, 0, 0, col)

	local yy = y + pad + MRP.S(4)
	for _, bl in ipairs(blocks) do
		if bl[1] then
			MRP.Draw.Text(bl[1], bl[2], x + pad, yy, bl[3], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			yy = yy + draw.GetFontHeight(bl[2])
		else
			yy = yy + bl[2]
		end
	end
	DisableClipping(false)
end

function TREE:Paint(w, h)
	local C = MRP.Color
	local r, lvl = ranks(), level()
	local now = RealTime()
	self:Project(w, h)

	 
	MRP.Draw.RoundedBox(0, 0, w, h, MRP.Radius.XL, C.Sunken)
	 
	local tm = C.TextMuted
	for _, s in ipairs(self.stars) do
		local tw = 0.6 + 0.4 * math.sin(now * 0.8 + s[1] * 40)
		local sz = math.max(1, math.floor(s[3] + 0.5))
		surface.SetDrawColor(tm.r, tm.g, tm.b, s[4] * tw)
		surface.DrawRect(s[1] * w, s[2] * h, sz, sz)
	end
	glow(self.cx, self.cy, self.hubR * 4.2, alpha(C.Primary, 70))

	 
	for _, l in ipairs(self.links) do
		local z = l.z.t
		local col = branchColor(l.b)
		local lit = (r[z.id] or 0) > 0
		local open = M.TalentSpent(r, z.branch) >= (M.TalentGates[z.tier] or 0)

		 
		local ax, ay, zx, zy = l.a.x, l.a.y, l.z.x, l.z.y
		local dx, dy = zx - ax, zy - ay
		local len = math.max(1, math.sqrt(dx * dx + dy * dy))
		local ux, uy = dx / len, dy / len
		local ar = l.a.r + MRP.S(l.a.hub and 0 or 10) * self.zoom
		local zr = l.z.r + MRP.S(10) * self.zoom
		ax, ay = ax + ux * ar, ay + uy * ar
		zx, zy = zx - ux * zr, zy - uy * zr

		local lc = lit and col or (open and alpha(col, 110) or alpha(C.Border, 120))
		MRP.Draw.Stroke(ax, ay, zx, zy, lit and MRP.S(3) or MRP.S(2), lc, true)

		 
		local mx, my = (ax + zx) / 2, (ay + zy) / 2
		MRP.Draw.Circle(mx, my, MRP.S(lit and 4 or 3), lit and col or (open and alpha(col, 140) or C.Border))

		 
		if lit then
			for k = 0, 1 do
				local f = (now * 0.45 + k * 0.5 + l.z.vx * 0.003) % 1
				MRP.Draw.Circle(ax + (zx - ax) * f, ay + (zy - ay) * f, MRP.S(2.5), alpha(C.White or C.Text, 200 * math.sin(f * math.pi)))
			end
		end
	end

	 
	arc(self.cx, self.cy, self.hub.r, MRP.S(2), 0, 360, alpha(C.Primary, 90))
	glow(self.cx, self.cy, self.hubR * 2.2, alpha(C.Primary, 110))
	MRP.Draw.Circle(self.cx, self.cy, self.hubR, C.Elevated)
	arc(self.cx, self.cy, self.hubR, MRP.S(2), 0, 360, C.Primary)
	drawIcon("centre", self.cx, self.cy - self.hubR * 0.14, self.hubR * 1.0, C.Text)
	MRP.Draw.Text(("Niv. %d"):format(lvl), MRP.Font.SmallStrong, self.cx, self.cy + self.hubR * 0.62, C.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	 
	for b, br in ipairs(M.TalentBranches) do
		local col = branchColor(b)
		local spent, max = M.TalentSpent(r, b), 0
		for _, t in ipairs(M.Talents) do if t.branch == b then max = max + t.max end end
		local l = self.labels[b]
		local isz = MRP.S(24)

		local nameW = MRP.TextSize(string.upper(br.name), MRP.Font.H3)
		local x0 = l.x - (nameW + isz + MRP.S(8)) / 2
		drawIcon("b_" .. br.id, x0 + isz / 2, l.y - MRP.S(12), isz, spent > 0 and col or alpha(col, 170))
		MRP.Draw.Text(string.upper(br.name), MRP.Font.H3, x0 + isz + MRP.S(8), l.y - MRP.S(12), spent > 0 and col or alpha(col, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(("%s - %d / %d"):format(br.sub, spent, max), MRP.Font.Caption, l.x, l.y + MRP.S(14), C.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	for _, n in ipairs(self.nodes) do self:PaintNode(n, r, lvl) end

	MRP.Draw.Text(("Paliers à %d, %d puis %d points dans la branche. Survolez un talent, cliquez pour le monter ; glissez pour vous déplacer, molette pour zoomer"):format(M.TalentGates[2], M.TalentGates[3], M.TalentGates[4]),
		MRP.Font.Caption, w / 2, h - MRP.S(16), C.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if not self.drag then self:PaintCard(w, h, r, lvl) end
end

vgui.Register("MRPMinerTalentTree", TREE, "Panel")

 
 
 

function M.OpenTalents()
	if not M.Bool("talents", true) then
		return MRP.Notify and MRP.Notify("L'arbre des talents est fermé pour le moment.", "warning") or nil
	end

	if IsValid(M.TalentFrame) then M.TalentFrame:Close() end
	if IsValid(M.BagFrame) then M.BagFrame:Close() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Arbre des talents du mineur")
	f:SetVeil(false)
	f:SetResponsiveSize(0.78, 0.86, 1180, 760, 1640, 1000)
	f:Open()
	M.TalentFrame = f

	 
	local head = vgui.Create("Panel", f.Body)
	head:Dock(TOP)
	head:SetTall(MRP.S(64))
	head:DockMargin(0, 0, 0, MRP.Space.MD)

	local reset = vgui.Create("MRPButton", head)
	reset:Dock(RIGHT)
	reset:SetVariant("outline")
	reset:SetIcon("refresh")
	reset.armed = 0
	local function resetLabel()
		local cost = M.Int("talent_reset")
		reset:SetLabel(CurTime() < reset.armed and "Confirmer ?" or (cost > 0 and ("Réinitialiser - " .. MRP.Money(cost)) or "Réinitialiser"))
		reset:SizeToLabel()
	end
	resetLabel()
	reset.DoClick = function()
		if M.TalentSpent(ranks()) <= 0 then return end
		 
		if CurTime() < reset.armed then
			reset.armed = 0
			net.Start("mrp_miner.TalentReset") net.SendToServer()
		else
			reset.armed = CurTime() + 3
		end
		resetLabel()
	end
	reset.Think = function(self)
		self:SetEnabled(M.TalentSpent(ranks()) > 0)
		if self.armed > 0 and CurTime() >= self.armed then self.armed = 0 resetLabel() end
	end

	local info = vgui.Create("Panel", head)
	info:Dock(FILL)
	info:DockMargin(0, 0, MRP.Space.MD, 0)
	info.Paint = function(_, w, h)
		local C = MRP.Color
		local lvl = level()
		local earned = M.TalentPoints(lvl, M.TalentBonus())
		local spent = M.TalentSpent(ranks())
		local free = math.max(0, earned - spent)

		 
		local bw = MRP.S(150)
		if free > 0 then
			MRP.Draw.GradientRounded(0, 0, bw, h, MRP.Radius.LG, MRP.Grad.Brand)
		else
			MRP.Draw.RoundedBox(0, 0, bw, h, MRP.Radius.LG, C.Sunken)
		end
		local tc = free > 0 and C.TextOnBrand or C.TextMuted
		MRP.Draw.Text(tostring(free), MRP.Font.H3, bw / 2, h * 0.38, tc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(free > 1 and "points à placer" or "point à placer", MRP.Font.Caption, bw / 2, h * 0.74, tc, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local x = bw + MRP.S(18)
		local maxLvl = M.Int("max_level")
		MRP.Draw.Text(("Mineur niveau %d / %d"):format(lvl, maxLvl), MRP.Font.BodyStrong, x, h * 0.24, C.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(("%d points gagnés (%d par niveau), %d posés ; l'arbre en compte %d : choisissez votre build"):format(earned, M.Int("talent_points"), spent, M.TalentTotal),
			MRP.Font.Small, x, h * 0.54, C.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		 
		local gw = math.max(MRP.S(120), w - x)
		local frac, txt = 1, "niveau maximum"
		if lvl < maxLvl then
			local a, b = M.XPForLevel(lvl), M.XPForLevel(lvl + 1)
			frac = math.Clamp((M.Bag.xp - a) / math.max(b - a, 1), 0, 1)
			txt = ("%d / %d XP vers le niveau %d"):format(M.Bag.xp - a, b - a, lvl + 1)
		end
		MRP.Draw.RoundedBox(x, h * 0.82, gw, MRP.S(6), MRP.S(3), C.Border)
		MRP.Draw.RoundedBox(x, h * 0.82, gw * frac, MRP.S(6), MRP.S(3), C.Primary)
		MRP.Draw.Text(txt, MRP.Font.Caption, x + gw, h * 0.24, C.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local tree = vgui.Create("MRPMinerTalentTree", f.Body)
	tree:Dock(FILL)

	hook.Add("MRP_Miner.TalentsChanged", f, function() resetLabel() end)
	f.OnClose = function() hook.Remove("MRP_Miner.TalentsChanged", f) end
end

concommand.Add("mrp_miner_talents", function() M.OpenTalents() end)

 
 
 
 

local function sendLevel(level)
	level = math.Clamp(math.floor(tonumber(level) or 1), 1, M.Int("max_level"))
	net.Start("mrp_miner.SetLevel")
		net.WriteUInt(level, 8)
	net.SendToServer()
end

function M.PromptLevel()
	local max = M.Int("max_level")
	MRP.Prompt("Niveau de mineur", ("Votre niveau actuel : %d. De 1 à %d."):format(M.MyLevel(), max), function(v) sendLevel(v) end,
		{ numeric = true, min = 1, max = max, default = M.MyLevel(), placeholder = "Niveau" })
end

 
if MRP_Context and MRP_Context.Unprovide then MRP_Context.Unprovide("mrp_miner.level") end

