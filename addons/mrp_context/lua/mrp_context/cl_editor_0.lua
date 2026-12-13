-- oink.industries
-- lua source: addons/mrp_context/lua/mrp_context/cl_editor.lua














MRP_Context = MRP_Context or {}

local CFG = MRP_Context.Config

 
 
 

 
local function iconNames()
	local out = {}

	for name in pairs(MRP.Icons or {}) do out[#out + 1] = name end

	table.sort(out)

	return out
end

 
 
 
local function serverGroups()
	local out = MRP.Mod and MRP.Mod.Groups() or {}

	if #out == 0 then out = { "user", "admin", "superadmin" } end

	table.sort(out)

	return out
end

 
local function kindLabel(id)
	for _, kind in ipairs(MRP_Context.Kinds) do
		if kind.id == id then return kind.label end
	end

	return id
end

 
local function valueHint(kind)
	if kind == "chat" then return "/advert Bonjour" end
	if kind == "url" then return "https://discord.gg/…" end

	return "mrp_f4"
end

 
 
 

local frame

 
function MRP_Context.OpenEditor()
	if IsValid(frame) then frame:Close() end

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Menu contextuel")
	frame:SetSubtitle("Ce que la touche " .. MRP.Keys.Bind("+menu_context") .. " propose aux joueurs")
	frame:SetIcon("menu")
	frame:SetResponsiveSize(0.62, 0.7, 760, 460, 1080, 760)
	frame:Open()

	 
	 
	local draft = table.Copy(MRP.Sync.Get(MRP_Context.SyncKey) or {})
	local selected = nil

	local refreshList, loadItem

	 
	local left = vgui.Create("MRPPanel", frame.Body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(300))
	left:SetVariant("ghost")

	local listTitle = vgui.Create("MRPLabel", left)
	listTitle:Dock(TOP)
	listTitle:SetRole("Label")
	listTitle:SetText("Entrées")

	local add = vgui.Create("MRPButton", left)
	add:Dock(BOTTOM)
	add:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	add:SetVariant("secondary")
	add:SetIcon("plus")
	add:SetLabel("Ajouter une entrée")

	local list = vgui.Create("MRPScrollPanel", left)
	list:Dock(FILL)
	list:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	list:SetItemSpacing(MRP.Space.XXS)

	 
	local right = vgui.Create("MRPPanel", frame.Body)
	right:Dock(FILL)
	right:SetVariant("ghost")
	right:DockPadding(MRP.S(MRP.Space.MD), 0, 0, 0)

	local empty = vgui.Create("MRPEmptyState", right)
	empty:Dock(FILL)
	empty:SetIcon("menu")
	empty:SetTitle("Aucune entrée choisie")
	empty:SetDescription("Choisissez une entrée à gauche, ou ajoutez-en une.")

	local form = vgui.Create("MRPScrollPanel", right)
	form:Dock(FILL)
	form:SetItemSpacing(MRP.Space.SM)
	form:SetVisible(false)

	local function field(label, help)
		local caption = form:Add("MRPLabel")
		caption:SetRole("Label")
		caption:SetText(label)

		if help then
			local hint = form:Add("MRPLabel")
			hint:SetRole("Caption")
			hint:SetWrap(true)
			hint:SetColor(MRP.Color.TextMuted)
			hint:SetText(help)
		end
	end

	field("Intitulé", ("Deux mots au plus : %d caractères."):format(CFG.MaxLabel))

	local labelEntry = form:Add("MRPTextEntry")
	labelEntry:SetPlaceholder("Menu F4")

	field("Icône")

	local iconBox = form:Add("MRPComboBox")
	iconBox:SetPlaceholder("Choisir une icône")

	for _, name in ipairs(iconNames()) do iconBox:AddChoice(name, name) end

	field("Action")

	local kindBox = form:Add("MRPComboBox")

	for _, kind in ipairs(MRP_Context.Kinds) do
		kindBox:AddChoice(kind.label, kind.id)
	end

	local kindHelp = form:Add("MRPLabel")
	kindHelp:SetRole("Caption")
	kindHelp:SetWrap(true)
	kindHelp:SetColor(MRP.Color.TextMuted)

	local valueEntry = form:Add("MRPTextEntry")

	field("Rangs qui la voient",
		"Aucun coché : tout le monde la voit. L'héritage compte, un superadmin " ..
		"voit ce qui est réservé aux admins.")

	local groupBoxes = {}

	for _, name in ipairs(serverGroups()) do
		local box = form:Add("MRPCheckBox")
		box:SetLabel(name)

		groupBoxes[name] = box
	end

	 
	




	local function current()
		return selected and draft[selected] or nil
	end

	labelEntry.OnChange = function(pnl)
		local item = current()

		if not item then return end

		item.label = string.sub(pnl:GetValue() or "", 1, CFG.MaxLabel * 2)

		refreshList(true)
	end

	iconBox.OnSelect = function(_, _, data)
		local item = current()

		if not item then return end

		item.icon = data

		refreshList(true)
	end

	local function applyKind(kind)
		kindHelp:SetText("")

		for _, def in ipairs(MRP_Context.Kinds) do
			if def.id == kind then kindHelp:SetText(def.help) end
		end

		valueEntry:SetPlaceholder(valueHint(kind))
		form:InvalidateLayout()
	end

	kindBox.OnSelect = function(_, _, data)
		local item = current()

		if not item then return end

		item.kind = data

		applyKind(data)
		refreshList(true)
	end

	valueEntry.OnChange = function(pnl)
		local item = current()

		if not item then return end

		item.value = string.sub(pnl:GetValue() or "", 1, CFG.MaxValue)
	end

	for name, box in pairs(groupBoxes) do
		box.OnChange = function(_, checked)
			local item = current()

			if not item then return end

			item.groups = item.groups or {}

			if checked then
				if not table.HasValue(item.groups, name) then
					item.groups[#item.groups + 1] = name
				end
			else
				table.RemoveByValue(item.groups, name)
			end

			refreshList(true)
		end
	end

	 
	function loadItem(index)
		selected = index

		local item = draft[index]

		empty:SetVisible(item == nil)
		form:SetVisible(item ~= nil)

		if not item then return refreshList(true) end

		labelEntry:SetValue(item.label or "")
		valueEntry:SetValue(item.value or "")
		iconBox:ChooseByData(item.icon or "star", true)
		kindBox:ChooseByData(item.kind or "cmd", true)

		applyKind(item.kind or "cmd")

		for name, box in pairs(groupBoxes) do
			box:SetChecked(table.HasValue(item.groups or {}, name), true)
		end

		refreshList(true)
	end

	 
	 
	 
	function refreshList(keep)
		 
		 
		list:GetCanvas():Clear()

		for index, item in ipairs(draft) do
			local row = list:Add("MRPListItem")
			row:SetLabel(item.label ~= "" and item.label or "Sans intitulé")
			row:SetIcon(item.icon or "star")
			row:SetMeta(kindLabel(item.kind))
			row:SetMuted(item.value == nil or item.value == "")
			row:SetSelected(index == selected)
			row.DoClick = function() loadItem(index) end
		end

		if not keep and selected and not draft[selected] then loadItem(nil) end
	end

	 
	add.DoClick = function()
		if #draft >= CFG.MaxItems then
			return MRP.Notify(("Maximum %d entrées : le menu doit rester court.")
				:format(CFG.MaxItems), "warning")
		end

		draft[#draft + 1] = {
			label = "Nouvelle entrée",
			icon = "star",
			kind = "cmd",
			value = "",
			groups = {},
		}

		loadItem(#draft)
	end

	local footer = vgui.Create("MRPRow", frame.Body)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetGap(MRP.Space.XS)
	footer:SetAlign("right")

	local function move(step)
		local index = selected

		if not index then return end

		local target = index + step

		if target < 1 or target > #draft then return end

		draft[index], draft[target] = draft[target], draft[index]

		loadItem(target)
	end

	local up = footer:Add("MRPIconButton")
	up:SetIcon("arrowup")
	up:MRPTooltip("Monter")
	up.DoClick = function() move(-1) end

	local down = footer:Add("MRPIconButton")
	down:SetIcon("arrowdown")
	down:MRPTooltip("Descendre")
	down.DoClick = function() move(1) end

	local remove = footer:Add("MRPButton")
	remove:SetVariant("danger")
	remove:SetIcon("trash")
	remove:SetLabel("Supprimer")
	remove:SizeToLabel()
	remove.DoClick = function()
		local item = current()

		if not item then return end

		MRP.Confirm("Supprimer l'entrée",
			"L'entrée « " .. (item.label ~= "" and item.label or "sans intitulé") ..
			" » sera retirée du menu.", function()
				table.remove(draft, selected)

				local next = math.min(selected, #draft)

				loadItem(next > 0 and next or nil)
			end)
	end

	local save = footer:Add("MRPButton")
	save:SetIcon("check")
	save:SetLabel("Enregistrer")
	save:SizeToLabel()
	save.DoClick = function()
		net.Start("mrp_context.Save")

		if not MRP.Net.WriteTable(draft) then
			net.SendToServer()    

			return MRP.Notify("Menu trop volumineux : raccourcissez les entrées.", "danger")
		end

		net.SendToServer()
	end

	 
	 
	local wide = 0

	for index, child in ipairs(footer:GetChildren()) do
		wide = wide + child:GetWide()

		if index > 1 then wide = wide + MRP.S(MRP.Space.XS) end
	end

	footer:SetWide(wide)
	footer:SizeToChildren()

	 
	





	MRP.Sync.OnChange(MRP_Context.SyncKey, "editor", function(items)
		if not IsValid(frame) then return end

		draft = table.Copy(items or {})

		loadItem(selected and draft[selected] and selected or nil)
	end)

	frame.OnClose = function()
		MRP.Sync.StopListening(MRP_Context.SyncKey, "editor")
	end

	refreshList()
	loadItem(draft[1] and 1 or nil)
end

concommand.Add("mrp_context_editor", function()
	MRP_Context.OpenEditor()
end, nil, "Ouvre l'editeur du menu contextuel (le serveur refusera d'enregistrer sans le privilege)")

