-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/mrp_jobs/_framework.lua














































MRP = MRP or {}
MRP.Jobs = MRP.Jobs or {}

 
 
MRP.Jobs.Registre = {}

 
 
 
 
local aFinaliser = {
    defaut          = nil,  
    civilProtection = {},   
    hitmen          = {},   
}





local PREFIXE = "[MRP/Jobs] "

local function avertir(message)
     
     
    ErrorNoHalt(PREFIXE .. message .. "\n")
end

local function informer(message)
    MsgC(Color(0, 168, 245), PREFIXE, color_white, message, "\n")
end











function MRP.Jobs.Commande(id)
    local commande = string.lower(id)
    commande = string.gsub(commande, "^team_", "")
    commande = string.gsub(commande, "[^%a%d]", "")

    return commande
end














function MRP.Jobs.PeutAcceder(ply, privilege, repli)
    if not IsValid(ply) then return false end

    if privilege and MRP and MRP.HasAccess then return MRP.HasAccess(ply, privilege) end

     
    if repli == "superadmin" then return ply:IsSuperAdmin() end
    if repli == "admin" then return ply:IsAdmin() end

    return false
end











function MRP.Jobs.EstDansGroupe(ply, groupes)
    if not IsValid(ply) then return false end

    local groupeJoueur = ply:GetUserGroup()
    local Mod = MRP.Mod

    for _, groupe in ipairs(groupes) do
        if groupeJoueur == groupe then return true end

         
         
        if Mod and Mod.GroupInherits and Mod.GroupInherits(groupeJoueur, groupe) then return true end
    end

    return false
end























MRP.Jobs.ModelesPersonnage = {}

for n = 1, 9 do
    table.insert(MRP.Jobs.ModelesPersonnage,
        string.format("models/player/group01/male_%02d.mdl", n))
end

 
 
for n = 1, 6 do
    table.insert(MRP.Jobs.ModelesPersonnage,
        string.format("models/player/group01/female_%02d.mdl", n))
end

 
function MRP.Jobs.AppliquerTenuesCiviles()
    local n = 0

    for _, job in pairs(RPExtraTeams or {}) do
        if not job.mrpUniform and job.model ~= MRP.Jobs.ModelesPersonnage then
            job.model = MRP.Jobs.ModelesPersonnage
            n = n + 1
        end
    end

    return n
end

 
 
hook.Add("loadCustomDarkRPItems", "MRP.Jobs.TenuesCiviles", function()
    timer.Simple(0, MRP.Jobs.AppliquerTenuesCiviles)
    timer.Simple(5, MRP.Jobs.AppliquerTenuesCiviles)
end)



















 
 
 
MRP.Jobs.GradesSuivis = {}

function MRP.Jobs.CleGrade(id)
    return "MRP.Grade." .. id
end

function MRP.Jobs.GradeDans(ply, id)
    if not IsValid(ply) then return 0 end

    if SERVER then
        return MRP.Jobs.CalculerGrade and MRP.Jobs.CalculerGrade(ply, id) or 0
    end

    return ply:GetNW2Int(MRP.Jobs.CleGrade(id), 0)
end

 
function MRP.Jobs.EchelleDe(id)
    local equipe = _G[id]
    local config = JobRanksConfig and JobRanksConfig.JobsRankTables

    return isnumber(equipe) and config and config[equipe] or nil
end

 
 
 
function MRP.Jobs.SeuilGrade(id, rang)
    local J = MRP_JobRanks
    local jid = MRP.Jobs.EchelleDe(id)

    return (J and J.PosRef and jid and J.PosRef(jid, rang)) or rang
end

 
function MRP.Jobs.DecrireGrade(id, rang)
    local equipe = _G[id]
    local jid = MRP.Jobs.EchelleDe(id)
    local tbl = jid and JobRanks and JobRanks[jid]
    local nom = tbl and tbl.NameRanks and tbl.NameRanks[MRP.Jobs.SeuilGrade(id, rang)]
    local metier = isnumber(equipe) and team.GetName(equipe) or id

    return string.format("le grade %s comme %s",
        nom and ("de " .. nom) or tostring(rang), metier)
