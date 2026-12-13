-- oink.industries
-- lua source: addons/mrp_jobranks/lua/mrp_rpd/sh_config.lua




MRP_RPD = MRP_RPD or {}

 
 
MRP_RPD.Privilege = "mrp_rpd_commandement"

 
 
MRP_RPD.RaisonMax   = 120
MRP_RPD.DelaiMin    = 0.5
MRP_RPD.CommandeMax = 24

 
 
MRP_RPD.ServicesDepart = {
    { "police", "RPD" }, { "motard", "RPD" }, { "acu", "RPD" }, { "chief", "RPD" },
    { "swat", "SWAT" }, { "commandantswat", "SWAT" },
    { "medic", "EMS" }, { "chefems", "EMS" },
    { "pompier", "RFD" }, { "chefrfd", "RFD" },
    { "mayor", "MAIRIE" }, { "gardemaire", "MAIRIE" },
    { "mecano", "GARAGE" },
    { "cuisinier", "CUISINE" },
}

if MRP and MRP.Settings then
    MRP.Settings.Addon("mrp_rpd", "Commandement RPD",
        "La fenêtre par laquelle les gradés promeuvent et rétrogradent.", "shield")

    MRP.Settings.Register("mrp_rpd", {
        key = "commande", type = "text", default = "rpd", maxlen = MRP_RPD.CommandeMax,
        label = "Commande d'ouverture",
        help  = "Sans la barre oblique. « rpd » donne /rpd en jeu.",
    })

    MRP.Settings.Register("mrp_rpd", {
        key = "raison_obligatoire", type = "bool", default = true,
        label = "Exiger une raison",
        help  = "Une promotion sans motif écrit ne laisse aucune trace exploitable.",
    })

    MRP.Settings.Register("mrp_rpd", {
        key = "raison_min", type = "number", default = 4, min = 0, max = 40,
        label = "Longueur minimale de la raison",
        help  = "Sans plancher, « ok » suffit et la raison ne veut plus rien dire.",
    })

    MRP.Settings.Register("mrp_rpd", {
        key = "delai", type = "number", default = 1.5, min = MRP_RPD.DelaiMin, max = 15,
        label = "Délai entre deux décisions",
        help  = "En secondes. Empêche de dérouler toute une carrière en un clic.",
    })

    MRP.Settings.Register("mrp_rpd", {
        key = "retrogradation", type = "bool", default = true,
        label = "Autoriser la rétrogradation",
        help  = "Coupé, la fenêtre ne propose plus que de monter en grade.",
    })

    MRP.Settings.Register("mrp_rpd", {
        key = "afficher_temps", type = "bool", default = true,
        label = "Afficher le temps de service",
        help  = "Le temps passé dans le métier, et ce qu'il reste avant le grade suivant.",
    })

     
     
     
    MRP.Settings.Section("mrp_rpd", "effectif", "Effectif (gestion des agents)")

    MRP.Settings.Register("mrp_rpd", {
        key = "effectif", type = "bool", default = true,
        label = "Onglet Effectif",
        help  = "Dans la fenêtre de commandement (F6) : qui est connecté dans les métiers commandés, grade, matricule, indicatif, service, état et quartier.",
    })

    MRP.Settings.Register("mrp_rpd", {
        key = "effectif_ref", type = "number", default = 0, min = 0, max = 9999999,
        label = "Voir l'effectif dès le grade (repère)",
        help  = "0 : seuls ceux qui peuvent promouvoir ou rétrograder le voient. Sinon le repère d'un grade (fiche du grade, mrp_config > Grades) : ce grade et au-dessus le voient aussi, sans pouvoir agir. Toujours dans un métier qui en commande d'autres.",
    })

    MRP.Settings.Register("mrp_rpd", {
        key = "effectif_lieu", type = "choice", default = "quartier_distance",
        choices = {
            { value = "quartier_distance", label = "Quartier et distance" },
            { value = "quartier",          label = "Quartier seulement" },
            { value = "distance",          label = "Distance seulement" },
            { value = "rien",              label = "Ne pas montrer" },
        },
        label = "Position des agents",
        help  = "Toujours approchée : le quartier du GPS (ou la rue, faute de quartier) et une distance arrondie à 50 m. Jamais de point exact.",
    })

    MRP.Settings.Register("mrp_rpd", {
        key = "effectif_renvoi", type = "bool", default = true,
        label = "Geste : renvoyer du service",
        help  = "Fin de la prise de service d'un agent (armes prêtées rendues), sans changer son métier. Motif obligatoire selon « Exiger une raison ». Même droit que la promotion.",
    })

    MRP.Settings.Register("mrp_rpd", {
        key = "effectif_indicatif", type = "bool", default = true,
        label = "Geste : donner un indicatif",
        help  = "Un texte court (« Adam-12 », 16 caractères au plus) gardé jusqu'au changement de métier, montré dans l'effectif et sur la plaque de grade. Même droit que la promotion.",
    })

     
     
     
     
    MRP.Settings.Section("mrp_rpd", "services", "Services")

    do
        local depart = {}
        for _, s in ipairs(MRP_RPD.ServicesDepart) do depart[#depart + 1] = { key = s[1], service = s[2] } end

        MRP.Settings.Register("mrp_rpd", {
            key = "services", type = "rows", default = depart, depart = true, maxrows = 64, maxkey = 32, lowerkey = true,
            label = "Service de chaque métier",
            help  = "Le corps auquel appartient un métier : sa fenêtre de commandement (F6), ses couleurs, son écusson, son effectif. "
                .. "Un métier absent de la liste n'appartient à aucun service.",
            addlabel = "Choisir un métier…",
            options = function()
                local out = {}
                for _, job in SortedPairs(RPExtraTeams or {}) do
                    if isstring(job.command) then out[#out + 1] = { value = string.lower(job.command), label = job.name or job.command } end
                end
                return out
            end,
            columns = {
                { key = "service", label = "Service", type = "choice", default = "RPD", choices = function()
                    local out = {}
                    for _, def in ipairs(MRP.Service and MRP.Service.Tous() or {}) do out[#out + 1] = { value = def.id, label = def.nom } end
                    return out
                end },
            },
        })
    end

     
     
     
    MRP.Settings.Section("mrp_rpd", "admin_grades", "Grades : administration")

    local function choisirGrade(titre, suite)
        local joueurs = {}

        for _, p in ipairs(player.GetHumans()) do
            local tid = p.GetJobRankTableID and p:GetJobRankTableID()
            if JobRanks and JobRanks[tid] then joueurs[#joueurs + 1] = p end
        end

        table.sort(joueurs, function(a, b) return string.lower(MRP.NomStaff(a)) < string.lower(MRP.NomStaff(b)) end)

        if #joueurs == 0 then return MRP.Notify("Aucun joueur connecté dans un métier à grades.", "info") end

        local choix = {}
        for i, p in ipairs(joueurs) do
            choix[i] = { label = ("%s - %s"):format(MRP.NomStaff(p), p.GetJobRankName and p:GetJobRankName() or "?"), icon = "user" }
        end

        MRP.Choose(titre, choix, function(i)
            if IsValid(joueurs[i]) then suite(joueurs[i]) end
        end)
    end

    local function envoyer(action, cible, valeur)
        net.Start("mrp_jobranks.Admin")
            net.WriteUInt(action, 2)
            net.WriteUInt(cible:UserID(), 32)
            net.WriteUInt(valeur, 20)
        net.SendToServer()
    end

    MRP.Settings.Register("mrp_rpd", {
        key = "admin_rang", type = "action",
        label = "Poser le grade d'un joueur",
        help = "N'importe quel métier à grades, sans passer par la hiérarchie (geste de jobranks_setrank).",
        button = "Choisir…", icon = "star", variant = "secondary",
        onClick = CLIENT and function()
            choisirGrade("Poser le grade de qui ?", function(cible)
                local tbl = JobRanks[cible:GetJobRankTableID()]
                local rangs = {}

                for r in pairs(tbl.ReqRanks or {}) do rangs[#rangs + 1] = r end
                table.sort(rangs)

                local choix = {}
                for i, r in ipairs(rangs) do choix[i] = { label = tostring(tbl.NameRanks and tbl.NameRanks[r] or r), icon = "star" } end

                MRP.Choose("Quel grade pour " .. MRP.NomStaff(cible) .. " ?", choix, function(i)
                    if IsValid(cible) and rangs[i] then envoyer(1, cible, rangs[i]) end
                end)
            end)
        end or nil,
    })

    MRP.Settings.Register("mrp_rpd", {
        key = "admin_points", type = "action",
        label = "Ajouter du temps de service",
        help = "Du temps de service dans le métier exercé : il mène au grade suivant (geste de jobranks_addpt).",
        button = "Choisir…", icon = "plus", variant = "secondary",
        onClick = CLIENT and function()
            choisirGrade("Ajouter du temps à qui ?", function(cible)
                MRP.Prompt("Temps de service pour " .. MRP.NomStaff(cible), "Minutes à ajouter.", function(n)
                    if IsValid(cible) then envoyer(2, cible, math.floor(n) * 60) end
                end, { numeric = true, min = 1, max = 17000 })
            end)
        end or nil,
    })
end




































if MRP and MRP.Service then
    MRP.Service.Declarer("RPD", {
        nom     = "Rockford Police Department",
        court   = "RPD",
        ordre   = 10,

         
         
         
         
        degrade = "Armor",
        accent  = "Info",
        icone   = "shield",
        tuile   = "Armor",    

         
         
         
        embleme = "modernlyrp/services/rpd.png",

         
        rayon      = "MD",
        majuscules = true,
        filigrane  = 12,


        mots = {
            effectif = "Effectif",
            membre   = "officier",
            membres  = "officiers",
            garde    = "en service",
            echelle  = "Échelle des grades",
            vide     = "Aucun officier en service actuellement.",
        },
    })

    MRP.Service.Declarer("SWAT", {
        nom     = "Special Weapons and Tactics",
        court   = "SWAT",
        ordre   = 15,

         
         
         
        degrade = "Warning",
        accent  = "Warning",
        icone   = "target",
        tuile   = "Armor",    

        embleme = "modernlyrp/services/swat.png",

         
         
        rayon      = "XS",
        majuscules = true,
        filigrane  = 12,


        mots = {
            effectif = "Unité",
            membre   = "opérateur",
            membres  = "opérateurs",
            garde    = "en service",
            echelle  = "Échelle des grades",
            vide     = "Aucun opérateur en service actuellement.",
        },
    })

    MRP.Service.Declarer("RFD", {
        nom     = "Rockford Fire Department",
        court   = "RFD",
        ordre   = 30,

         
         
         
         
         
         
         
        degrade = "Danger",
        accent  = "Danger",
        icone   = "warning",
        tuile   = "Armor",    

         
         
         
        embleme = "modernlyrp/services/rfd.png",

         
         
        rayon      = "SM",
        majuscules = true,
        filigrane  = 12,


        mots = {
            effectif = "Garde",
            membre   = "pompier",
            membres  = "pompiers",
            garde    = "de garde",
            echelle  = "Échelle des grades",
            vide     = "Aucun pompier de garde actuellement.",
        },
    })

    MRP.Service.Declarer("EMS", {
        nom     = "Emergency Medical Services",
        court   = "EMS",
        ordre   = 20,

         
         
         
         
         
         
         
        degrade = "Success",
        accent  = "Success",
        icone   = "medkit",
        tuile   = "Aurora",   

        embleme = "modernlyrp/services/ems.png",

         
         
         
         
        rayon      = "XL",
        majuscules = false,
        filigrane  = 15,


        mots = {
            effectif = "Équipe de garde",
            membre   = "soignant",
            membres  = "soignants",
            garde    = "de garde",
            echelle  = "Échelle des qualifications",
            vide     = "Aucun soignant de garde actuellement.",
        },
    })

     
     
     
    MRP.Service.Declarer("MAIRIE", {
        nom     = "Mairie de Rockford",
        court   = "Mairie",
        ordre   = 40,

        degrade = "Bronze",
        accent  = "Primary",
        icone   = "flag",
        tuile   = "Armor",    

        rayon      = "MD",
        majuscules = true,
        filigrane  = 12,


        mots = {
            effectif = "Garde rapprochée",
            membre   = "garde",
            membres  = "gardes",
            garde    = "en service",
            echelle  = "Échelle des grades",
            vide     = "Aucun garde en service actuellement.",
        },
    })

    













    MRP.Service.Declarer("GARAGE", {
        nom     = "Rockford Auto Repair",
        court   = "Atelier",
        ordre   = 40,

        hierarchie = false,

         
         
         
         
        degrade = "Steel",
        accent  = "TextSoft",
        icone   = "tool",
        tuile   = "Armor",

        rayon      = "MD",
        majuscules = false,
        filigrane  = 12,


        mots = {
            fenetre  = "Atelier",
            effectif = "Équipe de l'atelier",
            membre   = "mécanicien",
            membres  = "mécaniciens",
            garde    = "à l'atelier",
            vide     = "Aucun mécanicien à l'atelier actuellement.",
        },
    })

    MRP.Service.Declarer("CUISINE", {
        nom     = "Rockford Kitchen",
        court   = "Cuisine",
        ordre   = 50,

        hierarchie = false,

         
         
         
        degrade = "Brand",
        accent  = "Primary",
        icone   = "food",
        tuile   = "Hunger",

        rayon      = "XL",
        majuscules = false,
        filigrane  = 12,


        mots = {
            fenetre  = "Cuisine",
            effectif = "Brigade",
            membre   = "cuisinier",
            membres  = "cuisiniers",
            garde    = "en cuisine",
            vide     = "Aucun cuisinier en cuisine actuellement.",
        },
    })
end








if MRP and MRP.Service then
    local parCommande, source = {}, nil

    function MRP.Service.Resoudre(cmd)
        local rows = MRP.Settings and MRP.Settings.Get and MRP.Settings.Get("mrp_rpd", "services")
        if not istable(rows) then rows = nil end

        if rows ~= source or next(parCommande) == nil then
            source, parCommande = rows, {}

            if rows then
                for _, r in ipairs(rows) do
                    if istable(r) and isstring(r.key) and isstring(r.service) then parCommande[string.lower(r.key)] = r.service end
                end
            else
                for _, s in ipairs(MRP_RPD.ServicesDepart) do parCommande[s[1]] = s[2] end
            end
        end

        return parCommande[cmd]
    end
end








function MRP_RPD.Service(equipe)
    local def = MRP and MRP.Service and MRP.Service.De(equipe)

    return def and def.id or nil
end







function MRP_RPD.RoleUnique(equipe)
    local def = MRP and MRP.Service and MRP.Service.De(equipe)

    return def ~= nil and def.hierarchie == false
end







local REPLIS = {
    commande = "rpd", raison_obligatoire = true, raison_min = 4,
    delai = 1.5, retrogradation = true, afficher_temps = true,
    effectif = true, effectif_ref = 0, effectif_lieu = "quartier_distance",
    effectif_renvoi = true, effectif_indicatif = true,
}

function MRP_RPD.Reglage(cle)
    if MRP and MRP.Settings and MRP.Settings.Get then
        local v = MRP.Settings.Get("mrp_rpd", cle)
        if v ~= nil then return v end
    end

    return REPLIS[cle]
end







function MRP_RPD.Duree(s)
    s = math.max(0, math.floor(tonumber(s) or 0))

    local h, m = math.floor(s / 3600), math.floor((s % 3600) / 60)

    if h > 0 then return string.format("%d h %02d", h, m) end
    if m > 0 then return string.format("%d min", m) end

    return "moins d'une minute"
end

