-- oink.industries
-- lua source: addons/mrp_vendor/lua/mrp_vendor/cl_admin.lua

















MRP = MRP or {}
MRP.Vendor = MRP.Vendor or {}

local Vendor = MRP.Vendor








Vendor.NPCList = Vendor.NPCList or {}

net.Receive("mrp_vendor.NPCList", function()
	local list = MRP.Net.ReadTable(8192)

	Vendor.NPCList = istable(list) and list or {}

	if isfunction(Vendor.RefreshHoursEditor) then Vendor.RefreshHoursEditor() end
end)

local function requestList()
	net.Start("mrp_vendor.NPCList")
	net.SendToServer()
end

 
 
 
 
 
local function defaultText()
	if Vendor.HoursEnabled and not Vendor.HoursEnabled() then
		return "les horaires sont coupés pour tout le serveur"
	end

	local label = Vendor.DefaultHoursLabel and Vendor.DefaultHoursLabel()

	return label and ("horaires par défaut : " .. label) or "ouvert en permanence"
end

 

function Vendor.OpenHoursEditor()
	if IsValid(Vendor.HoursEditor) then Vendor.HoursEditor:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Horaires des vendeurs")
	frame:SetSubtitle("Les boutiques posées sur cette map, et quand elles ouvrent")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.42, 0.72, 560, 460, 820, 900)
	frame:Open()

	Vendor.HoursEditor = frame

	local intro = vgui.Create("MRPLabel", frame.Body)
	intro:Dock(TOP)
	intro:SetRole("Small")
	intro:SetColor(MRP.Color.TextMuted)
	intro:SetWrap(true)

	 
	 
	intro:SetAutoHeight(true)
	intro:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.SM)

	local empty = vgui.Create("MRPEmptyState", frame.Body)
	empty:Dock(FILL)
	empty:SetTitle("Aucun vendeur sur cette map")
	empty:SetDescription("Posez-en un avec mrp_vendor_place, en visant le sol.")
	empty:SetIcon("home")
	empty:SetVisible(false)

	 
	 
	 
	 
	 
	 
	local function push(id, enabled, text, hide)
		net.Start("mrp_vendor.NPCHours")
			net.WriteUInt(id, 32)
			net.WriteBool(enabled)
			MRP.Net.WriteString(text or "", 32)
			net.WriteBool(hide == true)
		net.SendToServer()
	end

	local function buildRow(npc)
		local block = list:Add("MRPColumn")
		block:SetGap(MRP.Space.XXS)

		local own = npc.night or (npc.from ~= nil and npc.to ~= nil)

		local toggle = block:Add("MRPToggle")
		toggle:SetLabel(("%s (%s)"):format(npc.title, npc.kind))
		toggle:SetIcon(npc.icon)

		local range = block:Add("MRPTextEntry")
		range:SetPlaceholder("08:00-22:00, ou nuit")
		range:SetIcon("clock")
		range:SetValue(npc.night and "nuit"
			or own and MRP.Time and MRP.Time.RangeLabel(npc.from, npc.to) or "")
		range:SetVisible(own)

		 
		local hide = block:Add("MRPToggle")
		hide:SetLabel("Absent hors horaires")
		hide:SetDescription("Le vendeur disparaît quand il est fermé (le staff le voit encore).")
		hide:SetChecked(npc.hide == true, true)
		hide:SetVisible(own)

		local function describe(checked)
			toggle:SetDescription(checked
				and "Ces horaires-là l'emportent sur le réglage du serveur."
				or ("Suit le réglage du serveur (" .. defaultText() .. ")."))
		end

		toggle:SetChecked(own, true)
		describe(own)

		toggle.OnChange = function(_, checked)
			range:SetVisible(checked)
			hide:SetVisible(checked)
			describe(checked)
			block:InvalidateLayout()

			if not checked then return push(npc.id, false, "") end

			 
			 
			local value = string.Trim(range:GetValue() or "")

			if value ~= "" then push(npc.id, true, value, hide:GetChecked()) end

			range:RequestFocus()
		end

		







		local function commit()
			if not toggle:GetChecked() then return end

			local value = string.Trim(range:GetValue() or "")

			if value == "" then return end

			if not Vendor.IsNightText(value) and MRP.Time
				and isfunction(MRP.Time.ParseRange)
				and MRP.Time.ParseRange(value) == nil
			then
				return MRP.Notify("Horaires illisibles. Par exemple 08:00-22:00, " ..
					"22h-6h, 24/24 ou nuit.", "danger", 8)
			end

			push(npc.id, true, value, hide:GetChecked())
		end

		range.OnEnter = commit
		range.OnLoseFocus = commit
		hide.OnChange = function() commit() end
	end

	






	function Vendor.RefreshHoursEditor()
		if not IsValid(frame) or not IsValid(list) then return end

		list:GetCanvas():Clear()

		local rows = Vendor.NPCList or {}
		local any = #rows > 0

		list:SetVisible(any)
		empty:SetVisible(not any)

		intro:SetText(("%d vendeur(s) sur %s. Sans horaires à lui, un vendeur " ..
			"suit le réglage du serveur (%s).")
			:format(#rows, game.GetMap(), defaultText()))

		for _, npc in ipairs(rows) do buildRow(npc) end
	end

	frame.OnClose = function()
		 
		 
		Vendor.RefreshHoursEditor = nil
		Vendor.HoursEditor = nil
	end

	Vendor.RefreshHoursEditor()
	requestList()
end

concommand.Add("mrp_vendor_hours_editor", function()
	Vendor.OpenHoursEditor()
end, nil, "Ouvre la liste des horaires (le serveur refusera sans le privilege)")

