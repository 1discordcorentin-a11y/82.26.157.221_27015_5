-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/cl_editor.lua


















local C = MRP_Cooking

local STATIONS = { { "board", "Plan de travail" }, { "stove", "Fourneau" }, { "oven", "Four" }, { "pass", "Passe" } }

 
 
 

local function label(parent, text, role)
	local l = vgui.Create("MRPLabel", parent)
	l:Dock(TOP)
	l:SetRole(role or "SmallStrong")
	l:SetText(text)
	l:DockMargin(0, MRP.S(8), 0, MRP.S(3))
	return l
end

local function entry(parent, title, value, placeholder, numeric)
	label(parent, title)

	local e = vgui.Create("MRPTextEntry", parent)
	e:Dock(TOP)
	e:SetPlaceholder(placeholder or "")
	if numeric then e:SetNumeric(true) end
	e:SetValue(value ~= nil and tostring(value) or "")

	return e
end

 
local function pair(parent)
	local row = vgui.Create("Panel", parent)
	row:Dock(TOP)
	row:SetTall(MRP.S(88))

	local a = vgui.Create("Panel", row)
	a:Dock(LEFT)
	local b = vgui.Create("Panel", row)
	b:Dock(FILL)
	b:DockMargin(MRP.S(12), 0, 0, 0)

	row.PerformLayout = function(_, w) a:SetWide((w - MRP.S(12)) / 2) end

	return a, b
end

local function smallEntry(parent, title, value, numeric)
	local l = vgui.Create("MRPLabel", parent)
	l:Dock(TOP)
	l:SetRole("SmallStrong")
	l:SetText(title)
	l:DockMargin(0, MRP.S(8), 0, MRP.S(3))

	local e = vgui.Create("MRPTextEntry", parent)
	e:Dock(TOP)
	if numeric then e:SetNumeric(true) end
	e:SetValue(value ~= nil and tostring(value) or "")

	return e
end

 
 
 

