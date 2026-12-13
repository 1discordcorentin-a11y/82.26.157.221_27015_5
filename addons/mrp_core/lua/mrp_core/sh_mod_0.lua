-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_mod.lua






















MRP.Mod = MRP.Mod or {}

local M = MRP.Mod

M.Name = "ULX"

 
M.Category = "ModernlyRP"

 
function M.Ready()
	if not istable(ULib) or not istable(ULib.ucl) or not isfunction(ULib.ucl.query) then return false end
	if SERVER and not isfunction(ULib.ucl.registerAccess) then return false end

	return true
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
function M.Register(name, minAccess, help)
	if not SERVER or not M.Ready() then return false end

	local access = string.lower(name)
	local known = istable(ULib.ucl.accessStrings) and ULib.ucl.accessStrings[access] ~= nil

	 
	help = string.gsub(help or "", "[\"\r\n]", { ['"'] = "'", ["\r"] = " ", ["\n"] = " " })

	ULib.ucl.registerAccess(access, not known and minAccess or nil, help, M.Category)

	return not known
end

 
 
 
 
 
 
 
 
 
 
 
function M.Query(ply, name)
	if not M.Ready() then return nil end

	 
	local ok, allowed = pcall(ULib.ucl.query, ply, string.lower(name), true)

	if not ok then return nil end

	return allowed == true
end

 
function M.Groups()
	local out = {}

	if istable(ULib) and istable(ULib.ucl) and istable(ULib.ucl.groups) then
		for name in pairs(ULib.ucl.groups) do out[#out + 1] = name end
	end

	table.sort(out)

	return out
end

 
 
 
function M.InGroup(ply, group)
	if not IsValid(ply) or not ply:IsPlayer() or not isstring(group) then return false end
	if ply:GetUserGroup() == group then return true end

	if M.Ready() and isfunction(ply.CheckGroup) then
		return ply:CheckGroup(group) == true
	end

	return false
end

 
 
 
 
 
function M.GroupOfID(sid64)
	if not M.Ready() or not istable(ULib.ucl.users) then return nil end

	local sid = isstring(sid64) and util.SteamIDFrom64(sid64)
	local row = sid and sid ~= "STEAM_0:0:0" and ULib.ucl.users[sid]

	return istable(row) and isstring(row.group) and row.group or "user"
end

 
 
 
 
 
function M.Members()
	local out = {}

	if not M.Ready() or not istable(ULib.ucl.users) then return out end

	for key, row in pairs(ULib.ucl.users) do
		local sid64 = isstring(key) and key:match("^STEAM_%d:%d:%d+$") and util.SteamIDTo64(key)

		if sid64 and sid64 ~= "0" and istable(row) and isstring(row.group) and row.group ~= "user" then
			out[#out + 1] = { sid64 = sid64, group = row.group, name = isstring(row.name) and row.name or nil }
		end
	end

	return out
end

 
 
 
function M.GroupInherits(group, target)
	if not isstring(group) or not isstring(target) then return false end

	local groups = M.Ready() and istable(ULib.ucl.groups) and ULib.ucl.groups or {}
	local seen = {}

	while isstring(group) and not seen[group] do
		if group == target then return true end

		seen[group] = true
		group = istable(groups[group]) and groups[group].inherit_from or nil
	end

	return false
end

 
 
 
 
 
function M.GroupGrantedBy(group, access)
	if not M.Ready() or not istable(ULib.ucl.groups) or not isstring(group) then return nil end

	access = string.lower(access or "")

	local seen = {}

	while isstring(group) and not seen[group] do
		seen[group] = true

		local g = ULib.ucl.groups[group]
		if not istable(g) then return nil end

		local allow = istable(g.allow) and g.allow or {}

		if allow[access] ~= nil or table.HasValue(allow, access) then return group end

		group = g.inherit_from
	end

	return nil
end

 
 

