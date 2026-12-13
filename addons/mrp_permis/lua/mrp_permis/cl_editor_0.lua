-- oink.industries
-- lua source: addons/mrp_permis/lua/mrp_permis/cl_editor.lua
































MRP_Permis = MRP_Permis or {}

local CFG = MRP_Permis.Config














local ROW_H = 42       
local HEAD_H = 40      
local GAP = MRP.Space.XS

local editor             
local draft              
local computers = {}     
local pending            
local opened = {}        

 
 
 

local function blankCategory()
	return { id = "", name = "Nouveau permis", desc = "", icon = "license",
		price = 1000, enabled = true }
end

local function blankQuestion(catID)
	return { cat = catID or "", txt = "Nouvelle question", img = "",
		answers = { "", "" }, ok = 1, enabled = true }
end

local function blankCourse(catID)
	return { cat = catID or "", name = "Nouveau parcours", vehicle = CFG.FallbackVehicle,
		maxfaults = 5, sx = 0, sy = 0, sz = 0, syaw = 0, hasstart = false,
		points = {}, enabled = true }
end

 
local function firstCategory()
	local cat = (draft and draft.categories or {})[1]

	return cat and cat.id or ""
end

 
local function categoryName(id)
	for _, cat in ipairs(draft.categories or {}) do
		if cat.id == id then return ("Permis %s %s"):format(cat.id, cat.name) end
	end

	return id ~= "" and ("Permis " .. id) or "sans catégorie"
end

 
 
 
 
 
 

 
local function block(list, key, title, meta)
	local box = list:Add("MRPCategory")
	box:SetTitle(title)

	 
	box.HeaderHeight = function() return MRP.S(HEAD_H) end

	if meta then box:SetCount(meta) end

	box:SetExpanded(opened[key] == true, true)

	box.OnToggled = function(_, state) opened[key] = state end

	local col = box:Add("MRPColumn")
	col:SetGap(GAP)

	return col, box
end

 
local function note(col, text, role, color)
	local lbl = col:Add("MRPLabel")
	lbl:SetRole(role or "Small")
	lbl:SetWrap(true)
	lbl:SetAutoHeight(true)
	lbl:SetText(text)

	if color then lbl:SetColor(color) end

	return lbl
end

 
local function field(col, caption, tbl, key, opts)
	opts = opts or {}

	local cap = col:Add("MRPLabel")
	cap:SetRole("Label")
	cap:SetText(caption)

	local entry = col:Add("MRPTextEntry")
	entry:SetTall(MRP.S(opts.tall or ROW_H))
	entry:SetPlaceholder(opts.placeholder or "")
	entry:SetValue(tostring(tbl[key] or ""))

	entry.OnValueChange = function(_, value)
		if opts.numeric then
			tbl[key] = math.floor(tonumber(value) or 0)
		elseif opts.upper then
			tbl[key] = string.upper(value)
		else
			tbl[key] = value
		end

		if opts.onChange then opts.onChange(value) end
	end

	return entry
end

 
local function slider(col, caption, tbl, key, min, max, suffix)
	local s = col:Add("MRPSlider")
	s:SetTall(MRP.S(ROW_H))
	s:SetLabel(caption)
	s:SetMin(min)
	s:SetMax(max)
	s:SetDecimals(0)
	s:SetSuffix(suffix or "")
	s:SetValue(tonumber(tbl[key]) or min)

	s.OnValueChanged = function(_, value) tbl[key] = math.floor(value) end

	return s
end

 
local function toggle(col, caption, tbl, key, help)
	local t = col:Add("MRPToggle")
	t:SetLabel(caption)

	if help then t:SetDescription(help) end

	t:SetChecked(tbl[key] ~= false)

	t.OnChange = function(_, value) tbl[key] = value end

	return t
end

 
local function button(col, caption, variant, icon, onClick)
	local b = col:Add("MRPButton")
	b:SetButtonSize("sm")
	b:SetLabel(caption)
	b:SetVariant(variant or "secondary")
	b:SetIcon(icon)
	b.DoClick = onClick

	return b
end

 
 
 
 
 
local function combo(col, caption, choices, current, onPick)
	local cap = col:Add("MRPLabel")
	cap:SetRole("Label")
	cap:SetText(caption)

	local box = col:Add("MRPComboBox")
	box:SetTall(MRP.S(ROW_H))
	box:SetPlaceholder(caption)

	for _, choice in ipairs(choices) do
		box:AddChoice(choice.label, choice.value, choice.value == current)
	end

	box.OnSelect = function(_, _, data) onPick(data) end

	return box
