-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/mrp_metiers/sh_reglages.lua



















MRP = MRP or {}
MRP.Jobs = MRP.Jobs or {}

local R = MRP.Jobs.Reglages or {}
MRP.Jobs.Reglages = R

 
R.Origine = R.Origine or {}

local function metiers()
    local out = {}

    for i, job in SortedPairs(RPExtraTeams or {}) do
        if istable(job) and isstring(job.command) and job.command ~= "mrp_staff" then
            out[#out + 1] = job
        end
    end

    return out
end

local function retenir(job)
    if not R.Origine[job.command] then
        R.Origine[job.command] = { salary = job.salary or 0, max = job.max or 0, level = job.level }
    end

    return R.Origine[job.command]
end

local function depart()
    local out = {}

    for _, job in ipairs(metiers()) do
        local o = retenir(job)
        out[#out + 1] = { key = job.command, salaire = o.salary, quota = o.max, niveau = tonumber(o.level) or 0 }
    end

    return out
end

local function declarer()
    local S = MRP.Settings
    if not (S and S.Register) or not RPExtraTeams or next(RPExtraTeams) == nil then return end

    if S.Addon then S.Addon("mrp_metiers", "Métiers", nil, "briefcase") end
    if S.Section then
        S.Section("mrp_metiers", "reglages", "Réglages des métiers",
            "Salaire, nombre de places et niveau requis de chaque métier, appliqués tout de suite. Fermer un métier : "
            .. "onglet Interrupteurs.")
    end

    S.Register("mrp_metiers", {
        key = "reglages", type = "rows", default = depart(), depart = true, maxrows = 96, maxkey = 32,
        label = "Réglages des métiers",
        help = "Une ligne par métier. Salaire : versé à chaque paie. Places : 0 = sans limite. Niveau : 0 = aucun. "
            .. "Retirer une ligne rend au métier sa valeur d'origine.",
        addlabel = "Ajouter un métier",
        options = CLIENT and function()
            local opts = {}
            for _, job in ipairs(metiers()) do opts[#opts + 1] = { value = job.command, label = job.name } end
            return opts
        end or nil,
        columns = {
            { key = "salaire", label = "Salaire", type = "number", min = 0, max = 100000, decimals = 0, default = 0, suffix = " $" },
            { key = "quota", label = "Places", type = "number", min = 0, max = 64, decimals = 0, default = 0 },
            { key = "niveau", label = "Niveau requis", type = "number", min = 0, max = 200, decimals = 0, default = 0 },
        },
    })
end

function R.Appliquer()
    if not RPExtraTeams then return end

    local S = MRP.Settings
    local rows = S and S.Get and S.Get("mrp_metiers", "reglages")
    local parCmd = {}

    for _, row in ipairs(istable(rows) and rows or {}) do
        if istable(row) and isstring(row.key) then parCmd[row.key] = row end
    end

    for _, job in ipairs(metiers()) do
        local o = retenir(job)
        local row = parCmd[job.command]
        local salaire = row and tonumber(row.salaire) or o.salary
        local niveau = row and tonumber(row.niveau) or tonumber(o.level)

        job.max = row and tonumber(row.quota) or o.max
        job.level = (niveau and niveau > 0) and niveau or nil

        if job.salary ~= salaire then
            job.salary = salaire

            if SERVER then
                for _, ply in player.Iterator() do
                    if ply:Team() == job.team then ply:setSelfDarkRPVar("salary", salaire) end
                end
            end
        end
    end
end

 
hook.Add("postLoadCustomDarkRPItems", "MRP.Jobs.Reglages", function()
    declarer()
    R.Appliquer()
end)

hook.Add("MRP.SettingsLoaded", "MRP.Jobs.Reglages", function() R.Appliquer() end)
hook.Add("MRP.SettingChanged", "MRP.Jobs.Reglages", function(addon, key)
    if addon == "mrp_metiers" and key == "reglages" then R.Appliquer() end
end)

 
if RPExtraTeams and next(RPExtraTeams) ~= nil then
    declarer()
    R.Appliquer()
end

