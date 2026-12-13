-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_vif.lua































MRP.Vif = MRP.Vif or {}

local V = MRP.Vif
local SysTime, Clamp, min, max = SysTime, math.Clamp, math.min, math.max

 
 
 

 
local onCached = true

 
function V.On() return true end

local function T() return MRP.VifStyle or {} end

 
 
 

local MAT, VEC = Matrix(), Vector()
local IDENTITY = Matrix()

 
 
 
 
V.Depth = V.Depth or 0

local ANG = Angle()

local function pushMatrix(px, py, scale, dy, ang)
	MAT:Identity()
	VEC:SetUnpacked(px, py + dy, 0)
	MAT:Translate(VEC)

	if ang and ang ~= 0 then
		ANG:SetUnpacked(0, ang, 0)
		MAT:Rotate(ANG)
	end

	VEC:SetUnpacked(scale, scale, 1)
	MAT:Scale(VEC)
	VEC:SetUnpacked(-px, -py, 0)
	MAT:Translate(VEC)

	cam.PushModelMatrix(MAT, true)
	V.Depth = V.Depth + 1
end

local function popMatrix()
	cam.PopModelMatrix()
	V.Depth = V.Depth - 1
end

 
 
local function withPanel(panel, fn, ...)
	local prev = V.CurrentPanel
	V.CurrentPanel = panel
	local r = fn(...)
	 
	V.CurrentPanel = prev
	return r
end

V.WithPanel = withPanel

 
 