end

 
local function categoryChoices()
	local out = {}

	for _, cat in ipairs(draft.categories or {}) do
		out[#out + 1] = { value = cat.id, label = ("Permis %s %s"):format(cat.id, cat.name) }
	end

	return out
end

 
 
 

local function buildCategories(list, refresh)
	local intro = list:Add("MRPLabel")
	intro:SetRole("Small")
	intro:SetWrap(true)
	intro:SetAutoHeight(true)
	intro:SetText("Un type de permis = un examen : son code, ses parcours, " ..
		"sa ligne sur la carte. Sa lettre le désigne partout (B, A, C, H...). " ..
		"Le véhicule qui demande chaque type se choisit dans l'onglet Véhicules. " ..
		"Rien ne part avant « Enregistrer ».")

	for index, cat in ipairs(draft.categories or {}) do
		local col = block(list, "cat" .. index,
			("Permis %s %s"):format(cat.id ~= "" and cat.id or "?", cat.name),
			cat.enabled and nil or 0)

		 
		 
		 
		if cat._saved then
			note(col, ("Lettre : %s (fixe : les permis déjà obtenus y sont rattachés)."):format(cat.id))
		else
			field(col, "Lettre (une ou deux, fixe une fois enregistrée)", cat, "id",
				{ upper = true, placeholder = "H" })
		end
		field(col, "Nom affiché", cat, "name", { placeholder = "Voiture" })
		field(col, "Description", cat, "desc",
			{ placeholder = "Véhicules légers" })
		field(col, "Prix de l'inscription", cat, "price", { numeric = true })

		toggle(col, "Catégorie ouverte", cat, "enabled",
			"Décochée, personne ne peut passer cet examen.")

		button(col, "Retirer ce type de permis", "danger", "trash", function()
			MRP.Confirm("Retirer ce type de permis ?",
				"Ses questions et ses parcours partent à l'enregistrement. Les permis " ..
				"déjà obtenus restent en base : ils reviennent si le type est recréé " ..
				"avec la même lettre.",
				function()
					table.remove(draft.categories, index)

					refresh()
				end)
		end)
	end

	local add = list:Add("MRPButton")
	add:SetButtonSize("sm")
	add:SetLabel("Créer un type de permis")
	add:SetIcon("plus")

	add.DoClick = function()
		if #draft.categories >= CFG.MaxCategories then
			return MRP.Notify(("%d types de permis au plus."):format(CFG.MaxCategories), "warning")
		end

		table.insert(draft.categories, blankCategory())

		opened["cat" .. #draft.categories] = true

		refresh()
	end
end

 
 
 
 
 
 
 
 

local function buildQuestion(list, question, index, refresh)
	local summary = MRP.Cut(question.txt, 52)

	local col = block(list, "q" .. index, ("%d. %s"):format(index, summary),
		#question.answers)

	note(col, categoryName(question.cat) ..
		(question.enabled and "" or " - désactivée"), "Caption")

	combo(col, "Catégorie de permis", categoryChoices(), question.cat, function(data)
		question.cat = data

		refresh()
	end)

	field(col, "Question", question, "txt", { onChange = function() end })
	field(col, "Illustration (adresse http, facultative)", question, "img",
		{ placeholder = "https://…/panneau.png" })

	note(col, "Réponses : laissez vide celles dont vous n'avez pas besoin.", "Label")

	for slot = 1, CFG.MaxAnswers do
		local entry = col:Add("MRPTextEntry")
		entry:SetPlaceholder(("Réponse %d"):format(slot))
		entry:SetValue(question.answers[slot] or "")

		entry.OnValueChange = function(_, value)
			question.answers[slot] = value
		end

		entry.OnLoseFocus = function()
			 
			 
			 
			local right = question.answers[question.ok]
			local kept = {}

			for i = 1, CFG.MaxAnswers do
				local text = question.answers[i]

				if text and text ~= "" then kept[#kept + 1] = text end
			end

			question.answers = kept
			question.ok = 1

			for i, text in ipairs(kept) do
				if text == right then question.ok = i break end
			end

			refresh()
		end
	end

	local choices = {}

	for slot, answer in ipairs(question.answers) do
		if answer ~= "" then
			choices[#choices + 1] = { value = slot,
				label = ("%d. %s"):format(slot, MRP.Cut(answer, 40)) }
		end
	end

	if #choices == 0 then
		note(col, "Écrivez au moins deux réponses pour pouvoir désigner la bonne.",
			"Small", MRP.Color.Warning)
	else
		combo(col, "La bonne réponse", choices, question.ok, function(data)
			question.ok = data

			refresh()
		end)
	end

	toggle(col, "Question posée aux candidats", question, "enabled")

	button(col, "Supprimer la question", "danger", "trash", function()
		table.remove(draft.questions, index)

		refresh()
	end)
end

local function buildQuestions(list, refresh)
	if #(draft.categories or {}) == 0 then
		local empty = list:Add("MRPEmptyState")
		empty:SetIcon("license")
		empty:SetTitle("Aucune catégorie")
		empty:SetDescription("Créez d'abord une catégorie de permis.")

		return
	end

	local intro = list:Add("MRPLabel")
	intro:SetRole("Small")
	intro:SetWrap(true)
	intro:SetAutoHeight(true)
	intro:SetText("Les questions sont tirées au hasard au début de chaque examen, " ..
		"et l'ordre des réponses est mélangé à chaque tirage.")

	for index, question in ipairs(draft.questions or {}) do
		buildQuestion(list, question, index, refresh)
	end

	local add = list:Add("MRPButton")
	add:SetButtonSize("sm")
	add:SetLabel("Ajouter une question")
	add:SetIcon("plus")

	add.DoClick = function()
		if #draft.questions >= CFG.MaxQuestions then
			return MRP.Notify("Trop de questions.", "warning")
		end

		table.insert(draft.questions, blankQuestion(firstCategory()))

		opened["q" .. #draft.questions] = true

		refresh()
	end
end

 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 
function MRP_Permis.AskPick(kind, courseIndex, pointIndex, origin, dir, draftZone, yaw)
	pending = { kind = kind, course = courseIndex, point = pointIndex or 0,
		draft = draftZone }

	net.Start("mrp_permis.Pick")
		MRP.Net.WriteString(kind, 16)
		net.WriteBool(origin ~= nil)

		if origin then
			net.WriteFloat(origin.x)
			net.WriteFloat(origin.y)
			net.WriteFloat(origin.z)
			net.WriteFloat(dir.x)
			net.WriteFloat(dir.y)
			net.WriteFloat(dir.z)
			net.WriteFloat(yaw or dir:Angle().yaw)
		end
	net.SendToServer()
end

local function askPick(kind, courseIndex, pointIndex)
	MRP_Permis.AskPick(kind, courseIndex, pointIndex)
end

 
function MRP_Permis.DraftCourse(index)
	return (draft and draft.courses or {})[index]
end

 
 
 
 
 
 
function MRP_Permis.DraftZoneAt(courseIndex, pos)
	local course = MRP_Permis.DraftCourse(courseIndex)

	if not course then return nil end

	local best, bestDist

	for i, point in ipairs(course.points or {}) do
		local dist = pos:Distance(Vector(point.px, point.py, point.pz))

		if dist <= (point.radius or 160) and (not bestDist or dist < bestDist) then
			best, bestDist = i, dist
		end
	end

	return best
end

 
function MRP_Permis.DraftRemoveZone(courseIndex, zoneIndex)
	local course = MRP_Permis.DraftCourse(courseIndex)

	if not course or not course.points[zoneIndex] then return false end

	table.remove(course.points, zoneIndex)

	if IsValid(editor) and editor.Refresh then editor.Refresh() end

	return true
end

 
 
 
 
 
 
 
local function buildCourse(list, course, index, refresh)
	local col = block(list, "c" .. index, course.name, #course.points)

	local problem = MRP_Permis.CourseProblem(course)

	if problem then
		note(col, "Injouable : " .. problem, "Small", MRP.Color.Warning)
	end

	combo(col, "Catégorie de permis", categoryChoices(), course.cat, function(data)
		course.cat = data

		refresh()
	end)

	field(col, "Nom du parcours", course, "name")

	 
	 
	combo(col, "Véhicule d'examen", MRP_Permis.VehicleList(), course.vehicle,
		function(data) course.vehicle = data end)

	slider(col, "Fautes tolérées", course, "maxfaults", 1, CFG.MaxFaults, "")

	 
	 
	combo(col, "Couleur des zones", MRP_Permis.Tints,
		MRP_Permis.CleanTint(course.tint), function(data)
		course.tint = data

		refresh()
	end)

	slider(col, "Sens du véhicule au départ", course, "syaw", -180, 180, "°")

	note(col, ("%d zone(s) posée(s)%s"):format(#course.points,
		course.hasstart and "" or " - départ à poser"), "Label")

	button(col, "Ouvrir l'éditeur", "primary", "pin", function()
		if not MRP_Permis.StartFly then
			return MRP.Notify("Mode éditeur indisponible.", "danger")
		end

		 
		 
		 
		MRP_Permis.StartFly(index)
	end)

	toggle(col, "Parcours ouvert aux candidats", course, "enabled")

	button(col, "Supprimer le parcours", "danger", "trash", function()
		MRP.Confirm("Supprimer le parcours ?", "Ses zones partiront avec lui.",
			function()
				table.remove(draft.courses, index)

				refresh()
			end)
	end)
end

local function buildCourses(list, refresh)
	local intro = list:Add("MRPLabel")
	intro:SetRole("Small")
	intro:SetWrap(true)
	intro:SetAutoHeight(true)
	intro:SetText("Les parcours appartiennent à la map en cours. " ..
		"Posez d'abord le départ, puis les zones dans l'ordre où elles " ..
		"doivent être franchies : la limite de vitesse d'une zone vaut pour " ..
		"le trajet qui y mène.")

	if #(draft.categories or {}) == 0 then
		local empty = list:Add("MRPEmptyState")
		empty:SetIcon("license")
		empty:SetTitle("Aucune catégorie")
		empty:SetDescription("Créez d'abord une catégorie de permis.")

		return
	end

	for index, course in ipairs(draft.courses or {}) do
		buildCourse(list, course, index, refresh)
	end

	local add = list:Add("MRPButton")
	add:SetButtonSize("sm")
	add:SetLabel("Ajouter un parcours")
	add:SetIcon("plus")

	add.DoClick = function()
		if #draft.courses >= CFG.MaxCourses then
			return MRP.Notify("Trop de parcours sur cette map.", "warning")
		end

		table.insert(draft.courses, blankCourse(firstCategory()))

		opened["c" .. #draft.courses] = true

		refresh()
	end
end

 
 
 

local function buildComputers(list, refresh)
	local intro = list:Add("MRPLabel")
	intro:SetRole("Small")
	intro:SetWrap(true)
	intro:SetAutoHeight(true)
	intro:SetText("L'ordinateur où les candidats passent le code. " ..
		"Il se pose et se retire tout de suite, sans passer par Enregistrer.")

	for _, pc in ipairs(computers) do
		local item = list:Add("MRPListItem")
		item:SetLabel(("Ordinateur #%d"):format(pc.id))
		item:SetIcon("license")

		 
		 
		local ply = LocalPlayer()

		if IsValid(ply) then
			local dist = ply:GetPos():Distance(Vector(pc.px, pc.py, pc.pz))

			item:SetMeta(("à %d m"):format(math.floor(dist * 0.01905)))
		end

		item.DoClick = function()
			MRP.Menu({
				{ label = "Retirer", icon = "trash", variant = "danger",
				  onClick = function()
					net.Start("mrp_permis.PC")
						net.WriteBool(false)
						net.WriteUInt(pc.id, 16)
					net.SendToServer()
				  end },
			})
		end
	end

	if #computers == 0 then
		local empty = list:Add("MRPEmptyState")
		empty:SetIcon("license")
		empty:SetTitle("Aucun ordinateur")
		empty:SetDescription("Sans ordinateur, personne ne peut passer le code.")
	end

	local add = list:Add("MRPButton")
	add:SetButtonSize("sm")
	add:SetLabel("Poser un ordinateur là où je vise")
	add:SetIcon("plus")

	add.DoClick = function()
		net.Start("mrp_permis.PC")
			net.WriteBool(true)
			net.WriteUInt(0, 16)
		net.SendToServer()
	end
end

 
 
 
 
 
 
 
 

local vehicles           
local vehFilter = ""
local kindRules, vehRules    

 
local function pairsOf(key)
	local out = {}

	for _, row in ipairs(MRP.Settings.Get("mrp_permis", key) or {}) do
		if istable(row) and isstring(row.key) then out[row.key] = row.value end
	end

	return out
end

local function pushRules(key, map)
	local rows = {}

	for k, v in SortedPairs(map) do rows[#rows + 1] = { key = k, value = v } end

	MRP.Settings.Push("mrp_permis", key, rows, function(ok, why)
		if not ok then MRP.Notify("Permis par véhicule : " .. tostring(why or "refusé"), "warning") end
	end)
end

 
local function draftHas(id)
	for _, cat in ipairs(draft.categories or {}) do
		if cat.id == id then return cat end
	end
end

 
local function kindValue(kind)
	local raw = kindRules[kind]

	if raw == nil then
		for _, k in ipairs((MRP_Permis.Config and MRP_Permis.Config.VehicleKinds or {})) do
			if k.id == kind then raw = k.default end
		end
	end

	local rule = MRP_Permis.RuleValue(raw)

	return rule and rule or "-"
end

 
local function ruleText(value)
	if value == "-" or not value then return "aucun permis" end
	if not draftHas(value) then return ("aucun (permis %s absent)"):format(value) end

	return "permis " .. value
end

local function typeChoices()
	local out = {}

	for _, cat in ipairs(draft.categories or {}) do
		if cat.id ~= "" then
			out[#out + 1] = { value = cat.id, label = ("Permis %s - %s"):format(cat.id, cat.name) }
		end
	end

	out[#out + 1] = { value = "-", label = "Aucun permis" }

	return out
end

 
local function pickRow(col, title, sub, choices, current, onPick, locked)
	local row = col:Add("Panel")
	row:SetTall(MRP.S(sub and (ROW_H + 14) or ROW_H))

	local name = vgui.Create("MRPLabel", row)
	name:SetRole("Body")
	name:SetText(title)

	local small

	if sub then
		small = vgui.Create("MRPLabel", row)
		small:SetRole("Small")
		small:SetColor(MRP.Color.TextMuted)
		small:SetText(sub)
	end

	local box = vgui.Create("MRPComboBox", row)

	for _, choice in ipairs(choices) do
		box:AddChoice(choice.label, choice.value, choice.value == current)
	end

	if locked then box:SetEnabled(false) end

	box.OnSelect = function(_, _, data) onPick(data) end

	row.PerformLayout = function(_, w, h)
		local cw = math.floor(w * 0.42)
		local gap = MRP.S(MRP.Space.SM)

		box:SetSize(cw, MRP.S(ROW_H))
		box:SetPos(w - cw, math.floor((h - box:GetTall()) / 2))

		if small then
			name:SetPos(0, 0)
			name:SetSize(w - cw - gap, math.floor(h * 0.56))
			small:SetPos(0, math.floor(h * 0.52))
			small:SetSize(w - cw - gap, math.floor(h * 0.48))
		else
			name:SetPos(0, 0)
			name:SetSize(w - cw - gap, h)
		end
	end

	return row
end

local function buildVehicles(list, refresh)
	if not vehicles then
		local wait = list:Add("MRPEmptyState")
		wait:SetIcon("key")
		wait:SetTitle("Chargement des véhicules...")
		wait:SetDescription("La liste vient du serveur.")

		return
	end

	kindRules = kindRules or pairsOf("kind_cats")
	vehRules = vehRules or pairsOf("vehicle_cats")

	note(list, "Chaque famille de véhicules demande un permis par défaut, et chaque " ..
		"véhicule peut en demander un autre, ou aucun. Les choix s'appliquent tout " ..
		"de suite, sans « Enregistrer ». Un type de permis absent (onglet Types de " ..
		"permis) ne se demande pas.")

	 
	if opened.veh_kinds == nil then opened.veh_kinds = true end

	local col = block(list, "veh_kinds", "Par défaut, selon la famille")

	local choices = typeChoices()

	for _, k in ipairs((MRP_Permis.Config and MRP_Permis.Config.VehicleKinds or {})) do
		pickRow(col, k.label, nil, choices, kindValue(k.id), function(value)
			kindRules[k.id] = value
			pushRules("kind_cats", kindRules)
			timer.Simple(0, refresh)
		end)
	end

	 
	local search = list:Add("MRPTextEntry")
	search:SetTall(MRP.S(ROW_H))
	search:SetPlaceholder("Chercher un véhicule (nom, classe, concession)")
	search:SetValue(vehFilter)
	search.OnEnter = function(self) vehFilter = self:GetValue() refresh() end
	search.OnLoseFocus = function(self)
		if self:GetValue() ~= vehFilter then vehFilter = self:GetValue() refresh() end
	end

	local filter = string.lower(string.Trim(vehFilter or ""))

	 
	for _, k in ipairs((MRP_Permis.Config and MRP_Permis.Config.VehicleKinds or {})) do
		local rows = {}

		for _, v in ipairs(vehicles) do
			if v.kind == k.id then
				local hay = string.lower(v.name .. " " .. v.class .. " " .. (v.src or ""))

				if filter == "" or string.find(hay, filter, 1, true) then rows[#rows + 1] = v end
			end
		end

		if #rows > 0 then
			local key = "veh_" .. k.id
			local group, box = block(list, key, k.label, #rows)

			if filter ~= "" then box:SetExpanded(true, true) end

			local auto = kindValue(k.id)
			local autoLabel = "Comme la famille : " .. ruleText(auto)

			for _, v in ipairs(rows) do
				local current = vehRules[v.class]
				local rule = MRP_Permis.RuleValue(current)
				local value = current == nil and "" or (rule and rule or "-")

				local opts = { { value = "", label = autoLabel } }

				for _, c in ipairs(choices) do opts[#opts + 1] = c end

				local sub = v.class .. (v.src and (" - " .. v.src) or "")

				if v.exempt then
					pickRow(group, v.name, sub, { { value = "", label = "Aucun (dispensé par son addon)" } }, "", function() end, true)
				else
					pickRow(group, v.name, sub, opts, value, function(picked)
						vehRules[v.class] = picked ~= "" and picked or nil
						pushRules("vehicle_cats", vehRules)
					end)
				end
			end
		end
	end
end

net.Receive("mrp_permis.Vehicles", function()
	local data = MRP.Net.ReadTable(64000)

	vehicles = istable(data) and istable(data.vehicles) and data.vehicles or {}

	if IsValid(editor) and editor.Refresh and editor.Tabs:GetActiveTab() == "veh" then editor.Refresh() end
end)

 
 
 
 
 
 
 

local holders = {}

 
local function deliver(give, sid, catID, what)
	net.Start("mrp_permis.Deliver")
		net.WriteBool(give)
		MRP.Net.WriteString(sid, 32)
		MRP.Net.WriteString(catID, 8)
		MRP.Net.WriteString(what or "license", 16)
	net.SendToServer()
end

local function buildHolders(list, refresh)
	local intro = list:Add("MRPLabel")
	intro:SetRole("Small")
	intro:SetWrap(true)
	intro:SetAutoHeight(true)
	intro:SetText("Les joueurs connectés et ce qu'ils ont obtenu. " ..
		"Cliquez sur une ligne pour délivrer ou retirer un permis. " ..
		"Délivrer donne aussi le code, sans quoi le dossier serait incohérent.")

	local refreshBtn = list:Add("MRPButton")
	refreshBtn:SetButtonSize("sm")
	refreshBtn:SetLabel("Actualiser la liste")
	refreshBtn:SetVariant("ghost")
	refreshBtn:SetIcon("refresh")

	refreshBtn.DoClick = function()
		net.Start("mrp_permis.Holders")
		net.SendToServer()
	end

	if #holders == 0 then
		local empty = list:Add("MRPEmptyState")
		empty:SetIcon("users")
		empty:SetTitle("Personne")
		empty:SetDescription("Aucun joueur connecté, ou la liste n'est pas " ..
			"encore arrivée.")

		return
	end

	for _, row in ipairs(holders) do
		local col = block(list, "h" .. row.sid, row.nick)

		note(col, row.sid .. (row.job ~= "" and (" - " .. row.job) or ""), "Caption")

		 
		 
		 
		if row.points or (row.susp or 0) > 0 then
			local susp = (row.susp or 0) > 0
			local item = col:Add("MRPListItem")
			item:SetLabel(row.points and ("Points : %d / %d"):format(row.points, row.max or row.points)
				or "Permis")
			item:SetIcon(susp and "lock" or "star")
			item:SetMeta(susp and ("Suspendu, encore %s"):format(MRP_Permis.Duration(row.susp * 60))
				or "Permis valide")
			item:SetMetaColor(susp and MRP.Color.Danger or MRP.Color.Success)

			item.DoClick = function()
				MRP.Menu({
					{ label = "Rendre tous les points", icon = "refresh",
					  enabled = row.points ~= nil and row.points < (row.max or 0),
					  onClick = function() deliver(true, row.sid, "", "points") end },
					{ label = "Lever la suspension", icon = "unlock",
					  enabled = susp,
					  onClick = function() deliver(true, row.sid, "", "susp") end },
				})
			end
		end

		for _, cat in ipairs(row.cats or {}) do
			local state = cat.got
				and ("Permis obtenu le " .. os.date("%d/%m/%Y", cat.at))
				or (cat.code and "Code obtenu, conduite à passer" or "Rien obtenu")

			local item = col:Add("MRPListItem")
			item:SetLabel(("Permis %s %s"):format(cat.id, cat.name))
			item:SetIcon(cat.got and "check" or "license")
			item:SetMeta(state)
			item:SetMetaColor(cat.got and MRP.Color.Success
				or (cat.code and MRP.Color.Warning or MRP.Color.TextMuted))

			item.DoClick = function()
				MRP.Menu({
					{ label = "Donner le code " .. cat.id, icon = "edit",
					  enabled = not cat.code,
					  onClick = function() deliver(true, row.sid, cat.id, "code") end },
					{ label = "Retirer le code " .. cat.id, icon = "close",
					  variant = "danger", enabled = cat.code,
					  onClick = function()
						MRP.Confirm("Retirer le code ?",
							"Le permis part avec : sans code, l'épreuve de " ..
							"conduite ne peut plus se repasser.", function()
							deliver(false, row.sid, cat.id, "code")
						end)
					  end },
					{ separator = true },
					{ label = "Délivrer le permis " .. cat.id, icon = "check",
					  enabled = not cat.got,
					  onClick = function() deliver(true, row.sid, cat.id, "license") end },
					{ label = "Retirer le permis " .. cat.id, icon = "trash",
					  variant = "danger", enabled = cat.got,
					  onClick = function() deliver(false, row.sid, cat.id, "license") end },
				})
			end
		end
	end
end

net.Receive("mrp_permis.Holders", function()
	local data = MRP.Net.ReadTable(32000)

	if not istable(data) then return end

	holders = data.players or {}

	if IsValid(editor) and editor.Refresh then editor.Refresh() end
end)

 
 
 

 
 
 
 
 
 
function MRP_Permis.OpenEditor(keep, tab)
	if IsValid(editor) then editor:Close() end

	 
	 
	kindRules, vehRules, vehicles = nil, nil, nil

	draft = draft or { categories = {}, questions = {}, courses = {} }

	editor = vgui.Create("MRPFrame")
	editor:SetTitle("Auto-école")
	editor:SetSubtitle("Chargement…")
	editor:SetIcon("edit")
	editor:SetResponsiveSize(0.58, 0.78, 760, 600, 1160, 980)
	editor:Open()

	editor.Tabs = vgui.Create("MRPTabs", editor.Body)
	editor.Tabs:Dock(TOP)
	editor.Tabs:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	editor.Tabs:AddTab("cats", "Types de permis", "license")
	editor.Tabs:AddTab("veh", "Véhicules", "key")
	editor.Tabs:AddTab("code", "Code", "edit")
	editor.Tabs:AddTab("drive", "Parcours", "pin")
	editor.Tabs:AddTab("pc", "Ordinateurs", "home")
	editor.Tabs:AddTab("who", "Titulaires", "users")
	editor.Tabs:SetMemory("mrp_permis.editor")

	local footer = vgui.Create("MRPRow", editor.Body)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("right")
	footer:SetGap(MRP.Space.XS)

	local close = footer:Add("MRPButton")
	close:SetButtonSize("sm")
	close:SetLabel("Fermer")
	close:SetVariant("ghost")
	close:SizeToLabel()
	close.DoClick = function() editor:Close() end

	local save = footer:Add("MRPButton")
	save:SetButtonSize("sm")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel()

	save.DoClick = function()
		net.Start("mrp_permis.Save")

		if not MRP.Net.WriteTable(draft) then
			return MRP.Notify("Catalogue trop volumineux : retirez des questions.",
				"danger")
		end

		net.SendToServer()
	end

	local content = vgui.Create("MRPScrollPanel", editor.Body)
	content:Dock(FILL)
	content:SetItemSpacing(MRP.S(GAP))

	local refresh

	refresh = function()
		if not IsValid(content) then return end

		content:Clear()

		local tab = editor.Tabs:GetActiveTab()

		if tab == "cats" then
			buildCategories(content, refresh)
		elseif tab == "veh" then
			buildVehicles(content, refresh)
		elseif tab == "code" then
			buildQuestions(content, refresh)
		elseif tab == "drive" then
			buildCourses(content, refresh)
		elseif tab == "who" then
			buildHolders(content, refresh)
		else
			buildComputers(content, refresh)
		end
	end

	editor.Tabs.OnTabChanged = refresh
	editor.Refresh = refresh

	 
	 
	if keep then
		editor.Tabs:SetActiveTab("drive")
	elseif tab then
		editor.Tabs:SetActiveTab(tab)
	end

	refresh()

	if keep then
		editor:SetSubtitle(("brouillon en cours : %d question(s), %d parcours")
			:format(#draft.questions, #draft.courses))

		return
	end

	net.Start("mrp_permis.Fetch")
	net.SendToServer()

	net.Start("mrp_permis.Holders")
	net.SendToServer()

	net.Start("mrp_permis.Vehicles")
	net.SendToServer()
end

concommand.Add("mrp_permis_edit", function() MRP_Permis.OpenEditor() end)

 
 
 

net.Receive("mrp_permis.Data", function()
	local data = MRP.Net.ReadTable(60000)

	if not istable(data) then
		if IsValid(editor) then
			editor:SetSubtitle("Le serveur n'a rien envoyé : privilège refusé ?")
		end

		return
	end

	draft = {
		categories = data.categories or {},
		questions  = data.questions or {},
		courses    = data.courses or {},
	}

	 
	for _, cat in ipairs(draft.categories) do cat._saved = true end

	computers = data.computers or {}

	if not IsValid(editor) then return MRP_Permis.OpenEditor() end

	editor:SetSubtitle(("%s : %d question(s), %d parcours, %d ordinateur(s)")
		:format(data.map or "", #draft.questions, #draft.courses, #computers))

	if editor.Refresh then editor.Refresh() end
end)

 
 
 
 
 
 

net.Receive("mrp_permis.Pick", function()
	local kind = MRP.Net.ReadString(16)
	local x, y, z = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
	local pitch, yaw, roll = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()

	if not pending or pending.kind ~= kind then return end

	local course = (draft.courses or {})[pending.course]

	if not course then return end

	







	local ang = Angle(pitch, yaw, roll)
	local tuning = pending.draft

	if tuning then
		ang:RotateAroundAxis(ang:Up(), tuning.yaw or 0)
		ang:RotateAroundAxis(ang:Right(), tuning.pitch or 0)
	end

	if kind == "start" then
		course.sx, course.sy, course.sz = x, y, z

		 
		 
		course.syaw = math.Round(ang.y)
		course.hasstart = true

		MRP.Notify("Départ posé.", "success")
	else
		local point = course.points[pending.point]

		local radius = tuning and tuning.radius or 160

		if point then
			point.px, point.py, point.pz = x, y, z
			point.pitch, point.yaw, point.roll =
				math.Round(ang.p), math.Round(ang.y), math.Round(ang.r)

			if tuning then point.radius = radius end
			if tuning then point.stop = tuning.stop == true or nil end
			if tuning and tuning.speed then point.speed = tuning.speed end
			if tuning then point.cue = tuning.cue end

			MRP.Notify(("Zone %d repositionnée."):format(pending.point), "success")
		else
			 
			 
			course.points[#course.points + 1] = {
				px = x, py = y, pz = z,
				pitch = math.Round(ang.p), yaw = math.Round(ang.y), roll = math.Round(ang.r),
				radius = radius, speed = tuning and tuning.speed or 50, label = "",
				stop = tuning and tuning.stop == true or nil,
				cue = tuning and tuning.cue or nil,
			}

			MRP.Notify(("%s %d ajouté%s. N'oubliez pas d'enregistrer."):format(
				tuning and tuning.stop and "Stop" or "Zone", #course.points,
				tuning and tuning.stop and "" or "e"), "success")
		end
	end

	pending = nil

	if IsValid(editor) and editor.Refresh then editor.Refresh() end
end)

