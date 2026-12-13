-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_config_controls.lua




























MRP.ConfigUI = MRP.ConfigUI or {}

local UI = MRP.ConfigUI
local S = MRP.Settings

 
 
 

 
function UI.Same(a, b)
	if a == b then return true end
	if not istable(a) or not istable(b) then return false end

	return util.TableToJSON(a) == util.TableToJSON(b)
end

 
function UI.Copy(v)
	return istable(v) and table.Copy(v) or v
end

 
 
 
 
function UI.FocusWithin(panel)
	if not IsValid(panel) or not vgui.GetKeyboardFocus then return false end

	local focus = vgui.GetKeyboardFocus()
	local guard = 0

	while IsValid(focus) and guard < 32 do
		if focus == panel then return true end

		focus = focus:GetParent()
		guard = guard + 1
	end

	return false
end

 
 
 
function UI.SettingBinding(addon, def)
	return {
		addon = addon, key = def.key, lock = true,

		 
		get = function() return S.GetRaw(addon, def.key) end,

		push = function(value, onAck)
			MRP.Settings.Push(addon, def.key, value, onAck)
		end,
	}
end

 
 
 
 
 
 
 

local SWATCHES = {
	{ r = 255, g = 255, b = 255 },
	{ r = 135, g = 214, b = 250 },
	{ r =   0, g = 168, b = 245 },
	{ r =  77, g = 157, b = 253 },
	{ r =   0, g = 100, b = 253 },
	{ r = 141, g = 138, b = 253 },
	{ r =  18, g = 184, b = 134 },
	{ r = 255, g = 196, b =  61 },
	{ r = 255, g = 138, b =  41 },
	{ r = 229, g =  37, b =  78 },
	{ r = 255, g = 105, b = 180 },
	{ r = 160, g = 174, b = 198 },
}

local function sameColor(a, b)
	return a and b and a.r == b.r and a.g == b.g and a.b == b.b
end

 
 
 
 
 
local function colorPicker(parent, current, onPick, swatches)
	local row = parent:Add("MRPRow")

	row:Dock(TOP)
	row:SetGap(MRP.Space.XS)
	row:SetTall(MRP.S(34))

	for _, col in ipairs(swatches or SWATCHES) do
		local swatch = row:Add("DButton")

		swatch:SetSize(MRP.S(26), MRP.S(26))
		swatch:SetText("")

		swatch.Paint = function(self, w, h)
			local c = Color(col.r, col.g, col.b)
			local r = MRP.S(MRP.Radius.SM)

			MRP.Draw.RoundedBox(0, 0, w, h, r, c)

			 
			 
			if sameColor(col, current()) then
				MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
			elseif self:IsHovered() then
				MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.BorderStrong)
			end
		end

		swatch.DoClick = function()
			MRP.Play("Select")
			onPick({ r = col.r, g = col.g, b = col.b })
		end
	end

	return row
end

UI.ColorPicker = colorPicker

 
 
 

 
 
 
local function knownGroups()
	local out = MRP.Mod and MRP.Mod.Groups() or {}

	if #out == 0 then
		out = { "user", "vip", "admin", "superadmin" }
	end

	table.sort(out)

	return out
end

UI.KnownGroups = knownGroups

 
 
 
 