do
	local function guard(lib, openName, closeName, store)
		local open = V["_" .. openName] or lib[openName]
		local close = V["_" .. closeName] or lib[closeName]

		V["_" .. openName], V["_" .. closeName] = open, close

		local stack = {}

		lib[openName] = function(...)
			local isolated = V.Depth > 0

			if isolated then cam.PushModelMatrix(IDENTITY, false) end
			stack[#stack + 1] = isolated

			return open(...)
		end

		lib[closeName] = function(...)
			local r = close(...)
			local isolated = table.remove(stack)

			if isolated then cam.PopModelMatrix() end

			return r
		end
	end

	guard(render, "PushRenderTarget", "PopRenderTarget")
	guard(cam, "Start3D", "End3D")
end

 
 
 

local active = setmetatable({}, { __mode = "k" })
local activeCount = 0

V.Ease = {
	 
	out = function(t) return 1 - (1 - t) ^ 3 end,
	 
	pop = function(t)
		local c1 = 1.2
		local c3 = c1 + 1
		return 1 + c3 * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
	end,
}

local function finish(panel, rec)
	active[panel] = nil
	activeCount = activeCount - 1
	rec.done = true

	if not IsValid(panel) then return end

	 
	 
	 
	local tbl = panel:GetTable()

	if rawget(tbl, "Paint") == rec.wrapP then panel.Paint = rec.paint end
	if rawget(tbl, "PaintOver") == rec.wrapO then panel.PaintOver = rec.paintOver end

	if not rec.noAlpha then panel:SetAlpha(rec.alpha) end
end

local function progress(rec, now)
	local t = Clamp((now - rec.t0) / rec.dur, 0, 1)
	return t, rec.ease(t)
end

 
 
 
 
 
function V.Enter(panel, opts)
	if not V.On() or not IsValid(panel) or active[panel] then return end

	opts = opts or {}

	local st = T()
	local rec = {
		t0 = SysTime() + (opts.delay or 0),
		dur = opts.dur or st.Enter or 0.2,
		dy = MRP.S(opts.dy or st.EnterDY or 10),
		scale = opts.scale or st.EnterScale or 0.98,
		px = opts.pivotX or 0.5,
		py = opts.pivotY or 0.5,
		ease = opts.ease or V.Ease.out,
		noAlpha = opts.noAlpha,
		alpha = panel:GetAlpha(),
		paint = rawget(panel:GetTable(), "Paint"),
		paintOver = rawget(panel:GetTable(), "PaintOver"),
	}

	rec.basePaint, rec.baseOver = panel.Paint, panel.PaintOver

	 
	 
	 
	 
	 
	 
	rec.firstPaint, rec.firstOver = rec.basePaint, rec.baseOver

	rec.wrapP = function(p, w, h)
		if rec.done or rec.inP then
			local f = rec.firstPaint
			if f then return f(p, w, h) end
			return
		end

		local _, e = progress(rec, SysTime())
		local sx, sy = p:LocalToScreen(0, 0)

		pushMatrix(sx + w * rec.px, sy + h * rec.py, rec.scale + (1 - rec.scale) * e, rec.dy * (1 - e))
		rec.pushed = (rec.pushed or 0) + 1

		if rec.basePaint then
			rec.inP = true
			local r = rec.basePaint(p, w, h)
			rec.inP = false
			return r
		end
	end

	rec.wrapO = function(p, w, h)
		 
		rec.inP = false

		if rec.done or rec.inO then
			local f = rec.firstOver
			if f then f(p, w, h) end
			return
		end

		if rec.baseOver then
			rec.inO = true
			rec.baseOver(p, w, h)
			rec.inO = false
		end

		if rec.pushed and rec.pushed > 0 then
			rec.pushed = rec.pushed - 1
			popMatrix()
		end
	end

	panel.Paint, panel.PaintOver = rec.wrapP, rec.wrapO

	if not rec.noAlpha then panel:SetAlpha(0) end

	active[panel] = rec
	activeCount = activeCount + 1
end

 
function V.Entering(panel)
	if activeCount == 0 then return false end

	local p, n = panel, 0

	while IsValid(p) and n < 16 do
		if active[p] then return true end
		p, n = p:GetParent(), n + 1
	end

	return false
end

 
 
 
 
 
 
function V.Calm(panel)
	if not IsValid(panel) then return end

	panel.m_vifBorn = 0

	for _, child in ipairs(panel:GetChildren()) do V.Calm(child) end
end

hook.Add("Think", "MRP.Vif.Enter", function()
	if activeCount == 0 then return end

	local now = SysTime()

	for panel, rec in pairs(active) do
		if not IsValid(panel) then
			active[panel] = nil
			activeCount = activeCount - 1
		else
			 
			 
			 
			 
			 
			local tbl = panel:GetTable()
			local cur = rawget(tbl, "Paint")

			if cur ~= rec.wrapP then
				rec.paint, rec.basePaint = cur, panel.Paint
				panel.Paint = rec.wrapP
			end

			cur = rawget(tbl, "PaintOver")

			if cur ~= rec.wrapO then
				rec.paintOver, rec.baseOver = cur, panel.PaintOver
				panel.PaintOver = rec.wrapO
			end

			local t, e = progress(rec, now)

			if not rec.noAlpha then panel:SetAlpha(rec.alpha * Clamp(e, 0, 1)) end

			if t >= 1 then finish(panel, rec) end
		end
	end
end)

 
 
hook.Add("PreRender", "MRP.Vif.Reset", function()
	while V.Depth > 0 do popMatrix() end
	V.Depth = 0
end)

 
 
 

local function wrap(class, name, fn)
	local tbl = vgui.GetControlTable(class)
	if not tbl then return end

	V._orig = V._orig or {}

	local id = class .. "." .. name
	local orig = V._orig[id] or tbl[name]

	V._orig[id] = orig
	tbl[name] = function(self, ...) return fn(orig, self, ...) end
end

V.Wrap = wrap

wrap("MRPFrame", "Open", function(orig, self, ...)
	local r = orig(self, ...)

	if V.On() then
		local st = T()

		 
		 
		self.m_vifOpen = SysTime()
		V.Enter(self, {
			dur = st.FrameOpen or 0.22, dy = st.FrameDY or 16, scale = st.FrameScale or 0.955,
			ease = V.Ease.pop, noAlpha = true,
		})
	end

	return r
end)

wrap("MRPFrame", "ApplyOpening", function(orig, self, ...)
	if not self.m_vifOpen or self.m_closing then return orig(self, ...) end

	local st = T()
	local t = Clamp((SysTime() - self.m_vifOpen) / (st.FrameFade or 0.14), 0, 1)

	self:SetAlpha(255 * t)

	if self.m_lift ~= 0 then
		local x, y = self:GetPos()
		self:SetPos(x, y - self.m_lift)
		self.m_lift = 0
	end
end)

 
 
 
 
 
 
 
 
 

local function pageFrame(panel)
	local p, depth = panel:GetParent(), 0

	while IsValid(p) and depth < 3 do
		local parent = p:GetParent()

		if IsValid(parent) and parent.m_mrpFrame and p == parent.Body then
			return parent
		end

		p, depth = parent, depth + 1
	end
end

local function enterPage(panel)
	if not V.On() or V.Entering(panel) then return end

	local frame = pageFrame(panel)
	if not frame or frame.m_closing then return end

	 
	if frame.m_vifOpen and SysTime() - frame.m_vifOpen < (T().FrameOpen or 0.22) then return end

	local st = T()

	V.Enter(panel, { dur = st.Page or 0.2, dy = st.PageDY or 12, scale = st.PageScale or 0.99 })
end

do
	local META = FindMetaTable("Panel")
	local setVisible = V._SetVisible or META.SetVisible
	local dock = V._Dock or META.Dock

	V._SetVisible, V._Dock = setVisible, dock

	function META:SetVisible(visible)
		if visible and onCached and not self:IsVisible() and self:GetDock() == FILL then
			setVisible(self, visible)
			enterPage(self)
			return
		end

		return setVisible(self, visible)
	end

	function META:Dock(side)
		dock(self, side)

		if side == FILL and onCached and not self.m_vifDocked then
			self.m_vifDocked = true

			 
			 
			timer.Simple(0, function()
				if IsValid(self) and self:IsVisible() then enterPage(self) end
			end)
		end
	end
end

 
 
 

local function cascade(container, child, index)
	local st = T()
	local born = container.m_vifBorn

	if not born then
		born = SysTime()
		container.m_vifBorn = born
	end

	 
	 
	if SysTime() - born > (st.CascadeWindow or 0.5) then return end

	V.Enter(child, {
		delay = min((index - 1) * (st.Stagger or 0.022), st.StaggerMax or 0.16),
		dur = st.Item or 0.2, dy = st.ItemDY or 8, scale = st.ItemScale or 0.96,
	})
end

wrap("MRPGrid", "PerformLayout", function(orig, self, w, h)
	local r = orig(self, w, h)

	if V.On() then
		local i = 0

		for _, child in ipairs(self:GetChildren()) do
			if child:IsVisible() then
				i = i + 1

				if not child.m_vifSeen then
					child.m_vifSeen = true
					cascade(self, child, i)
				end
			end
		end
	end

	return r
end)

wrap("MRPScrollPanel", "Add", function(orig, self, class)
	local panel = orig(self, class)

	if V.On() and IsValid(panel) then
		self.m_vifIndex = (self.m_vifIndex or 0) + 1
		cascade(self, panel, self.m_vifIndex)
	end

	return panel
end)

 
 
 

wrap("MRPMenu", "Open", function(orig, self, ...)
	local r = orig(self, ...)

	if V.On() then
		local st = T()

		V.Enter(self, {
			dur = st.Menu or 0.16, dy = 0, scale = st.MenuScale or 0.92,
			pivotY = 0, pivotX = 0.5, ease = V.Ease.pop, noAlpha = true,
		})
	end

	return r
end)

 
 
 
 
 
 

 
 
function V.BeginPress(panel, w, h, hover, press, lift)
	if not V.On() then return false end

	local st = T()
	local scale = 1 + (lift or st.HoverLift or 0.02) * hover - (st.Press or 0.05) * press

	if math.abs(scale - 1) < 0.001 then return false end

	local sx, sy = panel:LocalToScreen(0, 0)

	pushMatrix(sx + w / 2, sy + h / 2, scale, 0)

	return true
end

 
 
function V.Scale(panel, lx, ly, scale, ang)
	local sx, sy = panel:LocalToScreen(0, 0)

	pushMatrix(sx + lx, sy + ly, scale, 0, ang)

	return true
end

function V.EndPress(pushed)
	if pushed then popMatrix() end
end

for _, class in ipairs({ "MRPButton", "MRPIconButton" }) do
	wrap(class, "Paint", function(orig, self, w, h)
		if not V.On() then return orig(self, w, h) end

		local enabled = self:IsEnabled() and not self.m_loading
		local hover = MRP.Motion(self, "vifHover", (enabled and self:IsHovered()) and 1 or 0, MRP.Speed.Fast)
		local press = MRP.Motion(self, "vifPress", (enabled and self:IsDown()) and 1 or 0, MRP.Speed.Snap)

		 
		 
		local pushed = V.BeginPress(self, w, h, hover, press, 0)
		local r = withPanel(self, orig, self, w, h)

		if class == "MRPButton" and V.ButtonFx then V.ButtonFx(self, w, h, press) end

		V.EndPress(pushed)

		return r
	end)
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local sin, cos, pi = math.sin, math.cos, math.pi

local function FX() return (MRP.VifStyle and MRP.VifStyle.Fx) or {} end

 
local polyBuf = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local function quad(ax, ay, bx, by, cx, cy, dx, dy, col)
	local b = polyBuf
	b[1].x, b[1].y, b[2].x, b[2].y = ax, ay, bx, by
	b[3].x, b[3].y, b[4].x, b[4].y = cx, cy, dx, dy

	local area = 0

	for i = 1, 4 do
		local p, q = b[i], b[i % 4 + 1]
		area = area + (p.x * q.y - q.x * p.y)
	end

	if area < 0 then
		b[1].x, b[4].x = b[4].x, b[1].x
		b[1].y, b[4].y = b[4].y, b[1].y
		b[2].x, b[3].x = b[3].x, b[2].x
		b[2].y, b[3].y = b[3].y, b[2].y
	end

	draw.NoTexture()
	surface.SetDrawColor(col.r, col.g, col.b, col.a)
	surface.DrawPoly(b)
end

V.Quad = quad

 
local function popCurve(t)
	t = Clamp(t, 0, 1)
	return V.Ease.pop(t)
end

 

do
	local spark = V._Spark or MRP.Draw.Spark
	V._Spark = spark

	MRP.Draw.Spark = function(x, y, size, col, ...)
		if not V.On() then return spark(x, y, size, col, ...) end

		local fx = FX()
		local S = MRP.Spark
		local k = (size or S.Size) / S.Size
		local box = MRP.S((size or S.Size) * 1.18)

		 
		local cx = x + MRP.S(S.DX * k) + box / 2
		local cy = y + MRP.S(S.DY * k) + box / 2
		 
		 
		 
		local cur = V.CurrentPanel
		if not IsValid(cur) then return spark(x, y, size, col, ...) end

		local ox, oy = cur:LocalToScreen(0, 0)

		local t = RealTime() + (x + y) * 0.01

		pushMatrix(ox + cx, oy + cy,
			1 + (fx.SparkBreath or 0.06) * sin(t * (fx.SparkHz or 1.6) * 2 * pi),
			0, (fx.SparkSway or 5) * sin(t * (fx.SparkHz or 1.6) * pi))
		spark(x, y, size, col, ...)
		popMatrix()
	end
end


 

 
 
 
function V.Glint(x, y, w, h, r, phase)
	local fx = FX()
	local period = fx.GlintEvery or 3.4
	local run = fx.GlintRun or 0.55
	local p = ((RealTime() + (phase or 0)) % period) / run

	if p >= 1 then return end

	V.GlintAt(x, y, w, h, r, p)
end

 
 
 
local GLINT_COLOR = Color(255, 255, 255, 70)

local function glintBands(bx, y, h, band, slant, col)
	quad(bx + slant, y, bx + slant + band, y, bx + band, y + h, bx, y + h, col)
	quad(bx + slant + band * 1.35, y, bx + slant + band * 1.6, y,
		bx + band * 1.6, y + h, bx + band * 1.35, y + h, col)
end

 
 
function V.GlintAt(x, y, w, h, r, p)
	if p <= 0 or p >= 1 then return end

	local fx = FX()
	local band = h * (fx.GlintWidth or 0.9)
	local slant = h * 0.6
	local bx = x - band - slant + (w + band * 2 + slant) * MRP.Ease.InOutQuad(p)

	MRP.Draw.Clip(x, y, w, h, r, glintBands, bx, y, h, band, slant, fx.GlintColor or GLINT_COLOR)
end

 
 
function V.ButtonFx(self, w, h, press)
	if self.m_variant ~= "primary" or not self:IsEnabled() or self.m_loading then return end

	local fx = FX()
	local inset = press * MRP.S(1.5)

	V.Glint(inset, inset, w - inset * 2, h - inset * 2, MRP.S(self.m_radius or MRP.Radius.MD),
		self.m_vifPhase or 0)

	 
	local hover = MRP.Motion(self, "vifSpark", self:IsHovered() and 1 or 0, MRP.Speed.Fast)

	if hover > 0.02 then
		local size = (fx.ButtonSpark or 20) * popCurve(hover)
		withPanel(self, MRP.Draw.Spark, MRP.S(fx.ButtonSparkX or 10), MRP.S(fx.ButtonSparkY or 8), size)
	end
end

do
	 
	local tbl = vgui.GetControlTable("MRPButton")
	local init = V._orig["MRPButton.Init"] or tbl.Init
	V._orig["MRPButton.Init"] = init

	tbl.Init = function(self, ...)
		self.m_vifPhase = math.Rand(0, 3)
		return init(self, ...)
	end
end

 









local function confettiSet(frame)
	if frame.m_vifConfetti then return frame.m_vifConfetti end

	local fx = FX()
	local set = {}
	local n = fx.ConfettiCount or 14

	for i = 1, n do
		set[i] = {
			x = math.Rand(0.04, 0.96), y = math.Rand(0.08, 0.96),
			kind = (i % 3) + 1,
			size = math.Rand(0.6, 1.3),
			phase = math.Rand(0, 2 * pi),
			speed = math.Rand(0.25, 0.6),
			ang = math.Rand(0, 180),
			warm = i % 2 == 0,
		}
	end

	frame.m_vifConfetti = set
	return set
end

local function star4(cx, cy, r, col)
	local t = r * 0.28
	quad(cx, cy - r, cx + t, cy, cx, cy + r, cx - t, cy, col)
	quad(cx - r, cy, cx, cy - t, cx + r, cy, cx, cy + t, col)
end

function V.Confetti(panel, w, h)
	local fx = FX()
	local set = confettiSet(panel)
	local t = RealTime()
	local base = MRP.S(fx.ConfettiSize or 7)
	local a = fx.ConfettiAlpha or 34
	local drift = MRP.S(fx.ConfettiDrift or 10)
	local warm = MRP.Alpha(MRP.Brand.Coral, a)
	local soft = MRP.Alpha(MRP.Brand.Peach, a)

	for _, c in ipairs(set) do
		local px = c.x * w + drift * sin(t * c.speed + c.phase)
		local py = c.y * h + drift * cos(t * c.speed * 0.8 + c.phase)
		local s = base * c.size
		local col = c.warm and warm or soft

		if c.kind == 1 then
			MRP.Draw.Circle(px, py, s * 0.45, col)
		elseif c.kind == 2 then
			local ang = math.rad(c.ang + t * 12 * c.speed)
			local dx, dy = cos(ang) * s, sin(ang) * s
			MRP.Draw.Capsule(px - dx, py - dy, px + dx, py + dy, s * 0.4, col)
		else
			star4(px, py, s * (0.8 + 0.2 * sin(t * 2 + c.phase)), col)
		end
	end
end

wrap("MRPFrame", "Paint", function(orig, self, w, h)
	if not V.On() then return orig(self, w, h) end

	local r = withPanel(self, orig, self, w, h)

	if self.m_vifConfettiOff ~= true then V.Confetti(self, w, h) end

	return r
end)

 
 
 
 
 
 
 
 
 
 
 
 
 

 
function V.Burst(cx, cy, t, radius, col, n)
	if t <= 0 or t >= 1 then return end

	local fx = FX()
	n = n or fx.BurstRays or 6
	local r0 = radius * (0.55 + 0.55 * t)
	local len = MRP.S(fx.BurstLen or 7) * (1 - t)
	local thick = MRP.S(fx.BurstThick or 2.5) * (1 - t * 0.5)
	local c = MRP.Alpha(col, 255 * (1 - t * t))

	local clipped = DisableClipping(true)

	for i = 1, n do
		local a = (i / n) * 2 * pi + 0.3
		local dx, dy = cos(a), sin(a)

		MRP.Draw.Stroke(cx + dx * r0, cy + dy * r0, cx + dx * (r0 + len), cy + dy * (r0 + len), thick, c, true)
	end

	DisableClipping(clipped)
end

local function since(t0, dur)
	if not t0 then return 1 end
	return (RealTime() - t0) / dur
end

 

wrap("MRPTabs", "PaintTabBackground", function(orig, self, x, y, w, h, hover, active)
	 
	if V.On() then return orig(self, x, y, w, h, hover, 0) end

	return orig(self, x, y, w, h, hover, active)
end)

 
 
local function tabIndicator(self)
	local index

	for i, tab in ipairs(self.m_visible or {}) do
		if tab.id == self.m_active and not tab.header then index = i break end
	end

	if not index then return end

	local x, y, w, h = self:TabGeometry(index)
	local inset = MRP.S(self.m_vertical and 3 or 6)
	local fx = FX()
	local fast, slow = fx.TabLead or 26, fx.TabTrail or 12

	local a1, a2  

	if self.m_vertical then
		a1, a2 = y + inset, y + h - inset
	else
		local side = MRP.S(MRP.Space.XS)
		a1, a2 = x + side, x + w - side
	end

	local ind = self.m_vifInd

	if not ind or self.m_vifIndFor ~= self.m_vertical then
		ind = { a1, a2 }
		self.m_vifInd = ind
		self.m_vifIndFor = self.m_vertical
	end

	 
	local down = a1 > ind[1]

	ind[1] = MRP.Approach(ind[1], a1, down and slow or fast)
	ind[2] = MRP.Approach(ind[2], a2, down and fast or slow)

	local r = MRP.S(MRP.Radius.SM)

	if self.m_vertical then
		local bh = ind[2] - ind[1]
		if bh <= 0 then return end

		MRP.Draw.RoundedBox(x, ind[1], w, bh, r, MRP.Color.SurfaceHover)

		 
		 
		local stretch = math.abs(bh - (a2 - a1)) / math.max(1, a2 - a1)
		local mh = math.max(MRP.S(6), bh * (0.5 - math.min(0.3, stretch * 0.6)))

		MRP.Draw.RoundedBox(x, ind[1] + (bh - mh) / 2, MRP.S(4), mh, MRP.S(2), MRP.Color.Primary)
	else
		local bw = ind[2] - ind[1]
		if bw <= 0 then return end

		MRP.Draw.RoundedBox(ind[1], y + inset, bw, h - inset * 2, r, MRP.Color.Text)
	end
end

wrap("MRPTabs", "PaintRail", function(orig, self, h)
	local r = orig(self, h)

	if V.On() and not self.m_vertical then tabIndicator(self) end

	return r
end)

wrap("MRPTabs", "Paint", function(orig, self, w, h)
	if not V.On() then return orig(self, w, h) end

	if self.m_vertical then tabIndicator(self) end

	 
	 
	if self.m_vifLastActive ~= self.m_active then
		if self.m_vifLastActive ~= nil then self.m_vifPopAt = RealTime() end
		self.m_vifLastActive = self.m_active
	end

	local t = since(self.m_vifPopAt, FX().TabPop or 0.45)

	if t >= 1 then return orig(self, w, h) end

	local row

	for i, tab in ipairs(self.m_visible or {}) do
		if tab.id == self.m_active then
			local x, y, tw, th = self:TabGeometry(i)
			row = { x = x, y = y, w = tw, h = th }
			break
		end
	end

	if not row then return orig(self, w, h) end

	local icon = MRP.Icon
	local scale = 1 + 0.35 * sin(pi * t) * (1 - t)
	local ang = 16 * sin(t * 3 * pi) * (1 - t)

	MRP.Icon = function(name, ix, iy, s, col, ...)
		if iy >= row.y and iy <= row.y + row.h and ix >= row.x and ix <= row.x + row.w then
			V.Scale(self, ix + s / 2, iy + s / 2, scale, ang)
			icon(name, ix, iy, s, col, ...)
			V.EndPress(true)
			return
		end

		return icon(name, ix, iy, s, col, ...)
	end

	local ok, r = pcall(orig, self, w, h)

	MRP.Icon = icon

	if not ok then error(r) end

	return r
end)

 

wrap("MRPToggle", "Paint", function(orig, self, w, h)
	if not V.On() then return orig(self, w, h) end

	 
	local RAIL_W, RAIL_H = 40, 22
	local tw, th = MRP.S(RAIL_W), MRP.S(RAIL_H)
	local x = w - tw
	local y = (h - th) / 2

	if self.m_vifLast ~= self.m_checked then
		if self.m_vifLast ~= nil then self.m_vifFlipAt = RealTime() end
		self.m_vifLast = self.m_checked
	end

	local on = MRP.Motion(self, "on", self.m_checked and 1 or 0, MRP.Speed.Fast)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)

	if on > 0.01 then
		MRP.Draw.RoundedBox(x, y, tw, th, th / 2, MRP.Alpha(MRP.Color.Primary, 255 * on))
	end

	if on < 0.99 then
		MRP.Draw.RoundedBox(x, y, tw, th, th / 2,
			MRP.Alpha(MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hover), 255 * (1 - on)))
	end

	MRP.Draw.Outline(x, y, tw, th, th / 2, MRP.S(MRP.Stroke.Hair),
		MRP.Alpha(MRP.Color.Border, 255 * (1 - on)))

	local pad = MRP.S(3)
	local size = th - pad * 2
	local travel = tw - size - pad * 2
	local cx = x + pad + size / 2 + travel * on

	 
	local mid = sin(pi * Clamp(on, 0, 1))
	local kw, kh = size * (1 + 0.55 * mid), size * (1 - 0.12 * mid)

	 
	kw, kh = kw + hover * MRP.S(2), kh + hover * MRP.S(2)

	MRP.Draw.RoundedBox(cx - kw / 2, y + th / 2 - kh / 2, kw, kh, kh / 2,
		on > 0.5 and MRP.Color.TextOnBrand or MRP.Color.TextSoft)

	if self.m_checked then
		V.Burst(x + tw - pad - size / 2, y + th / 2, since(self.m_vifFlipAt, FX().BurstTime or 0.4),
			size * 0.9, MRP.Color.Primary)
	end

	 
	local textX = 0
	local textCol = MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, math.max(hover, on))

	if self.m_icon then
		local s = MRP.S(20)

		MRP.Icon(self.m_icon, 0, h / 2 - s / 2, s, self.m_description and MRP.Color.Text or textCol)
		textX = s + MRP.S(MRP.Space.SM)
	end

	if self.m_label ~= "" then
		local labelW = x - textX - MRP.S(MRP.Space.MD)

		if self.m_description then
			MRP.Draw.Text(self.m_label, MRP.Font.BodyStrong, textX, h / 2 - MRP.S(12),
				MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(MRP.Truncate(self.m_description, MRP.Font.Small, labelW),
				MRP.Font.Small, textX, h / 2 + MRP.S(12), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			MRP.Draw.Text(MRP.Truncate(self.m_label, MRP.Font.Body, labelW),
				MRP.Font.Body, textX, h / 2, textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end)

 

wrap("MRPCheckBox", "Paint", function(orig, self, w, h)
	if not V.On() then return orig(self, w, h) end

	if self.m_vifLast ~= self.m_checked then
		if self.m_vifLast ~= nil then self.m_vifFlipAt = RealTime() end
		self.m_vifLast = self.m_checked
	end

	local box = MRP.S(28)
	local by = (h - box) / 2
	local t = since(self.m_vifFlipAt, FX().BurstTime or 0.4)

	 
	local pushed = false

	if t < 1 then
		local k = self.m_checked and (1 + 0.22 * sin(pi * t) * (1 - t)) or (1 - 0.08 * sin(pi * t))
		pushed = V.Scale(self, box / 2, by + box / 2, k)
	end

	local r = orig(self, w, h)

	V.EndPress(pushed)

	if self.m_checked then V.Burst(box / 2, by + box / 2, t, box * 0.62, MRP.Color.Primary, 8) end

	return r
end)

 

wrap("MRPTextEntry", "Paint", function(orig, self, w, h)
	local r = orig(self, w, h)

	if not V.On() then return r end

	local focused = IsValid(self.Entry) and self.Entry:HasFocus()
	local open = MRP.Motion(self, "vifLine", focused and 1 or 0, MRP.Speed.Fast)

	 
	local len = #(self:GetText() or "")

	if self.m_vifLen ~= len then
		if self.m_vifLen ~= nil and focused then self.m_vifTypeAt = RealTime() end
		self.m_vifLen = len
	end

	if open < 0.01 then return r end

	local pulse = 1 - Clamp(since(self.m_vifTypeAt, 0.18), 0, 1)
	local lw = w * V.Ease.pop(open) * 0.9
	local th = MRP.S(3) + MRP.S(2) * pulse
	local rad = MRP.S(self.m_radius or MRP.Radius.MD)

	 
	MRP.Draw.Clip(0, 0, w, h, rad, MRP.Draw.RoundedBox, (w - lw) / 2, h - th, lw, th, th / 2, MRP.Color.Primary)

	return r
end)

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

function V.CardBegin(panel, w, h, opts)
	opts = opts or {}

	local enabled = panel:IsEnabled() and not opts.muted
	local hoverOn = enabled and (panel:IsHovered() or panel:IsChildHovered())
	local hover = MRP.Motion(panel, "vifCardHover", hoverOn and 1 or 0, MRP.Speed.Fast)
	local down = panel.IsDown and panel:IsDown()
	local press = MRP.Motion(panel, "vifCardPress", (enabled and down) and 1 or 0, MRP.Speed.Snap)
	local sel = MRP.Motion(panel, "vifCardSel", opts.selected and 1 or 0, MRP.Speed.Fast)
	local r = MRP.S(opts.radius or MRP.Radius.LG)

	 
	 
	local card = panel.m_vifCard

	if not card then
		card = {}
		panel.m_vifCard = card
	end

	card.hover, card.press, card.sel, card.r = hover, press, sel, r
	card.pushed = V.BeginPress(panel, w, h, hover, press, 0)
	card.alpha = surface.GetAlphaMultiplier()
	card.selected, card.spark = opts.selected, opts.spark ~= false

	if opts.muted then surface.SetAlphaMultiplier(card.alpha * 0.5) end

	local thick = MRP.S(sel > 0.5 and MRP.Stroke.Thin or MRP.Stroke.Hair)
	local edge = MRP.Mix(MRP.Mix(MRP.Color.Border, MRP.Color.PrimaryEdge, hover), MRP.Color.Primary, sel)

	if opts.noBackground then
		MRP.Draw.Outline(0, 0, w, h, r, thick, edge)
	else
		 
		 
		MRP.Draw.FramedBox(0, 0, w, h, r, thick,
			MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, math.max(hover * 0.6, sel)), edge)
	end

	return card
end

function V.CardEnd(panel, card)
	if not card then return end

	surface.SetAlphaMultiplier(card.alpha)

	V.EndPress(card.pushed)

	 
	if card.selected and card.spark then
		panel.m_vifSparkAt = panel.m_vifSparkAt or RealTime()

		local t = Clamp((RealTime() - panel.m_vifSparkAt) / 0.3, 0, 1)
		local size = (FX().CardSpark or 22) * V.Ease.pop(t)

		if size > 0.5 then withPanel(panel, MRP.Draw.Spark, 0, 0, size) end
	else
		panel.m_vifSparkAt = nil
	end
end

 
 
 
 
function V.PopBegin(panel, key, on, cx, cy, amount)
	local v = MRP.Motion(panel, key, on and 1 or 0, MRP.Speed.Fast)
	local scale = 1 + (amount or FX().PortraitPop or 0.08) * V.Ease.pop(v)

	if scale < 1.001 then return false end

	return V.Scale(panel, cx, cy, scale)
end

 
 
 
 
function V.Spark(panel, on, x, y, size)
	if not on then
		panel.m_vifSparkAt = nil
		return
	end

	panel.m_vifSparkAt = panel.m_vifSparkAt or RealTime()

	local t = Clamp((RealTime() - panel.m_vifSparkAt) / 0.3, 0, 1)
	local s = (size or FX().CardSpark or 22) * V.Ease.pop(t)

	if s > 0.5 then withPanel(panel, MRP.Draw.Spark, x or 0, y or 0, s) end
end

 
 
 
function V.OpenWindow(panel)
	local st = T()

	V.Enter(panel, {
		dur = st.FrameOpen or 0.24, dy = st.FrameDY or 16, scale = st.FrameScale or 0.955,
		ease = V.Ease.pop,
	})
end

 
 
 



























MRP.Sticker = MRP.Sticker or {}

local St = MRP.Sticker
local function SS() return (MRP.VifStyle and MRP.VifStyle.Sticker) or {} end
local function SH(n) return MRP.SH and MRP.SH(n) or MRP.S(n) end

 
local function paper(a) return MRP.Fade(MRP.Brand.Paper, a * (SS().EdgeAlpha or 0.85)) end

function St.InkOn(col)
	return (0.299 * col.r + 0.587 * col.g + 0.114 * col.b) > 140 and MRP.Brand.Ink or MRP.Brand.Paper
end

function St.Circle(cx, cy, r, fill, alpha)
	alpha = alpha or 1
	local b = SH(SS().Edge or 0.8)

	MRP.Draw.Circle(cx, cy, r, MRP.Fade(fill, alpha))
	MRP.Draw.Arc(cx, cy, r + b, b, 0, 360, paper(alpha))
end

function St.Pill(x, y, w, h, fill, alpha)
	alpha = alpha or 1
	local b = SH(SS().PillEdge or 0.6)
	local r = math.min(h, w) / 2

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Fade(fill, alpha))
	MRP.Draw.Outline(x - b, y - b, w + b * 2, h + b * 2, r + b, b, paper(alpha))

	return r
