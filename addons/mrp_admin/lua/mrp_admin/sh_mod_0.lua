-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/sh_mod.lua





















local A = MRP_Admin

A.Mod = A.Mod or {}

local M = A.Mod

M.Name = "ULX"

 
 
M.Commands = {
	freeze   = { cmd = "freeze", undo = "unfreeze" },
	jail     = { cmd = "jail",   undo = "unjail" },
	strip    = { cmd = "strip" },
	kick     = { cmd = "kick" },
	ban      = { cmd = "ban" },
	 
	 
	banid    = { cmd = "banid" },
	 
	 
	unban    = { cmd = "unban" },
	 
	 
	 
	removeuserid = { cmd = "removeuserid" },
	 
	 
	adduserid  = { cmd = "adduserid" },
	groupallow = { cmd = "groupallow" },
	groupdeny  = { cmd = "groupdeny" },
	spectate = { cmd = "spectate" },
	slay     = { cmd = "slay" },
	gag      = { cmd = "gag",    undo = "ungag" },    
	mute     = { cmd = "mute",   undo = "unmute" },   
	menu     = { cmd = "menu" },                      
	 
	 
	 
	["goto"] = { cmd = "goto" },
	bring    = { cmd = "bring" },
	teleport = { cmd = "teleport" },
	send     = { cmd = "send" },
	["return"] = { cmd = "return" },
	 
	noclip   = { cmd = "noclip" },
	god      = { cmd = "god",    undo = "ungod" },
	cloak    = { cmd = "cloak",  undo = "uncloak" },
}

 
M.StaffGroups = {
	{ id = "moderateur_test", label = "Modérateur Test", short = "Mod Test" },
	{ id = "moderateur",      label = "Modérateur",      short = "Modo" },
	{ id = "admin",           label = "Admin",           short = "Admin" },
	{ id = "superadmin",      label = "Super Admin",     short = "Super Admin" },
}

local rankOf = {}

for i, g in ipairs(M.StaffGroups) do rankOf[g.id] = i end

function M.Ready()
	return istable(ULib) and istable(ULib.ucl) and isfunction(ULib.ucl.query)
end

 
 
 
 
 
 
function M.HookMonitor(event, id, fn)
	if HOOK_MONITOR_HIGH ~= nil then
		hook.Add(event, id, fn, HOOK_MONITOR_HIGH)
	else
		hook.Add(event, id, fn)
	end
end

 
 
 
function M.Can(ply, what)
	if not IsValid(ply) or not M.Ready() then return false end

	local c = M.Commands[what]
	local name = c and "ulx " .. c.cmd

	if not name then return false end

	local ok, allowed = pcall(ULib.ucl.query, ply, name)

	return ok and allowed == true
end

 
 
 
function M.GroupRank(group)
	local seen = 0

	while group and seen < 16 do
		if rankOf[group] then return rankOf[group] end

		local g = M.Ready() and ULib.ucl.groups and ULib.ucl.groups[group]

		group = g and g.inherit_from
		seen = seen + 1
	end

	return 0
end

function M.Rank(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return 0 end

	return M.GroupRank(ply:GetUserGroup())
end

function M.IsStaff(ply)
	return M.Rank(ply) > 0
end

 
function M.RankLabel(ply, short)
	local g = M.StaffGroups[M.Rank(ply)]

	return g and (short and g.short or g.label) or nil
end

 
function M.IsHighStaff(ply)
	if not IsValid(ply) then return false end
	if ply.CheckGroup then return ply:CheckGroup("admin") end

	return ply:IsAdmin()
end

 
 
 
function M.CanTarget(ply, target)
	if not IsValid(ply) or not IsValid(target) or ply == target then return false end
	if not M.Ready() then return false end

	local ok, restrict = pcall(ULib.ucl.getGroupCanTarget, ply:GetUserGroup())

	if not ok or not restrict or restrict == "" then return true end

	local found = ULib.getUsers(restrict, true, ply)

	return istable(found) and table.HasValue(found, target)
end

 
 
 
 
 
 
 
 
local function toMinutes(s)
	if not s or s == "" then return nil end
	if ULib.stringTimeToMinutes then return ULib.stringTimeToMinutes(s) end

	return tonumber(s)
end

function M.BanRange(ply)
	if not M.Can(ply, "ban") then return end

	local ok, _, tag = pcall(ULib.ucl.query, ply, "ulx ban")

	if not ok or not isstring(tag) or tag == "" then return 0, nil end

	 
	 
	local range = ULib.splitArgs(tag)[2]

	if not range or range == "*" then return 0, nil end

	local lo, hi

	if not range:find(":", 1, true) then
		lo = toMinutes(range)
		hi = lo
	else
		local a, b = range:match("^([-hdwy%d]*):([-hdwy%d]*)$")

		lo, hi = toMinutes(a), toMinutes(b)
	end

	return lo or 0, hi
end

 
function M.CanBanFor(ply, minutes)
	local lo, hi = M.BanRange(ply)

	if not lo then return false end
	if minutes == 0 then return lo == 0 and hi == nil end

	return minutes >= lo and (hi == nil or minutes <= hi)
end









function M.IsFrozen(ply) return IsValid(ply) and ply:GetNW2Bool("mrp_admin_frozen", false) end
function M.IsJailed(ply) return IsValid(ply) and ply:GetNW2Bool("mrp_admin_jailed", false) end
function M.IsGagged(ply) return IsValid(ply) and ply:GetNWBool("ulx_gagged", false) end
function M.IsMuted(ply)  return IsValid(ply) and ply:GetNWBool("ulx_muted", false) end










if CLIENT then
	 
	 
	 
	 
	 
	function M.Run(what, target, undo, ...)
		local c = M.Commands[what]

		if not c then return end

		local cmd = undo and c.undo or c.cmd

		if not cmd then return end

		local args = {}

		if target ~= nil then
			if not IsValid(target) then return end

			args[1] = "$" .. target:UserID()
		end

		for _, v in ipairs({ ... }) do args[#args + 1] = tostring(v) end

		RunConsoleCommand("ulx", cmd, unpack(args))
	end

	 
	function M.OpenMenu()
		M.Run("menu")
	end
end

