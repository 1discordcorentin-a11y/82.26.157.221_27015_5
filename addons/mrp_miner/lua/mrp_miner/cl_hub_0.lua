-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_hub.lua














local M = MRP_Miner

local OUT_NAME = { [0] = "gardé", [1] = "sortie A", [2] = "sortie B", [3] = "sortie C", [4] = "auto" }
 
 
local OUT_CHOICES = { { 4, "Auto" }, { 1, "A" }, { 2, "B" }, { 3, "C" }, { 0, "Gardé" } }
local OUT_CYCLE = { 4, 1, 2, 3, 0 }
local PORT_LETTER = { "A", "B", "C" }
local KIND_ICON = { hub = "filter", crusher = "tool", smelter = "gauge", press = "layers", packer = "box", plant = "sparkle" }
local KIND_ORDER = { hub = 1, crusher = 2, smelter = 3, press = 4, packer = 5, plant = 6 }
local KIND_NAME = { packer = "Emballeur", plant = "Centrale à charbon", crusher = "Concasseur", smelter = "Fonderie", press = "Presse", splitter = "Répartiteur", hub = "Centrale" }

local map     

local function request(hub)
	net.Start("mrp_miner.HubMap")
		net.WriteEntity(hub)
	net.SendToServer()
end

local function set(hub, what, ore, target)
	net.Start("mrp_miner.HubSet")
		net.WriteEntity(hub)
		net.WriteUInt(what, 2)
		net.WriteUInt(ore, 3)
		net.WriteUInt(target or 0, 32)
	net.SendToServer()
end

net.Receive("mrp_miner.HubMap", function()
	local m = { hub = net.ReadEntity(), objs = {}, routes = {} }

	for k = 1, net.ReadUInt(8) do
		local o = {
			id = net.ReadUInt(32), kind = MRP.Net.ReadString(16), variant = net.ReadUInt(4),
			x = net.ReadFloat(), y = net.ReadFloat(), yaw = net.ReadFloat(),
		}
		o.ent = net.ReadEntity()
		o.reversed = net.ReadBool()
		if net.ReadBool() then
			o.routes = {}
			for i = 1, M.SLOTS do o.routes[i] = net.ReadUInt(3) end
		end
		m.objs[k] = o
	end

	for i = 1, M.SLOTS do
		local r = { out = net.ReadUInt(3) }
		r.used = net.ReadUInt(2)
		if net.ReadBool() then
			r.ok = net.ReadBool()
			r.dest = MRP.Net.ReadString(16)
			r.pts = {}
			for k = 1, net.ReadUInt(7) do r.pts[k] = { x = net.ReadFloat(), y = net.ReadFloat() } end
		end
		m.routes[i] = r
	end

	map = m
	if IsValid(M.HubFrame) and M.HubFrame.Refresh then M.HubFrame:Refresh() end
end)

 
local function partTrack(o)
	local part = o.kind == "part" and M.Parts[o.variant]
	if not part or not part.track then return nil end
	local out = {}
	for k, v in ipairs(part.track) do
		local w = M.Rot2(v, o.yaw)
		out[k] = { x = o.x + w.x, y = o.y + w.y }
	end
	return out
end