end

function St.Icon(name, cx, cy, d, fill, alpha)
	alpha = alpha or 1
	St.Circle(cx, cy, d / 2, fill, alpha)

	local g = d * 0.55
	MRP.Icon(name, cx - g / 2, cy - g / 2, g, MRP.Fade(St.InkOn(fill), alpha))
end

 
 
local shadowCol = Color(0, 0, 0, 170)

function St.Text(str, font, x, y, col, ax, ay)
	str = MRP.Draw.KeyFill and MRP.Draw.KeyFill(str) or str
	x, y = math.Round(x), math.Round(y)
	local off = math.max(1, math.Round(SH(1)))
	local nudge = MRP.Draw.CenterNudge and MRP.Draw.CenterNudge(font, ay) or 0

	shadowCol.a = 170 * (col.a or 255) / 255
	draw.SimpleText(str, font, x + off, y + off - nudge, shadowCol, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)

	return MRP.Draw.Text(str, font, x, y, col, ax, ay)
end

function St.Bar(x, y, w, h, frac, col, alpha)
	alpha = alpha or 1
	St.Pill(x, y, w, h, MRP.Color.OverlayBg, alpha)

	frac = Clamp(frac or 0, 0, 1)
	if frac <= 0.003 then return end

	local inset = h * 0.18
	local ih = h - inset * 2
	local iw = math.max((w - inset * 2) * frac, ih)

	MRP.Draw.RoundedBox(x + inset, y + inset, iw, ih, ih / 2, MRP.Fade(col or MRP.Color.Success, alpha))
