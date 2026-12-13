-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_armory/cl_editor.lua













local A = MRP_Armory

 
 
 

 
local function jobList()
	local out = {}

	for index, team in pairs(RPExtraTeams or {}) do
		if team.command then
			local cp = GAMEMODE and GAMEMODE.CivilProtection and GAMEMODE.CivilProtection[index] == true
			out[#out + 1] = { command = team.command, name = team.name or team.command, cp = cp }
		end
	end

	table.sort(out, function(a, b)
		if a.cp ~= b.cp then return a.cp end
		return a.name < b.name
	end)

	return out
end

 
local function weaponList()
	local out = {}

	for _, swep in ipairs(weapons.GetList()) do
		local class = swep.ClassName

		 
		if class and not class:find("base") and (swep.Spawnable or class:find("^tfa_")) then
			out[#out + 1] = { class = class, name = A.WeaponName(class) }
		end
	end

	table.sort(out, function(a, b) return a.name < b.name end)

	return out
end

local function J() return MRP_JobRanks and MRP_JobRanks.Echelle and MRP_JobRanks or nil end

 
local function gradeScale(cmd)
	return J() and J().EchelleDuMetier(cmd) or nil
end

 
 
 
 
local function gradeJobs(jobs)
	local seen, out = {}, {}

	local function add(cmd)
		cmd = string.lower(cmd or "")
		if A.Alias[cmd] then cmd = A.Alias[cmd].as end
		if cmd ~= "" and not seen[cmd] and gradeScale(cmd) then
			seen[cmd] = true
			out[#out + 1] = cmd
		end
	end

	if #jobs > 0 then
		for _, cmd in ipairs(jobs) do add(cmd) end
	else
		for index, team in pairs(RPExtraTeams or {}) do
			local cmd = team.command and string.lower(team.command)
			local cp = GAMEMODE and GAMEMODE.CivilProtection and GAMEMODE.CivilProtection[index] == true

			if cp and cmd and not A.Alias[cmd] then add(cmd) end
		end
	end

	table.sort(out, function(a, b) return gradeScale(a).id < gradeScale(b).id end)

	return out
end

local function slug(name)
	local s = MRP.Fold and MRP.Fold(name or "") or string.lower(name or "")

	s = s:gsub("[^a-z0-9]+", "_"):gsub("^[_0-9]+", ""):gsub("_+$", "")

	return s:sub(1, 24)
end

local function blank()
	return {
		id = "", class = "", name = "Nouvelle arme", stock = 4, ammo = 60, weight = 1,
		heavy = false, gear = false, issue = false, jobs = {}, rank = 0, ranks = {}, kits = {}, cooldown = 0, sort = (#A.Catalog() + 1) * 10,
	}
end

 
 
 

local function buildForm(list, draft, isNew, onEdit)
	local fields = {}

	local function title(text)
		local label = list:Add("MRPSectionTitle")
		label:SetText(text)
		label:SetTall(MRP.S(22))
		return label
	end

	local function help(text)
		local label = list:Add("MRPLabel")
		label:SetRole("Small")
		label:SetColor(MRP.Color.TextMuted)
		label:SetWrap(true)
		label:SetAutoHeight(true)
		label:SetText(text)
		return label
	end

	local function entry(label, value, placeholder)
		if label then title(label) end

		local e = list:Add("MRPTextEntry")
		e:SetPlaceholder(placeholder or "")
		e:SetValue(value ~= nil and tostring(value) or "")
		e.OnChange = function() onEdit() end

		return e
	end

	local function numberRow(label, captions, values)
		title(label)

		local row = list:Add("Panel")
		row:SetTall(MRP.S(22) + MRP.S(54))

		local entries = {}

		for i, caption in ipairs(captions) do
			local cap = vgui.Create("MRPLabel", row)
			cap:SetRole("Caption")
			cap:SetColor(MRP.Color.TextSoft)
			cap:SetText(caption)

			local e = vgui.Create("MRPTextEntry", row)
			e:SetValue(tostring(values[i] or 0))
			e.OnChange = function() onEdit() end

			entries[i] = { cap = cap, entry = e }
		end

		row.PerformLayout = function(_, w)
			local gap = MRP.S(MRP.Space.SM)
			local cw = (w - gap * (#entries - 1)) / #entries

			for i, pair in ipairs(entries) do
				local x = (i - 1) * (cw + gap)
				pair.cap:SetPos(x, 0)
				pair.cap:SetSize(cw, MRP.S(20))
				pair.entry:SetPos(x, MRP.S(22))
				pair.entry:SetSize(cw, MRP.S(54))
			end
		end

		return entries
	end

	 
	title("Arme")

	fields.class = list:Add("MRPComboBox")
	fields.class:SetTall(MRP.S(54))

	for _, w in ipairs(weaponList()) do
		fields.class:AddChoice(("%s  (%s)"):format(w.name, w.class), w.class, w.class == draft.class)
	end

	fields.classFree = entry(nil, draft.class, "… ou saisir une classe : tfa_ins2_…")

	local preview = list:Add("MRPArmoryWeaponView")
	preview:SetTall(MRP.S(170))
	preview.ShouldSpin = function() return true end

	local function currentClass()
		local typed = string.Trim(fields.classFree:GetValue())
		return typed ~= "" and typed or ""
	end

	local function framePreview()
		preview:SetWeapon(currentClass())
	end

	fields.class.OnSelect = function(_, _, class)
		fields.classFree:SetValue(class)

		 
		if not fields.nameTouched then
			fields.name:SetValue(A.WeaponName(class))
			if isNew and not fields.idTouched then fields.id:SetValue(slug(A.WeaponName(class))) end
		end

		framePreview()
		onEdit()
	end

	fields.classFree.OnLoseFocus = function() framePreview() end
	fields.classFree.OnEnter = function() framePreview() end

	 
	fields.name = entry("Nom affiché", draft.name, "HK416C")
	fields.name.OnChange = function()
		fields.nameTouched = true
		if isNew and not fields.idTouched then fields.id:SetValue(slug(fields.name:GetValue())) end
		onEdit()
	end

	title("Identifiant")
	fields.id = list:Add("MRPTextEntry")
	fields.id:SetValue(draft.id)
	fields.id:SetPlaceholder("hk416")

	if isNew then
		help("Une lettre, puis lettres minuscules, chiffres et _. Il ne changera plus.")
		fields.id.OnChange = function() fields.idTouched = true onEdit() end
	else
		fields.id:SetEnabled(false)
	end

	 
	local nums = numberRow("Dotation", { "Stock plein", "Munitions", "Place en caisse", "Délai (s)", "Ordre" },
		{ draft.stock, draft.ammo, draft.weight, draft.cooldown or 0, draft.sort })

	help("Le stock est commun à toutes les armureries. Les munitions sont données avec l'arme et remises à ce niveau au ravitaillement. " ..
		"La place compte dans une caisse de braquage (4 par défaut) : une arme lourde en prend 2 ou 3. " ..
		"Le délai bloque l'article après chaque retour (le drone : stock 1 et 600 s, un seul pour toute l'unité).")

	fields.gear = list:Add("MRPToggle")
	fields.gear:SetLabel("Équipement")
	fields.gear:SetDescription("Bélier, détecteur, drone : ne compte pas dans les armes prêtées à la fois, et ne se vole pas.")
	fields.gear:SetChecked(draft.gear == true, true)
	fields.gear.OnChange = function() onEdit() end

	fields.issue = list:Add("MRPToggle")
	fields.issue:SetLabel("Remise à la prise de service")
	fields.issue:SetDescription("L'arme de poing : donnée d'office en prenant son service, montée pour le grade, reprise à la fin. Ne se sort pas au guichet.")
	fields.issue:SetChecked(draft.issue == true, true)
	fields.issue.OnChange = function() onEdit() end

	 
	fields.heavy = list:Add("MRPToggle")
	fields.heavy:SetLabel("Arme lourde")
	fields.heavy:SetDescription("Ne sort qu'en code rouge, sauf pour les métiers armés lourds en permanence (réglage de l'onglet).")
	fields.heavy:SetChecked(draft.heavy, true)
	fields.heavy.OnChange = function() onEdit() end

	title("Réservée à certains métiers")
	help("Aucune case cochée : toute la police.")

	fields.jobs = {}
	for _, cmd in ipairs(draft.jobs or {}) do fields.jobs[cmd] = true end

	local jobsBox = list:Add("MRPCategory")
	jobsBox:SetTitle("Métiers")
	jobsBox:SetCount(table.Count(fields.jobs))
	jobsBox:SetExpanded(table.Count(fields.jobs) > 0, true)

	local jobsStack = jobsBox:Add("MRPColumn")
	jobsStack:SetGap(MRP.Space.XXS)

	local rebuildGrades

	for _, job in ipairs(jobList()) do
		local check = jobsStack:Add("MRPCheckBox")
		check:SetLabel(job.cp and job.name or (job.name .. " (hors police)"))
		check:SetChecked(fields.jobs[job.command] == true, true)
		check.OnChange = function(_, state)
			fields.jobs[job.command] = state or nil
			jobsBox:SetCount(table.Count(fields.jobs))
			onEdit()
			if rebuildGrades then rebuildGrades() end
		end
	end

	 
	








	local grades = { ranks = {}, kits = {} }

	local function initGrades()
		for cmd, ref in pairs(draft.ranks or {}) do
			local scale = gradeScale(cmd)
			grades.ranks[cmd] = scale and J().Ref(scale.id, ref) or tonumber(ref) or 0
		end

		for cmd, steps in pairs(draft.kits or {}) do
			local scale = gradeScale(cmd)
			grades.kits[cmd] = {}

			for _, st in ipairs(steps) do
				grades.kits[cmd][st.a] = scale and J().Ref(scale.id, st.r) or st.r
			end
		end

		 
		if (tonumber(draft.rank) or 0) > 0 then
			for _, cmd in ipairs(gradeJobs(draft.jobs or {})) do
				if grades.ranks[cmd] == nil then
					local scale = gradeScale(cmd)
					grades.ranks[cmd] = scale and J().Ref(scale.id, draft.rank) or draft.rank
				end
			end
		end
	end

	if J() then initGrades() end

	title("Grades")
	help("Pour chaque métier : le grade à partir duquel il sort l'arme, puis les accessoires que chaque grade débloque. " ..
		"Le policier choisit ensuite lui-même ce qu'il monte, dans l'onglet Accessoires de l'armurerie. " ..
		"Le Motard suit la grille du Policier (sans arme longue) ; le Commandant du SWAT a tout.")

	local gradesBox = list:Add("MRPColumn")
	gradesBox:SetGap(MRP.Space.XS)

	local function gradeCombo(parent, scale, value, noneLabel, onPick)
		local cb = vgui.Create("MRPComboBox", parent)
		cb:SetTall(MRP.S(40))
		cb:AddChoice(noneLabel, 0, not value or value == 0)

		for pos, r in ipairs(scale.rangs) do
			cb:AddChoice(("%d. %s"):format(pos, r.nom), r.uid, r.uid == value)
		end

		cb.OnSelect = function(_, _, data)
			onPick(tonumber(data) or 0)
			onEdit()
		end

		return cb
	end

	local function labeledRow(parent, text, scale, value, noneLabel, onPick)
		local row = parent:Add("Panel")
		row:SetTall(MRP.S(44))

		local label = vgui.Create("MRPLabel", row)
		label:SetText(text)

		local cb = gradeCombo(row, scale, value, noneLabel, onPick)

		row.PerformLayout = function(_, w, h)
			local cw = math.min(MRP.S(300), w * 0.5)

			label:SetPos(0, 0)
			label:SetSize(w - cw - MRP.S(MRP.Space.SM), h)
			cb:SetPos(w - cw, MRP.S(2))
			cb:SetSize(cw, h - MRP.S(4))
		end

		return row
	end

	local function countKit(cmd)
		local n = 0
		for _, uid in pairs(grades.kits[cmd] or {}) do if (tonumber(uid) or 0) > 0 then n = n + 1 end end
		return n
	end

	 
	 
	local function fillKit(box, cmd, scale)
		local stack = box:Add("MRPColumn")
		stack:SetGap(MRP.Space.XXS)

		local class = currentClass()
		local slots = MRP.Weapon and MRP.Weapon.Slots and MRP.Weapon.Slots(class) or {}

		if #slots == 0 then
			local none = stack:Add("MRPLabel")
			none:SetColor(MRP.Color.TextMuted)
			none:SetText("Cette arme n'a pas d'accessoires TFA.")
			return
		end

		grades.kits[cmd] = grades.kits[cmd] or {}

		for _, slot in ipairs(slots) do
			local head = stack:Add("MRPLabel")
			head:SetRole("Label")
			head:SetUppercase(true)
			head:SetColor(MRP.Color.TextMuted)
			head:SetText(MRP.Weapon.SlotLabel(class, slot))

			for _, att in ipairs(slot.atts) do
				local info = MRP.Weapon.AttInfo(att)

				labeledRow(stack, info and info.name or att, scale, grades.kits[cmd][att], "Jamais", function(uid)
					grades.kits[cmd][att] = uid > 0 and uid or nil
					box:SetCount(countKit(cmd))
				end)
			end
		end
	end

	function rebuildGrades()
		gradesBox:Clear()

		if not J() then
			local none = gradesBox:Add("MRPLabel")
			none:SetColor(MRP.Color.Warning)
			none:SetText("Échelles de grades indisponibles (mrp_jobranks).")
			return
		end

		local jobs = {}
		for cmd in pairs(fields.jobs) do jobs[#jobs + 1] = cmd end

		local cmds = gradeJobs(jobs)

		if #cmds == 0 then
			local none = gradesBox:Add("MRPLabel")
			none:SetColor(MRP.Color.TextMuted)
			none:SetWrap(true)
			none:SetAutoHeight(true)
			none:SetText("Aucun des métiers cochés n'a d'échelle de grades.")
			return
		end

		for _, cmd in ipairs(cmds) do
			local scale = gradeScale(cmd)

			local head = gradesBox:Add("MRPSectionTitle")
			head:SetText(scale.nom)
			head:SetTall(MRP.S(26))

			labeledRow(gradesBox, "Sort l'arme à partir de", scale, grades.ranks[cmd], "Tous les grades", function(uid)
				grades.ranks[cmd] = uid
			end)

			local box = gradesBox:Add("MRPCategory")
			box:SetTitle("Accessoires par grade")
			box:SetCount(countKit(cmd))
			box:SetExpanded(false, true)

			local built = false

			box.OnToggled = function(_, open)
				if open and not built then
					built = true
					fillKit(box, cmd, scale)
				end
			end
		end
	end

	rebuildGrades()

	 
	local basePreview = framePreview
	framePreview = function()
		basePreview()

		if fields.lastClass ~= currentClass() then
			fields.lastClass = currentClass()
			rebuildGrades()
		end
	end

	fields.lastClass = currentClass()

	framePreview()

	return function()
		local jobs = {}
		for cmd in pairs(fields.jobs) do jobs[#jobs + 1] = cmd end
		table.sort(jobs)

		local function n(e) return tonumber(e:GetValue()) or 0 end

		 
		local class = currentClass()
		local accepted, any = {}, false

		for _, slot in ipairs(MRP.Weapon and MRP.Weapon.Slots and MRP.Weapon.Slots(class) or {}) do
			for _, att in ipairs(slot.atts) do accepted[att] = true any = true end
		end

		local ranks = {}
		for cmd, uid in pairs(grades.ranks) do
			if (tonumber(uid) or 0) > 0 then ranks[cmd] = uid end
		end

		local kits = {}
		for cmd, byAtt in pairs(grades.kits) do
			local steps = {}

			for att, uid in SortedPairs(byAtt) do
				if (tonumber(uid) or 0) > 0 and (accepted[att] or not any) then
					local info = MRP.Weapon and MRP.Weapon.AttInfo and MRP.Weapon.AttInfo(att)
					steps[#steps + 1] = { r = uid, a = att, n = info and info.name or att }
				end
			end

			if #steps > 0 then kits[cmd] = steps end
		end

		return {
			id = fields.id:GetValue(),
			class = currentClass(),
			name = fields.name:GetValue(),
			stock = n(nums[1].entry), ammo = n(nums[2].entry), weight = n(nums[3].entry),
			cooldown = n(nums[4].entry), sort = n(nums[5].entry),
			heavy = fields.heavy:GetChecked(),
			gear = fields.gear:GetChecked(),
			issue = fields.issue:GetChecked(),
			rank = 0,
			ranks = ranks,
			kits = kits,
			jobs = jobs,
		}
	end
end

 
 
 

function A.OpenEditor()
	if not MRP.HasAccess(LocalPlayer(), A.Privilege) then
		return MRP.Notify("Réservé aux gestionnaires de l'armurerie.", "danger")
	end

	if IsValid(A.Editor) then A.Editor:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Armurerie")
	frame:SetSubtitle("Armes prêtées à la police : stock, dotation, restrictions")
	frame:SetResponsiveSize(0.66, 0.86, 940, 620, 1500, 1060)
	frame:Open()

	A.Editor = frame

	local state = { id = nil, isNew = false, dirty = false }

	local side = vgui.Create("Panel", frame.Body)
	side:Dock(LEFT)
	side:SetWide(MRP.S(300))
	side:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)

	local add = vgui.Create("MRPButton", side)
	add:Dock(TOP)
	add:SetLabel("Nouvelle arme")
	add:SetIcon("plus")
	add:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local list = vgui.Create("MRPScrollPanel", side)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.S(MRP.Space.XXS))

	local main = vgui.Create("Panel", frame.Body)
	main:Dock(FILL)

	local footer = vgui.Create("MRPRow", main)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("right")
	footer:SetGap(MRP.Space.SM)

	local remove = footer:Add("MRPButton")
	remove:SetVariant("danger")
	remove:SetLabel("Retirer")
	remove:SetIcon("trash")
	remove:SizeToLabel()

	local save = footer:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel()

	footer:SizeToChildren()

	local form = vgui.Create("MRPScrollPanel", main)
	form:Dock(FILL)
	form:SetItemSpacing(MRP.S(MRP.Space.XS))

	local read

	local function onEdit() state.dirty = true end

	local function show(draft, isNew)
		form:GetCanvas():Clear()

		state.id = draft.id
		state.isNew = isNew
		state.dirty = isNew

		read = buildForm(form, draft, isNew, onEdit)

		remove:SetEnabled(not isNew)
	end

	local function empty()
		form:GetCanvas():Clear()
		read = nil

		local e = form:Add("MRPEmptyState")
		e:SetTall(MRP.S(260))
		e:SetIcon("shield")
		e:SetTitle("Aucune arme")
		e:SetDescription("Ajoutez une arme pour que la police puisse la sortir.")

		remove:SetEnabled(false)
	end

	local function rebuildList()
		list:GetCanvas():Clear()

		for _, item in ipairs(A.Catalog()) do
			local row = list:Add("MRPListItem")
			row:SetTall(MRP.S(52))
			row:SetLabel(item.name)
			row:SetMeta(("×%d%s%s"):format(item.stock, item.heavy and ", lourde" or "", item.gear and ", équipement" or ""))
			row:SetIcon("weapon")
			row:SetMuted(weapons.GetStored(item.class) == nil)
			row:SetSelected(item.id == state.id and not state.isNew)
			row:MRPTooltip(weapons.GetStored(item.class) and item.class or (item.class .. " : arme absente du serveur"))

			row.DoClick = function()
				local function go() show(table.Copy(item), false) rebuildList() end

				if state.dirty then
					MRP.Confirm("Modifications non enregistrées", "Les abandonner pour ouvrir « " .. item.name .. " » ?", go)
				else
					go()
				end
			end
		end
	end

	add.DoClick = function()
		local function go() show(blank(), true) rebuildList() end

		if state.dirty then
			MRP.Confirm("Modifications non enregistrées", "Les abandonner pour ajouter une arme ?", go)
		else
			go()
		end
	end

	save.DoClick = function()
		if not read then return end

		local clean, why = A.CleanItem(read())

		if not clean then return MRP.Notify("Arme refusée : " .. why, "danger") end

		if state.isNew and A.Item(clean.id) then
			return MRP.Notify("L'identifiant « " .. clean.id .. " » est déjà pris.", "danger")
		end

		if not weapons.GetStored(clean.class) then
			MRP.Notify("Attention : « " .. clean.class .. " » n'est pas installée ici.", "warning")
		end

		net.Start(A.Net.Save)
		if not MRP.Net.WriteTable(clean) then
			net.Abort()
			return MRP.Notify("Article trop volumineux pour être envoyé.", "danger")
		end
		net.SendToServer()

		state.id = clean.id
		state.isNew = false
		state.dirty = false
	end

	remove.DoClick = function()
		if state.isNew or not state.id then return end

		local item = A.Item(state.id)
		if not item then return end

		MRP.Confirm("Retirer « " .. item.name .. " » ?",
			"Elle ne sortira plus de l'armurerie. Les exemplaires déjà prêtés reviennent normalement.",
			function()
				net.Start(A.Net.Delete)
					MRP.Net.WriteString(item.id, 32)
				net.SendToServer()

				state.dirty = false
				state.id = nil
			end, { variant = "danger", confirmLabel = "Retirer" })
	end

	local function onCatalog()
		if not IsValid(frame) then return end

		local current = state.id and A.Item(state.id)

		rebuildList()

		if state.dirty then return end

		if current then
			show(table.Copy(current), false)
			rebuildList()
		elseif not state.isNew then
			local first = A.Catalog()[1]

			if first then
				show(table.Copy(first), false)
				rebuildList()
			else
				empty()
			end
		end
	end

	MRP.Sync.OnChange(A.SyncCatalog, "mrp_armory.editor", onCatalog)

	frame.OnClose = function()
		MRP.Sync.StopListening(A.SyncCatalog, "mrp_armory.editor")
	end

	onCatalog()
end

concommand.Add("mrp_armory_editor", function() A.OpenEditor() end)

 
 
 
 
 
 
 
 

function A.OpenArmorEditor()
	if not MRP.HasAccess(LocalPlayer(), A.Privilege) then
		return MRP.Notify("Réservé aux gestionnaires de l'armurerie.", "danger")
	end

	if IsValid(A.ArmorEditor) then A.ArmorEditor:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Armure par grade")
	frame:SetSubtitle("Gilet remis à la prise de service et au ravitaillement")
	frame:SetResponsiveSize(0.4, 0.8, 560, 520, 760, 1000)
	frame:Open()

	A.ArmorEditor = frame

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.S(MRP.Space.XS))

	local intro = list:Add("MRPLabel")
	intro:SetRole("Small")
	intro:SetColor(MRP.Color.TextMuted)
	intro:SetWrap(true)
	intro:SetAutoHeight(true)
	intro:SetText("Le policier reçoit au moins cette armure ; s'il en a déjà plus, rien ne change. " ..
		"Entre parenthèses : la valeur d'origine du grade. Une valeur s'enregistre dès qu'on la tape.")

	local tables = A.ArmorTables()

	if #tables == 0 then
		local empty = list:Add("MRPLabel")
		empty:SetText("Aucun métier de l'armurerie n'a d'échelle de grades.")
		return
	end

	for _, t in ipairs(tables) do
		local head = list:Add("MRPSectionTitle")
		head:SetText(t.label)
		head:SetTall(MRP.S(26))

		for rank, name in ipairs(t.ranks) do
			local row = list:Add("Panel")
			row:SetTall(MRP.S(44))

			local label = vgui.Create("MRPLabel", row)
			label:SetText(("%d. %s  (%d)"):format(rank, name, A.ArmorDefault(t.id, rank)))

			local entry = vgui.Create("MRPTextEntry", row)
			entry:SetValue(tostring(A.ArmorAt(t.id, rank)))

			entry.OnChange = function(self)
				local timerName = ("mrp_armory.armor.%d.%d"):format(t.id, rank)

				timer.Create(timerName, 0.5, 1, function()
					if not IsValid(self) then return end

					local v = tonumber(self:GetValue())
					if not v then return end

					net.Start(A.Net.Armor)
						net.WriteUInt(t.id, 8)
						net.WriteUInt(rank, 8)
						net.WriteUInt(math.Clamp(math.floor(v), 0, A.ArmorMax), 8)
					net.SendToServer()
				end)
			end

			row.PerformLayout = function(_, w, h)
				local ew = MRP.S(120)

				label:SetPos(0, 0)
				label:SetSize(w - ew - MRP.S(MRP.Space.SM), h)
				entry:SetPos(w - ew, MRP.S(2))
				entry:SetSize(ew, h - MRP.S(4))
			end
		end
	end
end

