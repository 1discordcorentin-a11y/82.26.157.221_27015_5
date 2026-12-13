-- oink.industries
-- lua source: addons/mrp_inventory/lua/mrp_inventory/cl_trunk.lua


















MRP_Inventory = MRP_Inventory or {}

 
MRP_Inventory.Trunk = MRP_Inventory.Trunk or {}
MRP_Inventory.TrunkCount = MRP_Inventory.TrunkCount or 0

local frame

 
 
 

 
local function move(uid, toTrunk)
	net.Start("mrp_inventory.TrunkMove")
		net.WriteUInt(uid, 32)
		net.WriteBool(toTrunk)
	net.SendToServer()
end

 
local function rebuild()
	if not IsValid(frame) then return end

	frame:SetSubtitle(("Coffre %d/%d, sac %d/%d")
		:format(#MRP_Inventory.Trunk, MRP_Inventory.TrunkCount,
			#MRP_Inventory.Bag, MRP_Inventory.SlotCount))

	frame.Content:Clear()

	local tab = frame.Tabs:GetActiveTab()

	if tab == "carried" then
		return MRP_Inventory.BuildCarriedList(frame.Content, {
			empty = "Vous ne portez aucune arme à charger.",
			meta = "Charger",
			pending = "Chargement…",
			onClick = function(class)
				net.Start("mrp_inventory.TrunkStore")
					MRP.Net.WriteString(class, MRP_Inventory.Config.MaxClass)
				net.SendToServer()
			end,
		})
	end

	if tab == "bag" then
		 
		 
		hook.Run("MRP.Inventory.TrunkBagExtra", frame.Content, frame)

		if #MRP_Inventory.Bag == 0 then
			local empty = frame.Content:Add("MRPEmptyState")
			empty:Dock(TOP)
			empty:SetIcon("license")
			empty:SetTitle("Le sac est vide")
			empty:SetDescription("Rien de rangé sur vous. Une arme en main se charge depuis l'onglet « Sur moi ».")

			return
		end

		return MRP_Inventory.BuildItemGrid(frame.Content, MRP_Inventory.Bag,
			MRP_Inventory.SlotCount, {
				label = "Charger dans le coffre",
				icon = "arrowdown",
				onClick = function(item) move(item.uid, true) end,
			})
	end

	if #MRP_Inventory.Trunk == 0 then
		local empty = frame.Content:Add("MRPEmptyState")
		empty:Dock(TOP)
		empty:SetIcon("license")
		empty:SetTitle("Le coffre est vide")
		empty:SetDescription(("%d emplacements. Chargez depuis l'onglet « Sac », ou poussez un objet contre l'arrière du véhicule.")
			:format(MRP_Inventory.TrunkCount))

		return
	end

	 
	 
	local mine = LocalPlayer():SteamID64()

	MRP_Inventory.BuildItemGrid(frame.Content, MRP_Inventory.Trunk,
		MRP_Inventory.TrunkCount, {
			resolve = function(item)
				local onClick = function() move(item.uid, false) end

				 
				 
				if item.held then
					return { label = "Poser derrière le véhicule", icon = "arrowup", onClick = onClick }
				end

				if not item.bound then
					 
					local label = hook.Run("MRP.Inventory.TrunkItemLabel", item)

					return { label = isstring(label) and label or "Sortir du coffre", icon = "arrowup", onClick = onClick }
				end

				if item.holder == mine then
					return { label = "Remettre dans le coffre", icon = "arrowdown", onClick = onClick }
				end

				if item.holder or item.kind ~= "weapon" then return nil end

				return { label = "Prendre en main", icon = "arrowup", onClick = onClick }
			end,
		})
end

 
 
 

local function closeFrame()
	if IsValid(frame) then
		frame.m_silent = true

		frame:Close()
	end

	frame = nil
end

MRP_Inventory.CloseTrunkFrame = closeFrame

 
 
function MRP_Inventory.RefreshTrunkFrame()
	if IsValid(frame) then rebuild() end
end

 
local function show(ent)
	if not IsValid(frame) then
		frame = vgui.Create("MRPFrame")
		frame:SetIcon("license")
		frame:SetResponsiveSize(0.54, 0.68, 700, 500, 1120, 880)

		 
		 
		 
		frame:SetVeil(false)

		frame:Open()

		frame.OnClose = function(self)
			 
			 
			if not self.m_silent then
				net.Start("mrp_inventory.TrunkClose")
				net.SendToServer()
			end

			frame = nil
		end

		frame.Tabs = vgui.Create("MRPTabs", frame.Body)
		frame.Tabs:Dock(TOP)
		frame.Tabs:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))
		frame.Tabs:AddTab("trunk", "Coffre", "license")

		 
		if MRP_Inventory.TrunkPersonal(ent) then
			frame.Tabs:AddTab("bag", "Sac", "license")
			frame.Tabs:AddTab("carried", "Sur moi", "shield")
		end
		frame.Tabs.OnTabChanged = function() rebuild() end

		local footer = vgui.Create("MRPRow", frame.Body)
		footer:Dock(BOTTOM)
		footer:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
		footer:SetAlign("between")

		local hint = footer:Add("MRPLabel")
		hint:SetRole("Caption")
		hint:SetColor(MRP.Color.TextMuted)
		hint:SetText("Ce coffre appartient au véhicule : il part avec lui. " ..
			"S'en éloigner ferme la fenêtre.")
		hint:SizeToContentsX()

		footer:SizeToChildren()

		frame.Content = vgui.Create("MRPScrollPanel", frame.Body)
		frame.Content:Dock(FILL)
		frame.Content:SetItemSpacing(MRP.Space.SM)

		MRP_Inventory.WatchCarried(frame, "carried", rebuild)
	end

	local name = ""

	if IsValid(ent) then
		 
		 
		 
		name = (isstring(ent.VehicleName) and ent.VehicleName)
			or (ent.GetVehicleName and ent:GetVehicleName())
			or (ent.GetNWString and ent:GetNWString("VehicleName", ""))
			or ""
	end

	frame:SetTitle(name ~= "" and ("Coffre : " .. name) or "Coffre du véhicule")

	rebuild()
