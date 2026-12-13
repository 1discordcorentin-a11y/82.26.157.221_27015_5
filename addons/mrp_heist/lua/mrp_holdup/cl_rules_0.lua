-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_holdup/cl_rules.lua














MRP_Holdup = MRP_Holdup or {}

local CFG = MRP_Holdup.Config

local frame

 
 
 

local function workingCopy()
	return table.Copy(MRP_Holdup.CleanRules(MRP_Holdup.Rules()))
end

 
 
 
 
 
 
 
 
 

local function displayName(name, class)
	name = tostring(name or "")

	 
	if string.sub(name, 1, 1) == "#" then name = language.GetPhrase(string.sub(name, 2)) end

	name = string.Trim(name)

	return name ~= "" and name or class
end

 
local function installed()
	local out, seen = {}, {}

	local function push(class, name)
		class = MRP_Holdup.CleanClass(class)

		if class == "" or seen[class] then return end

		 
		 
		if string.find(class, "base", 1, true) or MRP_Holdup.HardKept(class) then return end

		seen[class] = true

		out[#out + 1] = { class = class, name = displayName(name, class) }
	end

	for _, swep in ipairs(weapons.GetList()) do
		push(swep.ClassName, swep.PrintName)
	end

	for class, entry in pairs(list.Get("Weapon")) do
		push(class, istable(entry) and entry.PrintName)
	end

	table.sort(out, function(a, b)
		local fa, fb = MRP.Fold(a.name), MRP.Fold(b.name)

		if fa ~= fb then return fa < fb end

		return a.class < b.class
	end)

	return out
end

 
 
 
 
local function pickWeapons(family, def, refresh)
	local dialog = vgui.Create("MRPFrame")
	dialog:SetTitle("Armes du serveur")
	dialog:SetSubtitle(def.label)
	dialog:SetIcon(def.icon)
	dialog:SetResponsiveSize(0.36, 0.66, 480, 440, 720, 860)
	dialog:Open()

	local search = vgui.Create("MRPSearch", dialog.Body)
	search:Dock(TOP)
	search:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	search:SetPlaceholder("Nom ou classe…")

	local footer = vgui.Create("MRPRow", dialog.Body)
	footer:Dock(BOTTOM)
	footer:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	footer:SetAlign("right")

	local done = footer:Add("MRPButton")
	done:SetLabel("Terminé")
	done:SetIcon("check")
	done:SizeToLabel()
	done.DoClick = function() dialog:Close() end

	local list = vgui.Create("MRPScrollPanel", dialog.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	local pool = installed()
	local filter = ""

	local function indexOf(class)
		for i, entry in ipairs(family.classes) do
			if entry.class == class then return i end
		end
	end

	local function fill()
		if not IsValid(list) then return end

		list:GetCanvas():Clear()

		local needle = MRP.Fold(filter)

		for _, w in ipairs(pool) do
			if needle == "" or string.find(MRP.Fold(w.name .. " " .. w.class), needle, 1, true) then
				local row = list:Add("MRPListItem")
				row:Dock(TOP)
				row:SetLabel(w.name)
				row:SetMeta(w.class)
				row:SetIcon(indexOf(w.class) and "check" or "weapon")
				row:SetSelected(indexOf(w.class) ~= nil)
				row.DoClick = function()
					local at = indexOf(w.class)

					if at then
						table.remove(family.classes, at)
					elseif #family.classes >= CFG.MaxRules then
						return MRP.Notify("Liste pleine.", "warning")
					else
						family.classes[#family.classes + 1] = {
							class = w.class,
							label = MRP_Holdup.CleanText(w.name, CFG.MaxName),
						}
					end

					row:SetSelected(indexOf(w.class) ~= nil)
					row:SetIcon(indexOf(w.class) and "check" or "weapon")

					refresh()
				end
			end
		end

		list:InvalidateLayout(true)
	end

	search.OnSearch = function(_, text)
		filter = text or ""

		fill()
	end

	fill()
	search:RequestFocus()
end

 
 
 

local EMPTY = {
	trigger = {
		whitelist = "En liste blanche, une liste vide veut dire : aucune arme ne braque.",
		blacklist = "En liste noire, une liste vide veut dire : n'importe quoi braque.",
	},
	confiscate = {
		whitelist = "En liste blanche, une liste vide veut dire : rien n'est confisqué.",
		blacklist = "En liste noire, une liste vide veut dire : tout est confisqué, sauf les intouchables.",
	},
	comms = {
		whitelist = "En liste blanche, une liste vide veut dire : aucun moyen de communication n'est retiré.",
		blacklist = "En liste noire, une liste vide veut dire : tout est considéré comme un moyen de communication.",
	},
}

 
local function buildFamily(parent, family, def, refresh)
	local mode = parent:Add("MRPComboBox")
	mode:Dock(TOP)
	mode:SetIcon("filter")

	for _, entry in ipairs(MRP_Holdup.Modes) do
		mode:AddChoice(entry.label, entry.value, family.mode == entry.value)
	end

	mode.OnSelect = function(_, _, data)
		family.mode = data == "blacklist" and "blacklist" or "whitelist"

		refresh()
	end

	local help = parent:Add("MRPLabel")
	help:Dock(TOP)
	help:SetRole("Caption")
	help:SetColor(MRP.Color.TextMuted)
	help:SetWrap(true)
	help:SetAutoHeight(true)
	help:SetText(def.help)

	 

	local pick = parent:Add("MRPButton")
	pick:Dock(TOP)
	pick:SetLabel("Choisir parmi les armes du serveur")
	pick:SetIcon("weapon")
	pick:SetVariant("secondary")  
	pick.DoClick = function() pickWeapons(family, def, refresh) end

	local other = parent:Add("MRPLabel")
	other:Dock(TOP)
	other:SetRole("Caption")
	other:SetColor(MRP.Color.TextMuted)
	other:SetWrap(true)
	other:SetAutoHeight(true)
	other:SetText("Ou une classe absente de la liste :")

	local row = parent:Add("MRPRow")
	row:Dock(TOP)
	row:SetGap(MRP.Space.XS)
	row:SetAlign("between")

	local class = row:Add("MRPTextEntry")
	class:SetPlaceholder("Classe, par exemple weapon_pistol")
	class:SetWide(MRP.S(280))

	local label = row:Add("MRPTextEntry")
	label:SetPlaceholder("Nom affiché (facultatif)")
	label:SetWide(MRP.S(220))

	local add = row:Add("MRPButton")
	add:SetLabel("Ajouter")
	add:SetIcon("plus")
	add:SizeToLabel()

	local function commit()
		local cleaned = MRP_Holdup.CleanClass(class:GetValue())

		if cleaned == "" then
			return MRP.Notify("Indiquez une classe.", "warning")
		end

		 
		 
		 
		if MRP_Holdup.HardKept(cleaned) then
			return MRP.Notify("Cette classe est hors du braquage, quel que soit le réglage.", "danger")
		end

		for _, existing in ipairs(family.classes) do
			if existing.class == cleaned then
				return MRP.Notify("Cette classe est déjà dans la liste.", "warning")
			end
		end

		if #family.classes >= CFG.MaxRules then
			return MRP.Notify("Liste pleine.", "warning")
		end

		family.classes[#family.classes + 1] = {
			class = cleaned,
			label = MRP_Holdup.CleanText(label:GetValue(), CFG.MaxName),
		}

		class:SetValue("")
		label:SetValue("")

		refresh()
	end

	add.DoClick = commit
	class.OnEnter = commit

	 

	if #family.classes == 0 then
		local empty = parent:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetIcon(def.icon)
		empty:SetTitle("Liste vide")
		empty:SetDescription(EMPTY[def.id][family.mode])

		return
	end

	for index, entry in ipairs(family.classes) do
		local item = parent:Add("MRPListItem")
		item:Dock(TOP)
		item:SetLabel(entry.label ~= "" and entry.label or entry.class)
		item:SetMeta(entry.class)
		item:SetIcon(def.icon)

		






		item.DoClick = function()
			MRP.Confirm("Retirer cette classe ?",
				("« %s » sortira de la liste « %s ». Rien n'est enregistré tant que vous n'avez pas cliqué sur Enregistrer.")
					:format(entry.class, def.label),
				function()
					table.remove(family.classes, index)

					refresh()
				end)
		end

		item:MRPTooltip("Cliquer pour retirer de la liste")
	end
end

 
 
 

 
function MRP_Holdup.OpenRules()
	if IsValid(frame) then
		frame:MoveToFront()

		return
	end

	if not MRP.HasAccess(LocalPlayer(), MRP_Holdup.Privilege) then
		return MRP.Notify("Réservé aux superadministrateurs.", "danger")
	end

	 
	 
	 
	local rules = workingCopy()

	 
	 
	 
	MRP_Holdup.EditorRules = rules

	 
	 
	local refresh

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Braquage")
	frame:SetSubtitle("Ce qui braque, ce qui se confisque, ce qui se tait")
	frame:SetIcon("edit")
	frame:SetResponsiveSize(0.52, 0.68, 720, 520, 1080, 900)
	frame:Open()

	frame.Tabs = vgui.Create("MRPTabs", frame.Body)
	frame.Tabs:Dock(TOP)

	for _, fam in ipairs(MRP_Holdup.Families) do
		frame.Tabs:AddTab(fam.id, fam.label, fam.icon)
	end

	 
	frame.Tabs:SetMemory("mrp_holdup.rules")

	local footer = vgui.Create("MRPRow", frame.Body)
	footer:Dock(BOTTOM)
	footer:SetAlign("right")
	footer:SetGap(MRP.Space.XS)

	 
	 
	local reset = footer:Add("MRPButton")
	reset:SetLabel("Valeurs d'usine")
	reset:SetVariant("ghost")
	reset:SetIcon("refresh")
	reset:SizeToLabel()
	reset.DoClick = function()
		MRP.Confirm("Revenir aux valeurs d'usine ?",
			"Les trois listes reprennent leur contenu de départ. Rien n'est enregistré tant que vous n'avez pas cliqué sur Enregistrer.",
			function()
				rules = table.Copy(MRP_Holdup.CleanRules(MRP_Holdup.DefaultRules))
				MRP_Holdup.EditorRules = rules

				refresh()
			end)
	end

	local cancel = footer:Add("MRPButton")
	cancel:SetLabel("Annuler")
	cancel:SetVariant("ghost")
	cancel:SizeToLabel()
	cancel.DoClick = function() frame:Close() end

	local save = footer:Add("MRPButton")
	save:SetLabel("Enregistrer")
	save:SetIcon("check")
	save:SizeToLabel()
	save.DoClick = function()
		net.Start("mrp_holdup.SaveRules")
			MRP.Net.WriteTable(rules)
		net.SendToServer()

		frame:Close()
	end

	local content = vgui.Create("MRPScrollPanel", frame.Body)
	content:Dock(FILL)
	content:SetItemSpacing(MRP.Space.SM)

	refresh = function()
		if not IsValid(content) then return end

		 
		 
		 
		 
		content:GetCanvas():Clear()

		local id = frame.Tabs:GetActiveTab()

		for _, fam in ipairs(MRP_Holdup.Families) do
			if fam.id == id then
				buildFamily(content, rules[fam.id], fam, refresh)
				break
			end
		end
	end

	frame.Tabs.OnTabChanged = function() refresh() end

	refresh()
end

concommand.Add("mrp_holdup_rules", function()
	MRP_Holdup.OpenRules()
end)

