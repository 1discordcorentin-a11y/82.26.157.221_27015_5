-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/mrp_groupes_portes/sh_groupes_portes.lua



































 
local GROUPES = {
    ["Banque de Rockford"] = { "convoyeur" },
    ["Casino de Rockford"] = { "convoyeur" },
    ["Dépôt de la Brinks"] = { "convoyeur" },
}

hook.Add("postLoadCustomDarkRPItems", "MRP.GroupesPortes", function()
    for nom, commandes in SortedPairs(GROUPES) do
        local equipes = {}

        for _, commande in ipairs(commandes) do
            local _, equipe = DarkRP.getJobByCommand(commande)

            if isnumber(equipe) then equipes[#equipes + 1] = equipe end
        end

        local groupe = RPExtraTeamDoors[nom]

        if groupe then
            for _, equipe in ipairs(equipes) do
                if not table.HasValue(groupe, equipe) then groupe[#groupe + 1] = equipe end
            end
        elseif #equipes > 0 then
            AddDoorGroup(nom, unpack(equipes))
        end
    end
end)












local DEPART = {
    { key = "R.P.D. - Rockford Police Department", metiers = "police, motard, acu, chief, swat, commandantswat" },
    { key = "S.W.A.T. - Special Weapons and Tactics", metiers = "swat, commandantswat, chief" },
    { key = "E.M.S. - Emergency Medical Services", metiers = "medic, chefems" },
    { key = "R.F.D. - Rockford Fire Department", metiers = "pompier, chefrfd" },
    { key = "Mairie de Rockford", metiers = "mayor, gardemaire" },
    { key = "Banque de Rockford", metiers = "banquier, convoyeur" },
    { key = "Casino de Rockford", metiers = "convoyeur" },
    { key = "Dépôt de la Brinks", metiers = "convoyeur" },
}

local function declarer()
    local S = MRP and MRP.Settings
    if not (S and S.Register) then return end

    if S.Addon then S.Addon("mrp_metiers", "Métiers", nil, "briefcase") end
    if S.Section then
        S.Section("mrp_metiers", "portes", "Groupes de portes",
            "Les métiers qui ont les clés de chaque groupe de portes des services. Une porte se range dans un groupe "
            .. "en jeu (mrp_config > Immobilier). Un nouveau groupe se déclare au démarrage du serveur.")
    end

    S.Register("mrp_metiers", {
        key = "groupes_portes", type = "rows", default = DEPART, depart = true, maxrows = 32, maxkey = 64,
        label = "Groupes de portes",
        help = "Une ligne par groupe, à son nom exact. Les métiers cochés ouvrent ses portes à la clé, tout de suite.",
        addlabel = "Ajouter un groupe",
        columns = {
            { key = "metiers", label = "Métiers", type = "jobs", maxrows = 64, default = "" },
        },
    })
end

local function appliquer()
    if not RPExtraTeamDoors or not DarkRP or not DarkRP.getJobByCommand then return end

    local S = MRP and MRP.Settings
    local rows = S and S.Get and S.Get("mrp_metiers", "groupes_portes")
    if not istable(rows) then rows = DEPART end

    for _, row in ipairs(rows) do
        local groupe = istable(row) and RPExtraTeamDoors[row.key]

        if groupe then
            local equipes = {}

            for cmd in string.gmatch(tostring(row.metiers or ""), "[^,%s]+") do
                local _, equipe = DarkRP.getJobByCommand(cmd)
                if isnumber(equipe) then equipes[#equipes + 1] = equipe end
            end

            for i = #groupe, 1, -1 do groupe[i] = nil end
            for i, equipe in ipairs(equipes) do groupe[i] = equipe end
        end
    end
end

MRP.GroupesPortes = MRP.GroupesPortes or {}
MRP.GroupesPortes.Appliquer = appliquer

declarer()
hook.Add("Initialize", "MRP.GroupesPortes.Reglage", declarer)
hook.Add("DarkRPFinishedLoading", "MRP.GroupesPortes.Reglage", declarer)

 
 
hook.Add("postLoadCustomDarkRPItems", "MRP.GroupesPortesMetiers", appliquer)
hook.Add("MRP.SettingsLoaded", "MRP.GroupesPortes", appliquer)
hook.Add("MRP.SettingChanged", "MRP.GroupesPortes", function(addon, key)
    if addon == "mrp_metiers" and key == "groupes_portes" then appliquer() end
end)