local function groupList(parent, def, b)
	




	local PAD    = MRP.Space.SM
	local HEAD_H = 38
	local FIELD_H = 54
	local SWATCH_H = 34
	local ROW_H = PAD * 2 + HEAD_H + MRP.Space.XS * 2 + FIELD_H + SWATCH_H

	local wrap = parent:Add("MRPPanel")

	wrap:Dock(TOP)
	wrap:SetVariant("sunken")
	wrap:SetPadding(PAD)
	wrap:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local rows = {}

	









	local function load(value)
		return S.Types.grouplist.clean(value, def) or {}
	end

	local working = load(b.get())

	local function push()
		b.push(UI.Copy(working))
	end

	local rebuild

	local function addRow(entry, index)
		local row = wrap:Add("MRPPanel")

		row:Dock(TOP)
		row:SetTall(MRP.S(ROW_H))
		row:SetVariant("surface")
		row:SetPadding(PAD)
		row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))

		local head = row:Add("MRPRow")

		head:Dock(TOP)
		head:SetTall(MRP.S(HEAD_H))
		head:SetGap(MRP.Space.SM)
		head:SetAlign("between")

		local name = head:Add("MRPLabel")

		name:SetRole("BodyStrong")
		name:SetText(entry.group)
		name:SizeToContentsX()

		local del = head:Add("MRPButton")

		del:SetVariant("danger")
		del:SetSize(MRP.S(96), MRP.S(HEAD_H))
		del:SetLabel("Retirer")

		del.DoClick = function()
			table.remove(working, index)
			push()
			rebuild()
		end

		local label = row:Add("MRPTextEntry")

		label:Dock(TOP)
		label:SetTall(MRP.S(FIELD_H))
		label:DockMargin(0, MRP.S(MRP.Space.XS), 0, MRP.S(MRP.Space.XS))
		label:SetPlaceholder("Intitulé affiché, ex VIP")
		label:SetValue(entry.label or entry.group)

		 
		local function commit()
			local value = label:GetValue()

			if value ~= entry.label then
				entry.label = value
				push()
			end
		end

		label.OnEnter = commit
		label.OnLoseFocus = function(self)
			commit()

			 
			 
			self:SetText(self:GetValue())
		end

		colorPicker(row, function() return entry.color end, function(col)
			entry.color = col
			push()
			rebuild()
		end)

		rows[#rows + 1] = row

		return MRP.S(ROW_H) + MRP.S(MRP.Space.XS)
	end

	rebuild = function()
		for _, r in ipairs(rows) do if IsValid(r) then r:Remove() end end
		rows = {}

		local total = MRP.S(PAD) * 2

		for i, entry in ipairs(working) do
			total = total + addRow(entry, i)
		end

		 
		local picker = wrap:Add("MRPComboBox")

		picker:Dock(TOP)
		picker:SetTall(MRP.S(FIELD_H))
		picker:SetPlaceholder("Ajouter un rang…")

		local taken = {}
		for _, e in ipairs(working) do taken[e.group] = true end

		local any = false

		for _, name in ipairs(knownGroups()) do
			if not taken[name] then
				picker:AddChoice(name, name)
				any = true
			end
		end

		if not any then
			picker:SetPlaceholder("Tous les rangs sont déjà listés")
		end

		picker.OnSelect = function(_, _, data)
			working[#working + 1] = {
				group = data,
				label = string.upper(data),
				color = { r = 255, g = 196, b = 61 },
			}

			push()
			rebuild()
		end

		rows[#rows + 1] = picker

		total = total + MRP.S(FIELD_H)

		wrap:SetTall(total)

		 
		 
		if IsValid(parent) then parent:InvalidateLayout(true) end
	end

	rebuild()

	return wrap, function(value)
		working = load(value)
		rebuild()
	end
end

 
 
 

 
 
 
 
 
 
 
local function groupPick(parent, def, b)
	local PAD = MRP.Space.SM
	local ROW_H = 34

	local wrap = parent:Add("MRPPanel")

	wrap:Dock(TOP)
	wrap:SetVariant("sunken")
	wrap:SetPadding(PAD)
	wrap:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local chosen = {}

	local function load(value)
		chosen = {}

		for _, name in ipairs(S.Types.groups.clean(value, def) or {}) do
			chosen[name] = true
		end
	end

	load(b.get())

	







	local names, seen = {}, {}

	for _, name in ipairs(knownGroups()) do
		local id = string.lower(name)

		if not seen[id] then
			seen[id] = true
			names[#names + 1] = id
		end
	end

	for name in pairs(chosen) do
		if not seen[name] then
			seen[name] = true
			names[#names + 1] = name
		end
	end

	table.sort(names)

	local function push()
		local out = {}

		for _, name in ipairs(names) do
			if chosen[name] then out[#out + 1] = name end
		end

		b.push(out)
	end

	local boxes = {}

	for _, name in ipairs(names) do
		local box = wrap:Add("MRPCheckBox")

		box:Dock(TOP)
		box:SetTall(MRP.S(ROW_H))
		box:SetLabel(name)
		box:SetChecked(chosen[name] == true, true)

		box.OnChange = function(_, on)
			chosen[name] = on or nil
			push()
		end

		boxes[name] = box
	end

	wrap:SetTall(MRP.S(PAD) * 2 + #names * MRP.S(ROW_H))

	if IsValid(parent) then parent:InvalidateLayout(true) end

	return wrap, function(value)
		load(value)

		for name, box in pairs(boxes) do
			if IsValid(box) then box:SetChecked(chosen[name] == true, true) end
		end
	end
end

 
 
 

 
local function knownJobs()
	local out = {}

	for _, t in SortedPairs(RPExtraTeams or {}) do
		if isstring(t.command) and t.command ~= "" then
			out[#out + 1] = { command = t.command, name = t.name or t.command,
				category = isstring(t.category) and t.category or "Autres", color = t.color }
		end
	end

	return out
end

 
 
 
 
 
 
local function jobPick(parent, def, b)
	local PAD = MRP.Space.SM
	local ROW_H = 34
	local HEAD_H = 26

	local wrap = parent:Add("MRPPanel")

	wrap:Dock(TOP)
	wrap:SetVariant("sunken")
	wrap:SetPadding(PAD)
	wrap:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local chosen, order = {}, {}

	local function load(value)
		chosen, order = {}, {}

		for cmd in string.gmatch(S.Types.jobs.clean(value, def) or "", "[^,]+") do
			cmd = string.Trim(cmd)
			chosen[string.lower(cmd)] = cmd
			order[#order + 1] = string.lower(cmd)
		end
	end

	load(b.get())

	 
	local groups, byCat, known = {}, {}, {}

	for _, job in ipairs(knownJobs()) do
		known[string.lower(job.command)] = true

		if not byCat[job.category] then
			byCat[job.category] = { title = job.category, jobs = {} }
			groups[#groups + 1] = byCat[job.category]
		end

		table.insert(byCat[job.category].jobs, job)
	end

	 
	 
	 
	local groupes = MRP.JobGroupList and MRP.JobGroupList() or {}

	if #groupes > 0 then
		local g = { title = "Groupes de métiers", jobs = {} }

		for _, gr in ipairs(groupes) do
			known["@" .. gr.id] = true
			g.jobs[#g.jobs + 1] = { command = "@" .. gr.id, name = gr.nom .. " (groupe)",
				tip = "Groupe « " .. gr.nom .. " » : " .. (#gr.noms > 0 and table.concat(gr.noms, ", ") or "aucun métier") }
		end

		table.insert(groups, 1, g)
	end

	local lost = { title = "Métiers introuvables (à décocher)", jobs = {} }

	for _, id in ipairs(order) do
		if not known[id] then lost.jobs[#lost.jobs + 1] = { command = chosen[id], name = chosen[id] } end
	end

	if #lost.jobs > 0 then groups[#groups + 1] = lost end

	local function push()
		local out, seen = {}, {}

		for _, g in ipairs(groups) do
			for _, job in ipairs(g.jobs) do
				local id = string.lower(job.command)

				if chosen[id] and not seen[id] then
					seen[id] = true
					out[#out + 1] = job.command
				end
			end
		end

		b.push(table.concat(out, ", "))
	end

	local boxes, height = {}, MRP.S(PAD) * 2

	 
	 
	local videTexte = MRP.JobsEmptyText and MRP.JobsEmptyText(def.empty)

	if videTexte then
		local note = wrap:Add("MRPLabel")

		note:Dock(TOP)
		note:SetRole("Small")
		note:SetColor(MRP.Color.TextMuted)
		note:SetText(videTexte)
		note:SetTall(MRP.S(HEAD_H))
		height = height + MRP.S(HEAD_H)
	end

	if #groups == 0 then
		local none = wrap:Add("MRPLabel")

		none:Dock(TOP)
		none:SetRole("Small")
		none:SetColor(MRP.Color.TextMuted)
		none:SetText("Aucun métier connu de ce côté.")
		none:SetTall(MRP.S(ROW_H))
		height = height + MRP.S(ROW_H)
	end

	for _, g in ipairs(groups) do
		local head = wrap:Add("MRPLabel")

		head:Dock(TOP)
		head:SetRole("Caption")
		head:SetColor(MRP.Color.TextMuted)
		head:SetText(string.upper(g.title))
		head:SetTall(MRP.S(HEAD_H))
		height = height + MRP.S(HEAD_H)

		 
		for i = 1, #g.jobs, 2 do
			local row = wrap:Add("Panel")

			row:Dock(TOP)
			row:SetTall(MRP.S(ROW_H))
			height = height + MRP.S(ROW_H)

			local cells = {}

			for j = i, math.min(i + 1, #g.jobs) do
				local job = g.jobs[j]
				local id = string.lower(job.command)
				local box = row:Add("MRPCheckBox")

				box:SetLabel(job.name)
				box:SetChecked(chosen[id] ~= nil, true)
				if box.MRPTooltip then box:MRPTooltip(job.tip or ("Commande : " .. job.command)) end

				box.OnChange = function(_, on)
					chosen[id] = on and job.command or nil
					push()
				end

				boxes[id] = box
				cells[#cells + 1] = box
			end

			row.PerformLayout = function(self, w, h)
				local half = math.floor(w / 2)

				for k, cell in ipairs(cells) do
					cell:SetPos((k - 1) * half, 0)
					cell:SetSize(half - MRP.S(MRP.Space.XS), h)
				end
			end
		end
	end

	wrap:SetTall(height)

	if IsValid(parent) then parent:InvalidateLayout(true) end

	return wrap, function(value)
		load(value)

		for id, box in pairs(boxes) do
			if IsValid(box) then box:SetChecked(chosen[id] ~= nil, true) end
		end
	end
end

 
 
 

 
 
 
 
 
 
local function addPicker(wrap, def, opts, already, height, onAdd)
	local btn = wrap:Add("MRPButton")

	btn:Dock(TOP)
	btn:SetTall(MRP.S(height))
	btn:SetVariant("secondary")
	btn:SetIcon("plus")

	local choices = {}

	for _, opt in ipairs(opts) do
		local value = istable(opt) and opt.value or opt

		if value ~= nil and not already[value] then
			choices[#choices + 1] = {
				label = istable(opt) and opt.label or tostring(opt),
				search = tostring(value),
				data = opt,
			}
		end
	end

	if #choices == 0 then
		btn:SetLabel(def.emptylabel or "Rien de plus à ajouter")
		btn:SetEnabled(false)

		return btn
	end

	btn:SetLabel(("%s (%d disponibles)"):format(def.addlabel or "Ajouter…", #choices))

	btn.DoClick = function()
		MRP.ChooseMany(def.label or def.addlabel or "Ajouter", choices, onAdd, {
			subtitle = "Cochez autant de lignes que vous voulez, puis Ajouter.",
			placeholder = "Rechercher par nom...",
		})
	end

	return btn
end

 
 
 
function UI.GameList(kind)
	local out, seen = {}, {}

	local function add(class, name)
		if not isstring(class) or class == "" or seen[class] then return end

		seen[class] = true
		name = isstring(name) and name ~= "" and name ~= class and name or nil
		out[#out + 1] = { value = class, label = name and (name .. " (" .. class .. ")") or class }
	end

	if kind == "weapon" then
		for class, w in pairs(list.Get("Weapon") or {}) do add(class, w.PrintName) end
		for _, w in ipairs(weapons.GetList()) do add(w.ClassName, w.PrintName) end
	elseif kind == "entity" then
		for class, e in pairs(list.Get("SpawnableEntities") or {}) do add(class, e.PrintName) end

		for class, e in pairs(scripted_ents.GetList()) do
			local t = e.t
			if istable(t) and t.Type ~= "brush" and t.Type ~= "point" then add(class, t.PrintName) end
		end
	elseif kind == "ammo" then
		 
		for _, name in pairs(game.GetAmmoTypes and game.GetAmmoTypes() or {}) do
			local phrase = language.GetPhrase(name .. "_ammo")
			add(name, phrase ~= name .. "_ammo" and phrase or nil)
		end
	elseif kind == "grade" then
		 
		local J = MRP_JobRanks
		if J and J.Echelles then
			for _, e in ipairs(J.Echelles()) do
				for _, r in ipairs(e.rangs or {}) do
					if r.uid then add(tostring(r.uid), (e.nom or "?") .. " : " .. (r.nom or "?")) end
				end
			end
		end
	elseif kind == "vehicle" then
		for class, v in pairs(list.Get("Vehicles") or {}) do add(class, v.Name) end

		 
		 
		 
		for class in pairs(scripted_ents.GetList()) do
			if (scripted_ents.GetMember(class, "IsGlideVehicle") or istable(scripted_ents.GetMember(class, "MRPVehicule")))
				and hook.Run("MRP.VehicleForSale", class) ~= false then
				add(class, scripted_ents.GetMember(class, "PrintName"))
			end
		end
	end

	table.sort(out, function(a, b) return string.lower(a.label) < string.lower(b.label) end)

	return out
end

local GAME_WORDS = { weapon = { "arme", "armes" }, entity = { "entité", "entités" }, vehicle = { "véhicule", "véhicules" }, grade = { "grade", "grades" }, ammo = { "munition", "munitions" } }

 
function UI.ClassesSummary(kind, value, empty)
	local words = GAME_WORDS[kind] or { "élément", "éléments" }
	local list = {}

	for class in string.gmatch(tostring(value or ""), "[^,]+") do list[#list + 1] = string.Trim(class) end

	if #list == 0 then return empty or ("Aucun" .. (kind == "entity" and "e " or " ") .. words[1]), list end

	if #list == 1 then
		for _, opt in ipairs(UI.GameList(kind)) do
			if opt.value == list[1] then return opt.label, list end
		end

		return list[1], list
	end

	return ("%d %s"):format(#list, words[2]), list
end

 
 
 
function UI.ChooseClasses(def, value, onDone)
	local current = {}
	for class in string.gmatch(tostring(value or ""), "[^,]+") do current[string.Trim(class)] = true end

	local choices = {}

	for _, opt in ipairs(UI.GameList(def.kind)) do
		choices[#choices + 1] = { label = opt.label, search = opt.value, data = opt.value }
	end

	 
	for class in pairs(current) do
		local found = false
		for _, c in ipairs(choices) do if c.data == class then found = true break end end
		if not found then table.insert(choices, 1, { label = class .. " (introuvable)", search = class, data = class }) end
	end

	MRP.ChooseMany(def.label or "Choisir", choices, function(out)
		if def.single then out = { out[#out] } end
		onDone(table.concat(out, ", "))
	end, {
		subtitle = def.single and "Cochez-en une seule." or "Cochez tout ce qui doit en faire partie.",
		placeholder = "Rechercher par nom ou par classe...",
		confirmLabel = "Valider",
		checked = function(data) return current[data] == true end,
		allowEmpty = true,
	})
end

 
 
 
 
local function classesPick(parent, def, b)
	local PAD = MRP.Space.SM
	local BTN_H = 44

	local wrap = parent:Add("MRPPanel")

	wrap:Dock(TOP)
	wrap:SetVariant("sunken")
	wrap:SetPadding(PAD)
	wrap:SetTall(MRP.S(BTN_H + PAD * 2))
	wrap:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local btn = wrap:Add("MRPButton")

	btn:Dock(TOP)
	btn:SetTall(MRP.S(BTN_H))
	btn:SetVariant("secondary")
	btn:SetIcon("layers")

	local value = b.get()

	local function show(v)
		value = v
		local summary, list = UI.ClassesSummary(def.kind, v, def.emptylabel)
		btn:SetLabel(#list > 0 and ("%s : changer…"):format(summary) or "Choisir…")
		btn:SetTooltip(#list > 1 and table.concat(list, ", ") or nil)
	end

	btn.DoClick = function()
		UI.ChooseClasses(def, value, function(v)
			show(v)
			b.push(v)
		end)
	end

	show(value)

	return wrap, show
end

 
 
 

 
 
 
 
 
 
 
 
 
local function pairList(parent, def, b)
	 
	 
	local PAD     = MRP.Space.SM
	local HEAD_H  = 38
	local FIELD_H = 54
	local ROW_H   = PAD * 2 + HEAD_H + MRP.Space.XS + FIELD_H

	local wrap = parent:Add("MRPPanel")

	wrap:Dock(TOP)
	wrap:SetVariant("sunken")
	wrap:SetPadding(PAD)
	wrap:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local rows = {}

	 
	 
	local working = table.Copy(b.get() or {})

	local function push()
		b.push(UI.Copy(working))
	end

	local rebuild

	 
	local function options()
		if not isfunction(def.options) then return {} end

		 
		 
		local ok, list = pcall(def.options)

		return (ok and istable(list)) and list or {}
	end

	local function taken()
		local out = {}

		for _, entry in ipairs(working) do out[entry.key] = true end

		return out
	end

	local function add(key, value, batch)
		key = string.Trim(tostring(key or ""))
		if key == "" then return end

		if def.lowerkey then key = string.lower(key) end
		if taken()[key] then return end

		working[#working + 1] = { key = key, value = value or "" }

		if batch then return end

		push()
		rebuild()
	end

	local function addRow(entry, index)
		local row = wrap:Add("MRPPanel")

		row:Dock(TOP)
		row:SetTall(MRP.S(ROW_H))
		row:SetVariant("surface")
		row:SetPadding(PAD)
		row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))

		local head = row:Add("MRPRow")

		head:Dock(TOP)
		head:SetTall(MRP.S(HEAD_H))
		head:SetGap(MRP.Space.SM)
		head:SetAlign("between")

		local name = head:Add("MRPLabel")

		name:SetRole("BodyStrong")
		name:SetText(entry.key)
		name:SizeToContentsX()

		local del = head:Add("MRPButton")

		del:SetVariant("danger")
		del:SetSize(MRP.S(96), MRP.S(HEAD_H))
		del:SetLabel("Retirer")

		del.DoClick = function()
			table.remove(working, index)
			push()
			rebuild()
		end

		local field = row:Add("MRPTextEntry")

		field:Dock(TOP)
		field:SetTall(MRP.S(FIELD_H))
		field:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
		field:SetPlaceholder(def.valuelabel or "Texte affiché")
		field:SetValue(entry.value or "")

		 
		local function commit()
			local value = field:GetValue()

			if value ~= entry.value then
				entry.value = value
				push()
			end
		end

		field.OnEnter = commit
		field.OnLoseFocus = function(self)
			commit()

			 
			 
			self:SetText(self:GetValue())
		end

		rows[#rows + 1] = row

		return MRP.S(ROW_H) + MRP.S(MRP.Space.XS)
	end

	rebuild = function()
		for _, r in ipairs(rows) do if IsValid(r) then r:Remove() end end
		rows = {}

		local total = MRP.S(PAD) * 2

		for i, entry in ipairs(working) do
			total = total + addRow(entry, i)
		end

		 
		local picker = addPicker(wrap, def, options(), taken(), FIELD_H, function(list)
			for _, opt in ipairs(list) do
				 
				 
				add(istable(opt) and opt.value or opt, istable(opt) and opt.suggest or nil, true)
			end

			push()
			rebuild()
		end)

		rows[#rows + 1] = picker
		total = total + MRP.S(FIELD_H)

		






		if def.allowfree then
			local free = wrap:Add("MRPTextEntry")

			free:Dock(TOP)
			free:SetTall(MRP.S(FIELD_H))
			free:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
			free:SetPlaceholder(def.keylabel or "… ou saisir une clé, puis Entrée")

			free.OnEnter = function(self)
				add(self:GetValue())
			end

			rows[#rows + 1] = free
			total = total + MRP.S(FIELD_H) + MRP.S(MRP.Space.XS)
		end

		wrap:SetTall(total)

		 
		 
		if IsValid(parent) then parent:InvalidateLayout(true) end
	end

	rebuild()

	return wrap, function(value)
		working = table.Copy(istable(value) and value or {})
		rebuild()
	end
end

 
 
 

 
 
 
 
 
 
 
local function rowsEditor(parent, def, b)
	local PAD     = MRP.Space.SM
	local HEAD_H  = 34
	local LABEL_H = 22
	local FIELD_H = 44
	local ROW_H   = PAD * 2 + HEAD_H + MRP.Space.XS + LABEL_H + FIELD_H

	local columns = def.columns or {}

	local wrap = parent:Add("MRPPanel")

	wrap:Dock(TOP)
	wrap:SetVariant("sunken")
	wrap:SetPadding(PAD)
	wrap:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local rows = {}
	local working = table.Copy(b.get() or {})

	local function push()
		b.push(UI.Copy(working))
	end

	local rebuild

	local function options()
		if not isfunction(def.options) then return {} end

		local ok, list = pcall(def.options)

		return (ok and istable(list)) and list or {}
	end

	 
	local function labelOf(key, opts)
		for _, opt in ipairs(opts) do
			if istable(opt) and opt.value == key then return opt.label or key end
		end

		return key
	end

	local function add(key, batch)
		key = string.Trim(tostring(key or ""))
		if key == "" then return end
		if def.lowerkey then key = string.lower(key) end
		if #working >= (def.maxrows or 64) then return end

		for _, entry in ipairs(working) do
			if entry.key == key then return end
		end

		local entry = { key = key }

		for _, col in ipairs(columns) do entry[col.key] = col.default end

		 
		 
		if isfunction(def.seed) then
			local ok, seed = pcall(def.seed, key)

			if ok and istable(seed) then
				for k, v in pairs(seed) do
					if k ~= "key" then entry[k] = v end
				end
			end
		end

		working[#working + 1] = entry

		if batch then return end

		push()
		rebuild()
	end

	 
	local function cell(holder, entry, col)
		local box = holder:Add("Panel")

		local title = box:Add("MRPLabel")

		title:Dock(TOP)
		title:SetTall(MRP.S(LABEL_H))
		title:SetRole("Small")
		title:SetColor(MRP.Color.TextMuted)
		title:SetText(col.label or col.key)

		if col.type == "bool" then
			local holderRow = box:Add("Panel")

			holderRow:Dock(TOP)
			holderRow:SetTall(MRP.S(FIELD_H))

			local t = vgui.Create("MRPToggle", holderRow)

			t:SetWide(MRP.S(40))
			t:SetChecked(entry[col.key] == true, true)

			holderRow.PerformLayout = function(_, _, h)
				t:SetPos(0, math.floor((h - t:GetTall()) / 2))
			end

			t.OnChange = function(_, checked)
				entry[col.key] = checked == true
				push()
			end

			return box
		end

		 
		 
		if col.type == "jobs" then
			local btn = box:Add("MRPButton")

			btn:Dock(TOP)
			btn:SetTall(MRP.S(FIELD_H))
			btn:SetVariant("secondary")
			btn:SetIcon("users")

			local function resume()
				local noms = {}

				for cmd in string.gmatch(tostring(entry[col.key] or ""), "[^,]+") do
					cmd = string.Trim(cmd)
					local nom = cmd

					if string.sub(cmd, 1, 1) == "@" then
						nom = MRP.JobGroupName and MRP.JobGroupName(string.sub(cmd, 2)) or cmd
					end

					for _, job in pairs(RPExtraTeams or {}) do
						if istable(job) and job.command == cmd then nom = job.name or cmd break end
					end

					noms[#noms + 1] = nom
				end

				btn:SetLabel(#noms == 0 and (col.emptylabel or "Aucun métier")
					or (#noms <= 2 and table.concat(noms, ", ") or ("%s et %d autres"):format(noms[1], #noms - 1)))
				btn:SetTooltip(#noms > 0 and table.concat(noms, ", ") or nil)
			end

			resume()

			btn.DoClick = function()
				MRP.ChooseJobs(col.label or "Métiers", entry[col.key] or "", function(value)
					entry[col.key] = value
					push()
					if IsValid(btn) then resume() end
				end, { subtitle = col.help, empty = col.empty or "none" })
			end

			return box
		end

		 
		if col.type == "classes" then
			local btn = box:Add("MRPButton")

			btn:Dock(TOP)
			btn:SetTall(MRP.S(FIELD_H))
			btn:SetVariant("secondary")
			btn:SetIcon("layers")

			local function resume()
				local summary, list = UI.ClassesSummary(col.kind, entry[col.key], col.emptylabel)
				btn:SetLabel(summary)
				btn:SetTooltip(#list > 1 and table.concat(list, ", ") or nil)
			end

			resume()

			btn.DoClick = function()
				UI.ChooseClasses(col, entry[col.key], function(v)
					entry[col.key] = v
					push()
					if IsValid(btn) then resume() end
				end)
			end

			return box
		end

		 
		if col.type == "choice" then
			local combo = box:Add("MRPComboBox")

			combo:Dock(TOP)
			combo:SetTall(MRP.S(FIELD_H))

			local choices = col.choices

			if isfunction(choices) then
				local ok, list = pcall(choices)
				choices = (ok and istable(list)) and list or {}
			end

			for _, choice in ipairs(choices or {}) do
				local value = istable(choice) and choice.value or choice
				combo:AddChoice(istable(choice) and choice.label or tostring(choice), value, value == entry[col.key])
			end

			combo.OnSelect = function(_, _, data)
				entry[col.key] = data
				push()
			end

			return box
		end

		local field = box:Add("MRPTextEntry")

		field:Dock(TOP)
		field:SetTall(MRP.S(FIELD_H))
		field:SetValue(tostring(entry[col.key] == nil and "" or entry[col.key]))
		if col.placeholder then field:SetPlaceholder(col.placeholder) end

		local function commit()
			local raw = field:GetValue()
			local value = raw

			if col.type == "number" then
				 
				value = tonumber((string.gsub(raw, "[%s\194\160]", "")))

				if not value then
					field:SetText(tostring(entry[col.key] or ""))
					return
				end

				value = math.Clamp(value, col.min or -1e9, col.max or 1e9)

				if (col.decimals or 0) == 0 then value = math.floor(value + 0.5) end
			end

			if value ~= entry[col.key] then
				entry[col.key] = value
				push()
			end

			field:SetText(tostring(value))
		end

		field.OnEnter = commit
		field.OnLoseFocus = function(self)
			commit()
			self:SetText(self:GetValue())
		end

		return box
	end

	local function addRow(entry, index, opts)
		local row = wrap:Add("MRPPanel")

		row:Dock(TOP)
		row:SetTall(MRP.S(ROW_H))
		row:SetVariant("surface")
		row:SetPadding(PAD)
		row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))

		local head = row:Add("MRPRow")

		head:Dock(TOP)
		head:SetTall(MRP.S(HEAD_H))
		head:SetGap(MRP.Space.SM)
		head:SetAlign("between")

		local name = head:Add("MRPLabel")

		name:SetRole("BodyStrong")
		name:SetText(labelOf(entry.key, opts))
		name:SizeToContentsX()

		local del = head:Add("MRPButton")

		del:SetVariant("danger")
		del:SetSize(MRP.S(96), MRP.S(HEAD_H))
		del:SetLabel("Retirer")

		del.DoClick = function()
			table.remove(working, index)
			push()
			rebuild()
		end

		 
		local holder = row:Add("Panel")

		holder:Dock(TOP)
		holder:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
		holder:SetTall(MRP.S(LABEL_H + FIELD_H))

		local cells = {}

		for _, col in ipairs(columns) do cells[#cells + 1] = cell(holder, entry, col) end

		holder.PerformLayout = function(_, w, h)
			local gap = MRP.S(MRP.Space.SM)
			local n = math.max(#cells, 1)
			local cw = math.floor((w - gap * (n - 1)) / n)

			for i, c in ipairs(cells) do
				c:SetPos((i - 1) * (cw + gap), 0)
				c:SetSize(cw, h)
			end
		end

		rows[#rows + 1] = row

		return MRP.S(ROW_H) + MRP.S(MRP.Space.XS)
	end

	rebuild = function()
		for _, r in ipairs(rows) do if IsValid(r) then r:Remove() end end
		rows = {}

		local opts = options()
		local total = MRP.S(PAD) * 2

		for i, entry in ipairs(working) do
			total = total + addRow(entry, i, opts)
		end

		local already = {}
		for _, entry in ipairs(working) do already[entry.key] = true end

		local picker = addPicker(wrap, def, opts, already, FIELD_H, function(list)
			for _, opt in ipairs(list) do add(istable(opt) and opt.value or opt, true) end

			push()
			rebuild()
		end)

		 
		 
		 
		local max = def.maxrows or 64
		if #working >= max then
			picker:SetLabel(("Liste pleine : %d lignes au plus"):format(max))
			picker:SetEnabled(false)
		end

		rows[#rows + 1] = picker
		total = total + MRP.S(FIELD_H)

		if def.allowfree then
			local free = wrap:Add("MRPTextEntry")

			free:Dock(TOP)
			free:SetTall(MRP.S(FIELD_H))
			free:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
			free:SetPlaceholder(def.keylabel or "… ou saisir une clé, puis Entrée")

			free.OnEnter = function(self) add(self:GetValue()) end

			rows[#rows + 1] = free
			total = total + MRP.S(FIELD_H) + MRP.S(MRP.Space.XS)
		end

		wrap:SetTall(total)

		if IsValid(parent) then parent:InvalidateLayout(true) end
	end

	rebuild()

	return wrap, function(value)
		working = table.Copy(istable(value) and value or {})
		rebuild()
	end
end

 
 
 
 
 
 
 
 
 

local COLUMN = vgui.GetControlTable("MRPColumn")

local CHECK_LABEL = "Validé"

 
local STATUS = {
	pending = { icon = "clock",   color = "TextMuted", life = math.huge, delay = 0.3 },
	saved   = { icon = "check",   color = "Success",   life = 1.6 },
	refused = { icon = "warning", color = "Danger",    life = 4 },
	timeout = { icon = "warning", color = "Warning",   life = 4 },
	focus   = { color = "Accent", life = 1.6 },
}

 
 
local STATUS_S = 20

local function lockTooltip(entry)
	if not entry then return "Cocher quand ce réglage est décidé : il se verrouille jusqu'à ce qu'on décoche." end

	return ("Validé par %s, le %s. Décocher pour pouvoir le modifier.")
		:format(entry.by, os.date("%d/%m/%Y à %H:%M", entry.at))
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
local function card(parent, def, b, header, shieldRect)
	local c = parent:Add("MRPColumn")

	c:Dock(TOP)
	c:SetGap(MRP.Space.XS)

	local pad = MRP.S(MRP.Space.MD)

	c:DockPadding(pad, pad, pad, pad)

	c.m_lock = b.lock and b.addon and S.Locked(b.addon, b.key) or nil
	c.m_status = nil

	c.OnChildAdded = function(self, child)
		if child.m_float then return end

		COLUMN.OnChildAdded(self, child)
	end

	c.ContentHeight = function(self)
		local total, lastBottom = 0, 0

		for _, child in ipairs(self:GetChildren()) do
			if child:IsVisible() and not child.m_float then
				local _, top, _, bottom = child:GetDockMargin()
				total = total + child:GetTall() + top + bottom
				lastBottom = bottom
			end
		end

		local _, top, _, bottom = self:GetDockPadding()

		return total - math.min(lastBottom, MRP.S(self.m_gap)) + top + bottom
	end

	 
	local function status(self)
		local st = self.m_status
		if not st then return end

		local spec = STATUS[st.state]
		local age = RealTime() - st.at

		if age > spec.life then
			self.m_status = nil
			return
		end

		if spec.delay and age < spec.delay then return end

		 
		local fade = spec.life == math.huge and 1 or math.Clamp((spec.life - age) / 0.5, 0, 1)

		return spec, fade
	end

	c.Paint = function(self, w, h)
		local lock = self.m_lock

		MRP.PaintSurface(self, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.LG), nil, nil, nil,
			lock and MRP.Color.Success or nil)

		if lock then
			MRP.Draw.Outline(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.S(MRP.Stroke.Thin), MRP.Color.Success)
		end

		local spec, fade = status(self)

		if spec then
			local col = MRP.Color[spec.color] or MRP.Color.Accent

			MRP.Draw.Outline(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.S(MRP.Stroke.Thin),
				MRP.Alpha(col, (col.a or 255) * fade))
		end
	end

	 

	local check

	if b.lock then
		check = vgui.Create("MRPCheckBox")

		check.m_float = true
		check:SetParent(c)
		check:SetLabel(CHECK_LABEL)
		check:SetChecked(c.m_lock ~= nil, true)
		check:SetSize(MRP.S(28) + MRP.S(MRP.Space.MD) + MRP.TextWidth(CHECK_LABEL, MRP.Font.Body), MRP.S(34))
		check:MRPTooltip(lockTooltip(c.m_lock))

		check.OnChange = function(_, on)
			MRP.Settings.PushLock(b.addon, b.key, on)
		end
	end

	 

	 
	 
	 
	local mark = vgui.Create("Panel")

	mark.m_float = true
	mark.m_mark = true
	mark:SetParent(c)
	mark:SetSize(MRP.S(STATUS_S), MRP.S(STATUS_S))
	mark:SetMouseInputEnabled(false)

	mark.Paint = function(_, w, h)
		local spec, fade = status(c)
		if not spec or not spec.icon then return end

		local col = MRP.Color[spec.color] or MRP.Color.TextMuted

		MRP.Icon(spec.icon, 0, 0, w, MRP.Alpha(col, (col.a or 255) * fade))
	end

	 
	local reserve = (check and check:GetWide() + MRP.S(MRP.Space.MD) or 0)
		+ MRP.S(STATUS_S) + MRP.S(MRP.Space.XS)

	 

	local head

	if header then
		head = header(c)
	else
		head = c:Add("MRPLabel")

		head:SetRole("Title")
		head:SetColor(MRP.Color.Text)
		head:SetWrap(true)
		head:SetAutoHeight(true)
		head:SetText(def.label or def.key)
	end

	head:DockMargin(0, 0, reserve, MRP.S(c.m_gap))

	local last = head

	if def.help then
		local help = c:Add("MRPLabel")

		help:SetRole("Small")
		help:SetColor(MRP.Color.TextMuted)
		help:SetWrap(true)
		help:SetAutoHeight(true)
		help:SetText(def.help)

		last = help
	end

	 

	local shield

	local function makeShield()
		shield = vgui.Create("Panel")

		shield.m_float = true
		shield:SetParent(c)
		shield:SetCursor("no")
		shield:MRPTooltip(lockTooltip(c.m_lock))

		shield.Paint = function(_, w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Alpha(MRP.Color.Elevated, 170))
		end

		shield.OnMousePressed = function()
			MRP.Notify("Réglage validé : décochez « Validé » pour le modifier.", "warning")
		end
	end

	if c.m_lock then makeShield() end

	c.PerformLayout = function(self, w, h)
		COLUMN.PerformLayout(self, w, h)

		local headH = IsValid(head) and head:GetTall() or MRP.S(34)
		local right = w - pad

		if check then
			check:SetPos(right - check:GetWide(), pad + math.floor((headH - check:GetTall()) / 2))
			check:MoveToFront()

			right = right - check:GetWide() - MRP.S(MRP.Space.XS)
		end

		mark:SetPos(right - mark:GetWide(), pad + math.floor((headH - mark:GetTall()) / 2))

		if IsValid(shield) then
			local x, y, sw, sh

			if shieldRect then
				x, y, sw, sh = shieldRect(self)
			else
				local _, ly = last:GetPos()

				x, y = 0, ly + last:GetTall()
				sw, sh = w, h - y
			end

			shield:SetPos(x, y)
			shield:SetSize(sw, sh)
			shield:MoveToFront()
		end
	end

	 
	 
	function c:SetLock(entry)
		if UI.Same(self.m_lock, entry) then return end

		self.m_lock = entry

		if check then
			check:SetChecked(entry ~= nil, true)
			check:MRPTooltip(lockTooltip(entry))
		end

		if entry and not IsValid(shield) then
			makeShield()
		elseif not entry and IsValid(shield) then
			shield:Remove()
			shield = nil
		elseif IsValid(shield) then
			shield:MRPTooltip(lockTooltip(entry))
		end

		self:InvalidateLayout()
	end

	 
	function c:Flash(state)
		if not STATUS[state] then
			self.m_status = nil
			return
		end

		self.m_status = { state = state, at = RealTime() }
	end

	return c
end

UI.Card = card

 
 
 
 
 
 
 

local builders = {}

UI.Builders = builders

 
 
 
builders.bool = function(parent, def, b)
	local t, head

	local c = card(parent, def, b, function(c)
		head = c:Add("Panel")

		head:SetTall(MRP.S(38))
		head:SetCursor("hand")

		t = vgui.Create("MRPToggle", head)
		t:Dock(RIGHT)
		t:SetWide(MRP.S(40))
		t:SetChecked(b.get() == true, true)

		local title = vgui.Create("MRPLabel", head)

		title:Dock(FILL)
		title:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)
		title:SetRole("Title")
		title:SetColor(MRP.Color.Text)
		title:SetText(def.label or def.key)
		title:SetMouseInputEnabled(false)

		head.OnMousePressed = function(_, code) t:OnMousePressed(code) end

		return head
	end, function()
		 
		 
		local x, y = head:GetPos()

		return x, y, head:GetWide(), head:GetTall()
	end)

	t.OnChange = function(_, checked)
		b.push(checked)
	end

	return c, t, function(v) t:SetChecked(v == true, true) end
end

builders.number = function(parent, def, b)
	local c = card(parent, def, b)
	local s = c:Add("MRPSlider")

	 
	 
	s:SetLabel("")
	s:SetMin(def.min or 0)
	s:SetMax(def.max or 100)
	s:SetDecimals(def.decimals or 0)
	if def.suffix then s:SetSuffix(def.suffix) end
	s:SetValue(tonumber(b.get()) or def.default or 0, true)

	 
	 
	 
	s.OnValueCommitted = function(_, value)
		b.push(value)
	end

	return c, s, function(v) s:SetValue(tonumber(v) or def.default or 0, true) end,
		function() return s:IsDragging() or s:IsEditing() end
end

builders.text = function(parent, def, b)
	local c = card(parent, def, b)
	local e = c:Add("MRPTextEntry")

	e:SetValue(tostring(b.get() or ""))
	if def.placeholder then e:SetPlaceholder(def.placeholder) end

	 
	 
	local sent = e:GetValue()

	 
	 
	local function commit()
		local value = e:GetValue()

		if value == sent then return end

		sent = value
		b.push(value)
	end

	e.OnEnter = commit
	e.OnLoseFocus = function(self)
		commit()
		self:SetText(self:GetValue())
	end

	return c, e, function(v)
		v = tostring(v or "")
		sent = v
		e:SetValue(v)
	end
end

builders.choice = function(parent, def, b)
	local c = card(parent, def, b)
	local box = c:Add("MRPComboBox")

	local current = b.get()

	 
	 
	local choices = def.choices

	if isfunction(choices) then
		local ok, list = pcall(choices)
		choices = (ok and istable(list)) and list or {}
	end

	for _, choice in ipairs(choices or {}) do
		local value = istable(choice) and choice.value or choice
		local text = istable(choice) and choice.label or tostring(choice)

		box:AddChoice(text, value, value == current)
	end

	box.OnSelect = function(_, _, data)
		b.push(data)
	end

	return c, box, function(v) box:ChooseByData(v, true) end,
		function() return box:IsMenuOpen() end
end

builders.color = function(parent, def, b)
	local c = card(parent, def, b)

	 
	local row = colorPicker(c, function() return b.get() end, function(col)
		b.push(col)
	end, istable(def.swatches) and def.swatches or nil)

	return c, row
end

 
 
 
 
builders.action = function(parent, def, b)
	local c = card(parent, def, b)

	 
	 
	local row = c:Add("MRPRow")

	row:SetTall(MRP.S(54))

	local button = row:Add("MRPButton")

	button:SetVariant(def.variant or "secondary")
	button:SetLabel(def.button or "Ouvrir")
	if def.icon then button:SetIcon(def.icon) end
	button:SizeToLabel()

	 
	 
	button.DoClick = function()
		if isfunction(def.onClick) then return def.onClick(b.addon, def) end

		MRP.Settings.Run(b.addon, def.key)
	end

	return c, row
end

builders.grouplist = function(parent, def, b)
	local c = card(parent, def, b)
	local wrap, set = groupList(c, def, b)

	return c, wrap, set
end

builders.groups = function(parent, def, b)
	local c = card(parent, def, b)
	local wrap, set = groupPick(c, def, b)

	return c, wrap, set
end

UI.JobPick = jobPick

builders.jobs = function(parent, def, b)
	local c = card(parent, def, b)
	local wrap, set = jobPick(c, def, b)

	return c, wrap, set
end

builders.classes = function(parent, def, b)
	local c = card(parent, def, b)
	local wrap, set = classesPick(c, def, b)

	return c, wrap, set
end

builders.pairlist = function(parent, def, b)
	local c = card(parent, def, b)
	local wrap, set = pairList(c, def, b)

	return c, wrap, set
end

builders.rows = function(parent, def, b)
	local c = card(parent, def, b)
	local wrap, set = rowsEditor(c, def, b)

	return c, wrap, set
end

 
 
 

local HANDLE = {}
HANDLE.__index = HANDLE

 
function UI.CanBuild(def)
	return def ~= nil and builders[def.type] ~= nil
end

 
 
 
function UI.Build(parent, def, binding)
	local build = builders[def.type]
	if not build then return end

	local h = setmetatable({ def = def, binding = binding }, HANDLE)

	




	local rawPush = binding.push

	local wrapped = setmetatable({
		push = function(value)
			h.value = UI.Copy(value)
			h:Flash("pending")

			rawPush(value, function(ok, reason, retained)
				if not IsValid(h.card) then return end

				if ok then
					h:Flash("saved")

					if retained ~= nil then h:Show(retained) end
					return
				end

				h:Flash(reason == "timeout" and "timeout" or "refused")

				local label = def.label or def.key

				MRP.Notify(reason == "timeout"
					and ("« %s » : le serveur n'a pas répondu."):format(label)
					or ("« %s » : %s"):format(label, reason or "valeur refusée."), "warning")

				 
				h.value = nil
				h:Sync(true)
			end)
		end,
	}, { __index = binding })

	local c, control, set, busy = build(parent, def, wrapped)

	h.card = c
	h.control = control
	h.setter = set
	h.busyFn = busy
	h.value = UI.Copy(binding.get())

	return h
end

 
function HANDLE:Busy()
	if self.busyFn and self.busyFn() then return true end

	return UI.FocusWithin(self.card)
end

 
function HANDLE:Show(value)
	self.value = UI.Copy(value)
	self.dirty = false

	if self.setter then self.setter(value) end
end

 
 
 
 
function HANDLE:Sync(force)
	if not IsValid(self.card) then return end

	local v = self.binding.get()

	if not force and UI.Same(v, self.value) then return end

	if self:Busy() then
		self.dirty = true
		return
	end

	self:Show(v)
end

 
function HANDLE:Settle()
	if self.dirty and not self:Busy() then self:Sync(true) end
end

function HANDLE:SetLock(entry)
	if IsValid(self.card) and self.card.SetLock then self.card:SetLock(entry) end
end

function HANDLE:Flash(state)
	if IsValid(self.card) and self.card.Flash then self.card:Flash(state) end
end

function HANDLE:IsValid()
	return IsValid(self.card)
end

