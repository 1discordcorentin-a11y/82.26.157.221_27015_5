-- oink.industries
-- lua source: addons/mrp_inventory/lua/mrp_inventory/cl_rules.lua









MRP_Inventory = MRP_Inventory or {}









function MRP_Inventory.OpenJobTools()
	local rows = {}

	for class, source in pairs(MRP_Inventory.JobTools()) do
		local stored = weapons.GetStored(class)
		local name = stored and isstring(stored.PrintName) and stored.PrintName ~= "" and stored.PrintName or class

		rows[#rows + 1] = { label = ("%s - %s"):format(name, tostring(source)), data = { class = class, name = name }, icon = "tool" }
	end

	if #rows == 0 then return MRP.Notify("Aucun outil de métier reconnu pour l'instant.", "info") end

	table.sort(rows, function(a, b) return a.label < b.label end)

	MRP.Choose(("Outils de métier reconnus (%d)"):format(#rows), rows, function(_, _, data)
		MRP.Confirm(("Exclure %s ?"):format(data.name),
			"Elle se rangera de nouveau dans les sacs. Un exemplaire remis par un métier reste refusé.",
			function()
				local current = MRP.Settings.Get("mrp_inventory", "job_tools_except")
				local copy = istable(current) and table.Copy(current) or {}

				copy[#copy + 1] = { key = data.class, value = "Exclu depuis la liste" }
				MRP.Settings.Push("mrp_inventory", "job_tools_except", copy)
			end,
			{ confirmLabel = "Exclure" })
	end, { subtitle = "Ils ne se rangent jamais : chaque métier les rend à la prise de poste." })
end









local function append(key, rows)
	local current = MRP.Settings.Get("mrp_inventory", key)
	local copy = istable(current) and table.Copy(current) or {}

	local have = {}
	for _, r in ipairs(copy) do if istable(r) and r.key then have[r.key] = true end end

	for _, r in ipairs(rows) do
		if not have[r.key] then copy[#copy + 1] = r have[r.key] = true end
	end

	MRP.Settings.Push("mrp_inventory", key, copy)
end

function MRP_Inventory.OpenPendingWeapons()
	local pending = MRP_Inventory.PendingWeapons()

	if #pending == 0 then
		return MRP.Notify("Aucune arme nouvelle : tout a déjà été décidé.", "info")
	end

	local choices = {}
	for _, w in ipairs(pending) do
		choices[#choices + 1] = { label = w.name, search = w.class, data = w }
	end

	local function refuseRest(chosen)
		local kept = {}
		for _, w in ipairs(chosen or {}) do kept[w.class] = true end

		local rest = {}
		for _, w in ipairs(pending) do
			if not kept[w.class] then rest[#rest + 1] = { key = w.class, value = w.name } end
		end

		if #rest == 0 then return end

		MRP.Confirm(("Refuser les %d autres ?"):format(#rest),
			"Elles rejoignent « Armes qui ne se rangent pas » et quittent la liste d'attente. Vous pourrez en retirer une plus tard pour l'autoriser.",
			function() append(MRP_Inventory.WeaponsKey, rest) end,
			{ confirmLabel = "Refuser", cancelLabel = "Plus tard" })
	end

	MRP.ChooseMany(("Armes nouvelles (%d)"):format(#pending), choices, function(chosen)
		local rows = {}
		for _, w in ipairs(chosen) do rows[#rows + 1] = { key = w.class, value = "" } end

		append(MRP_Inventory.ValidatedKey, rows)
		MRP.Notify(("%d arme(s) autorisée(s) dans le sac."):format(#rows), "success")

		refuseRest(chosen)
	end, {
		subtitle = "Cochez celles qui peuvent aller dans le sac. Les autres restent refusées.",
		confirmLabel = "Autoriser",
		placeholder = "Rechercher une arme...",
	})
end

