-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/cl_admin.lua









local P = MRP_Police

local NET = "mrp_police.Staff"

local function send(action, write)
	net.Start(NET)
		MRP.Net.WriteString(action, 16)
		if write then write() end
	net.SendToServer()
end

local function minutes(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	return ("%d min %02d"):format(math.floor(s / 60), s % 60)
end

 
 
 

local frames = {}

local function listFrame(key, title, subtitle, emptyIcon, emptyTitle)
	if IsValid(frames[key]) then frames[key]:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle(title)
	f:SetSubtitle(subtitle)
	f:SetResponsiveSize(0.36, 0.6, 520, 420, 760, 820)
	f:Open()
	frames[key] = f

	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)

	scroll.Empty = function()
		local empty = vgui.Create("MRPEmptyState", scroll)
		empty:Dock(TOP)
		empty:SetTall(MRP.S(220))
		empty:SetIcon(emptyIcon)
		empty:SetTitle(emptyTitle)
	end

	return f, scroll
end

local function item(scroll, label, meta, icon, metaColor)
	local row = scroll:Add("MRPListItem")
	row:Dock(TOP)
	row:SetLabel(label)
	row:SetMeta(meta)
	row:SetIcon(icon)
	if metaColor then row:SetMetaColor(metaColor) end
	return row
end

 
 
 

function P.StaffLiberer()
	send("cibles", function() MRP.Net.WriteString("menottes", 12) end)
end

function P.StaffRelacher()
	send("cibles", function() MRP.Net.WriteString("detenus", 12) end)
end

function P.StaffJournal()
	send("journal")
end

function P.StaffCasier()
	local choices = {}

	for _, ply in player.Iterator() do
		choices[#choices + 1] = { label = MRP.NomStaff(ply), data = ply:SteamID64(), icon = "user" }
	end

	table.SortByMember(choices, "label", true)

	MRP.Choose("Casier d'un joueur", choices, function(_, _, sid)
		send("casier", function() MRP.Net.WriteString(sid, 20) end)
	end, { subtitle = "Joueurs connectés" })
end

function P.StaffCellules()
	send("cellules")
end

 
 
 

local function chooseTarget(rows, title, empty, subtitle, action, verb)
	if #rows == 0 then return MRP.Notify(empty, "info") end

	local choices = {}

	for _, r in ipairs(rows) do
		local label = r.nick
		if r.restant then label = ("%s, encore %s"):format(r.nick, minutes(r.restant)) end
		choices[#choices + 1] = { label = label, data = r, icon = "user" }
	end

	MRP.Choose(title, choices, function(_, _, r)
		MRP.Confirm(("%s %s ?"):format(verb, r.nick), subtitle, function()
			send(action, function() MRP.Net.WriteString(r.sid, 20) end)
		end, { confirmLabel = verb })
	end)
end

local handlers = {}

handlers.menottes = function(rows)
	chooseTarget(rows, "Libérer un joueur menotté", "Personne n'est menotté.",
		"Ses menottes s'ouvrent d'office ; c'est noté au journal.", "liberer", "Libérer")
end

handlers.detenus = function(rows)
	chooseTarget(rows, "Relâcher un détenu", "Personne n'est en prison.",
		"Il sort de prison tout de suite, sa peine est close au casier ; c'est noté au journal.", "relacher", "Relâcher")
end

handlers.journal = function(rows)
	local _, scroll = listFrame("journal", "Journal de la police", "Les 50 derniers événements", "menu", "Journal vide")

	if #rows == 0 then return scroll.Empty() end

	for _, r in ipairs(rows) do
		local who = r.target ~= "-" and (r.agent .. " → " .. r.target) or r.agent
		local label = r.detail ~= "" and (who .. " - " .. r.detail) or who
		item(scroll, label, os.date("%d/%m %H:%M", r.t) .. "  " .. r.kind, "shield")
	end
end

 
local STATUT = {
	en_cours = "Warning", evadee = "Danger",
	purgee = "Success", reprise = "Success", fusionnee = "Success",
	liberee = "Primary", caution = "Primary",
}

handlers.casier = function(d)
	local rows = istable(d.rows) and d.rows or {}
	local _, scroll = listFrame("casier", "Casier de " .. tostring(d.nick), ("%d condamnation%s"):format(#rows, #rows > 1 and "s" or ""),
		"shield", "Casier vierge")

	if #rows == 0 then return scroll.Empty() end

	for _, r in ipairs(rows) do
		local label = ("%s - %s min - %s $"):format(r.chefs ~= "" and r.chefs or "-", math.Round(r.minutes or 0, 1),
			string.Comma(r.amende or 0))
		if (r.impaye or 0) > 0 then label = label .. (" (impayé %s $)"):format(string.Comma(r.impaye)) end
		if r.motif and r.motif ~= "" then label = label .. " - " .. r.motif end

		item(scroll, label, os.date("%d/%m %H:%M", r.t) .. "  " .. tostring(r.statut), "lock", STATUT[r.statut] and MRP.Color[STATUT[r.statut]])
	end
end

handlers.cellules = function(rows)
	 
	 
	local _, scroll = listFrame("cellules", "Cellules de la prison",
		game.GetMap() .. " - poser, renommer, retirer : éditeur de pose (" .. MRP.Keys.Of("mrp_pose") .. ")",
		"lock", "Aucune cellule sur cette carte")

	if #rows == 0 then return scroll.Empty() end

	for _, c in ipairs(rows) do
		item(scroll, c.nom, c.occupant and ("occupée : " .. c.occupant) or "libre", "lock",
			c.occupant and MRP.Color.Warning or MRP.Color.Success)
	end
end

net.Receive(NET, function()
	local kind = MRP.Net.ReadString(16)
	local data = MRP.Net.ReadTable(60000)

	if istable(data) and handlers[kind] then handlers[kind](data) end
end)

