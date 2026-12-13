-- oink.industries
-- lua source: addons/mrp_pass/lua/mrp_pass/cl_editor.lua
















MRP_Pass = MRP_Pass or {}

local CFG = MRP_Pass.Config

local frame

local function S(v) return MRP.S(v) end

net.Receive("mrp_pass.Saved", function()
	local ok = net.ReadBool()
	local msg = MRP.Net.ReadString(240)

	MRP.Notify(ok and ("Passe : " .. msg) or ("Refusé : " .. msg), ok and "success" or "danger", 6)

	if ok and IsValid(frame) then frame.m_dirty = false end
end)

 
 
 

local function danceChoices()
	local out = {}

	for _, p in pairs(MRP_Emotes and MRP_Emotes.Poses or {}) do
		if istable(p) and p.id and MRP_Emotes.IsDance and MRP_Emotes.IsDance(p) then
			out[#out + 1] = { text = p.name or p.id, data = p.id }
		end
	end

	table.SortByMember(out, "text", true)

	return out
end

 
local function clothingChoices()
	local out = {}

	for id, it in pairs(MRP_Char and MRP_Char.Items or {}) do
		out[#out + 1] = { text = ("%s %s, n° %d"):format(it.sex == "f" and "Femme :" or "Homme :", it.name, id), data = tostring(id) }
	end

	table.SortByMember(out, "text", true)

	return out
end

local function accessoryChoices()
	local out = {}
	local list = MRP_Accessories and MRP_Accessories.List and MRP_Accessories.List() or {}

	for _, a in pairs(list) do
		if istable(a) and a.id then out[#out + 1] = { text = a.name or a.id, data = a.id } end
	end

	table.SortByMember(out, "text", true)

	return out
end

 
 
 

 
 
 
local function rewardEditor(parent, track, get, set, onChange)
	local box = vgui.Create("MRPPanel", parent)
	box:Dock(TOP)
	box:DockMargin(0, 0, 0, S(MRP.Space.SM))
	box:DockPadding(S(14), S(40), S(14), S(14))
	box:SetTall(S(220))

	local isVIP = track == "vip"

	box.Paint = function(self, w, h)
		MRP.PaintSurface(self, 0, 0, w, h, "surface", S(MRP.Radius.LG))
		MRP.Draw.RoundedBox(0, S(12), S(3), h - S(24), S(MRP.Radius.XS),
			isVIP and MRP.Color.Rarity[5] or MRP.Color.Primary)
		draw.SimpleText(isVIP and "Piste Ultra" or "Piste gratuite", MRP.Font.BodyStrong, S(14), S(12),
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local kind = vgui.Create("MRPComboBox", box)
	kind:Dock(TOP)
	kind:DockMargin(0, 0, 0, S(8))
	kind:AddChoice("Rien à ce palier", "")

	for _, k in ipairs(MRP_Pass.KindOrder) do
		local def = MRP_Pass.Kinds[k]

		if not (isVIP and def.free_only) then kind:AddChoice(def.label, k) end
	end

	local valueEntry = vgui.Create("MRPTextEntry", box)
	valueEntry:Dock(TOP)
	valueEntry:DockMargin(0, 0, 0, S(8))

	local valueCombo = vgui.Create("MRPComboBox", box)
	valueCombo:Dock(TOP)
	valueCombo:DockMargin(0, 0, 0, S(8))

	local label = vgui.Create("MRPTextEntry", box)
	label:Dock(TOP)
	label:SetPlaceholder("Libellé affiché (facultatif)")

	local loading = false

	 
	local function readValue(k)
		if k == "dance" or k == "accessory" or k == "clothing" then
			local _, data = valueCombo:GetSelected()
			return data
		end

		local raw = valueEntry:GetValue() or ""

		if k == "gold" then
			return MRP_Gold and MRP_Gold.Parse and MRP_Gold.Parse(raw) or nil
		end

		if k == "item" then return string.Trim(raw) end

		return tonumber((raw:gsub("[%s ]", "")))
	end

	local function commit()
		if loading then return end

		local _, k = kind:GetSelected()

		if not k or k == "" then
			set(nil)
		else
			local text = string.Trim(label:GetValue() or "")

			set({ kind = k, value = readValue(k), label = text ~= "" and text or nil })
		end

		onChange()
	end

	local function shape(k)
		local list = k == "dance" and danceChoices() or k == "accessory" and accessoryChoices()
			or k == "clothing" and clothingChoices() or nil

		valueCombo:SetVisible(list ~= nil)
		valueEntry:SetVisible(k ~= nil and k ~= "" and list == nil)
		label:SetVisible(k ~= nil and k ~= "")

		if list then
			valueCombo:Clear()
			valueCombo:SetPlaceholder(k == "dance" and "Choisir une danse" or k == "clothing" and "Choisir un vêtement" or "Choisir un accessoire")
			for _, c in ipairs(list) do valueCombo:AddChoice(c.text, c.data) end
		end

		if k == "money" then valueEntry:SetPlaceholder("Montant en $") valueEntry:SetSuffix(" $")
		elseif k == "xp" then valueEntry:SetPlaceholder("Points d'expérience") valueEntry:SetSuffix(" XP")
		elseif k == "gold" then valueEntry:SetPlaceholder("Montant en Gold, ex. 0,2500") valueEntry:SetSuffix(" G")
		elseif k == "item" then valueEntry:SetPlaceholder("Classe de l'arme ou de l'entité, ex. tfa_mw19_m1911") valueEntry:SetSuffix("")
		end

		box:InvalidateLayout()
	end

	kind.OnSelect = function(_, _, k)
		shape(k)
		commit()
	end

	valueCombo.OnSelect = function() commit() end
	valueEntry.OnChange = function() commit() end
	label.OnChange = function() commit() end

	 
	function box:Load()
		loading = true

		local r = get()
		local k = r and r.kind or ""

		kind:ChooseByData(k, true)
		shape(k)

		if r then
			if k == "dance" or k == "accessory" or k == "clothing" then
				valueCombo:ChooseByData(r.value, true)
			elseif k == "gold" then
				valueEntry:SetValue(MRP_Gold and MRP_Gold.Format and MRP_Gold.Format(r.value):gsub("%s*G$", "") or tostring(r.value))
			else
				valueEntry:SetValue(tostring(r.value or ""))
			end

			label:SetValue(r.label or "")
		else
			valueEntry:SetValue("")
			label:SetValue("")
		end

		loading = false
	end

	return box
end

 
 
 

local function summary(r)
	if not r then return "rien" end

	return MRP_Pass.RewardName(r)
end

function MRP_Pass.OpenEditor()
	if IsValid(frame) then frame:Close() end

	local source = MRP_Pass.GetCatalog()

	if not source then
		return MRP.Notify("Le catalogue n'est pas encore arrivé.", "warning")
	end

	local draft = table.Copy({ name = source.name, tiers = source.tiers })
	local selected = 1

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Paliers de la saison")
	frame:SetSubtitle("Ce que chaque palier donne, sur chaque piste")
	frame:SetIcon("edit")
	frame:SetResponsiveSize(0.62, 0.8, 900, 620, 1300, 960)
	frame:Open()

	 
	local foot = vgui.Create("MRPRow", frame.Body)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, S(MRP.Space.SM), 0, 0)
	foot:SetAlign("right")

	local status = vgui.Create("MRPLabel", frame.Body)
	status:Dock(BOTTOM)
	status:SetRole("Small")
	status:SetWrap(true)

	local save = foot:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel(MRP.Space.MD)

	 
	local name = vgui.Create("MRPTextEntry", frame.Body)
	name:Dock(TOP)
	name:DockMargin(0, 0, 0, S(MRP.Space.SM))
	name:SetPlaceholder("Nom de la saison")
	name:SetIcon("star")
	name:SetValue(draft.name or "")

	 
	local side = vgui.Create("EditablePanel", frame.Body)
	side:Dock(LEFT)
	side:SetWide(S(320))
	side:DockMargin(0, 0, S(MRP.Space.MD), 0)

	local tools = vgui.Create("MRPRow", side)
	tools:Dock(BOTTOM)
	tools:DockMargin(0, S(MRP.Space.XS), 0, 0)

	local add = tools:Add("MRPButton")
	add:SetVariant("secondary")
	add:SetButtonSize("sm")
	add:SetLabel("Ajouter")
	add:SetIcon("plus")
	add:SizeToLabel(MRP.Space.SM)

	local del = tools:Add("MRPButton")
	del:SetVariant("ghost")
	del:SetButtonSize("sm")
	del:SetLabel("Retirer le dernier")
	del:SetIcon("minus")
	del:SizeToLabel(MRP.Space.SM)

	local list = vgui.Create("MRPScrollPanel", side)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	 
	local form = vgui.Create("EditablePanel", frame.Body)
	form:Dock(FILL)

	local title = vgui.Create("MRPLabel", form)
	title:Dock(TOP)
	title:SetRole("H3")
	title:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local rows = {}
	local editors = {}

	local function validate()
		draft.name = string.Trim(name:GetValue() or "")

		local cat, err = MRP_Pass.CleanCatalog(draft, MRP_Pass.Me.price)
		local free, vip = 0, 0

		for _, t in ipairs(draft.tiers) do
			if t.free and t.free.kind == "gold" then free = free + (tonumber(t.free.value) or 0) end
			if t.vip and t.vip.kind == "gold" then vip = vip + (tonumber(t.vip.value) or 0) end
		end

		local bilan = ("%d paliers. Piste Ultra : %s rendus sur %s de prix. Piste gratuite : %s sur %s permis."):format(
			#draft.tiers, MRP_Pass.Gold(vip), MRP_Pass.Gold(MRP_Pass.Me.price),
			MRP_Pass.Gold(free), MRP_Pass.Gold(CFG.FreeGoldSeason))

		if vip < MRP_Pass.Me.price and not err then
			bilan = bilan .. " La piste Ultra ne rend pas tout le prix : un joueur qui va au bout ne pourra pas racheter son Ultra."
		end

		status:SetText(err and ("À corriger : " .. err) or bilan)
		status:SetColor(err and MRP.Color.Danger or MRP.Color.TextSoft)
		save:SetEnabled(cat ~= nil)

		return cat
	end

	local function refreshRow(i)
		local row = rows[i]
		local t = draft.tiers[i] or {}

		if IsValid(row) then
			row:SetLabel(("Palier %d"):format(i))
			row:SetMeta(("%s / %s"):format(summary(t.free), summary(t.vip)))
		end
	end

	local function select(i)
		selected = math.Clamp(i, 1, #draft.tiers)

		for j, row in ipairs(rows) do if IsValid(row) then row:SetSelected(j == selected) end end

		title:SetText(("Palier %d"):format(selected))

		for _, e in pairs(editors) do e:Load() end
	end

	local function rebuild()
		list:GetCanvas():Clear()
		rows = {}

		for i = 1, #draft.tiers do
			local row = list:Add("MRPListItem")
			row:Dock(TOP)
			row.DoClick = function() select(i) end
			rows[i] = row
			refreshRow(i)
		end

		select(math.min(selected, #draft.tiers))
		validate()
	end

	local function changed()
		frame.m_dirty = true
		refreshRow(selected)
		validate()
	end

	for _, track in ipairs(MRP_Pass.Tracks) do
		editors[track] = rewardEditor(form, track,
			function() return draft.tiers[selected] and draft.tiers[selected][track] end,
			function(r)
				draft.tiers[selected] = draft.tiers[selected] or {}
				draft.tiers[selected][track] = r
			end, changed)
	end

	name.OnChange = function() frame.m_dirty = true validate() end

	add.DoClick = function()
		if #draft.tiers >= CFG.MaxTiers then return MRP.Notify(("%d paliers au plus."):format(CFG.MaxTiers), "warning") end

		draft.tiers[#draft.tiers + 1] = {}
		selected = #draft.tiers
		frame.m_dirty = true
		rebuild()
	end

	del.DoClick = function()
		if #draft.tiers <= 1 then return end

		draft.tiers[#draft.tiers] = nil
		frame.m_dirty = true
		rebuild()
	end

	save.DoClick = function()
		local cat = validate()

		if not cat then return end

		MRP.Confirm("Enregistrer les paliers", "Le nouveau contenu remplace l'ancien pour tous les joueurs, tout de suite. "
			.. "Les paliers déjà versés ne sont pas repris ; un palier déjà atteint qui gagne une récompense la verse aussitôt.",
			function()
				net.Start("mrp_pass.Save")
					MRP.Net.WriteTable(cat)
				net.SendToServer()
			end, { confirmLabel = "Enregistrer" })
	end

	rebuild()
end











local ultraFrame

 
local SOURCES = {
	paye      = { tag = "Payé",      tone = "success" },
	copie     = { tag = "Payé",      tone = "warning" },
	offert    = { tag = "Offert",    tone = "info" },
	rang      = { tag = "Rang",      tone = "neutral" },
	direction = { tag = "Direction", tone = "neutral" },
	autre     = { tag = "Inconnu",   tone = "danger" },
}

local function gold(micro)
	local g = (tonumber(micro) or 0) / 1000000

	return ((g == math.floor(g) and ("%d") or ("%.2f")):format(g):gsub("%.", ",")) .. " Gold"
end

local function sourceText(src, current)
	local season = src.s and (src.s == current and "cette saison" or ("saison %d"):format(src.s))

	if src.k == "paye" then
		local back = (src.rendu or 0) > 0 and (", %s rendus par la piste"):format(gold(src.rendu)) or ""

		return ("Payé %s le %s, %s%s"):format(gold(src.paye), MRP_Pass.Date(src.t or 0), season, back)
	elseif src.k == "copie" then
		return ("Payé, %s (copie locale : la base Gold ne répond pas)"):format(season)
	elseif src.k == "offert" then
		return ("Offert par %s le %s, %s"):format(src.byName or "le staff", MRP_Pass.Date(src.t or 0), season)
	elseif src.k == "rang" then
		return ("Rang %s, Ultra permanent (Statut VIP de mrp_core)"):format(src.g or "?")
	elseif src.k == "direction" then
		return ("Rang %s : passe les contrôles Ultra sans en avoir le statut"):format(src.g or "?")
	end

	return ("Rang %s : passe les contrôles Ultra, aucune source connue"):format(src.g or "?")
end

local function askList()
	net.Start("mrp_pass.UltraList")
	net.SendToServer()
end

local function sendGift(sid, season, remove)
	net.Start("mrp_pass.UltraGift")
		MRP.Net.WriteString(sid, 32)
		net.WriteUInt(season, 16)
		net.WriteBool(remove)
	net.SendToServer()
end

local function giftTo(sid, name, current)
	MRP.Choose(("Offrir l'Ultra à %s : quelle saison ?"):format(name), {
		{ label = ("La saison en cours (%d)"):format(current), icon = "star" },
		{ label = ("La saison suivante (%d)"):format(current + 1), icon = "calendar" },
	}, function(which)
		if not which then return end

		local season = current + (which == 2 and 1 or 0)

		MRP.Confirm(("Offrir l'Ultra à %s ?"):format(name),
			("Il profite de tous les avantages Ultra jusqu'à la fin de la saison %d, sans rien payer. "
				.. "La piste Ultra ne lui rend pas de Gold."):format(season),
			function() sendGift(sid, season, false) end,
			{ confirmLabel = "Offrir", variant = "primary" })
	end)
end

local function giftFlow(current)
	local players = player.GetHumans()
	table.sort(players, function(a, b) return string.lower(MRP.NomStaff(a)) < string.lower(MRP.NomStaff(b)) end)

	local choices = { { label = "Saisir un SteamID (joueur absent)", icon = "edit" } }

	for _, p in ipairs(players) do choices[#choices + 1] = { label = MRP.NomStaff(p), icon = "user" } end

	MRP.Choose("Offrir l'Ultra à qui ?", choices, function(index)
		if not index then return end

		if index == 1 then
			return MRP.Prompt("Offrir l'Ultra", "SteamID du joueur : STEAM_0:… ou 7656119….", function(sid)
				sid = string.Trim(sid or "")
				if sid ~= "" then giftTo(sid, sid, current) end
			end, { placeholder = "STEAM_0:1:..." })
		end

		local p = players[index - 1]

		if IsValid(p) then giftTo(p:SteamID64(), MRP.NomStaff(p), current) end
	end)
end

local function fill(f, data)
	local body = f.m_list
	body:Clear()

	local current = tonumber(data.season) or MRP_Pass.Season()
	local list = istable(data.list) and data.list or {}

	f.m_season = current
	f:SetSubtitle(("Saison %d, fin dans %s"):format(current, MRP_Pass.Remaining(MRP_Pass.TimeLeft())))

	 
	local count = { paye = 0, offert = 0, rang = 0, direction = 0, autre = 0 }

	for _, e in ipairs(list) do
		local seen = {}

		for _, src in ipairs(e.src or {}) do
			local k = src.k == "copie" and "paye" or src.k

			if count[k] and not seen[k] then count[k] = count[k] + 1 seen[k] = true end
		end
	end

	local sum = body:Add("MRPCard")
	sum:SetVariant("elevated")
	sum:SetHeading("star", ("%d payés, %d offerts, %d par le rang"):format(count.paye, count.offert, count.rang),
		("%d de la direction (accès sans le statut)%s"):format(count.direction,
			count.autre > 0 and (", %d sans source connue"):format(count.autre) or ""))

	if data.gold == false then
		local warn = body:Add("MRPCard")
		warn:SetHeading("warning", "La base Gold ne répond pas", "Les Ultras payés viennent de la copie locale", "Copie", "warning")
	end

	if #list == 0 then
		local slot = body:Add("MRPPlaceholder")
		slot:SetIcon("star")
		slot:SetTitle("Personne n'est Ultra")
		slot:SetText("Ni payé, ni offert, ni par le rang")
	end

	for _, e in ipairs(list) do
		local srcs = e.src or {}
		local first = srcs[1] or { k = "autre" }
		local look = SOURCES[first.k] or SOURCES.autre

		 
		local onlyNext = true

		for _, src in ipairs(srcs) do
			if not src.s or src.s <= current then onlyNext = false end
		end

		local c = body:Add("MRPCard")
		c:SetHeading(e.online and "user" or "clock", e.name or e.sid,
			(e.online and "Connecté, " or "Absent, ") .. util.SteamIDFrom64(e.sid),
			onlyNext and ("Saison %d"):format(current + 1) or look.tag, look.tone)

		for _, src in ipairs(srcs) do
			local l = c:Body():Add("MRPLabel")
			l:Dock(TOP)
			l:SetRole("Small")
			l:SetColor(MRP.Color.TextSoft)
			l:SetWrap(true)
			l:SetText(sourceText(src, current))
		end

		local row = c:Body():Add("MRPRow")
		row:Dock(TOP)

		local copy = row:Add("MRPButton")
		copy:SetLabel("Copier le SteamID")
		copy:SetVariant("ghost")
		copy:SizeToLabel()
		copy.DoClick = function()
			SetClipboardText(util.SteamIDFrom64(e.sid))
			MRP.Notify("SteamID copié.", "info")
		end

		for _, src in ipairs(srcs) do
			if src.k == "offert" and src.s then
				local b = row:Add("MRPButton")
				b:SetLabel(src.s == current and "Retirer l'Ultra offert" or ("Retirer l'Ultra offert (saison %d)"):format(src.s))
				b:SetIcon("trash")
				b:SetVariant("danger")
				b:SizeToLabel()
				b.DoClick = function()
					MRP.Confirm(("Retirer l'Ultra offert à %s ?"):format(e.name or e.sid),
						("L'Ultra de la saison %d s'arrête tout de suite. Un Ultra payé n'est pas touché."):format(src.s),
						function() sendGift(e.sid, src.s, true) end,
						{ confirmLabel = "Retirer", variant = "danger" })
				end
			end
		end
	end

	body:InvalidateLayout(true)
end

net.Receive("mrp_pass.UltraList", function()
	local data = MRP.Net.ReadTable(60000)

	if istable(data) and IsValid(ultraFrame) then fill(ultraFrame, data) end
end)

function MRP_Pass.OpenUltras()
	if IsValid(ultraFrame) then ultraFrame:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Gérer les Ultras")
	f:SetSubtitle("Chargement…")
	f:SetResponsiveSize(0.4, 0.75, 560, 480, 820, 900)

	ultraFrame = f

	local foot = vgui.Create("Panel", f.Body)
	foot:Dock(BOTTOM)
	foot:SetTall(S(44))
	foot:DockMargin(0, S(MRP.Space.MD), 0, 0)
	foot.Paint = function() end

	local give = vgui.Create("MRPButton", foot)
	give:Dock(RIGHT)
	give:SetVariant("primary")
	give:SetIcon("star")
	give:SetLabel("Offrir l'Ultra")
	give:SizeToLabel(MRP.Space.MD)
	give.DoClick = function() giftFlow(f.m_season or MRP_Pass.Season()) end

	local again = vgui.Create("MRPButton", foot)
	again:Dock(RIGHT)
	again:DockMargin(0, 0, S(MRP.Space.SM), 0)
	again:SetVariant("secondary")
	again:SetLabel("Actualiser")
	again:SizeToLabel(MRP.Space.MD)
	again.DoClick = askList

	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)
	body:SetItemSpacing(MRP.Space.SM)

	f.m_list = body

	f:Open()

	askList()
end

