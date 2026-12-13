-- oink.industries
-- lua source: addons/mrp_glideconfig/lua/mrp_glideconfig/cl_editor.lua

















MRP_GlideConfig = MRP_GlideConfig or {}

local GC = MRP_GlideConfig

local NET = "mrp_glideconfig."

GC.Ed = GC.Ed or { catalog = {}, filter = "", onlyTuned = false, tab = "engine" }

local E = GC.Ed

local Draw = MRP.Draw

local function S(n) return MRP.S(n) end

local function send(name, write)
	net.Start(NET .. name)
	if write then write() end
	net.SendToServer()
end

local function fr(text) return (string.gsub(tostring(text), "%.", ",")) end

local function near(a, b)
	if type(a) ~= type(b) then return false end
	if not isnumber(a) then return a == b end

	return math.abs(a - b) <= math.max(math.abs(b) * 1e-4, 1e-4)
end

 
 
 

local function emptyWork()
	return { values = {} }
end

local function copyProfile(p)
	if not istable(p) then return emptyWork() end

	local out = table.Copy(p)
	out.values = out.values or {}
	if out.gears then out.gears = GC.NumKeys(out.gears) end
	if out.up then out.up = GC.NumKeys(out.up) end
	if out.down then out.down = GC.NumKeys(out.down) end

	return out
end

 
 
local function spec()
	if not E.origin then return nil end
	if not E.specCache then E.specCache = GC.Spec(E.origin, E.work) end
	return E.specCache
end

local function originValue(key)
	return E.origin and E.origin.values[key]
end

local function value(key)
	local v = E.work and E.work.values[key]
	if v == nil then v = originValue(key) end
	return v
end

local listeners = {}

 
local function touch()
	E.dirty = true
	E.specCache = nil
	E.summaryDue = true

	for _, fn in pairs(listeners) do fn() end
end

local function setValue(key, raw)
	if near(raw, originValue(key)) then
		E.work.values[key] = nil
	else
		E.work.values[key] = raw
	end

	touch()
end

 
local function gears()
	local s = spec()
	return s and table.Copy(s.gears) or {}
end

local function setGears(g)
	local same = true
	local o = GC.NumKeys(E.origin.gears)

	for k, v in pairs(g) do if not near(v, o[k]) then same = false end end
	for k in pairs(o) do if g[k] == nil then same = false end end

	E.work.gears = not same and g or nil

	 
	local n = GC.ForwardGears(g)
	if E.work.up then for k in pairs(E.work.up) do if k >= n then E.work.up[k] = nil end end end
	if E.work.down then for k in pairs(E.work.down) do if k > n then E.work.down[k] = nil end end end

	touch()
end

 
local function ensureShiftMap()
	if E.work.up and E.work.down then return end

	local up, down = GC.SeedShift(spec())

	E.work.up = E.work.up or {}
	E.work.down = E.work.down or {}

	for g, r in pairs(up) do E.work.up[g] = E.work.up[g] or math.Round(r / 50) * 50 end
	for g, r in pairs(down) do E.work.down[g] = E.work.down[g] or math.Round(r / 50) * 50 end
end

 
 
 

function GC.CurrentClass()
	local ply = LocalPlayer()
	if not IsValid(ply) then return nil end

	local veh = ply.GlideGetVehicle and ply:GlideGetVehicle()

	if not IsValid(veh) then
		local tr = ply:GetEyeTrace()
		if IsValid(tr.Entity) and tr.Entity.IsGlideVehicle
			and tr.HitPos:DistToSqr(ply:GetShootPos()) < 400 * 400 then
			veh = tr.Entity
		end
	end

	return IsValid(veh) and veh:GetClass() or nil
end

 
 
 

local function summary()
	if E.summaryDue or not E.summary then
		local s = spec()
		if not s then return nil end

		E.summary = GC.Summary(s)
		E.summaryDue = false
	end

	return E.summary
end

local function seconds(t) return t and (fr(string.format("%.1f", t)) .. " s") or "-" end

 
local function tiles()
	local s, o = summary(), E.oSummary
	if not s or not o then return {} end

	local launch = s.launch

	return {
		{ "0 à 100 km/h", seconds(s.t100), seconds(o.t100), s.t100 or 99, o.t100 or 99, "low",
		  s.t100 and "estimé, sol sec" or "100 km/h jamais atteints" },
		{ "Vitesse maximale", ("%d km/h"):format(s.vmax), ("%d km/h"):format(o.vmax), s.vmax, o.vmax, "high",
		  ("en %de"):format(s.vmaxGear or 0) },
		{ "Arrêt depuis 100", fr(string.format("%.1f", s.brake.meters)) .. " m", fr(string.format("%.1f", o.brake.meters)) .. " m",
		  s.brake.meters, o.brake.meters, "low",
		  (s.brake.lockFront or s.brake.lockRear) and "roues bloquées" or "sans blocage" },
		{ "Virage maximal", fr(string.format("%.2f", s.lateral)) .. " g", fr(string.format("%.2f", o.lateral)) .. " g",
		  s.lateral, o.lateral, "high", "adhérence latérale" },
		{ "Suspension", fr(string.format("%.2f", s.suspension.freq)) .. " Hz", fr(string.format("%.2f", o.suspension.freq)) .. " Hz",
		  nil, nil, nil, ("ζ %s · enfoncement %d %%"):format(fr(string.format("%.2f", s.suspension.zeta)),
		  math.Round(s.suspension.sagPct * 100)) },
		{ "Motricité en 1re", ("%d %%"):format(math.Round(math.min(launch, 9.99) * 100)),
		  ("%d %%"):format(math.Round(math.min(o.launch, 9.99) * 100)), nil, nil, nil,
		  launch > 1 and "patine au départ" or "accroche au départ" },
	}
end