local function needsToText(needs)
	local parts = {}
	for id, n in SortedPairs(needs or {}) do parts[#parts + 1] = id .. "=" .. n end
	return table.concat(parts, ", ")
end

local function textToNeeds(text)
	local out = {}
	for id, n in string.gmatch(text or "", "([%w_]+)%s*=%s*(%d+)") do out[string.lower(id)] = tonumber(n) end
	return out
end

local function marksToText(marks)
	local parts = {}
	for _, m in ipairs(marks or {}) do parts[#parts + 1] = ("%g"):format(m) end
	return table.concat(parts, " ")
end

local function textToMarks(text)
	local out = {}
	for m in string.gmatch((text or ""):gsub(",", "."), "[%d%.]+") do out[#out + 1] = tonumber(m) end
	return out
end

local function textToLayers(text)
	local out = {}
	for part in string.gmatch(text or "", "[^,]+") do
		part = string.Trim(part)
		if part ~= "" then out[#out + 1] = part end
	end
	return out
end

 
 
 

local function send(kind, item)
	net.Start(C.Net.Save)
		net.WriteUInt(kind == "prep" and 1 or 2, 2)
		MRP.Net.WriteTable(item)
	net.SendToServer()
end

local function sendDelete(kind, id)
	net.Start(C.Net.Delete)
		net.WriteUInt(kind == "prep" and 1 or 2, 2)
		MRP.Net.WriteString(id, 32)
	net.SendToServer()
end

 
 
 

local function footer(parent, onSave, onDelete, canDelete)
	local bar = vgui.Create("Panel", parent)
	bar:Dock(BOTTOM)
	bar:SetTall(MRP.S(62))
	bar:DockPadding(0, MRP.S(10), 0, 0)

	local err = vgui.Create("MRPLabel", parent)
	err:Dock(BOTTOM)
	err:SetRole("Small")
	err:SetWrap(true)
	err:SetAutoHeight(true)
	err:SetText("")
	err:SetColor(MRP.Color.Danger)

	local save = vgui.Create("MRPButton", bar)
	save:Dock(RIGHT)
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function() onSave(err) end

	if canDelete then
		local del = vgui.Create("MRPButton", bar)
		del:Dock(LEFT)
		del:SetVariant("danger")
		del:SetLabel("Supprimer")
		del:SetIcon("trash")
		del:SizeToLabel()
		del.DoClick = function()
			if MRP.Confirm then
				MRP.Confirm("Supprimer cet article ?", "Les tickets en cours gardent leur copie.", onDelete)
			else
				onDelete()
			end
		end
	end

	return err
end

local function prepForm(body, prep)
	prep = prep or { id = "", name = "", verb = "Préparer", units = 2, yield = 4, cuts = 4, speed = 1, sort = 100 }

	local scroll = vgui.Create("MRPScrollPanel", body)
	scroll:Dock(FILL)

	local f = {}
	local canvas = scroll:GetCanvas()

	f.id = entry(canvas, "Identifiant", prep.id, "ex. oignons (a-z, 0-9, _)")
	f.name = entry(canvas, "Nom du bac", prep.name, "ex. Oignons émincés")
	f.verb = entry(canvas, "Geste (bouton)", prep.verb, "ex. Émincer")

	local a, b = pair(canvas)
	f.units = smallEntry(a, "Produits consommés", prep.units, true)
	f.yield = smallEntry(b, "Portions obtenues", prep.yield, true)

	a, b = pair(canvas)
	f.cuts = smallEntry(a, "Coups de couteau", prep.cuts, true)
	f.speed = smallEntry(b, "Secondes par passage", prep.speed)

	f.sort = entry(canvas, "Rang d'affichage", prep.sort, "", true)

	local err
	err = footer(body, function()
		local raw = {
			id = f.id:GetValue(), name = f.name:GetValue(), verb = f.verb:GetValue(),
			units = tonumber(f.units:GetValue()), yield = tonumber(f.yield:GetValue()),
			cuts = tonumber(f.cuts:GetValue()), speed = tonumber((f.speed:GetValue():gsub(",", "."))),
			sort = tonumber(f.sort:GetValue()),
		}

		local clean, why = C.CleanPrep(raw)
		if not clean then return err:SetText("Refusé : " .. why) end

		err:SetText("")
		send("prep", clean)
	end, function() sendDelete("prep", prep.id) end, prep.id ~= "")
end

local function stepBlock(parent, step, index, onRemove)
	local box = vgui.Create("MRPPanel", parent)
	box:Dock(TOP)
	box:DockMargin(0, 0, 0, MRP.S(8))
	box:SetPadding(12)

	local head = vgui.Create("Panel", box)
	head:Dock(TOP)
	head:SetTall(MRP.S(40))
	head:SetZPos(-1)

	local title = vgui.Create("MRPLabel", head)
	title:Dock(FILL)
	title:SetRole("BodyStrong")
	title:SetText("Étape " .. index)

	local remove = vgui.Create("MRPButton", head)
	remove:Dock(RIGHT)
	remove:SetButtonSize("sm")
	remove:SetVariant("ghost")
	remove:SetLabel("Retirer")
	remove:SizeToLabel()
	remove.DoClick = onRemove

	local s = {}

	local l = vgui.Create("MRPLabel", box)
	l:Dock(TOP)
	l:SetRole("SmallStrong")
	l:SetText("Poste")
	l:DockMargin(0, MRP.S(6), 0, MRP.S(3))

	s.station = vgui.Create("MRPComboBox", box)
	s.station:Dock(TOP)
	for _, st in ipairs(STATIONS) do s.station:AddChoice(st[2], st[1], st[1] == step.station) end

	s.label = smallEntry(box, "Libellé", step.label)
	s.needs = smallEntry(box, "Bacs consommés (bac=nombre, …)", needsToText(step.needs))

	 
	 
	local function group()
		local g = vgui.Create("Panel", box)
		g:Dock(TOP)
		g.PerformLayout = function(self)
			local h = 0
			for _, child in ipairs(self:GetChildren()) do
				local _, top, _, bottom = child:GetDockMargin()
				h = h + child:GetTall() + top + bottom
			end
			if self:GetTall() ~= h then
				self:SetTall(h)
				box:InvalidateLayout()
			end
		end
		return g
	end

	local cookGroup = group()
	local a, b = pair(cookGroup)
	s.dur = smallEntry(a, "Durée de cuisson (s)", step.dur or 20)
	s.mark = smallEntry(b, "Geste aux repères", step.mark or "Retourner")
	s.marks = smallEntry(cookGroup, "Repères (part de la cuisson, ex. 0.35 0.7 ; vide : aucun geste)", marksToText(step.marks))

	local stackGroup = group()
	s.layers = smallEntry(stackGroup, "Couches, de la première à la dernière (Pain, Sauce, Steak, …)",
		table.concat(step.layers or {}, ", "))

	local function sync()
		local _, station = s.station:GetSelected()
		local cook = station == "stove" or station == "oven"

		cookGroup:SetVisible(cook)
		stackGroup:SetVisible(not cook)
		box:InvalidateLayout()
		if IsValid(parent) then parent:InvalidateLayout() end
	end

	s.station.OnSelect = function() sync() end
	sync()

	 
	box.PerformLayout = function(self)
		local h = 0
		for _, child in ipairs(self:GetChildren()) do
			if child:IsVisible() then
				local _, top, _, bottom = child:GetDockMargin()
				h = h + child:GetTall() + top + bottom
			end
		end
		local _, pt, _, pb = self:GetDockPadding()
		if self:GetTall() ~= h + pt + pb then
			self:SetTall(h + pt + pb)
			if IsValid(self:GetParent()) then self:GetParent():InvalidateLayout() end
		end
	end

	s.read = function()
		local _, station = s.station:GetSelected()
		return {
			station = station, label = s.label:GetValue(), needs = textToNeeds(s.needs:GetValue()),
			dur = tonumber((s.dur:GetValue():gsub(",", "."))), marks = textToMarks(s.marks:GetValue()),
			mark = s.mark:GetValue(), layers = textToLayers(s.layers:GetValue()),
		}
	end

	return s
end

local function dishForm(body, dish)
	dish = dish and table.Copy(dish) or {
		id = "", name = "", model = "", energy = 50,
		price = 100, priceMin = 30, priceMax = 300, sort = 100,
		steps = { { station = "pass", layers = { "Assiette", "Plat" } } },
	}

	local scroll = vgui.Create("MRPScrollPanel", body)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(6)

	local canvas = scroll:GetCanvas()
	local f = {}

	f.id = entry(canvas, "Identifiant", dish.id, "ex. hotdog (a-z, 0-9, _)")
	f.name = entry(canvas, "Nom du plat", dish.name, "ex. Hot-dog")
	f.model = entry(canvas, "Modèle", dish.model, "models/…/….mdl")

	local a, b = pair(canvas)
	f.energy = smallEntry(a, "Faim rendue à 3 étoiles (%)", dish.energy, true)

	a, b = pair(canvas)
	f.priceMin = smallEntry(a, "Prix minimum ($)", dish.priceMin, true)
	f.priceMax = smallEntry(b, "Prix maximum ($)", dish.priceMax, true)

	a, b = pair(canvas)
	f.price = smallEntry(a, "Prix conseillé ($)", dish.price, true)
	f.sort = smallEntry(b, "Rang d'affichage", dish.sort, true)

	label(canvas, "Étapes, dans l'ordre", "BodyStrong")

	local rules = vgui.Create("MRPLabel", canvas)
	rules:Dock(TOP)
	rules:SetRole("Small")
	rules:SetWrap(true)
	rules:SetAutoHeight(true)
	rules:SetText("Des cuissons qui se suivent tournent en même temps ; un dressage attend tout ce qui le précède.")

	local stepsHost = vgui.Create("Panel", canvas)
	stepsHost:Dock(TOP)

	local blocks = {}
	local steps = dish.steps

	local rebuild

	rebuild = function()
		 
		for i, blk in ipairs(blocks) do steps[i] = blk.read() end

		stepsHost:Clear()
		blocks = {}

		for i, step in ipairs(steps) do
			local blk = stepBlock(stepsHost, step, i, function()
				for j, other in ipairs(blocks) do steps[j] = other.read() end
				table.remove(steps, i)
				blocks = {}
				stepsHost:Clear()
				rebuild()
			end)

			blocks[i] = blk
		end

		stepsHost.PerformLayout = function(self)
			local h = 0
			for _, child in ipairs(self:GetChildren()) do h = h + child:GetTall() + MRP.S(8) end
			if self:GetTall() ~= h then self:SetTall(h) end
		end

		stepsHost:InvalidateLayout()
	end

	rebuild()

	local add = vgui.Create("MRPButton", canvas)
	add:Dock(TOP)
	add:DockMargin(0, MRP.S(6), 0, MRP.S(12))
	add:SetVariant("secondary")
	add:SetButtonSize("sm")
	add:SetLabel("Ajouter une étape")
	add:SetIcon("plus")
	add.DoClick = function()
		for i, blk in ipairs(blocks) do steps[i] = blk.read() end
		if #steps >= C.Limits.steps then return end
		steps[#steps + 1] = { station = "stove", dur = 20, marks = { 0.5 }, mark = "Retourner" }
		blocks = {}
		stepsHost:Clear()
		rebuild()
	end

	local err
	err = footer(body, function()
		local raw = {
			id = f.id:GetValue(), name = f.name:GetValue(), model = f.model:GetValue(),
			energy = tonumber(f.energy:GetValue()),
			price = tonumber(f.price:GetValue()), priceMin = tonumber(f.priceMin:GetValue()),
			priceMax = tonumber(f.priceMax:GetValue()), sort = tonumber(f.sort:GetValue()),
			steps = {},
		}

		for i, blk in ipairs(blocks) do raw.steps[i] = blk.read() end

		local clean, why = C.CleanDish(raw)
		if not clean then return err:SetText("Refusé : " .. why) end

		for i, s in ipairs(clean.steps) do
			for prep in pairs(s.needs) do
				if not C.Prep(prep) then return err:SetText(("Refusé : étape %d, bac inconnu « %s »."):format(i, prep)) end
			end
		end

		err:SetText("")
		send("dish", clean)
	end, function() sendDelete("dish", dish.id) end, dish.id ~= "")
end

 
 
 

function C.OpenEditor()
	 
	 
	do
		return MRP.Notify and MRP.Notify("L'éditeur de recettes est en refonte pour les plats dressés.", "info")
	end
	if not MRP.HasAccess(LocalPlayer(), C.Privilege) then
		return MRP.Notify and MRP.Notify("Réservé aux gestionnaires de la cuisine.", "warning")
	end

	if IsValid(C.EditorFrame) then C.EditorFrame:Close() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Recettes de cuisine")
	f:SetSubtitle("Plats, étapes et bacs de préparation")
	f:SetResponsiveSize(0.62, 0.82, 900, 620, 1400, 1000)
	f:Open()

	C.EditorFrame = f

	local tabs = vgui.Create("MRPTabs", f.Body)
	tabs:Dock(TOP)
	tabs:AddTab("dish", "Plats", "food")
	tabs:AddTab("prep", "Bacs", "layers")

	local main = vgui.Create("Panel", f.Body)
	main:Dock(FILL)
	main:DockMargin(0, MRP.S(12), 0, 0)

	local left = vgui.Create("Panel", main)
	left:Dock(LEFT)
	left:SetWide(MRP.S(280))

	local form = vgui.Create("Panel", main)
	form:Dock(FILL)
	form:DockMargin(MRP.S(16), 0, 0, 0)

	local kind, selected = "dish", nil

	local function show()
		left:Clear()
		form:Clear()

		local list = kind == "dish" and C.Dishes() or C.Preps()

		local new = vgui.Create("MRPButton", left)
		new:Dock(TOP)
		new:SetButtonSize("sm")
		new:SetLabel(kind == "dish" and "Nouveau plat" or "Nouveau bac")
		new:SetIcon("plus")
		new.DoClick = function() selected = "" show() end

		local scroll = vgui.Create("MRPScrollPanel", left)
		scroll:Dock(FILL)
		scroll:DockMargin(0, MRP.S(10), 0, 0)
		scroll:SetItemSpacing(4)

		for _, item in ipairs(list) do
			local row = scroll:Add("MRPListItem")
			row:SetLabel(item.name)
			row:SetMeta(kind == "dish" and (#item.steps .. " ét.") or (item.yield .. " p."))
			row:SetSelected(selected == item.id)
			row.DoClick = function() selected = item.id show() end
		end

		if selected == nil then return end

		local item
		for _, it in ipairs(list) do if it.id == selected then item = it end end

		if kind == "dish" then dishForm(form, item) else prepForm(form, item) end
	end

	tabs.OnTabChanged = function(_, id)
		kind, selected = id, nil
		show()
	end

	show()

	 
	 
	MRP.Sync.OnChange(C.SyncKey, "mrp_cooking.editor", function()
		if not IsValid(f) then return MRP.Sync.StopListening(C.SyncKey, "mrp_cooking.editor") end

		local id = selected
		for _, it in ipairs(kind == "dish" and C.Dishes() or C.Preps()) do
			if it.id == id then selected = id end
		end

		if selected == "" then selected = nil end
		show()
	end)
end

concommand.Add("mrp_cooking_editor", function() C.OpenEditor() end)

