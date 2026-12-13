-- oink.industries
-- lua source: addons/mrp_concession/lua/mrp_concession/cl_editor.lua






















MRP_Concession = MRP_Concession or {}

local C = MRP_Concession

local function S(n) return MRP.S(n) end

local FILTERS = {
	{ label = "Dans ce catalogue", fn = function(v) return v.here == true end },
	{ label = "Tous les véhicules", fn = function() return true end },
	{ label = "Hors de ce catalogue", fn = function(v) return v.here ~= true end },
}

 
 
 
 
local function lowerLabel(v) return string.lower(v.label or v.class or "") end

local function byName(a, b) return lowerLabel(a) < lowerLabel(b) end

 
 
local function priceKey(v)
	if (v.gold or 0) > 0 then return 2, v.gold end
	if v.price then return 1, v.price end

	return 3, 0
end

local function byPrice(desc)
	return function(a, b)
		local ga, pa = priceKey(a)
		local gb, pb = priceKey(b)

		if ga ~= gb then
			if ga == 3 or gb == 3 then return gb == 3 end

			if desc then return ga > gb end

			return ga < gb
		end

		if pa ~= pb then
			if desc then return pa > pb end

			return pa < pb
		end

		return byName(a, b)
	end
end

local function categoryOf(v)
	local c = v.category

	if not c or c == "" then c = v.defaultCategory end

	return string.lower(c or "")
end

local SORTS = {
	{ label = "Nom : A à Z", fn = byName },
	{ label = "Nom : Z à A", fn = function(a, b) return lowerLabel(a) > lowerLabel(b) end },
	{ label = "Prix croissant", fn = byPrice(false) },
	{ label = "Prix décroissant", fn = byPrice(true) },
	{ label = "Catégorie", fn = function(a, b)
		local ca, cb = categoryOf(a), categoryOf(b)
		if ca ~= cb then return ca < cb end

		return byPrice(false)(a, b)
	end },
	{ label = "Niveau exigé", fn = function(a, b)
		local la, lb = a.price and (a.level or 0) or math.huge, b.price and (b.level or 0) or math.huge
		if la ~= lb then return la < lb end

		return byName(a, b)
	end },
}





local GOLD_STEP = 10000  
local BULK_PREVIEW = 12

local function bulkPrice(v, mode, value)
	if (v.gold or 0) > 0 then
		local g

		if mode == "mul" then g = v.gold * value
		elseif mode == "pct" then g = v.gold * (1 + value / 100)
		else return nil end

		return v.price or 0, math.max(GOLD_STEP, math.Round(g / GOLD_STEP) * GOLD_STEP)
	end

	local p = v.price or 0

	if mode == "mul" then p = p * value
	elseif mode == "pct" then p = p * (1 + value / 100)
	elseif mode == "add" then p = p + value
	elseif mode == "set" then p = value
	else return nil end

	return math.Clamp(math.Round(p / 100) * 100, 100, C.MaxPrice or 50000000), 0
end

local function priceText(price, gold)
	if (gold or 0) > 0 and MRP_Gold then return MRP_Gold.Format(gold) end

	return MRP.Money(price or 0)
end

 
local function parseNumber(text)
	text = string.gsub(string.lower(tostring(text or "")), "[%s%%x×$]", "")
	text = string.gsub(text, ",", ".")

	return tonumber(text)
end

local BULK_MODES = {
	mul = { label = "Multiplier le prix", icon = "close", ask = "Multiplier par",
		help = "Par exemple 2 pour doubler, 0,5 pour diviser par deux. S'applique aussi aux prix en Gold.",
		placeholder = "Ex. 2", min = 0.01, max = 100, verb = function(x) return "× " .. x end },
	pct = { label = "Pourcentage", icon = "arrowup", ask = "Pourcentage",
		help = "Positif pour augmenter, négatif pour baisser : 10 ou -15. S'applique aussi aux prix en Gold.",
		placeholder = "Ex. 10 ou -15", min = -99, max = 1000,
		verb = function(x) return (x >= 0 and "+" or "") .. x .. " %" end },
	add = { label = "Ajouter ou retirer un montant", icon = "plus", ask = "Montant en $",
		help = "Positif pour augmenter, négatif pour baisser : 50000 ou -20000. Les véhicules en Gold ne changent pas.",
		placeholder = "Ex. 50000 ou -20000",
		verb = function(x) return (x >= 0 and "+ " or "- ") .. MRP.Money(math.abs(x)) end },
	set = { label = "Même prix pour tous", icon = "money", ask = "Prix en $",
		help = "Tous les véhicules cochés en $ passent à ce prix. Les véhicules en Gold ne changent pas.",
		placeholder = "Ex. 250000", min = 0, verb = function(x) return "= " .. MRP.Money(x) end },
}

