-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/sh_actions.lua












local B = MRP_Bucheron

local function now() return 0 end

local function owner(ent, ply)
	if B.OwnerOf(ent) ~= ply then return false, "Ce n'est pas votre machine." end
	return true
end

B.Actions = {}

B.Actions.mill = {
	{
		id = "toggle", label = "Démarrer / arrêter", icon = "refresh",
		time = now, gesture = "use",
		ready = function(ent, ply)
			if not B.Enabled() then return false, "La scierie est fermée." end
			return owner(ent, ply)
		end,
	},
	{
		id = "planks", label = "Débiter en planches", icon = "layers",
		time = now, gesture = "use",
		ready = function(ent, ply)
			if ent:GetMode() == B.P_PLANKS then return false, "Déjà en planches." end
			if ent:GetBusy() then return false, "Attendez la fin de la grume en cours." end
			if ent:GetBuffer() > 0 then return false, "Videz d'abord la sortie sur une palette." end
			return owner(ent, ply)
		end,
	},
	{
		id = "firewood", label = "Fendre en bûches", icon = "box",
		time = now, gesture = "use",
		ready = function(ent, ply)
			if ent:GetMode() == B.P_FIREWOOD then return false, "Déjà en bûches." end
			if ent:GetBusy() then return false, "Attendez la fin de la grume en cours." end
			if ent:GetBuffer() > 0 then return false, "Videz d'abord la sortie sur une palette." end
			return owner(ent, ply)
		end,
	},
	{
		id = "giveback", label = "Reprendre les grumes de la trémie", icon = "arrowdown",
		time = now, gesture = "use",
		ready = function(ent, ply)
			if ent:GetQueue() <= 0 then return false, "La trémie est vide." end
			return owner(ent, ply)
		end,
	},
}

B.Actions.pallet = {
	{
		id = "load", label = "Charger et sangler sur le véhicule", icon = "arrowup", tone = "success",
		time = function() return B.Num("strap_time") end, gesture = "give",
		ready = function(ent)
			if IsValid(ent:GetStrapped()) then return false, "Déjà sanglée." end
			return true
		end,
	},
	{
		id = "unload", label = "Décharger", icon = "arrowdown",
		time = function(ent, ply)
			return B.OwnerOf(ent) == ply and B.Num("unload_time") or B.Num("steal_time")
		end,
		gesture = "drop",
		ready = function(ent)
			if not IsValid(ent:GetStrapped()) then return false, "Elle n'est pas sur un véhicule." end
			return true
		end,
	},
}

 
B.Actions.trunk = {
	{
		id = "load", label = "Charger sur la remorque", icon = "arrowup", tone = "success",
		time = function() return B.Num("strap_time") end, gesture = "give",
		ready = function(ent)
			if IsValid(ent:GetStrapped()) then return false, "Déjà sanglé." end
			return true
		end,
	},
	{
		id = "unload", label = "Décharger", icon = "arrowdown",
		time = function(ent, ply)
			return B.OwnerOf(ent) == ply and B.Num("unload_time") or B.Num("steal_time")
		end,
		gesture = "drop",
		ready = function(ent)
			if not IsValid(ent:GetStrapped()) then return false, "Il n'est pas sur une remorque." end
			return true
		end,
	},
}

B.Actions.jerrican = {
	{
		id = "refuel", label = "Faire le plein de la tronçonneuse", icon = "gauge", tone = "success",
		time = function() return 2 end, gesture = "give",
		ready = function(ent, ply)
			if ent:GetFuel() <= 0 then return false, "Le jerrican est vide." end
			if not ply:HasWeapon(B.ChainsawClass) then return false, "Vous n'avez pas de tronçonneuse." end
			return true
		end,
	},
}

 
B.NW_TRUCK = "mrpBucheronTruck"
 
B.NW_PICKUP = "mrpBucheronPickup"

B.Actions.depot = {
	{
		id = "spawn", label = "Sortir le camion et la remorque", icon = "key", tone = "success",
		time = now, gesture = "use",
		ready = function(_, ply)
			if not B.Enabled() then return false, "Le dépôt est fermé." end
			if not B.IsLumberjack(ply) then return false, "Réservé aux bûcherons." end
			if IsValid(GetGlobal2Entity(B.NW_TRUCK)) then return false, "Le camion de la société est déjà sorti." end
			return true
		end,
	},
	{
		id = "pickup", label = "Sortir mon pick-up", icon = "key",
		time = now, gesture = "use",
		ready = function(_, ply)
			if not B.Enabled() then return false, "Le dépôt est fermé." end
			if not B.IsLumberjack(ply) then return false, "Réservé aux bûcherons." end
			if IsValid(ply:GetNW2Entity(B.NW_PICKUP)) then return false, "Votre pick-up est déjà sorti." end
			return true
		end,
	},
	{
		id = "pickup_store", label = "Ranger mon pick-up", icon = "home",
		time = now, gesture = "use",
		ready = function(_, ply)
			if not IsValid(ply:GetNW2Entity(B.NW_PICKUP)) then return false, "Votre pick-up est au dépôt." end
			return true
		end,
	},
	{
		id = "store", label = "Ranger le camion", icon = "home",
		time = now, gesture = "use",
		ready = function(_, ply)
			if not B.IsLumberjack(ply) then return false, "Réservé aux bûcherons." end
			if not IsValid(GetGlobal2Entity(B.NW_TRUCK)) then return false, "Le camion est au dépôt." end
			return true
		end,
	},
}

B.Actions.buyer = {
	{
		id = "sell", label = "Vendre les palettes alentour", icon = "money", tone = "success",
		time = now, gesture = "give",
		ready = function()
			if not B.Enabled() then return false, "Il n'achète rien aujourd'hui." end
			return true
		end,
	},
}

function B.FindAction(kind, id)
	for _, def in ipairs(B.Actions[kind] or {}) do
		if def.id == id then return def end
	end
end

