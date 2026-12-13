-- oink.industries
-- lua source: addons/mrp_driveby/lua/mrp_driveby/cl_input.lua











MRP_DriveBy = MRP_DriveBy or {}

local C = MRP_DriveBy.Config

local KEY_ID = "driveby"

if MRP.Keys then
	MRP.Keys.Register({
		id = KEY_ID,
		group = "Véhicules",
		label = "Tirer ou fumer en véhicule",
		help = "Passager de voiture : sortir par la fenêtre. À moto : sortir une arme de poing. Avec une cigarette ou une vape : la prendre en main, assis, à toutes les places. Sans rien de tout ça : le téléphone. Dehors ou en fumant, le téléphone se choisit aussi parmi les armes.",
		convar = "mrp_driveby_key",
		default = 0,
		order = 10,
		 
		context = "vehicule",
	})
end

function MRP_DriveBy.GetKey()
	if MRP.Keys and MRP.Keys.Entries[KEY_ID] then return MRP.Keys.Get(KEY_ID) end

	local cv = GetConVar("mrp_driveby_key")

	return cv and cv:GetInt() or 0
end

local function hasSmoke(ply)
	for _, wep in ipairs(ply:GetWeapons()) do
		if MRP_DriveBy.IsSmokeItem(wep) then return true end
	end

	return false
end

local function busy()
	if gui.IsGameUIVisible() then return true end
	if vgui.GetKeyboardFocus() then return true end
	if vgui.CursorVisible() then return true end

	local ply = LocalPlayer()

	return not IsValid(ply) or (ply.IsTyping and ply:IsTyping())
end

local function hasPhone(ply)
	return MRP_Phone ~= nil and IsValid(ply:GetWeapon(MRP_Phone.Class))
end

 
 
local function usable(ply)
	return MRP_DriveBy.Mode(ply) ~= nil or MRP_DriveBy.IsSmoking(ply)
		or (MRP_DriveBy.SmokeMode(ply) ~= nil and (hasSmoke(ply) or hasPhone(ply)))
end

local wasDown, nextSend = false, 0

hook.Add("Think", "MRP_DriveBy.Key", function()
	local code = MRP_DriveBy.GetKey()
	if code <= 0 then wasDown = false return end

	local ply = LocalPlayer()
	if not IsValid(ply) or not usable(ply) then wasDown = false return end

	local down = not busy() and input.IsButtonDown(code)
	local pressed = down and not wasDown
	wasDown = down

	if not pressed or RealTime() < nextSend then return end
	nextSend = RealTime() + C.MinInterval

	net.Start(C.NetToggle)
	net.SendToServer()
end)

 
hook.Add("PlayerBindPress", "MRP_DriveBy.Bind", function(ply, _, pressed, code)
	if not pressed or not code or code <= 0 then return end
	if code ~= MRP_DriveBy.GetKey() then return end
	if not usable(ply) then return end

	return true
end)

 






CreateClientConVar("mrp_driveby_used", "0", true, false, "1 une fois le tir en vehicule essaye")

local hinted = false

hook.Add("Glide_OnLocalEnterVehicle", "MRP_DriveBy.Hint", function()
	timer.Simple(0.3, function()
		if hinted or GetConVar("mrp_driveby_used"):GetBool() then return end

		local ply = LocalPlayer()
		if not IsValid(ply) or not MRP_DriveBy.Enabled() then return end

		local mode = MRP_DriveBy.Mode(ply)
		local has = false

		if mode then
			for _, wep in ipairs(ply:GetWeapons()) do
				if MRP_DriveBy.WeaponAllowed(wep, mode) then has = true break end
			end
		end

		local smoke = not has and MRP_DriveBy.SmokeMode(ply) ~= nil and hasSmoke(ply)
		if not has and not smoke then return end

		hinted = true

		local code = MRP_DriveBy.GetKey()
		local what = smoke and "prendre votre cigarette ou votre vape en main"
			or (mode == "bike" and "sortir votre arme de poing" or "sortir par la fenêtre et tirer")
		local text

		if code > 0 then
			text = ("%s : %s. La même touche %s."):format(MRP.Keys and MRP.Keys.Name(code) or "?", what,
				smoke and "la range" or "vous fait rentrer")
		else
			text = ("Pour %s, choisissez une touche : {touche:gm_showspare2}, puis « Touches », section Véhicules."):format(what)
		end

		MRP.Notify({ title = smoke and "Fumer à bord" or "Tir en véhicule", text = text, kind = "info", life = 9 })
	end)
end)

hook.Add("Think", "MRP_DriveBy.Used", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not (MRP_DriveBy.IsOut(ply) or MRP_DriveBy.IsSmoking(ply)) then return end

	RunConsoleCommand("mrp_driveby_used", "1")
	hook.Remove("Think", "MRP_DriveBy.Used")
end)