end

 
 
 

net.Receive("mrp_inventory.TrunkSync", function()
	local ent = net.ReadEntity()

	MRP_Inventory.TrunkCount = net.ReadUInt(8)

	local items = MRP.Net.ReadTable(48000)

	MRP_Inventory.Trunk = istable(items) and items or {}

	show(ent)
end)

net.Receive("mrp_inventory.TrunkClose", function()
	closeFrame()
end)

 
 
 
hook.Add("MRP.Inventory.Synced", "MRP.Inventory.TrunkRefresh", function()
	if IsValid(frame) then rebuild() end
end)

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local prompt = { anim = 0, ready = false, locked = false, nextCheck = 0 }

 
local function refresh()
	if prompt.nextCheck > CurTime() then return end

	prompt.nextCheck = CurTime() + 0.1

	local ply = LocalPlayer()

	 
	if IsValid(frame) or not IsValid(ply) or not ply:Alive() then
		prompt.ready = false
		prompt.locked = false

		return
	end

	local _, ok, _, locked = MRP_Inventory.TrunkAim(ply)

	prompt.ready = ok == true
	prompt.locked = locked == true
end

 
 
 
local function useKey()
	return MRP.World and MRP.World.UseKey and MRP.World.UseKey() or "E"
end

 
local function keyWidth(size, text)
	surface.SetFont(MRP.Font.HudStrong)
	return math.max(size, surface.GetTextSize(text) + MRP.SH(MRP.Space.XS) * 2)
end