function M.OpenHub(hub)
	if not IsValid(hub) then return end
	if IsValid(M.HubFrame) then M.HubFrame:Close() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Centrale de tri")
	f:SetSubtitle("Où part chaque minerai, où en est chaque machine")
	f:SetResponsiveSize(0.78, 0.86, 980, 680, 1640, 1040)
	f:Open()
	M.HubFrame = f

	local selected = 1
	local hover           

	 
	local side = vgui.Create("Panel", f.Body)
	side:Dock(RIGHT)
	side:SetWide(MRP.S(340))
	side:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)

	local cards = vgui.Create("MRPScrollPanel", side)
	cards:Dock(FILL)
	cards:SetItemSpacing(MRP.S(MRP.Space.SM))

	local legend = vgui.Create("MRPLabel", side)
	legend:Dock(BOTTOM)
	legend:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	legend:SetRole("Small")
	legend:SetColor(MRP.Color.TextMuted)
	legend:SetWrap(true)
	legend:SetAutoHeight(true)
	legend:SetText("Sur le plan : cliquez un répartiteur pour orienter le minerai choisi, un tapis pour inverser son sens. Molette : zoomer - glisser : déplacer - clic molette : recentrer.")

	 
	local left = vgui.Create("Panel", f.Body)
	left:Dock(FILL)

	 
	local strip = vgui.Create("Panel", left)
	strip:Dock(BOTTOM)
	strip:SetTall(0)
	strip:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)

	local canvas = vgui.Create("Panel", left)
	canvas:Dock(FILL)

	 
	 
	local function hubYaw()
		for _, o in ipairs(map and map.objs or {}) do
			if o.kind == "hub" and o.ent == hub then return o.yaw end
		end
		for _, o in ipairs(map and map.objs or {}) do if o.kind == "hub" then return o.yaw end end
		return 0
	end

	 
	 
	local view = { zoom = 1, ox = 0, oy = 0 }
	local ZOOM_MIN, ZOOM_MAX = 0.6, 10

	local function frame(w, h)
		local a = -math.rad(hubYaw())
		local ca, sa = math.cos(a), math.sin(a)
		local function turn(x, y) return x * ca - y * sa, x * sa + y * ca end
		local minx, miny, maxx, maxy = math.huge, math.huge, -math.huge, -math.huge
		for _, o in ipairs(map and map.objs or {}) do
			local x, y = turn(o.x, o.y)
			minx, miny = math.min(minx, x), math.min(miny, y)
			maxx, maxy = math.max(maxx, x), math.max(maxy, y)
		end
		if minx == math.huge then return nil end
		local pad = MRP.S(64)
		local s = math.min((w - pad * 2) / math.max(maxx - minx, 200), (h - pad * 2) / math.max(maxy - miny, 200)) * view.zoom
		local cx, cy = (minx + maxx) / 2, (miny + maxy) / 2
		local ox, oy = view.ox, view.oy
		return function(x, y)
			x, y = turn(x, y)
			return w / 2 + ox + (x - cx) * s, h / 2 + oy - (y - cy) * s
		end, s
	end

	local function line(x1, y1, x2, y2, t, col) MRP.Draw.Stroke(x1, y1, x2, y2, t, col, true) end

	 
	local function thin(pts)
		if #pts <= 2 then return pts end
		local out = { pts[1] }
		for k = 2, #pts - 1 do
			local a, b, c = out[#out], pts[k], pts[k + 1]
			local far = (b.x - a.x) ^ 2 + (b.y - a.y) ^ 2 > 9
			local cross = math.abs((b.x - a.x) * (c.y - b.y) - (b.y - a.y) * (c.x - b.x))
			if far and cross > 2 then out[#out + 1] = b end
		end
		out[#out + 1] = pts[#pts]
		return out
	end

	 
	local infoCache = {}
	local function machineInfo(e)
		if not IsValid(e) then return nil end
		local c = infoCache[e]
		if not c or c.t < CurTime() then
			local info, state, col = M.MachineInfo(e, false)
			c = { t = CurTime() + 0.25, info = info, state = state, col = col }
			infoCache[e] = c
		end
		return c.info, c.state, c.col
	end

	 
	 
	local function flow(pts, gap, speed, r, col)
		local total = 0
		for k = 2, #pts do total = total + math.Distance(pts[k - 1].x, pts[k - 1].y, pts[k].x, pts[k].y) end
		if total < 1 then return end
		local offset = (CurTime() * speed) % gap
		local d, k, acc = offset, 2, 0
		while d < total and k <= #pts do
			local a, b = pts[k - 1], pts[k]
			local seg = math.Distance(a.x, a.y, b.x, b.y)
			if d <= acc + seg then
				local t = seg > 0 and (d - acc) / seg or 0
				MRP.Draw.Circle(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, r, col)
				d = d + gap
			else
				acc = acc + seg
				k = k + 1
			end
		end
	end

	function canvas:Paint(w, h)
		local r = MRP.S(MRP.Radius.XL)
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Sunken)

		 
		local step = MRP.S(28)
		local dot = MRP.Alpha and MRP.Alpha(MRP.Color.Border, 140) or MRP.Color.Border
		for gx = step, w - 1, step do
			for gy = step, h - 1, step do surface.SetDrawColor(dot) surface.DrawRect(gx, gy, 2, 2) end
		end

		if not map then
			MRP.Draw.Text("Chargement du plan…", MRP.Font.Body, w / 2, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end

		local P, s = frame(w, h)
		local cacheKey = ("%s:%d:%d:%.4f:%d:%d"):format(tostring(map), w, h, view.zoom, view.ox, view.oy)
		if not P then
			 
			local m, pad = MRP.S(MRP.Space.MD), MRP.S(MRP.Space.SM)
			local bw, bh = w - m * 2, MRP.S(60)
			local ts = MRP.S(38)
			MRP.Draw.Dashed(m, m, bw, bh, MRP.S(MRP.Radius.MD))
			MRP.Draw.IconTile("plan", m + pad, m + (bh - ts) / 2, ts, true)
			local tx = m + pad + ts + pad
			local room = m + bw - pad - tx
			MRP.Draw.Text(MRP.Truncate(MRP.Upper("Réseau vide"), MRP.Font.Micro, room), MRP.Font.Micro,
				tx, m + bh / 2 - MRP.S(10), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(MRP.Truncate("Rien n'est encore relié à la centrale", MRP.Font.Small, room), MRP.Font.Small,
				tx, m + bh / 2 + MRP.S(11), MRP.Color.TextDisabled, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return
		end

		local mx, my = self:CursorPos()
		hover = nil
		 
		if view.drag then mx, my = -9999, -9999 end

		 
		for _, o in ipairs(map.objs) do
			local ports = o.kind ~= "part" and M.Ports[o.kind]
			if ports then
				local x0, y0 = P(o.x, o.y)
				for _, port in ipairs(ports) do
					local wpos = M.Rot2(port.pos, o.yaw)
					local x1, y1 = P(o.x + wpos.x, o.y + wpos.y)
					local belt = port.type ~= "pipe" and port.type ~= "presstop" and port.type ~= "pour"
					line(x0, y0, x1, y1, belt and math.max(6, 22 * s) or math.max(3, 6 * s), MRP.Color.Elevated)
				end
			end
		end

		 
		for _, o in ipairs(map.objs) do
			 
			 
			if o.cacheKey ~= cacheKey then
				o.cacheKey, o.cachePts = cacheKey, nil
				local tr = partTrack(o)
				if tr then
					local pts = {}
					for k, v in ipairs(tr) do local x, y = P(v.x, v.y) pts[k] = { x = x, y = y } end
					o.cachePts = thin(pts)
				end
			end
			o.screen = nil
			local pts = o.cachePts
			if pts then
				if M.IsBelt(o.variant) then
					local hot = false
					for k = 2, #pts do
						local a, b = pts[k - 1], pts[k]
						local dx, dy = b.x - a.x, b.y - a.y
						local L2 = dx * dx + dy * dy
						local t = L2 > 0 and math.Clamp(((mx - a.x) * dx + (my - a.y) * dy) / L2, 0, 1) or 0
						if (mx - a.x - dx * t) ^ 2 + (my - a.y - dy * t) ^ 2 < MRP.S(10) ^ 2 then hot = true end
					end
					if hot then hover = o end
					for k = 2, #pts do line(pts[k - 1].x, pts[k - 1].y, pts[k].x, pts[k].y, math.max(6, 22 * s), hot and MRP.Color.Border or MRP.Color.Elevated) end
					local forward = M.BeltInPort(o.variant, o.reversed and -1 or 1) == 1
					local dir = forward and pts or table.Reverse(pts)
					flow(dir, MRP.S(16), MRP.S(26), MRP.S(1.6), MRP.Color.TextMuted)
					o.screen = pts
				else
					for k = 2, #pts do line(pts[k - 1].x, pts[k - 1].y, pts[k].x, pts[k].y, math.max(3, 6 * s), MRP.Color.Elevated) end
				end
			end
		end

		 
		local function routePts(i)
			local rt = map.routes[i]
			if not rt or not rt.pts or #rt.pts < 2 then return nil, rt end
			if rt.cacheKey ~= cacheKey then
				local pts = {}
				for k, v in ipairs(rt.pts) do local x, y = P(v.x, v.y) pts[k] = { x = x, y = y } end
				rt.cacheKey, rt.cachePts = cacheKey, thin(pts)
				local e = rt.cachePts[#rt.cachePts]
				rt.sig = ("%d:%d:%d"):format(#rt.cachePts, e.x, e.y)
			end
			return rt.cachePts, rt
		end
		 
		local drawn = {}
		for i = 1, M.SLOTS do
			if i ~= selected then
				local pts, rt = routePts(i)
				if pts and not drawn[rt.sig] then
					drawn[rt.sig] = true
					local c = M.Slot(i).color
					for k = 2, #pts do line(pts[k - 1].x, pts[k - 1].y, pts[k].x, pts[k].y, MRP.S(2), Color(c.r, c.g, c.b, 60)) end
				end
			end
		end
		local pts, rt = routePts(selected)
		if pts then
			local c = M.Slot(selected).color
			for k = 2, #pts do line(pts[k - 1].x, pts[k - 1].y, pts[k].x, pts[k].y, MRP.S(9), Color(c.r, c.g, c.b, 45)) end
			for k = 2, #pts do line(pts[k - 1].x, pts[k - 1].y, pts[k].x, pts[k].y, MRP.S(3.5), c) end
			flow(pts, MRP.S(30), MRP.S(60), MRP.S(3.2), color_white)
			local e = pts[#pts]
			MRP.Draw.Circle(e.x, e.y, MRP.S(6), rt.ok and c or MRP.Color.Danger)
		end

		 
		 
		 
		local u = MRP.S(11)
		local gapMin = math.huge
		local tiles = {}
		for _, o in ipairs(map.objs) do
			if o.kind ~= "part" and o.kind ~= "splitter" then
				local x, y = P(o.x, o.y)
				for _, t in ipairs(tiles) do gapMin = math.min(gapMin, math.max(math.abs(t.x - x), math.abs(t.y - y))) end
				tiles[#tiles + 1] = { x = x, y = y }
			end
		end
		local tile = math.Clamp(gapMin - MRP.S(6), MRP.S(22), MRP.S(42) * math.Clamp(view.zoom, 1, 2.5))    
		local labels = gapMin >= MRP.S(84)
		for _, o in ipairs(map.objs) do
			if o.kind ~= "part" then
				local x, y = P(o.x, o.y)
				o.sx, o.sy = x, y
				if o.kind == "splitter" then
					local out = o.routes and o.routes[selected] or 2
					local near = (mx - x) ^ 2 + (my - y) ^ 2 < MRP.S(18) ^ 2
					if near then hover = o end
					MRP.Draw.Circle(x, y, MRP.S(15), near and MRP.Color.Border or MRP.Color.Surface)
					MRP.Draw.Circle(x, y, MRP.S(13), MRP.Color.Surface)
					if out == 0 then
						line(x - u * 0.45, y - u * 0.45, x + u * 0.45, y + u * 0.45, MRP.S(2.4), MRP.Color.Danger)
						line(x - u * 0.45, y + u * 0.45, x + u * 0.45, y - u * 0.45, MRP.S(2.4), MRP.Color.Danger)
					else
						local a = math.rad(o.yaw + M.Ports.splitter[out].dir - hubYaw())
						local dx, dy = math.cos(a), -math.sin(a)
						local c = M.Slot(selected).color
						line(x - dx * u * 0.55, y - dy * u * 0.55, x + dx * u * 0.6, y + dy * u * 0.6, MRP.S(2.4), c)
						for _, side_ in ipairs({ 2.4, -2.4 }) do
							local b = a + math.pi + side_ * 0.25
							line(x + dx * u * 0.6, y + dy * u * 0.6, x + dx * u * 0.6 + math.cos(b) * u * 0.45, y + dy * u * 0.6 - math.sin(b) * u * 0.45, MRP.S(2.4), c)
						end
					end
				else
					local hub_ = o.kind == "hub"
					local size = hub_ and math.min(tile * 1.2, MRP.S(50) * math.Clamp(view.zoom, 1, 2.5)) or tile
					local over = math.abs(mx - x) <= size / 2 and math.abs(my - y) <= size / 2
					if over and o.kind ~= "hub" then hover = o end
					local rr = MRP.S(MRP.Radius.LG)
					if hub_ then
						MRP.Draw.GradientRounded(x - size / 2, y - size / 2, size, size, rr, MRP.Grad.Brand)
					else
						MRP.Draw.RoundedBox(x - size / 2, y - size / 2, size, size, rr, MRP.Color.Surface)
						MRP.Draw.Outline(x - size / 2, y - size / 2, size, size, rr, MRP.S(1), MRP.Color.Border)
					end
					local isz = size * 0.52
					MRP.Icon(KIND_ICON[o.kind] or "tool", x - isz / 2, y - isz / 2, isz, hub_ and MRP.Color.TextOnBrand or MRP.Color.Text)
					 
					local _, _, col = machineInfo(o.ent)
					if col and not hub_ then
						MRP.Draw.Circle(x + size / 2 - MRP.S(4), y - size / 2 + MRP.S(4), MRP.S(6), MRP.Color.Sunken)
						MRP.Draw.Circle(x + size / 2 - MRP.S(4), y - size / 2 + MRP.S(4), MRP.S(4), col)
					end
					if labels then
						MRP.Draw.Text(KIND_NAME[o.kind] or o.kind, MRP.Font.Caption, x, y + size / 2 + MRP.S(12), MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
				end
			end
		end

		 
		if hover then
			local text
			if hover.kind == "splitter" then
				local out = hover.routes and hover.routes[selected] or 2
				text = ("Répartiteur - %s : %s (clic pour changer)"):format(M.Slot(selected).name, M.SplitName[out] or "?")
			elseif hover.kind == "plant" then
				local on = IsValid(hover.ent) and hover.ent.GetOn and hover.ent:GetOn()
				text = "Centrale à charbon : clic pour " .. (on and "l'arrêter" or "la démarrer")
			elseif hover.kind ~= "part" then
				local _, state = machineInfo(hover.ent)
				text = (KIND_NAME[hover.kind] or hover.kind) .. (state and (" - " .. state) or "")
			else
				text = (M.Parts[hover.variant] and M.Parts[hover.variant].name or "Tapis") .. " : clic pour inverser le sens"
			end
			surface.SetFont(MRP.Font.Small)
			local tw, th = surface.GetTextSize(text)
			local bx, by = math.Clamp(mx + MRP.S(14), 4, w - tw - MRP.S(20)), math.Clamp(my - th - MRP.S(16), 4, h - th - 12)
			MRP.Draw.RoundedBox(bx, by, tw + MRP.S(16), th + MRP.S(10), MRP.S(MRP.Radius.MD), MRP.Color.OverlayBg)
			MRP.Draw.Text(text, MRP.Font.Small, bx + MRP.S(8), by + MRP.S(5), MRP.Color.OverlayText)
		end
	end

	 
	 
	local CARD_H, CARD_MIN, ROWS_MAX = 78, 190, 2
	local function machines()
		local list = {}
		for _, o in ipairs(map and map.objs or {}) do
			if KIND_ORDER[o.kind] and IsValid(o.ent) then list[#list + 1] = o end
		end
		table.sort(list, function(a, b)
			if KIND_ORDER[a.kind] ~= KIND_ORDER[b.kind] then return KIND_ORDER[a.kind] < KIND_ORDER[b.kind] end
			return a.id < b.id
		end)
		return list
	end
	 
	local function perRow(w, n)
		local fit = math.floor((w + MRP.S(MRP.Space.SM)) / (MRP.S(CARD_MIN) + MRP.S(MRP.Space.SM)))
		return math.max(1, math.min(n, fit))
	end
	local function rowsTall(rows) return rows > 0 and rows * MRP.S(CARD_H) + (rows - 1) * MRP.S(MRP.Space.SM) or 0 end

	strip.scroll = 0
	function strip:Think()
		local n = #machines()
		local rows = n > 0 and math.ceil(n / perRow(self:GetWide() - MRP.S(10), n)) or 0
		self.content = rowsTall(rows)
		local tall = rowsTall(math.min(rows, ROWS_MAX))
		if self:GetTall() ~= tall then self:SetTall(tall) left:InvalidateLayout() end
		self.scroll = math.Clamp(self.scroll, 0, math.max(0, self.content - tall))
	end

	function strip:OnMouseWheeled(delta)
		local max = math.max(0, (self.content or 0) - self:GetTall())
		if max <= 0 then return end
		self.scroll = math.Clamp(self.scroll - delta * (MRP.S(CARD_H) + MRP.S(MRP.Space.SM)) / 2, 0, max)
		return true
	end

	function strip:Paint(w, h)
		local list = machines()
		if #list == 0 then return end
		local over = (self.content or 0) > h
		local bar = over and MRP.S(10) or 0    
		local gap = MRP.S(MRP.Space.SM)
		local cols = perRow(w - bar, #list)
		local cw = (w - bar - gap * (cols - 1)) / cols
		local ch = MRP.S(CARD_H)
		local rr = MRP.S(MRP.Radius.LG)
		local pad = MRP.S(12)
		local ax, ay = self:LocalToScreen(0, 0)
		for k, o in ipairs(list) do
			local x = ((k - 1) % cols) * (cw + gap)
			local y0 = math.floor((k - 1) / cols) * (ch + gap) - self.scroll
			if y0 + ch > 0 and y0 < h then
				local info, state, col = machineInfo(o.ent)
				 
				local sx, sy = ax + x, ay + y0
				render.SetScissorRect(sx, math.max(sy, ay), sx + cw, math.min(sy + ch, ay + h), true)
				MRP.Draw.RoundedBox(x, y0, cw, ch, rr, MRP.Color.Sunken)
				render.SetScissorRect(sx, math.max(sy, ay), sx + cw - pad * 0.5, math.min(sy + ch, ay + h), true)
				local isz = MRP.S(16)
				local cy = y0 + pad + isz / 2
				MRP.Icon(KIND_ICON[o.kind] or "tool", x + pad, y0 + pad, isz, MRP.Color.TextMuted)
				MRP.Draw.Text(KIND_NAME[o.kind] or o.kind, MRP.Font.BodyStrong, x + pad + isz + MRP.S(8), cy, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				local y = cy + MRP.S(20)
				if state then
					MRP.Draw.Circle(x + pad + MRP.S(4), y, MRP.S(4), col or MRP.Color.TextMuted)
					MRP.Draw.Text(state, MRP.Font.Small, x + pad + MRP.S(14), y, col or MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				 
				local detail
				if info and info.bar then
					detail = info.barLabel
					local bw = cw - pad * 2
					local by = y0 + ch - MRP.S(8)
					MRP.Draw.RoundedBox(x + pad, by, bw, MRP.S(4), MRP.S(2), MRP.Color.Elevated)
					MRP.Draw.RoundedBox(x + pad, by, math.max(MRP.S(4), bw * math.Clamp(info.bar, 0, 1)), MRP.S(4), MRP.S(2), col or MRP.Color.Text)
				end
				if not detail and info and info.lines and info.lines[1] then
					local l1, l2 = info.lines[1], info.lines[2]
					detail = l1[1] .. (l2 and (" - " .. l2[1]) or "")
				end
				if detail then
					MRP.Draw.Text(detail, MRP.Font.Caption, x + pad, y + MRP.S(18), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				render.SetScissorRect(0, 0, 0, 0, false)
			end
		end
		 
		if over then
			local tw = MRP.S(4)
			local th = math.max(MRP.S(24), h * h / self.content)
			local ty = (h - th) * self.scroll / (self.content - h)
			MRP.Draw.RoundedBox(w - tw, 0, tw, h, tw / 2, MRP.Color.Elevated)
			MRP.Draw.RoundedBox(w - tw, ty, tw, th, tw / 2, MRP.Color.TextMuted)
		end
	end

	function canvas:OnMousePressed(code)
		if code == MOUSE_MIDDLE then
			view.zoom, view.ox, view.oy = 1, 0, 0
			return
		end
		local action = code == MOUSE_LEFT and hover
			and (hover.kind == "part" or hover.kind == "splitter" or hover.kind == "plant")
		if action then
			set(hub, hover.kind == "splitter" and 1 or (hover.kind == "plant" and 3 or 2), selected, hover.id)
			surface.PlaySound("ui/buttonclick.wav")
			return
		end
		 
		if code == MOUSE_LEFT or code == MOUSE_RIGHT then
			local x, y = input.GetCursorPos()
			view.drag = { x = x, y = y, ox = view.ox, oy = view.oy }
			self:MouseCapture(true)
		end
	end

	function canvas:OnMouseReleased()
		if view.drag then
			view.drag = nil
			self:MouseCapture(false)
		end
	end

	function canvas:Think()
		local d = view.drag
		if not d then return end
		if not input.IsMouseDown(MOUSE_LEFT) and not input.IsMouseDown(MOUSE_RIGHT) then return self:OnMouseReleased() end
		local x, y = input.GetCursorPos()
		view.ox, view.oy = d.ox + x - d.x, d.oy + y - d.y
	end

	function canvas:OnMouseWheeled(delta)
		local w, h = self:GetSize()
		local mx, my = self:CursorPos()
		local z = math.Clamp(view.zoom * 1.2 ^ delta, ZOOM_MIN, ZOOM_MAX)
		 
		local k = z / view.zoom
		view.ox = mx - w / 2 - (mx - w / 2 - view.ox) * k
		view.oy = my - h / 2 - (my - h / 2 - view.oy) * k
		view.zoom = z
		return true
	end

	function canvas:OnCursorExited() hover = nil end

	 
	 
	 
	local function selector(parent, ore, current)
		local bar = vgui.Create("Panel", parent)
		bar:Dock(TOP)
		bar:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		bar:SetTall(MRP.S(30))
		bar.Paint = function(self, w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color.Sunken)
			local cw = w / #OUT_CHOICES
			local mx, my = self:CursorPos()
			for k, ch in ipairs(OUT_CHOICES) do
				local x0 = (k - 1) * cw
				local on = ch[1] == current
				if on then
					MRP.Draw.RoundedBox(x0 + 2, 2, cw - 4, h - 4, MRP.S(MRP.Radius.SM), MRP.Color.Surface)
				elseif self:IsHovered() and mx >= x0 and mx < x0 + cw then
					MRP.Draw.RoundedBox(x0 + 2, 2, cw - 4, h - 4, MRP.S(MRP.Radius.SM), MRP.Color.Elevated)
				end
				MRP.Draw.Text(ch[2], on and MRP.Font.SmallStrong or MRP.Font.Small, x0 + cw / 2, h / 2, on and MRP.Color.Text or MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		bar.OnMousePressed = function(self, code)
			if code ~= MOUSE_LEFT then return end
			local k = math.Clamp(math.floor(self:CursorPos() / (self:GetWide() / #OUT_CHOICES)) + 1, 1, #OUT_CHOICES)
			local want = OUT_CHOICES[k][1]
			 
			local from, to
			for i, v in ipairs(OUT_CYCLE) do
				if v == current then from = i end
				if v == want then to = i end
			end
			if not from or not to or from == to then return end
			 
			 
			set(hub, 0, ore, want + 1)
			surface.PlaySound("ui/buttonclick.wav")
		end
		bar:SetCursor("hand")
	end

	function f:Refresh()
		if not IsValid(cards) then return end
		cards:Clear()

		for i = 1, M.SLOTS do
			local o = M.Slot(i)
			local rt = map and map.routes[i] or {}
			local on = i == selected
			local card = cards:Add("Panel")
			card:SetTall(MRP.S(on and 104 or 62))
			card:DockPadding(MRP.S(14), MRP.S(10), MRP.S(14), MRP.S(10))
			card:SetCursor("hand")

			local status
			if rt.out == 0 then status = "Gardé en stock"
			elseif rt.ok then status = "→ " .. (KIND_NAME[rt.dest] or "concasseur") .. ", sortie " .. (PORT_LETTER[(rt.out == 4 and rt.used or rt.out) or 1] or "?")
			else status = i == M.COAL_SLOT and "Aucune centrale à charbon au bout" or "Aucun concasseur au bout" end

			card.Paint = function(self, w, h)
				local rr = MRP.S(MRP.Radius.LG)
				MRP.Draw.RoundedBox(0, 0, w, h, rr, on and MRP.Color.Surface or (self:IsHovered() and MRP.Color.Elevated or MRP.Color.Sunken))
				if on then MRP.Draw.Outline(0, 0, w, h, rr, MRP.S(1.5), o.color) end
				MRP.Draw.Circle(MRP.S(22), MRP.S(26), MRP.S(7), o.color)
				MRP.Draw.Text(o.name, MRP.Font.BodyStrong, MRP.S(40), MRP.S(16), MRP.Color.Text)
				MRP.Draw.Text(status, MRP.Font.Small, MRP.S(40), MRP.S(38), (rt.ok or rt.out == 0) and MRP.Color.TextMuted or MRP.Color.Danger)
				local stock = IsValid(hub) and hub:GetStock(i) or 0
				MRP.Draw.Text(tostring(stock), MRP.Font.H3, w - MRP.S(16), MRP.S(26), stock > 0 and MRP.Color.Text or MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
			card.OnMousePressed = function(_, code)
				if code ~= MOUSE_LEFT or on then return end
				selected = i
				f:Refresh()
			end

			if on then
				local spacer = vgui.Create("Panel", card)
				spacer:Dock(TOP)
				spacer:SetTall(MRP.S(40))
				spacer:SetMouseInputEnabled(false)
				selector(card, i, rt.out or 4)
			end
		end
	end

	f:Refresh()
	request(hub)

	timer.Create("MRP_Miner.HubUI", 2, 0, function()
		if not IsValid(f) or not IsValid(hub) then return timer.Remove("MRP_Miner.HubUI") end
		request(hub)
	end)
end