end


















local REFUS_DEFAUT = "Ce métier ne vous est pas accessible."

 
local function nomUltra()
    return MRP and MRP.UltraName and MRP.UltraName() or "Ultra"
end

 
local function nomGrade(id, rang)
    local jid = MRP.Jobs.EchelleDe(id)
    local tbl = jid and JobRanks and JobRanks[jid]

    return tbl and tbl.NameRanks and tbl.NameRanks[MRP.Jobs.SeuilGrade(id, rang)] or tostring(rang)
end

local function nomMetier(id)
    local equipe = _G[id]

    return isnumber(equipe) and team.GetName(equipe) or id
end











local function construireCustomCheck(job, mrp)
    local checks = {}

    local function ajouter(test, message, court, long)
        checks[#checks + 1] = { test = test, message = message, court = court, long = long }
    end

    if mrp.privilege then
        ajouter(function(ply)
            return MRP.Jobs.PeutAcceder(ply, mrp.privilege, mrp.repli)
        end)
    end

    if mrp.acces then
        local groupes = istable(mrp.acces) and mrp.acces or { mrp.acces }

        ajouter(function(ply)
            return MRP.Jobs.EstDansGroupe(ply, groupes)
        end)
    end

    if mrp.ultra then
        ajouter(function(ply)
            return MRP and MRP.HasUltraAccess and MRP.HasUltraAccess(ply) == true or false
        end, function()
            return "Métier réservé à l'" .. nomUltra() .. "."
        end, function()
            return "Réservé à l'" .. nomUltra()
        end, function()
            return "Réservé à l'" .. nomUltra()
        end)
    end

    if mrp.grade then
        local id, rang = mrp.grade.metier, mrp.grade.rang

        ajouter(function(ply)
            return MRP.Jobs.GradeDans(ply, id) >= MRP.Jobs.SeuilGrade(id, rang)
        end, function()
            return "Il faut avoir atteint " .. MRP.Jobs.DecrireGrade(id, rang) ..
                " pour prendre ce métier."
        end, function()
            return "Grade " .. nomGrade(id, rang) .. " requis"
        end, function()
            return "Grade requis\194\160: " .. nomGrade(id, rang) .. " comme " .. nomMetier(id)
        end)
    end

    if job.customCheck then
        ajouter(job.customCheck, job.CustomCheckFailMsg)
    end

    if #checks == 0 then return end

     
    local conditions = {}

    for _, check in ipairs(checks) do
        if check.court then
            conditions[#conditions + 1] = { test = check.test, court = check.court, long = check.long }
        end
    end

    if #conditions > 0 then job.mrpConditions = conditions end

    job.customCheck = function(ply)
        for _, check in ipairs(checks) do
            if not check.test(ply) then return false end
        end

        return true
    end

     
     
     
     
    job.CustomCheckFailMsg = function(ply, equipe)
        for _, check in ipairs(checks) do
            if not check.test(ply) then
                local message = check.message

                if isfunction(message) then message = message(ply, equipe) end

                return message or mrp.refus or REFUS_DEFAUT
            end
        end

        return mrp.refus or REFUS_DEFAUT
    end
end


































































































function MRP.Jobs.Declarer(id, definition)
     
    if not isstring(id) or not string.StartWith(id, "TEAM_") then
        avertir(string.format("Identifiant invalide (%s) : il doit ressembler à TEAM_CITOYEN.", tostring(id)))
        return
    end

    if not istable(definition) then
        avertir(string.format("%s : la définition doit être une table.", id))
        return
    end

    if MRP.Jobs.Registre[id] then
        avertir(string.format("%s est déclaré deux fois. La seconde déclaration est ignorée.", id))
        return
    end

     
     
    local job = table.Copy(definition)
    local mrp = job.mrp or {}
    job.mrp = nil

     
    local manquants = {}

    if not isstring(job.name) or job.name == "" then manquants[#manquants + 1] = "name" end
    if not isstring(job.description) or job.description == "" then manquants[#manquants + 1] = "description" end
    if not job.model then manquants[#manquants + 1] = "model" end
    if not isnumber(job.salary) then manquants[#manquants + 1] = "salary" end

    if #manquants > 0 then
        avertir(string.format("%s : champ(s) obligatoire(s) manquant(s), %s. Métier ignoré.",
            id, table.concat(manquants, ", ")))
        return
    end

     
    job.command    = job.command or MRP.Jobs.Commande(id)
    job.category   = job.category or "Autres"
    job.max        = job.max or 0
    job.admin      = job.admin or 0
    job.weapons    = job.weapons or {}
    job.vote       = job.vote or false
    job.hasLicense = job.hasLicense or false

     
    if job.candemote == nil then job.candemote = false end

     
     
    if not job.color then
        job.color = MRP.Jobs.CouleurCategorie and MRP.Jobs.CouleurCategorie(job.category)
            or Color(135, 214, 250)
    end

     
     
    if mrp.niveau then job.level = mrp.niveau end

     
    if isstring(mrp.f4raison) and mrp.f4raison ~= "" then job.mrpF4Raison = mrp.f4raison end

     
     
    if mrp.uniforme then
        job.mrpUniform = true
    else
        job.model = MRP.Jobs.ModelesPersonnage
    end

     
     
     
    if DarkRP.getJobByCommand(job.command) then
        avertir(string.format("%s : la commande « %s » est déjà prise. Métier ignoré.", id, job.command))
        return
    end

     
     
     
     
    if mrp.privilege and MRP and MRP.RegisterPrivilege then
        MRP.RegisterPrivilege(mrp.privilege, mrp.repli == "superadmin" and "superadmin" or "admin",
            string.format("Accès au métier « %s »", job.name))
    end

    construireCustomCheck(job, mrp)

     
    local equipe = DarkRP.createJob(job.name, job)

    if not equipe then
        avertir(string.format("%s : DarkRP a refusé la création. Voir l'erreur ci-dessus.", id))
        return
    end

     
     
     
     
    _G[id] = equipe

    MRP.Jobs.Registre[id] = {
        id     = id,
        equipe = equipe,
        job    = job,
        mrp    = mrp,
    }

     
    if mrp.defaut then
        if aFinaliser.defaut then
            avertir(string.format("%s : un métier de spawn est déjà défini. `mrp.defaut` ignoré.", id))
        else
            aFinaliser.defaut = equipe
        end
    end

    if mrp.grade then MRP.Jobs.GradesSuivis[mrp.grade.metier] = true end

    if mrp.police then aFinaliser.civilProtection[equipe] = true end
    if mrp.hitman then aFinaliser.hitmen[#aFinaliser.hitmen + 1] = equipe end

    return equipe
end





















function MRP.Jobs.Retirer(commande, raison, silencieux)
     
     
     
     
    local job = DarkRP.getJobByCommand(commande) or DarkRP.getJobByCommand(string.lower(commande))

    if not job then
         
         
         
         
         
        if not silencieux then
            informer(string.format("retrait « %s » : aucun métier ne porte cette commande (addon retiré ?).", commande))
        end

        return false
    end

    if not job.team then
        avertir(string.format("retrait « %s » : le métier n'a pas d'index d'équipe. Ignoré.", commande))
        return false
    end

    DarkRP.removeJob(job.team)
    informer(string.format("retrait « %s » (%s)%s", commande, job.name,
        raison and (", " .. raison) or ""))

    return true
end







function MRP.Jobs.Finaliser()
    local GM = GAMEMODE or GM

    if not GM then
        avertir("GAMEMODE indisponible : impossible de finaliser les métiers.")
        return
    end

     
     
    if aFinaliser.defaut then
        GM.DefaultTeam = aFinaliser.defaut
    elseif not GM.DefaultTeam then
        avertir("Aucun métier n'est marqué `mrp.defaut = true` et DefaultTeam est vide.")
    end

     
     
     
     
    GM.CivilProtection = GM.CivilProtection or {}

    for equipe in pairs(aFinaliser.civilProtection) do
        GM.CivilProtection[equipe] = true
    end

     
     
    for _, equipe in ipairs(aFinaliser.hitmen) do
        if DarkRP.addHitmanTeam then DarkRP.addHitmanTeam(equipe) end
    end

    informer(string.format("%d métier(s) chargé(s).", table.Count(MRP.Jobs.Registre)))
end



























local MESSAGE_MORT = "Vous êtes mort : vous avez perdu votre métier."

function MRP.Jobs.LierRetourALaMort()
    local GM = GAMEMODE or GM
    local defaut = GM and GM.DefaultTeam

    if not defaut then
        avertir("DefaultTeam vide : retour au métier de spawn à la mort non posé.")
        return
    end

    local staff = MRP_Admin and MRP_Admin.JobCommand
    local lies = 0

    for equipe, job in pairs(RPExtraTeams) do
        if equipe == defaut or job.mrpRetourMort then continue end
        if staff and job.command == staff then continue end

        local propre = job.PlayerDeath

        job.mrpRetourMort = true
        job.PlayerDeath = function(ply, arme, tueur)
            if propre then propre(ply, arme, tueur) end

            if not IsValid(ply) or ply:Team() == defaut then return end

             
             
            if MRP.Jobs.Peut and MRP.Jobs.Peut(ply, "garder_metier") then return end

            ply.mrpRetourCitoyen = true
            DarkRP.notify(ply, 0, 6, MESSAGE_MORT)
        end

        lies = lies + 1
    end

    informer(string.format("retour au métier de spawn à la mort : %d métier(s).", lies))
end

if SERVER then
     
     
    hook.Add("InitPostEntity", "MRP.Jobs.RetourALaMort", function()
        MRP.Jobs.LierRetourALaMort()
    end)

     
     
     
     
    hook.Add("PlayerSpawn", "MRP.Jobs.RetourALaMort", function(ply)
        if not ply.mrpRetourCitoyen then return end
        ply.mrpRetourCitoyen = nil

        local defaut = GAMEMODE and GAMEMODE.DefaultTeam
        if not defaut or ply:Team() == defaut then return end

        local cfg = GAMEMODE.Config
        local norespawn = cfg.norespawn
        cfg.norespawn = true
        local ok, err = pcall(ply.changeTeam, ply, defaut, true, true)
        cfg.norespawn = norespawn

        if not ok then ErrorNoHalt("[MRP/Jobs] retour au métier de spawn : " .. tostring(err) .. "\n") end
    end)
end










local PAIES_PAR_HEURE = 20

function MRP.Jobs.Audit()
    local lignes = {}

    for _, entree in pairs(MRP.Jobs.Registre) do
        lignes[#lignes + 1] = entree
    end

    table.sort(lignes, function(a, b) return a.job.salary < b.job.salary end)

    MsgC(Color(0, 168, 245), "\n=== Audit des métiers ModernlyRP ===\n")
    MsgC(color_white, string.format("%-22s %-20s %10s %12s %7s %7s\n",
        "IDENTIFIANT", "CATÉGORIE", "SALAIRE", "REVENU/H", "QUOTA", "PALIER"))

    for _, entree in ipairs(lignes) do
        local job = entree.job

        MsgC(color_white, string.format("%-22s %-20s %10s %12s %7s %7s\n",
            entree.id,
            job.category,
            DarkRP.formatMoney(job.salary),
            DarkRP.formatMoney(job.salary * PAIES_PAR_HEURE),
            job.max == 0 and "illim." or tostring(job.max),
            entree.mrp.palier and tostring(entree.mrp.palier) or "-"))

        if entree.mrp.note then
            MsgC(Color(140, 140, 140), "                       ↳ " .. entree.mrp.note .. "\n")
        end
    end

    MsgC(color_white, "\n")
end

if SERVER then
     
     
     
    concommand.Add("mrp_jobs_audit", function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end

        MRP.Jobs.Audit()
    end)
end