end

 
 
function St.Key(name, x, cy, on, col, alpha)
	local font = MRP.Font.HudStrong
	local h = SH(18)
	local w = MRP.TextWidth(name, font) + SH(6) * 2
	local fill = on and (col or MRP.Brand.Coral) or MRP.Color.OverlayBg

	St.Pill(x, cy - h / 2, w, h, fill, alpha)
	MRP.Draw.Text(name, font, math.Round(x + w / 2), math.Round(cy),
		MRP.Fade(on and St.InkOn(fill) or MRP.Color.OverlayText, alpha or 1), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return w
end

 

local marks = St._marks or {}
St._marks = marks

function St.Mark(key) marks[key] = RealTime() end

function St.Since(key)
	local t = marks[key]
	return t and (RealTime() - t) or 99
end

function St.Bounce(age, dur)
	if age >= dur or age < 0 then return 0 end
	local u = age / dur
	return math.sin(u * math.pi) * (1 - u * 0.5)
end

 
function St.Push(cx, cy, scale, ang)
	scale, ang = scale or 1, ang or 0
	if math.abs(scale - 1) < 0.002 and math.abs(ang) < 0.05 then return false end

	pushMatrix(cx, cy, scale, 0, ang)
	return true
end

function St.Pop(pushed) if pushed then popMatrix() end end

 
























local cards = St._cards or {}
St._cards = cards

 
 
local subFontName

local function cardSubFont()
	if not subFontName then
		subFontName = MRP.FontCustom and MRP.FontCustom((SS().CardSub or 11.5) * (MRP.HudScale or 1), "medium", { face = "text", hud = true })
			or MRP.Font.HudText
	end

	return subFontName
end

local function paintCard(id, x, y, w, d)
	local rec = cards[id]
	local now = RealTime()

	if not rec or now - rec.seen > 0.5 then
		rec = rec or {}
		rec.enter = now
		cards[id] = rec
	end

	rec.seen = now

	if d.title ~= rec.title then
		if rec.title then rec.changed = now end
		rec.title = d.title
	end

	local alpha = d.alpha or 1
	local iconD = SH(SS().CardIcon or 26)
	local gap = SH(8)
	local titleFont, subFont = MRP.Font.HudStrong, cardSubFont()

	 
	local maxW = SH(SS().CardMaxW or 230)
	if w > maxW then x, w = x + (w - maxW), maxW end

	if d.fit then
		local text = MRP.TextWidth(d.title or "", titleFont)
		if d.sub then text = math.max(text, MRP.TextWidth(d.sub, subFont)) end
		if d.hint then text = math.max(text, MRP.TextWidth(d.hint, subFont)) end

		local need = iconD + gap + text + SH(2)
		if d.frac then need = math.max(need, SH(SS().CardFitMinW or 160)) end

		if need < w then x, w = x + (w - need), need end
	end

	local _, th = MRP.TextSize("Ag", titleFont)
	local _, sh = MRP.TextSize("Ag", subFont)
	local textH = th + (d.sub and (SH(2) + sh) or 0)
	local headH = math.max(iconD, textH)
	local barH = SH(SS().CardBar or 6)
	local hintH = d.hint and (SH(6) + sh) or 0
	local h = headH + (d.frac and (SH(6) + barH) or 0) + hintH

	 
	local u = (now - rec.enter) / 0.3
	local enterScale = u < 1 and (0.6 + 0.4 * V.Ease.pop(Clamp(u, 0, 1))) or 1
	if u < 1 then alpha = alpha * Clamp(u * 2, 0, 1) end

	local icx, icy = x + iconD / 2, y + headH / 2
	local cardPush = St.Push(icx, icy, enterScale)

	 
	local age = rec.changed and (now - rec.changed) or 99
	local wiggle = age < 0.45 and 14 * math.sin(age * 32) * (1 - age / 0.45) or 0
	local ip = St.Push(icx, icy, 1 + 0.35 * St.Bounce(age, 0.35), wiggle)

	St.Icon(d.icon or "info", icx, icy, iconD, d.tone or MRP.Brand.Coral, alpha)

	St.Pop(ip)

	if age < 0.5 then V.Burst(icx, icy, age / 0.5, iconD * 0.75, d.tone or MRP.Brand.Coral, 7) end

	local tx = x + iconD + gap
	local tw = w - iconD - gap
	local ty = y + (headH - textH) / 2

	St.Text(MRP.Truncate(d.title or "", titleFont, tw), titleFont, tx, ty, MRP.Fade(MRP.Color.OverlayText, alpha))

	if d.sub then
		St.Text(MRP.Truncate(d.sub, subFont, tw), subFont, tx, ty + th + SH(2), MRP.Fade(MRP.Color.OverlaySoft, alpha))
	end

	local cy = y + headH

	if d.frac then
		cy = cy + SH(6)
		local shown = MRP.Motion(rec, "frac", Clamp(d.frac, 0, 1), MRP.Speed.Base)
		St.Bar(tx, cy, tw, barH, shown, d.fracCol or MRP.Color.Success, alpha)
		cy = cy + barH
	end

	if d.hint then
		St.Text(MRP.Truncate(d.hint, subFont, tw), subFont, tx, cy + SH(6), MRP.Fade(MRP.Color.OverlayMuted, alpha))
	end

	St.Pop(cardPush)

	return h, x, w
end

function St.Card(id, x, y, w, d)
	if d.panel or not (MRP.Draw.Screen and MRP.Draw.InScreen) or MRP.Draw.InScreen() then
		return paintCard(id, x, y, w, d)
	end

	return MRP.Draw.Screen(paintCard, id, x, y, w, d)
end





























MRP.HoldRing = MRP.HoldRing or {}

local HR = MRP.HoldRing
local HOLD_FLASH = 0.45

function HR.New()
	return { ring = 0, lastLabel = "", lastStart = 0, lastEnd = 0, flashAt = -99, flashLabel = "" }
end

local function holdKey()
	return MRP.Keys and MRP.Keys.Bind("+use") or "E"
end

 
local function holdSeconds(s)
	local text = ("%.1f s"):format(math.max(0, s)):gsub("%.", ",")
	return text
end

 
local function holdKeycap(cx, cy, alpha, on, name)
	name = isstring(name) and name or holdKey()
	local w = MRP.TextWidth(name, MRP.Font.HudStrong) + SH(6) * 2

	St.Key(name, cx - w / 2, cy, on ~= nil, on, alpha)
end

local function holdPill(cx, y, text, sub, alpha, col)
	local font, subFont = MRP.Font.HudStrong, MRP.Font.HudText
	local padX, padY = SH(8), SH(4.5)
	local tw = MRP.TextWidth(text, font)
	local sw = sub and (MRP.TextWidth(sub, subFont) + SH(4.5)) or 0
	local h = MRP.LineHeight("HudStrong") + padY * 2
	local w = tw + sw + padX * 2
	local x = cx - w / 2
	local fill = col or MRP.Color.OverlayBg
	local fg = col and St.InkOn(col) or MRP.Color.OverlayText

	St.Pill(x, y, w, h, fill, alpha)
	MRP.Draw.Text(text, font, math.Round(x + padX), math.Round(y + h / 2), MRP.Fade(fg, alpha),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if sub then
		MRP.Draw.Text(sub, subFont, math.Round(x + padX + tw + SH(4.5)), math.Round(y + h / 2),
			MRP.Fade(col and fg or MRP.Color.OverlayMuted, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

 
local NO_OPTS = {}

local function holdPaint(s, holding, startT, endT, label, o)
	o = o or NO_OPTS
	local now = CurTime()
	label = label or ""
	holding = holding and endT > startT

	 
	 
	if s.lastEnd > 0 and now >= s.lastEnd - 0.05
		and (not holding or startT >= s.lastEnd - 0.05) and s.lastLabel ~= "" then
		s.flashAt, s.flashLabel = now, s.lastLabel
		s.lastEnd = 0
	end

	if holding then
		s.lastLabel, s.lastStart, s.lastEnd = label, startT, endT
	elseif s.lastEnd > 0 and now < s.lastEnd - 0.05 then
		s.lastEnd = 0    
	end

	s.ring = MRP.Approach(s.ring, holding and 1 or 0, MRP.Speed.Fast)

	local cx, cy = ScrW() / 2, ScrH() / 2
	local radius, thick = SH(22), SH(4.5)
	local withPill, withFlash = o.pill ~= false, o.flash ~= false

	if o.small then
		cy = cy + SH(34)
		radius, thick = SH(11), SH(4)
		withPill, withFlash = false, false
	end

	local below = cy + radius + SH(MRP.Space.SM)
	local drawn = false

	if s.ring > 0.01 then
		local a = s.ring
		local r = radius * Lerp(a, 0.8, 1)    
		local frac = holding and math.Clamp((now - startT) / (endT - startT), 0, 1) or 1

		St.Circle(cx, cy, r + thick + SH(2), MRP.Color.OverlayBg, a)
		MRP.Draw.Arc(cx, cy, r, thick, 0, 360, MRP.Fade(MRP.Color.OverlayTrack, a))

		 
		if frac > 0.003 then
			MRP.Draw.Arc(cx, cy, r, thick, -90, -90 + 360 * frac, MRP.Fade(MRP.Brand.Peach, a))
		end

		if o.key ~= false and not o.small then
			holdKeycap(cx, cy, a, holding and MRP.Brand.Peach or nil, o.key)
		end

		if withPill and holding and label ~= "" then
			holdPill(cx, below, label, holdSeconds(endT - now), a)
		end

		drawn = true
	end

	local since = now - s.flashAt

	if withFlash and since < HOLD_FLASH then
		local t = since / HOLD_FLASH
		local e = 1 - (1 - t) ^ 3

		MRP.Draw.Arc(cx, cy, radius + SH(3) + SH(13) * e, SH(2) * (1 - t) + 1, 0, 360,
			MRP.Alpha(MRP.Color.Success, 230 * (1 - t)))

		if withPill and not holding and s.flashLabel ~= "" then
			local pushed = St.Push(cx, below + SH(12), 1 + 0.3 * St.Bounce(since, 0.35))
			holdPill(cx, below, s.flashLabel, "fait", 1 - t, MRP.Color.Success)
			St.Pop(pushed)
		end

		drawn = true
	end

	return drawn
end

function HR.Paint(s, holding, startT, endT, label, opts)
	if not MRP.Draw then return false end

	if MRP.Draw.Screen then
		return MRP.Draw.Screen(holdPaint, s, holding, startT or 0, endT or 0, label, opts)
	end

	return holdPaint(s, holding, startT or 0, endT or 0, label, opts)
end

