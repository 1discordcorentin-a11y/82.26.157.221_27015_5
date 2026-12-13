-- oink.industries
-- lua source: addons/mrp_printer/lua/mrp_printer/cl_editor.lua



















local P = MRP_Printer

 
 
 

local function jobList()
	local out = {}

	for _, team in pairs(RPExtraTeams or {}) do
		if team.command then out[#out + 1] = { command = team.command, name = team.name or team.command } end
	end

	table.sort(out, function(a, b) return a.name < b.name end)

	return out
end

local function toColor(c) return Color(c.r, c.g, c.b) end

local function hexOf(c) return ("#%02X%02X%02X"):format(c.r, c.g, c.b) end

local function parseHex(s)
	s = tostring(s or ""):gsub("#", ""):upper()
	if not s:match("^%x%x%x%x%x%x$") then return nil end

	return { r = tonumber(s:sub(1, 2), 16), g = tonumber(s:sub(3, 4), 16), b = tonumber(s:sub(5, 6), 16) }
end

 
local function slug(name)
	local s = MRP.Fold and MRP.Fold(name or "") or string.lower(name or "")

	s = s:gsub("^imprimante%s+", ""):gsub("[^a-z0-9]+", "_"):gsub("^_+", ""):gsub("_+$", "")

	return s:sub(1, 24)
end

local function blank()
	return {
		id = "", name = "Nouvelle imprimante", color = { r = 200, g = 30, b = 60 },
		sort = #P.Catalog() + 1, f4 = true, price = 20000, max = 1, level = 0, jobs = {},
		income = { 50, 52, 55, 57 }, overclock = { 1500, 1500, 1500 },
		storage = 6840, storageStep = 1710, drain = 0.25, recharge = 7000, repair = 3000,
		health = 100, model = "", skin = 0, tint = true,
	}
end

 
 
 

local SWATCH = {}

function SWATCH:Init()
	self:SetTall(MRP.S(44))
	self:SetCursor("hand")
	self.m_value = { r = 255, g = 255, b = 255 }
end

function SWATCH:SetValue(c) self.m_value = c end

function SWATCH:OnChange(c) end

function SWATCH:Slot(i)
	local size, gap = MRP.S(34), MRP.S(8)
	return (i - 1) * (size + gap), (self:GetTall() - size) / 2, size
end

function SWATCH:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local mx = self:CursorPos()

	for i, sw in ipairs(P.Swatches) do
		local x, _, size = self:Slot(i)

		if mx >= x and mx <= x + size then
			self.m_value = { r = sw.r, g = sw.g, b = sw.b }
			MRP.Play("Select")
			self:OnChange(self.m_value)
			return
		end
	end
end

function SWATCH:Paint(w, h)
	local v = self.m_value
	local mx, my = self:CursorPos()

	for i, sw in ipairs(P.Swatches) do
		local x, y, size = self:Slot(i)
		local r = size / 2
		local picked = sw.r == v.r and sw.g == v.g and sw.b == v.b
		local hover = self:IsHovered() and mx >= x and mx <= x + size

		 
		if picked then
			MRP.Draw.Outline(x - MRP.S(3), y - MRP.S(3), size + MRP.S(6), size + MRP.S(6),
				r + MRP.S(3), MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
		elseif hover then
			MRP.Draw.Circle(x + r, y + r, r + MRP.S(3), MRP.Color.Border)
		end

		MRP.Draw.Circle(x + r, y + r, r, toColor(sw))
	end
end

vgui.Register("MRPPrinterSwatches", SWATCH, "Panel")

 
 
 

local ECO = {}

function ECO:Init()
	self:SetTall(MRP.S(150))
	self.m_eco = nil
end

function ECO:SetType(t)
	self.m_type = t
	self.m_eco = t and P.Economy(t) or nil
	self.m_verdict, self.m_reason = nil, nil

	if self.m_eco then self.m_verdict, self.m_reason = P.Verdict(self.m_eco) end
end

local TONE = { ok = "Success", warning = "Warning", danger = "Danger" }

function ECO:Paint(w, h)
	local S = MRP.S
	local r = S(MRP.Radius.MD)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)

	local eco = self.m_eco

	if not eco then
		MRP.Draw.Text("Type incomplet", MRP.Font.BodyStrong, S(18), h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	local tone = MRP.Color[TONE[self.m_verdict] or "Success"]

	 
	MRP.Draw.Clip(0, 0, w, h, r, MRP.Draw.Box, 0, 0, w, S(3), tone)

	local cells = {
		{ "Net / h, niveau 0", MRP.Money(math.floor(eco.net0)) },
		{ "Net / h, niveau 1", MRP.Money(math.floor(eco.net1)) },
		{ "Net / h, niveau 2", MRP.Money(math.floor(eco.net2)) },
		{ "Net / h, niveau 3", MRP.Money(math.floor(eco.net3)) },
		{ "Amorti en", eco.roi == math.huge and "jamais" or ("%.2f h"):format(eco.roi) },
		{ "Énergie", ("%d à %d %%"):format(math.Round(eco.energyShare3 * 100), math.Round(eco.energyShare0 * 100)) },
		{ "Réserve pleine en", eco.fill == math.huge and "jamais" or MRP.FormatDuration(eco.fill * 60) },
		{ "Autonomie", eco.autonomy == math.huge and "illimitée" or MRP.FormatDuration(eco.autonomy * 3600) },
	}

	local pad = S(18)
	local cols = 4
	local cw = (w - pad * 2) / cols

	for i, cell in ipairs(cells) do
		local cx = pad + ((i - 1) % cols) * cw
		local cy = S(22) + math.floor((i - 1) / cols) * S(48)

		MRP.Draw.Text(MRP.Upper(cell[1]), MRP.Font.Label, cx, cy, MRP.Color.TextSoft)
		MRP.Draw.Text(cell[2], MRP.Font.BodyStrong, cx, cy + S(18), MRP.Color.Text)
	end

	MRP.Draw.Circle(pad + S(5), h - S(22), S(5), tone)
	MRP.Draw.Text(self.m_reason or "", MRP.Font.Small, pad + S(18), h - S(22), tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPPrinterEconomy", ECO, "Panel")

 
 
 

 
 
 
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

	local function entry(label, value, placeholder, numeric)
		if label then title(label) end

		local e = list:Add("MRPTextEntry")
		e:SetPlaceholder(placeholder or "")
		e:SetValue(value ~= nil and tostring(value) or "")
		if numeric then e:SetNumeric(true) end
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

	 
	local eco = list:Add("MRPPrinterEconomy")

	 
	fields.name = entry("Nom", draft.name, "Imprimante Rubis")

	title("Identifiant")
	fields.id = list:Add("MRPTextEntry")
	fields.id:SetValue(draft.id)
	fields.id:SetPlaceholder("rubis")

	if isNew then
		help("Lettres minuscules, chiffres et _. Il nomme la commande d'achat (buyprinter_…) et ne changera plus.")
		fields.id.OnChange = function() fields.idTouched = true onEdit() end
	else
		fields.id:SetEnabled(false)
	end

	 
	fields.name.OnChange = function()
		if isNew and not fields.idTouched then fields.id:SetValue(slug(fields.name:GetValue())) end
		 
		if fields.refreshPreview then fields.refreshPreview() end
		onEdit()
	end

	title("Couleur")

	local swatches = list:Add("MRPPrinterSwatches")
	swatches:SetValue(draft.color)

	fields.hex = list:Add("MRPTextEntry")
	fields.hex:SetValue(hexOf(draft.color))
	fields.hex:SetPlaceholder("#C81E3C")

	fields.color = table.Copy(draft.color)

	swatches.OnChange = function(_, c)
		fields.color = table.Copy(c)
		fields.hex:SetValue(hexOf(c))
		onEdit()
	end

	fields.hex.OnChange = function()
		local c = parseHex(fields.hex:GetValue())
		if c then
			fields.color = c
			swatches:SetValue(c)
			onEdit()
		end
	end

	 
	fields.model = entry("Modèle", draft.model, P.DefaultModel .. " (par défaut)")

	local preview = list:Add("DModelPanel")
	preview:SetTall(MRP.S(170))

	local function framePreview()
		local path = P.CleanModel(fields.model:GetValue())
		preview:SetModel((path and path ~= "") and path or P.DefaultModel)

		local ent = preview:GetEntity()
		if not IsValid(ent) then return end

		 
		ent:SetSkin(P.SkinOf({ skin = tonumber(fields.skin and fields.skin:GetValue()) or 0,
			name = fields.name and fields.name:GetValue() or "", id = fields.id and fields.id:GetValue() or "" }, ent:GetModel()))

		local mins, maxs = ent:GetRenderBounds()
		local size = math.max(maxs.x - mins.x, maxs.y - mins.y, maxs.z - mins.z, 8)
		local center = (mins + maxs) / 2

		preview:SetFOV(36)
		preview:SetCamPos(center + Vector(size * 1.5, size * 1.2, size * 1.0))
		preview:SetLookAt(center)
	end

	preview.LayoutEntity = function(panel, ent)
		ent:SetAngles(Angle(0, RealTime() * 25 % 360, 0))

		local tint = fields.tint and fields.tint:GetChecked()
		panel:SetColor(tint and toColor(fields.color) or color_white)
	end

	fields.refreshPreview = framePreview
	fields.model.OnLoseFocus = function() framePreview() end
	fields.model.OnEnter = function() framePreview() end

	fields.skin = entry("Skin", draft.skin, "0 : selon le nom (or, argent, émeraude...)", true)
	fields.skin.OnChange = function() framePreview() onEdit() end

	fields.tint = list:Add("MRPToggle")
	fields.tint:SetLabel("Teinter le modèle")
	fields.tint:SetDescription("La caisse prend la couleur du type. À couper pour un modèle qui porte ses couleurs dans ses skins.")
	fields.tint:SetChecked(draft.tint, true)
	fields.tint.OnChange = function() onEdit() end

	framePreview()

	 
	fields.f4 = list:Add("MRPToggle")
	fields.f4:SetLabel("En vente au F4")
	fields.f4:SetDescription("Coupé, le type reste au catalogue et ses machines posées continuent de tourner, mais on ne l'achète plus.")
	fields.f4:SetChecked(draft.f4, true)
	fields.f4.OnChange = function() onEdit() end

	local sale = numberRow("Vente", { "Prix ($)", "Maximum par joueur", "Niveau requis", "Ordre" },
		{ draft.price, draft.max, draft.level, draft.sort })
	fields.price, fields.max, fields.level, fields.sort = sale[1].entry, sale[2].entry, sale[3].entry, sale[4].entry

	title("Réservée à certains métiers")
	help("Aucune case cochée : tout le monde, sauf la police et le maire.")

	fields.jobs = {}
	for _, cmd in ipairs(draft.jobs or {}) do fields.jobs[cmd] = true end

	local jobsBox = list:Add("MRPCategory")
	jobsBox:SetTitle("Métiers")
	jobsBox:SetCount(table.Count(fields.jobs))
	jobsBox:SetExpanded(table.Count(fields.jobs) > 0, true)

	local jobsStack = jobsBox:Add("MRPColumn")
	jobsStack:SetGap(MRP.Space.XXS)

	for _, job in ipairs(jobList()) do
		local check = jobsStack:Add("MRPCheckBox")
		check:SetLabel(job.name)
		check:SetChecked(fields.jobs[job.command] == true, true)
		check.OnChange = function(_, state)
			fields.jobs[job.command] = state or nil
			jobsBox:SetCount(table.Count(fields.jobs))
			onEdit()
		end
	end

	 
	local income = numberRow("Billets par cycle", { "Niveau 0", "Overclock 1", "Overclock 2", "Overclock 3" }, draft.income)
	fields.income = income

	local oc = numberRow("Prix des overclocks ($)", { "Niveau 1", "Niveau 2", "Niveau 3" }, draft.overclock)
	fields.overclock = oc

	local store = numberRow("Réserve ($)", { "De base", "Par amélioration (×2)" }, { draft.storage, draft.storageStep })
	fields.storage, fields.storageStep = store[1].entry, store[2].entry

	 
	local upPrices = draft.upgrades or P.DefaultUpgradePrices(draft.price)
	local upFields = {}
	local singles = {}

	for _, def in ipairs(P.Upgrades) do
		if def.key ~= "overclock" then
			local values = upPrices[def.key] or {}

			if def.max > 1 then
				local captions = {}
				for i = 1, def.max do captions[i] = "Niveau " .. i end

				upFields[def.key] = numberRow(("Prix : %s ($)"):format(def.label), captions, values)
			else
				singles[#singles + 1] = { def = def, value = values[1] }
			end
		end
	end

	if #singles > 0 then
		local captions, values = {}, {}
		for i, s in ipairs(singles) do captions[i], values[i] = s.def.label, s.value end

		local row = numberRow("Prix des autres améliorations ($)", captions, values)
		for i, s in ipairs(singles) do upFields[s.def.key] = { row[i] } end
	end

	help("Ce que le joueur paie à l'écran de sa machine pour installer chaque niveau. 0 : offert.")

	 
	local upkeep = numberRow("Énergie et entretien",
		{ "Batterie / cycle (%)", "Recharge complète ($)", "Réparation complète ($)", "Points de vie" },
		{ draft.drain, draft.recharge, draft.repair, draft.health })
	fields.drain, fields.recharge, fields.repair, fields.health =
		upkeep[1].entry, upkeep[2].entry, upkeep[3].entry, upkeep[4].entry

	help("La recharge se paie au prorata de ce qui manque ; la réparation aussi. " ..
		"C'est le coût de fonctionnement de la charte : 25 à 35 % du brut.")

	 
	local function read()
		local jobs = {}
		for cmd in pairs(fields.jobs) do jobs[#jobs + 1] = cmd end
		table.sort(jobs)

		local function n(e) return tonumber(e:GetValue()) or 0 end

		return {
			id = fields.id:GetValue(),
			name = fields.name:GetValue(),
			color = table.Copy(fields.color),
			model = fields.model:GetValue(),
			skin = n(fields.skin),
			tint = fields.tint:GetChecked(),
			f4 = fields.f4:GetChecked(),
			price = n(fields.price), max = n(fields.max), level = n(fields.level), sort = n(fields.sort),
			jobs = jobs,
			income = { n(income[1].entry), n(income[2].entry), n(income[3].entry), n(income[4].entry) },
			overclock = { n(oc[1].entry), n(oc[2].entry), n(oc[3].entry) },
			upgrades = (function()
				local out = {}
				for key, row in pairs(upFields) do
					out[key] = {}
					for i, pair in ipairs(row) do out[key][i] = n(pair.entry) end
				end
				return out
			end)(),
			storage = n(fields.storage), storageStep = n(fields.storageStep),
			drain = n(fields.drain), recharge = n(fields.recharge), repair = n(fields.repair), health = n(fields.health),
		}
	end

	local function refreshEco()
		eco:SetType(P.CleanType(read()))
	end

	refreshEco()

	return read, refreshEco
end

 
 
 

function P.OpenEditor()
	if not MRP.HasAccess(LocalPlayer(), P.Privilege) then
		return MRP.Notify("Réservé aux gestionnaires des imprimantes.", "danger")
	end

	if IsValid(P.Editor) then P.Editor:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Imprimantes")
	frame:SetSubtitle("Types en vente : couleur, rendement, prix")
	frame:SetResponsiveSize(0.72, 0.88, 980, 640, 1600, 1080)
	frame:Open()

	P.Editor = frame

	local state = { id = nil, isNew = false, dirty = false }

	 
	local side = vgui.Create("Panel", frame.Body)
	side:Dock(LEFT)
	side:SetWide(MRP.S(300))
	side:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)

	local add = vgui.Create("MRPButton", side)
	add:Dock(TOP)
	add:SetLabel("Nouveau type")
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
	remove:SetLabel("Supprimer")
	remove:SetIcon("trash")
	remove:SizeToLabel()

	local duplicate = footer:Add("MRPButton")
	duplicate:SetVariant("ghost")
	duplicate:SetLabel("Dupliquer")
	duplicate:SizeToLabel()

	local save = footer:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel()

	footer:SizeToChildren()

	local form = vgui.Create("MRPScrollPanel", main)
	form:Dock(FILL)
	form:SetItemSpacing(MRP.S(MRP.Space.XS))

	local read, refreshEco

	 
	local function onEdit()
		state.dirty = true
		if refreshEco then refreshEco() end
	end

	local function show(draft, isNew)
		form:GetCanvas():Clear()

		state.id = draft.id
		state.isNew = isNew
		state.dirty = isNew

		read, refreshEco = buildForm(form, draft, isNew, onEdit)

		remove:SetEnabled(not isNew)
		duplicate:SetEnabled(not isNew)
	end

	local function empty()
		form:GetCanvas():Clear()
		read, refreshEco = nil, nil

		local e = form:Add("MRPEmptyState")
		e:SetTall(MRP.S(260))

		e:SetIcon("money")
		e:SetTitle("Aucun type")
		e:SetDescription("Créez un type pour le mettre en vente au F4.")

		remove:SetEnabled(false)
		duplicate:SetEnabled(false)
	end

	local function rebuildList()
		list:GetCanvas():Clear()

		for _, t in ipairs(P.Catalog()) do
			local item = list:Add("MRPListItem")
			item:SetTall(MRP.S(52))
			item:SetLabel(t.name)
			item:SetMeta(t.f4 and MRP.Money(t.price) or "retiré")
			item:SetMetaColor(toColor(t.color))
			item:SetMuted(not t.f4)
			item:SetSelected(t.id == state.id and not state.isNew)

			item.DoClick = function()
				local function go() show(table.Copy(t), false) rebuildList() end

				if state.dirty then
					MRP.Confirm("Modifications non enregistrées", "Les abandonner pour ouvrir « " .. t.name .. " » ?", go)
				else
					go()
				end
			end
		end
	end

	 
	add.DoClick = function()
		local function go() show(blank(), true) rebuildList() end

		if state.dirty then
			MRP.Confirm("Modifications non enregistrées", "Les abandonner pour créer un type ?", go)
		else
			go()
		end
	end

	duplicate.DoClick = function()
		if not read then return end

		local copy = read()
		copy.id = (copy.id .. "_2"):sub(1, 24)
		copy.name = MRP.Cut(copy.name .. " (copie)", P.Limits.name)
		copy.sort = copy.sort + 1

		show(copy, true)
		rebuildList()
	end

	save.DoClick = function()
		if not read then return end

		local clean, why = P.CleanType(read())

		if not clean then return MRP.Notify("Type refusé : " .. why, "danger") end

		if state.isNew and P.Type(clean.id) then
			return MRP.Notify("L'identifiant « " .. clean.id .. " » est déjà pris.", "danger")
		end

		net.Start(P.Net.Save)
		if not MRP.Net.WriteTable(clean) then
			net.Abort()
			return MRP.Notify("Type trop volumineux pour être envoyé.", "danger")
		end
		net.SendToServer()

		 
		 
		state.id = clean.id
		state.isNew = false
		state.dirty = false
		state.pending = clean.id
	end

	remove.DoClick = function()
		if state.isNew or not state.id then return end

		local t = P.Type(state.id)
		if not t then return end

		MRP.Confirm("Supprimer « " .. t.name .. " » ?",
			"Il disparaît du F4. Les machines déjà posées continuent de tourner jusqu'à leur retrait.",
			function()
				net.Start(P.Net.Delete)
					MRP.Net.WriteString(t.id, 32)
				net.SendToServer()

				state.dirty = false
				state.id = nil
			end, { variant = "danger", confirmLabel = "Supprimer" })
	end

	 
	local function onCatalog()
		if not IsValid(frame) then return end

		local current = state.id and P.Type(state.id)

		rebuildList()

		if state.dirty then return end

		if current then
			show(table.Copy(current), false)
			rebuildList()
		elseif not state.isNew then
			local first = P.Catalog()[1]

			if first then
				show(table.Copy(first), false)
				rebuildList()
			else
				empty()
			end
		end
	end

	MRP.Sync.OnChange(P.SyncKey, "mrp_printer.editor", onCatalog)

	frame.OnClose = function()
		MRP.Sync.StopListening(P.SyncKey, "mrp_printer.editor")
	end

	onCatalog()
end

concommand.Add("mrp_printer_editor", function() P.OpenEditor() end)

