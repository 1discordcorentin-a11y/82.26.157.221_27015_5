-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/cl_editor.lua





















MRP_Quests = MRP_Quests or {}

local CFG = MRP_Quests.Config

local frame, index, draft, selected

 
 
 
 
 
 

local function suggest(kind)
	local out = {}

	if kind == "job" then
		for _, team in pairs(RPExtraTeams or {}) do
			out[#out + 1] = { value = string.lower(team.command), label = team.name }
		end
	elseif kind == "weapon" or kind == "item" then
		for _, wep in ipairs(weapons.GetList()) do
			if wep.ClassName then
				out[#out + 1] = { value = wep.ClassName, label = wep.PrintName or wep.ClassName }
			end
		end
	elseif kind == "zone" then
		for _, zone in ipairs(MRP_Quests.ZoneList or {}) do
			out[#out + 1] = { value = MRP.Fold(zone.name), label = zone.name }
		end
	elseif kind == "shopitem" then
		local catalog = MRP_NPCStore and MRP_NPCStore.Catalog

		for _, category in ipairs(istable(catalog) and catalog or {}) do
			for _, product in ipairs(category.products or {}) do
				out[#out + 1] = { value = tostring(product.id), label = product.name }
			end
		end
	elseif kind == "event" then
		local catalog = MRP_Events and MRP_Events.Catalog

		for _, event in ipairs(istable(catalog) and catalog or {}) do
			out[#out + 1] = { value = tostring(event.id or event.name), label = event.name or "?" }
		end
	elseif kind == "darkrpbuy" then
		for _, what in ipairs({ "arme", "cargaison", "munitions", "nourriture", "entité", "véhicule" }) do
			out[#out + 1] = { value = what, label = what }
		end
	elseif kind == "npc" then
		 
		 
		local seen = {}

		for _, ent in ipairs(ents.GetAll()) do
			local class = ent:GetClass()

			if not seen[class] and (ent:IsNPC() or string.find(class, "npc", 1, true)) then
				seen[class] = true
				out[#out + 1] = { value = class, label = class }
			end
		end
	elseif kind == "accessory" then
		local A = MRP_Accessories

		for _, item in ipairs(A and A.List and A.List() or {}) do
			out[#out + 1] = { value = item.id, label = item.name or item.id }
		end
	elseif kind == "dance" then
		local E = MRP_Emotes

		for id, pose in pairs(E and E.Poses or {}) do
			if istable(pose) and E.Sellable and E.Sellable(pose) then
				out[#out + 1] = { value = pose.id or id, label = pose.name or pose.id or id }
			end
		end
	elseif kind == "tattoo" then
		local T = MRP_Tat

		for _, d in ipairs(T and T.Designs or {}) do
			if T.NeedsUnlock and T.NeedsUnlock(d) then
				out[#out + 1] = { value = d.id, label = d.name or d.id }
			end
		end
	elseif kind == "unlock" then
		for _, team in pairs(RPExtraTeams or {}) do
			out[#out + 1] = { value = "job:" .. string.lower(team.command), label = "Métier - " .. team.name }
		end
	elseif MRP_Quests.Suggesters and MRP_Quests.Suggesters[kind] then
		 
		local ok, list = pcall(MRP_Quests.Suggesters[kind])

		for _, item in ipairs(ok and istable(list) and list or {}) do out[#out + 1] = item end
	end

	table.sort(out, function(a, b) return tostring(a.label) < tostring(b.label) end)

	return out
end

 
 
 

 
 
 
 
 
 
 
local function empty(scroll)
	if not IsValid(scroll) then return end

	scroll:GetCanvas():Clear()
end

local function sectionTitle(parent, text)
	local title = parent:Add("MRPSectionTitle")
	title:SetText(text)

	return title
end

local function note(parent, text) return MRP.UI.Note(parent, text, "Caption") end

local function field(parent, label, help)
	local column = parent:Add("MRPColumn")
	column:SetGap(MRP.Space.XXS)

	local caption = column:Add("MRPLabel")
	caption:SetRole("Label")
	caption:SetText(label)

	if help then note(column, help) end

	return column
end

local function textField(parent, label, value, onChange, opts)
	opts = opts or {}

	local column = field(parent, label, opts.help)
	local entry = column:Add("MRPTextEntry")

	entry:SetValue(tostring(value or ""))
	entry:SetPlaceholder(opts.placeholder or "")

	if opts.numeric then entry:SetNumeric(true) end
	if opts.suffix then entry:SetSuffix(opts.suffix) end
	if opts.multiline then entry:SetMultiline(true) entry:SetTall(MRP.S(92)) end

	entry.OnChange = function(self) onChange(self:GetValue()) end
	entry.OnLoseFocus = function(self) onChange(self:GetValue()) end

	return entry
end

local function numberField(parent, label, value, onChange, opts)
	opts = opts or {}

	return textField(parent, label, value, function(raw)
		onChange(math.Clamp(math.floor(tonumber(raw) or 0), opts.min or 0, opts.max or CFG.MaxGoal))
	end, { numeric = true, help = opts.help, suffix = opts.suffix })
end

local function choiceField(parent, label, choices, value, onChange, opts)
	opts = opts or {}

	local column = field(parent, label, opts.help)
	local combo = column:Add("MRPComboBox")

	combo:SetPlaceholder(opts.placeholder or "Choisir…")

	for _, choice in ipairs(choices) do
		combo:AddChoice(choice.label, choice.value, choice.value == value)
	end

	combo.OnSelect = function(_, _, data) onChange(data) end

	return combo
end

local function toggleField(parent, label, help, value, onChange)
	local toggle = parent:Add("MRPToggle")
	toggle:SetLabel(label)
	toggle:SetDescription(help)
	toggle:SetChecked(value == true, true)
	toggle.OnChange = function(_, checked) onChange(checked) end

	return toggle
end

local function smallButton(row, label, icon, variant, onClick)
	local b = row:Add("MRPButton")
	b:SetLabel(label)
	if icon then b:SetIcon(icon) end
	b:SetVariant(variant or "ghost")
	b:SetButtonSize("sm")
	b:SizeToLabel()
	b.DoClick = onClick

	return b
end

local function buttonRow(parent)
	local row = parent:Add("MRPRow")
	row:SetGap(MRP.Space.XS)

	return row
end

local function divider(parent, text)
	local d = parent:Add("MRPDivider")
	if text then d:SetLabel(text) end

	return d
end

 
 
 

local function blankReward()
	return { money = 0, xp = 0, gold = 0, items = {}, extra = {} }
end

local buildForm

local function goldField(parent, reward)
	local g = (reward.gold or 0) / 1000000
	local shown = g > 0 and (string.format("%.3f", g):gsub("0+$", ""):gsub("%.$", ""):gsub("%.", ",")) or ""

	textField(parent, "Gold", shown, function(raw)
		raw = string.gsub(tostring(raw or ""), ",", ".")
		reward.gold = MRP_Quests.GoldUG(tonumber(raw) or 0)
	end, {
		placeholder = "0,005",
		suffix = " G",
		help = ("En G, au millième (0,001 G = 0,5 centime). Au plus %s par palier ; "
			.. "plafonds par joueur : %s par jour, %s par semaine.")
			:format(MRP_Quests.GoldText(CFG.MaxGold), MRP_Quests.GoldText(CFG.CycleGoldCap),
				MRP_Quests.GoldText(CFG.WeekGoldCap)),
	})
end

local function extraBlock(parent, reward, form, onlyVault)
	reward.extra = reward.extra or {}

	for position, x in ipairs(reward.extra) do
		local def = MRP_Quests.RewardTypes[x.t]

		if def then
			local head = parent:Add("MRPRow")
			head:SetAlign("between")

			local label = head:Add("MRPLabel")
			label:SetRole("BodyStrong")
			label:SetText(def.label)
			label:SizeToContentsX()

			smallButton(head, "Retirer", "trash", "ghost", function()
				table.remove(reward.extra, position)
				buildForm(form)
			end)

			if def.hint then note(parent, def.hint) end

			if def.value then
				local choices = def.value.choices

				if not choices and def.value.options then
					choices = suggest(def.value.options)
				end

				if choices and #choices > 0 then
					choiceField(parent, def.value.label, choices, x.v, function(v) x.v = v end)
				end

				if not choices or #choices == 0 or def.id == "unlock" then
					textField(parent, choices and #choices > 0 and "Ou une clé libre" or def.value.label, x.v or "",
						function(v) x.v = string.Trim(v) end, {
						placeholder = def.id == "unlock" and "vehicle:classe_du_vehicule" or (def.value.placeholder or ""),
					})
				end
			end

			if def.amount then
				numberField(parent, def.amount.label, x.n or def.amount.min, function(v) x.n = v end,
					{ min = def.amount.min, max = def.amount.max, suffix = def.amount.suffix })
			end

			if def.minutes then
				numberField(parent, def.minutes.label, x.d or def.minutes.min, function(v) x.d = v end,
					{ min = def.minutes.min, max = def.minutes.max, suffix = def.minutes.suffix })
			end
		end
	end

	if #reward.extra < CFG.MaxExtras then
		local choices, ids = {}, {}

		 
		 
		for _, id in ipairs(MRP_Quests.RewardOrder) do
			local rt = MRP_Quests.RewardTypes[id]

			if not onlyVault or rt.gang then
				choices[#choices + 1] = { label = rt.label, icon = rt.icon }
				ids[#ids + 1] = id
			end
		end

		local row = buttonRow(parent)

		smallButton(row, onlyVault and "Ajouter un versement au coffre" or "Ajouter une récompense d'addon", "plus", "outline", function()
			MRP.Choose("Quelle récompense ?", choices, function(i)
				local def = MRP_Quests.RewardTypes[ids[i]]

				if not def then return end

				reward.extra[#reward.extra + 1] = {
					t = def.id,
					v = def.value and def.value.choices and def.value.choices[1].value or nil,
					n = def.amount and def.amount.min or nil,
					d = def.minutes and 60 or nil,
				}

				buildForm(form)
			end)
		end)
	end
end

local function rewardBlock(parent, reward, title, form, allowGold)
	sectionTitle(parent, title)

	if MRP_Quests.IsShared(draft.kind) then
		note(parent, ("La progression est commune à tous les membres ; la récompense va au coffre de " ..
			"l'organisation, une fois (au plus %s $ par versement, %s $ par jour et par organisation).")
			:format(MRP.Number(CFG.MaxVault), MRP.Number(CFG.CycleVaultCap)))

		extraBlock(parent, reward, form, true)

		return
	end

	numberField(parent, "Argent", reward.money, function(v) reward.money = v end,
		{ max = CFG.MaxMoney, suffix = " $" })

	 
	 
	local ref = MRP_Level and MRP_Level.Config and MRP_Level.Config.RefLevel

	numberField(parent, ref and ("Expérience (au niveau %d)"):format(ref) or "Expérience",
		reward.xp, function(v) reward.xp = v end,
		{ max = CFG.MaxXP, suffix = " XP" })

	if allowGold then goldField(parent, reward) end

	textField(parent, "Objets", table.concat(reward.items or {}, ", "), function(raw)
		local items = {}

		for _, part in ipairs(string.Explode(",", raw)) do
			local clean = string.Trim(string.lower(part))

			if clean ~= "" then items[#items + 1] = clean end
		end

		reward.items = items
	end, {
		placeholder = "weapon_pistol, med_kit",
		help = "Classes séparées par des virgules. Elles arrivent dans le sac " ..
			"du joueur, ou tombent devant lui s'il est plein.",
	})

	extraBlock(parent, reward, form)
end

 
 
 

local TRI = {
	{ value = "", label = "Peu importe" },
	{ value = "yes", label = "Oui" },
	{ value = "no", label = "Non" },
}

local function blankObjective()
	return { verb = "connect", goal = 1, filter = {}, ctx = {}, label = "" }
end

local function filterField(parent, obj, tag, form)
	local f = obj.filter[tag.key]

	if isstring(f) then f = { op = "eq", v = f } obj.filter[tag.key] = f end

	local op = f and f.op or "eq"
	local row = parent:Add("MRPColumn")
	row:SetGap(MRP.Space.XXS)

	choiceField(row, tag.label, MRP_Quests.FilterOps, op, function(v)
		local old = obj.filter[tag.key]
		local keep = old and (istable(old.v) and table.concat(old.v, ", ") or tostring(old.v)) or nil

		obj.filter[tag.key] = keep and { op = v, v = (v == "in" or v == "not") and keep or keep } or nil

		buildForm(form)
	end, { help = tag.required and "Obligatoire pour cette action." or nil })

	local options = tag.options and suggest(tag.options) or {}

	if op == "eq" and #options > 0 then
		local choices = { { value = "", label = "Peu importe" } }

		for _, option in ipairs(options) do choices[#choices + 1] = option end

		choiceField(row, "Valeur", choices, f and tostring(f.v) or "", function(v)
			obj.filter[tag.key] = v ~= "" and { op = "eq", v = v } or nil
		end)

		return
	end

	local current = f and (istable(f.v) and table.concat(f.v, ", ") or tostring(f.v)) or ""
	local placeholder = (op == "in" or op == "not") and "valeurs séparées par des virgules"
		or ((op == "ge" or op == "le") and "un nombre" or "laisser vide pour ne pas filtrer")

	textField(row, "Valeur", current, function(v)
		v = string.Trim(string.lower(v))

		if v == "" then
			obj.filter[tag.key] = nil
		elseif op == "ge" or op == "le" then
			obj.filter[tag.key] = { op = op, v = tonumber((string.gsub(v, ",", "."))) or 0 }
		elseif op == "in" or op == "not" then
			obj.filter[tag.key] = { op = op, v = v }
		else
			obj.filter[tag.key] = { op = "eq", v = v }
		end
	end, { placeholder = placeholder,
		help = (op == "in" or op == "not") and #options > 0 and ("Valeurs possibles : " ..
			table.concat((function() local t = {} for i = 1, math.min(#options, 8) do t[i] = options[i].value end return t end)(), ", ")
			.. (#options > 8 and "…" or "")) or nil })
end

local function contextBlock(parent, obj)
	obj.ctx = obj.ctx or {}

	local ctx = obj.ctx

	choiceField(parent, "Moment", MRP_Quests.TimeChoices, ctx.time or "", function(v)
		ctx.time = v ~= "" and v or nil
	end)

	local zones = { { value = "", label = "Partout" } }

	for _, z in ipairs(suggest("zone")) do zones[#zones + 1] = z end

	choiceField(parent, "Dans le lieu", zones, ctx.zone or "", function(v)
		ctx.zone = v ~= "" and v or nil
	end)

	for _, flag in ipairs(MRP_Quests.Flags) do
		local current = ctx.flags and ctx.flags[flag.id]
		local value = current == true and "yes" or (current == false and "no" or "")

		choiceField(parent, flag.label, TRI, value, function(v)
			ctx.flags = ctx.flags or {}

			if v == "yes" then ctx.flags[flag.id] = true
			elseif v == "no" then ctx.flags[flag.id] = false
			else ctx.flags[flag.id] = nil end
		end)
	end
end

local function objectiveBlock(parent, step, position, form, single, isAch)
	local obj = step.objectives[position]
	local verbs = {}

	 
	 
	local shared = MRP_Quests.IsShared(draft.kind)

	for _, group in ipairs(MRP_Quests.VerbGroups) do
		for _, def in ipairs(MRP_Quests.VerbsByGroup()[group.id] or {}) do
			if (isAch or not def.allTime or def.id == obj.verb)
				and (shared or not def.sharedOnly or def.id == obj.verb) then
				verbs[#verbs + 1] = { value = def.id, label = group.label .. " - " .. def.label
					.. (def.allTime and " (succès seulement)" or "") }
			end
		end
	end

	if not single then
		local head = parent:Add("MRPRow")
		head:SetAlign("between")

		local label = head:Add("MRPLabel")
		label:SetRole("BodyStrong")
		label:SetText("Objectif " .. position)
		label:SizeToContentsX()

		if #step.objectives > 1 then
			smallButton(head, "Retirer", "trash", "ghost", function()
				table.remove(step.objectives, position)
				buildForm(form)
			end)
		end
	end

	choiceField(parent, "Action", verbs, obj.verb, function(v)
		obj.verb = v
		obj.filter = {}

		buildForm(form)
	end)

	local verb = MRP_Quests.VerbDef(obj.verb)

	if verb and verb.hint then note(parent, verb.hint) end

	 
	for _, tag in ipairs(verb and verb.tags or {}) do filterField(parent, obj, tag, form) end

	local unit = verb and verb.unit or "count"
	local unitHelp = unit == "time" and "En secondes : 1 800 pour trente minutes."
		or (unit == "money" and "En dollars." or (unit == "distance" and "En mètres : 10 000 pour 10 km." or nil))

	if not MRP_Quests.Kinds[draft.kind].tiers then
		numberField(parent, "Objectif", obj.goal, function(v) obj.goal = v end, { min = 1, help = unitHelp })
	end

	textField(parent, "Intitulé (facultatif)", obj.label, function(v) obj.label = v end,
		{ placeholder = "Abattre dix chênes à la scierie nord",
		  help = "Ce que lit le joueur. Vide : la phrase est écrite d'après l'action et ses filtres." })

	 
	local hasCtx = obj.ctx and not table.IsEmpty(obj.ctx)

	if obj.showCtx or hasCtx then
		divider(parent, "Contexte")
		contextBlock(parent, obj)
	else
		local row = buttonRow(parent)

		smallButton(row, "Ajouter un contexte (nuit, lieu, en service…)", "plus", "ghost", function()
			obj.showCtx = true
			buildForm(form)
		end)
	end
end

 
 
 

local function stepsBlock(body, form)
	local isAch = MRP_Quests.Kinds[draft.kind].tiers
	local steps = draft.steps

	sectionTitle(body, isAch and "Ce qui est compté" or (#steps > 1 and "Étapes" or "Ce qui est compté"))

	if not isAch and #steps > 1 then
		note(body, "Les étapes se font dans l'ordre ; tous les objectifs d'une étape se mènent de front. " ..
			"Chaque étape franchie verse sa récompense, la dernière verse la récompense finale.")
	end

	for s, step in ipairs(steps) do
		if #steps > 1 then
			divider(body, "Étape " .. s)

			local row = buttonRow(body)

			if s > 1 then
				smallButton(row, "Monter", "arrowup", "ghost", function()
					steps[s], steps[s - 1] = steps[s - 1], steps[s]
					buildForm(form)
				end)
			end

			if s < #steps then
				smallButton(row, "Descendre", "arrowdown", "ghost", function()
					steps[s], steps[s + 1] = steps[s + 1], steps[s]
					buildForm(form)
				end)
			end

			smallButton(row, "Retirer l'étape", "trash", "ghost", function()
				table.remove(steps, s)
				buildForm(form)
			end)

			textField(body, "Intitulé de l'étape", step.label, function(v) step.label = v end,
				{ placeholder = "Se présenter au chef de chantier" })
		end

		local single = #step.objectives == 1 and (isAch or #steps == 1)

		for o = 1, #step.objectives do
			objectiveBlock(body, step, o, form, single and #step.objectives == 1, isAch)
		end

		if not isAch and #step.objectives < CFG.MaxObjectives then
			local row = buttonRow(body)

			smallButton(row, "Ajouter un objectif à mener de front", "plus", "outline", function()
				step.objectives[#step.objectives + 1] = blankObjective()
				buildForm(form)
			end)
		end

		 
		 
		if #steps > 1 and s < #steps then
			step.reward = step.reward or blankReward()
			rewardBlock(body, step.reward, "Récompense de l'étape " .. s, form, false)
		end
	end

	if not isAch and #steps < CFG.MaxSteps then
		local row = buttonRow(body)

		smallButton(row, "Ajouter une étape", "plus", "outline", function()
			steps[#steps + 1] = { label = "", objectives = { blankObjective() }, reward = blankReward() }
			buildForm(form)
		end)
	end
end

 
 
 

 
local function normalize(d)
	d.filter = d.filter or {}
	d.jobs = d.jobs or {}
	d.tiers = d.tiers or {}
	d.reward = d.reward or blankReward()
	d.reward.extra = d.reward.extra or {}

	if not istable(d.steps) or #d.steps == 0 then
		d.steps = { { label = "", objectives = { {
			verb = d.verb or "connect", goal = d.goal or 1, filter = d.filter or {}, ctx = d.ctx or {}, label = "",
		} }, reward = blankReward() } }
	end

	for _, step in ipairs(d.steps) do
		step.reward = step.reward or blankReward()
		step.reward.extra = step.reward.extra or {}

		for _, obj in ipairs(step.objectives) do
			obj.filter = obj.filter or {}
			obj.ctx = obj.ctx or {}
			obj.label = obj.label or ""
		end
	end

	for _, tier in ipairs(d.tiers) do
		tier.reward = tier.reward or blankReward()
		tier.reward.extra = tier.reward.extra or {}
	end

	return d
end

buildForm = function(parent)
	empty(parent)

	if not draft then
		local e = parent:Add("MRPEmptyState")
		e:SetIcon("star")
		e:SetTitle("Aucune quête sélectionnée")
		e:SetDescription("Choisissez-en une à gauche, ou créez-en une nouvelle.")

		return
	end

	 
	 
	 
	draft.kind = MRP_Quests.Kind(draft.kind)
	draft.rarity = MRP_Quests.Rarity(draft.rarity)

	for _, step in ipairs(draft.steps) do
		for _, obj in ipairs(step.objectives) do
			if not MRP_Quests.ValidVerb(obj.verb) then
				obj.verb = "connect"
				obj.filter = {}
			end
		end
	end

	local kindDef = MRP_Quests.Kinds[draft.kind]
	local isAch = kindDef.tiers

	local body = parent:Add("MRPColumn")
	body:SetGap(MRP.Space.SM)

	 
	sectionTitle(body, "Identité")

	textField(body, "Titre", draft.title, function(v) draft.title = v end,
		{ placeholder = "Tournée du matin" })

	textField(body, "Description", draft.descr, function(v) draft.descr = v end,
		{ multiline = true, placeholder = "Ce que le joueur doit faire, en une phrase." })

	local kinds = {}

	for _, kind in ipairs(MRP_Quests.KindOrder) do
		kinds[#kinds + 1] = { value = kind, label = MRP_Quests.Kinds[kind].label }
	end

	choiceField(body, "Nature", kinds, draft.kind, function(v)
		draft.kind = v

		 
		 
		if MRP_Quests.Kinds[MRP_Quests.Kind(v)].tiers then
			local first = draft.steps[1].objectives[1]

			draft.steps = { { label = "", objectives = { first }, reward = blankReward() } }

			if #draft.tiers == 0 then
				draft.tiers = { { goal = first.goal or 10, label = "", reward = blankReward() } }
			end
		end

		buildForm(parent)
	end, { help = "Ponctuelle : se fait une fois, arrive seule quand ses conditions sont remplies "
		.. "(ou par le staff si elle est manuelle), et peut en ouvrir une autre." })

	local rarities = {}

	for _, id in ipairs(MRP_Quests.RarityOrder) do
		rarities[#rarities + 1] = { value = id, label = MRP_Quests.Rarities[id].label }
	end

	choiceField(body, "Rareté", rarities, draft.rarity, function(v) draft.rarity = v end,
		{ help = "Elle ne change aucune mécanique : elle annonce ce que l'effort vaut." })

	 
	sectionTitle(body, "Statut")

	toggleField(body, "Active", "Une quête inactive n'est plus tirée ni comptée.",
		draft.enabled, function(v) draft.enabled = v end)

	toggleField(body, "Brouillon",
		"Invisible des joueurs. Vous pouvez l'essayer sur vous (« Me la donner ») avant de la publier.",
		draft.draft, function(v) draft.draft = v end)

	toggleField(body, "Modèle",
		"Jamais jouée : elle sert de point de départ (« Dupliquer ») pour en écrire d'autres.",
		draft.template, function(v) draft.template = v end)

	if draft.kind == "story" then
		toggleField(body, "Manuelle", "N'arrive jamais seule : seul le staff la donne (animation, événement).",
			draft.manual, function(v) draft.manual = v end)
	end

	if isAch then
		toggleField(body, "Secrète",
			"Son titre et son texte ne descendent chez le joueur qu'au moment où il la décroche.",
			draft.hidden, function(v) draft.hidden = v end)
	end

	 
	stepsBlock(body, parent)

	if isAch then
		 
		local unit = (MRP_Quests.VerbDef(draft.steps[1].objectives[1].verb) or {}).unit
		local unitHelp = unit == "time" and "En secondes." or (unit == "distance" and "En mètres." or nil)

		sectionTitle(body, "Paliers")

		for position, tier in ipairs(draft.tiers) do
			local head = body:Add("MRPRow")
			head:SetAlign("between")

			local label = head:Add("MRPLabel")
			label:SetRole("BodyStrong")
			label:SetText("Palier " .. position)
			label:SizeToContentsX()

			smallButton(head, "Retirer", "trash", "ghost", function()
				table.remove(draft.tiers, position)
				buildForm(parent)
			end)

			numberField(body, "Objectif", tier.goal, function(v) tier.goal = v end,
				{ min = 1, help = unitHelp })

			textField(body, "Mention", tier.label, function(v) tier.label = v end,
				{ placeholder = "Millionnaire" })

			rewardBlock(body, tier.reward, "Récompense du palier " .. position, parent, true)
		end

		if #draft.tiers < CFG.MaxTiers then
			local row = buttonRow(body)

			smallButton(row, "Ajouter un palier", "plus", "outline", function()
				local last = draft.tiers[#draft.tiers]

				draft.tiers[#draft.tiers + 1] = {
					goal = last and last.goal * 10 or 10,
					label = "",
					reward = blankReward(),
				}

				buildForm(parent)
			end)
		end
	else
		rewardBlock(body, draft.reward, #draft.steps > 1 and "Récompense finale" or "Récompense", parent, false)
	end

	 
	sectionTitle(body, "Qui peut l'avoir")

	if MRP_Quests.IsShared(draft.kind) then
		note(body, "Toutes les organisations l'ont, chaque semaine. Ces conditions disent quels gestes de " ..
			"membres comptent ; les faits de l'organisation entière (territoire tenu, prise, coup) comptent toujours.")
	end

	numberField(body, "Niveau minimum", draft.minlevel, function(v) draft.minlevel = v end,
		{ max = 1000, help = "0 pour tout le monde." })

	numberField(body, "Grade minimum", draft.minrank, function(v) draft.minrank = v end,
		{ max = 50, help = "Grade dans le métier (jobranks). 0 pour tous." })

	local jobs = { { value = "", label = "Tous les métiers" } }

	for _, option in ipairs(suggest("job")) do jobs[#jobs + 1] = option end

	choiceField(body, "Métier requis", jobs, draft.jobs[1] or "", function(v)
		draft.jobs = v == "" and {} or { v }
	end, {
		help = "Une quête réservée à un métier n'est proposée qu'à un joueur " ..
			"qui le porte, et ne compte que tant qu'il le porte.",
	})

	if draft.kind == "story" then
		local stories = { { value = 0, label = "Aucune" } }

		for _, entry in ipairs(index or {}) do
			if entry.kind == "story" and entry.id ~= draft.id and not entry.template then
				stories[#stories + 1] = { value = entry.id, label = entry.title }
			end
		end

		choiceField(body, "Quête préalable", stories, draft.requires or 0, function(v)
			draft.requires = tonumber(v) or 0
		end, { help = "Celle-ci n'arrive qu'une fois l'autre terminée : c'est ce qui enchaîne une campagne." })
	end

	if MRP_Quests.HasCycles(draft.kind) and not MRP_Quests.IsShared(draft.kind) then
		numberField(body, "Poids de tirage", draft.weight, function(v) draft.weight = v end,
			{ min = 1, max = 1000, help = "100 par défaut. Le double sort deux fois plus souvent." })
	end
end

 
 
 

local function blankDraft()
	return normalize({
		id = 0,
		kind = "daily",
		title = "",
		descr = "",
		icon = "",
		jobs = {},
		tiers = {},
		reward = blankReward(),
		rarity = "common",
		minlevel = 0,
		minrank = 0,
		weight = 100,
		requires = 0,
		enabled = true,
		hidden = false,
		draft = true,
		template = false,
		manual = false,
	})
end

local function buildList(parent, form)
	empty(parent)

	local new = parent:Add("MRPButton")
	new:SetLabel("Nouvelle quête")
	new:SetIcon("plus")
	new:SetVariant("primary")
	new:SetFullWidth(true)
	new.DoClick = function()
		draft = blankDraft()
		selected = nil

		buildForm(form)
		buildList(parent, form)
	end

	local groups = {}

	for _, entry in ipairs(index or {}) do
		local key = entry.template and "template" or entry.kind

		groups[key] = groups[key] or {}

		local bucket = groups[key]
		bucket[#bucket + 1] = entry
	end

	local order = table.Copy(MRP_Quests.KindOrder)

	order[#order + 1] = "template"

	for _, kind in ipairs(order) do
		local bucket = groups[kind]

		if bucket and #bucket > 0 then
			local title = parent:Add("MRPSectionTitle")
			title:SetText(kind == "template" and "Modèles" or MRP_Quests.Kinds[kind].plural)

			for _, entry in ipairs(bucket) do
				local meta = not entry.enabled and "inactive"
					or (entry.draft and "brouillon")
					or (entry.steps and entry.steps > 1 and (entry.steps .. " étapes"))
					or MRP_Quests.Rarities[entry.rarity].label

				local item = parent:Add("MRPListItem")
				item:SetLabel(entry.title)
				item:SetIcon(entry.icon ~= "" and entry.icon or (MRP_Quests.Kinds[entry.kind] or {}).icon or "star")
				item:SetMeta(meta)
				item:SetMuted(not entry.enabled or entry.draft or entry.template)
				item:SetSelected(selected == entry.id)

				item.DoClick = function()
					selected = entry.id

					net.Start("mrp_quests.Fetch")
						net.WriteUInt(entry.id, 32)
					net.SendToServer()
				end
			end
		end
	end
end

 
 
 

local function buildZones(parent)
	empty(parent)

	note(parent, "Un lieu se pose à l'endroit où vous vous tenez. " ..
		"Placez-vous au centre de ce que vous voulez marquer, nommez-le, " ..
		"puis réglez son rayon.")

	local name = parent:Add("MRPTextEntry")
	name:SetPlaceholder("Nom du lieu")
	name:SetIcon("pin")

	local radius = parent:Add("MRPTextEntry")
	radius:SetPlaceholder("Rayon en unités (256 par défaut)")
	radius:SetNumeric(true)

	local reveal = parent:Add("MRPToggle")
	reveal:SetLabel("Montrer le lieu au joueur")
	reveal:SetDescription("Décoché, le joueur voit le nom mais pas la position : " ..
		"c'est la différence entre « rends-toi à » et « trouve ».")
	reveal:SetChecked(true, true)

	local place = parent:Add("MRPButton")
	place:SetLabel("Poser ici")
	place:SetIcon("plus")
	place:SetVariant("primary")
	place:SetFullWidth(true)
	place.DoClick = function()
		net.Start("mrp_quests.ZoneSave")
			MRP.Net.WriteTable({
				id = 0,
				here = true,
				name = name:GetValue(),
				radius = tonumber(radius:GetValue()) or 256,
				reveal = reveal:GetChecked(),
			})
		net.SendToServer()

		name:SetValue("")
	end

	local title = parent:Add("MRPSectionTitle")
	title:SetText("Lieux posés")

	local zones = MRP_Quests.ZoneList or {}

	if #zones == 0 then
		local e = parent:Add("MRPEmptyState")
		e:SetIcon("pin")
		e:SetTitle("Aucun lieu")
		e:SetDescription("Posez-en un pour écrire des quêtes de déplacement.")

		return
	end

	for _, zone in ipairs(zones) do
		local item = parent:Add("MRPListItem")
		item:SetLabel(zone.name)
		item:SetIcon("pin")
		item:SetMeta(zone.radius and (zone.radius .. " u") or "caché")

		item.DoClick = function()
			MRP.Confirm("Supprimer ce lieu ?",
				("« %s » sera retiré. Les quêtes qui s'y réfèrent cesseront d'être tirées.")
					:format(zone.name), function()
				net.Start("mrp_quests.ZoneDelete")
					net.WriteUInt(zone.id, 32)
				net.SendToServer()
			end)
		end
	end
end

 
 
 

local function test(action)
	if not draft or draft.id == 0 then
		return MRP.Notify("Enregistrez la quête avant de l'essayer.", "warning")
	end

	net.Start("mrp_quests.Test")
		MRP.Net.WriteString(action, 8)
		net.WriteUInt(draft.id, 32)
	net.SendToServer()
end

local function staffGive(scope, who)
	net.Start("mrp_quests.Staff")
		MRP.Net.WriteString("give", 8)
		MRP.Net.WriteString(scope, 8)
		MRP.Net.WriteString(who or "", 64)
		net.WriteUInt(draft.id, 32)
	net.SendToServer()
end

local function give()
	if not draft or draft.id == 0 then
		return MRP.Notify("Enregistrez la quête avant de la donner.", "warning")
	end

	if draft.draft or draft.template then
		return MRP.Notify("Un brouillon ou un modèle ne se donne pas : publiez-la d'abord.", "warning")
	end

	MRP.Choose("Donner « " .. draft.title .. " »", {
		{ label = "À un joueur", icon = "user" },
		{ label = "À tout un métier", icon = "license" },
		{ label = "À tout le serveur", icon = "users" },
	}, function(i)
		if i == 1 then
			local list = player.GetHumans()

			table.sort(list, function(a, b) return string.lower(MRP.NomStaff(a)) < string.lower(MRP.NomStaff(b)) end)

			local choices = {}

			for k, p in ipairs(list) do choices[k] = { label = MRP.NomStaff(p), icon = "user" } end

			MRP.Choose("À quel joueur ?", choices, function(k)
				local p = list[k]

				if IsValid(p) then staffGive("player", tostring(p:UserID())) end
			end)
		elseif i == 2 then
			local jobs = suggest("job")
			local choices = {}

			for k, j in ipairs(jobs) do choices[k] = { label = j.label, icon = "license" } end

			MRP.Choose("À quel métier ?", choices, function(k)
				if jobs[k] then staffGive("job", jobs[k].value) end
			end)
		else
			MRP.Confirm("Donner à tout le serveur ?",
				("« %s » arrive chez tous les joueurs connectés, à zéro."):format(draft.title),
				function() staffGive("all") end)
		end
	end)
end

local function duplicate(form, list)
	if not draft then return end

	local copy = table.Copy(draft)

	copy.id = 0
	copy.title = draft.template and draft.title or (draft.title .. " (copie)")
	copy.template = false
	copy.draft = true

	draft = normalize(copy)
	selected = nil

	buildForm(form)
	buildList(list, form)

	MRP.Notify("Copie prête : elle part en brouillon à l'enregistrement.", "info")
end

 
 
 

local function askIndex()
	net.Start("mrp_quests.Fetch")
		net.WriteUInt(0, 32)
	net.SendToServer()
end

net.Receive("mrp_quests.Def", function()
	local packet = MRP.Net.ReadTable(48000)

	if not istable(packet) then return end

	if packet.list then
		index = packet.list

		if IsValid(frame) and IsValid(frame.List) then
			buildList(frame.List, frame.Form)
		end

		return
	end

	if packet.def and IsValid(frame) then
		draft = normalize(packet.def)

		buildForm(frame.Form)
		buildList(frame.List, frame.Form)
	end
end)

function MRP_Quests.OpenEditor()
	if IsValid(frame) then
		frame:Close()

		return
	end

	draft, selected = nil, nil

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Éditeur de quêtes")
	frame:SetSubtitle("Des étapes, des objectifs, des récompenses")
	frame:SetIcon("edit")
	frame:SetResponsiveSize(0.7, 0.85, 980, 640, 1500, 1040)
	frame:Open()

	frame.Tabs = vgui.Create("MRPTabs", frame.Body)
	frame.Tabs:Dock(TOP)
	frame.Tabs:AddTab("quests", "Quêtes et succès", "star")
	frame.Tabs:AddTab("zones", "Lieux", "pin")

	local footer = vgui.Create("MRPRow", frame.Body)
	footer:Dock(BOTTOM)
	footer:SetAlign("between")
	footer:SetGap(MRP.Space.XS)

	local left = footer:Add("MRPRow")
	left:SetGap(MRP.Space.XS)

	local remove = left:Add("MRPButton")
	remove:SetLabel("Supprimer")
	remove:SetVariant("danger")
	remove:SetIcon("trash")
	remove:SizeToLabel()
	remove.DoClick = function()
		if not draft or draft.id == 0 then
			return MRP.Notify("Cette quête n'est pas encore enregistrée", "warning")
		end

		MRP.Confirm("Supprimer cette quête ?",
			("« %s » sera retirée, ainsi que la progression de tous les joueurs à son sujet.")
				:format(draft.title), function()
			net.Start("mrp_quests.Delete")
				net.WriteUInt(draft.id, 32)
			net.SendToServer()

			draft, selected = nil, nil

			buildForm(frame.Form)

			timer.Simple(0.3, askIndex)
		end)
	end

	smallButton(left, "Dupliquer", "layers", "secondary", function() duplicate(frame.Form, frame.List) end)
	smallButton(left, "Me la donner", "play", "secondary", function() test("give") end)
	smallButton(left, "Forcer l'étape", "chevronright", "secondary", function() test("step") end)
	smallButton(left, "Donner…", "users", "secondary", give)

	 
	 
	local kids, width = left:GetChildren(), 0

	for _, child in ipairs(kids) do width = width + child:GetWide() end

	left:SetWide(width + MRP.S(MRP.Space.XS) * math.max(0, #kids - 1))
	left:SizeToChildren()

	local save = footer:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetVariant("primary")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		if not draft then return end

		local payload = table.Copy(draft)

		for _, step in ipairs(payload.steps or {}) do
			for _, obj in ipairs(step.objectives or {}) do obj.showCtx = nil end
		end

		net.Start("mrp_quests.Save")
			MRP.Net.WriteTable(payload)
		net.SendToServer()

		timer.Simple(0.3, askIndex)
	end

	local split = vgui.Create("MRPPanel", frame.Body)
	split:Dock(FILL)
	split:SetVariant("ghost")
	split:DockMargin(0, MRP.S(MRP.Space.XS), 0, MRP.S(MRP.Space.XS))

	frame.List = vgui.Create("MRPScrollPanel", split)
	frame.List:Dock(LEFT)
	frame.List:SetWide(MRP.S(300))
	frame.List:SetItemSpacing(MRP.Space.XXS)

	frame.Form = vgui.Create("MRPScrollPanel", split)
	frame.Form:Dock(FILL)
	frame.Form:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	frame.Form:SetItemSpacing(MRP.Space.XS)

	frame.Zones = vgui.Create("MRPScrollPanel", split)
	frame.Zones:Dock(FILL)
	frame.Zones:SetItemSpacing(MRP.Space.XS)
	frame.Zones:SetVisible(false)

	frame.Tabs.OnTabChanged = function(_, id)
		local quests = id == "quests"

		frame.List:SetVisible(quests)
		frame.Form:SetVisible(quests)
		frame.Zones:SetVisible(not quests)
		footer:SetVisible(quests)

		if not quests then buildZones(frame.Zones) end
	end

	 
	 
	 
	frame.Tabs:SetMemory("mrp_quests.editor")
	frame.Tabs:OnTabChanged(frame.Tabs:GetActiveTab())

	buildForm(frame.Form)
	askIndex()
end

concommand.Add("mrp_quests_editor", function() MRP_Quests.OpenEditor() end)

net.Receive("mrp_quests.Editor", function() MRP_Quests.OpenEditor() end)

hook.Add("MRP_Quests.CatalogChanged", "MRP_Quests.Editor", function()
	if IsValid(frame) and IsValid(frame.Zones) and frame.Zones:IsVisible() then
		buildZones(frame.Zones)
	end
end)