local BULK_ORDER = { "mul", "pct", "add", "set" }

local function field(parent, label, placeholder)
	local title = vgui.Create("MRPLabel", parent)
	title:Dock(TOP)
	title:SetRole("Small")
	title:SetColor(MRP.Color.TextSoft)
	title:SetText(label)
	title:SetTall(S(28))
	title:DockMargin(0, S(MRP.Space.MD), 0, S(MRP.Space.XXS))

	local entry = vgui.Create("MRPTextEntry", parent)
	entry:Dock(TOP)
	entry:SetPlaceholder(placeholder or "")

	return entry
end

local function build(f)
	local body = f.Body
	 
	local state = { selected = nil, filter = 1, query = "", sort = SORTS[C.EditorSort or 1] and C.EditorSort or 1,
		checked = {}, visible = {} }

	local list = vgui.Create("Panel", body)
	list:Dock(LEFT)
	list:SetWide(S(380))
	list:DockMargin(0, 0, S(MRP.Space.LG), 0)

	local side = vgui.Create("MRPPanel", body)
	side:Dock(RIGHT)
	side:SetWide(S(420))
	side:SetVariant("surface")
	side:SetPadding(MRP.Space.LG)
	side:DockMargin(S(MRP.Space.LG), 0, 0, 0)

	local center = vgui.Create("Panel", body)
	center:Dock(FILL)

	 
	local search = vgui.Create("MRPSearch", list)
	search:Dock(TOP)
	search:SetPlaceholder("Classe ou nom")

	 
	local tools = vgui.Create("Panel", list)
	tools:Dock(TOP)
	tools:DockMargin(0, S(MRP.Space.SM), 0, S(MRP.Space.SM))

	local filterBox = vgui.Create("MRPComboBox", tools)
	filterBox:Dock(LEFT)

	for i, flt in ipairs(FILTERS) do filterBox:AddChoice(flt.label, i, i == 1) end

	local sortBox = vgui.Create("MRPComboBox", tools)
	sortBox:Dock(FILL)
	sortBox:DockMargin(S(MRP.Space.SM), 0, 0, 0)

	for i, srt in ipairs(SORTS) do sortBox:AddChoice(srt.label, i, i == state.sort) end

	tools:SetTall(filterBox:GetTall())
	tools.PerformLayout = function(self, w)
		filterBox:SetWide(math.floor((w - S(MRP.Space.SM)) / 2))
	end

	 
	 
	local bulkBar = vgui.Create("Panel", list)
	bulkBar:Dock(TOP)
	bulkBar:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local allBox = vgui.Create("MRPCheckBox", bulkBar)
	allBox:Dock(LEFT)
	allBox:SetWide(S(170))
	allBox:SetLabel("Tout cocher")

	local bulkBtn = vgui.Create("MRPButton", bulkBar)
	bulkBtn:Dock(FILL)
	bulkBtn:DockMargin(S(MRP.Space.SM), 0, 0, 0)
	bulkBtn:SetVariant("outline")
	bulkBtn:SetIcon("wallet")

	bulkBar:SetTall(bulkBtn:GetTall())

	local scroll = vgui.Create("MRPScrollPanel", list)
	scroll:Dock(FILL)

	 
	local head = vgui.Create("Panel", center)
	head:Dock(TOP)
	head:SetTall(S(78))
	head.m_kicker, head.m_title = "", ""
	head.Paint = function(self)
		MRP.Draw.Text(self.m_kicker, MRP.Font.Caption, 0, 0, MRP.Color.TextMuted)
		MRP.Draw.Text(self.m_title, MRP.Font.H1, 0, S(22), MRP.Color.Text)
	end

	local stats = vgui.Create("MRPLabel", center)
	stats:Dock(BOTTOM)
	stats:SetRole("Small")
	stats:SetColor(MRP.Color.TextSoft)
	stats:SetWrap(true)
	stats:SetAutoHeight(true)
	stats:DockMargin(0, S(MRP.Space.MD), 0, 0)

	local viewer = vgui.Create("MRPConcessionViewer", center)
	viewer:Dock(FILL)

	 
	local title = vgui.Create("MRPSectionTitle", side)
	title:Dock(TOP)
	title:SetText("En vente")

	 
	local shared = vgui.Create("MRPLabel", side)
	shared:Dock(TOP)
	shared:SetRole("Caption")
	shared:SetColor(MRP.Color.TextMuted)
	shared:SetWrap(true)
	shared:SetAutoHeight(true)
	shared:DockMargin(0, 0, 0, S(MRP.Space.SM))

	 
	 
	 
	local fields = vgui.Create("MRPScrollPanel", side)
	fields:Dock(FILL)
	fields:DockMargin(0, 0, 0, S(MRP.Space.MD))

	local priceEntry = field(fields, "Prix", "Ex. 25000")
	priceEntry:SetNumeric(true)

	 
	 
	local goldEntry = field(fields, "Prix en Gold (vide = vendu en $)", "Ex. 6,5")
	local levelEntry = field(fields, "Niveau exigé", "Ex. 40")
	levelEntry:SetNumeric(true)

	local catEntry = field(fields, "Catégorie", "")
	local nameEntry = field(fields, "Nom affiché", "")

	local save = vgui.Create("MRPButton", side)
	save:Dock(BOTTOM)
	save:SetIcon("check")

	local remove = vgui.Create("MRPButton", side)
	remove:Dock(BOTTOM)
	remove:SetVariant("danger")
	remove:SetIcon("trash")
	remove:SetLabel("Retirer de ce catalogue")
	remove:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local function show(v)
		state.selected = v

		for _, wrap in ipairs(scroll:GetCanvas():GetChildren()) do
			local row = wrap.m_row
			if IsValid(row) then row:SetSelected(row.m_item == v) end
		end

		head.m_kicker = v.class
		head.m_title = v.label

		viewer:SetVehicle(v.view)
		viewer:SetPaint(color_white)

		local s = v.spec

		if s then
			local parts = {}

			for _, def in ipairs(C.Gauges) do
				parts[#parts + 1] = def.label .. " " .. C.FormatGauge(def, s[def.key])
			end

			if s.mass then parts[#parts + 1] = "Masse " .. MRP.Number(s.mass) .. " kg" end

			stats:SetText(table.concat(parts, "  -  "))
		else
			stats:SetText(v.price and "Mesure en cours…" or "La fiche technique se mesure à la mise en vente.")
		end

		priceEntry:SetValue(v.price and tostring(v.price) or "")
		goldEntry:SetValue((v.gold or 0) > 0 and MRP_Gold and string.gsub(MRP_Gold.Format(v.gold), " G$", "") or "")
		levelEntry:SetValue((v.level or 0) > 0 and tostring(v.level) or "")
		catEntry:SetPlaceholder(v.defaultCategory)
		catEntry:SetValue(v.category or "")
		nameEntry:SetPlaceholder(v.label)
		nameEntry:SetValue(v.name or "")

		title:SetText(v.here and "Dans ce catalogue" or "Pas dans ce catalogue")
		shared:SetText(v.others and ("Aussi en vente : " .. v.others .. ". Le prix est le même partout.") or "")
		shared:SetVisible(v.others ~= nil)
		save:SetLabel(v.here and "Enregistrer" or "Ajouter à ce catalogue")
		remove:SetVisible(v.here == true)
		side:InvalidateLayout()
	end

	local function checkedList()
		local out = {}

		for _, v in ipairs(f.Vehicles or {}) do
			if v.price and state.checked[v.class] then out[#out + 1] = v end
		end

		return out
	end

	 
	local function syncBulk()
		local n = #checkedList()
		local all, any = true, false

		for _, v in ipairs(state.visible) do
			any = true
			if not state.checked[v.class] then all = false break end
		end

		allBox:SetChecked(any and all, true)
		bulkBtn:SetLabel(n > 0 and ("Prix de " .. n .. " véhicule" .. (n > 1 and "s" or "")) or "Cochez des véhicules")
		bulkBtn:SetEnabled(n > 0)
	end

	local function refresh()
		local q = string.lower(string.Trim(state.query or ""))
		local items = {}

		for _, v in ipairs(f.Vehicles or {}) do
			local okQ = q == "" or string.find(string.lower(v.class), q, 1, true)
				or string.find(string.lower(v.label), q, 1, true)

			if okQ and FILTERS[state.filter].fn(v) then items[#items + 1] = v end
		end

		table.sort(items, SORTS[state.sort].fn)

		scroll:Clear()

		local keep

		for _, v in ipairs(items) do
			if state.selected and v.class == state.selected.class then keep = v end
		end

		keep = keep or items[1]

		state.visible = {}

		for _, v in ipairs(items) do
			if v.price then state.visible[#state.visible + 1] = v end

			 
			 
			local wrap = scroll:Add("Panel")
			wrap:Dock(TOP)
			wrap:DockMargin(0, 0, 0, S(MRP.Space.XXS))

			local box = vgui.Create("MRPCheckBox", wrap)
			box:Dock(LEFT)
			box:SetWide(S(38))
			 
			 
			if not v.price then
				box.Paint = function() end
				box:SetMouseInputEnabled(false)
			end
			box:SetChecked(state.checked[v.class] == true, true)
			box.OnChange = function(_, on)
				state.checked[v.class] = on or nil
				syncBulk()
			end

			local row = vgui.Create("MRPListItem", wrap)
			row:Dock(FILL)
			wrap:SetTall(row:GetTall())
			wrap.m_row = row
			row:SetLabel(v.label)
			row:SetMeta(not v.price and "-" or ((v.gold or 0) > 0 and MRP_Gold and MRP_Gold.Format(v.gold))
				or MRP.Money(v.price))
			row:SetMuted(not v.here)

			if v.here then row:SetMetaColor(MRP.Color.Success) end

			row.m_item = v
			row:SetSelected(v == keep)
			row.DoClick = function() show(v) end
		end

		syncBulk()

		if keep then
			show(keep)
		elseif state.filter == 1 then
			 
			state.filter = 2
			filterBox:ChooseOptionID(2)
			refresh()
		end
	end

	search.OnSearch = function(_, text)
		state.query = text or ""
		refresh()
	end

	filterBox.OnSelect = function(_, _, data)
		state.filter = data or 1
		refresh()
	end

	allBox.OnChange = function(_, on)
		for _, v in ipairs(state.visible) do state.checked[v.class] = on or nil end

		for _, wrap in ipairs(scroll:GetCanvas():GetChildren()) do
			local box = wrap:GetChildren()[1]
			if IsValid(box) and box:IsMouseInputEnabled() and box.SetChecked then box:SetChecked(on, true) end
		end

		syncBulk()
	end

	 
	local function bulkApply(mode, value)
		local def = BULK_MODES[mode]
		local picked = checkedList()
		local lines, changed, skipped = {}, {}, 0

		for _, v in ipairs(picked) do
			local price, gold = bulkPrice(v, mode, value)

			if price then
				changed[#changed + 1] = v.class

				if #lines < BULK_PREVIEW then
					lines[#lines + 1] = v.label .. " : " .. priceText(v.price, v.gold) .. " → " .. priceText(price, gold)
				end
			else
				skipped = skipped + 1
			end
		end

		if #changed == 0 then
			return MRP.Notify("Aucun véhicule en $ dans la sélection : ce changement ne s'applique qu'au $.", "warning")
		end

		if #changed > #lines then lines[#lines + 1] = "… et " .. (#changed - #lines) .. " autre(s)." end
		if skipped > 0 then lines[#lines + 1] = skipped .. " en Gold ne change(nt) pas." end

		MRP.Confirm(def.verb(value) .. " sur " .. #changed .. " véhicule" .. (#changed > 1 and "s" or ""),
			table.concat(lines, "\n") .. "\n\nLe prix est celui du véhicule, le même dans tous ses catalogues.",
			function()
				C.Admin("bulk", { cat = f.Cat and f.Cat.id, classes = changed, mode = mode, value = value })
			end, { confirmLabel = "Appliquer" })
	end

	local function bulkAsk(mode)
		local def = BULK_MODES[mode]

		MRP.Prompt(def.label, def.help, function(text)
			local value = parseNumber(text)
			local min, max = def.min or -(C.MaxPrice or 50000000), def.max or (C.MaxPrice or 50000000)

			if not value or value ~= value or value < min or value > max or (mode == "mul" and value <= 0) then
				return MRP.Notify("Valeur invalide.", "danger")
			end

			bulkApply(mode, value)
		end, { placeholder = def.placeholder, confirmLabel = "Voir l'aperçu" })
	end

	bulkBtn.DoClick = function()
		if #checkedList() == 0 then return end

		local choices = {}

		for _, mode in ipairs(BULK_ORDER) do
			choices[#choices + 1] = { label = BULK_MODES[mode].label, data = mode, icon = BULK_MODES[mode].icon }
		end

		choices[#choices + 1] = { label = "Tout décocher", data = "clear", icon = "refresh" }

		MRP.Choose("Prix de la sélection", choices, function(_, _, mode)
			if mode == "clear" then
				state.checked = {}
				refresh()
			else
				bulkAsk(mode)
			end
		end, { subtitle = #checkedList() .. " véhicule(s) coché(s)." })
	end

	sortBox.OnSelect = function(_, _, data)
		state.sort = SORTS[data] and data or 1
		C.EditorSort = state.sort
		scroll:GetVBar():SetScroll(0)
		refresh()
	end

	save.DoClick = function()
		local v = state.selected
		if not v then return end

		local goldText = string.Trim(goldEntry:GetValue() or "")
		local gold = 0

		if goldText ~= "" then
			gold = MRP_Gold and MRP_Gold.Parse(goldText) or nil

			if not gold or gold <= 0 then
				return MRP.Notify("Indiquez un prix en Gold valide, par exemple 6,5.", "danger")
			end
		end

		local price = tonumber(priceEntry:GetValue()) or (gold > 0 and 0 or nil)

		if not price or price < 0 then
			return MRP.Notify("Indiquez un prix valide.", "danger")
		end

		local level = tonumber(levelEntry:GetValue()) or 0

		if level < 0 or level > C.MaxLevel then
			return MRP.Notify("Le niveau va de 0 à " .. C.MaxLevel .. ".", "danger")
		end

		C.Admin("set", {
			cat = f.Cat and f.Cat.id,
			class = v.class,
			price = math.floor(price),
			gold = gold,
			level = math.floor(level),
			category = catEntry:GetValue(),
			name = nameEntry:GetValue(),
		})
	end

	remove.DoClick = function()
		local v = state.selected
		if not v then return end

		MRP.Confirm("Retirer " .. v.label,
			v.others and ("Il reste en vente : " .. v.others .. ".")
				or "Il ne sera plus en vente. Ceux qui l'ont déjà acheté le gardent.",
			function() C.Admin("remove", { cat = f.Cat and f.Cat.id, class = v.class }) end)
	end

	f.Refresh = refresh
end

function C.OpenEditor(vehicles, cat)
	cat = istable(cat) and cat or {}

	local f = C.EditorWindow

	if IsValid(f) and f.Cat and f.Cat.id == cat.id then
		f.Vehicles = vehicles
		f.Refresh()

		return
	end

	if IsValid(f) then f:Remove() end

	f = vgui.Create("MRPFrame")
	f:SetTitle("Catalogue - " .. tostring(cat.name or "Concession"))
	f:SetSubtitle("Vente : prix, catégories" .. ((cat.jobNames and cat.jobNames ~= "")
		and (" - achat réservé : " .. cat.jobNames) or ""))
	f:SetResponsiveSize(0.88, 0.84, 1100, 660, 1720, 980)
	f.Vehicles = vehicles
	f.Cat = cat

	C.EditorWindow = f

	build(f)
	f:Open()
	f.Refresh()
end

net.Receive("mrp_concession.Editor", function()
	local data = MRP.Net.ReadTable(65000)
	if not istable(data) then return end

	C.OpenEditor(istable(data.vehicles) and data.vehicles or {}, data.cat)
end)

 
 
 
 
 
 
 
 
 
 

local function plural(n, word) return n .. " " .. word .. (n > 1 and "s" or "") end

local function jobsLabel(cat)
	return (cat.jobNames and cat.jobNames ~= "") and cat.jobNames or "tous les métiers"
end

local function jobsHelp(mode)
	return mode == "service"
		and "Eux seuls ouvrent cette concession ; chaque véhicule peut restreindre encore. Aucune case : tout le monde."
		or "Eux seuls achètent ici ; tout le monde voit le catalogue et sort ce qu'il possède. Aucune case : tout le monde."
end

local function catMenu(cat)
	local actions = {
		{ label = cat.mode == "service" and "Véhicules du catalogue" or "Véhicules et prix", data = "open", icon = "key" },
		{ label = "Métiers : " .. jobsLabel(cat), data = "jobs", icon = "users" },
	}

	if cat.mode == "service" then
		actions[#actions + 1] = {
			label = "Prise de service : " .. (cat.duty and "exigée" or "non exigée"), data = "duty", icon = "shield",
		}
	end

	actions[#actions + 1] = { label = "Renommer", data = "rename", icon = "edit" }

	if not cat.main then actions[#actions + 1] = { label = "Supprimer", data = "delete", icon = "trash" } end

	local subtitle = (cat.mode == "service" and "Service" or "Vente") .. (cat.main and " - catalogue principal" or "")
		.. " - " .. plural(cat.n, "véhicule") .. " - montré par " .. plural(cat.npcs, "PNJ")

	MRP.Choose(cat.name, actions, function(_, _, act)
		if act == "open" then
			C.Admin("cat_open", { id = cat.id })
		elseif act == "jobs" then
			MRP.ChooseJobs("Métiers - " .. cat.name, cat.jobs, function(value)
				C.Admin("cat_jobs", { id = cat.id, jobs = value })
			end, { subtitle = jobsHelp(cat.mode) })
		elseif act == "duty" then
			C.Admin("cat_duty", { id = cat.id, duty = not cat.duty })
		elseif act == "rename" then
			MRP.Prompt("Renommer le catalogue", "Le nom affiché par ses PNJ quand ils n'en ont pas un à eux.",
				function(name) C.Admin("cat_rename", { id = cat.id, name = name }) end,
				{ default = cat.name, confirmLabel = "Renommer" })
		elseif act == "delete" then
			MRP.Confirm("Supprimer « " .. cat.name .. " »",
				cat.mode == "service" and "Ses véhicules de service ne seront plus proposés nulle part."
					or "Ses véhicules ne seront plus vendus ici ; ceux qui les ont achetés les sortent à la concession principale.",
				function() C.Admin("cat_delete", { id = cat.id }) end,
				{ confirmLabel = "Supprimer", variant = "danger" })
		end
	end, { subtitle = subtitle, cancelLabel = "Retour", onCancel = function() C.Admin("cat_list") end })
end

local function newCatalog()
	MRP.Choose("Nouveau catalogue", {
		{ label = "Vente : on achète, le véhicule va au garage", data = "vente", icon = "wallet" },
		{ label = "Service : on sort un véhicule prêté, on le range", data = "service", icon = "shield" },
	}, function(_, _, mode)
		MRP.Prompt("Nom du catalogue", "Par exemple « Port de plaisance » ou « Garage des pompiers ».", function(name)
			MRP.ChooseJobs("Métiers - " .. name, "", function(value)
				C.Admin("cat_new", { name = name, mode = mode, jobs = value })
			end, { subtitle = jobsHelp(mode), confirmLabel = "Créer le catalogue" })
		end, { confirmLabel = "Suivant" })
	end)
end

net.Receive("mrp_concession.Catalogs", function()
	local data = MRP.Net.ReadTable(32000)
	if not (istable(data) and istable(data.list)) then return end

	 
	if data.open then
		for _, cat in ipairs(data.list) do
			if cat.id == data.open then return catMenu(cat) end
		end
	end

	local choices = { { label = "Nouveau catalogue", data = false, icon = "plus" } }

	for _, cat in ipairs(data.list) do
		choices[#choices + 1] = {
			label = ("%s - %s - %s - %s"):format(cat.name, cat.mode == "service" and "service" or "vente",
				plural(cat.n, "véhicule"), jobsLabel(cat)),
			data = cat, icon = cat.mode == "service" and "shield" or "key",
		}
	end

	MRP.Choose("Catalogues des concessions", choices, function(_, _, cat)
		if cat then catMenu(cat) else newCatalog() end
	end, { subtitle = MRP.Keys.Fill("Chaque PNJ montre le catalogue choisi dans sa fiche de l'éditeur de pose ({touche:@mrp_pose}).") })
end)

