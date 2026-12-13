-- oink.industries
-- lua source: addons/mrp_livreur/lua/mrp_livreur/cl_menu.lua













local L = MRP_Livreur

local function envoyer(geste)
	net.Start(L.NetDepot)
		MRP.Net.WriteString(geste, 8)
	net.SendToServer()
end

local function inTour() return L.State and L.State.active == true end
local function vanEmpty() return inTour() and (L.State.stock or 0) == 0 and not L.Hand end

local PAS_EN_TOURNEE = "Vous n'êtes pas en tournée."
local EN_TOURNEE = "Vous êtes déjà en tournée."

local ACTIONS = {
	{ label = "Prendre le fourgon", icon = "key", tone = "success",
	  enabled = function() return not inTour() end, why = function() return EN_TOURNEE end,
	  onUse = function() envoyer("start") end },
	{ label = "Rejoindre une tournée", icon = "users",
	  enabled = function() return not inTour() end, why = function() return EN_TOURNEE end,
	  onUse = function() envoyer("join") end },
	{ label = "Recharger le fourgon", icon = "refresh", tone = "success",
	  enabled = function() return vanEmpty() end,
	  why = function() return inTour() and "Livrez d'abord tous les colis." or PAS_EN_TOURNEE end,
	  onUse = function() envoyer("reload") end },
	{ label = "Rendre le fourgon", icon = "check",
	  enabled = function() return inTour() end, why = function() return PAS_EN_TOURNEE end,
	  onUse = function() envoyer("return") end },
	{ label = "Quitter la tournée", icon = "logout",
	  enabled = function() return inTour() end, why = function() return PAS_EN_TOURNEE end,
	  onUse = function() envoyer("leave") end },
}

net.Receive(L.NetDepot, function()
	local npc = net.ReadEntity()
	if not IsValid(npc) or not MRP.Interact then return end

	local title = npc.GetVendorTitle and npc:GetVendorTitle() or ""
	MRP.Interact.Open({
		ent = npc, icon = "box",
		title = title ~= "" and title or L.DepotName,
		subtitle = "Dépôt de colis",
		actions = ACTIONS,
	})
end)

function L.OpenCarnet()
	if MRP.Metiers and isfunction(MRP.Metiers.OuvrirCarnet) then
		MRP.Metiers.OuvrirCarnet(L.Metier)
	else
		MRP.Notify("Le carnet des colis mystères n'est pas disponible.", "warning", 4)
	end
end

