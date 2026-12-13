-- oink.industries
-- lua source: addons/mrp_admin/lua/mrp_admin/sh_sreport.lua




























local A = MRP_Admin

 
local DUTY_ONLY = { "sReport_Popup", "sReport_ActiveMenu", "sReport_Sit", "sReport_ForceJoinSit" }

 
 
local DUTY_TOO = { "sReport_AdminMenu" }

 
 
A.SReportOriginal = A.SReportOriginal

local GATED = {}
for _, perm in ipairs(DUTY_ONLY) do GATED[perm] = true end














A.TICKETS_CVAR = "mrp_admin_tickets_hors_poste"

 
local OFF_DUTY = { sReport_Popup = true, sReport_ActiveMenu = true }

 
function A.WantsTicketsOffDuty(ply)
	if not IsValid(ply) or not ply:IsPlayer() or ply:IsBot() then return false end
	if not isfunction(A.Setting) or A.Setting("sreport_hors_poste") == false then return false end
	if not A.IsStaff(ply) then return false end

	if SERVER then return ply:GetInfoNum(A.TICKETS_CVAR, 0) == 1 end

	if ply ~= LocalPlayer() then return false end

	local cv = GetConVar(A.TICKETS_CVAR)

	return cv ~= nil and cv:GetBool()
end

 
function A.SReportOffDuty(ply, perm)
	return OFF_DUTY[perm] == true and not A.IsOnDuty(ply) and A.WantsTicketsOffDuty(ply)
end

 
 
 
function A.SReportGate(ply, perm)
	if not GATED[perm] then return true end
	if not isfunction(A.Setting) or A.Setting("sreport_duty") ~= true then return true end
	if not IsValid(ply) or not ply:IsPlayer() then return true end

	return A.IsOnDuty(ply) or A.SReportOffDuty(ply, perm)
end

 
A.SReportWrappers = A.SReportWrappers or {}

 
 
 
A.SReportTestPlayers = A.SReportTestPlayers or setmetatable({}, { __mode = "k" })

 
function A.GateSReport()
	if not istable(sReport) then return end

	local cur = sReport.HasPermission

	if not isfunction(cur) or A.SReportWrappers[cur] then return end

	 
	 
	if cur == A.SReportBase and A.SReportGated then
		sReport.HasPermission = A.SReportGated
		return
	end

	A.SReportBase = cur

	 
	 
	 
	 
	 
	local depth = 0

	local function gated(ply, perm)
		if not A.SReportGate(ply, perm) then return false end

		if A.SReportTestPlayers[ply] then return true end

		 
		 
		if A.Setting("sreport_duty") == true and A.SReportOffDuty(ply, perm) then return true end

		if depth > 0 then
			if not A.SReportLoopWarned then
				A.SReportLoopWarned = true
				ErrorNoHalt("[mrp_admin] sReport.HasPermission se rappelle lui-meme (enveloppe en boucle) : refuse.\n")
			end

			return false
		end

		depth = depth + 1
		local ok, res = pcall(A.SReportBase, ply, perm)
		depth = depth - 1

		if not ok then ErrorNoHalt("[mrp_admin] sReport.HasPermission : " .. tostring(res) .. "\n") return false end

		return res
	end

	A.SReportWrappers[gated] = true
	A.SReportGated = gated
	sReport.HasPermission = gated
end

function A.ApplySReport()
	A.GateSReport()

	local cfg = istable(sReport) and sReport.config

	if not istable(cfg) or not istable(cfg.permissions) or not TEAM_MRP_STAFF then return false end

	 
	if not isfunction(A.Setting) then return false end

	if not A.SReportOriginal then
		A.SReportOriginal = {}

		for _, perm in ipairs(DUTY_ONLY) do
			A.SReportOriginal[perm] = table.Copy(cfg.permissions[perm] or {})
		end
	end

	cfg.job_permissions = istable(cfg.job_permissions) and cfg.job_permissions or {}

	local on = A.Setting("sreport_duty") == true

	local function jobPerm(perm, give)
		cfg.job_permissions[perm] = istable(cfg.job_permissions[perm]) and cfg.job_permissions[perm] or {}
		cfg.job_permissions[perm][TEAM_MRP_STAFF] = give or nil
	end

	for _, perm in ipairs(DUTY_ONLY) do
		cfg.permissions[perm] = on and {} or table.Copy(A.SReportOriginal[perm])
		jobPerm(perm, on)
	end

	for _, perm in ipairs(DUTY_TOO) do jobPerm(perm, on) end

	return true
end

A.ApplySReport()

 
 
hook.Add("loadCustomDarkRPItems", "MRP_Admin.SReport", function()
	timer.Simple(0, A.ApplySReport)
end)

 
 
 
 
hook.Add("InitPostEntity", "MRP_Admin.SReport", function() A.ApplySReport() end)

 
 
hook.Add("MRP.SettingChanged", "MRP_Admin.SReport", function(addon, key)
	if addon == "mrp_admin" and key == "sreport_duty" then A.ApplySReport() end
end)

