-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_permaweapons/cl_admin.lua


















MRP_Perma = MRP_Perma or {}

local P = MRP_Perma
local CFG = P.Config

 
 
P.Admin = P.Admin or { packs = {}, holders = {}, player = nil, journal = nil }

local A = P.Admin

local ACTIONS = {
	give = { "Attribué", MRP.Color.Success },
	take = { "Retiré", MRP.Color.Danger },
	noop = { "Sans effet", MRP.Color.TextMuted },
	create = { "Pack créé", MRP.Color.Info },
	edit = { "Pack modifié", MRP.Color.Info },
	delete = { "Pack supprimé", MRP.Color.Warning },
	seize = { "Saisie (organisation)", MRP.Color.Warning },
}

local SOURCES = {
	console = "Console (Tebex)", admin = "Gestionnaire",
	detecteur = "Détecteur", fouille = "Fouille", braquage = "Braquage",
}

local function date(ts)
	return os.date("%d/%m/%Y %H:%M", tonumber(ts) or 0)
end

local function packName(id)
	for _, pack in ipairs(A.packs) do
		if pack.id == id then return pack.name end
	end

	return id .. " (supprimé)"
end

 
 
 

 
local function title(parent, text)
	local label = parent:Add("MRPSectionTitle")
	label:SetText(text)

	return label
end

 
local function help(parent, text, color)
	local label = parent:Add("MRPLabel")
	label:SetRole("Small")
	label:SetColor(color or MRP.Color.TextMuted)
	label:SetWrap(true)
	label:SetAutoHeight(true)
	label:SetText(text)

	return label
end

 
 
 
local function placeholder(parent, icon, title, text) return MRP.UI.Placeholder(parent, icon, title, text) end

 
 
 
 
 
local function card(parent)
	local pad = MRP.Space.SM

	local c = parent:Add("MRPPanel")
	c:SetVariant("elevated")
	c:SetRadius(MRP.Radius.MD)
	c:SetPadding(pad)

	local col = vgui.Create("MRPColumn", c)
	col:Dock(TOP)
	col:SetGap(MRP.Space.XS)

	c.PerformLayout = function(self)
		local wanted = col:GetTall() + MRP.S(pad) * 2

		if math.abs(wanted - self:GetTall()) > 0.5 then
			self:SetTall(wanted)
			self:InvalidateParent()
		end
	end

	return c, col
end

 
local function actions(parent)
	local row = parent:Add("MRPRow")
	row:SetAlign("right")
	row:SetGap(MRP.Space.XS)

	return row
end

local function button(row, label, icon, variant, onClick, size)
	local b = row:Add("MRPButton")
	b:SetVariant(variant or "secondary")
	if size then b:SetButtonSize(size) end
	b:SetLabel(label)
	if icon then b:SetIcon(icon) end
	b:SizeToLabel()
	b.DoClick = onClick

	return b
end

 
 
 

local function request(name, write)
	net.Start(name)
		if write then write() end
	net.SendToServer()
end

local listeners = {}

local function changed(what)
	if listeners[what] then listeners[what]() end
end

net.Receive("mrp_perma.Catalog", function()
	local data = MRP.Net.ReadTable(60000)
	if not istable(data) then return end

	A.packs = istable(data.packs) and data.packs or {}
	A.holders = {}

	 
	 
	for _, h in ipairs(istable(data.holders) and data.holders or {}) do
		if istable(h) and isstring(h.id) then A.holders[h.id] = tonumber(h.n) or 0 end
	end

	changed("catalog")
end)

net.Receive("mrp_perma.Player", function()
	local data = MRP.Net.ReadTable(60000)
	if not istable(data) then return end

	A.player = data

	changed("player")
end)

