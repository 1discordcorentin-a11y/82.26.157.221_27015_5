-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_bodykit.lua

















MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local S = function(v) return MRP.S(v) end

local GENERAL = "_general"
local ROW_H = 46

local function parseAmount(text)
	local n = tonumber((string.gsub(text or "", "[%s$]", "")))

	return n and math.floor(n) or nil
end

 
local function catalogVehicles()
	local data = MRP.Sync and MRP.Sync.Get("mrp_concession.catalog")
	local out = {}

	for _, v in ipairs(istable(data) and istable(data.vehicles) and data.vehicles or {}) do
		local class = isnumber(v.class) and tostring(v.class) or v.class

		if isstring(class) and not (T.IsServiceClass and T.IsServiceClass(class)) then
			local n = #T.BodyKitGroups(class)

			if n > 0 then out[#out + 1] = { class = class, name = tostring(v.name or class), count = n } end
		end
	end

	table.sort(out, function(a, b) return string.lower(a.name) < string.lower(b.name) end)

	return out
end

local function heading(list, title, help)
	local t = list:Add("MRPLabel")
	t:SetRole("H3")
	t:SetText(title)

	if help then
		local h = list:Add("MRPLabel")
		h:SetRole("Caption")
		h:SetColor(MRP.Color.TextMuted)
		h:SetWrap(true)
		h:SetAutoHeight(true)
		h:SetText(help)
	end
end

local function line(list)
	local r = list:Add("Panel")
	r:SetTall(S(ROW_H))

	return r
end

local function entry(r, wide, value, placeholder)
	local e = vgui.Create("MRPTextEntry", r)
	e:Dock(LEFT)
	e:DockMargin(0, S(3), S(MRP.Space.XS), S(3))
	e:SetWide(S(wide))
	e:SetPlaceholder(placeholder or "")
	e:SetValue(value or "")

	return e
end

local function combo(r, wide)
	local c = vgui.Create("MRPComboBox", r)
	c:Dock(LEFT)
	c:DockMargin(0, S(3), S(MRP.Space.XS), S(3))
	c:SetWide(S(wide))

	return c
end

 
local function viewCombo(r, current)
	local c = combo(r, 150)

	for _, v in ipairs(T.BodyKitViews) do c:AddChoice(v.name, v.id, v.id == current) end

	return c
end

 
 
local function categoryCombo(r, current, known)
	local c = combo(r, 200)
	local seen = {}

	local function add(cat, select)
		if seen[cat] then return end
		seen[cat] = true
		c:AddChoice(cat, cat, select)
	end

	for _, cat in ipairs(T.BodyKitCategories) do add(cat, cat == current) end
	for cat in SortedPairs(known) do add(cat, cat == current) end
	if current and not seen[current] then add(current, true) end

	c:AddChoice("Autre…", false)

	c.OnSelect = function(pnl, _, data)
		if data ~= false then return end

		MRP.Prompt("Nouvelle catégorie", "Nom de la catégorie", function(value)
			if not IsValid(pnl) then return end

			value = string.Trim(tostring(value or ""))
			if value == "" then return end

			local e = pnl:AddChoice(value, value)
			pnl:SelectEntry(e, true)
		end, { placeholder = "Ex. Kit large" })
	end

	return c
end

 
 
 

local function buildVehicle(parent, class, name)
	local groups = T.BodyKitGroups(class)

	 
	local known = {}
	for _, entryC in ipairs(istable(T.BodyKitConfig().classes) and T.BodyKitConfig().classes or {}) do
		for _, g in ipairs(istable(entryC) and istable(entryC.groups) and entryC.groups or {}) do
			if isstring(g.cat) and g.cat ~= "" then known[g.cat] = true end
		end
	end

	local viewer = vgui.Create("MRPTuningViewer", parent)
	viewer:Dock(TOP)
	viewer:SetTall(S(360))
	viewer:DockMargin(0, 0, 0, S(MRP.Space.SM))
	if viewer.SetStudio then viewer:SetStudio(true) end
	viewer:SetVehicleClass(class)
	viewer:SetView("overview", true)

	local save = vgui.Create("MRPButton", parent)
	save:Dock(BOTTOM)
	save:DockMargin(0, S(MRP.Space.SM), 0, 0)
	save:SetFullWidth(true)
	save:SetIcon("check")
	save:SetLabel("Enregistrer " .. name)

	local list = vgui.Create("MRPScrollPanel", parent)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	local price = T.VehiclePrice(class)
	local auto = price > 0 and math.floor(price * T.BodyKitPct() / 100) or T.BodyKitFallback()

	local intro = list:Add("MRPLabel")
	intro:SetRole("Caption")
	intro:SetColor(MRP.Color.TextMuted)
	intro:SetWrap(true)
	intro:SetAutoHeight(true)
	intro:SetText(("%d bodygroup(s). Sans prix saisi : %s (%s). Survolez une ligne ou une variante pour la voir sur la voiture. Désactivez ce qui n'est pas du tuning (feux, plaques, gyrophares...).")
		:format(#groups, T.FormatPrice(auto, "money"),
			price > 0 and (T.BodyKitPct() .. " % du prix du véhicule") or "prix de repli, véhicule sans prix en dollars"))

	local readers = {}

	for _, g in ipairs(groups) do
		local function look(variant)
			if not IsValid(viewer) then return end

			viewer:SetView(g.view or "overview")
			viewer:SetKitGroups(variant ~= nil and { [g.index] = variant } or nil)
		end

		local head = list:Add("MRPLabel")
		head:SetRole("SmallStrong")
		head:SetText(("%s - bodygroup « %s », n°%d, %d variantes"):format(g.name, g.raw, g.index, g.count))

		 
		local r1 = line(list)

		local on = vgui.Create("MRPToggle", r1)
		on:Dock(LEFT)
		on:SetWide(S(150))
		on:SetLabel("En vente")
		on:SetChecked(g.on)

		local nameE = entry(r1, 240, g.name, g.guess.name)
		local catC = categoryCombo(r1, g.cat, known)
		local viewC = viewCombo(r1, g.view)

		viewC.OnSelect = function(_, _, data)
			if IsValid(viewer) and data then viewer:SetView(data) end
		end

		 
		local r2 = line(list)

		local priceE = entry(r2, 170, g.price and tostring(g.price) or "", "auto : " .. T.FormatPrice(auto, "money"))

		local vip = vgui.Create("MRPCheckBox", r2)
		vip:Dock(LEFT)
		vip:DockMargin(S(MRP.Space.XS), S(10), S(MRP.Space.SM), S(10))
		vip:SetWide(S(130))
		if vip.SetLabel then vip:SetLabel(T.UltraName()) end
		vip:SetChecked(g.vip)

		local levelE = entry(r2, 110, g.level > 0 and tostring(g.level) or "", "niveau")

		 
		local r3 = list:Add("DIconLayout")
		r3:SetSpaceX(S(MRP.Space.XS))
		r3:SetSpaceY(S(MRP.Space.XS))

		local names = {}

		for v = 0, g.count - 1 do
			local e = r3:Add("MRPTextEntry")
			e:SetSize(S(170), S(40))
			e:SetPlaceholder(g.defaults[v])
			e:SetValue(g.variants[v] ~= g.defaults[v] and g.variants[v] or "")
			e:MRPTooltip(("Variante n°%d : survolez pour la voir."):format(v))
			e.OnCursorEntered = function() look(v) end

			names[v] = e
		end

		local function read()
			local o = { index = g.index }

			if not on:GetChecked() then o.off = true end

			local n = string.Trim(nameE:GetValue() or "")
			if n ~= "" and n ~= g.guess.name then o.name = n end

			local _, cat = catC:GetSelected()
			if isstring(cat) and cat ~= "" and cat ~= g.guess.cat then o.cat = cat end

			local _, view = viewC:GetSelected()
			if isstring(view) and view ~= g.guess.view then o.view = view end

			local p = parseAmount(priceE:GetValue())
			if p and p >= 0 then o.price = p end

			if vip:GetChecked() then o.vip = true end

			local lvl = tonumber(levelE:GetValue())
			if lvl and lvl >= 1 then o.level = math.floor(lvl) end

			local vlist = {}
			for v, e in pairs(names) do
				local vn = string.Trim(e:GetValue() or "")
				if vn ~= "" and vn ~= g.defaults[v] then vlist[#vlist + 1] = { v = v, name = vn } end
			end
			if #vlist > 0 then o.variants = vlist end

			return o
		end

		local copy = vgui.Create("MRPButton", r2)
		copy:Dock(LEFT)
		copy:DockMargin(S(MRP.Space.SM), S(3), 0, S(3))
		copy:SetButtonSize("sm")
		copy:SetVariant("outline")
		copy:SetIcon("layers")
		copy:SetLabel("Recopier vers les autres véhicules")
		copy:SizeToLabel()
		copy:MRPTooltip(("Le réglage de cette ligne va à tous les véhicules vendus qui ont un bodygroup « %s »."):format(g.raw))
		copy.DoClick = function()
			local o = read()
			o.raw, o.count = g.raw, g.count

			net.Start("mrp_tuning.BodyKitCopy")
				MRP.Net.WriteTable({ class = class, group = o })
			net.SendToServer()
		end

		for _, pnl in ipairs({ head, r1, r2 }) do
			pnl.OnCursorEntered = function() look(nil) if IsValid(viewer) then viewer:SetView(g.view or "overview") end end
			pnl:SetMouseInputEnabled(true)
		end

		readers[#readers + 1] = read

		local gap = list:Add("Panel")
		gap:SetTall(S(MRP.Space.SM))
	end

	save.DoClick = function()
		local out = {}

		for _, read in ipairs(readers) do
			local o = read()
			if table.Count(o) > 1 then out[#out + 1] = o end
		end

		net.Start("mrp_tuning.BodyKitSave")
			MRP.Net.WriteTable({ class = class, groups = out })
		net.SendToServer()
	end
end

 
 
 

local function buildGeneral(parent)
	local cfg = T.BodyKitConfig()

	local save = vgui.Create("MRPButton", parent)
	save:Dock(BOTTOM)
	save:DockMargin(0, S(MRP.Space.SM), 0, 0)
	save:SetFullWidth(true)
	save:SetIcon("check")
	save:SetLabel("Enregistrer les réglages généraux")

	local list = vgui.Create("MRPScrollPanel", parent)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	heading(list, "Prix d'une pièce sans prix saisi", "Une part du prix du véhicule au concessionnaire, en pour cent ; un véhicule sans prix en dollars (vendu en Gold) prend le prix de repli.")

	local r = line(list)
	local pctE = entry(r, 140, tostring(T.BodyKitPct()), "% du prix")
	local pl = vgui.Create("MRPLabel", r)
	pl:Dock(LEFT)
	pl:SetWide(S(120))
	pl:SetRole("Small")
	pl:SetText("% du prix")
	local fbE = entry(r, 170, tostring(T.BodyKitFallback()), "prix de repli")
	local fl = vgui.Create("MRPLabel", r)
	fl:Dock(LEFT)
	fl:SetWide(S(200))
	fl:SetRole("Small")
	fl:SetText("$ (prix de repli)")

	heading(list, "Dictionnaire", "Il pré-remplit le nom, la catégorie et la vue d'un bodygroup d'après son nom dans le modèle : des mots séparés par des virgules, la première ligne qui en trouve un gagne. Un nom vide garde le nom du modèle. Un réglage saisi pour un véhicule passe toujours devant.")

	local dictBox = list:Add("MRPColumn")
	dictBox:SetGap(MRP.Space.XXS)

	local rows = {}
	local resetDict = false

	local function addRow(e)
		local rr = dictBox:Add("Panel")
		rr:SetTall(S(ROW_H))

		local words = entry(rr, 380, e.words or "", "mots : bumper_front, bumpf")
		local nameE = entry(rr, 210, e.name or "", "nom affiché")
		local catE = entry(rr, 190, e.cat or "", "catégorie")
		local viewC = viewCombo(rr, e.view or "overview")

		local del = vgui.Create("MRPButton", rr)
		del:Dock(LEFT)
		del:DockMargin(0, S(3), 0, S(3))
		del:SetButtonSize("sm")
		del:SetVariant("ghost")
		del:SetIcon("close")
		del:SetLabel("")
		del:SizeToLabel()

		local rec = { panel = rr, words = words, name = nameE, cat = catE, view = viewC }
		rows[#rows + 1] = rec

		del.DoClick = function()
			rec.removed = true
			rr:Remove()
			dictBox:InvalidateLayout()
		end
	end

	for _, e in ipairs(T.BodyKitDict()) do addRow(e) end

	local actions = line(list)

	local add = vgui.Create("MRPButton", actions)
	add:Dock(LEFT)
	add:DockMargin(0, S(3), S(MRP.Space.SM), S(3))
	add:SetButtonSize("sm")
	add:SetVariant("outline")
	add:SetIcon("plus")
	add:SetLabel("Ajouter une ligne")
	add:SizeToLabel()
	add.DoClick = function() addRow({}) end

	local reset = vgui.Create("MRPButton", actions)
	reset:Dock(LEFT)
	reset:DockMargin(0, S(3), 0, S(3))
	reset:SetButtonSize("sm")
	reset:SetVariant("ghost")
	reset:SetIcon("refresh")
	reset:SetLabel("Remettre le dictionnaire d'origine")
	reset:SizeToLabel()
	reset.DoClick = function()
		resetDict = true
		MRP.Notify("Le dictionnaire d'origine sera remis à l'enregistrement.", "info")
	end

	save.DoClick = function()
		local dict = {}

		for _, rec in ipairs(rows) do
			if not rec.removed and IsValid(rec.words) then
				local w = string.Trim(rec.words:GetValue() or "")

				if w ~= "" then
					local _, view = rec.view:GetSelected()
					dict[#dict + 1] = { words = w, name = string.Trim(rec.name:GetValue() or ""),
						cat = string.Trim(rec.cat:GetValue() or ""), view = view or "overview" }
				end
			end
		end

		net.Start("mrp_tuning.BodyKitGlobal")
			MRP.Net.WriteTable({
				pct = tonumber((string.gsub(pctE:GetValue() or "", ",", "."))),
				fallback = parseAmount(fbE:GetValue()),
				dict = dict,
				resetDict = resetDict or nil,
			})
		net.SendToServer()
	end
end

 
 
 

function T.OpenBodyKitEditor()
	if IsValid(T.BodyKitEditorUI) then T.BodyKitEditorUI:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Kit carrosserie")
	frame:SetSubtitle("Les bodygroups de chaque véhicule vendu : en vente ou non, nom, catégorie, vue, prix et accès")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.86, 0.9, 1100, 700, 1800, 1150)
	frame:Open()

	T.BodyKitEditorUI = frame
	frame.OnClose = function() T.BodyKitEditorUI = nil end

	local left = vgui.Create("Panel", frame.Body)
	left:Dock(LEFT)
	left:SetWide(S(340))
	left:DockMargin(0, 0, S(MRP.Space.MD), 0)

	local search = vgui.Create("MRPSearch", left)
	search:Dock(TOP)
	search:DockMargin(0, 0, 0, S(MRP.Space.XS))
	search:SetPlaceholder("Chercher un véhicule")

	local tabs = vgui.Create("MRPTabs", left)
	tabs:Dock(FILL)
	tabs:SetVertical(true)

	tabs:AddTab(GENERAL, "Réglages généraux", "settings")
	tabs:AddHeader("Véhicules vendus")

	local names = {}

	for _, v in ipairs(catalogVehicles()) do
		local tab = tabs:AddTab(v.class, ("%s (%d)"):format(v.name, v.count), "edit")
		tab.terms = v.class
		names[v.class] = v.name
	end

	search.OnSearch = function(_, text) tabs:SetFilter(text) end

	local right = vgui.Create("Panel", frame.Body)
	right:Dock(FILL)

	local function show(id)
		right:Clear()

		if id == GENERAL or not id then
			buildGeneral(right)
		else
			buildVehicle(right, id, names[id] or id)
		end
	end

	tabs.OnTabChanged = function(_, id) show(id) end

	show(tabs:GetActiveTab())
end

 
 
concommand.Add("mrp_tuning_bodykit", function() T.OpenBodyKitEditor() end, nil,
	"Ouvre l'éditeur du kit carrosserie (staff)")

