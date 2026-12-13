-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/cl_holsters_editor.lua














local H = MRP_Weapons.Holsters

local NET_SAVE = "mrp_weapons.HolsterSave"

local SLIDERS = {
	{ label = "Le long du canon",  pos = true },
	{ label = "Sur le côté",       pos = true },
	{ label = "Vers le dessus",    pos = true },
	{ label = "Tangage",           pos = false },
	{ label = "Lacet",             pos = false },
	{ label = "Roulis",            pos = false },
}

local SLOT_ORDER = { "dos1", "dos2", "cuisse", "hanche", "ceinture" }

 
 
 

local view = { yaw = 180, dist = 62 }

hook.Add("CalcView", "MRP.Weapons.HolsterEditor", function(ply, origin, angles, fov)
	if not H.Preview or ply ~= LocalPlayer() then return end

	local slot = H.Slots[H.Preview.slot]
	local low = slot and slot.anchor == "butt"
	local target = ply:GetPos() + Vector(0, 0, low and 36 or 48)
	local yaw = ply:GetAngles().y + view.yaw
	local dir = Angle(10, yaw, 0):Forward()
	local eye = target - dir * (low and view.dist * 0.75 or view.dist)

	return { origin = eye, angles = (target - eye):Angle(), fov = fov, drawviewer = true }
end)

hook.Add("ShouldDrawLocalPlayer", "MRP.Weapons.HolsterEditor", function()
	if H.Preview then return true end
end)

 
 
 

local function weaponName(class)
	local info = MRP.Weapon and MRP.Weapon.Info and MRP.Weapon.Info(class)
	return info and info.name or class
