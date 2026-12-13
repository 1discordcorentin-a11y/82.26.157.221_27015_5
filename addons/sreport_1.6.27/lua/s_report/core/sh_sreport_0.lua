-- oink.industries
-- lua source: addons/sreport_1.6.27/lua/s_report/core/sh_sreport.lua
sReport = sReport or {}
sReport.NWVals = sReport.NWVals or {}
sReport.RelationsUnderstanding = {"blocked", "requested", "friend"}
sReport.RelationsUnderstandingReverse = {}

for k,v in ipairs(sReport.RelationsUnderstanding) do
    sReport.RelationsUnderstandingReverse[v] = k
end

sReport.SetNetVar = function(ply, var, val)
    sReport.NWVals[ply] = sReport.NWVals[ply] or {}

    sReport.NWVals[ply][var] = val != "" and val or nil

    if SERVER then
        net.Start("sReport:Networking")
        net.WriteUInt(3, 2)
        net.WriteUInt(3, 3)
        net.WriteEntity(ply)
        net.WriteString(var)
        net.WriteUInt(val, 32)
        net.Broadcast()
    end

    hook.Run("sR:ChangedNWVar", ply, var, val)
end

sReport.GetNetVar = function(ply, var)
    if !IsValid(ply) then return end
    sReport.NWVals[ply] = sReport.NWVals[ply] or {}

    return sReport.NWVals[ply][var]
end

sReport.getPoints = function(reports, sits, reportsCompleted, sitsCompleted, thumbUps, thumbDowns)
    reports, sits, reportsCompleted, sitsCompleted, thumbUps, thumbDowns = reports or 0, sits or 0, reportsCompleted or 0, sitsCompleted or 0, thumbUps or 0, thumbDowns or 0
    local points = 0

    points = points + reports + sits
    points = points + ((sitsCompleted + reportsCompleted + thumbUps) * 5)
    points = points - (thumbDowns * 5)

    return points
end

sReport.hasSitPerms = function(ply, sit_id)
    local creator

    local sit = sReport.sits[sit_id]

    if !sit then return false end

    for k,v in ipairs(sit) do
        if v.creator then creator = v.sid64 break end
    end

    return creator == ply:SteamID64() or (!creator and sReport.HasPermission(ply, "sReport_Sit"))
end

sReport.HasPermission = function(ply, perm)
    if !IsValid(ply) or ply:IsBot() then return false end

    if sReport.config.job_permissions and sReport.config.job_permissions[perm] and sReport.config.job_permissions[perm][ply:Team()] then
        return true
    end

    return (CAMI and isfunction(CAMI.PlayerHasAccess) and CAMI.PlayerHasAccess(ply, perm)) or (sReport.config.permissions[perm] and (sReport.config.permissions[perm][ply:GetUserGroup()] or sReport.config.permissions[perm]["*"]))
end

sReport.getDuration = function(claimed, finished)
    local time = finished - claimed

    if finished == 0 then
        if claimed <= 0 then
            return slib.getLang("sreport", sReport.config.language, "not_applicable")
        else
            time = os.time() - claimed
        end
    end

    local h, m, s = 0, 0, 0
    
    local result = ""

    h = math.floor(time / 3600)
    time = time - (h * 3600)

    m = math.floor(time / 60)
    time = time - (m * 60)

    if h > 0 then
        result = result..h..slib.getLang("sreport", sReport.config.language, "hour_standsfor")
    end

    if m > 0 then
        result = result..m..slib.getLang("sreport", sReport.config.language, "minute_standsfor")
    end

    time = math.Round(time)

    if time > 0 then
        result = result..time..slib.getLang("sreport", sReport.config.language, "second_standsfor")
    end

    return result == "" and slib.getLang("sreport", sReport.config.language, "not_applicable") or result
end

timer.Simple(3, function()
    for k,v in pairs(sReport.config.permissions) do
        CAMI.RegisterPrivilege({Name = k, hasAccess = false, callback = function() end})
    end
end)
