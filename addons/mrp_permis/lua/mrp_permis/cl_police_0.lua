-- oink.industries
-- lua source: addons/mrp_permis/lua/mrp_permis/cl_police.lua









MRP_Permis = MRP_Permis or {}

local ACTION = { Check = 1, Suspend = 2 }

 
local DURATIONS = { 15, 30, 60, 120, 240, 480, 1440 }

local function send(action, minutes)
	net.Start("mrp_permis.Police")
		net.WriteUInt(action, 2)
		if action == ACTION.Suspend then net.WriteUInt(minutes or 0, 11) end
	net.SendToServer()
end

local function chooseSuspension()
	local max = MRP_Permis.SuspendMax()
	local items = {}

	for _, minutes in ipairs(DURATIONS) do
		if minutes < max then
			items[#items + 1] = { label = MRP_Permis.Duration(minutes * 60), icon = "clock",
				onClick = function() send(ACTION.Suspend, minutes) end }
		end
	end

	items[#items + 1] = { label = MRP_Permis.Duration(max * 60) .. " (maximum)", icon = "clock",
		onClick = function() send(ACTION.Suspend, max) end }

	MRP.Menu(items, ScrW() / 2 + MRP.S(24), ScrH() / 2)
end

hook.Add("MRP_Police.MenuSuspect", "MRP_Permis.Police", function(items, target, cuffed, vehicle)
	items[#items + 1] = { label = "Contrôler le permis", icon = "license",
		onClick = function() send(ACTION.Check) end }

	items[#items + 1] = { label = "Suspendre le permis", icon = "lock",
		onClick = function() timer.Simple(0, chooseSuspension) end }
end)