net.Receive("mrp_perma.Journal", function()
	local data = MRP.Net.ReadTable(60000)
	if not istable(data) then return end

	A.journal = data

	changed("journal")
end)

 
 
 

 
 
 
local function installed()
	local out = {}

	local function push(class)
		if not P.ClassUsable(class) then return end

		out[#out + 1] = { class = class, name = P.ClassName(class), tfa = P.IsTFAClass(class) }
	end

	for _, w in ipairs(weapons.GetList()) do
		local class = w.ClassName

		if isstring(class) and not string.find(class, "base", 1, true) then push(class) end
	end

	for class in pairs(CFG.EngineWeapons) do push(class) end

	table.sort(out, function(a, b) return MRP.Fold(a.name) < MRP.Fold(b.name) end)

	return out
end

 
 
 
 
local function pickWeapon(exclude, onPick)
	local dialog = vgui.Create("MRPFrame")
	dialog:SetTitle("Ajouter une arme")
	dialog:SetSubtitle("Armes installées sur le serveur")
	dialog:SetResponsiveSize(0.36, 0.62, 460, 420, 700, 820)
	dialog:Open()

	local search = vgui.Create("MRPSearch", dialog.Body)
	search:Dock(TOP)
	search:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	search:SetPlaceholder("Nom ou classe…")

	local list = vgui.Create("MRPScrollPanel", dialog.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	local pool = installed()

	local function fill(filter)
		list:GetCanvas():Clear()

		filter = MRP.Fold(filter or "")

		for _, w in ipairs(pool) do
			local hay = MRP.Fold(w.name .. " " .. w.class)

			if not exclude[w.class] and (filter == "" or string.find(hay, filter, 1, true)) then
				local row = list:Add("MRPListItem")
				row:SetLabel(w.name)
				row:SetMeta(w.tfa and (w.class .. " (TFA)") or w.class)
				row:SetIcon("weapon")
				row.DoClick = function()
					dialog:Close()
					onPick(w.class)
				end
			end
		end

		list:InvalidateLayout(true)
	end

	search.OnSearch = function(_, text) fill(text) end

	fill("")
	search:RequestFocus()
end

 
 
 

 
local function draftOf(pack)
	local draft = { isNew = pack == nil, id = pack and pack.id or "", name = pack and pack.name or "", items = {} }

	for _, item in ipairs(pack and pack.items or {}) do
		local atts = {}

		for _, att in ipairs(item.atts or {}) do atts[att] = true end

		draft.items[#draft.items + 1] = { class = item.class, atts = atts }
	end

	return draft
end

 
local function packOf(draft)
	local items = {}

	for _, item in ipairs(draft.items) do
		local atts = {}

		for att in pairs(item.atts) do atts[#atts + 1] = att end

		table.sort(atts)

		items[#items + 1] = { class = item.class, atts = atts }
	end

	return { id = draft.id, name = draft.name, items = items }
end

local function buildPacks(page)
	local draft = nil    
	local refreshList, showDraft

	 
	local left = vgui.Create("MRPPanel", page)
	left:Dock(LEFT)
	left:SetWide(MRP.S(320))
	left:SetVariant("sunken")
	left:SetPadding(MRP.Space.XS)

	local newPack = vgui.Create("MRPButton", left)
	newPack:Dock(BOTTOM)
	newPack:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	newPack:SetVariant("secondary")
	newPack:SetIcon("plus")
	newPack:SetLabel("Nouveau pack")

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	 
	local right = vgui.Create("Panel", page)
	right:Dock(FILL)
	right:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	right.Paint = function() end

	local empty = vgui.Create("MRPEmptyState", right)
	empty:Dock(FILL)
	empty:SetIcon("weapon")
	empty:SetTitle("Aucun pack sélectionné")
	empty:SetDescription("Un pack est un produit de la boutique : une ou "
		.. "plusieurs armes, chacune avec ses accessoires. Il s'attribue à un "
		.. "SteamID par la commande Tebex ou depuis l'onglet Joueurs.")

	local footer = vgui.Create("MRPRow", right)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("right")
	footer:SetGap(MRP.Space.XS)

	local detail = vgui.Create("MRPScrollPanel", right)
	detail:Dock(FILL)
	detail:SetItemSpacing(MRP.Space.XS)

	local remove = button(footer, "Supprimer", "trash", "danger")
	local save = button(footer, "Enregistrer", "check", "primary")

	 
	local status    

	local function updateStatus()
		if not IsValid(status) or not draft then return end

		local _, why = P.CleanPack(packOf(draft))

		status:SetText(why and ("À corriger : " .. why) or "Pack valide.")
		status:SetColor(why and MRP.Color.Warning or MRP.Color.Success)
	end

	local function weaponCard(index, item)
		local c, col = card(detail)

		local head = col:Add("MRPRow")
		head:SetAlign("between")

		local name = head:Add("MRPLabel")
		name:SetRole("BodyStrong")
		name:SetText(P.ClassName(item.class))
		name:SizeToContentsX()

		local drop = head:Add("MRPIconButton")
		drop:SetIcon("trash")
		drop:SetButtonSize(34)
		drop:MRPTooltip("Retirer cette arme du pack")
		drop.DoClick = function()
			table.remove(draft.items, index)
			showDraft()
		end

		local class = col:Add("MRPLabel")
		class:SetRole("MonoSmall")
		class:SetColor(MRP.Color.TextMuted)
		class:SetText(item.class)

		local slots = MRP.Weapon.Slots(item.class)

		if #slots == 0 then
			help(col, "Arme sans accessoires : elle est remise telle quelle.")

			return c
		end

		help(col, "Un accessoire au plus par emplacement. Ce qui est coché est "
			.. "monté à chaque apparition, et ne se retire pas.")

		for _, slot in ipairs(slots) do
			local caption = col:Add("MRPLabel")
			caption:SetRole("Caption")
			caption:SetColor(MRP.Color.TextSoft)
			caption:SetText(string.upper(MRP.Weapon.SlotLabel(item.class, slot)))

			local grid = col:Add("MRPGrid")
			grid:SetMinColumn(230)
			grid:SetGap(MRP.Space.XXS)

			local boxes = {}

			for _, id in ipairs(slot.atts) do
				local info = MRP.Weapon.AttInfo(id)

				local box = vgui.Create("MRPCheckBox", grid)
				box:SetLabel(info and info.name or id)
				box:SetChecked(item.atts[id] == true, true)
				box:MRPTooltip(id)

				boxes[id] = box

				 
				 
				box.OnChange = function(_, state)
					if state then
						for other, b in pairs(boxes) do
							if other ~= id then
								b:SetChecked(false, true)
								item.atts[other] = nil
							end
						end
					end

					item.atts[id] = state or nil
					updateStatus()
				end
			end

			for _, id in ipairs(slot.missing) do
				help(col, id .. " : déclaré par l'arme, absent du serveur.", MRP.Color.Warning)
			end
		end

		return c
	end

	function showDraft()
		empty:SetVisible(draft == nil)
		detail:SetVisible(draft ~= nil)
		footer:SetVisible(draft ~= nil)

		detail:GetCanvas():Clear()
		status = nil

		if not draft then return end

		remove:SetVisible(not draft.isNew)

		 
		title(detail, "Identifiant")

		local id = detail:Add("MRPTextEntry")
		id:SetValue(draft.id)
		id:SetPlaceholder("ak47_elite")
		id:SetEditable(draft.isNew)
		id:SetUpdateOnType(true)
		id.OnValueChange = function(_, value)
			draft.id = string.lower(value or "")
			updateStatus()
		end

		help(detail, draft.isNew
			and "Minuscules, chiffres et _ uniquement. C'est lui que Tebex envoie : "
				.. "il ne changera plus une fois le pack créé."
			or "Figé : les paquets Tebex y font référence.")

		title(detail, "Nom affiché")

		local name = detail:Add("MRPTextEntry")
		name:SetValue(draft.name)
		name:SetPlaceholder("AK-47 Élite")
		name:SetUpdateOnType(true)
		name.OnValueChange = function(_, value)
			draft.name = value or ""
			updateStatus()
		end

		 
		if not draft.isNew then
			title(detail, "Commande Tebex")

			local cmd = ("mrp_perma_give {id} %s"):format(draft.id)
			local undo = ("mrp_perma_take {id} %s"):format(draft.id)

			local c, col = card(detail)
			c:SetVariant("sunken")

			local line = col:Add("MRPLabel")
			line:SetRole("Mono")
			line:SetText(cmd)

			local undoLine = col:Add("MRPLabel")
			undoLine:SetRole("MonoSmall")
			undoLine:SetColor(MRP.Color.TextMuted)
			undoLine:SetText(undo .. "   (remboursement, annulation)")

			local row = actions(col)

			button(row, "Copier l'attribution", "edit", "ghost", function()
				SetClipboardText(cmd)
				MRP.Notify("Commande copiée.", "success")
			end, "sm")

			button(row, "Copier le retrait", "edit", "ghost", function()
				SetClipboardText(undo)
				MRP.Notify("Commande copiée.", "success")
			end, "sm")
		end

		 
		title(detail, ("Armes (%d / %d)"):format(#draft.items, CFG.MaxItems))

		for index, item in ipairs(draft.items) do weaponCard(index, item) end

		if #draft.items < CFG.MaxItems then
			local row = detail:Add("MRPRow")

			button(row, "Ajouter une arme", "plus", "secondary", function()
				local present = {}

				for _, item in ipairs(draft.items) do present[item.class] = true end

				pickWeapon(present, function(class)
					if not draft then return end

					draft.items[#draft.items + 1] = { class = class, atts = {} }
					showDraft()
				end)
			end)
		end

		status = help(detail, "")
		updateStatus()

		detail:InvalidateLayout(true)
	end

	function refreshList()
		list:GetCanvas():Clear()

		if #A.packs == 0 then
			placeholder(list, "box", "Aucun pack", "Créez le premier avec « Nouveau pack »")
		end

		for _, pack in ipairs(A.packs) do
			local n = A.holders[pack.id] or 0

			local row = list:Add("MRPListItem")
			row:SetLabel(pack.name)
			row:SetMeta(n > 0 and (n .. " joueur" .. (n > 1 and "s" or "")) or pack.id)
			if n > 0 then row:SetMetaColor(MRP.Color.Success) end
			row:SetSelected(draft ~= nil and not draft.isNew and draft.id == pack.id)
			row.DoClick = function()
				draft = draftOf(pack)
				showDraft()
				refreshList()
			end
		end

		list:InvalidateLayout(true)
	end

	newPack.DoClick = function()
		draft = draftOf(nil)
		showDraft()
		refreshList()
	end

	save.DoClick = function()
		if not draft then return end

		local pack = packOf(draft)
		local _, why = P.CleanPack(pack)

		if why then return MRP.Notify("Pack refusé : " .. why, "warning", 6) end

		request("mrp_perma.SavePack", function()
			net.WriteBool(draft.isNew)
			MRP.Net.WriteTable(pack)
		end)
	end

	remove.DoClick = function()
		if not draft or draft.isNew then return end

		local id = draft.id
		local n = A.holders[id] or 0

		if n > 0 then
			return MRP.Notify(("%d joueur(s) possèdent ce pack : retirez-le d'abord."):format(n),
				"warning", 6)
		end

		MRP.Confirm("Supprimer « " .. draft.name .. " »",
			"Le pack disparaît du catalogue. Un paquet Tebex qui y fait encore "
			.. "référence échouera, et l'échec s'écrira en console.", function()
				request("mrp_perma.DeletePack", function() MRP.Net.WriteString(id, 40) end)
			end, { confirmLabel = "Supprimer", variant = "danger" })
	end

	 
	listeners.catalog = function()
		if not IsValid(page) then return end

		if draft then
			local kept = nil

			for _, pack in ipairs(A.packs) do
				if pack.id == P.CleanID(draft.id) then kept = pack end
			end

			 
			 
			if kept then
				draft = draftOf(kept)
			elseif not draft.isNew then
				draft = nil
			end

			showDraft()
		end

		refreshList()
	end

	showDraft()
	refreshList()
end

 
 
 

local function buildPlayers(page)
	local left = vgui.Create("MRPPanel", page)
	left:Dock(LEFT)
	left:SetWide(MRP.S(320))
	left:SetVariant("sunken")
	left:SetPadding(MRP.Space.XS)

	local search = vgui.Create("MRPSearch", left)
	search:Dock(TOP)
	search:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	search:SetPlaceholder("SteamID ou pseudo…")

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	local right = vgui.Create("Panel", page)
	right:Dock(FILL)
	right:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	right.Paint = function() end

	local empty = vgui.Create("MRPEmptyState", right)
	empty:Dock(FILL)
	empty:SetIcon("user")
	empty:SetTitle("Aucun joueur sélectionné")
	empty:SetDescription("Choisissez un joueur connecté, ou collez un SteamID "
		.. "(STEAM_0:…, 7656119…) et validez : un joueur hors ligne se gère "
		.. "comme les autres.")

	local detail = vgui.Create("MRPScrollPanel", right)
	detail:Dock(FILL)
	detail:SetItemSpacing(MRP.Space.XS)

	local function lookup(sid)
		request("mrp_perma.Lookup", function() MRP.Net.WriteString(sid, 40) end)
	end

	local function fill(filter)
		list:GetCanvas():Clear()

		local raw = string.Trim(filter or "")
		local sid = P.SID64(raw)

		 
		if sid then
			local row = list:Add("MRPListItem")
			row:SetLabel("Rechercher ce SteamID")
			row:SetMeta(sid)
			row:SetIcon("search")
			row.DoClick = function() lookup(sid) end
		end

		local folded = MRP.Fold(raw)

		local players = player.GetHumans()
		table.sort(players, function(a, b) return MRP.Fold(a:Nick()) < MRP.Fold(b:Nick()) end)

		for _, ply in ipairs(players) do
			local psid = ply:SteamID64()
			local match = folded == "" or string.find(MRP.Fold(ply:Nick()), folded, 1, true)
				or psid == sid

			if match and psid then
				local row = list:Add("MRPListItem")
				row:SetLabel(ply:Nick())
				row:SetMeta(ply:SteamID())
				row:SetIcon("user")
				row:SetSelected(A.player ~= nil and A.player.sid == psid)
				row.DoClick = function() lookup(psid) end
			end
		end

		list:InvalidateLayout(true)
	end

	search.OnSearch = function(_, text) fill(text) end
	search.OnEnter = function(self)
		local sid = P.SID64(self:GetValue() or "")

		if sid then lookup(sid) else MRP.Notify("SteamID illisible.", "warning") end
	end

	local function showPlayer()
		local data = A.player

		empty:SetVisible(data == nil)
		detail:SetVisible(data ~= nil)

		detail:GetCanvas():Clear()

		if not data then return end

		 
		local head = detail:Add("MRPLabel")
		head:SetRole("H3")
		head:SetText(data.name ~= "" and data.name or "Joueur hors ligne")

		local ids = detail:Add("MRPLabel")
		ids:SetRole("MonoSmall")
		ids:SetColor(MRP.Color.TextMuted)
		ids:SetText(("%s, %s"):format(data.sid, util.SteamIDFrom64(data.sid)))

		 
		title(detail, ("Packs possédés (%d)"):format(#data.grants))

		if #data.grants == 0 then placeholder(detail, "weapon", "Aucun pack", "Il ne possède aucun pack d'armes") end

		for _, g in ipairs(data.grants) do
			local c, col = card(detail)

			local row = col:Add("MRPRow")
			row:SetAlign("between")

			local text = row:Add("MRPLabel")
			text:SetRole("BodyStrong")
			text:SetText(packName(g.pack))
			text:SizeToContentsX()

			button(row, "Retirer", "trash", "ghost", function()
				MRP.Confirm("Retirer « " .. packName(g.pack) .. " »",
					"Ses armes lui sont retirées tout de suite s'il est connecté. "
					.. "Le retrait s'écrit au journal.", function()
						request("mrp_perma.Revoke", function()
							MRP.Net.WriteString(data.sid, 40)
							MRP.Net.WriteString(g.pack, 40)
						end)
					end, { confirmLabel = "Retirer", variant = "danger" })
			end, "sm")

			local meta = col:Add("MRPLabel")
			meta:SetRole("Small")
			meta:SetColor(MRP.Color.TextMuted)
			meta:SetText(("%s, le %s, %s%s"):format(g.pack, date(g.ts),
				SOURCES[g.source] or g.source, g.actor ~= "" and (", " .. g.actor) or ""))

			c:InvalidateLayout(true)
		end

		 
		title(detail, "Attribuer un pack")

		local owned = {}

		for _, g in ipairs(data.grants) do owned[g.pack] = true end

		local row = detail:Add("MRPRow")
		row:SetGap(MRP.Space.XS)

		local pick = row:Add("MRPComboBox")
		pick:SetWide(MRP.S(360))
		pick:SetPlaceholder("Choisir un pack…")

		local any = false

		for _, pack in ipairs(A.packs) do
			if not owned[pack.id] then
				pick:AddChoice(pack.name, pack.id)
				any = true
			end
		end

		button(row, "Attribuer", "plus", "primary", function()
			local _, id = pick:GetSelected()

			if not id then return MRP.Notify("Choisissez un pack.", "warning") end

			request("mrp_perma.Grant", function()
				MRP.Net.WriteString(data.sid, 40)
				MRP.Net.WriteString(id, 40)
			end)
		end)

		if not any then help(detail, "Il possède déjà tous les packs du catalogue.") end

		 
		title(detail, "Historique")

		if #data.log == 0 then placeholder(detail, "clock", "Aucun mouvement", "Rien d'inscrit au journal pour ce joueur") end

		for _, r in ipairs(data.log) do
			local act = ACTIONS[r.action] or { r.action, MRP.Color.TextMuted }

			local line = detail:Add("MRPLabel")
			line:SetRole("Small")
			line:SetColor(act[2])
			line:SetWrap(true)
			line:SetAutoHeight(true)
			line:SetText(("%s : %s, %s (%s%s)%s"):format(date(r.ts), act[1], packName(r.pack),
				SOURCES[r.source] or r.source, r.actor ~= "" and (", " .. r.actor) or "",
				r.detail ~= "" and (", " .. r.detail) or ""))
		end

		detail:InvalidateLayout(true)
	end

	listeners.player = function()
		if not IsValid(page) then return end

		showPlayer()
		fill(search:GetValue())
	end

	fill("")
	showPlayer()

	return lookup
end

 
 
 

local function buildJournal(page, openPlayer)
	local top = vgui.Create("MRPRow", page)
	top:Dock(TOP)
	top:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	top:SetAlign("between")

	local caption = top:Add("MRPLabel")
	caption:SetRole("Small")
	caption:SetColor(MRP.Color.TextMuted)
	caption:SetText(("Les %d derniers mouvements. Cliquez une ligne pour ouvrir le joueur.")
		:format(CFG.JournalRows))
	caption:SizeToContentsX()

	button(top, "Actualiser", "refresh", "ghost", function()
		request("mrp_perma.Journal")
	end, "sm")

	local list = vgui.Create("MRPScrollPanel", page)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	local function fill()
		list:GetCanvas():Clear()

		if not A.journal then
			help(list, "Chargement…")

			return
		end

		if #A.journal == 0 then placeholder(list, "clock", "Journal vide", "Aucun pack attribué, retiré ni modifié pour l'instant") end

		for _, r in ipairs(A.journal) do
			local act = ACTIONS[r.action] or { r.action, MRP.Color.TextMuted }
			local isPlayer = isstring(r.sid) and r.sid ~= "-"

			local row = list:Add("MRPListItem")
			row:SetTall(MRP.S(46))
			row:SetRole("Body")
			row:SetLabel(("%s   %s%s"):format(date(r.ts), packName(r.pack),
				isPlayer and ("   →   " .. r.sid) or ""))
			row:SetMeta(act[1])
			row:SetMetaColor(act[2])
			row:MRPTooltip(("%s%s%s"):format(SOURCES[r.source] or r.source,
				r.actor ~= "" and (", " .. r.actor) or "",
				r.detail ~= "" and ("\n" .. r.detail) or ""))

			row.DoClick = function()
				if isPlayer then openPlayer(r.sid) end
			end
		end

		list:InvalidateLayout(true)
	end

	listeners.journal = function()
		if IsValid(page) then fill() end
	end

	fill()
end

 
 
 

function P.OpenAdmin()
	if IsValid(P.AdminUI) then P.AdminUI:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Armes permanentes")
	frame:SetSubtitle("Packs de la boutique, attributions et journal")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.74, 0.86, 1020, 640, 1640, 1060)
	frame:Open()

	P.AdminUI = frame

	local tabs = vgui.Create("MRPTabs", frame.Body)
	tabs:Dock(TOP)
	tabs:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))
	tabs:AddTab("packs", "Packs", "weapon")
	tabs:AddTab("players", "Joueurs", "users")
	tabs:AddTab("journal", "Journal", "clock")

	local pages = {}

	for _, id in ipairs({ "packs", "players", "journal" }) do
		local page = vgui.Create("Panel", frame.Body)
		page:Dock(FILL)
		page.Paint = function() end

		pages[id] = page
	end

	buildPacks(pages.packs)

	local lookup = buildPlayers(pages.players)

	local function show(id)
		for key, page in pairs(pages) do page:SetVisible(key == id) end

		if id == "journal" then request("mrp_perma.Journal") end
	end

	buildJournal(pages.journal, function(sid)
		tabs:SetActiveTab("players")
		lookup(sid)
	end)

	tabs.OnTabChanged = function(_, id) show(id) end
	tabs:SetMemory("mrp_permaweapons.admin")

	show(tabs:GetActiveTab())

	frame.OnClose = function()
		listeners = {}
		P.AdminUI = nil
	end

	 
	request("mrp_perma.Catalog")
end

concommand.Add("mrp_perma_admin", function() P.OpenAdmin() end, nil,
	"Ouvre le gestionnaire des armes permanentes (le serveur refuse sans le privilège)")