local function paintTiles(panel, w, h)
	local list = tiles()
	if #list == 0 then return end

	local gap = S(MRP.Space.SM)
	local tw = (w - gap * (#list - 1)) / #list
	local r = S(MRP.Radius.LG)

	for i, t in ipairs(list) do
		local x = (i - 1) * (tw + gap)

		Draw.RoundedBox(x, 0, tw, h, r, MRP.Color.Surface)
		Draw.Outline(x, 0, tw, h, r, S(MRP.Stroke.Hair), MRP.Color.Border)

		local p = S(MRP.Space.SM)

		Draw.Text(t[1], MRP.Font.Caption, x + p, p, MRP.Color.TextMuted)
		Draw.Text(t[2], MRP.Font.H3, x + p, p + S(20), MRP.Color.Text)

		 
		 
		local changed = t[2] ~= t[3]
		local col = MRP.Color.TextMuted

		if changed and t[6] and t[4] and t[5] then
			local better = (t[6] == "low" and t[4] < t[5]) or (t[6] == "high" and t[4] > t[5])
			col = better and MRP.Color.Success or MRP.Color.Danger
		end

		local line = changed and ("origine " .. t[3]) or t[7]
		Draw.Text(MRP.Truncate(line, MRP.Font.Micro, tw - p * 2), MRP.Font.Micro, x + p, h - p - S(14), col)
	end
end

 
 
 

local ENTRY_W = 128

local function sliderRange(key)
	local def = GC.Fields[key]
	local lo, hi = def.min, def.max
	local o = originValue(key)

	 
	 
	 
	if isnumber(o) and o > 0 and def.min > 0 and def.max / def.min > 20 then
		lo = math.max(def.min, o * 0.25)
		hi = math.min(def.max, o * 2.5)
	end

	local v = value(key)
	if isnumber(v) then lo, hi = math.min(lo, v), math.max(hi, v) end

	local a, b = GC.ToDisplay(key, lo), GC.ToDisplay(key, hi)

	return math.min(a, b), math.max(a, b)
end

local function displayText(key, raw)
	local def = GC.Fields[key]
	local d = GC.ToDisplay(key, raw)

	if def.decimals > 0 then return fr(string.format("%." .. def.decimals .. "f", d)) end

	return tostring(math.Round(d))
end

local function parse(text)
	text = string.gsub(string.Trim(tostring(text or "")), ",", ".")
	text = string.gsub(text, "[^%d%.%-]", "")
	return tonumber(text)
end

 
 
local function fieldRow(parent, key)
	local def = GC.Fields[key]
	local isBool = def.kind == "bool" or def.bool

	local row = parent:Add("Panel")
	row:SetTall(S(100))
	row.m_lines = {}

	local slider, entry, toggle

	local reset = vgui.Create("MRPIconButton", row)
	reset:SetIcon("refresh")
	reset:SetSize(S(36), S(36))
	reset:MRPTooltip("Revenir à la valeur d'origine")
	reset.DoClick = function()
		MRP.Play("Click")
		setValue(key, originValue(key))
		row:Sync()
	end

	if isBool then
		toggle = vgui.Create("MRPToggle", row)
		toggle:SetSize(S(64), S(38))
		toggle.OnChange = function(_, checked)
			if key == "customShift" and checked then ensureShiftMap() end
			setValue(key, checked)
		end
	else
		slider = vgui.Create("MRPSlider", row)
		slider:SetDecimals(def.decimals)
		slider.OnValueChanged = function(_, d)
			setValue(key, math.Clamp(GC.FromDisplay(key, d), def.min, def.max))
			if IsValid(entry) and not entry:HasFocus() then entry:SetValue(displayText(key, value(key))) end
		end

		entry = vgui.Create("MRPTextEntry", row)
		entry:SetSuffix(def.unit ~= "" and def.unit or nil)

		local function commit()
			local d = parse(entry:GetValue())

			if d then
				local raw = math.Clamp(GC.FromDisplay(key, d), def.min, def.max)
				setValue(key, raw)
			end

			row:Sync()
		end

		entry.OnEnter = commit
		entry.OnLoseFocus = commit
	end

	 
	function row:Sync()
		local v = value(key)

		if isBool then
			toggle:SetChecked(v == true, true)
		else
			local lo, hi = sliderRange(key)
			slider:SetMin(lo)
			slider:SetMax(hi)
			slider:SetValue(GC.ToDisplay(key, v or 0), true)

			if not entry:HasFocus() then entry:SetValue(displayText(key, v or 0)) end
		end

		reset:SetVisible(E.work.values[key] ~= nil)
	end

	function row:PerformLayout(w)
		local p = S(MRP.Space.MD)
		local leftW = math.floor(w * 0.5)

		self.m_lines = MRP.WrapText(def.help or "", MRP.Font.Small, leftW - p * 2)

		local want = math.max(S(96), p + S(28) + #self.m_lines * S(21) + p)
		if math.abs(self:GetTall() - want) > 1 then self:SetTall(want) end

		local rx = leftW + p
		local rw = w - rx - p
		local resetW = S(36)

		reset:SetPos(w - p - resetW, p)

		if isBool then
			toggle:SetPos(rx, p)
		else
			local ew = S(ENTRY_W)
			local sw = rw - ew - resetW - p * 2

			slider:SetPos(rx, p)
			slider:SetSize(math.max(sw, S(80)), S(44))

			entry:SetPos(rx + sw + p, p)
			entry:SetSize(ew, S(44))
		end
	end

	function row:Paint(w, h)
		local p = S(MRP.Space.MD)
		local changed = E.work.values[key] ~= nil

		Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.Surface)

		 
		 
		if changed then
			Draw.RoundedBox(0, S(6), S(4), h - S(12), S(2), MRP.Color.Primary)
		end

		Draw.Text(def.label, MRP.Font.BodyStrong, p, p, MRP.Color.Text)

		for i, line in ipairs(self.m_lines) do
			Draw.Text(line, MRP.Font.Small, p, p + S(28) + (i - 1) * S(21), MRP.Color.TextMuted)
		end

		local leftW = math.floor(w * 0.5)
		local o = originValue(key)
		local text = "Origine : " .. GC.Format(key, o)

		if changed and isnumber(o) and isnumber(value(key)) and math.abs(o) > 1e-6 and def.k == 1 and def.o == 0 then
			local pct = (value(key) - o) / math.abs(o) * 100
			if math.abs(pct) >= 0.5 then
				text = text .. ("   %s%d %%"):format(pct > 0 and "+" or "", math.Round(pct))
			end
		end

		Draw.Text(text, MRP.Font.Caption, leftW + p, p + S(52), changed and MRP.Color.Primary or MRP.Color.TextMuted)
	end

	row:Sync()

	return row
end

 
 
 

local function gearLabel(g)
	return g == -1 and "R" or tostring(g)
end

 
 
 
local function gearTable(parent)
	local wrap = parent:Add("Panel")
	wrap:SetTall(S(60))

	local cols = {
		{ id = "gear", label = "Rapport", w = 0.08 },
		{ id = "ratio", label = "Démultiplication", w = 0.16, edit = true },
		{ id = "total", label = "× pont", w = 0.1 },
		{ id = "vmax", label = "Au rupteur", w = 0.12 },
		{ id = "up", label = "Passe au suivant à", w = 0.17, edit = true },
		{ id = "after", label = "Arrive à", w = 0.12 },
		{ id = "down", label = "Rétrograde sous", w = 0.17, edit = true },
		{ id = "warn", label = "", w = 0.08 },
	}

	local editShift

	local ROW_H = S(46)
	local HEAD_H = S(34)

	local rows = {}

	local function rowGears()
		local g = gears()
		local list = {}

		if g[-1] then list[#list + 1] = -1 end
		for i = 1, GC.ForwardGears(g) do list[#list + 1] = i end

		return list, g
	end

	







	editShift = function(list, g, n)
		if not n then return wrap:Sync() end

		local s = spec()
		local up, down = GC.ShiftPoints(s)
		local shown = (list == "up" and up or down)[g]

		if not value("customShift") then
			if shown and math.abs(n - shown) < 1 then return wrap:Sync() end

			E.work.values.customShift = true
			MRP.Notify("Carte de passage personnalisée activée : la boîte suit maintenant ce tableau.", "info")
		end

		ensureShiftMap()
		E.work[list][g] = math.Clamp(math.Round(n), 300, 30000)
		touch()

		if E.syncRows then E.syncRows() end
	end

	local function makeEntry(onCommit)
		local e = vgui.Create("MRPTextEntry", wrap)
		e:SetTall(ROW_H - S(8))

		local function commit() onCommit(parse(e:GetValue())) end

		e.OnEnter = commit
		e.OnLoseFocus = commit

		return e
	end

	function wrap:Rebuild()
		for _, r in ipairs(rows) do
			for _, e in pairs(r.entries) do if IsValid(e) then e:Remove() end end
		end

		rows = {}

		local list = rowGears()

		for _, g in ipairs(list) do
			local r = { gear = g, entries = {} }

			r.entries.ratio = makeEntry(function(n)
				if not n then return wrap:Sync() end

				local gs = gears()
				gs[g] = math.Clamp(n, 0.05, 20)
				setGears(gs)
			end)

			if g >= 1 then
				r.entries.up = makeEntry(function(n) editShift("up", g, n) end)
				r.entries.down = makeEntry(function(n) editShift("down", g, n) end)
			end

			rows[#rows + 1] = r
		end

		self:SetTall(HEAD_H + #rows * ROW_H + S(MRP.Space.SM))
		self:InvalidateLayout(true)
		self:Sync()
	end

	function wrap:Sync()
		local s = spec()
		if not s then return end

		local up, down = GC.ShiftPoints(s)
		local n = s.maxGear

		for _, r in ipairs(rows) do
			local g = r.gear
			local e = r.entries

			if IsValid(e.ratio) and not e.ratio:HasFocus() then
				e.ratio:SetValue(fr(string.format("%.3f", s.gears[g] or 0)))
			end

			if IsValid(e.up) then
				local has = g < n
				e.up:SetVisible(has)
				if has and not e.up:HasFocus() then e.up:SetValue(tostring(math.Round(up[g] or 0))) end
			end

			if IsValid(e.down) then
				local has = g > 1
				e.down:SetVisible(has)
				if has and not e.down:HasFocus() then e.down:SetValue(tostring(math.Round(down[g] or 0))) end
			end
		end
	end

	function wrap:PerformLayout(w)
		local x = 0

		for _, c in ipairs(cols) do
			c.x = x
			c.px = math.floor(w * c.w)
			x = x + c.px
		end

		for i, r in ipairs(rows) do
			local y = HEAD_H + (i - 1) * ROW_H + S(4)

			for id, e in pairs(r.entries) do
				for _, c in ipairs(cols) do
					if c.id == id and IsValid(e) then
						e:SetPos(c.x + S(4), y)
						e:SetWide(c.px - S(12))
					end
				end
			end
		end
	end

	function wrap:Paint(w, h)
		local s = spec()
		if not s then return end

		Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.LG), MRP.Color.Surface)

		for _, c in ipairs(cols) do
			if c.x then Draw.Text(c.label, MRP.Font.Caption, c.x + S(8), S(10), MRP.Color.TextMuted) end
		end

		local _, radius = GC.Drive(s)
		local up = GC.ShiftPoints(s)
		local issues = GC.ShiftIssues(s)
		local diff = s.v.differentialRatio or 1

		local function at(id) for _, c in ipairs(cols) do if c.id == id then return c end end end

		for i, r in ipairs(rows) do
			local g = r.gear
			local y = HEAD_H + (i - 1) * ROW_H
			local mid = y + ROW_H / 2

			if i % 2 == 0 then Draw.Box(0, y, w, ROW_H, MRP.Alpha(MRP.Color.ControlBg, 120)) end

			local c = at("gear")
			Draw.Text(gearLabel(g), MRP.Font.BodyStrong, c.x + S(14), mid, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			c = at("total")
			Draw.Text(fr(string.format("%.2f", (s.gears[g] or 0) * diff)), MRP.Font.Small, c.x + S(8), mid,
				MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			c = at("vmax")
			Draw.Text(("%d km/h"):format(GC.ToKmh(GC.SpeedAt(s, g, s.v.maxRPM, radius))), MRP.Font.Small,
				c.x + S(8), mid, MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if g >= 1 and g < s.maxGear and up[g] then
				c = at("after")
				local after = up[g] * (s.gears[g + 1] or 0) / math.max(s.gears[g] or 1, 0.01)
				Draw.Text(("%d km/h · %s"):format(GC.ToKmh(GC.SpeedAt(s, g, up[g], radius)), MRP.Number(math.Round(after, -1))),
					MRP.Font.Micro, c.x + S(8), mid, MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			local list = issues[g]
			if list then
				c = at("warn")
				local danger = false
				for _, it in ipairs(list) do if it.level == "danger" then danger = true end end

				MRP.Icon("warning", c.x + S(8), mid - S(11), S(22), danger and MRP.Color.Danger or MRP.Color.Warning)
			end
		end
	end

	 
	function wrap:Think()
		if not self:IsHovered() then return end

		local _, my = self:CursorPos()
		local index = math.floor((my - HEAD_H) / ROW_H) + 1
		local r = rows[index]
		local s = spec()
		local list = r and s and GC.ShiftIssues(s)[r.gear]
		local text = nil

		if list then
			local parts = {}
			for _, it in ipairs(list) do parts[#parts + 1] = it.text end
			text = table.concat(parts, "\n")
		end

		 
		self.MRPTooltipText = text
	end

	wrap:Rebuild()

	return wrap
end

 
local function gearTools(parent, table_)
	local bar = parent:Add("Panel")
	bar:SetTall(S(48))

	local function btn(label, icon, fn, variant)
		local b = vgui.Create("MRPButton", bar)
		b:SetLabel(label)
		b:SetIcon(icon)
		b:SetVariant(variant or "secondary")
		b:SetButtonSize("sm")
		b:SizeToLabel()
		b:Dock(LEFT)
		b:DockMargin(0, 0, S(MRP.Space.XS), 0)
		b.DoClick = function()
			MRP.Play("Click")
			fn()
			table_:Rebuild()
		end
		return b
	end

	btn("Ajouter un rapport", "plus", function()
		local g = gears()
		local n = GC.ForwardGears(g)
		if n >= GC.MAX_GEARS then return MRP.Notify("Dix rapports au plus.", "warning") end

		 
		local last, prev = g[n] or 1, g[n - 1] or ((g[n] or 1) * 1.3)
		g[n + 1] = math.Round(math.max(last * last / prev, 0.05), 3)
		setGears(g)
	end)

	btn("Retirer le dernier", "minus", function()
		local g = gears()
		local n = GC.ForwardGears(g)
		if n <= 1 then return end

		g[n] = nil
		setGears(g)
	end)

	btn("Échelonner", "layers", function()
		 
		 
		 
		local g = gears()
		local n = GC.ForwardGears(g)
		if n < 3 then return end

		local first, last = g[1], g[n]
		for i = 2, n - 1 do
			g[i] = math.Round(first * (last / first) ^ ((i - 1) / (n - 1)), 3)
		end

		setGears(g)
	end)

	btn("Rapports d'origine", "refresh", function()
		E.work.gears = nil
		touch()
	end, "ghost")

	btn("Carte de Glide", "refresh", function()
		E.work.up, E.work.down = nil, nil
		if value("customShift") then ensureShiftMap() end
		touch()
	end, "ghost")

	return bar
end

 
 
 

 
 
 
 
local PRESETS = {
	suspension = {
		{ "Confort", 1.15, 0.26, 1.15 },
		{ "Route", 1.45, 0.32, 1.0 },
		{ "Sport", 1.95, 0.42, 0.85 },
		{ "Piste", 2.5, 0.55, 0.7 },
		{ "Tout-terrain", 1.05, 0.3, 1.6 },
	},
	grip = {
		{ "Sûre", { sideTractionMin = 0.9, sideTractionMaxAng = 1.4, counterSteer = 0.3 } },
		{ "Sportive", { sideTractionMax = 1.12, forwardTractionMax = 1.1, sideTractionMin = 0.78, sideTractionMaxAng = 0.9 } },
		{ "Glisse", { sideTractionMin = 0.5, sideTractionMaxAng = 0.5, counterSteer = 0.05 } },
		{ "Tout-terrain", { offroadGrip = 1.25, offroadDrag = 0.6 } },
	},
}

local function applySuspensionPreset(p)
	local s = spec()
	local o = E.origin.values

	 
	local len = math.Clamp(o.suspensionLength * p[4], GC.Fields.suspensionLength.min, GC.Fields.suspensionLength.max)
	local temp = table.Copy(s)
	temp.v = table.Copy(s.v)
	temp.v.suspensionLength = len

	local k, d = GC.SuspensionFor(temp, p[2], p[3], 0.45)

	E.work.values.suspensionLength = not near(len, o.suspensionLength) and len or nil
	setValue("springStrength", k)
	setValue("springDamper", d)
end

local function applyGripPreset(p)
	local o = E.origin.values

	for key, mul in pairs(p[2]) do
		local def = GC.Fields[key]
		local base = o[key]

		 
		 
		if key == "sideTractionMin" then base = o.sideTractionMax end
		if key == "counterSteer" then
			E.work.values[key] = math.Clamp(mul, def.min, def.max)
		elseif key == "offroadGrip" or key == "offroadDrag" then
			E.work.values[key] = math.Clamp(mul, def.min, def.max)
		elseif isnumber(base) then
			local v = math.Clamp(base * mul, def.min, def.max)
			E.work.values[key] = not near(v, o[key]) and v or nil
		end
	end

	touch()
end

local function presetBar(parent, kind)
	local bar = parent:Add("Panel")
	bar:SetTall(S(48))

	local title = vgui.Create("MRPLabel", bar)
	title:SetRole("SmallStrong")
	title:SetColor(MRP.Color.TextSoft)
	title:SetText("Profils rapides")
	title:SetWide(S(140))
	title:Dock(LEFT)

	for _, p in ipairs(PRESETS[kind]) do
		local b = vgui.Create("MRPButton", bar)
		b:SetLabel(p[1])
		b:SetVariant("secondary")
		b:SetButtonSize("sm")
		b:SizeToLabel()
		b:Dock(LEFT)
		b:DockMargin(0, 0, S(MRP.Space.XS), 0)
		b.DoClick = function()
			MRP.Play("Select")
			if kind == "suspension" then applySuspensionPreset(p) else applyGripPreset(p) end
			if E.refreshRows then E.refreshRows() end
		end
	end

	return bar
end

 
 
 

 
local function setFromChart(key, raw)
	local def = GC.Fields[key]
	if not def or not isnumber(raw) or raw ~= raw then return end

	if def.step then raw = math.Round(raw / def.step) * def.step end

	setValue(key, math.Clamp(raw, def.min, def.max))
end

 
 
local function setShiftFromChart(list, g, rpm)
	if not value("customShift") then
		E.work.values.customShift = true
		E.shiftNotice = true
	end

	ensureShiftMap()
	E.work[list][g] = math.Clamp(math.Round(rpm / 50) * 50, 300, 30000)
	touch()
end

local GRAB = 16
local CURSORS = { x = "sizewe", y = "sizens", xy = "sizeall" }

 
 
 
 
local function chart(parent, height, drawer)
	local p = parent:Add("Panel")
	p:SetTall(S(height))

	local ctx = { handles = {}, freeze = {}, ranges = {}, set = setFromChart, setShift = setShiftFromChart }
	p.ctx = ctx

	local function nearest(mx, my)
		local best, bestD = nil, S(GRAB) ^ 2

		for _, h in ipairs(ctx.handles) do
			local d = (h.x - mx) ^ 2 + (h.y - my) ^ 2
			if d <= bestD then best, bestD = h, d end
		end

		return best
	end

	local function byId(id)
		for _, h in ipairs(ctx.handles) do
			if h.id == id then return h end
		end
	end

	p.Paint = function(_, w, h)
		local s = spec()
		if not (s and E.originSpec) then return end

		ctx.handles = {}
		drawer(s, E.originSpec, w, h, ctx)
		GC.Charts.Finish(ctx, w, h)
	end

	p.OnCursorMoved = function(self, mx, my)
		if ctx.drag then
			local h = byId(ctx.drag)
			if h then h.set(mx, my) end
			return
		end

		local h = nearest(mx, my)
		ctx.hover = h and h.id or nil
		self:SetCursor(h and CURSORS[h.axis] or "arrow")
	end

	p.OnCursorExited = function()
		if not ctx.drag then ctx.hover = nil end
	end

	p.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT then return end

		local mx, my = self:CursorPos()
		local h = nearest(mx, my)
		if not h then return end

		ctx.drag = h.id
		ctx.freeze = table.Copy(ctx.ranges or {})
		self:MouseCapture(true)
		MRP.Play("Click")

		h.set(mx, my)
	end

	p.OnMouseReleased = function(self)
		if not ctx.drag then return end

		ctx.drag = nil
		ctx.freeze = {}
		self:MouseCapture(false)

		 
		if E.syncRows then E.syncRows() end

		if E.shiftNotice then
			E.shiftNotice = nil
			MRP.Notify("Carte de passage personnalisée activée : la boîte suit maintenant ces régimes.", "info")
		end
	end

	return p
end

local function note(parent, text)
	local l = parent:Add("MRPLabel")
	l:SetRole("Small")
	l:SetColor(MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)
	return l
end

 
local function placeholder(parent, icon, title, text)
	local slot = parent:Add("MRPPlaceholder")
	slot:SetIcon(icon)
	slot:SetTitle(title)
	slot:SetText(text)
	return slot
end

local function sectionTitle(parent, text)
	local l = parent:Add("MRPLabel")
	l:SetRole("H3")
	l:SetText(text)
	l:DockMargin(0, S(MRP.Space.MD), 0, S(MRP.Space.XS))
	return l
end

local function buildCategory(scroll, cat)
	local rows = {}

	local function fields()
		for _, key in ipairs(GC.Order) do
			local def = GC.Fields[key]
			if def.cat == cat then rows[#rows + 1] = fieldRow(scroll, key) end
		end
	end

	if cat == "engine" then
		chart(scroll, 300, GC.Charts.Engine)
		fields()

	elseif cat == "gearbox" then
		chart(scroll, 320, GC.Charts.Shift)
		local tbl = gearTable(scroll)
		gearTools(scroll, tbl)
		note(scroll, "Démultiplication : plus elle est grande, plus le rapport est court (accélère fort, plafonne tôt). " ..
			"Sans carte personnalisée, les régimes affichés sont ceux de Glide ; en taper un active la carte. " ..
			"Une alerte au bout d'une ligne : survolez-la.")
		E.gearTable = tbl
		sectionTitle(scroll, "Transmission")
		fields()

	elseif cat == "speed" then
		chart(scroll, 140, GC.Charts.Drive)
		fields()

	elseif cat == "brakes" then
		chart(scroll, 196, GC.Charts.Brakes)
		fields()

	elseif cat == "suspension" then
		chart(scroll, 176, GC.Charts.Suspension)
		presetBar(scroll, "suspension")
		note(scroll, "Les profils visent une fréquence et un amortissement à partir de la masse du véhicule, " ..
			"en gardant l'enfoncement à l'arrêt sous 45 % de la course.")
		fields()

	elseif cat == "grip" then
		chart(scroll, 260, GC.Charts.Grip)
		presetBar(scroll, "grip")
		fields()

	elseif cat == "steering" then
		chart(scroll, 260, GC.Charts.Steering)
		chart(scroll, 260, GC.Charts.SteeringRadius)
		note(scroll, "Le premier graphique montre l'angle des roues, le second ce qu'il donne sur la route : " ..
			"le rayon du virage le plus serré touche enfoncée. Le point à 60 km/h règle la force du virage " ..
			"(toutes vitesses), celui à 180 km/h l'appui (vitesses hautes seulement). Rayon théorique sur sol sec ; " ..
			"l'essai tranche.")
		fields()

	elseif cat == "chassis" then
		local bar = scroll:Add("Panel")
		bar:SetTall(S(48))

		local b = vgui.Create("MRPButton", bar)
		b:SetLabel("Adapter les ressorts à la masse")
		b:SetIcon("layers")
		b:SetVariant("secondary")
		b:SetButtonSize("sm")
		b:SizeToLabel()
		b:Dock(LEFT)
		b:MRPTooltip("Raideur et amortissement suivent la masse, pour garder la même fréquence et le même enfoncement.")
		b.DoClick = function()
			local o = E.origin.values
			local ratio = (value("chassisMass") or o.chassisMass) / math.max(o.chassisMass, 1)
			setValue("springStrength", math.Round(o.springStrength * ratio / 10) * 10)
			setValue("springDamper", math.Round(o.springDamper * ratio / 50) * 50)
			MRP.Notify("Ressorts recalculés pour la nouvelle masse (onglet Suspension).", "success")
		end

		fields()

	else
		 
		 
		fields()
	end

	E.syncRows = function()
		for _, r in ipairs(rows) do if IsValid(r) then r:Sync() end end
	end

	E.refreshRows = function()
		E.syncRows()
		if IsValid(E.gearTable) then E.gearTable:Rebuild() end
	end
end

 
 
 

local function buildSummary(scroll)
	sectionTitle(scroll, "Ce que ce réglage change")

	local changes = {}

	for _, key in ipairs(GC.Order) do
		if E.work.values[key] ~= nil then changes[#changes + 1] = key end
	end

	if #changes == 0 and not E.work.gears and not E.work.up then
		placeholder(scroll, "check", "Aucun écart", "Ce modèle roule exactement comme son pack l'a écrit")
	end

	local catLabel = {}
	for _, c in ipairs(GC.Categories) do catLabel[c.id] = c.label end

	for _, key in ipairs(changes) do
		local def = GC.Fields[key]
		local row = scroll:Add("Panel")
		row:SetTall(S(44))
		row.Paint = function(_, w, h)
			Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.Surface)
			Draw.Text(catLabel[def.cat] or "", MRP.Font.Caption, S(MRP.Space.MD), h / 2, MRP.Color.TextMuted,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			Draw.Text(def.label, MRP.Font.BodyStrong, S(200), h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			Draw.Text(GC.Format(key, originValue(key)) .. "   →   " .. GC.Format(key, value(key)), MRP.Font.Body,
				w - S(MRP.Space.MD), h / 2, MRP.Color.Primary, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	if E.work.gears then
		local s = spec()
		local parts = {}
		for g = 1, s.maxGear do parts[#parts + 1] = fr(string.format("%.2f", s.gears[g])) end
		note(scroll, ("Rapports : %d en marche avant (%s)."):format(s.maxGear, table.concat(parts, " · ")))
	end

	if value("customShift") and E.work.up then
		local s = spec()
		local up = GC.ShiftPoints(s)
		local parts = {}
		for g = 1, s.maxGear - 1 do parts[#parts + 1] = ("%d→%d à %s"):format(g, g + 1, MRP.Number(math.Round(up[g]))) end
		note(scroll, "Carte de passage : " .. table.concat(parts, " · ") .. " tr/min.")
	end

	sectionTitle(scroll, "Note")

	local entry = scroll:Add("MRPTextEntry")
	entry:SetPlaceholder("Pourquoi ce réglage (visible dans l'historique)…")
	entry:SetValue(E.work.note or "")
	entry:SetMaximumCharCount(140)
	entry.OnChange = function()
		local text = string.Trim(entry:GetValue() or "")
		E.work.note = text ~= "" and text or nil
		E.dirty = true
	end

	sectionTitle(scroll, "Historique")

	local history = E.sheet and E.sheet.history or {}

	if #history == 0 then
		placeholder(scroll, "clock", "Aucune version", "Chaque réglage enregistré pour ce modèle viendra ici")
	end

	for _, h in ipairs(history) do
		local row = scroll:Add("MRPListItem")
		row:SetLabel(os.date("%d/%m/%Y %H:%M", h.updated) .. (h.authorName ~= "" and (" · " .. h.authorName) or ""))
		row:SetMeta(h.action == "reset" and "remise à l'origine" or (h.changes .. " réglage" .. (h.changes > 1 and "s" or "")))
		row:SetIcon(h.action == "reset" and "refresh" or "clock")
		row:MRPTooltip((h.note and (h.note .. "\n") or "") .. "Cliquer pour charger cette version dans l'atelier (rien n'est enregistré).")
		row.DoClick = function()
			send("Version", function()
				MRP.Net.WriteString(E.class, 96)
				net.WriteUInt(h.id, 32)
			end)
		end
	end
end

 
 
 

 
 
 
 
 
 
 

 
function GC.DealerFilterActive()
	return istable(E.dealerFilter) and next(E.dealerFilter) ~= nil
end

 
function GC.InDealerFilter(row)
	if not GC.DealerFilterActive() then return true end

	for _, id in ipairs(row.cats or {}) do
		if E.dealerFilter[id] then return true end
	end

	return false
end

function GC.OpenDealerFilter(onDone)
	local dealers = E.dealers or {}

	if #dealers == 0 then
		return MRP.Notify("Aucun catalogue de concession n'est déclaré (mrp_config, « Catalogues des concessions »).", "info")
	end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Filtrer par catalogue")
	frame:SetSubtitle("La liste ne garde que les modèles proposés par les catalogues cochés. Rien de coché : tous les modèles.")
	frame:SetBodyPadding(MRP.Space.LG)
	frame:SetDraggable(false)
	frame:SetSize(S(520), S(600))

	local boxes = {}
	local chosen = table.Copy(E.dealerFilter or {})

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(TOP)
	scroll:SetItemSpacing(MRP.Space.XXS)

	local rowH = S(34)
	local lines = 0

	local function section(text)
		local l = scroll:Add("MRPLabel")
		l:SetRole("Small")
		l:SetColor(MRP.Color.TextMuted)
		l:SetText(text)
		l:SizeToContentsY()
		l:DockMargin(0, lines > 0 and S(MRP.Space.SM) or 0, 0, 0)
		lines = lines + 1
	end

	for _, mode in ipairs({ { "vente", "À la vente" }, { "service", "De service" } }) do
		local first = true

		for _, cat in ipairs(dealers) do
			if cat.mode == mode[1] then
				if first then section(mode[2]) first = false end

				local box = scroll:Add("MRPCheckBox")
				box:SetTall(rowH)
				box:SetLabel(("%s  (%d)"):format(cat.name, cat.count or 0))
				box:SetChecked(chosen[cat.id] == true, true)
				box.OnChange = function(_, on) chosen[cat.id] = on or nil end
				boxes[#boxes + 1] = box
				lines = lines + 1
			end
		end
	end

	scroll:SetTall(math.min(lines * (rowH + S(MRP.Space.XXS)) + S(MRP.Space.SM) * 2, S(420)))

	local function quick(label, fn)
		local b = vgui.Create("MRPButton", frame.Body)
		b:SetVariant("ghost")
		b:SetButtonSize("sm")
		b:SetLabel(label)
		b:SizeToLabel()
		b.DoClick = function() MRP.Play("Click") fn() end
		return b
	end

	local tools = vgui.Create("Panel", frame.Body)
	tools:Dock(TOP)
	tools:SetTall(S(34))
	tools:DockMargin(0, S(MRP.Space.SM), 0, 0)

	local all = quick("Tout cocher", function()
		for i, cat in ipairs(dealers) do chosen[cat.id] = true end
		for _, box in ipairs(boxes) do box:SetChecked(true, true) end
	end)
	all:SetParent(tools) all:Dock(LEFT)

	local none = quick("Tout décocher", function()
		chosen = {}
		for _, box in ipairs(boxes) do box:SetChecked(false, true) end
	end)
	none:SetParent(tools) none:Dock(LEFT) none:DockMargin(S(MRP.Space.XS), 0, 0, 0)

	local bar = vgui.Create("Panel", frame.Body)
	bar:Dock(BOTTOM)
	bar:SetTall(S(44))
	bar:DockMargin(0, S(MRP.Space.MD), 0, 0)
	bar.Paint = function() end

	local ok = vgui.Create("MRPButton", bar)
	ok:Dock(RIGHT)
	ok:SetVariant("primary")
	ok:SetLabel("Appliquer")
	ok:SizeToLabel(MRP.Space.MD)
	ok.DoClick = function()
		MRP.Play("Click")
		frame:Close()
		E.dealerFilter = next(chosen) ~= nil and chosen or nil
		if onDone then onDone() end
	end

	local cancel = vgui.Create("MRPButton", bar)
	cancel:Dock(RIGHT)
	cancel:DockMargin(0, 0, S(MRP.Space.SM), 0)
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel(MRP.Space.MD)
	cancel.DoClick = function() frame:Close() end

	frame:InvalidateLayout(true)
	frame.Body:InvalidateLayout(true)

	local tall = 0
	for _, child in ipairs(frame.Body:GetChildren()) do
		local _, top, _, bottom = child:GetDockMargin()
		tall = tall + child:GetTall() + (top or 0) + (bottom or 0)
	end

	frame:SetTall(math.min(frame:HeaderHeight() + frame:BodyPadding() * 2 + tall, ScrH() * 0.9))
	frame:Open()

	return frame
end

local function refreshList()
	local list = E.list
	if not IsValid(list) then return end

	list:GetCanvas():Clear()

	local needle = MRP.Fold(E.filter or "")
	local shown = 0

	for _, row in ipairs(E.catalog or {}) do
		local hay = MRP.Fold(row.name .. " " .. row.class .. " " .. (row.category or ""))

		if (needle == "" or string.find(hay, needle, 1, true)) and (not E.onlyTuned or row.tuned)
			and GC.InDealerFilter(row) then
			local item = list:Add("MRPListItem")
			item:SetLabel(row.name)

			if row.tuned then
				item:SetMeta("réglé")
				item:SetMetaColor(MRP.Color.Success)
			else
				item:SetMeta(row.live > 0 and (row.live .. " en jeu") or nil)
			end

			item:SetIcon(row.vtype == 2 and "key" or "gauge")
			item:SetSelected(row.class == E.class)
			item:MRPTooltip(row.class .. (row.category ~= "" and (" · " .. row.category) or "")
				.. (row.author and ("\nRéglé par " .. row.author .. " le " .. os.date("%d/%m/%Y", row.updated or 0)) or ""))
			item.DoClick = function() GC.Select(row.class) end

			shown = shown + 1
		end
	end

	if IsValid(E.countLabel) then
		local tuned = 0
		for _, r in ipairs(E.catalog or {}) do if r.tuned then tuned = tuned + 1 end end

		E.countLabel:SetText(("%d modèles · %d réglés%s%s"):format(#(E.catalog or {}), tuned,
			GC.DealerFilterActive() and (" · " .. shown .. " affichés") or "",
			E.enabled == false and " · réglages désactivés" or ""))
	end

	if IsValid(E.dealerButton) then E.dealerButton:Sync() end
end

local function buildList(parent)
	local col = vgui.Create("Panel", parent)
	col:Dock(LEFT)
	col:SetWide(S(320))
	col:DockMargin(0, 0, S(MRP.Space.MD), 0)

	local search = vgui.Create("MRPSearch", col)
	search:Dock(TOP)
	search:SetPlaceholder("Modèle ou classe…")
	search:SetValue(E.filter or "")
	search.OnSearch = function(_, text)
		E.filter = text or ""
		refreshList()
	end

	local filters = vgui.Create("Panel", col)
	filters:Dock(TOP)
	filters:SetTall(S(44))
	filters:DockMargin(0, S(MRP.Space.XS), 0, S(MRP.Space.XS))

	local all, tuned

	local function paintFilters()
		all:SetVariant(E.onlyTuned and "ghost" or "secondary")
		tuned:SetVariant(E.onlyTuned and "secondary" or "ghost")
	end

	all = vgui.Create("MRPButton", filters)
	all:SetLabel("Tous")
	all:SetButtonSize("sm")
	all:SizeToLabel()
	all:Dock(LEFT)
	all.DoClick = function() E.onlyTuned = false paintFilters() refreshList() end

	tuned = vgui.Create("MRPButton", filters)
	tuned:SetLabel("Réglés")
	tuned:SetButtonSize("sm")
	tuned:SizeToLabel()
	tuned:Dock(LEFT)
	tuned:DockMargin(S(MRP.Space.XS), 0, 0, 0)
	tuned.DoClick = function() E.onlyTuned = true paintFilters() refreshList() end

	local mine = vgui.Create("MRPButton", filters)
	mine:SetLabel("Mon véhicule")
	mine:SetIcon("target")
	mine:SetVariant("outline")
	mine:SetButtonSize("sm")
	mine:SizeToLabel()
	mine:Dock(RIGHT)
	mine:MRPTooltip("Le modèle que vous conduisez, ou à défaut celui que vous visez.")
	mine.DoClick = function()
		local class = GC.CurrentClass()
		if not class then return MRP.Notify("Montez dans un véhicule Glide, ou visez-en un de près.", "warning") end
		GC.Select(class)
	end

	paintFilters()

	 
	 
	local dealer = vgui.Create("MRPButton", col)
	dealer:Dock(TOP)
	dealer:SetButtonSize("sm")
	dealer:SetIcon("filter")
	dealer:DockMargin(0, 0, 0, S(MRP.Space.XS))
	dealer:MRPTooltip("Ne montrer que les modèles proposés aux joueurs par certains catalogues de concession, à la vente ou de service.")
	function dealer:Sync()
		local n = 0
		for _ in pairs(E.dealerFilter or {}) do n = n + 1 end

		if n == 0 then
			self:SetLabel("Catalogues : tous les modèles")
			self:SetVariant("ghost")
		else
			local name
			if n == 1 then
				local id = next(E.dealerFilter)
				for _, c in ipairs(E.dealers or {}) do if c.id == id then name = c.name end end
			end
			self:SetLabel("Catalogues : " .. (name or (n .. " cochés")))
			self:SetVariant("secondary")
		end
	end
	dealer.DoClick = function()
		MRP.Play("Click")
		GC.OpenDealerFilter(refreshList)
	end
	dealer.DoRightClick = function()
		E.dealerFilter = nil
		refreshList()
	end
	E.dealerButton = dealer
	dealer:Sync()

	local count = vgui.Create("MRPLabel", col)
	count:Dock(BOTTOM)
	count:SetRole("Caption")
	count:SetColor(MRP.Color.TextMuted)
	count:DockMargin(0, S(MRP.Space.XS), 0, 0)
	E.countLabel = count

	local list = vgui.Create("MRPScrollPanel", col)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)
	E.list = list

	refreshList()
end

 
 
 

local buildRight

local function placeholder(parent, text, icon)
	local p = vgui.Create("Panel", parent)
	p:Dock(FILL)
	p.Paint = function(_, w, h)
		MRP.Icon(icon or "gauge", w / 2 - S(32), h / 2 - S(80), S(64), MRP.Color.TextDisabled)
		Draw.Text(text, MRP.Font.Body, w / 2, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_CENTER)
	end
	return p
end

local function buildHeader(parent)
	local head = vgui.Create("Panel", parent)
	head:Dock(TOP)
	head:SetTall(S(64))

	head.Paint = function(_, w, h)
		local o = E.origin
		if not o then return end

		Draw.Text(o.name, MRP.Font.H2, 0, S(2), MRP.Color.Text)

		local live = E.sheet and E.sheet.live or 0
		local parts = { o.class }
		if o.category ~= "" then parts[#parts + 1] = o.category end
		parts[#parts + 1] = ("%d roues · masse %s"):format(#o.wheels, MRP.Number(math.Round(value("chassisMass") or 0)))
		parts[#parts + 1] = live > 0 and (live .. " en jeu") or "aucun en jeu"

		Draw.Text(table.concat(parts, "  ·  "), MRP.Font.Small, 0, S(40), MRP.Color.TextMuted)

		local stored = E.sheet and E.sheet.stored
		local status, col

		if E.trial then
			status, col = "Essai en cours sur votre véhicule", MRP.Color.Info
		elseif E.dirty then
			status, col = "Modifications non enregistrées", MRP.Color.Warning
		elseif stored then
			status, col = ("Réglage enregistré le %s%s"):format(os.date("%d/%m/%Y à %H:%M", stored.updated or 0),
				(stored.author or "") ~= "" and (" par " .. stored.author) or ""), MRP.Color.Success
		else
			status, col = "Origine du pack, aucun réglage", MRP.Color.TextMuted
		end

		local tw = MRP.TextWidth(status, MRP.Font.SmallStrong)
		Draw.RoundedBox(w - tw - S(34), S(6), tw + S(34), S(30), S(MRP.Radius.Pill), MRP.Alpha(col, 40))
		Draw.Circle(w - tw - S(20), S(21), S(4), col)
		Draw.Text(status, MRP.Font.SmallStrong, w - S(12), S(21), col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	return head
end

local function footerButton(parent, label, icon, variant, dock, fn, tip)
	local b = vgui.Create("MRPButton", parent)
	b:SetLabel(label)
	if icon then b:SetIcon(icon) end
	b:SetVariant(variant)
	b:SizeToLabel()
	b:Dock(dock)
	b:DockMargin(dock == LEFT and 0 or S(MRP.Space.XS), 0, dock == LEFT and S(MRP.Space.XS) or 0, 0)
	if tip then b:MRPTooltip(tip) end
	b.DoClick = function()
		MRP.Play("Click")
		fn(b)
	end
	return b
end

local function doSave()
	E.saving = true
	send("Save", function()
		MRP.Net.WriteString(E.class, 96)
		MRP.Net.WriteTable(GC.CleanProfile(E.work))
	end)
end

local function buildFooter(parent)
	local foot = vgui.Create("Panel", parent)
	foot:Dock(BOTTOM)
	foot:SetTall(S(54))
	foot:DockMargin(0, S(MRP.Space.SM), 0, 0)

	footerButton(foot, "Rétablir l'origine", "trash", "danger", LEFT, function()
		MRP.Confirm("Rétablir l'origine", ("Retirer tout réglage de « %s » ? Les véhicules en jeu reprennent immédiatement les valeurs de leur pack. La version actuelle reste dans l'historique."):format(E.origin.name),
			function()
				E.saving = true
				send("Reset", function() MRP.Net.WriteString(E.class, 96) end)
			end)
	end)

	footerButton(foot, "Copier depuis…", "layers", "secondary", LEFT, function()
		GC.OpenCopyDialog()
	end, "Reprend les chiffres d'un autre modèle, famille par famille, pour partir de son réglage. Rien n'est enregistré.")

	footerButton(foot, "Relire l'origine", "refresh", "ghost", LEFT, function()
		send("Reprobe", function() MRP.Net.WriteString(E.class, 96) end)
	end, "Refait apparaître le modèle hors carte pour relire ses valeurs de pack.")

	E.saveButton = footerButton(foot, "Enregistrer", "check", "primary", RIGHT, function()
		doSave()
	end, "Enregistre pour le modèle et l'applique tout de suite à tous ses véhicules en jeu.")

	E.trialButton = footerButton(foot, E.trial and "Mettre à jour l'essai" or "Essayer", "play", "secondary", RIGHT, function()
		send("Trial", function()
			MRP.Net.WriteString(E.class, 96)
			MRP.Net.WriteTable(GC.CleanProfile(E.work))
		end)
		E.trialSpec = table.Copy(spec())
	end, "Pose le réglage sur le véhicule que vous conduisez (ou visez), sans l'enregistrer. Fermez l'atelier pour rouler ; il garde votre travail.")

	if E.trial then
		footerButton(foot, "Terminer l'essai", "close", "ghost", RIGHT, function()
			send("EndTrial")
		end)
	end

	footerButton(foot, "Annuler", nil, "ghost", RIGHT, function()
		local stored = E.sheet and E.sheet.stored
		E.work = copyProfile(stored and stored.profile)
		touch()
		E.dirty = false
		buildRight()
	end, "Revient au réglage enregistré.")

	return foot
end

local function buildContent(parent)
	if IsValid(E.content) then E.content:Remove() end

	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)
	E.content = scroll
	E.gearTable = nil

	if E.tab == "summary" then
		buildSummary(scroll)
	else
		local cat
		for _, c in ipairs(GC.Categories) do if c.id == E.tab then cat = c end end
		cat = cat or GC.Categories[1]

		local intro = note(scroll, cat.desc)
		intro:DockMargin(0, 0, 0, S(MRP.Space.XS))

		buildCategory(scroll, cat.id)
	end
end

buildRight = function()
	local right = E.right
	if not IsValid(right) then return end

	right:Clear()
	E.content = nil

	if not E.class then
		return placeholder(right, "Choisissez un modèle dans la liste.")
	end

	if not E.origin then
		return placeholder(right, "Lecture de la fiche du véhicule…", "refresh")
	end

	buildHeader(right)

	local kpi = vgui.Create("Panel", right)
	kpi:Dock(TOP)
	kpi:SetTall(S(92))
	kpi:DockMargin(0, S(MRP.Space.XS), 0, S(MRP.Space.MD))
	kpi.Paint = paintTiles

	buildFooter(right)

	local body = vgui.Create("Panel", right)
	body:Dock(FILL)

	local tabs = vgui.Create("MRPTabs", body)
	tabs:SetVertical(true)
	tabs:Dock(LEFT)
	tabs:SetWide(S(236))
	tabs:DockMargin(0, 0, S(MRP.Space.MD), 0)

	for _, c in ipairs(GC.Categories) do tabs:AddTab(c.id, c.label, c.icon) end
	tabs:AddTab("summary", "Récapitulatif", "check")

	tabs:SetActiveTab(E.tab, true)
	tabs.OnTabChanged = function(_, id)
		E.tab = id
		buildContent(body)
	end

	buildContent(body)
end

 
 
 

local function loadSheet(data)
	E.sheet = data
	E.origin = data.origin
	E.origin.gears = GC.NumKeys(E.origin.gears)
	E.originSpec = GC.Spec(E.origin, nil)
	E.oSummary = GC.Summary(E.originSpec)
	E.specCache = nil
	E.summaryDue = true
end

function GC.Select(class)
	if class == E.class and E.origin then return end

	local function go()
		E.class = class
		E.origin = nil
		E.sheet = nil
		E.work = emptyWork()
		E.dirty = false
		E.specCache = nil

		refreshList()
		buildRight()

		send("Open", function() MRP.Net.WriteString(class, 96) end)
	end

	if E.dirty and E.class then
		return MRP.Confirm("Modifications non enregistrées",
			"Le réglage en cours n'est pas enregistré. Passer à un autre modèle l'abandonne.", go)
	end

	go()
end

function GC.OpenEditor(class)
	local ply = LocalPlayer()

	 
	 
	 
	if not (ply:IsSuperAdmin() or MRP.HasAccess(ply, GC.PRIV)) then
		return MRP.Notify("Réservé à l'équipe (privilège mrp_glideconfig).", "danger")
	end

	if IsValid(E.frame) then
		if class then GC.Select(class) end
		return
	end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Atelier de réglage")
	f:SetSubtitle("Véhicules Glide : moteur, boîte, freins, suspension, tenue de route")
	f:SetIcon("gauge")
	f:SetResponsiveSize(0.92, 0.9, 1180, 700, 1840, 1040)
	f:Open()
	E.frame = f

	buildList(f.Body)

	local right = vgui.Create("Panel", f.Body)
	right:Dock(FILL)
	E.right = right

	 
	listeners.frame = function()
		if IsValid(E.gearTable) then E.gearTable:Sync() end
	end

	send("Catalog")

	if class and class ~= E.class then
		GC.Select(class)
	elseif E.class then
		 
		send("Open", function() MRP.Net.WriteString(E.class, 96) end)
		buildRight()
	else
		buildRight()
	end
end

concommand.Add("mrp_glideconfig", function(_, _, args)
	GC.OpenEditor(args[1] and args[1] ~= "" and args[1] or nil)
end)

 
 
 

 
local function sameGears(a, b)
	for k, v in pairs(a) do if not near(v, b[k]) then return false end end
	for k in pairs(b) do if a[k] == nil then return false end end

	return true
end

 
 
 
local function copyFrom(data)
	local cats = E.copyCats or {}

	E.copyFrom = nil
	E.copyCats = nil
	if not E.origin or not data.origin then return end

	local stored = data.stored and data.stored.profile
	local other = GC.Spec(data.origin, stored and copyProfile(stored) or nil)

	local n = 0

	for _, key in ipairs(GC.Order) do
		local f = GC.Fields[key]
		local v = other.v[key]

		if f and cats[f.cat] and v ~= nil then
			if near(v, originValue(key)) then E.work.values[key] = nil else E.work.values[key] = v end
			n = n + 1
		end
	end

	 
	if cats.gearbox then
		local g = GC.NumKeys(other.gears)

		if next(g) ~= nil then
			E.work.gears = not sameGears(g, GC.NumKeys(E.origin.gears)) and table.Copy(g) or nil
		end

		E.work.up = stored and stored.up and GC.NumKeys(stored.up) or nil
		E.work.down = stored and stored.down and GC.NumKeys(stored.down) or nil
	end

	touch()
	buildRight()

	MRP.Notify(("Réglage de « %s » repris (%d valeur%s). Modifiez, essayez, puis « Enregistrer »."):format(
		data.origin.name, n, n > 1 and "s" or ""), "success")
end

 
 
function GC.OpenCopyDialog()
	if not E.origin then return end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Copier depuis un autre modèle")
	frame:SetSubtitle(("Ses chiffres remplacent ceux de « %s » dans l'atelier, pour les familles cochées. Rien n'est enregistré."):format(E.origin.name))
	frame:SetBodyPadding(MRP.Space.LG)
	frame:SetDraggable(false)
	frame:SetSize(S(620), S(760))

	local chosen
	local copyBtn

	local search = vgui.Create("MRPSearch", frame.Body)
	search:Dock(TOP)
	search:SetPlaceholder("Modèle ou classe…")

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(TOP)
	list:SetTall(S(300))
	list:DockMargin(0, S(MRP.Space.XS), 0, S(MRP.Space.MD))
	list:SetItemSpacing(MRP.Space.XXS)

	local rows = {}
	for _, r in ipairs(E.catalog or {}) do
		if r.class ~= E.class then rows[#rows + 1] = r end
	end

	 
	table.sort(rows, function(a, b)
		if (a.tuned or false) ~= (b.tuned or false) then return a.tuned == true end
		return MRP.Fold(a.name) < MRP.Fold(b.name)
	end)

	local function fill(text)
		list:GetCanvas():Clear()

		local needle = MRP.Fold(text or "")

		for _, row in ipairs(rows) do
			local hay = MRP.Fold(row.name .. " " .. row.class .. " " .. (row.category or ""))

			if needle == "" or string.find(hay, needle, 1, true) then
				local item = list:Add("MRPListItem")
				item:SetLabel(row.name)
				item:SetIcon(row.vtype == 2 and "key" or "gauge")
				item:SetSelected(row.class == chosen)

				if row.tuned then
					item:SetMeta("réglé")
					item:SetMetaColor(MRP.Color.Success)
				end

				item.DoClick = function()
					chosen = row.class
					if IsValid(copyBtn) then copyBtn:SetEnabled(true) end
					fill(search:GetValue())
				end
			end
		end
	end

	search.OnSearch = function(_, text) fill(text) end
	fill("")

	local title = vgui.Create("MRPLabel", frame.Body)
	title:Dock(TOP)
	title:SetRole("Small")
	title:SetColor(MRP.Color.TextMuted)
	title:SetText("À reprendre")
	title:SizeToContentsY()
	title:DockMargin(0, 0, 0, S(MRP.Space.XS))

	 
	 
	local boxes = {}
	local grid = vgui.Create("Panel", frame.Body)
	grid:Dock(TOP)

	local half = math.ceil(#GC.Categories / 2)
	local rowH = S(34)
	grid:SetTall(half * rowH + (half - 1) * S(MRP.Space.XS))

	for i, c in ipairs(GC.Categories) do
		local box = vgui.Create("MRPCheckBox", grid)
		box:SetLabel(c.label)
		box:SetChecked(c.id ~= "armor", true)
		boxes[c.id] = box
		box.mrpIndex = i
	end

	grid.PerformLayout = function(_, w)
		local colW = math.floor((w - S(MRP.Space.MD)) / 2)

		for _, c in ipairs(GC.Categories) do
			local box = boxes[c.id]
			local i = box.mrpIndex - 1
			local col = i >= half and 1 or 0
			local line = i % half

			box:SetPos(col * (colW + S(MRP.Space.MD)), line * (rowH + S(MRP.Space.XS)))
			box:SetSize(colW, rowH)
		end
	end

	local bar = vgui.Create("Panel", frame.Body)
	bar:Dock(BOTTOM)
	bar:SetTall(S(44))
	bar:DockMargin(0, S(MRP.Space.MD), 0, 0)
	bar.Paint = function() end

	copyBtn = vgui.Create("MRPButton", bar)
	copyBtn:Dock(RIGHT)
	copyBtn:SetVariant("primary")
	copyBtn:SetIcon("layers")
	copyBtn:SetLabel("Copier ici")
	copyBtn:SizeToLabel(MRP.Space.MD)
	copyBtn:SetEnabled(false)
	copyBtn.DoClick = function()
		if not chosen then return end

		local cats, any = {}, false
		for id, box in pairs(boxes) do
			if box:GetChecked() then cats[id] = true any = true end
		end

		if not any then return MRP.Notify("Cochez au moins une famille à reprendre.", "warning") end

		MRP.Play("Click")
		frame:Close()

		E.copyFrom = chosen
		E.copyCats = cats
		send("Open", function() MRP.Net.WriteString(chosen, 96) end)
	end

	local cancel = vgui.Create("MRPButton", bar)
	cancel:Dock(RIGHT)
	cancel:DockMargin(0, 0, S(MRP.Space.SM), 0)
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel(MRP.Space.MD)
	cancel.DoClick = function() frame:Close() end

	 
	frame:InvalidateLayout(true)
	frame.Body:InvalidateLayout(true)

	local tall = 0
	for _, child in ipairs(frame.Body:GetChildren()) do
		local _, top, _, bottom = child:GetDockMargin()
		tall = tall + child:GetTall() + (top or 0) + (bottom or 0)
	end

	frame:SetTall(math.min(frame:HeaderHeight() + frame:BodyPadding() * 2 + tall, ScrH() * 0.9))
	frame:Open()
end

net.Receive(NET .. "Reply", function()
	local kind = MRP.Net.ReadString(32)
	local data = MRP.Net.ReadTable(1024 * 1024) or {}

	if kind == "catalog" then
		E.catalog = data.list or {}
		E.dealers = data.dealers or {}
		E.enabled = data.enabled
		refreshList()

	elseif kind == "sheet" then
		if E.copyFrom and data.class == E.copyFrom then return copyFrom(data) end
		if data.class ~= E.class then return end

		local stored = data.stored and data.stored.profile

		loadSheet(data)

		 
		 
		 
		if E.saving or not E.dirty then
			E.work = copyProfile(stored)
			E.dirty = false
		end

		E.saving = false
		buildRight()

	elseif kind == "version" then
		if data.class ~= E.class then return end

		E.work = copyProfile(data.profile)
		touch()
		buildRight()
		MRP.Notify("Version chargée dans l'atelier : « Enregistrer » pour la remettre en service.", "info")

	elseif kind == "trial" then
		E.trial = data.active and data or nil
		if not data.active then E.trialSpec = nil end
		GC.TrialState = E.trial and { ent = data.ent, spec = E.trialSpec } or nil
		if IsValid(E.right) and E.origin then buildRight() end
	end
end)