local function drawKey(x, y, size, text, col)
	local w = keyWidth(size, text)

	MRP.Draw.RoundedBox(x, y, w, size, MRP.SH(MRP.Radius.SM), MRP.Color.OverlayTrack)
	MRP.Draw.Outline(x, y, w, size, MRP.SH(MRP.Radius.SM), MRP.SH(1),
		MRP.Color.OverlayBorder)

	draw.SimpleText(text, MRP.Font.HudStrong, x + w / 2, y + size / 2, col,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end







local function paintTrunkSticker(x, y, w, h, a, locked, label, key)
	local St = MRP.Sticker
	local d = MRP.SH(26)
	local icx, icy = x + d / 2, y + h / 2
	local age = St.Since("mrp_inventory.trunk")
	local pushed = St.Push(icx, icy, 1 + 0.4 * St.Bounce(age, 0.35))

	St.Icon(locked and "lock" or "license", icx, icy, d, locked and MRP.Color.OverlayBg or MRP.Color.Primary, a)

	St.Pop(pushed)

	local tx = x + d + MRP.SH(MRP.Space.XS)

	St.Text(label, MRP.Font.HudStrong, tx, icy,
		MRP.Fade(locked and MRP.Color.OverlaySoft or MRP.Color.OverlayText, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if not locked then
		local tw = MRP.TextWidth(label, MRP.Font.HudStrong)
		St.Key(key, tx + tw + MRP.SH(MRP.Space.XS), icy, false, nil, a)
	end
end

hook.Add("HUDPaint", "MRP.Inventory.TrunkHint", function()
	refresh()

	 
	 
	 
	 
	 
	local shown = prompt.ready or prompt.locked

	prompt.anim = MRP.Approach(prompt.anim, shown and 1 or 0, MRP.Speed.Fast)

	if prompt.anim < 0.01 then return end

	 
	 
	 
	if shown then prompt.showLocked = prompt.locked and not prompt.ready end

	 
	local readyNow = shown and not prompt.showLocked

	if readyNow ~= prompt.wasReady then
		prompt.wasReady = readyNow
		if readyNow and MRP.Sticker then MRP.Sticker.Mark("mrp_inventory.trunk") end
	end

	local locked = prompt.showLocked == true
	local a = prompt.anim
	local label = locked and "Coffre verrouillé" or "Ouvrir le coffre"
	 
	local pad = MRP.SH(MRP.Space.XS)
	local keySize = MRP.SH(18)
	local iconSize = MRP.SH(15)

	local key = useKey()
	local keyW = keyWidth(keySize, key)

	surface.SetFont(MRP.Font.HudStrong)

	local tw = surface.GetTextSize(label)

	 
	local keyPart = locked and 0 or (MRP.SH(MRP.Space.XS) + keyW)
	local w = pad + iconSize + MRP.SH(MRP.Space.XS) + tw + keyPart + pad
	local h = keySize + pad * 2
	local x = ScrW() / 2 - w / 2

	 
	 
	 
	 
	local y = MRP.World.UnderReticle("mrp_inventory.trunk", h, 60) + (1 - a) * MRP.SH(9)
	local radius = MRP.SH(MRP.Radius.MD)

	 
	if MRP.Sticker and MRP.Draw.Screen then
		MRP.Draw.Screen(paintTrunkSticker, x, y, w, h, a, locked, label, key)
		return
	end

	MRP.Draw.RoundedBox(x, y, w, h, radius,
		MRP.Alpha(MRP.Color.OverlayGlass, MRP.Color.OverlayGlass.a * a))

	 
	 
	if locked then
		MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(1),
			MRP.Alpha(MRP.Color.OverlayBorder, MRP.Color.OverlayBorder.a * a))
	else
		MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(MRP.Stroke.Thin),
			MRP.Alpha(MRP.Color.Primary, 255 * a))
	end

	local textCol = MRP.Alpha(locked and MRP.Color.OverlayMuted or MRP.Color.OverlayText, 255 * a)

	MRP.Icon(locked and "lock" or "license", x + pad, y + (h - iconSize) / 2, iconSize, textCol)

	draw.SimpleText(label, MRP.Font.HudStrong,
		x + pad + iconSize + MRP.SH(MRP.Space.XS), y + h / 2, textCol,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if not locked then drawKey(x + w - pad - keyW, y + pad, keySize, key, textCol) end
end)

 
 
 
 
 
 
 

 
function MRP_Inventory.PromptTrunkSlots()
	MRP.Prompt("Coffre du véhicule visé",
		"Nombre d'emplacements, retenu pour ce modèle de véhicule. 0 pour un véhicule sans coffre.",
		function(value)
			net.Start("mrp_inventory.TrunkSet")
				net.WriteBool(false)
				net.WriteUInt(math.Clamp(math.floor(value), 0, MRP_Inventory.Config.MaxTrunkSlots), 8)
				MRP.Net.WriteString("", MRP_Inventory.Config.MaxModel)
			net.SendToServer()
		end, {
			numeric = true,
			min = 0,
			max = MRP_Inventory.Config.MaxTrunkSlots,
			default = MRP_Inventory.TrunkDefaultSlots(),
			suffix = "emplacements",
		})
end

local rulesFrame

 
function MRP_Inventory.OpenTrunkRules()
	if IsValid(rulesFrame) then
		rulesFrame:Close()
		rulesFrame = nil

		return
	end

	rulesFrame = vgui.Create("MRPFrame")
	rulesFrame:SetTitle("Véhicules réglés à part")
	rulesFrame:SetIcon("menu")
	rulesFrame:SetResponsiveSize(0.38, 0.5, 520, 380, 760, 700)
	rulesFrame:Open()

	rulesFrame.OnClose = function() rulesFrame = nil end

	local list = vgui.Create("MRPScrollPanel", rulesFrame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	local function fill()
		if not IsValid(rulesFrame) then return end

		local rules = MRP_Inventory.TrunkRules()
		local keys = {}

		for key in pairs(rules) do keys[#keys + 1] = key end

		table.sort(keys)

		rulesFrame:SetSubtitle(("%d véhicule(s) réglé(s) ; les autres prennent %d emplacements")
			:format(#keys, MRP_Inventory.TrunkDefaultSlots()))

		list:Clear()

		if #keys == 0 then
			local empty = list:Add("MRPEmptyState")
			empty:Dock(TOP)
			empty:SetIcon("menu")
			empty:SetTitle("Aucun véhicule réglé")
			empty:SetDescription("Visez un véhicule et utilisez « Régler le coffre du véhicule visé ».")

			return
		end

		for _, key in ipairs(keys) do
			local rule = rules[key]
			local slots = istable(rule) and rule.slots or rule
			local label = istable(rule) and rule.label or ""

			 
			 
			 
			 
			 
			 
			if label == "" then
				for _, def in pairs(list.Get("Vehicles") or {}) do
					if def.Model and string.lower(def.Model) == key and def.Name then
						label = def.Name

						break
					end
				end
			end

			if label == "" then label = string.GetFileFromFilename(key) or key end

			 
			if string.sub(label, 1, 1) == "#" then
				label = language.GetPhrase(string.sub(label, 2))
			end

			local row = list:Add("MRPListItem")
			row:Dock(TOP)

			row:SetLabel(label)
			row:SetIcon("license")
			row:SetMeta(slots == 0 and "Pas de coffre"
				or ("%d emplacements"):format(slots))
			row:SetMetaColor(slots == 0 and MRP.Color.TextMuted or MRP.Color.Success)
			row:MRPTooltip(key .. "\nCliquez pour oublier ce réglage.")

			row.DoClick = function()
				net.Start("mrp_inventory.TrunkSet")
					net.WriteBool(true)
					net.WriteUInt(0, 8)
					MRP.Net.WriteString(key, MRP_Inventory.Config.MaxModel)
				net.SendToServer()
			end
		end
	end

	 
	 
	MRP.Sync.OnChange(MRP_Inventory.TrunkSyncKey, "mrp_inventory.trunkrules", fill)

	rulesFrame.OnRemove = function()
		MRP.Sync.StopListening(MRP_Inventory.TrunkSyncKey, "mrp_inventory.trunkrules")
	end

	fill()
end

concommand.Add("mrp_inventory_trunks", function() MRP_Inventory.OpenTrunkRules() end,
	nil, "Ouvre la liste des véhicules dont le coffre est réglé à part")

 
 
 
 
 
 
 
 
 
 
 
 
 

local GEAR_KEY = "mrp_inventory.trunkgear"
local loadoutFrame

 
local function readable(name, class)
	if not isstring(name) or name == "" then return class or "" end

	if string.sub(name, 1, 1) == "#" then
		return language.GetPhrase(string.sub(name, 2))
	end

	return name
end

local function edit(msg)
	net.Start("mrp_inventory.LoadoutEdit")
		MRP.Net.WriteTable(msg)
	net.SendToServer()
end

local function gearList()
	local gear = MRP.Sync.Get(GEAR_KEY)
	return istable(gear) and gear or {}
end

 
local function ruleItem(key, class)
	local rule = MRP_Inventory.Loadouts()[key]

	for _, item in ipairs(rule and rule.items or {}) do
		if item.class == class then return item end
	end
end

 
local function openCopy(data, from)
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Copier la dotation de " .. from.label)
	frame:SetIcon("shield")
	frame:SetResponsiveSize(0.3, 0.6, 460, 420, 640, 820)
	frame:Open()

	local hint = vgui.Create("MRPLabel", frame.Body)
	hint:Dock(TOP)
	hint:SetColor(MRP.Color.TextMuted)
	hint:SetWrap(true)
	hint:SetAutoHeight(true)
	hint:SetText("La dotation cochée remplace celle des véhicules choisis.")

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:DockMargin(0, MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.SM))

	local boxes, group = {}, nil

	for _, v in ipairs(data.vehicles) do
		if v.key ~= from.key then
			if v.group ~= group then
				group = v.group
				local t = list:Add("MRPSectionTitle")
				t:Dock(TOP)
				t:DockMargin(0, MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.XS))
				t:SetText(group)
			end

			local box = list:Add("MRPCheckBox")
			box:Dock(TOP)
			box:SetLabel(v.label)
			boxes[#boxes + 1] = { box = box, v = v }
		end
	end

	local go = vgui.Create("MRPButton", frame.Body)
	go:Dock(BOTTOM)
	go:SetLabel("Copier")
	go:SetIcon("check")
	go.DoClick = function()
		local to = {}

		for _, b in ipairs(boxes) do
			if b.box:GetChecked() then to[#to + 1] = { key = b.v.key, label = b.v.label } end
		end

		if #to == 0 then return MRP.Notify("Cochez au moins un véhicule.", "warning") end

		edit({ op = "copy", from = from.key, to = to })
		frame:Close()
	end
end

 
 
function MRP_Inventory.OpenLoadouts(data)
	if IsValid(loadoutFrame) then loadoutFrame:Close() end

	local selected = data.focus or (data.vehicles[1] and data.vehicles[1].key)

	loadoutFrame = vgui.Create("MRPFrame")
	loadoutFrame:SetTitle("Dotations des véhicules")
	loadoutFrame:SetSubtitle("Ce que chaque véhicule de service a dans son coffre, par métier et par grade")
	loadoutFrame:SetIcon("shield")
	loadoutFrame:SetResponsiveSize(0.66, 0.78, 900, 560, 1400, 980)
	loadoutFrame:Open()
	loadoutFrame.OnClose = function() loadoutFrame = nil end

	 
	local left = vgui.Create("Panel", loadoutFrame.Body)
	left:Dock(LEFT)
	left:SetWide(MRP.S(330))
	left:DockMargin(0, 0, MRP.S(MRP.Space.LG), 0)

	local aimed = vgui.Create("MRPButton", left)
	aimed:Dock(BOTTOM)
	aimed:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	aimed:SetLabel("Ajouter le véhicule visé")
	aimed:SetIcon("target")
	aimed:SetVariant("secondary")
	aimed:MRPTooltip("Pour un véhicule qui n'est dans aucune concession de service : visez-le avant d'ouvrir cette fenêtre.")
	aimed.DoClick = function() edit({ op = "aimed" }) end

	local vlist = vgui.Create("MRPScrollPanel", left)
	vlist:Dock(FILL)
	vlist:SetItemSpacing(MRP.Space.XS)

	 
	local right = vgui.Create("Panel", loadoutFrame.Body)
	right:Dock(FILL)

	local head = vgui.Create("MRPRow", right)
	head:Dock(TOP)
	head:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))
	head:SetGap(MRP.Space.XS)

	local copy = head:Add("MRPButton")
	copy:SetLabel("Copier vers…")
	copy:SetIcon("layers")
	copy:SizeToLabel()

	local add = head:Add("MRPButton")
	add:SetLabel("Nouvel objet")
	add:SetIcon("plus")
	add:SetVariant("secondary")
	add:SizeToLabel()
	add:MRPTooltip("Ajoute un objet au matériel que l'on peut cocher (classe de l'arme ou de l'entité).")
	add.DoClick = function()
		MRP.Prompt("Nouvel objet de coffre", "Classe de l'arme ou de l'entité, par exemple weapon_medkit.",
			function(value) edit({ op = "gearadd", class = value }) end, { placeholder = "weapon_medkit" })
	end

	head:SizeToChildren()

	local glist = vgui.Create("MRPScrollPanel", right)
	glist:Dock(FILL)
	glist:SetItemSpacing(MRP.Space.SM)

	local function vehicleOf(key)
		for _, v in ipairs(data.vehicles) do if v.key == key then return v end end
	end

	local fillLeft, fillRight

	 
	local function jobsFor(v)
		if v and #v.jobs > 0 then return v.jobs end
		return table.GetKeys(data.jobs)
	end

	 
	local function push(v, gear, on, jobs, grades)
		edit({ op = "set", key = v.key, label = v.label, class = gear.class, on = on, jobs = jobs, grades = grades })
	end

	fillRight = function()
		glist:Clear()

		local v = vehicleOf(selected)

		if not v then
			copy:SetEnabled(false)
			return
		end

		copy:SetEnabled(true)
		copy.DoClick = function() openCopy(data, v) end

		local gear = gearList()

		if #gear == 0 then
			local empty = glist:Add("MRPEmptyState")
			empty:Dock(TOP)
			empty:SetIcon("shield")
			empty:SetTitle("Aucun matériel")
			empty:SetDescription("« Nouvel objet » ajoute une arme ou une entité que l'on pourra cocher.")
			return
		end

		local jobs = jobsFor(v)
		table.sort(jobs)

		for _, g in ipairs(gear) do
			local item = ruleItem(v.key, g.class)

			local card = glist:Add("MRPPanel")
			card:Dock(TOP)
			card:SetPadding(MRP.Space.MD)
			card:SetVariant(item and "elevated" or "surface")

			local top = vgui.Create("Panel", card)
			top:Dock(TOP)
			top:SetTall(MRP.S(34))

			local box = vgui.Create("MRPCheckBox", top)
			box:Dock(FILL)
			box:SetLabel(readable(g.name, g.class))
			box:SetChecked(item ~= nil, true)
			box.OnChange = function(_, checked)
				if checked then
					push(v, g, true, jobs, {})
				else
					push(v, g, false)
				end
			end

			local unused = true
			for _, rule in pairs(MRP_Inventory.Loadouts()) do
				for _, it in ipairs(rule.items or {}) do if it.class == g.class then unused = false end end
			end

			if unused then
				local drop = vgui.Create("MRPIconButton", top)
				drop:Dock(RIGHT)
				drop:SetButtonSize(34)
				drop:SetIcon("trash")
				drop:MRPTooltip("Retirer cet objet du matériel")
				drop.DoClick = function() edit({ op = "gearremove", class = g.class }) end
			end

			 
			 
			local shape = vgui.Create("MRPIconButton", top)
			shape:Dock(RIGHT)
			shape:DockMargin(0, 0, MRP.S(MRP.Space.XS), 0)
			shape:SetButtonSize(34)
			shape:SetIcon("box")
			shape:MRPTooltip("Modèle affiché dans le coffre : " .. tostring(g.model or ""))
			shape.DoClick = function()
				MRP.Prompt("Modèle dans le coffre", "Chemin du modèle (clic droit > Copier dans le menu Q). Vide : celui de l'objet.",
					function(value) edit({ op = "gearmodel", class = g.class, model = value or "" }) end,
					{ default = g.model, placeholder = "models/props_junk/trafficcone001a.mdl", allowEmpty = true })
			end

			if item then
				local itemJobs = istable(item.jobs) and #item.jobs > 0 and item.jobs or jobs
				local grades = istable(item.grades) and item.grades or {}

				for _, cmd in ipairs(jobs) do
					local info = data.jobs[cmd] or { name = cmd, ranks = {} }
					local on = table.HasValue(itemJobs, cmd)

					local row = vgui.Create("Panel", card)
					row:Dock(TOP)
					row:SetTall(MRP.S(40))
					row:DockMargin(MRP.S(30), MRP.S(4), 0, 0)

					local jbox = vgui.Create("MRPCheckBox", row)
					jbox:Dock(LEFT)
					jbox:SetWide(MRP.S(250))
					jbox:SetLabel(info.name)
					jbox:SetChecked(on, true)

					local combo
					if #info.ranks > 1 then
						combo = vgui.Create("MRPComboBox", row)
						combo:Dock(LEFT)
						combo:SetWide(MRP.S(260))
						combo:SetTall(MRP.S(40))
						combo:AddChoice("Tous les grades", 0, not grades[cmd])
						for _, r in ipairs(info.ranks) do
							combo:AddChoice("À partir de " .. r.name, r.uid, grades[cmd] == r.uid)
						end
						combo:SetEnabled(on)
					end

					local function send()
						local newJobs, newGrades = {}, {}

						for _, c in ipairs(jobs) do
							local keep = (c == cmd) and jbox:GetChecked() or (c ~= cmd and table.HasValue(itemJobs, c))
							if keep then newJobs[#newJobs + 1] = c end
							if keep and grades[c] and c ~= cmd then newGrades[c] = grades[c] end
						end

						if combo and jbox:GetChecked() then
							local _, uid = combo:GetSelected()
							if tonumber(uid) and tonumber(uid) > 0 then newGrades[cmd] = tonumber(uid) end
						end

						if #newJobs == 0 then
							MRP.Notify("Au moins un métier : sinon décochez l'objet.", "warning")
							return fillRight()
						end

						push(v, g, true, newJobs, newGrades)
					end

					jbox.OnChange = function() send() end
					if combo then combo.OnSelect = function() send() end end
				end
			end

			card:SetTall(MRP.S(MRP.Space.MD) * 2 + MRP.S(34) + (item and #jobs * MRP.S(44) or 0))
		end
	end

	fillLeft = function()
		vlist:Clear()

		local group

		for _, v in ipairs(data.vehicles) do
			if v.group ~= group then
				group = v.group
				local t = vlist:Add("MRPSectionTitle")
				t:Dock(TOP)
				t:DockMargin(0, MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.XS))
				t:SetText(group)
			end

			local rule = MRP_Inventory.Loadouts()[v.key]
			local n = rule and #rule.items or 0

			local row = vlist:Add("MRPListItem")
			row:Dock(TOP)
			row:SetLabel(v.label)
			row:SetIcon("box")
			row:SetMeta(n > 0 and (n .. " obj.") or "vide")
			row:SetMetaColor(n > 0 and MRP.Color.Success or MRP.Color.TextMuted)
			row:SetSelected(v.key == selected)
			row:MRPTooltip(v.key)
			row.DoClick = function()
				selected = v.key
				fillLeft()
				fillRight()
			end
		end
	end

	local function refresh()
		if not IsValid(loadoutFrame) then return end
		fillLeft()
		fillRight()
	end

	MRP.Sync.OnChange(MRP_Inventory.LoadoutSyncKey, "mrp_inventory.loadouts", refresh)
	MRP.Sync.OnChange(GEAR_KEY, "mrp_inventory.gear", refresh)

	loadoutFrame.OnRemove = function()
		MRP.Sync.StopListening(MRP_Inventory.LoadoutSyncKey, "mrp_inventory.loadouts")
		MRP.Sync.StopListening(GEAR_KEY, "mrp_inventory.gear")
	end

	refresh()
end

net.Receive("mrp_inventory.LoadoutOpen", function()
	local data = MRP.Net.ReadTable(256 * 1024)
	if not istable(data) or not istable(data.vehicles) or not istable(data.jobs) then return end

	MRP_Inventory.OpenLoadouts(data)
end)

 
 
 
 
 
 
 
 

local heldEnts = {}

hook.Add("EntityNetworkedVarChanged", "MRP.Inventory.TrunkHeld", function(ent, name, _, new)
	if name ~= "MRPTrunkHeld" then return end
	 
	 
	heldEnts[ent] = true
end)

timer.Create("MRP.Inventory.TrunkHeldChildren", 0.25, 0, function()
	for ent in pairs(heldEnts) do
		if not IsValid(ent) or not ent:GetNW2Bool("MRPTrunkHeld", false) then
			if IsValid(ent) then
				for _, child in ipairs(ent:GetChildren()) do
					if IsValid(child) and child.mrpHeldHidden then child:SetNoDraw(false) child.mrpHeldHidden = nil end
				end
			end
			heldEnts[ent] = nil
		else
			for _, child in ipairs(ent:GetChildren()) do
				if IsValid(child) and not child:GetNoDraw() then child:SetNoDraw(true) child.mrpHeldHidden = true end
			end
		end
	end
end)

