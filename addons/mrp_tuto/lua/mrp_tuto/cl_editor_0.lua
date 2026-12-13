-- oink.industries
-- lua source: addons/mrp_tuto/lua/mrp_tuto/cl_editor.lua















MRP_Tuto = MRP_Tuto or {}

local CFG = MRP_Tuto.Config

 
 
 

 
local function jobList()
	local out, topics = {}, {}

	for key, topic in pairs(MRP_Tuto.Topics) do
		topics[#topics + 1] = { command = key, name = "Fiche - " .. topic.name }
	end

	for _, team in pairs(RPExtraTeams or {}) do
		if team.command then
			out[#out + 1] = { command = team.command, name = team.name or team.command }
		end
	end

	table.sort(out, function(a, b) return a.name < b.name end)
	table.sort(topics, function(a, b) return a.name < b.name end)

	for _, topic in ipairs(topics) do out[#out + 1] = topic end

	return out
end

 
local function iconNames()
	local out = {}

	for name in pairs(MRP.Icons or {}) do out[#out + 1] = name end

	table.sort(out)

	return out
end

 
 
 
local function draftFor(job)
	local entry = MRP_Tuto.Get(job)

	if entry then
		local copy = table.Copy(entry)

		copy.job = job
		copy.steps = copy.steps or {}
		copy.guides = copy.guides or {}

		return copy
	end

	return {
		job = job,
		title = MRP_Tuto.JobName(job),
		subtitle = "",
		enabled = true,
		steps = {},
		guides = {},
	}
end

 
 
 

local CARD = {}

function CARD:Init()
	self:SetTall(MRP.S(104))
	self:SetVariant("elevated")
	self:SetRadius(MRP.Radius.MD)

	self.Thumb = vgui.Create("MRPImage", self)
	self.Thumb:SetRadius(MRP.Radius.SM)

	self.Buttons = {}

	for _, def in ipairs({
		{ key = "edit", icon = "edit", tip = "Modifier" },
		{ key = "up", icon = "arrowup", tip = "Monter" },
		{ key = "down", icon = "arrowdown", tip = "Descendre" },
		{ key = "remove", icon = "trash", tip = "Supprimer" },
	}) do
		local button = vgui.Create("MRPIconButton", self)
		button:SetIcon(def.icon)
		button:MRPTooltip(def.tip)
		button.DoClick = function() self:OnAction(def.key) end

		self.Buttons[#self.Buttons + 1] = button
	end
end

function CARD:Setup(index, step)
	self.m_index = index
	self.m_step = step

	self.Thumb:SetIcon(step.icon or "star")

	if step.image then self.Thumb:SetURL(step.image) end

	return self
end

 
function CARD:OnAction(key) end

function CARD:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.SM)
	local size = MRP.S(38)

	local thumbW = MRP.S(132)
	local thumbH = h - pad * 2

	self.Thumb:SetPos(pad, pad)
	self.Thumb:SetSize(thumbW, thumbH)

	local x = w - pad

	for i = #self.Buttons, 1, -1 do
		x = x - size
		self.Buttons[i]:SetSize(size, size)
		self.Buttons[i]:SetPos(x, (h - size) / 2)
		x = x - MRP.S(MRP.Space.XXS)
	end

	self.m_textLeft = pad * 2 + thumbW
	self.m_textRight = x
end

function CARD:Paint(w, h)
	MRP.PaintSurface(self, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.MD))

	local step = self.m_step
	if not step then return end

	local left = self.m_textLeft or MRP.S(150)
	local width = (self.m_textRight or w) - left - MRP.S(MRP.Space.SM)

	if width < MRP.S(40) then return end

	 
	 
	MRP.Draw.Text(("%d."):format(self.m_index), MRP.Font.Caption,
		left, MRP.S(MRP.Space.SM) + MRP.S(2), MRP.Color.Accent)

	MRP.Draw.Text(MRP.Truncate(step.title ~= "" and step.title or "Sans titre",
		MRP.Font.BodyStrong, width - MRP.S(26)),
		MRP.Font.BodyStrong, left + MRP.S(26), MRP.S(MRP.Space.SM), MRP.Color.Text)

	local lines = MRP.WrapText(step.text or "", MRP.Font.Small, width)
	local y = MRP.S(MRP.Space.SM) + MRP.LineHeight("BodyStrong")

	for i = 1, math.min(2, #lines) do
		MRP.Draw.Text(lines[i], MRP.Font.Small, left, y, MRP.Color.TextMuted)

		y = y + MRP.LineHeight("Small")
	end

	if step.image then
		MRP.Icon("external", left, h - MRP.S(24), MRP.S(14), MRP.Color.TextDisabled)
	end
end

vgui.Register("MRPTutoStepCard", CARD, "MRPPanel")

 
 
 

 
 
 
local function openStepDialog(step, onSave)
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Étape du tutoriel")
	frame:SetSubtitle("Texte et illustration")
	frame:SetResponsiveSize(0.42, 0.72, 560, 520, 860, 900)
	frame:Open()

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.SM)

	local function field(label, value, placeholder, multiline)
		local title = list:Add("MRPSectionTitle")
		title:SetText(label)
		title:SetTall(MRP.S(20))

		local entry = list:Add("MRPTextEntry")
		entry:SetPlaceholder(placeholder or "")
		entry:SetValue(value or "")

		if multiline then
			entry:SetMultiline(true)
			entry:SetTall(MRP.S(200))
		end

		return entry
	end

	local caption = field("Légende", step.caption, "Étape 1, Bienvenue…")
	local title = field("Titre", step.title, "Ce que le joueur doit retenir")
	local body = field("Texte", step.text, "Expliquez, en quelques phrases.", true)
	local image = field("Image (URL)", step.image, "https://… .png ou .jpg")

	 
	local preview = list:Add("MRPImage")
	preview:SetRatio(16 / 9)
	preview:SetIcon(step.icon or "star")

	if step.image then preview:SetURL(step.image) end

	image.OnLoseFocus = function(entry)
		entry:OnEnter()
	end

	image.OnEnter = function(entry)
		local url = string.Trim(entry:GetValue())

		if url ~= "" and not MRP_Tuto.ValidImage(url) then
			return MRP.Notify("URL refusée : http(s) uniquement, et domaine autorisé.", "danger")
		end

		preview:SetURL(url)
	end

	 
	local iconTitle = list:Add("MRPSectionTitle")
	iconTitle:SetText("Icône, à défaut d'image")
	iconTitle:SetTall(MRP.S(20))

	local icon = list:Add("MRPComboBox")
	icon:SetPlaceholder("Aucune")
	icon:AddChoice("Aucune", "")

	for _, name in ipairs(iconNames()) do
		icon:AddChoice(name, name, name == step.icon)
	end

	icon.OnSelect = function(_, _, data)
		preview:SetIcon(data ~= "" and data or "star")
	end

	 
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
		local url = string.Trim(image:GetValue())

		if url ~= "" and not MRP_Tuto.ValidImage(url) then
			return MRP.Notify("URL d'image refusée.", "danger")
		end

		local _, iconData = icon:GetSelected()

		onSave({
			caption = MRP_Tuto.Clean(caption:GetValue(), CFG.MaxCaption),
			title   = MRP_Tuto.Clean(title:GetValue(), CFG.MaxTitle),
			text    = MRP_Tuto.Clean(body:GetValue(), CFG.MaxBody),
			image   = url ~= "" and url or nil,
			icon    = iconData ~= "" and iconData or nil,
		})

		frame:Close()
	end
end

 
 
 
 
 
 
 
 

local function verbLabel(id)
	for _, v in ipairs(MRP_Tuto.GuideVerbs()) do
		if v.id == id then return v.label end
	end

	return id
end

local function vendorChoices()
	local out = {}

	if MRP.Vendor and MRP.Vendor.Types then
		for _, def in ipairs(MRP.Vendor.Types()) do
			out[#out + 1] = { label = (def.label or def.id) .. "  (" .. def.id .. ")", data = def.id }
		end
	end

	return out
end

local function classChoices()
	local seen, out = {}, {}

	local function add(class)
		if not isstring(class) or seen[class] then return end

		seen[class] = true
		out[#out + 1] = { label = class, data = class }
	end

	 
	 
	for _, ent in ipairs(ents.GetAll()) do
		local class = ent:GetClass()

		if not ent:IsPlayer() and not ent:IsWeapon() and scripted_ents.GetStored(class) then add(class) end
	end

	 
	 
	for _, item in pairs(DarkRPEntities or {}) do
		if istable(item) then add(item.ent) end
	end

	table.sort(out, function(a, b) return a.label < b.label end)

	return out
end

 
local function f4Key(sectionID, item)
	return sectionID .. ":" .. tostring(item.cmd or item.entity or item.id or item.name)
end

local function f4Choices()
	local out = { { label = "Le menu " .. MRP.Keys.Bind("gm_showspare2") .. " lui-même", data = "" } }

	if not MRP_F4 or not MRP_F4.Shop then return out end

	 
	for _, def in ipairs(MRP_F4.SortedTabs and MRP_F4.SortedTabs(LocalPlayer()) or {}) do
		out[#out + 1] = { label = "Onglet › " .. tostring(def.label), data = "tab:" .. def.id }
	end

	 
	for _, job in ipairs(jobList()) do
		out[#out + 1] = { label = "Métier › " .. job.name, data = "job:" .. job.command }
	end

	for _, section in ipairs(MRP_F4.Shop) do
		for _, category in ipairs(MRP_F4.ItemCategories(section.id) or {}) do
			for _, entry in ipairs(category.members or {}) do
				local item = entry.item or entry

				if istable(item) and item.name then
					out[#out + 1] = { label = section.label .. " › " .. item.name, data = f4Key(section.id, item) }
				end
			end
		end
	end

	return out
end

local function filterChoices(verb)
	local _, tag = MRP_Tuto.FilterKey(verb)

	if not tag then return nil end

	local out = { { label = "Peu importe", data = "" } }

	if tag.options == "job" then
		for _, job in ipairs(jobList()) do out[#out + 1] = { label = job.name, data = job.command } end
	end

	return out, tag
end

 
 
 

local ROW = {}

function ROW:Init()
	self:SetTall(MRP.S(64))

	self.Buttons = {}

	for _, def in ipairs({
		{ key = "edit", icon = "edit", tip = "Modifier" },
		{ key = "up", icon = "arrowup", tip = "Monter" },
		{ key = "down", icon = "arrowdown", tip = "Descendre" },
		{ key = "remove", icon = "trash", tip = "Supprimer" },
	}) do
		local button = vgui.Create("MRPIconButton", self)
		button:SetIcon(def.icon)
		button:MRPTooltip(def.tip)
		button.DoClick = function() self:OnAction(def.key) end

		self.Buttons[#self.Buttons + 1] = button
	end
end

function ROW:Setup(index, step)
	self.m_index, self.m_step = index, step

	return self
end

function ROW:OnAction(key) end

function ROW:PerformLayout(w, h)
	local size = MRP.S(34)
	local x = w - MRP.S(MRP.Space.SM)

	for i = #self.Buttons, 1, -1 do
		x = x - size
		self.Buttons[i]:SetSize(size, size)
		self.Buttons[i]:SetPos(x, (h - size) / 2)
		x = x - MRP.S(MRP.Space.XXS)
	end

	self.m_textRight = x
end

function ROW:Paint(w, h)
	MRP.PaintSurface(self, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.MD))

	local step = self.m_step
	if not step then return end

	local left = MRP.S(MRP.Space.SM)
	local width = (self.m_textRight or w) - left - MRP.S(MRP.Space.SM)

	MRP.Draw.Text(("%d."):format(self.m_index), MRP.Font.Caption, left, MRP.S(MRP.Space.SM) + MRP.S(2), MRP.Color.Accent)

	MRP.Draw.Text(MRP.Truncate(step.title ~= "" and step.title or "Sans titre", MRP.Font.BodyStrong, width - MRP.S(26)),
		MRP.Font.BodyStrong, left + MRP.S(26), MRP.S(MRP.Space.SM), MRP.Color.Text)

	local target = step.target and step.target.kind ~= "none"
		and (" - cible : " .. step.target.kind .. (step.target.value ~= "" and (" " .. step.target.value) or "")) or ""

	MRP.Draw.Text(MRP.Truncate(verbLabel(step.verb) .. (step.filter and (" (" .. step.filter .. ")") or "") .. target,
		MRP.Font.Small, width), MRP.Font.Small, left, MRP.S(MRP.Space.SM) + MRP.LineHeight("BodyStrong"), MRP.Color.TextMuted)
end

vgui.Register("MRPTutoGuideStepRow", ROW, "MRPPanel")

 
 
 
local function openGuideStepDialog(step, onSave)
	step.target = step.target or { kind = "none", value = "" }

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Étape du parcours")
	frame:SetSubtitle("Ce qu'il faut faire, ce qui la valide, où est l'indice")
	frame:SetResponsiveSize(0.42, 0.8, 560, 560, 860, 980)
	frame:Open()

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.SM)

	local function section(label)
		local title = list:Add("MRPSectionTitle")
		title:SetText(label)
		title:SetTall(MRP.S(20))
	end

	local function entry(label, value, placeholder, tall)
		section(label)

		local e = list:Add("MRPTextEntry")
		e:SetPlaceholder(placeholder or "")
		e:SetValue(value or "")

		if tall then
			e:SetMultiline(true)
			e:SetTall(MRP.S(tall))
		end

		return e
	end

	local title = entry("Ce qu'il faut faire", step.title, "Passez à la mairie")
	local text = entry("Une ou deux phrases (facultatif)", step.text, "Le guichet de la mairie...", 90)

	 
	section("Ce qui valide l'étape")

	local verb = list:Add("MRPComboBox")

	for _, v in ipairs(MRP_Tuto.GuideVerbs()) do
		verb:AddChoice(v.label, v.id, v.id == step.verb)
	end

	if not verb:GetSelected() then verb:ChooseByData("tuto.manual", true) end

	section("Précision (facultatif : un métier pour « Prendre un métier »...)")

	local filter = list:Add("MRPTextEntry")
	filter:SetPlaceholder("Vide : peu importe")
	filter:SetValue(step.filter or "")

	local filterHelp = list:Add("MRPComboBox")
	filterHelp:SetPlaceholder("Suggestions")

	local function refreshFilter(id)
		filterHelp:Clear()
		filterHelp:SetPlaceholder("Suggestions")

		local choices = filterChoices(id)

		for _, c in ipairs(choices or {}) do filterHelp:AddChoice(c.label, c.data) end
	end

	filterHelp.OnSelect = function(_, _, data) filter:SetValue(data or "") end

	verb.OnSelect = function(_, _, data) refreshFilter(data) end

	refreshFilter(step.verb)

	 
	section("Où est l'indice")

	local kind = list:Add("MRPComboBox")

	for _, k in ipairs(MRP_Tuto.TargetKinds) do
		kind:AddChoice(k.label, k.id, k.id == step.target.kind)
	end

	if not kind:GetSelected() then kind:ChooseByData("none", true) end

	local value = list:Add("MRPTextEntry")
	value:SetPlaceholder("Type de PNJ, classe d'entité, « x y z » ou article du menu " .. MRP.Keys.Bind("gm_showspare2"))
	value:SetValue(step.target.value or "")

	local valueHelp = list:Add("MRPComboBox")
	valueHelp:SetPlaceholder("Suggestions")

	local here = list:Add("MRPButton")
	here:SetVariant("secondary")
	here:SetIcon("pin")
	here:SetLabel("Poser ici (ma position)")
	here:SizeToLabel()
	here.DoClick = function()
		kind:ChooseByData("pos")
		value:SetValue(MRP_Tuto.FormatPos(LocalPlayer():GetPos()))
	end

	local own = list:Add("MRPToggle")
	own:SetLabel("Seulement celle du joueur")
	own:SetDescription("Pour une entité de classe : sa plante, sa machine, pas celle du voisin.")
	own:SetChecked(step.target.own == true, true)

	local function refreshValue(id)
		valueHelp:Clear()
		valueHelp:SetPlaceholder("Suggestions")

		local choices = id == "vendor" and vendorChoices()
			or id == "class" and classChoices()
			or id == "f4" and f4Choices()
			or {}

		for _, c in ipairs(choices) do valueHelp:AddChoice(c.label, c.data) end
	end

	valueHelp.OnSelect = function(_, _, data) value:SetValue(data or "") end

	kind.OnSelect = function(_, _, data) refreshValue(data) end

	refreshValue(step.target.kind)

	local radius = entry("Distance d'arrivée, en mètres (« Arriver près de la cible »)",
		tostring(step.radius or CFG.NearRadius), tostring(CFG.NearRadius))

	 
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
		local _, verbID = verb:GetSelected()
		local _, kindID = kind:GetSelected()

		local raw = {
			title  = title:GetValue(),
			text   = text:GetValue(),
			verb   = verbID,
			filter = filter:GetValue(),
			target = { kind = kindID, value = value:GetValue(), own = own:GetChecked() },
			radius = tonumber(radius:GetValue()),
		}

		 
		 
		local clean = MRP_Tuto.SanitizeGuides({ { title = "x", steps = { raw } } })[1].steps[1]

		if clean.verb ~= raw.verb then
			MRP.Notify("Ce choix demande une cible adaptée : l'étape se validera par « C'est fait ».", "warning")
		end

		onSave(clean)
		frame:Close()
	end
end

 
 
 

 
 
 
 
local function openGuideDialog(guide, onSave, onDelete)
	guide.steps = guide.steps or {}

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Parcours guidé")
	frame:SetSubtitle("Proposé par « Me guider » à la fin du tutoriel, et par /" .. (CFG.GuideCommands or { "guide" })[1])
	frame:SetResponsiveSize(0.5, 0.8, 640, 560, 1000, 980)
	frame:Open()

	local head = vgui.Create("MRPColumn", frame.Body)
	head:Dock(TOP)
	head:SetGap(MRP.Space.XS)

	local title = head:Add("MRPTextEntry")
	title:SetPlaceholder("Nom du parcours : Premiers pas, Faire pousser...")
	title:SetValue(guide.title or "")

	local desc = head:Add("MRPTextEntry")
	desc:SetPlaceholder("Une phrase pour donner envie (facultatif)")
	desc:SetValue(guide.desc or "")

	local icon = head:Add("MRPComboBox")
	icon:SetPlaceholder("Icône")

	for _, name in ipairs(iconNames()) do icon:AddChoice(name, name, name == (guide.icon or "flag")) end

	local stepsTitle = vgui.Create("MRPSectionTitle", frame.Body)
	stepsTitle:Dock(TOP)
	stepsTitle:SetTall(MRP.S(28))
	stepsTitle:SetText("Étapes")

	local footer = vgui.Create("MRPRow", frame.Body)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("right")

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	local function refresh()
		list:Clear()

		if #guide.steps == 0 then
			local none = list:Add("MRPEmptyState")
			none:SetTall(MRP.S(180))
			none:SetTitle("Aucune étape")
			none:SetDescription("Une étape = un geste : aller quelque part, utiliser un PNJ, acheter...")
			none:SetIcon("flag")

			return
		end

		for index, step in ipairs(guide.steps) do
			local row = list:Add("MRPTutoGuideStepRow")
			row:Setup(index, step)

			row.OnAction = function(_, key)
				if key == "edit" then
					return openGuideStepDialog(table.Copy(step), function(updated)
						guide.steps[index] = updated
						refresh()
					end)
				end

				if key == "remove" then
					table.remove(guide.steps, index)
					return refresh()
				end

				local target = key == "up" and index - 1 or index + 1

				if target < 1 or target > #guide.steps then return end

				guide.steps[index], guide.steps[target] = guide.steps[target], guide.steps[index]

				refresh()
			end
		end
	end

	if onDelete then
		local delete = footer:Add("MRPButton")
		delete:SetVariant("danger")
		delete:SetIcon("trash")
		delete:SetLabel("Retirer le parcours")
		delete:SizeToLabel()
		delete.DoClick = function()
			MRP.Confirm("Retirer le parcours", "Le parcours sera retiré du tutoriel à l'enregistrement.", function()
				onDelete()
				frame:Close()
			end)
		end
	end

	local add = footer:Add("MRPButton")
	add:SetVariant("secondary")
	add:SetIcon("plus")
	add:SetLabel("Ajouter une étape")
	add:SizeToLabel()
	add.DoClick = function()
		if #guide.steps >= CFG.MaxGuideSteps then
			return MRP.Notify(("Maximum %d étapes par parcours."):format(CFG.MaxGuideSteps), "warning")
		end

		openGuideStepDialog({ title = "", text = "", verb = "tuto.near" }, function(step)
			guide.steps[#guide.steps + 1] = step
			refresh()
		end)
	end

	local save = footer:Add("MRPButton")
	save:SetLabel("Valider")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		local _, iconData = icon:GetSelected()

		guide.title = MRP.Clean(title:GetValue(), CFG.MaxGuideTitle)
		guide.desc = MRP.Clean(desc:GetValue(), CFG.MaxGuideText)
		guide.icon = iconData

		if guide.title == "" then return MRP.Notify("Donnez un nom au parcours.", "warning") end

		onSave(guide)
		frame:Close()
	end

	refresh()
end

 
 
 

function MRP_Tuto.OpenEditor()
	if IsValid(MRP_Tuto.Editor) then
		MRP_Tuto.Editor:Remove()
	end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Tutoriels de métier")
	frame:SetSubtitle("Ce que voit un joueur à sa première prise de poste")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.72, 0.84, 900, 600, 1500, 1000)
	frame:Open()

	MRP_Tuto.Editor = frame

	local draft = nil
	local rows = {}

	 
	local left = vgui.Create("MRPPanel", frame.Body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(260))
	left:SetVariant("sunken")
	left:SetPadding(MRP.Space.XS)

	local jobs = vgui.Create("MRPScrollPanel", left)
	jobs:Dock(FILL)
	jobs:SetItemSpacing(MRP.Space.XXS)

	 
	local right = vgui.Create("Panel", frame.Body)
	right:Dock(FILL)
	right:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	right.Paint = function() end

	local empty = vgui.Create("MRPEmptyState", right)
	empty:Dock(FILL)
	empty:SetTitle("Choisissez un métier")
	empty:SetDescription("La colonne de gauche liste tous les métiers du serveur.")
	empty:SetIcon("users")

	local editor = vgui.Create("Panel", right)
	editor:Dock(FILL)
	editor:SetVisible(false)
	editor.Paint = function() end

	 
	 
	 
	local head = vgui.Create("MRPColumn", editor)
	head:Dock(TOP)
	head:SetGap(MRP.Space.XS)

	local titleEntry = head:Add("MRPTextEntry")
	titleEntry:SetPlaceholder("Titre affiché en haut de la fenêtre")

	local subtitleEntry = head:Add("MRPTextEntry")
	subtitleEntry:SetPlaceholder("Sous-titre (facultatif)")

	local enabled = head:Add("MRPToggle")
	enabled:SetLabel("Tutoriel actif")
	enabled:SetDescription("Un tutoriel éteint n'est plus proposé automatiquement.")

	 
	local stepsTitle = vgui.Create("MRPSectionTitle", editor)
	stepsTitle:Dock(TOP)
	stepsTitle:SetTall(MRP.S(28))
	stepsTitle:SetText("Étapes")

	local footer = vgui.Create("MRPRow", editor)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("between")
	footer:SetTall(MRP.S(54))

	 
	 
	local guidesBox = vgui.Create("MRPPanel", editor)
	guidesBox:Dock(BOTTOM)
	guidesBox:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	guidesBox:SetTall(MRP.S(200))
	guidesBox:SetVariant("sunken")
	guidesBox:SetPadding(MRP.Space.XS)

	local guidesHead = vgui.Create("MRPRow", guidesBox)
	guidesHead:Dock(TOP)
	guidesHead:SetAlign("between")

	local guidesTitle = guidesHead:Add("MRPSectionTitle")
	guidesTitle:SetText("Parcours guidés")
	guidesTitle:SetWide(MRP.S(260))
	guidesTitle:SetTall(MRP.S(28))

	local addGuide = guidesHead:Add("MRPButton")
	addGuide:SetVariant("secondary")
	addGuide:SetIcon("plus")
	addGuide:SetLabel("Ajouter un parcours")
	addGuide:SizeToLabel()

	local guides = vgui.Create("MRPScrollPanel", guidesBox)
	guides:Dock(FILL)
	guides:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	guides:SetItemSpacing(MRP.Space.XXS)

	local steps = vgui.Create("MRPScrollPanel", editor)
	steps:Dock(FILL)
	steps:SetItemSpacing(MRP.Space.XS)

	local refreshJobs, loadJob, refreshSteps, refreshGuides

	function refreshGuides()
		guides:Clear()

		if not draft then return end

		if #draft.guides == 0 then
			local none = guides:Add("MRPListItem")
			none:SetLabel("Aucun parcours : le tutoriel s'arrête à ses écrans.")
			none:SetMuted(true)

			return
		end

		for index, guide in ipairs(draft.guides) do
			local row = guides:Add("MRPListItem")
			row:SetLabel(guide.title)
			row:SetMeta(#guide.steps .. " ét.")
			row.DoClick = function()
				openGuideDialog(table.Copy(guide), function(updated)
					draft.guides[index] = updated
					refreshGuides()
				end, function()
					table.remove(draft.guides, index)
					refreshGuides()
				end)
			end
		end
	end

	addGuide.DoClick = function()
		if not draft then return end

		if #draft.guides >= CFG.MaxGuides then
			return MRP.Notify(("Maximum %d parcours par tutoriel."):format(CFG.MaxGuides), "warning")
		end

		openGuideDialog({ title = "", desc = "", icon = "flag", steps = {} }, function(guide)
			draft.guides[#draft.guides + 1] = guide
			refreshGuides()
		end)
	end

	 
	function refreshSteps()
		steps:Clear()

		if not draft then return end

		if #draft.steps == 0 then
			local none = steps:Add("MRPEmptyState")
			none:SetTall(MRP.S(200))
			none:SetTitle("Aucune étape")
			none:SetDescription("Ajoutez la première : une idée par étape.")
			none:SetIcon("info")

			return
		end

		for index, step in ipairs(draft.steps) do
			local card = steps:Add("MRPTutoStepCard")
			card:Setup(index, step)

			card.OnAction = function(_, key)
				if key == "edit" then
					return openStepDialog(table.Copy(step), function(updated)
						draft.steps[index] = updated
						refreshSteps()
					end)
				end

				if key == "remove" then
					return MRP.Confirm("Supprimer l'étape",
						"L'étape « " .. (step.title ~= "" and step.title or "sans titre") ..
						" » sera retirée du tutoriel.", function()
							table.remove(draft.steps, index)
							refreshSteps()
						end)
				end

				local target = key == "up" and index - 1 or index + 1

				if target < 1 or target > #draft.steps then return end

				draft.steps[index], draft.steps[target] = draft.steps[target], draft.steps[index]

				refreshSteps()
			end
		end
	end

	function loadJob(job)
		draft = draftFor(job)

		empty:SetVisible(false)
		editor:SetVisible(true)

		titleEntry:SetValue(draft.title or "")
		subtitleEntry:SetValue(draft.subtitle or "")
		enabled:SetChecked(draft.enabled ~= false, true)

		for command, row in pairs(rows) do
			row:SetSelected(command == job)
		end

		refreshSteps()
		refreshGuides()
	end

	function refreshJobs()
		jobs:Clear()
		rows = {}

		for _, job in ipairs(jobList()) do
			local entry = MRP_Tuto.Get(job.command)
			local count = entry and #(entry.steps or {}) or 0

			local row = jobs:Add("MRPListItem")
			row.Job = job.command
			row:SetLabel(job.name)
			row:SetMuted(count == 0)
			row:SetSelected(draft and draft.job == job.command)
			row:SetMeta(count == 0 and "0 ét."
				or (entry.enabled == false and "éteint" or count .. " ét."))
			row.DoClick = function() loadJob(job.command) end

			rows[job.command] = row
		end
	end

	 
	local addStep = footer:Add("MRPButton")
	addStep:SetVariant("secondary")
	addStep:SetIcon("plus")
	addStep:SetLabel("Ajouter une étape")
	addStep:SizeToLabel()
	addStep.DoClick = function()
		if not draft then return end

		if #draft.steps >= CFG.MaxSteps then
			return MRP.Notify(("Maximum %d étapes par tutoriel."):format(CFG.MaxSteps), "warning")
		end

		openStepDialog({ caption = "", title = "", text = "", icon = "info" }, function(step)
			draft.steps[#draft.steps + 1] = step
			refreshSteps()
		end)
	end

	local tools = footer:Add("MRPRow")
	tools:SetGap(MRP.Space.XS)

	local function collect()
		draft.title = MRP_Tuto.Clean(titleEntry:GetValue(), CFG.MaxTitle)
		draft.subtitle = MRP_Tuto.Clean(subtitleEntry:GetValue(), CFG.MaxTitle)
		draft.enabled = enabled:GetChecked()

		return draft
	end

	local preview = tools:Add("MRPButton")
	preview:SetVariant("ghost")
	preview:SetIcon("external")
	preview:SetLabel("Aperçu")
	preview:SizeToLabel()
	preview.DoClick = function()
		if not draft then return end

		MRP_Tuto.OpenWindow(draft.job, true, table.Copy(collect()))
	end

	local resetAll = tools:Add("MRPButton")
	resetAll:SetVariant("ghost")
	resetAll:SetIcon("refresh")
	resetAll:SetLabel("Reproposer à tous")
	resetAll:SizeToLabel()
	resetAll:MRPTooltip("Efface l'historique : tous les joueurs reverront ce tutoriel")
	resetAll.DoClick = function()
		if not draft then return end

		MRP.Confirm("Reproposer à tous",
			"Tous les joueurs reverront ce tutoriel, y compris ceux qui avaient demandé à ne plus le voir.",
			function()
				net.Start("mrp_tuto.ResetAll")
					net.WriteString(draft.job)
				net.SendToServer()
			end)
	end

	local remove = tools:Add("MRPButton")
	remove:SetVariant("danger")
	remove:SetIcon("trash")
	remove:SetLabel("Supprimer")
	remove:SizeToLabel()
	remove.DoClick = function()
		if not draft then return end

		MRP.Confirm("Supprimer le tutoriel",
			"Le tutoriel de « " .. MRP_Tuto.JobName(draft.job) .. " » et toutes ses étapes seront effacés.",
			function()
				net.Start("mrp_tuto.Delete")
					net.WriteString(draft.job)
				net.SendToServer()
			end)
	end

	local save = tools:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		if not draft then return end

		local payload = collect()

		net.Start("mrp_tuto.Save")

		if not MRP.Net.WriteTable(payload) then
			net.SendToServer()    

			return MRP.Notify("Tutoriel trop volumineux : raccourcissez les textes.", "danger")
		end

		net.SendToServer()
	end

	 
	 
	local toolsWide = 0

	for index, child in ipairs(tools:GetChildren()) do
		toolsWide = toolsWide + child:GetWide()

		if index > 1 then toolsWide = toolsWide + MRP.S(MRP.Space.XS) end
	end

	tools:SetWide(toolsWide)
	tools:SizeToChildren()
	footer:InvalidateLayout()

	 
	MRP.Sync.OnChange(MRP_Tuto.SyncKey, "editor", function()
		if not IsValid(frame) then return end

		refreshJobs()
	end)

	frame.OnClose = function()
		MRP.Sync.StopListening(MRP_Tuto.SyncKey, "editor")
	end

	refreshJobs()
end

net.Receive("mrp_tuto.OpenEditor", function()
	MRP_Tuto.OpenEditor()
end)

concommand.Add("mrp_tuto_editor", function()
	MRP_Tuto.OpenEditor()
end, nil, "Ouvre l'editeur de tutoriels (le serveur refusera d'enregistrer sans le privilege)")

