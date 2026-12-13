-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/cl_map.lua































local Geo = MRP_GPS.Geo
local Draw = MRP.Draw

 
 
 

local COOKIE = "mrp_gps_hidden"
local hidden

local function loadHidden()
	if hidden then return hidden end

	hidden = {}

	local ok, raw = pcall(cookie.GetString, COOKIE, "")
	local t = ok and isstring(raw) and raw ~= "" and util.JSONToTable(raw) or nil

	if istable(t) then
		for k, v in pairs(t) do
			if isstring(k) and #k <= 40 and v == true then hidden[k] = true end
		end
	end

	return hidden
end

function MRP_GPS.IsHidden(key) return loadHidden()[key] == true end

function MRP_GPS.SetHidden(key, state)
	local h = loadHidden()

	h[key] = state and true or nil

	pcall(cookie.Set, COOKIE, util.TableToJSON(h))
	hook.Run("MRP_GPS.LegendChanged", key, state)
end

 
function MRP_GPS.LegendRows()
	local rows = {
		{ key = "zones",   label = "Quartiers", icon = "layers" },
		{ key = "streets", label = "Rues",      icon = "pin" },
	}

	if MRP_Gang and MRP_Gang.ZoneList then
		rows[#rows + 1] = { key = "gang", label = "Territoires", icon = "shield" }
	end

	rows[#rows + 1] = { key = "markers", label = "Suivis", icon = "target" }

	for _, id in ipairs(MRP_GPS.POIOrder) do
		local t = MRP_GPS.POITypes[id]

		rows[#rows + 1] = { key = "poi:" .. id, label = t.label, icon = t.icon, accent = t.accent, poi = id }
	end

	return rows
end

 
 
 

local prepared

local function prepare()
	if prepared then return prepared end

	prepared = { zones = {}, streets = {}, bounds = nil }

	local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge

	local function grow(a, b, c, d)
		x0, y0, x1, y1 = math.min(x0, a), math.min(y0, b), math.max(x1, c), math.max(y1, d)
	end

	for _, s in ipairs(MRP_GPS.Shapes()) do
		if s.kind == "zone" and #s.pts >= 3 then
			local cx, cy = Geo.Centroid(s.pts)
			local bx0, by0, bx1, by1 = Geo.BBox(s.pts)

			prepared.zones[#prepared.zones + 1] = {
				shape = s, tris = Geo.Triangulate(s.pts), cx = cx, cy = cy,
				col = MRP_GPS.Color(s), w = bx1 - bx0,
			}

			grow(bx0, by0, bx1, by1)
		elseif s.kind == "street" and #s.pts >= 2 then
			prepared.streets[#prepared.streets + 1] = { shape = s }

			grow(Geo.BBox(s.pts, (s.width or 0) / 2))
		elseif s.kind == "poi" and s.pts[1] then
			grow(s.pts[1][1], s.pts[1][2], s.pts[1][1], s.pts[1][2])
		end
	end

	local c = MRP_GPS.Calib()

	if c then grow(c.x0, c.y0, c.x1, c.y1) end

	if x0 < x1 and y0 < y1 then prepared.bounds = { x0, y0, x1, y1 } end

	return prepared
end

hook.Add("MRP_GPS.Changed", "mrp_gps.Map", function() prepared = nil end)

 
 
 

local MAP = {}

local ZOOM_MAX = 0.6      
local DRAG_SLOP = 4       

function MAP:Init()
	self.S = MRP.S
	self.Fonts = { label = MRP.Font.Caption, name = MRP.Font.SmallStrong }
	self.cx, self.cy = 0, 0
	self.k = nil           
	self.follow = true
	self.Selected = nil

	self:SetMouseInputEnabled(true)
end

function MAP:SetScaler(fn) self.S = fn or MRP.S end
function MAP:SetFonts(t) for k, v in pairs(t or {}) do self.Fonts[k] = v end end

 
 
function MAP:ViewSize()
	if self.rtW then return self.rtW, self.rtH end

	return self:GetSize()
end

function MAP:ToScreen(x, y)
	local w, h = self:ViewSize()

	return w / 2 + (x - self.cx) * self.k, h / 2 - (y - self.cy) * self.k
end

function MAP:ToWorld(sx, sy)
	local w, h = self:GetSize()

	return self.cx + (sx - w / 2) / self.k, self.cy - (sy - h / 2) / self.k
end

 
function MAP:FitZoom()
	local w, h = self:GetSize()
	local b = prepare().bounds

	if not b or w <= 0 or h <= 0 then return 0.02 end

	return math.min(w / math.max(b[3] - b[1], 1), h / math.max(b[4] - b[2], 1)) * 0.92
end

function MAP:ClampZoom(k)
	local fit = self:FitZoom()

	return math.Clamp(k, math.min(fit, ZOOM_MAX) * 0.5, ZOOM_MAX)
end

 
function MAP:Recenter()
	self.follow = true
	self.k = self:ClampZoom(math.max(self:FitZoom() * 3, 0.08))
end

function MAP:ShowAll()
	local b = prepare().bounds

	self.follow = false
	self.k = self:FitZoom()

	if b then self.cx, self.cy = (b[1] + b[3]) / 2, (b[2] + b[4]) / 2 end
end

function MAP:ZoomBy(factor, sx, sy)
	local w, h = self:GetSize()

	sx, sy = sx or w / 2, sy or h / 2

	local wx, wy = self:ToWorld(sx, sy)

	self.k = self:ClampZoom(self.k * factor)

	 
	self.cx = wx - (sx - w / 2) / self.k
	self.cy = wy + (sy - h / 2) / self.k
end

function MAP:OnMouseWheeled(delta)
	local mx, my = self:CursorPos()

	self.follow = false
	self:ZoomBy(delta > 0 and 1.25 or 0.8, mx, my)

	return true
end

function MAP:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local mx, my = self:CursorPos()

	self.drag = { mx = mx, my = my, cx = self.cx, cy = self.cy, moved = false }
	self:MouseCapture(true)
end

function MAP:OnMouseReleased(code)
	if code ~= MOUSE_LEFT or not self.drag then return end

	local moved = self.drag.moved

	self.drag = nil
	self:MouseCapture(false)

	if not moved then self:Pick(self:CursorPos()) end
end

 
function MAP:Pick(mx, my)
	local best, bestD = nil, (self.S(18)) ^ 2

	for _, it in ipairs(self.drawn or {}) do
		local d = (it.sx - mx) ^ 2 + (it.sy - my) ^ 2

		if d < bestD then best, bestD = it, d end
	end

	self.Selected = best and best.item or nil

	if best then
		MRP.Play("Select")
		if self.OnPickPOI then self:OnPickPOI(best.item) end
	elseif self.OnPickNothing then
		self:OnPickNothing()
	end
end

function MAP:Think()
	if not self.k then
		if self:GetWide() <= 0 then return end
		self:Recenter()
	end

	local d = self.drag

	if d then
		local mx, my = self:CursorPos()

		if not d.moved and (math.abs(mx - d.mx) > DRAG_SLOP or math.abs(my - d.my) > DRAG_SLOP) then
			d.moved = true
			self.follow = false
		end

		if d.moved then
			self.cx = d.cx - (mx - d.mx) / self.k
			self.cy = d.cy + (my - d.my) / self.k
		end
	end

	if self.follow then
		local me = LocalPlayer()

		if IsValid(me) then
			local p = me:GetPos()

			self.cx = MRP.Approach(self.cx, p.x, MRP.Speed.Fast)
			self.cy = MRP.Approach(self.cy, p.y, MRP.Speed.Fast)
		end
	end
end

 
 
 

 
 
 
local function poly(verts)
	local s = 0
	local n = #verts

	for i = 1, n do
		local a, b = verts[i], verts[i % n + 1]
		s = s + a.x * b.y - b.x * a.y
	end

	if s < 0 then
		local r = {}
		for i = n, 1, -1 do r[#r + 1] = verts[i] end
		verts = r
	end

	surface.DrawPoly(verts)
end

 
 
 
local tri3 = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local quad4 = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }

local function triangle(ax, ay, bx, by, cx, cy)
	 
	if (bx - ax) * (cy - ay) - (by - ay) * (cx - ax) < 0 then bx, by, cx, cy = cx, cy, bx, by end

	local b = tri3
	b[1].x, b[1].y = ax, ay
	b[2].x, b[2].y = bx, by
	b[3].x, b[3].y = cx, cy

	surface.DrawPoly(b)
end

local function segment(ax, ay, bx, by, half)
	local dx, dy = bx - ax, by - ay
	local len = math.sqrt(dx * dx + dy * dy)

	if len < 0.01 then return end

	local nx, ny = -dy / len * half, dx / len * half
	local b = quad4

	b[1].x, b[1].y = ax + nx, ay + ny
	b[2].x, b[2].y = bx + nx, by + ny
	b[3].x, b[3].y = bx - nx, by - ny
	b[4].x, b[4].y = ax - nx, ay - ny

	 
	if (b[2].x - b[1].x) * (b[3].y - b[1].y) - (b[2].y - b[1].y) * (b[3].x - b[1].x) < 0 then
		b[2].x, b[2].y, b[4].x, b[4].y = b[4].x, b[4].y, b[2].x, b[2].y
	end

	surface.DrawPoly(b)
end

function MAP:PaintBackground(w, h)
	Draw.RoundedBox(0, 0, w, h, 0, MRP.Color.Sunken or MRP.Color.Surface)

	local c = MRP_GPS.Calib()

	if not c then return end

	self.calibMat = self.calibMat or {}

	local mat = self.calibMat[c.mat]

	if mat == nil then
		mat = Material(c.mat, "smooth")
		if mat:IsError() then mat = false end
		self.calibMat[c.mat] = mat
	end

	if not mat then return end

	local ax, ay = self:ToScreen(c.x0, c.y1)
	local bx, by = self:ToScreen(c.x1, c.y0)

	surface.SetMaterial(mat)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(ax, ay, bx - ax, by - ay)
end

function MAP:PaintZones(prep)
	if MRP_GPS.IsHidden("zones") then return end

	draw.NoTexture()

	for _, z in ipairs(prep.zones) do
		local pts = z.shape.pts
		local col = z.col

		surface.SetDrawColor(col.r, col.g, col.b, 46)

		for _, t in ipairs(z.tris) do
			local a, b, c = pts[t[1]], pts[t[2]], pts[t[3]]
			local ax, ay = self:ToScreen(a[1], a[2])
			local bx, by = self:ToScreen(b[1], b[2])
			local cx, cy = self:ToScreen(c[1], c[2])

			triangle(ax, ay, bx, by, cx, cy)
		end

		surface.SetDrawColor(col.r, col.g, col.b, 170)

		local n = #pts

		for i = 1, n do
			local a, b = pts[i], pts[i % n + 1]
			local ax, ay = self:ToScreen(a[1], a[2])
			local bx, by = self:ToScreen(b[1], b[2])

			surface.DrawLine(ax, ay, bx, by)
		end
	end
end

 
 
 
function MAP:PaintStreets(prep)
	if MRP_GPS.IsHidden("streets") then return end
	if #prep.streets == 0 then return end

	local minHalf = self.S(1.5)

	Draw.MaskStart()

	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 255)

	for _, st in ipairs(prep.streets) do
		local s = st.shape
		local half = math.max((s.width or 0) / 2 * self.k, minHalf)
		local pts = s.pts

		for i = 1, #pts - 1 do
			local ax, ay = self:ToScreen(pts[i][1], pts[i][2])
			local bx, by = self:ToScreen(pts[i + 1][1], pts[i + 1][2])

			segment(ax, ay, bx, by, half)
		end

		 
		for i = 2, #pts - 1 do
			local x, y = self:ToScreen(pts[i][1], pts[i][2])
			Draw.Circle(x, y, half, color_white)
		end

		draw.NoTexture()
		surface.SetDrawColor(255, 255, 255, 255)
	end

	Draw.MaskContent()

	local w, h = self:ViewSize()
	Draw.RoundedBox(0, 0, w, h, 0, MRP.Alpha(MRP.Color.Text, 70))

	Draw.MaskEnd()
end

function MAP:PaintGang()
	if MRP_GPS.IsHidden("gang") then return end
	if not (MRP_Gang and MRP_Gang.ZoneList) then return end

	for _, z in ipairs(MRP_Gang.ZoneList) do
		if z.pos and z.radius then
			local x, y = self:ToScreen(z.pos.x, z.pos.y)
			local r = z.radius * self.k
			local col = (z.owner and z.owner > 0 and z.ownerColor and MRP_Gang.Color)
				and MRP_Gang.Color(z.ownerColor) or MRP.Color.TextMuted

			Draw.Circle(x, y, r, MRP.Alpha(col, 34))
			Draw.Arc(x, y, r, math.max(self.S(1.5), 1), 0, 360, MRP.Alpha(col, 170))

			 
			 
			 
			local mine = z.raid and MRP_Gang.Mine and MRP_Gang.Mine()

			if mine and (mine.id == z.owner or mine.id == z.claimer) then
				local pulse = 0.5 + 0.5 * math.sin(CurTime() * 6)

				Draw.Circle(x, y, r, MRP.Alpha(MRP.Color.Danger, 30 + 60 * pulse))
				Draw.Arc(x, y, r, math.max(self.S(3), 2), 0, 360,
					MRP.Alpha(MRP.Color.Danger, 120 + 135 * pulse))
			end
		end
	end
end














 
local function along(path, cum, s)
	local n = #path

	s = math.Clamp(s, 0, cum[n])

	local i = 1
	while i < n - 1 and cum[i + 1] < s do i = i + 1 end

	local a, b = path[i], path[i + 1]
	local seg = cum[i + 1] - cum[i]
	local t = seg > 0 and (s - cum[i]) / seg or 0

	return a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t
end

local function overlaps(boxes, b)
	for _, o in ipairs(boxes) do
		if b[1] < o[3] and b[3] > o[1] and b[2] < o[4] and b[4] > o[2] then return true end
	end

	return false
end

 
 
local glyphM, glyphC, glyphA = Matrix(), Vector(), Angle()

local function glyphAt(self, ch, font, x, y, ang, col)
	local ox, oy = 0, 0
	if not self.rtW then ox, oy = self:LocalToScreen(0, 0) end

	local m, c = glyphM, glyphC

	m:Identity()
	c:SetUnpacked(ox + x, oy + y, 0)
	m:Translate(c)
	glyphA:SetUnpacked(0, ang, 0)
	m:Rotate(glyphA)
	c:Negate()
	m:Translate(c)

	cam.PushModelMatrix(m, true)
		Draw.Text(ch, font, x, y, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.PopModelMatrix()
end

function MAP:PaintStreetNames(prep, w, h, boxes)
	local fs = self.Fonts.label
	local col = MRP.Color.Ink
	local minHalf = self.S(1.5)

	surface.SetFont(fs)

	local _, fh = surface.GetTextSize("Hg")

	for _, st in ipairs(prep.streets) do
		local s = st.shape
		local name = s.name or ""
		local half = math.max((s.width or 0) / 2 * self.k, minHalf)

		 
		if name ~= "" and half * 2 >= fh * 0.85 then
			local path, cum = {}, { 0 }

			for i, p in ipairs(s.pts) do
				local x, y = self:ToScreen(p[1], p[2])
				path[i] = { x, y }

				if i > 1 then
					local q = path[i - 1]
					cum[i] = cum[i - 1] + math.sqrt((x - q[1]) ^ 2 + (y - q[2]) ^ 2)
				end
			end

			local L = cum[#path]
			local tw = surface.GetTextSize(name)

			if L >= tw * 1.15 then
				local copies = math.max(1, math.floor(L / (tw * 4)))

				for c = 1, copies do
					local mid = L * (c - 0.5) / copies
					local s0, s1 = mid - tw / 2, mid + tw / 2
					local ax, ay = along(path, cum, s0)
					local bx, by = along(path, cum, s1)

					 
					if (bx - ax) ^ 2 + (by - ay) ^ 2 >= (tw * 0.7) ^ 2 then
						 
						local rev = bx < ax
						local glyphs, pos = {}, 0
						local box = { math.huge, math.huge, -math.huge, -math.huge }

						for _, code in utf8.codes(name) do
							local ch = utf8.char(code)
							local cw = surface.GetTextSize(ch)
							local at = rev and (s1 - pos - cw / 2) or (s0 + pos + cw / 2)
							local x, y = along(path, cum, at)

							 
							 
							local span = math.max(cw, fh * 0.5)
							local px, py = along(path, cum, at - span)
							local nx, ny = along(path, cum, at + span)
							local ang = math.deg(math.atan2(ny - py, nx - px)) + (rev and 180 or 0)

							glyphs[#glyphs + 1] = { ch, x, y, ang }
							pos = pos + cw

							box[1], box[2] = math.min(box[1], x - fh / 2), math.min(box[2], y - fh / 2)
							box[3], box[4] = math.max(box[3], x + fh / 2), math.max(box[4], y + fh / 2)
						end

						local inside = box[3] > 0 and box[1] < w and box[4] > 0 and box[2] < h

						if inside and not overlaps(boxes, box) then
							boxes[#boxes + 1] = box

							for _, g in ipairs(glyphs) do glyphAt(self, g[1], fs, g[2], g[3], g[4], col) end
						end
					end
				end
			end
		end
	end
end

function MAP:PaintLabels(prep, w, h)
	local fz = self.Fonts.name
	local boxes = {}

	if not MRP_GPS.IsHidden("streets") then self:PaintStreetNames(prep, w, h, boxes) end

	if not MRP_GPS.IsHidden("zones") then
		for _, z in ipairs(prep.zones) do
			 
			 
			local tw = MRP.TextWidth(z.shape.name, fz)

			if z.w * self.k > tw * 1.1 then
				local x, y = self:ToScreen(z.cx, z.cy)
				local th = draw.GetFontHeight(fz)
				local box = { x - tw / 2, y - th / 2, x + tw / 2, y + th / 2 }

				if x > -50 and x < w + 50 and y > -20 and y < h + 20 and not overlaps(boxes, box) then
					boxes[#boxes + 1] = box
					Draw.Text(z.shape.name, fz, x, y, MRP.Alpha(MRP.Color.Text, 200),
						TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
		end
	end
end

 
 
local function glyph(icon, x, y, size, col)
	local off = math.max(1, math.floor(size / 14))

	MRP.Icon(icon, x - size / 2 + off, y - size / 2 + off, size, MRP.Alpha(MRP.Brand.Ink, 200))
	MRP.Icon(icon, x - size / 2, y - size / 2, size, col)
end

function MAP:PaintPOIs(w, h)
	local size = self.S(18)
	local drawn = self.drawn

	for _, p in ipairs(MRP_GPS.POIs()) do
		if not MRP_GPS.IsHidden("poi:" .. p.ptype) then
			local t = MRP_GPS.POITypes[p.ptype] or MRP_GPS.POITypes.autre
			local x, y = self:ToScreen(p.pos.x, p.pos.y)

			if x > -size and x < w + size and y > -size and y < h + size then
				local a = MRP.AccentById and MRP.AccentById[t.accent]

				glyph(t.icon, x, y, size, a and a.col or MRP.Color.Text)

				drawn[#drawn + 1] = { sx = x, sy = y, item = p }

				if self.Selected == p then
					Draw.Text(p.name, self.Fonts.name, x, y + size * 0.8, MRP.Color.Text,
						TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
				end
			end
		end
	end
end

function MAP:PaintMarkers(w, h)
	local list = {}

	hook.Run("MRP_GPS.MapMarkers", function(m)
		if istable(m) and isvector(m.pos) and #list < 200 then list[#list + 1] = m end
	end)

	local size = self.S(20)
	local drawn = self.drawn

	for _, m in ipairs(list) do
		if not MRP_GPS.IsHidden(m.layer or "markers") then
			local x, y = self:ToScreen(m.pos.x, m.pos.y)

			if x > -size and x < w + size and y > -size and y < h + size then
				glyph(m.icon or "target", x, y, size, m.col or MRP.Color.Warning)

				drawn[#drawn + 1] = { sx = x, sy = y, item = m }

				if m.label and (self.Selected == m or m.showLabel) then
					Draw.Text(m.label, self.Fonts.name, x, y + size * 0.8, MRP.Color.Text,
						TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
				end
			end
		end
	end
end

 
function MAP:PaintWaypoint(w, h)
	local wp = (MRP_GPS.Balise and MRP_GPS.Balise()) or (MRP_Phone and MRP_Phone.Waypoint)

	if not (wp and isvector(wp.pos)) then return end

	local size = self.S(22)
	local x, y = self:ToScreen(wp.pos.x, wp.pos.y)

	x, y = math.Clamp(x, size / 2, w - size / 2), math.Clamp(y, size / 2, h - size / 2)

	glyph("pin", x, y - size / 3, size, MRP.Color.Danger)
end

 
function MAP:PaintPlayer()
	local me = LocalPlayer()

	if not IsValid(me) then return end

	local p = me:GetPos()
	local x, y = self:ToScreen(p.x, p.y)
	local yaw = math.rad(me:EyeAngles().y)
	local s = self.S(10)

	 
	local fx, fy = math.cos(yaw), -math.sin(yaw)
	local lx, ly = -fy, fx

	draw.NoTexture()

	surface.SetDrawColor(MRP.Brand.Ink)
	poly({
		{ x = x + fx * s * 1.35, y = y + fy * s * 1.35 },
		{ x = x - fx * s * 0.9 + lx * s * 1.05, y = y - fy * s * 0.9 + ly * s * 1.05 },
		{ x = x - fx * s * 0.9 - lx * s * 1.05, y = y - fy * s * 0.9 - ly * s * 1.05 },
	})

	surface.SetDrawColor(MRP.Brand.Coral)
	poly({
		{ x = x + fx * s, y = y + fy * s },
		{ x = x - fx * s * 0.6 + lx * s * 0.75, y = y - fy * s * 0.6 + ly * s * 0.75 },
		{ x = x - fx * s * 0.6 - lx * s * 0.75, y = y - fy * s * 0.6 - ly * s * 0.75 },
	})
end
















local cacheVar = CreateClientConVar("mrp_gps_cache", "1", true, false,
	"Fond de la carte GPS garde en texture (1) ou redessine a chaque image (0)")

local RT_MAX = 2
local rts, rtCount = {}, 0

local function baseTexture(w, h)
	local k = w * 65536 + h
	local e = rts[k]
	if e then return e end
	if rtCount >= RT_MAX then return nil end

	local name = "mrp_gps_map_" .. w .. "x" .. h
	local rt = GetRenderTargetEx(name, w, h, RT_SIZE_NO_CHANGE, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)   

	e = {
		rt = rt, w = w, h = h,
		mat = CreateMaterial(name, "UnlitGeneric", {
			["$basetexture"] = rt:GetName(),
			["$vertexcolor"] = 1,
			["$vertexalpha"] = 1,
			["$ignorez"] = 1,
		}),
	}

	rts[k] = e
	rtCount = rtCount + 1

	return e
end

local blitBuf = { { x = 0, y = 0, u = 0, v = 0 }, { x = 0, y = 0, u = 1, v = 0 },
	{ x = 0, y = 0, u = 1, v = 1 }, { x = 0, y = 0, u = 0, v = 1 } }

 
local function blit(mat, x, y, w, h)
	local b = blitBuf
	b[1].x, b[1].y = x, y
	b[2].x, b[2].y = x + w, y
	b[3].x, b[3].y = x + w, y + h
	b[4].x, b[4].y = x, y + h

	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(mat)
	surface.DrawPoly(b)
end

 
local function gangPulsing()
	if MRP_GPS.IsHidden("gang") or not (MRP_Gang and MRP_Gang.ZoneList and MRP_Gang.Mine) then return false end

	local mine

	for _, z in ipairs(MRP_Gang.ZoneList) do
		if z.raid and z.pos and z.radius then
			mine = mine or MRP_Gang.Mine()
			if mine and (mine.id == z.owner or mine.id == z.claimer) then return true end
		end
	end

	return false
end

 
local function baseSignature(self, prep)
	local n = 0

	if MRP_GPS.IsHidden("zones") then n = n + 1 end
	if MRP_GPS.IsHidden("streets") then n = n + 2 end
	if MRP_GPS.IsHidden("gang") then n = n + 4 end

	if MRP_Gang and MRP_Gang.ZoneList then
		for i, z in ipairs(MRP_Gang.ZoneList) do
			n = n + i * 7 + (z.owner or 0) * 13 + (z.radius or 0) * 0.37
				+ (z.pos and (z.pos.x * 0.011 + z.pos.y * 0.017) or 0)
			local c = z.ownerColor
			if istable(c) then n = n + (c.r or 0) * 0.5 + (c.g or 0) * 0.25 + (c.b or 0) * 0.125
			elseif isnumber(c) then n = n + c * 0.03 end
		end
	end

	return n
end

local function sameColor(a, b)
	return b ~= nil and a.r == b[1] and a.g == b[2] and a.b == b[3]
end

 
 
 
function MAP:PaintCached(prep, w, h)
	if not cacheVar:GetBool() or w < 16 or h < 16 then return false end
	if render.GetRenderTarget() ~= nil then return false end
	if Draw.InMask and Draw.InMask() then return false end
	if gangPulsing() then return false end

	w, h = math.floor(w), math.floor(h)

	local margin = math.floor(math.max(w, h) * 0.35)
	local e = baseTexture(w + margin * 2, h + margin * 2)
	if not e then return false end

	local c = self.cache
	local sig = baseSignature(self, prep)
	local bg = MRP.Color.Sunken or MRP.Color.Surface
	local fg = MRP.Color.Text

	 
	local dx = c and (c.cx - self.cx) * self.k or 0
	local dy = c and (self.cy - c.cy) * self.k or 0

	local stale = not c or c.e ~= e or c.k ~= self.k or c.prep ~= prep or c.sig ~= sig
		or c.w ~= w or c.h ~= h or c.label ~= self.Fonts.label or c.name ~= self.Fonts.name
		or not sameColor(bg, c.bg) or not sameColor(fg, c.fg)
		or c.scrW ~= ScrW() or c.scrH ~= ScrH()
		or math.abs(dx) > margin - 2 or math.abs(dy) > margin - 2

	if stale then
		c = {
			e = e, k = self.k, prep = prep, sig = sig, w = w, h = h, cx = self.cx, cy = self.cy,
			label = self.Fonts.label, name = self.Fonts.name, scrW = ScrW(), scrH = ScrH(),
			bg = { bg.r, bg.g, bg.b }, fg = { fg.r, fg.g, fg.b },
		}
		self.cache = c
		dx, dy = 0, 0

		local alpha = surface.GetAlphaMultiplier()
		surface.SetAlphaMultiplier(1)
		local clip = DisableClipping(true)

		self.rtW, self.rtH = e.w, e.h

		render.PushRenderTarget(e.rt)
		render.Clear(0, 0, 0, 255, true, true)
		cam.Start2D()
			 
			 
			render.OverrideAlphaWriteEnable(true, false)
			local ok, err = pcall(function()
				self:PaintBackground(e.w, e.h)
				self:PaintZones(prep)
				self:PaintStreets(prep)
				self:PaintGang()
				self:PaintLabels(prep, e.w, e.h)
			end)
			render.OverrideAlphaWriteEnable(false)
		cam.End2D()
		render.PopRenderTarget()

		self.rtW, self.rtH = nil, nil

		DisableClipping(clip)
		surface.SetAlphaMultiplier(alpha)

		if not ok then
			self.cache = nil
			ErrorNoHalt("[mrp_gps] fond de carte : " .. tostring(err) .. "\n")
			return false
		end
	end

	 
	blit(e.mat, math.Round(w / 2 - e.w / 2 + dx), math.Round(h / 2 - e.h / 2 + dy), e.w, e.h)

	return true
end

function MAP:Paint(w, h)
	if not self.k then return end

	local prep = prepare()

	self.drawn = {}

	if not self:PaintCached(prep, w, h) then
		self:PaintBackground(w, h)
		self:PaintZones(prep)
		self:PaintStreets(prep)
		self:PaintGang()
		self:PaintLabels(prep, w, h)
	end

	self:PaintPOIs(w, h)
	self:PaintMarkers(w, h)
	self:PaintWaypoint(w, h)
	self:PaintPlayer()

	 
	if not prep.bounds then
		local pad = MRP.S(MRP.Space.SM)
		local bw = math.min(w - MRP.S(MRP.Space.LG) * 2, MRP.S(520))
		local bh = MRP.S(60)
		local bx, by = (w - bw) / 2, (h - bh) / 2
		local s = math.min(MRP.S(38), bh - pad * 2)
		local tx = bx + pad + s + pad
		local room = bx + bw - pad - tx

		Draw.Dashed(bx, by, bw, bh, MRP.S(MRP.Radius.MD))
		Draw.IconTile("pin", bx + pad, by + (bh - s) / 2, s, true)
		Draw.Text(MRP.Truncate(MRP.Upper("Aucun quartier"), MRP.Font.Micro, room), MRP.Font.Micro,
			tx, by + bh / 2 - MRP.S(10), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		Draw.Text(MRP.Truncate("Cette carte n'a pas encore de quartiers tracés", MRP.Font.Small, room), MRP.Font.Small,
			tx, by + bh / 2 + MRP.S(11), MRP.Color.TextDisabled, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPGPSMap", MAP, "Panel")

