-- oink.industries
-- lua source: addons/mrp_events/lua/mrp_events/cl_editor.lua





















MRP_Events = MRP_Events or {}

local CFG = MRP_Events.Config

MRP_Events.Data = MRP_Events.Data or { events = {}, spots = {} }

 
 
 

local function iconNames()
	local out = {}

	for name in pairs(MRP.Icons or {}) do out[#out + 1] = name end

	table.sort(out)

	return out
end

 
local function draftFrom(data)
	local out = {}

	for _, event in ipairs(data.events or {}) do
		out[#out + 1] = table.Copy(event)
	end

	return out
end

 
local function blankEvent()
	return {
		id = 0, name = "Nouvel événement", desc = "", icon = "star",
		model = CFG.FallbackModel, title = "", subtitle = "", tone = "default",
		grp = "",
		interval = 900, jitter = 300, lifetime = 300, maxlive = 1, minplayers = 0,
		hour_from = 0, hour_to = 0,
		use_enabled = true, use_time = 3,
		damage_enabled = false, health = 100,
		touch_enabled = false,
		enabled = true, effects = {},
	}
end

 
local function blankEffect(def, moment)
	local out = { on = moment, kind = def.id }

	for _, field in ipairs(def.fields) do
		if field.default ~= nil then out[field.key] = field.default end
	end

	return out
end

 
local function effectSummary(effect)
	local def = MRP_Events.Effect(effect.kind)

	if not def then return effect.kind or "?" end

	local parts = {}

	for _, field in ipairs(def.fields) do
		local value = effect[field.key]

		if value ~= nil and value ~= "" then
			if field.type == "bool" then
				if value then parts[#parts + 1] = field.label end
			elseif field.type == "choice" then
				for _, choice in ipairs(field.choices or {}) do
					if choice.id == value then parts[#parts + 1] = choice.label end
				end
			else
				parts[#parts + 1] = tostring(value)
			end
		end
	end

	return table.concat(parts, " - ")
end

 
 
 
 
 
 
 

 
 
 
 
function MRP_Events.OpenEffectDialog(moment, effect, onSave)
	local momentDef = MRP_Events.MomentByID[moment]
	local kinds = MRP_Events.EffectsFor(moment)

	if #kinds == 0 then
		return MRP.Notify("Aucun effet ne sait servir ce moment.", "warning")
	end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Effet")
	frame:SetSubtitle(momentDef and momentDef.label or "")
	frame:SetResponsiveSize(0.40, 0.76, 520, 480, 820, 900)
	frame:Open()

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	local kindBox = list:Add("MRPComboBox")
	kindBox:SetPlaceholder("Genre d'effet")

	for _, def in ipairs(kinds) do
		kindBox:AddChoice(def.label, def.id, def.id == effect.kind)
	end

	local kindHelp = list:Add("MRPLabel")
	kindHelp:SetRole("Small")
	kindHelp:SetColor(MRP.Color.TextMuted)
	kindHelp:SetWrap(true)

	 
	 
	 
	local body = list:Add("MRPColumn")
	body:SetGap(MRP.Space.XS)

	local controls = {}
	local current

	local function buildFields(def)
		body:Clear()

		controls = {}
		current = def

		kindHelp:SetText(def.help or "")
		kindHelp:SizeToContentsY()

		for _, field in ipairs(def.fields) do
			local caption = body:Add("MRPSectionTitle")
			caption:SetText(field.label or field.key)
			caption:SetTall(MRP.S(22))

			local control

			if field.type == "bool" then
				 
				 
				caption:Remove()

				control = body:Add("MRPToggle")
				control:SetLabel(field.label or field.key)

				if field.help then control:SetDescription(field.help) end

				control:SetChecked(effect[field.key] == true, true)
				control.Read = function(panel) return panel:GetChecked() end
			elseif field.type == "class" and field.kind and MRP.ConfigUI and MRP.ConfigUI.ChooseClasses then
				 
				 
				control = body:Add("MRPButton")
				control:SetTall(MRP.S(44))
				control:SetVariant("secondary")
				control:SetIcon("layers")

				local value = tostring(effect[field.key] or field.default or "")

				local function montrer()
					local resume = MRP.ConfigUI.ClassesSummary(field.kind, value, "Choisir…")
					control:SetLabel(resume)
				end

				montrer()

				control.DoClick = function()
					MRP.ConfigUI.ChooseClasses({ kind = field.kind, single = true, label = field.label }, value, function(v)
						value = v
						if IsValid(control) then montrer() end
					end)
				end

				control.Read = function() return value end
			elseif field.type == "choice" then
				control = body:Add("MRPComboBox")

				for _, choice in ipairs(field.choices or {}) do
					control:AddChoice(choice.label, choice.id,
						choice.id == (effect[field.key] or field.default))
				end

				control.Read = function(panel)
					local _, id = panel:GetSelected()

					return id or field.default
				end
			else
				control = body:Add("MRPTextEntry")
				control:SetPlaceholder(field.placeholder or
					(field.type == "number" and ("%s à %s"):format(field.min, field.max) or ""))

				local value = effect[field.key]

				control:SetValue(value ~= nil and tostring(value) or "")

				if field.type == "number" then
					local decimals = tonumber(field.decimals) or 0

					 
					 
					 
					 
					 
					 
					control:SetNumeric(decimals <= 0)

					control.Read = function(panel)
						 
						 
						return tonumber((panel:GetValue():gsub(",", ".")))
					end
				else
					control.Read = function(panel) return panel:GetValue() end
				end
			end

			if field.help and field.type ~= "bool" then
				local help = body:Add("MRPLabel")
				help:SetRole("Small")
				help:SetColor(MRP.Color.TextMuted)
				help:SetWrap(true)
				help:SetText(field.help)
				help:SizeToContentsY()
			end

			controls[field.key] = control
		end

		list:InvalidateLayout(true)
	end

	 
	kindBox.OnSelect = function(_, _, data)
		local def = MRP_Events.Effect(data)

		if def then buildFields(def) end
	end

	buildFields(MRP_Events.Effect(effect.kind) or kinds[1])

	local actions = vgui.Create("MRPRow", frame.Body)
	actions:Dock(BOTTOM)
	actions:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	actions:SetAlign("right")

	local cancel = actions:Add("MRPButton")
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel()
	cancel.DoClick = function() frame:Close() end

	local save = actions:Add("MRPButton")
	save:SetLabel("Valider")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		if not current then return end

		local draft = { on = moment, kind = current.id }

		for key, control in pairs(controls) do
			draft[key] = control:Read()
		end

		 
		 
		local clean = MRP_Events.CleanEffect(draft)

		if not clean then
			return MRP.Notify("Effet incomplet : la classe visée est " ..
				"obligatoire et ne peut pas être n'importe laquelle.", "danger")
		end

		onSave(clean)

		frame:Close()
	end
end

 
 
 

function MRP_Events.OpenEditor()
	if IsValid(MRP_Events.Editor) then MRP_Events.Editor:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Événements")
	frame:SetSubtitle("Ce qui apparaît tout seul, et ce que ça déclenche")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.78, 0.88, 1000, 640, 1680, 1060)
	frame:Open()

	MRP_Events.Editor = frame

	local draft = draftFrom(MRP_Events.Data)
	local selected = draft[1] and 1 or nil

	local refreshList, refreshEffects, loadEvent

	 
	local left = vgui.Create("MRPPanel", frame.Body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(260))
	left:SetVariant("sunken")
	left:SetPadding(MRP.Space.XS)

	local addEvent = vgui.Create("MRPButton", left)
	addEvent:Dock(BOTTOM)
	addEvent:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	addEvent:SetVariant("secondary")
	addEvent:SetIcon("plus")
	addEvent:SetLabel("Ajouter un événement")

	local listPanel = vgui.Create("MRPScrollPanel", left)
	listPanel:Dock(FILL)
	listPanel:SetItemSpacing(MRP.Space.XXS)

	 
	local right = vgui.Create("Panel", frame.Body)
	right:Dock(FILL)
	right:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	right.Paint = function() end

	local empty = vgui.Create("MRPEmptyState", right)
	empty:Dock(FILL)
	empty:SetTitle("Aucun événement")
	empty:SetDescription("Ajoutez-en un, puis posez des lieux d'apparition " ..
		"avec mrp_events_spot.")
	empty:SetIcon("sparkle")

	local editor = vgui.Create("Panel", right)
	editor:Dock(FILL)
	editor:SetVisible(false)
	editor.Paint = function() end

	local footer = vgui.Create("MRPRow", editor)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("between")
	footer:SetTall(MRP.S(54))

	local form = vgui.Create("MRPScrollPanel", editor)
	form:Dock(FILL)
	form:SetItemSpacing(MRP.Space.XS)

	local function title(text)
		local label = form:Add("MRPSectionTitle")
		label:SetText(text)
		label:SetTall(MRP.S(26))

		return label
	end

	local function field(label, placeholder, numeric)
		title(label)

		local entry = form:Add("MRPTextEntry")
		entry:SetPlaceholder(placeholder or "")

		if numeric then entry:SetNumeric(true) end

		return entry
	end

	 
	title("Identité")

	local name = form:Add("MRPTextEntry")
	name:SetPlaceholder("Coffre au trésor")

	local desc = form:Add("MRPTextEntry")
	desc:SetPlaceholder("Une ligne pour vous souvenir de ce que ça fait")

	local icon = form:Add("MRPComboBox")
	icon:SetPlaceholder("Icône")

	for _, iconName in ipairs(iconNames()) do icon:AddChoice(iconName, iconName) end

	local enabled = form:Add("MRPToggle")
	enabled:SetLabel("Événement actif")
	enabled:SetDescription("Décoché, le cycle s'arrête sans effacer la configuration.")

	 
	title("Apparence")

	local model = form:Add("MRPTextEntry")
	model:SetPlaceholder(CFG.FallbackModel)

	local preview = form:Add("DModelPanel")
	preview:SetTall(MRP.S(170))
	preview.LayoutEntity = function(_, ent)
		ent:SetAngles(Angle(0, RealTime() * 30 % 360, 0))
	end

	local function frameModel()
		local ent = preview:GetEntity()

		if not IsValid(ent) then return end

		local mins, maxs = ent:GetRenderBounds()
		local size = math.max(maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z, 8)
		local center = (mins + maxs) / 2

		preview:SetFOV(38)
		preview:SetCamPos(center + Vector(size * 1.6, size * 1.6, size * 1.1))
		preview:SetLookAt(center)
	end

	model.OnLoseFocus = function(entry) entry:OnEnter() end
	model.OnEnter = function(entry)
		local path = MRP_Events.CleanModel(entry:GetValue())

		if not path then
			return MRP.Notify("Chemin de modèle refusé.", "danger")
		end

		preview:SetModel(path)
		frameModel()
	end

	local plateTitle = field("Titre de l'étiquette",
		"Laissé vide : le nom de l'événement")
	local plateSub = field("Précision de l'étiquette", "Fouiller pour l'ouvrir")

	title("Ton de l'étiquette")

	local tone = form:Add("MRPComboBox")

	for _, toneName in ipairs(MRP_Events.Tones) do
		tone:AddChoice(MRP_Events.ToneLabels[toneName] or toneName, toneName)
	end

	 
	title("Lieux d'apparition")

	local group = form:Add("MRPComboBox")
	group:SetPlaceholder("Groupe de lieux")
	group:AddChoice("Tous les lieux de la map", "")

	for _, groupName in ipairs(MRP_Events.GroupNames(MRP_Events.Data.spots)) do
		group:AddChoice(groupName, groupName)
	end

	local spotsNote = form:Add("MRPLabel")
	spotsNote:SetRole("Small")
	spotsNote:SetColor(MRP.Color.TextMuted)
	spotsNote:SetWrap(true)

	 
	title("Cycle")

	local interval = field("Intervalle (s)",
		("%d à %d"):format(CFG.MinInterval, CFG.MaxInterval), true)
	local jitter = field("Aléa (s)",
		("0 à %d, ajouté ou retiré à l'intervalle"):format(CFG.MaxJitter), true)
	local lifetime = field("Durée de vie (s)",
		("0 : reste jusqu'à ce qu'on la prenne (max %d)"):format(CFG.MaxLifetime), true)
	local maxlive = field("Exemplaires simultanés", ("1 à %d"):format(CFG.MaxLive), true)
	local minplayers = field("Joueurs connectés requis", "0 : aucune condition", true)
	local hourFrom = field("Heure de début (h)", "0 à 23", true)
	local hourTo = field("Heure de fin (h)",
		"Égale à l'heure de début : pas de contrainte horaire", true)

	local nightOn = form:Add("MRPToggle")
	nightOn:SetLabel("Réservé à la nuit")
	nightOn:SetDescription("Ne suit plus son intervalle : c'est l'onglet « Nuit » " ..
		"qui le fait sortir, au nombre prévu par nuit.")

	 
	title("Déclencheurs")

	local useOn = form:Add("MRPToggle")
	useOn:SetLabel("Appui sur " .. MRP.Keys.Bind("+use"))
	useOn:SetDescription("La façon normale de la récupérer.")

	local useTime = field("Temps de fouille (s)",
		("0 : instantané (max %d)"):format(CFG.MaxSearch), true)

	 
	local tool = field("Outil requis en main", "tfa_nmrih_crowbar - vide : aucun outil")

	local dmgOn = form:Add("MRPToggle")
	dmgOn:SetLabel("Destruction")
	dmgOn:SetDescription("L'entité encaisse, puis cède. Celui qui porte le " ..
		"coup fatal l'emporte.")

	local health = field("Points de vie", ("1 à %d"):format(CFG.MaxHealth), true)

	local touchOn = form:Add("MRPToggle")
	touchOn:SetLabel("Contact")
	touchOn:SetDescription("Ramassée en marchant dessus. Simple, mais " ..
		"quelqu'un qui passe la prend sans le vouloir.")

	 
	title("Effets")

	local momentBoxes = {}

	for _, moment in ipairs(MRP_Events.Moments) do
		local box = form:Add("MRPCategory")
		box:SetTitle(moment.label)
		box:SetExpanded(moment.id == "take", true)

		local stack = box:Add("MRPColumn")
		stack:SetGap(MRP.Space.XXS)

		momentBoxes[moment.id] = { box = box, stack = stack, help = moment.help }
	end

	 
	local function current()
		return selected and draft[selected] or nil
	end

	 
	local function collect()
		local event = current()

		if not event then return end

		event.name = name:GetValue()
		event.desc = desc:GetValue()
		event.enabled = enabled:GetChecked()
		event.model = model:GetValue()
		event.title = plateTitle:GetValue()
		event.subtitle = plateSub:GetValue()

		local _, iconID = icon:GetSelected()
		if iconID then event.icon = iconID end

		local _, toneID = tone:GetSelected()
		if toneID then event.tone = toneID end

		local _, groupID = group:GetSelected()
		if groupID ~= nil then event.grp = groupID end

		event.interval = tonumber(interval:GetValue()) or event.interval
		event.jitter = tonumber(jitter:GetValue()) or event.jitter
		event.lifetime = tonumber(lifetime:GetValue()) or event.lifetime
		event.maxlive = tonumber(maxlive:GetValue()) or event.maxlive
		event.minplayers = tonumber(minplayers:GetValue()) or event.minplayers
		event.hour_from = tonumber(hourFrom:GetValue()) or event.hour_from
		event.hour_to = tonumber(hourTo:GetValue()) or event.hour_to
		event.night = nightOn:GetChecked()

		event.use_enabled = useOn:GetChecked()
		event.use_time = tonumber(useTime:GetValue()) or event.use_time
		event.tool = tool:GetValue()
		event.damage_enabled = dmgOn:GetChecked()
		event.health = tonumber(health:GetValue()) or event.health
		event.touch_enabled = touchOn:GetChecked()
	end

	function refreshEffects()
		local event = current()

		if not event then return end

		event.effects = event.effects or {}

		for _, moment in ipairs(MRP_Events.Moments) do
			local slot = momentBoxes[moment.id]

			slot.stack:Clear()

			local count = 0

			for index, effect in ipairs(event.effects) do
				if effect.on == moment.id then
					count = count + 1

					local def = MRP_Events.Effect(effect.kind)
					local row = slot.stack:Add("MRPListItem")
					row:SetLabel(def and def.label or effect.kind)
					row:SetIcon(def and def.icon or "star")
					row:SetMeta(MRP.Truncate(effectSummary(effect), MRP.Font.Small,
						MRP.S(190)))
					row.DoClick = function()
						MRP_Events.OpenEffectDialog(moment.id, table.Copy(effect), function(updated)
							event.effects[index] = updated

							refreshEffects()
						end)
					end

					row.DoRightClick = function()
						MRP.Menu({
							{ label = "Modifier", icon = "edit", onClick = row.DoClick },
							{ separator = true },
							{ label = "Supprimer", icon = "trash", variant = "danger",
								onClick = function()
									table.remove(event.effects, index)

									refreshEffects()
								end },
						})
					end
				end
			end

			local add = slot.stack:Add("MRPButton")
			add:SetVariant("ghost")
			add:SetIcon("plus")
			add:SetLabel("Ajouter un effet")
			add.DoClick = function()
				if #event.effects >= CFG.MaxEffects then
					return MRP.Notify(("Maximum %d effets par événement.")
						:format(CFG.MaxEffects), "warning")
				end

				local kinds = MRP_Events.EffectsFor(moment.id)

				if #kinds == 0 then return end

				MRP_Events.OpenEffectDialog(moment.id, blankEffect(kinds[1], moment.id),
					function(effect)
						event.effects[#event.effects + 1] = effect

						refreshEffects()
					end)
			end

			slot.box:SetCount(count)
		end

		form:InvalidateLayout(true)
	end

	 
	 
	 
	 
	 
	function loadEvent(index, fresh)
		if not fresh then collect() end

		selected = index

		local event = current()

		if not event then
			empty:SetVisible(true)
			editor:SetVisible(false)

			refreshList()

			return
		end

		empty:SetVisible(false)
		editor:SetVisible(true)

		name:SetValue(event.name or "")
		desc:SetValue(event.desc or "")
		enabled:SetChecked(event.enabled ~= false, true)

		model:SetValue(event.model or CFG.FallbackModel)
		preview:SetModel(event.model or CFG.FallbackModel)
		frameModel()

		plateTitle:SetValue(event.title or "")
		plateSub:SetValue(event.subtitle or "")

		icon:ChooseByData(event.icon or "star", true)
		tone:ChooseByData(event.tone or "default", true)
		group:ChooseByData(event.grp or "", true)

		local pool = MRP_Events.SpotsIn(MRP_Events.Data.spots, event.grp or "")

		spotsNote:SetText(("%d lieu(x) disponible(s) sur cette map pour ce choix. " ..
			"Sans lieu, l'événement n'apparaît jamais."):format(#pool))
		spotsNote:SizeToContentsY()

		interval:SetValue(tostring(event.interval or 900))
		jitter:SetValue(tostring(event.jitter or 0))
		lifetime:SetValue(tostring(event.lifetime or 300))
		maxlive:SetValue(tostring(event.maxlive or 1))
		minplayers:SetValue(tostring(event.minplayers or 0))
		hourFrom:SetValue(tostring(event.hour_from or 0))
		hourTo:SetValue(tostring(event.hour_to or 0))
		nightOn:SetChecked(event.night == true, true)

		useOn:SetChecked(event.use_enabled ~= false, true)
		useTime:SetValue(tostring(event.use_time or 0))
		tool:SetValue(event.tool or "")
		dmgOn:SetChecked(event.damage_enabled == true, true)
		health:SetValue(tostring(event.health or 100))
		touchOn:SetChecked(event.touch_enabled == true, true)

		refreshList()
		refreshEffects()
	end

	function refreshList()
		listPanel:Clear()

		for index, event in ipairs(draft) do
			local row = listPanel:Add("MRPListItem")
			row:SetLabel(event.name ~= "" and event.name or "Sans nom")
			row:SetIcon(event.icon or "star")
			row:SetMeta(tostring(#(event.effects or {})))
			row:SetMuted(event.enabled == false)
			row:SetSelected(selected == index)
			row.DoClick = function() loadEvent(index) end

			row.DoRightClick = function()
				MRP.Menu({
					{ label = "Dupliquer", icon = "plus", onClick = function()
						if #draft >= CFG.MaxEvents then
							return MRP.Notify(("Maximum %d événements.")
								:format(CFG.MaxEvents), "warning")
						end

						collect()

						local copy = table.Copy(event)
						copy.id = 0
						copy.name = event.name .. " (copie)"

						table.insert(draft, index + 1, copy)

						loadEvent(index + 1)
					end },
					{ separator = true },
					{ label = "Supprimer", icon = "trash", variant = "danger",
						onClick = function()
							MRP.Confirm("Supprimer l'événement",
								("« %s » et ses %d effet(s) seront effacés.")
									:format(event.name, #(event.effects or {})),
								function()
									table.remove(draft, index)

									selected = draft[1] and 1 or nil

									loadEvent(selected, true)
								end)
						end },
				})
			end
		end

		empty:SetVisible(#draft == 0)
		editor:SetVisible(#draft > 0 and selected ~= nil)
	end

	addEvent.DoClick = function()
		if #draft >= CFG.MaxEvents then
			return MRP.Notify(("Maximum %d événements."):format(CFG.MaxEvents), "warning")
		end

		collect()

		draft[#draft + 1] = blankEvent()

		loadEvent(#draft)
	end

	 
	local hint = footer:Add("MRPLabel")
	hint:SetRole("Small")
	hint:SetColor(MRP.Color.TextMuted)
	hint:SetText("Les lieux se posent en jeu : mrp_events_spot <groupe>")
	hint:SizeToContents()

	local tools = footer:Add("MRPRow")
	tools:SetGap(MRP.Space.XS)

	local reload = tools:Add("MRPButton")
	reload:SetVariant("ghost")
	reload:SetIcon("refresh")
	reload:SetLabel("Recharger")
	reload:SizeToLabel()
	reload.DoClick = function()
		MRP.Confirm("Recharger", "Le brouillon sera remplacé par ce que le " ..
			"serveur a enregistré.", function()
				net.Start("mrp_events.Fetch")
				net.SendToServer()
			end)
	end

	local save = tools:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		collect()

		net.Start("mrp_events.Save")

		if not MRP.Net.WriteTable(draft) then
			net.SendToServer()    

			return MRP.Notify("Catalogue trop volumineux : retirez des " ..
				"événements ou raccourcissez les textes.", "danger")
		end

		net.SendToServer()
	end

	 
	 
	local wide = 0

	for index, child in ipairs(tools:GetChildren()) do
		wide = wide + child:GetWide()

		if index > 1 then wide = wide + MRP.S(MRP.Space.XS) end
	end

	tools:SetWide(wide)
	tools:SizeToChildren()
	footer:InvalidateLayout()

	 
	 
	frame.Adopt = function()
		draft = draftFrom(MRP_Events.Data)

		if selected and not draft[selected] then
			selected = draft[1] and 1 or nil
		end

		group:Clear()
		group:AddChoice("Tous les lieux de la map", "")

		for _, groupName in ipairs(MRP_Events.GroupNames(MRP_Events.Data.spots)) do
			group:AddChoice(groupName, groupName)
		end

		loadEvent(selected, true)
	end

	frame.OnClose = function() MRP_Events.Editor = nil end

	loadEvent(selected, true)

	 
	 
	net.Start("mrp_events.Fetch")
	net.SendToServer()
end

 
 
 

net.Receive("mrp_events.Data", function()
	local payload = MRP.Net.ReadTable(48000)

	if not istable(payload) then
		return MRP.Notify("Catalogue illisible.", "danger")
	end

	MRP_Events.Data = {
		events = istable(payload.events) and payload.events or {},
		spots = istable(payload.spots) and payload.spots or {},
	}

	 
	 
	local spots = {}

	for _, raw in ipairs(MRP_Events.Data.spots) do
		local spot = MRP_Events.CleanSpot(raw)

		if spot then spots[#spots + 1] = spot end
	end

	MRP_Events.Data.spots = spots

	if IsValid(MRP_Events.Editor) then MRP_Events.Editor.Adopt() end
end)

concommand.Add("mrp_events_editor", function()
	MRP_Events.OpenEditor()
end, nil, "Ouvre l'éditeur d'événements (le serveur refusera sans le privilège)")

