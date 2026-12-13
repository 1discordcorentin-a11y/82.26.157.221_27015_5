-- oink.industries
-- lua source: addons/mrp_identite/lua/mrp_id/cl_names.lua
























MRP_ID = MRP_ID or {}

local pmeta = FindMetaTable("Player")












local function engine(fn)
	return isfunction(fn) and debug.getinfo(fn, "S").what == "C"
end

if not MRP_ID.EngineName then
	for _, key in ipairs({ "SteamName", "Name", "Nick", "GetName" }) do
		if engine(pmeta[key]) then MRP_ID.EngineName = pmeta[key] break end
	end
end

 
 
 
 
 
 
 
function MRP_ID.Knows(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if ply == LocalPlayer() then return true end

	 
	 
	 
	if MRP_ID.Hidden(ply) and not MRP_ID.SeesAll() then return false end

	local name = ply:getDarkRPVar("rpname")

	return name ~= nil and name ~= ""
end







 
 
MRP_ID.KnownState = MRP_ID.KnownState or { sees = false, real = nil }

local K = MRP_ID.KnownState

 
function MRP_ID.SeesAll()
	return K.sees == true
end

net.Receive("mrp_id.Known", function()
	local real = {}

	K.sees = net.ReadBool()

	for _ = 1, net.ReadUInt(8) do real[net.ReadUInt(16)] = true end

	K.real = real
end)

 
 
 
 
 
 
 
function MRP_ID.Met(ply)
	if not K.real then return MRP_ID.Knows(ply) end
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if ply == LocalPlayer() then return true end

	return K.real[ply:EntIndex()] == true
end






MRP_ID.StaffNames = MRP_ID.StaffNames or {}

net.Receive("mrp_id.Staff", function()
	local names = {}

	net.ReadBool()

	for _ = 1, net.ReadUInt(8) do
		local uid = net.ReadUInt(32)

		names[uid] = net.ReadString()
	end

	MRP_ID.StaffNames = names
end)

 
function MRP_ID.RealName(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return nil end

	if ply == LocalPlayer() then
		local own = ply:getDarkRPVar("rpname")

		return (isstring(own) and own ~= "") and own or nil
	end

	local name = MRP_ID.StaffNames[ply:UserID()]

	return (isstring(name) and name ~= "") and name or nil
end

 
hook.Add("MRP.VraiNom", "MRP_ID", function(ply) return MRP_ID.RealName(ply) end)









MRP_ID.StaffTools = MRP_ID.StaffTools or {
	"/gmodadminsuite/",  
	"/g_protect/",       
	"/e_protect/",       
	"/ulx/", "/ulib/",   
	"/s_report/", "/mlogs/", "mrp_sreport",  
	"/fadmin/",          
	"/mrp_admin/",       
	"/mrp_core/cl_config",  
}

local function fromStaffTool()
	for level = 3, 14 do
		local info = debug.getinfo(level, "S")
		if not info then return false end

		local src = "/" .. string.lower(info.short_src or info.source or "")

		for _, pattern in ipairs(MRP_ID.StaffTools) do
			if string.find(src, pattern, 1, true) then return true end
		end
	end

	return false
end

function MRP_ID.NameWrapper(ply)
	if not ply:IsValid() then
		DarkRP.error("Attempt to call Name/Nick/GetName on a non-existing player!", 2)
	end

	 
	 
	 
	 
	if ply ~= LocalPlayer() and MRP_ID.Hidden(ply) and not MRP_ID.SeesAll() then
		local real = MRP_ID.StaffNames[ply:UserID()]
		if real and fromStaffTool() then return real end

		return MRP_ID.MaskedLabel and MRP_ID.MaskedLabel() or MRP_ID.MASKED
	end

	local name = ply:getDarkRPVar("rpname")

	if name and name ~= "" then return name end

	 
	 
	if not MRP_ID.Enabled() then
		return MRP_ID.EngineName and MRP_ID.EngineName(ply) or MRP_ID.UnknownLabel()
	end

	local real = MRP_ID.StaffNames[ply:UserID()]
	if real and fromStaffTool() then return real end

	return MRP_ID.UnknownLabel()
end

 
 
 
 
 
function MRP_ID.InstallNames()
	if MRP_ID.EngineName and pmeta.SteamName ~= MRP_ID.EngineName then
		pmeta.SteamName = MRP_ID.EngineName
	end

	if pmeta.Name == MRP_ID.NameWrapper then return end

	 
	 
	 
	MRP_ID.Mark(MRP_ID.NameWrapper)

	pmeta.Name = MRP_ID.NameWrapper
	pmeta.Nick = MRP_ID.NameWrapper
	pmeta.GetName = MRP_ID.NameWrapper
end

MRP_ID.InstallNames()

hook.Add("Initialize", "MRP_ID.Names", MRP_ID.InstallNames)
hook.Add("InitPostEntity", "MRP_ID.Names", MRP_ID.InstallNames)
hook.Add("MRP.SettingsSynced", "MRP_ID.Names", MRP_ID.InstallNames)

 
 
 
timer.Create("MRP_ID.Names", 10, 0, MRP_ID.InstallNames)

 
 
 
 
 
 
 
 
 
 
 
 

local function retighten()
	timer.Remove("DarkRPCheckifitcamethrough")

	timer.Create("MRP_ID.VarsCheck", 15, 0, function()
		local me = LocalPlayer()

		if not IsValid(me) then return end

		if me:getDarkRPVar("rpname") then
			timer.Remove("MRP_ID.VarsCheck")

			return
		end

		RunConsoleCommand("_sendDarkRPvars")
	end)
end

hook.Add("InitPostEntity", "MRP_ID.VarsCheck", retighten)
timer.Simple(10, retighten)

