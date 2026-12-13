-- oink.industries
-- lua source: addons/mrp_reprise/lua/mrp_reprise/cl_reprise.lua








local R = MRP_Reprise

local MAX_READ = 64000

local function money(n) return MRP.Money and MRP.Money(n) or (tostring(n) .. " $") end

local function date(t)
	t = tonumber(t) or 0
	if t <= 0 then return "" end
	return os.date("%d/%m %H:%M", t)
end

local function send(netName, bits, op, id)
	net.Start(netName)
		net.WriteUInt(op, bits)
		if id then net.WriteUInt(id, 32) end
	net.SendToServer()
end

 
 
 

local function choosePlacement(row)
	 
	local options = { { label = "Poser devant moi", icon = "check", data = "poser" } }
	if row.r ~= false then
		options[2] = { label = "Être remboursé " .. money(row.p), icon = "money", data = "rembourser" }
	end

	MRP.Choose(row.l, options, function(_, _, what)
		if what == "poser" then
			send(R.NetJoueur, R.J_BITS, R.J_POSER, row.id)
		elseif what == "rembourser" then
			MRP.Confirm("Être remboursé ?", ("%s contre %s. L'objet et ce qu'il contenait ne reviendront pas."):format(row.l, money(row.p)),
				function() send(R.NetJoueur, R.J_BITS, R.J_REMBOURSER, row.id) end,
				{ confirmLabel = "Me rembourser" })
		end
	end, { subtitle = "Visez le sol où le poser, puis choisissez." })
end

net.Receive(R.NetAVous, function()
	local rows = MRP.Net.ReadTable(MAX_READ)
	if not istable(rows) or #rows == 0 then return end

	local choices = {}
	for _, row in ipairs(rows) do
		if istable(row) then
			local label = row.r == false and tostring(row.l) or ("%s, %s"):format(tostring(row.l), money(row.p))
			choices[#choices + 1] = { label = label, icon = "layers", data = row }
		end
	end

	MRP.Choose("Vos objets à reposer", choices, function(_, _, row)
		if istable(row) then choosePlacement(row) end
	end, { subtitle = "Leur place n'est plus libre." })
end)

 
 
 

 
local LABELS = {
	vivant = "en jeu", a_rendre = "en attente", a_poser = "à reposer",
	a_rembourser = "à créditer", attente_staff = "à valider",
	rembourse = "remboursé", clos = "terminé",
}

local EVENTS = {
	achat = "Achat", amelioration = "Amélioration", montage = "Montage", ferme = "Fin",
	crash = "Crash", mis_de_cote = "Mis de côté", a_poser = "À reposer", rendu = "Rendu",
	rembourse = "Remboursé", attente_staff = "À valider", staff_rembourse = "Remboursé (équipe)",
	staff_rendre = "Rendu (équipe)",
}

 
local function author(a)
	a = tostring(a or "")
	return (string.gsub(a, "%s*%(%d+%)$", ""))
end

local function staffActions(info, row)
	local choices = {}
	local can = row.e ~= "rembourse" and row.e ~= "a_rembourser"

	if info.rendre and (row.e == "a_rendre" or row.e == "a_poser") then
		choices[#choices + 1] = { label = "Rendre maintenant", icon = "refresh", data = "rendre" }
	end

	if info.rembourser and can then
		choices[#choices + 1] = { label = "Rembourser " .. money(row.p), icon = "money", data = "rembourser" }
	end

	if #choices == 0 then
		choices[1] = { label = "Aucun geste possible sur cette ligne", icon = "info", data = "rien" }
	end

	local detail = ("N° %d, acheté le %s, %s"):format(row.id, date(row.c), LABELS[row.e] or row.e)

	MRP.Choose(row.l, choices, function(_, _, what)
		if what == "rendre" then
			send(R.NetStaff, R.OP_BITS, R.OP_RENDRE, row.id)
		elseif what == "rembourser" then
			MRP.Confirm("Rembourser cet objet ?",
				("%s : %s versés au joueur. S'il est encore en jeu, l'objet est retiré."):format(row.l, money(row.p)),
				function() send(R.NetStaff, R.OP_BITS, R.OP_REMBOURSER, row.id) end,
				{ confirmLabel = "Rembourser", variant = "danger" })
		end
	end, { subtitle = detail })
end

local function showList(info)
	local choices = {}

	for _, row in ipairs(info.rows or {}) do
		if istable(row) then
			choices[#choices + 1] = {
				label = ("%s, %s, %s"):format(tostring(row.l), money(row.p), LABELS[row.e] or tostring(row.e)),
				icon = row.e == "attente_staff" and "warning" or (row.e == "vivant" and "check" or "layers"),
				data = row,
			}
		end
	end

	if #choices == 0 then
		choices[1] = { label = "Aucun objet suivi pour ce joueur", icon = "info", data = false }
	end

	table.insert(choices, 1, { label = "Journal de ce joueur", icon = "clock", data = "journal" })

	MRP.Choose("Objets de " .. tostring(info.nom), choices, function(_, _, row)
		if row == "journal" then
			net.Start(R.NetStaff)
				net.WriteUInt(R.OP_JOURNAL, R.OP_BITS)
				MRP.Net.WriteString(tostring(info.sid), 64)
			net.SendToServer()
		elseif istable(row) then
			staffActions(info, row)
		end
	end, { subtitle = ("%s. Les plus urgents d'abord."):format(tostring(info.sid)) })
end

local function showJournal(info)
	local choices = {}

	for _, row in ipairs(info.rows or {}) do
		if istable(row) then
			local what = EVENTS[row.q] or tostring(row.q)
			local amount = (tonumber(row.m) or 0) > 0 and (", " .. money(row.m)) or ""
			choices[#choices + 1] = { label = ("%s %s%s"):format(date(row.at), what, amount), data = row }
		end
	end

	if #choices == 0 then choices[1] = { label = "Journal vide", data = false } end

	MRP.Choose("Journal", choices, function(_, _, row)
		if not istable(row) then return end
		local parts = { ("N° %d"):format(tonumber(row.o) or 0) }
		if row.a ~= "" then parts[#parts + 1] = "par " .. author(row.a) end
		if row.d ~= "" then parts[#parts + 1] = tostring(row.d) end
		MRP.Choose(EVENTS[row.q] or tostring(row.q), { { label = "Fermer", data = false } }, nil,
			{ subtitle = table.concat(parts, ", ") })
	end, { subtitle = tostring(info.sid) })
end

net.Receive(R.NetListe, function()
	local info = MRP.Net.ReadTable(MAX_READ)
	if not istable(info) then return end

	if info.kind == "journal" then return showJournal(info) end
	showList(info)
end)

