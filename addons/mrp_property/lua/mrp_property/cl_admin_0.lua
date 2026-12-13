-- oink.industries
-- lua source: addons/mrp_property/lua/mrp_property/cl_admin.lua









local P = MRP_Property

 
 
local KIND = {
	buy = "achat", buy_org = "achat (organisation)", sell = "revente", session = "fin de session",
	org = "organisation hors ligne", seized = "saisie (taxe)", admin = "libérée par l'équipe",
	disband = "organisation dissoute", tax = "taxe", alarm = "alarme déclenchée",
	alarm_buy = "alarme posée", armor_buy = "blindage posé", breach = "porte soufflée", coowner = "clés acceptées", lockpicked = "porte forcée",
	deleted = "supprimée",
}

 
 
 

local function catalogList()
	return P.CatalogData and P.CatalogData.list or {}
end

 
local function namesAt(zone, group)
	local names = {}
	local inZone = zone and zone ~= P.NoZone

	for _, item in ipairs(catalogList()) do
		if (inZone and item.zone == zone) or (not inZone and (item.zone or P.NoZone) == P.NoZone and (item.group or "") == (group or "")) then
			names[#names + 1] = item.name
		end
	end

	return names
end

 
local function allGroups()
	local groups = {}

	for _, item in ipairs(catalogList()) do
		if (item.group or "") ~= "" then
			local g = groups[item.group] or { zones = {}, n = 0 }

			g.zones[item.zone or P.NoZone] = true
			g.n = g.n + 1
			groups[item.group] = g
		end
	end

	return groups
end

 
local function zoneAt(pos)
	if not pos or not MRP_GPS or not MRP_GPS.Where then return P.NoZone end

	local _, zone = MRP_GPS.Where(pos)

	return zone and zone.name or P.NoZone
end

 
local function sortZones(set)
	local list = table.GetKeys(set)

	table.sort(list, function(a, b)
		if a == P.NoZone then return false end
		if b == P.NoZone then return true end

		return MRP.Fold(a) < MRP.Fold(b)
	end)

	return list
end

 
local function byName(a, b)
	local ka = string.gsub(MRP.Fold(a.name), "%d+", function(d) return ("%08d"):format(tonumber(d)) end)
	local kb = string.gsub(MRP.Fold(b.name), "%d+", function(d) return ("%08d"):format(tonumber(d)) end)

	return ka < kb
end

 
 
 

 
 
 
local function pickGroup(title, zone, onPick, opts)
	opts = opts or {}

	local choices = { { label = "Nouveau groupe…", data = false, icon = "plus" } }
	local groups = allGroups()
	local names = table.GetKeys(groups)

	table.sort(names, function(a, b)
		local ia, ib = zone and groups[a].zones[zone] or false, zone and groups[b].zones[zone] or false

		if ia ~= ib then return ia end

		return MRP.Fold(a) < MRP.Fold(b)
	end)

	for _, name in ipairs(names) do
		local where = table.concat(sortZones(groups[name].zones), ", ")

		choices[#choices + 1] = { label = ("%s  (%s, %d)"):format(name, where, groups[name].n), data = name, icon = "layers" }
	end

	if opts.allowNone ~= false then
		choices[#choices + 1] = { label = "Aucun groupe", data = "", icon = "close" }
	end

	MRP.Choose(title, choices, function(_, _, data)
		if data ~= false then return onPick(data) end

		MRP.Prompt("Nouveau groupe", "Un immeuble, une rue, un lotissement : il se range dans son quartier.",
			function(raw)
				local name = P.CheckGroup(raw)

				if name == "" then return MRP.Notify("Donnez un nom au groupe.", "warning") end

				onPick(name)
			end, { placeholder = "Ex. : Immeuble Mairie", confirmLabel = "Créer" })
	end, { subtitle = zone and ("Quartier : " .. zone) or nil })
end

local function moveToGroup(ids, zone, onDone)
	if #ids == 0 then return end

	pickGroup(#ids > 1 and ("Ranger %d propriétés"):format(#ids) or "Ranger la propriété", zone, function(group)
		P.AdminSend("group_set", { ids = ids, group = group })

		if onDone then onDone() end
	end)
end

local function renameGroup(group)
	MRP.Prompt("Renommer " .. group, "Toutes les propriétés du groupe le suivent.", function(raw)
		local name = P.CheckGroup(raw)

		if name == "" then return MRP.Notify("Donnez un nom au groupe.", "warning") end

		P.AdminSend("group_rename", { from = group, to = name })
	end, { default = group, confirmLabel = "Renommer" })
end

 
 
 

 
 
 
 
local function form(title, values, onSubmit, opts)
	opts = opts or {}

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(title)
	frame:SetSubtitle(opts.subtitle or ("Quartier : " .. (opts.zone or P.NoZone)))
	frame:SetResponsiveSize(0.3, 0.72, 480, 680, 620, 820)
	frame:Open()

	local col = vgui.Create("MRPColumn", frame.Body)
	col:Dock(TOP)
	col:SetGap(MRP.Space.SM)

	local name = col:Add("MRPTextEntry")
	name:SetPlaceholder("Nom affiché (ex. : 12 rue des Lilas)")
	name:SetIcon("home")
	name:SetValue(values.name or "")

	local cat = col:Add("MRPComboBox")
	cat:SetIcon("layers")

	 
	 
	local choix = P.CategoriesActives()
	local courante = values.category or P.CategorieParDefaut()
	local present = false

	for _, c in ipairs(choix) do present = present or c.key == courante end

	local ancienne = not present and P.Categorie(courante)
	if ancienne then choix[#choix + 1] = ancienne end

	for _, c in ipairs(choix) do
		cat:AddChoice(("%s (conseillé : %s)"):format(c.label, MRP.Money(c.price)), c.key, c.key == courante)
	end

	local grp = col:Add("MRPComboBox")
	grp:SetIcon("pin")

	local group = values.group or ""

	local function fillGroups()
		grp:Clear()
		grp:AddChoice("Aucun groupe", "", group == "")

		local groups = allGroups()

		 
		if group ~= "" and not groups[group] then groups[group] = { zones = {}, n = 0 } end

		for _, g in ipairs(table.GetKeys(groups)) do
			grp:AddChoice("Groupe : " .. g, g, g == group)
		end

		grp:AddChoice("Nouveau groupe…", false, false)
	end

	fillGroups()

	local price = col:Add("MRPTextEntry")
	price:SetPlaceholder("Prix")
	price:SetNumeric(true)
	price:SetIcon("money")
	price:SetSuffix("$")

	 
	 
	 
	 
	local num = col:Add("MRPTextEntry")
	num:SetNumeric(true)
	num:SetIcon("pin")
	num:SetPlaceholder(values.addrAuto and ("Numéro dans la rue (calculé : %d)"):format(values.addrAuto)
		or "Numéro dans la rue (1 à 99, vide : celui du groupe ou le calcul)")

	local numVal = tonumber(values.addrNum) or 0
	if numVal <= 0 and values.addrAuto then numVal = values.addrAuto end
	if numVal > 0 then num:SetValue(tostring(numVal)) end

	local rue = col:Add("MRPComboBox")
	rue:SetIcon("pin")

	local rueVal = values.addrStreet or ""
	rue:AddChoice(values.streetAuto and ("Rue la plus proche (%s)"):format(values.streetAuto) or "Rue la plus proche", "", rueVal == "")

	local noms, vus = {}, {}
	for _, s in ipairs(MRP_GPS and MRP_GPS.Shapes and MRP_GPS.Shapes() or {}) do
		if s.kind == "street" and isstring(s.name) and not vus[s.name] then
			vus[s.name] = true
			noms[#noms + 1] = s.name
		end
	end
	table.sort(noms)
	for _, n in ipairs(noms) do rue:AddChoice("Rue : " .. n, n, n == rueVal) end

	local app = col:Add("MRPTextEntry")
	app:SetNumeric(true)
	app:SetIcon("home")
	app:SetPlaceholder("Appartement (facultatif, 1 à 99)")
	if (tonumber(values.addrApt) or 0) > 0 then app:SetValue(tostring(values.addrApt)) end

	 
	 
	local autoPrice, autoName

	local function key()
		local _, k = cat:GetSelected()

		return k or "maison"
	end

	local function suggestName()
		if not opts.autoName then return end
		if autoName and name:GetValue() ~= autoName then return end

		autoName = P.SuggestName(key(), namesAt(opts.zone, group))
		name:SetValue(autoName)
	end

	if values.price then
		price:SetValue(tostring(values.price))
	else
		local c = P.Categorie(key())

		if c then
			autoPrice = tostring(c.price)
			price:SetValue(autoPrice)
		end
	end

	if opts.autoName and (values.name or "") == "" then suggestName() end

	cat.OnSelect = function(_, _, k)
		local c = P.Categorie(k)

		if c and (price:GetValue() == "" or price:GetValue() == autoPrice) then
			autoPrice = tostring(c.price)
			price:SetValue(autoPrice)
		end

		suggestName()
	end

	grp.OnSelect = function(_, _, g)
		if g ~= false then
			group = g
			return suggestName()
		end

		MRP.Prompt("Nouveau groupe", "Un immeuble, une rue, un lotissement : il se range dans son quartier.",
			function(raw)
				local clean = P.CheckGroup(raw)

				if clean == "" then return MRP.Notify("Donnez un nom au groupe.", "warning") end
				if not IsValid(frame) then return end

				group = clean
				fillGroups()
				suggestName()
			end, {
				placeholder = "Ex. : Immeuble Mairie",
				confirmLabel = "Créer",
				onCancel = function() if IsValid(frame) then fillGroups() end end,
			})
	end

	local row = vgui.Create("MRPRow", frame.Body)
	row:Dock(BOTTOM)
	row:SetGap(MRP.Space.XS)
	row:SetAlign("right")

	local cancel = row:Add("MRPButton")
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel()
	cancel.DoClick = function() frame:Close() end

	local ok = row:Add("MRPButton")
	ok:SetLabel(opts.confirmLabel or "Enregistrer")
	ok:SetIcon("check")
	ok:SizeToLabel()
	ok.DoClick = function()
		local clean, why = P.CheckName(name:GetValue())

		if not clean then return MRP.Notify(why, "warning") end

		local amount
		amount, why = P.CheckPrice(price:GetValue())

		if not amount then return MRP.Notify(why, "warning") end

		local n = math.floor(tonumber(num:GetValue()) or 0)
		local ap = math.floor(tonumber(app:GetValue()) or 0)
		if n < 0 or n > 99 then return MRP.Notify("Le numéro va de 1 à 99.", "warning") end
		if ap < 0 or ap > 99 then return MRP.Notify("L'appartement va de 1 à 99.", "warning") end
		local _, r = rue:GetSelected()

		onSubmit({ name = clean, price = amount, category = key(), group = group,
			addrNum = n, addrApt = ap, addrStreet = isstring(r) and r or "" })
		frame:Close()
	end

	return frame
end

 
 
 

 
 
 
local LAST = "mrp_property.last."

local function lastSettings()
	local R = MRP.Recall

	return {
		category = R.Get(LAST .. "cat"),
		price = tonumber(R.Get(LAST .. "price") or ""),
		group = R.Get(LAST .. "group") or "",
	}
end

local function rememberSettings(v)
	local R = MRP.Recall

	R.Set(LAST .. "cat", v.category)
	R.Set(LAST .. "price", tostring(v.price))
	R.Set(LAST .. "group", v.group ~= "" and v.group or nil)
end

local function openCreate()
	local draft = P.ToolDraft
	local zone = zoneAt(draft.pos)
	local last = lastSettings()

	 
	local g = allGroups()[last.group]
	local group = (g and g.zones[zone]) and last.group or ""

	local values = {
		category = (P.Categorie(last.category) or {}).actif and last.category or P.CategorieParDefaut(),
		price = last.price,
		group = group,
	}

	form("Nouvelle propriété", values, function(v)
		rememberSettings(v)
		P.AdminSend("create", v)
	end, {
		zone = zone,
		autoName = true,
		confirmLabel = "Créer",
		subtitle = ("%d porte%s, quartier : %s"):format(#draft.doors, #draft.doors > 1 and "s" or "", zone),
	})
end

 
 
 
 
function P.OpenCreate()
	local draft = P.ToolDraft

	if #(draft.doors or {}) == 0 or not draft.pos then
		return MRP.Notify("Sélectionnez des portes et posez le panneau avec l'outil.", "warning")
	end

	if draft.editing and draft.editing > 0 then
		return MRP.Notify("L'outil modifie une propriété existante : enregistrez-la depuis la liste.", "warning")
	end

	P.pendingCreate = true
	P.AdminSend("catalog")
end

 
 
 

local function menuFor(item)
	local draft = P.ToolDraft
	local editing = draft.editing == item.id

	MRP.Menu({
		{ label = "Nom, catégorie, groupe, prix, adresse", icon = "edit", onClick = function()
			form("Modifier " .. item.name, item, function(v)
				v.id = item.id
				P.AdminSend("update", v)
			end, { zone = item.zone })
		end },
		{ label = "Ranger dans un groupe", icon = "layers", onClick = function()
			moveToGroup({ item.id }, item.zone)
		end },
		{ label = "Reprendre dans l'outil", icon = "tool", onClick = function()
			P.AdminSend("edit", { id = item.id })
		end },
		{ label = "Enregistrer portes et panneau", icon = "check", enabled = editing, onClick = function()
			P.AdminSend("geometry", { id = item.id })
		end },
		{ label = "Déplacer le panneau", icon = "arrowright", onClick = function() P.MoveBoard(item.id) end },
		{ label = "S'y rendre", icon = "arrowright", onClick = function()
			P.AdminSend("goto", { id = item.id })
		end },
		{ separator = true },
		{ label = "Libérer (remboursement de fin de session)", icon = "unlock", enabled = item.owner ~= nil,
			onClick = function()
				MRP.Confirm("Libérer " .. item.name,
					("%s perd la propriété et reçoit le remboursement de fin de session."):format(item.owner or "?"),
					function() P.AdminSend("release", { id = item.id }) end,
					{ confirmLabel = "Libérer", variant = "danger" })
			end },
		{ label = "Supprimer", icon = "trash", variant = "danger", onClick = function()
			MRP.Confirm("Supprimer " .. item.name,
				"Le panneau disparaît et les portes redeviennent libres. Un occupant est remboursé.",
				function() P.AdminSend("delete", { id = item.id }) end,
				{ confirmLabel = "Supprimer", variant = "danger" })
		end },
	})
end

 
 
 
 
function P.MoveBoard(id)
	local Pose = MRP.Pose

	if not (Pose and Pose.Open and Pose.StartMove and Pose.C) then
		return MRP.Notify("L'éditeur de pose n'est pas disponible.", "warning")
	end

	local kindId, ref = "property.board", tostring(id)
	local board

	for _, ent in ipairs(ents.FindByClass("mrp_property_board")) do
		if ent:GetPropertyId() == id then board = ent break end
	end

	Pose.Open("mrp_property")

	local tries = 0

	timer.Create("MRP_Property.MoveBoard", 0.1, 30, function()
		tries = tries + 1

		if Pose.C.byId[kindId] then
			timer.Remove("MRP_Property.MoveBoard")
			Pose.StartMove(kindId, ref, board, nil, false)
		elseif tries >= 30 then
			MRP.Notify("L'éditeur de pose n'a pas répondu.", "warning")
		end
	end)
end

local function groupMenu(frame, group, items, zone)
	MRP.Menu({
		{ label = "Renommer le groupe", icon = "edit", onClick = function() renameGroup(group) end },
		{ label = "Sélectionner ses propriétés", icon = "check", onClick = function()
			frame.picking = true

			for _, item in ipairs(items) do frame.picked[item.id] = true end

			P.RefreshEditor()
		end },
		{ label = "Sortir toutes ses propriétés", icon = "close", onClick = function()
			local ids = {}

			for _, item in ipairs(items) do ids[#ids + 1] = item.id end

			P.AdminSend("group_set", { ids = ids, group = "" })
		end },
	})
end

local function propertyRow(frame, col, item)
	local status = item.owner or "à vendre"
	local picked = frame.picking and frame.picked[item.id]
	local row = col:Add("MRPListItem")

	row:SetIcon(picked and "check" or (item.doors < item.declared and "warning" or "home"))
	row:SetLabel(("%s  (%s, %s)"):format(item.name, P.CategoryLabel(item.category), MRP.Money(item.price)))

	if frame.picking then
		row:SetMeta(picked and "sélectionnée" or "")
		row:SetMetaColor(picked and MRP.Color.Info or nil)
	else
		row:SetMeta(("%d porte%s, %s"):format(item.doors, item.doors > 1 and "s" or "", status))
		row:SetMetaColor(item.owner and MRP.Color.Success or MRP.Color.TextMuted)
	end

	row.DoClick = function()
		if not frame.picking then return menuFor(item) end

		frame.picked[item.id] = not frame.picked[item.id] or nil
		P.RefreshEditor()
	end

	if item.doors < item.declared then
		row:MRPTooltip(("%d porte(s) déclarée(s) introuvable(s) sur la carte."):format(item.declared - item.doors))
	end
end

local function matches(item, filter)
	if filter == "" then return true end

	return string.find(MRP.Fold(item.name), filter, 1, true)
		or string.find(MRP.Fold(item.group or ""), filter, 1, true)
		or string.find(MRP.Fold(item.zone or ""), filter, 1, true)
end

 
local function fillChips(frame, zones, counts)
	local bar = frame.chips

	bar:Clear()

	local function chip(label, value)
		local b = bar:Add("MRPButton")
		b:SetButtonSize("sm")
		b:SetVariant(frame.zone == value and "secondary" or "ghost")
		b:SetLabel(label)
		b:SizeToLabel(MRP.Space.SM)
		b.DoClick = function()
			frame.zone = value
			P.RefreshEditor()
		end
	end

	chip(("Tous (%d)"):format(counts.all), nil)

	for _, zone in ipairs(zones) do chip(("%s (%d)"):format(zone, counts[zone]), zone) end
end

local function fill(frame, data)
	local col = frame.list

	col:Clear()

	local filter = MRP.Fold(frame.search:GetValue() or "")

	 
	local byZone, counts = {}, { all = 0 }

	for _, item in ipairs(data.list or {}) do
		local zone = item.zone or P.NoZone

		counts.all = counts.all + 1
		counts[zone] = (counts[zone] or 0) + 1
		byZone[zone] = byZone[zone] or { groups = {}, loose = {}, free = 0, total = 0 }
	end

	local zones = sortZones(byZone)

	 
	if frame.zone and not byZone[frame.zone] then frame.zone = nil end

	fillChips(frame, zones, counts)

	local shown = 0

	for _, item in ipairs(data.list or {}) do
		local zone = item.zone or P.NoZone
		local z = byZone[zone]

		z.total = z.total + 1

		if not item.owner then z.free = z.free + 1 end

		if (frame.zone and frame.zone ~= zone) or not matches(item, filter) then continue end

		shown = shown + 1

		if (item.group or "") ~= "" then
			z.groups[item.group] = z.groups[item.group] or {}
			table.insert(z.groups[item.group], item)
		else
			table.insert(z.loose, item)
		end
	end

	for _, zone in ipairs(zones) do
		local z = byZone[zone]
		local groupNames = table.GetKeys(z.groups)

		if #groupNames == 0 and #z.loose == 0 then continue end

		table.sort(groupNames, function(a, b) return MRP.Fold(a) < MRP.Fold(b) end)

		local box = col:Add("MRPCategory")
		box:SetTitle(zone)
		box:SetIcon("pin")
		box:SetCount(("%d à vendre sur %d"):format(z.free, z.total))
		box:SetExpanded(not frame.collapsed[zone], true)
		box.OnToggled = function(_, open) frame.collapsed[zone] = not open or nil end

		local stack = box:Add("MRPColumn")
		stack:SetGap(MRP.Space.XXS)

		for _, g in ipairs(groupNames) do
			local items = z.groups[g]

			table.sort(items, byName)

			local head = stack:Add("MRPListItem")
			head:SetIcon("layers")
			head:SetRole("SmallStrong")
			head:SetLabel(MRP.Upper(g))
			head:SetMeta(("%d propriété%s"):format(#items, #items > 1 and "s" or ""))
			head.DoClick = function() groupMenu(frame, g, items, zone) end

			for _, item in ipairs(items) do propertyRow(frame, stack, item) end
		end

		table.sort(z.loose, byName)

		for _, item in ipairs(z.loose) do propertyRow(frame, stack, item) end
	end

	if shown == 0 then
		local empty = col:Add("MRPEmptyState")
		empty:SetIcon("home")
		empty:SetTitle((filter ~= "" or frame.zone) and "Aucun résultat" or "Aucune propriété sur cette carte")
		empty:SetDescription("Prenez l'outil : clic gauche sur les portes (le panneau se propose à côté " ..
			"de la première), puis " .. MRP.Keys.Bind("+reload") .. " pour créer.")
	end

	 
	local n = table.Count(frame.picked)

	frame.pickBar:SetVisible(frame.picking)
	frame.pickLabel:SetText(n > 0 and ("%d propriété%s sélectionnée%s"):format(n, n > 1 and "s" or "", n > 1 and "s" or "")
		or "Cliquez les propriétés à ranger ensemble.")
	 
	frame.pickLabel:SizeToContentsX()
	frame.pickLabel:SizeToContentsY()
	frame.pickBar:InvalidateLayout()
	frame.pickGo:SetEnabled(n > 0)
	frame.pickToggle:SetLabel(frame.picking and "Terminer" or "Ranger en lot")
	frame.pickToggle:SizeToLabel()
	frame.pickToggle:InvalidateParent()

	if frame.picking then return end

	local title = col:Add("MRPSectionTitle")
	title:SetText("Journal récent")

	if #(data.log or {}) == 0 then
		local slot = col:Add("MRPPlaceholder")
		slot:SetIcon("clock")
		slot:SetTitle("Journal vide")
		slot:SetText("Achats, ventes et saisies s'afficheront ici")
	end

	for _, e in ipairs(data.log or {}) do
		local row = col:Add("MRPListItem")
		row:SetIcon("clock")
		row:SetLabel(("%s : %s%s"):format(e.prop, KIND[e.kind] or e.kind, e.who ~= "" and (", " .. e.who) or ""))
		row:SetMeta((e.amount ~= 0 and (MRP.Money(e.amount) .. ", ") or "") .. os.date("%d/%m %H:%M", e.at))
		row:SetCursor("arrow")
	end
end

function P.RefreshEditor()
	if IsValid(P.Editor) and P.CatalogData then fill(P.Editor, P.CatalogData) end
end

 
local function chipFlow(parent)
	local flow = vgui.Create("Panel", parent)
	flow.Paint = function() end

	function flow:PerformLayout(w)
		local gap = MRP.S(MRP.Space.XS)
		local x, y, line = 0, 0, 0

		for _, child in ipairs(self:GetChildren()) do
			local cw, ch = child:GetSize()

			if x > 0 and x + cw > w then
				x, y = 0, y + line + gap
				line = 0
			end

			child:SetPos(x, y)
			x = x + cw + gap
			line = math.max(line, ch)
		end

		local tall = y + line

		if self:GetTall() ~= tall then self:SetTall(tall) end
	end

	return flow
end

function P.OpenEditor()
	if IsValid(P.Editor) then
		P.Editor:MoveToFront()
		P.AdminSend("catalog")
		return
	end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Immobilier")
	frame:SetSubtitle(game.GetMap())
	frame:SetResponsiveSize(0.5, 0.72, 720, 560, 1100, 900)
	frame:Open()

	frame.collapsed = {}
	frame.picked = {}
	frame.picking = false

	P.Editor = frame

	 
	 
	local top = chipFlow(frame.Body)
	top:Dock(TOP)

	local tool = top:Add("MRPButton")
	tool:SetLabel("Prendre l'outil")
	tool:SetIcon("tool")
	tool:SetVariant("outline")
	tool:SizeToLabel()
	tool.DoClick = function() P.AdminSend("tool") end

	local create = top:Add("MRPButton")
	create:SetLabel("Créer depuis la sélection")
	create:SetIcon("plus")
	create:SizeToLabel()
	create.DoClick = function() P.OpenCreate() end

	local clear = top:Add("MRPButton")
	clear:SetLabel("Vider la sélection")
	clear:SetIcon("close")
	clear:SetVariant("ghost")
	clear:SizeToLabel()
	clear.DoClick = function() P.AdminSend("draft_clear") end

	local pick = top:Add("MRPButton")
	pick:SetLabel("Ranger en lot")
	pick:SetIcon("layers")
	pick:SetVariant("ghost")
	pick:SizeToLabel()
	pick.DoClick = function()
		frame.picking = not frame.picking
		frame.picked = {}
		P.RefreshEditor()
	end
	frame.pickToggle = pick

	local search = vgui.Create("MRPSearch", frame.Body)
	search:Dock(TOP)
	search:DockMargin(0, MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.XS))
	search.OnSearch = function() P.RefreshEditor() end
	frame.search = search

	local chips = chipFlow(frame.Body)
	chips:Dock(TOP)
	chips:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	frame.chips = chips

	 
	local bar = vgui.Create("MRPRow", frame.Body)
	bar:Dock(BOTTOM)
	bar:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	bar:SetGap(MRP.Space.XS)
	bar:SetAlign("right")
	bar:SetVisible(false)
	frame.pickBar = bar

	local label = bar:Add("MRPLabel")
	label:SetRole("Small")
	label:SetColor(MRP.Color.TextMuted)
	frame.pickLabel = label

	local none = bar:Add("MRPButton")
	none:SetVariant("ghost")
	none:SetLabel("Tout désélectionner")
	none:SizeToLabel()
	none.DoClick = function()
		frame.picked = {}
		P.RefreshEditor()
	end

	local go = bar:Add("MRPButton")
	go:SetVariant("secondary")
	go:SetLabel("Ranger dans un groupe")
	go:SetIcon("layers")
	go:SizeToLabel()
	go.DoClick = function()
		local ids, zone = {}, nil

		for _, item in ipairs(catalogList()) do
			if frame.picked[item.id] then
				ids[#ids + 1] = item.id
				zone = zone or item.zone
			end
		end

		 
		moveToGroup(ids, zone, function()
			if not IsValid(frame) then return end

			frame.picking = false
			frame.picked = {}
		end)
	end
	frame.pickGo = go

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)

	local col = vgui.Create("MRPColumn", scroll)
	col:Dock(TOP)
	col:SetGap(MRP.Space.XS)
	frame.list = col

	P.AdminSend("catalog")
end

 
 
 
function P.OnCatalog(data)
	if IsValid(P.Editor) then
		local frame = P.Editor

		for id in pairs(frame.picked or {}) do
			local still = false

			for _, item in ipairs(data.list or {}) do
				if item.id == id then still = true break end
			end

			if not still then frame.picked[id] = nil end
		end

		fill(frame, data)
	end

	if P.pendingCreate then
		P.pendingCreate = nil
		openCreate()
	end
end

concommand.Add("mrp_property_editor", function() P.OpenEditor() end)

