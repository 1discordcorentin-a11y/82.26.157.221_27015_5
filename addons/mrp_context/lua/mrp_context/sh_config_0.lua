-- oink.industries
-- lua source: addons/mrp_context/lua/mrp_context/sh_config.lua


























MRP_Context = MRP_Context or {}

 
 
MRP_Context.SyncKey = "mrp_context.items"







MRP_Context.Config = MRP_Context.Config or {}

MRP_Context.Config.MaxItems  = 12    
MRP_Context.Config.MaxLabel  = 18    
MRP_Context.Config.MaxValue  = 128
MRP_Context.Config.MaxGroups = 8





MRP_Context.Kinds = {
	{
		id = "cmd", label = "Commande",
		help = "Une commande console, avec ses arguments : mrp_f4, mrp_tuto_open police.",
	},
	{
		id = "chat", label = "Message de chat",
		help = "Ce que le joueur taperait dans le chat : /advert, /job, /911.",
	},
	{
		id = "url", label = "Lien",
		help = "Ouvre une page dans le navigateur. Adresse en http:// ou https://.",
	},
}

 
function MRP_Context.IsKind(id)
	for _, kind in ipairs(MRP_Context.Kinds) do
		if kind.id == id then return true end
	end

	return false
end













MRP_Context.Defaults = {
	{ label = "Inventaire", icon = "bag",      kind = "cmd", value = "mrp_inventory" },
	{ label = "Papiers",    icon = "license",  kind = "cmd", value = "mrp_id" },
	{ label = "Quêtes",     icon = "star",     kind = "cmd", value = "mrp_quests" },
	{ label = "Niveau",     icon = "gauge",    kind = "cmd", value = "mrp_niveau" },
	{ label = "Organisation", icon = "users",  kind = "cmd", value = "mrp_gang" },
	{ label = "Où aller",   icon = "pin",      kind = "cmd", value = "mrp_ou_aller" },
	{ label = "Touches",    icon = "keyboard", kind = "cmd", value = "mrp_touches" },
	{
		label = "Réglages", icon = "settings", kind = "cmd", value = "mrp_config",
		groups = { "superadmin" },
	},
}













MRP_Context.BlockedInApartment = MRP_Context.BlockedInApartment or {}
MRP_Context.BlockedInApartment["mrp_inventory"] = true

 
 
 
 
 
 
 

 
 
 
 
 
 
 
function MRP_Context.CleanValue(kind, value)
	local CFG = MRP_Context.Config

	if not isstring(value) then return nil end

	value = MRP.CleanLine(value, CFG.MaxValue)

	if value == "" then return nil end

	if kind == "cmd" then
		if string.find(value, "[;\"'\n]") then return nil end

		local first = string.match(value, "^([^%s]+)")

		if not first or not string.match(first, "^[%w_%-%.]+$") then return nil end

		return value
	end

	if kind == "chat" then
		return value
	end

	if kind == "url" then
		 
		 
		return MRP.ValidURL(value, 250) and value or nil
	end

	return nil
end

 
 
function MRP_Context.CleanItem(raw)
	local CFG = MRP_Context.Config

	if not istable(raw) then return nil end
	if not MRP_Context.IsKind(raw.kind) then return nil end

	local label = MRP.CleanLine(raw.label, CFG.MaxLabel)

	if label == "" then return nil end

	local value = MRP_Context.CleanValue(raw.kind, raw.value)

	if not value then return nil end

	 
	 
	 
	local icon = isstring(raw.icon) and string.match(raw.icon, "^[%w_]+$") or nil

	local groups, seen = {}, {}

	for _, name in ipairs(istable(raw.groups) and raw.groups or {}) do
		if #groups >= CFG.MaxGroups then break end

		if isstring(name) and name ~= "" then
			local id = string.lower(string.sub(name, 1, 32))

			if not seen[id] then
				seen[id] = true
				groups[#groups + 1] = id
			end
		end
	end

	return {
		label  = label,
		icon   = icon and string.sub(icon, 1, 32) or "star",
		kind   = raw.kind,
		value  = value,
		groups = groups,
	}
end

 
 
 
 
function MRP_Context.CleanList(raw)
	local out = {}

	if not istable(raw) then return out end

	for _, item in ipairs(raw) do
		if #out >= MRP_Context.Config.MaxItems then break end

		local clean = MRP_Context.CleanItem(item)

		if clean then out[#out + 1] = clean end
	end

	return out
end

 
 
 

 
 
 
 
 
 
 
 
function MRP_Context.CanSee(item, ply)
	if not istable(item) then return false end

	local groups = item.groups

	if not istable(groups) or #groups == 0 then return true end
	if not IsValid(ply) then return false end

	local mine = string.lower(ply:GetUserGroup() or "user")

	for _, name in ipairs(groups) do
		if name == mine then return true end

		if MRP.Mod and MRP.Mod.InGroup(ply, name) then return true end
	end

	return false
end

