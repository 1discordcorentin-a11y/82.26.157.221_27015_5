-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/mrp_passedroit/sh_passedroit.lua


































MRP      = MRP or {}
MRP.Jobs = MRP.Jobs or {}

MRP.Jobs.PrivilegePasseDroit = "mrp_jobs_passedroit"

if MRP.RegisterPrivilege then
    MRP.RegisterPrivilege(MRP.Jobs.PrivilegePasseDroit, "superadmin",
        "Prendre n'importe quel métier sans condition d'accès (niveau, grade, quota, whitelist)")
end

function MRP.Jobs.PasseDroit(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end

    if MRP.HasAccess then
        return MRP.HasAccess(ply, MRP.Jobs.PrivilegePasseDroit)
    end

    return ply:IsSuperAdmin()
end









MRP.Jobs.ReglageBeta = { addon = "mrp_interrupteurs", key = "beta_metiers" }

local function declarerBeta()
    local S = MRP.Settings
    if not S or not S.Register then return end

    local R = MRP.Jobs.ReglageBeta

     
    if S.Addon then S.Addon(R.addon, "Interrupteurs", nil, "lock") end

    S.Register(R.addon, {
        key = R.key, type = "bool", default = false,
        label = "Bêta : conditions d'accès des métiers levées",
        help = "Cochée, tout le monde peut prendre chaque métier pour le tester : niveau, grade et Ultra ne sont plus exigés. "
            .. "Les places, l'élection du Maire et les métiers fermés ici restent tenus. À décocher à l'ouverture.",
    })
end

declarerBeta()

hook.Add("Initialize", "MRP.Jobs.ReglageBeta", function() declarerBeta() end)
hook.Add("DarkRPFinishedLoading", "MRP.Jobs.ReglageBeta", function() declarerBeta() end)

 
 
function MRP.Jobs.BetaOuverte(job)
    local S = MRP.Settings
    if not S or not S.Get then return false end

    local R = MRP.Jobs.ReglageBeta
    if S.Get(R.addon, R.key) ~= true then return false end

    if istable(job) and MRP_Admin and job.command == MRP_Admin.JobCommand then return false end

    return true
end

 
 
function MRP.Jobs.ConditionLevee(ply, job)
    if MRP.Jobs.PasseDroit(ply) then return true end

    return MRP.Jobs.BetaOuverte(job)
end












function MRP.Jobs.CouvrirPasseDroit()
    local n = 0

    for _, job in pairs(RPExtraTeams or {}) do
        local origine = job.customCheck

        if isfunction(origine) and not job.mrpPasseDroit then
            job.mrpPasseDroit = origine
             
             
            job.customCheck = function(ply, ...)
                if MRP.Jobs.ConditionLevee(ply, job) then return true end

                return origine(ply, ...)
            end

            n = n + 1
        end
    end

    return n
end

hook.Add("loadCustomDarkRPItems", "MRP.Jobs.PasseDroit", function()
    timer.Simple(0, MRP.Jobs.CouvrirPasseDroit)
    timer.Simple(5, MRP.Jobs.CouvrirPasseDroit)
end)

hook.Add("InitPostEntity", "MRP.Jobs.PasseDroit", function()
    MRP.Jobs.CouvrirPasseDroit()
    timer.Simple(5, MRP.Jobs.CouvrirPasseDroit)
end)