end

 
local function catalog()
	local seen, out = {}, {}

	for class in pairs(H.Defaults or {}) do
		if weapons.GetStored(class) then
			seen[class] = true
			out[#out + 1] = class
		end
	end

	for _, wep in ipairs(LocalPlayer():GetWeapons()) do
		local class = IsValid(wep) and wep:GetClass()
		if class and not seen[class] and H.Info(class) then
			seen[class] = true
			out[#out + 1] = class
		end
	end

	table.sort(out, function(a, b)
		local ca, cb = H.CatOrder[H.Info(a).cat] or 9, H.CatOrder[H.Info(b).cat] or 9
		if ca ~= cb then return ca < cb end
		return weaponName(a) < weaponName(b)
	end)

	return out
end

local function stopPreview()
	H.Preview = nil
	if H.Refresh then H.Refresh() end
end

function H.OpenEditor()
	if IsValid(H.EditorFrame) then H.EditorFrame:Remove() end

	if MRP.HasAccess and not MRP.HasAccess(LocalPlayer(), H.Privilege) then
		return MRP.Notify("Réservé au staff : réglage des armes rangées.", "error")
	end

	local list = catalog()
	if #list == 0 then
		return MRP.Notify("Aucune arme TFA n'est installée sur ce serveur.", "warning")
	end

	 
	local active = LocalPlayer():GetActiveWeapon()
	local state = { class = list[1] }
	if IsValid(active) and H.Info(active:GetClass()) then state.class = active:GetClass() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Armes rangées")
	f:SetSubtitle("Position sur le personnage, pour tout le serveur")
	f:SetModal(false)
	f:SetSize(MRP.S(460), math.min(ScrH() - MRP.S(80), MRP.S(900)))
	f:Open()
	f:SetPos(ScrW() - f:GetWide() - MRP.S(40), (ScrH() - f:GetTall()) / 2)
	H.EditorFrame = f

	local scroll = vgui.Create("MRPScrollPanel", f.Body)
	scroll:Dock(FILL)

	local col = scroll:Add("MRPColumn")
	col:Dock(TOP)

	local function label(text, role)
		local l = col:Add("MRPLabel")
		l:SetRole(role or "SmallStrong")
		l:SetWrap(true)
		l:SetAutoHeight(true)
		l:SetText(text)
		return l
	end

	 
	label("Arme")
	local weaponBox = col:Add("MRPComboBox")
	for _, class in ipairs(list) do
		local info = H.Info(class)
		weaponBox:AddChoice(("%s - %s"):format(weaponName(class), H.CatLabel[info.cat] or info.cat), class, class == state.class)
	end

	 
	label("Emplacement")
	local slotBox = col:Add("MRPComboBox")
	for _, key in ipairs(SLOT_ORDER) do
		if H.Slots[key] then slotBox:AddChoice(H.Slots[key].name, key) end
	end

	local hide = col:Add("MRPToggle")
	if hide.SetLabel then hide:SetLabel("Pas d'étui pour cette arme") end

	local sliders = {}
	label("Décalage")
	for i, def in ipairs(SLIDERS) do
		if i == 4 then label("Rotation") end

		local s = col:Add("MRPSlider")
		s:SetLabel(def.label)
		if def.pos then
			s:SetMin(-H.MaxOffset) s:SetMax(H.MaxOffset) s:SetDecimals(1) s:SetSuffix(" u")
		else
			s:SetMin(-180) s:SetMax(180) s:SetDecimals(0) s:SetSuffix("°")
		end
		sliders[i] = s
	end

	label("Vue")
	local orbit = col:Add("MRPSlider")
	orbit:SetLabel("Tourner autour du personnage")
	orbit:SetMin(0) orbit:SetMax(359) orbit:SetDecimals(0) orbit:SetSuffix("°")
	orbit:SetValue(view.yaw, true)
	orbit.OnValueChanged = function(_, v) view.yaw = v end

	local note = label("", "Small")
	note:SetColor(MRP.Color.TextMuted)

	local row = col:Add("MRPRow")
	row:SetGap(MRP.Space.SM)

	local saveBtn = row:Add("MRPButton")
	saveBtn:SetLabel("Enregistrer")
	saveBtn:SetIcon("check")
	saveBtn:SizeToLabel()

	local resetBtn = row:Add("MRPButton")
	resetBtn:SetLabel("Valeurs de base")
	resetBtn:SetVariant("secondary")
	resetBtn:SizeToLabel()

	 
	local function apply()
		local d = {}
		for i = 1, 6 do d[i] = sliders[i]:GetValue() end

		H.Preview = { class = state.class, slot = state.slot, d = d }
		if H.Refresh then H.Refresh() end
	end

	 
	local function load()
		local info = H.Info(state.class)
		local o = H.Overrides()[state.class] or {}

		state.slot = (isstring(o.slot) and H.Slots[o.slot]) and o.slot or H.PlacesOf(state.class, info)[1] or "dos1"
		slotBox:ChooseByData(state.slot, true)

		local d = istable(o.d) and o.d or {}
		for i = 1, 6 do sliders[i]:SetValue(tonumber(d[i]) or 0, true) end

		hide:SetChecked(not H.Shown(state.class, info), true)

		note:SetText(info.generated
			and "Arme arrivée après le calcul des positions : point de départ approximatif, à régler ici."
			or (H.Overrides()[state.class] and "Retouchée par le staff." or "Position calculée (valeurs de base)."))

		apply()
	end

	weaponBox.OnSelect = function(_, _, class)
		state.class = class
		load()
	end

	slotBox.OnSelect = function(_, _, key)
		state.slot = key
		apply()
	end

	for _, s in ipairs(sliders) do
		s.OnValueChanged = function() apply() end
	end

	saveBtn.DoClick = function()
		local d = {}
		for i = 1, 6 do d[i] = sliders[i]:GetValue() end

		local info = H.Info(state.class)
		local slot = state.slot ~= H.Places[info.cat][1] and state.slot or nil

		net.Start(NET_SAVE)
			MRP.Net.WriteString(state.class, H.MaxClassLength)
			net.WriteBool(false)
			MRP.Net.WriteTable({ slot = slot, d = d, off = hide:GetChecked() == true })
		net.SendToServer()
	end

	resetBtn.DoClick = function()
		net.Start(NET_SAVE)
			MRP.Net.WriteString(state.class, H.MaxClassLength)
			net.WriteBool(true)
		net.SendToServer()

		 
		timer.Simple(0.5, function() if IsValid(f) then load() end end)
	end

	 
	MRP.Sync.OnChange(H.SyncKey, "MRP.Weapons.HolsterEditor", function()
		if IsValid(f) then load() end
	end)

	 
	 
	local baseRemove = f.OnRemove
	f.OnRemove = function(self)
		MRP.Sync.StopListening(H.SyncKey, "MRP.Weapons.HolsterEditor")
		if H.EditorFrame == self then stopPreview() end
		if baseRemove then baseRemove(self) end
	end

	load()
end

concommand.Add("mrp_holsters_editor", function() H.OpenEditor() end)

