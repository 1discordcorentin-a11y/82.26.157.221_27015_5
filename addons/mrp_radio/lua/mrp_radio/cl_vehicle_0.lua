-- oink.industries
-- lua source: addons/mrp_radio/lua/mrp_radio/cl_vehicle.lua













local Cfg = MRP_Radio.Cfg

 
local vehicles = {}

local function track(e)
	if IsValid(e) and e.IsGlideVehicle then vehicles[e] = true end
end

hook.Add("OnEntityCreated", "MRP_Radio.Vehicles", function(e)
	 
	timer.Simple(0, function() track(e) end)
end)
hook.Add("EntityRemoved", "MRP_Radio.Vehicles", function(e) vehicles[e] = nil end)
for _, e in ents.Iterator() do track(e) end

local function myVehicle()
	local ply = LocalPlayer()
	local veh = ply.GlideGetVehicle and ply:GlideGetVehicle()
	return IsValid(veh) and veh or nil
end

local function isDriver(veh)
	local ply = LocalPlayer()
	return IsValid(veh) and ply.GlideGetSeatIndex and ply:GlideGetSeatIndex() == 1
end

MRP_Radio.AddSource("vehicles", function(out)
	if not Cfg.VehicleEnabled() then return end
	local mine = myVehicle()
	local gain, range = Cfg.VehicleOutside(), Cfg.VehicleRange()
	for veh in pairs(vehicles) do
		if IsValid(veh) and not veh:IsDormant() then
			local id = veh:GetNW2String("MRPRadio", "")
			if id ~= "" then
				local inside = veh == mine
				out[#out + 1] = {
					key = "veh" .. veh:EntIndex(), station = id, inside = inside,
					pos = veh:GetPos(), getPos = function() return IsValid(veh) and veh:WorldSpaceCenter() or nil end,
					gain = inside and 1 or gain, range = range,
				}
			end
		end
	end
end)

 
function MRP_Radio.OpenVehicle()
	if not Cfg.VehicleEnabled() then return end
	local veh = myVehicle()
	if not veh then return MRP.Notify("Montez dans un véhicule pour allumer sa radio.", "info") end

	MRP_Radio.OpenPicker({
		title = "Radio du véhicule", icon = "music",
		subtitle = isDriver(veh) and "Vous êtes au volant" or "Vous êtes passager",
		canControl = isDriver(veh),
		readOnly = "Seul le conducteur change la radio. Votre volume, lui, est à vous.",
		current = function() return IsValid(veh) and veh:GetNW2String("MRPRadio", "") or "" end,
		onPick = function(id)
			net.Start("mrp_radio.Vehicle")
			MRP.Net.WriteString(id, 16)
			net.SendToServer()
		end,
		 
		valid = function() return myVehicle() == veh end,
	})
end

if MRP.Keys and MRP.Keys.Register then
	MRP.Keys.Register({
		id = "radio_vehicle", group = "Véhicules", label = "Radio du véhicule",
		help = "En véhicule : choisir la station (conducteur) ou régler son volume",
		convar = "mrp_radio_key", order = 40,
		 
		context = "vehicule",
	})
end

 
 
local function busy()
	if gui.IsGameUIVisible() or vgui.GetKeyboardFocus() or vgui.CursorVisible() then return true end
	local ply = LocalPlayer()
	return not IsValid(ply) or (ply.IsTyping and ply:IsTyping())
end

local wasDown = false
hook.Add("Think", "MRP_Radio.VehicleKey", function()
	local code = MRP.Keys and MRP.Keys.Get("radio_vehicle") or 0
	local down = code > 0 and input.IsButtonDown(code)
	if down and not wasDown and not busy() and myVehicle() then MRP_Radio.OpenVehicle() end
	wasDown = down
end)

 
 
local function provide()
	if not MRP_Context or not MRP_Context.Provide then return end
	MRP_Context.Provide("mrp_radio.vehicle", {
		label = "Radio", icon = "music", order = 20,
		canSee = function() return Cfg.VehicleEnabled() and myVehicle() ~= nil end,
		run = function() MRP_Radio.OpenVehicle() end,
	})
end
timer.Simple(0, provide)
hook.Add("InitPostEntity", "MRP_Radio.Context", provide)

