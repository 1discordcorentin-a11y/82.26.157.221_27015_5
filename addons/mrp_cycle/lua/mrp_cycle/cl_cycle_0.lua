-- oink.industries
-- lua source: addons/mrp_cycle/lua/mrp_cycle/cl_cycle.lua











local C = MRP_Cycle

C.CvRelight = CreateClientConVar("mrp_cycle_relight_props", "1", true, false,
	"1 = recalcule l'eclairage des objets du decor a chaque palier jour / nuit (petit a-coup).")

local lastRelight = -math.huge

local function relight()
	lastRelight = RealTime()
	render.RedownloadAllLightmaps(true)
end

local function requestRelight()
	if not C.CvRelight:GetBool() then return end

	 
	if timer.Exists("MRP_Cycle.Relight") then return end

	 
	local wait = math.max(0.5, lastRelight + C.RelightEvery() - RealTime())

	timer.Create("MRP_Cycle.Relight", wait, 1, relight)
end

net.Receive(C.NetRelight, requestRelight)






hook.Add("InitPostEntity", "MRP_Cycle.Relight", function()
	timer.Simple(5, function()
		if C.Running() and (C.GetFactors()) < 0.99 then requestRelight() end
	end)
end)











local MOD = {
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
	["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
}

hook.Add("RenderScreenspaceEffects", "MRP_Cycle.Nuit", function()
	 
	if not C.NightDark or not C.Running() then return end

	local k = C.NightDark() * (1 - (C.GetFactors()))

	if k <= 0.005 then return end

	MOD["$pp_colour_brightness"] = -0.06 * k
	MOD["$pp_colour_contrast"] = 1 - 0.25 * k
	MOD["$pp_colour_colour"] = 1 - 0.45 * k

	DrawColorModify(MOD)
end)

net.Receive(C.NetStatus, function()
	local text = MRP.Net.ReadString(2000)

	MRP.Confirm("État du cycle", text, nil, { confirmLabel = "Fermer", cancelLabel = "Retour" })
end)

