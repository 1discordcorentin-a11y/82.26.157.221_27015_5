-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/sh_actions.lua


















local F = MRP_Fentanyl

local function t(key) return function() return F.Num(key) end end
local function now() return 0 end

local function producer(ply)
	return F.CanProduce(ply)
end

local function police(_, ply)
	if not F.IsPolice(ply) then return false, "Réservé à la police." end
	return true
end

 
local DISMANTLE = {
	id = "dismantle", label = "Démanteler", icon = "trash", tone = "danger",
	time = t("dismantle_time"), gesture = "melee", police = true,
	ready = police,
}

F.Actions = {}

F.Actions.reactor = {
	{
		id = "start", label = "Lancer la chauffe", icon = "clock", tone = "warning",
		time = now, gesture = "use",
		ready = function(ent, ply)
			if ent:GetState() ~= F.R_IDLE then return false, "Déjà lancé." end
			if ent:GetSolv() < 1 then return false, "Versez au moins une charge (précurseurs puis solvant)." end
			if ent:GetPrec() ~= ent:GetSolv() then return false, "Terminez la charge : il manque le solvant." end
			return producer(ply)
		end,
	},
	{
		id = "drain", label = "Vidanger", icon = "arrowdown", tone = "success",
		 
		 
		labelFor = function(ent) return ent:GetState() == F.R_DRAINING and "Reprendre la vidange" or "Vidanger" end,
		time = now, gesture = "use",
		ready = function(ent, ply)
			local s = ent:GetState()
			if s ~= F.R_READY and s ~= F.R_OVERDONE and s ~= F.R_DRAINING then return false, "Pas encore prêt." end
			return producer(ply)
		end,
	},
	{
		id = "purge", label = "Purger le lot perdu", icon = "trash", tone = "danger",
		time = t("purge_time"), gesture = "drop",
		ready = function(ent, ply)
			if ent:GetState() ~= F.R_RUINED then return false, "Rien à purger." end
			return true
		end,
	},
	DISMANTLE,
}

F.Actions.hood = {
	{
		id = "toggle", label = "Allumer", icon = "refresh",
		labelFor = function(ent) return ent:GetOn() and "Éteindre" or "Allumer" end,
		time = now, gesture = "use",
		ready = function() return true end,
	},
	DISMANTLE,
}

F.Actions.dryer = {
	{
		 
		id = "collect", label = "Sortir un plateau sec", icon = "arrowdown", tone = "success",
		time = now, gesture = "use",
		ready = function(ent, ply)
			local _, _, done = ent:SlotCounts()
			if done < 1 then return false, "Aucun plateau sec." end
			return producer(ply)
		end,
	},
	DISMANTLE,
}

F.Actions.press = {
	 
	{
		id = "start", label = "Lancer le pressage", icon = "tool", tone = "warning",
		time = now, gesture = "use",
		ready = function(ent, ply)
			if ent:GetState() ~= F.S_EMPTY then return false, "Presse occupée." end
			if not (ent:GetLoadA() and ent:GetLoadB()) then return false, "Poudre et liant d'abord." end
			return producer(ply)
		end,
	},
	 
	 
	{
		id = "dose", label = "Changer le dosage", icon = "gauge",
		time = now, gesture = "use",
		ready = function(ent, ply)
			if ent:GetState() ~= F.S_EMPTY then return false, "Presse occupée." end
			if not (ent:GetLoadA() and ent:GetLoadB()) then return false, "Chargez d'abord la presse : poudre et liant." end
			return producer(ply)
		end,
	},
	DISMANTLE,
}

 
F.Actions.scale = {
	{
		id = "release", label = "Reprendre le bocal", icon = "arrowup",
		time = now, gesture = "use",
		ready = function(ent)
			if not IsValid(ent:GetHeld()) then return false, "Aucun bocal sur la balance." end
			return true
		end,
	},
	DISMANTLE,
}

 
F.Actions.crate   = { DISMANTLE }
F.Actions.jar     = { DISMANTLE }
F.Actions.drytray = { DISMANTLE }
F.Actions.solvent = { DISMANTLE }
F.Actions.binder  = { DISMANTLE }
F.Actions.paste   = { DISMANTLE }
 
 
F.Actions.powder  = { DISMANTLE }
F.Actions.bags    = { DISMANTLE }

F.Actions.ppe = {
	{
		id = "wear", label = "Enfiler la protection", icon = "shield", tone = "success",
		time = function() return 3 end, gesture = "use",
		ready = function() return true end,
	},
	DISMANTLE,
}

F.Actions.pills = {
	 
	{
		id = "store", label = "Ranger dans le sac", icon = "bag", tone = "success",
		time = now, gesture = "place",
		ready = function()
			if not MRP_Inventory then return false, "Pas de sac sur ce serveur." end
			return true
		end,
	},
	{
		id = "take", label = "Prendre un cachet", icon = "medkit", tone = "warning",
		time = function() return 2 end, gesture = "use",
		ready = function(ent)
			if ent:GetUnits() < 1 then return false, "Sachet vide." end
			return true
		end,
	},
	{
		id = "split", label = "En retirer 10", icon = "minus",
		time = function() return 2 end, gesture = "give",
		ready = function(ent)
			if ent:GetUnits() <= 10 then return false, "Pas assez de cachets." end
			return true
		end,
	},
	DISMANTLE,
}

 
 
for kind, list in pairs(F.Actions) do
	if F.Stations[kind] then
		for _, a in ipairs(list) do
			if a.mrpBusyGuard then continue end
			a.mrpBusyGuard = true

			local inner = a.ready
			local police = a.police
			a.ready = function(ent, ply)
				if ent.IsBusy and ent:IsBusy() then
					 
					 
					if not (police and F.IsManual and F.IsManual(ent)) then return false, "Patientez." end
				end
				return inner(ent, ply)
			end
		end
	end
end

 
function F.FindAction(kind, id)
	for _, a in ipairs(F.Actions[kind] or {}) do
		if a.id == id then return a end
	end
end

 
function F.ActionLabel(def, ent)
	if def.labelFor and IsValid(ent) then return def.labelFor(ent) end
	return def.label
end

