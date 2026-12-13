-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_armory/cl_pieces.lua



















local A = MRP_Armory

A.MyPrefs = A.MyPrefs or {}

 
function A.PrefOf(_, itemId)
	return A.MyPrefs[itemId]
end

net.Receive(A.Net.Prefs, function()
	local prefs = MRP.Net.ReadTable()

	A.MyPrefs = istable(prefs) and prefs or {}

	hook.Run("MRP_Armory.PrefsChanged")
end)

local function send(armory, item, att, mount)
	net.Start(A.Net.Mount)
		net.WriteEntity(armory)
		MRP.Net.WriteString(item.id, 32)
		MRP.Net.WriteString(att, 80)
		net.WriteBool(mount == true)
	net.SendToServer()
end

 
 
local function itemsFor(ply, armory)
	local out = {}

	for _, item in ipairs(A.Catalog()) do
		if A.InProfile(item, A.ProfileOf(armory)) and #A.StepsFor(ply, item) > 0 and A.Allowed(ply, item) then
			out[#out + 1] = item
		end
	end

	return out
end

 
 
 

local ROW_H = 52

local function buildRow(parent, armory, item, st, state, onHover)
	local info = MRP.Weapon.AttInfo(st.a)
	local icon = info and info.icon and MRP.Draw.Mat(info.icon) or nil
	local name = (info and info.name) or st.n or st.a

	local row = parent:Add("MRPPanel")
	row:Dock(TOP)
	row:SetTall(MRP.S(ROW_H))
	row:DockMargin(0, 0, 0, MRP.S(6))
	row:SetCursor(state.unlocked and "hand" or "no")

	if not state.unlocked then
		row:MRPTooltip("Débloquée au grade " .. A.RankName(LocalPlayer(), st.r))
	end

	row.Paint = function(self, w, h)
		local mounted = state.mounted[st.a] == true
		local hover = MRP.Motion(self, "hover", (self:IsHovered() and state.unlocked) and 1 or 0)
		local r = MRP.Radius.MD

		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Elevated, MRP.Color.Text, 0.04 + hover * 0.05))

		 
		if mounted then
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
		end

		local alpha = state.unlocked and 255 or 90
		local x = MRP.S(12)

		if icon and not icon:IsError() then
			surface.SetDrawColor(MRP.Alpha(MRP.Color.Text, mounted and 255 or math.min(alpha, 200)))
			surface.SetMaterial(icon)
			surface.DrawTexturedRect(x, (h - MRP.S(26)) / 2, MRP.S(26), MRP.S(26))
		end

		x = x + MRP.S(38)

		local tag, tagCol

		if mounted then
			tag, tagCol = "monté", MRP.Color.Success
		elseif state.unlocked then
			tag, tagCol = "débloqué", MRP.Color.TextSoft
		else
			tag, tagCol = "dès " .. A.RankName(LocalPlayer(), st.r), MRP.Color.TextMuted
		end

		surface.SetFont(MRP.Font.Small)
		local tw = surface.GetTextSize(tag)

		draw.SimpleText(MRP.Truncate(name, MRP.Font.Small, w - x - tw - MRP.S(28)), MRP.Font.Small,
			x, h / 2, MRP.Alpha(MRP.Color.Text, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(tag, MRP.Font.Small, w - MRP.S(12), h / 2, tagCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	row.OnCursorEntered = function() onHover(st.a) end
	row.OnCursorExited = function() onHover(nil, st.a) end

	row.OnMousePressed = function()
		if not state.unlocked then return MRP.Play("Warning") end

		MRP.Play("Select")
		send(armory, item, st.a, not state.mounted[st.a])
	end

	return row
end

 
 
 

 
 
 
function A.BuildPieces(parent, armory)
	local ply = LocalPlayer()
	local selected

	local side = vgui.Create("Panel", parent)
	side:Dock(LEFT)
	side:SetWide(MRP.S(280))
	side:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)

	local list = vgui.Create("MRPScrollPanel", side)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.S(MRP.Space.XXS))

	local main = vgui.Create("Panel", parent)
	main:Dock(FILL)

	local head = vgui.Create("Panel", main)
	head:Dock(TOP)
	head:SetTall(MRP.S(230))
	head:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	 
	local caption = vgui.Create("MRPLabel", head)
	caption:Dock(BOTTOM)
	caption:SetRole("Small")
	caption:SetColor(MRP.Color.TextMuted)
	caption:SetText("")

	local view = vgui.Create("MRPArmoryWeaponView", head)
	view:Dock(FILL)

	 
	local preview = { hover = nil, kit = {}, item = nil, unlocked = {} }

	 
	 
	view.ShouldSpin = function() return preview.hover == nil end

	local function attName(a)
		local info = MRP.Weapon.AttInfo(a)

		return (info and info.name) or a
	end

	 
	local function showPreview()
		local item, hover = preview.item, preview.hover

		if not item then return end

		if not hover or not preview.unlocked[hover] then
			view:SetAttachments(preview.kit)
			view:Highlight(nil)
			caption:SetText(hover and "Pièce pas encore débloquée à votre grade." or "")
			caption:SetColor(MRP.Color.TextMuted)
			return
		end

		local mounted = false

		for _, a in ipairs(preview.kit) do
			if a == hover then mounted = true break end
		end

		if mounted then
			 
			view:SetAttachments(preview.kit)
			view:Highlight({ hover }, MRP.Color.Danger)
			caption:SetText(attName(hover) .. " sera retirée.")
			caption:SetColor(MRP.Color.Danger)
			return
		end

		 
		local key = A.SlotOf(item.class, hover)
		local shown, replaced = {}, nil

		for _, a in ipairs(preview.kit) do
			if A.SlotOf(item.class, a) == key then replaced = a else shown[#shown + 1] = a end
		end

		shown[#shown + 1] = hover

		view:SetAttachments(shown)
		view:Highlight({ hover }, MRP.Color.Success)
		caption:SetText(replaced and ("%s sera montée, à la place de %s."):format(attName(hover), attName(replaced))
			or (attName(hover) .. " sera montée."))
		caption:SetColor(MRP.Color.Success)
	end

	local function onHover(att, leaving)
		if att == nil and leaving ~= preview.hover then return end

		preview.hover = att
		showPreview()
	end

	local actions = vgui.Create("MRPRow", head)
	actions:Dock(RIGHT)
	actions:SetWide(MRP.S(220))
	actions:SetAlign("right")

	local reset = actions:Add("MRPButton")
	reset:SetVariant("ghost")
	reset:SetLabel("Montage du grade")
	reset:SetIcon("refresh")
	reset:SizeToLabel()
	reset:MRPTooltip("Revenir aux pièces que votre grade monte d'office")

	local column = vgui.Create("MRPScrollPanel", main)
	column:Dock(FILL)

	local function fill()
		column:GetCanvas():Clear()

		local item = selected and A.Item(selected)

		if not item then
			preview.item, preview.hover = nil, nil
			caption:SetText("")
			view:SetWeapon("")
			reset:SetEnabled(false)

			local e = column:Add("MRPEmptyState")
			e:Dock(TOP)
			e:SetTall(MRP.S(240))
			e:SetIcon("weapon")
			e:SetTitle("Aucune arme à régler")
			e:SetDescription("Vos armes n'ont pas encore d'accessoires pour votre métier et votre grade.")
			return
		end

		view:SetWeapon(item.class)
		reset:SetEnabled(A.MyPrefs[item.id] ~= nil)
		reset.DoClick = function() send(armory, item, "", false) end

		local kit = A.ChosenKit(ply, item, A.MyPrefs[item.id])
		local state = { mounted = {} }
		for _, a in ipairs(kit) do state.mounted[a] = true end

		local reached = {}
		for _, st in ipairs(A.UnlockedFor(ply, item)) do reached[st.a] = true end

		 
		 
		local fresh = {}

		if preview.item and preview.item.id == item.id then
			local before = {}
			for _, a in ipairs(preview.kit) do before[a] = true end
			for _, a in ipairs(kit) do if not before[a] then fresh[#fresh + 1] = a end end
		end

		preview.item, preview.kit, preview.unlocked, preview.hover = item, kit, reached, nil
		showPreview()

		if #fresh > 0 then view:Highlight(fresh, MRP.Color.Success, 1.5) end

		 
		local bySlot = {}
		for _, st in ipairs(A.StepsFor(ply, item)) do
			local key = A.SlotOf(item.class, st.a)
			bySlot[key] = bySlot[key] or {}
			table.insert(bySlot[key], st)
		end

		local shown = 0

		local function group(label, steps)
			local title = column:Add("MRPLabel")
			title:Dock(TOP)
			title:DockMargin(0, shown > 0 and MRP.S(14) or 0, 0, MRP.S(8))
			title:SetRole("Label")
			title:SetUppercase(true)
			title:SetColor(MRP.Color.TextMuted)
			title:SetText(label)

			for _, st in ipairs(steps) do
				buildRow(column, armory, item, st, { unlocked = reached[st.a] == true, mounted = state.mounted }, onHover)
				shown = shown + 1
			end
		end

		for _, slot in ipairs(MRP.Weapon.Slots(item.class)) do
			if bySlot[slot.key] then
				group(MRP.Weapon.SlotLabel(item.class, slot), bySlot[slot.key])
				bySlot[slot.key] = nil
			end
		end

		 
		local rest = {}
		for _, steps in pairs(bySlot) do
			for _, st in ipairs(steps) do rest[#rest + 1] = st end
		end
		if #rest > 0 then group("Autres", rest) end

		local foot = column:Add("MRPLabel")
		foot:Dock(TOP)
		foot:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		foot:SetRole("Small")
		foot:SetColor(MRP.Color.TextMuted)
		foot:SetWrap(true)
		foot:SetAutoHeight(true)
		foot:SetText(A.LoansOf(ply)[item.id] and "Arme en main : le changement est immédiat, et retenu pour vos prochaines sorties."
			or "Retenu pour vos prochaines sorties. Une pièce débloquée par une promotion arrive montée.")
	end

	local function rebuild()
		if not IsValid(parent) then return end

		list:GetCanvas():Clear()

		local items = itemsFor(ply, armory)

		if selected and not A.Item(selected) then selected = nil end
		if not selected and items[1] then selected = items[1].id end

		local loans = A.LoansOf(ply)

		for _, item in ipairs(items) do
			local open, total = #A.UnlockedFor(ply, item), #A.StepsFor(ply, item)

			local row = list:Add("MRPListItem")
			row:SetTall(MRP.S(52))
			row:SetLabel(item.name)
			row:SetMeta(("%d / %d pièces%s"):format(open, total, loans[item.id] and ", en main" or ""))
			row:SetIcon("weapon")
			row:SetSelected(item.id == selected)
			row.DoClick = function()
				selected = item.id
				rebuild()
			end
		end

		fill()
	end

	rebuild()

	hook.Add("MRP_Armory.PrefsChanged", parent, function() rebuild() end)

	return rebuild
end

