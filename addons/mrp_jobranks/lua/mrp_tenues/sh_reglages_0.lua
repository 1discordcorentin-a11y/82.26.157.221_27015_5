-- oink.industries
-- lua source: addons/mrp_jobranks/lua/mrp_tenues/sh_reglages.lua


























MRP_Tenues = MRP_Tenues or {}

local C = MRP_Tenues
local ID = "mrp_tenues"

 
 
 

C.Types = {
     
     
     
    { value = "patrouille", label = "Uniforme de patrouille" },
    { value = "swat", label = "Tenue du S.W.A.T." },
    { value = "civil", label = "En civil (prise de service seule)" },
}

 
C.Galons = {
    { value = "cadet", label = "Cadet : barrette grise" },
    { value = "officer", label = "Officer : 1 chevron" },
    { value = "senior", label = "Senior Officer : 1 chevron et un arc" },
    { value = "corporal", label = "Corporal : 2 chevrons" },
    { value = "sergeant", label = "Sergeant I : 3 chevrons" },
    { value = "sergeant2", label = "Sergeant II : 3 chevrons et un arc" },
    { value = "sergeant3", label = "Sergeant III : 3 chevrons et 2 arcs" },
    { value = "lieutenant", label = "Lieutenant : 1 barre" },
    { value = "captain", label = "Captain : 2 barres" },
    { value = "commander", label = "Commander : 1 étoile" },
    { value = "chief", label = "Chief of Police : 4 étoiles" },
}

 
 
 
 
 
C.AgentGalons = {
    cadet = { long = "", court = "", plaque = "officier1-3", kepi = "kepi_off" },
    officer = { long = "officierii", court = "officierii_1", plaque = "officier1-3", kepi = "kepi_off" },
    senior = { long = "officieriii", court = "officieriii_1", plaque = "officier1-3", kepi = "kepi_off" },
    corporal = { long = "officieriiis", court = "officieriiis_1", plaque = "officier1-3", kepi = "kepi_off" },
    sergeant = { long = "sergenti", court = "sergenti_1", plaque = "sgt", kepi = "kepi_sgt" },
    sergeant2 = { long = "sergentii", court = "sergentii_1", plaque = "sgt", kepi = "kepi_sgt" },
    sergeant3 = { long = "sergentii", court = "sergentii_1", plaque = "sgt", kepi = "kepi_sgt" },
    lieutenant = { long = "lieutenant", court = "lieutenant_1", plaque = "ltn", kepi = "kepi_ltn" },
    captain = { long = "capitaine", court = "capitaine_1", plaque = "cpt", kepi = "kepi_cpt" },
    commander = { long = "1etoile", court = "1etoile_1", plaque = "dc", kepi = "kepi_e1" },
    chief = { long = "4etoiles", court = "4etoiles_1", plaque = "cd", kepi = "kepi_e4" },
}

 
 
C.AgentHauts = {
    top_long = { coupe = "long", blanc = "top_long3" },
    top_short = { coupe = "court" },
    top_long_cere = { coupe = "court", blanc = "top_long_cere3" },
}

 
 
 
C.AgentVirtuelles = {
    kepi = function(g) return { head = g.kepi } end,
    riot = function() return { head = "", riot = "riot" } end,
    riot2 = function() return { head = "", riot = "riot2" } end,
}

 
 
 
function C.AgentTraduction(galon, chemise)
    local g = C.AgentGalons[galon] or C.AgentGalons.cadet
    local pose = {}

    for sous, h in pairs(C.AgentHauts) do
        local manche = h.coupe == "long" and "ranks2" or "ranks"
        pose[sous] = { top = chemise == "blanc" and h.blanc or sous, [manche] = g[h.coupe],
            [manche == "ranks2" and "ranks" or "ranks2"] = "" }
    end

    for sous, f in pairs(C.AgentVirtuelles) do pose[sous] = f(g) end

    return { fixes = { plate = g.plaque }, pose = pose, haut = "top_long" }
end

 
function C.AgentElements(trad, elements)
    local out = {}
    for k, v in pairs(trad.fixes) do out[k] = v end

     
    local haut = elements.top or trad.haut
    for k, v in pairs(trad.pose[haut] or trad.pose[trad.haut]) do out[k] = v end

    for groupe, sous in pairs(elements) do
        if groupe ~= "top" then
            local p = trad.pose[sous]
            if p then
                for k, v in pairs(p) do out[k] = v end
            else
                out[groupe] = sous
            end
        end
    end

    return out
end

C.Chemises = { { value = "bleu", label = "Bleue" }, { value = "blanc", label = "Blanche" } }
C.Metaux = { { value = "argent", label = "Argent" }, { value = "or", label = "Or" } }

 
C.Insignes = {
    { value = "trainee", label = "Trainee" },
    { value = "operator", label = "Operator" },
    { value = "senior", label = "Senior Operator" },
    { value = "specialist", label = "Specialist" },
    { value = "element", label = "Element Leader" },
    { value = "assistant", label = "Assistant Team Leader" },
    { value = "leader", label = "Team Leader" },
    { value = "commander", label = "Commander" },
}

 
 
 
 
 
 
C.Catalogue = {
    patrouille = {
        { groupe = "headgear", libelle = "Coiffe", vide = true, pieces = {
            { "pig_cap", "Casquette", "", true }, { "pig_hat_defiled", "Casquette à visière", "104", true },
            { "helmet", "Casque", "105" },
            { "helmet2_up", "Casque anti-émeute, visière relevée", "105" },
            { "helmet2_down", "Casque anti-émeute, visière baissée", "105" } } },
        { groupe = "armour", libelle = "Gilet pare-balles", vide = true, pieces = {
            { "armor", "Gilet pare-balles", "102" } } },
        { groupe = "belt", libelle = "Ceinturon", vide = true, pieces = {
            { "belt", "Ceinturon armé", "" }, { "belt_unarmed", "Ceinturon sans arme", "" } } },
        { groupe = "shades", libelle = "Lunettes de soleil", vide = true, pieces = {
            { "pig_shades1", "Lunettes de soleil", "", true }, { "pig_shades2", "Lunettes aviateur", "", true },
            { "pig_shades3", "Lunettes enveloppantes", "", true } } },
        { groupe = "mask", libelle = "Masque", vide = true, pieces = {
            { "hospital_mask", "Masque chirurgical", "" } } },
    },
     
    agent = {
        { groupe = "head", libelle = "Coiffe", vide = true, pieces = {
            { "kepi", "Casquette à visière", "", true }, { "casquette", "Casquette", "", true },
            { "helmet_3", "Casque", "105" },
            { "riot", "Casque anti-émeute, visière baissée", "105" },
            { "riot2", "Casque anti-émeute, visière relevée", "105" } } },
        { groupe = "top", libelle = "Chemise", vide = false, pieces = {
            { "top_long", "Manches longues", "", true }, { "top_short", "Manches courtes", "", true },
            { "top_long_cere", "Chemise et cravate", "", true } } },
        { groupe = "armor_police", libelle = "Gilet pare-balles", vide = true, pieces = {
            { "vest1", "Gilet pare-balles", "102" }, { "vest4", "Gilet tactique", "102" },
            { "armor_police1", "Gilet d'intervention", "105" } } },
        { groupe = "belt", libelle = "Ceinturon", vide = true, pieces = {
            { "belt_1", "Ceinturon", "" }, { "belt3", "Ceinturon tactique", "" } } },
        { groupe = "holster", libelle = "Holster", vide = true, pieces = {
            { "gun", "Holster de ceinture", "" }, { "holster", "Holster de cuisse", "" } } },
        { groupe = "radio", libelle = "Radio", vide = true, pieces = {
            { "radio", "Radio d'épaule", "" } } },
        { groupe = "axon", libelle = "Caméra-piéton", vide = true, pieces = {
            { "axon", "Caméra-piéton", "" }, { "axon_1", "Caméra-piéton, sur la poche", "" } } },
        { groupe = "hands", libelle = "Gants", vide = false, pieces = {
            { "hand_01", "Mains nues", "", true }, { "gloves_black_black", "Gants noirs", "", true } } },
    },
    swat = {
        { groupe = "hat", libelle = "Coiffe", vide = true, pieces = {
            { "swat_helmet", "Casque balistique", "" }, { "patrol_cap", "Casquette SWAT", "", true },
            { "swat_fleece", "Bonnet polaire", "" } } },
        { groupe = "head balaclava", libelle = "Cagoule", vide = true, pieces = {
            { "head_balaclava_1", "Cagoule", "" }, { "head_balaclava_2", "Cagoule à aération", "604" } } },
        { groupe = "visors", libelle = "Visière et lunettes", vide = true, pieces = {
            { "swat_visor_up", "Visière relevée", "602" }, { "swat_visor_down", "Visière baissée", "602" },
            { "swat_goggles_up", "Lunettes balistiques relevées", "604" },
            { "swat_goggles_down", "Lunettes balistiques baissées", "604" },
            { "swat_goggles_up_cover", "Lunettes avec cache", "604" } } },
        { groupe = "glasses", libelle = "Lunettes de soleil", vide = true, pieces = {
            { "swat_glasses", "Lunettes de soleil", "", true } } },
        { groupe = "hat extras 1", libelle = "Casque audio", vide = true, pieces = {
            { "swat_headset_1", "Casque audio", "602" }, { "swat_headset_1_mic", "Casque audio et micro", "603" },
            { "swat_headset_2", "Casque d'équipe", "605" }, { "swat_headset_2_mic", "Casque d'équipe et micro", "605" },
            { "swat_headset_3", "Radio de commandement", "607" },
            { "swat_headset_3_mic", "Radio de commandement et micro", "607" } } },
        { groupe = "hat extras 2", libelle = "Équipement de casque", vide = true, pieces = {
            { "swat_helmet_gear_1", "Balise et batterie", "603" }, { "swat_helmet_gear_2", "Balise et lampe", "605" } } },
        { groupe = "upperbody 1", libelle = "Haut", vide = false, pieces = {
            { "swat_shirt_1", "Chemise de combat", "" }, { "swat_shirt_2", "Veste de combat", "" } } },
        { groupe = "hands", libelle = "Gants", vide = false, pieces = {
            { "male_hands", "Mains nues", "" }, { "swat_gloves_1", "Gants légers", "" },
            { "swat_gloves_2", "Gants d'assaut", "603" }, { "swat_gloves_3", "Gants renforcés", "605" },
            { "swat_gloves_4", "Gants de commandement", "607" } } },
        { groupe = "vest", libelle = "Gilet pare-balles", vide = true, pieces = {
            { "swat_vest_1", "Gilet d'assaut", "" }, { "swat_vest_2", "Gilet renforcé", "606" } } },
        { groupe = "vest extras 1", libelle = "Porte-chargeurs", vide = true, pieces = {
            { "swat_vest_gear_1", "Porte-chargeurs", "602" }, { "swat_vest_gear_2", "Porte-chargeurs étendu", "604" } } },
        { groupe = "vest extras 2", libelle = "Sac", vide = true, pieces = {
            { "swat_backpack_1", "Sac de brèche", "604" }, { "swat_backpack_2", "Sac d'outils", "605" } } },
        { groupe = "belt", libelle = "Ceinturon", vide = true, pieces = {
            { "swat_belt", "Ceinturon", "" } } },
        { groupe = "tazer_slot", libelle = "Taser", vide = true, pieces = {
            { "taser_belt", "Taser", "602" } } },
        { groupe = "lowerbody", libelle = "Pantalon", vide = false, pieces = {
            { "swat_pants_1", "Pantalon de combat", "" }, { "swat_pants_2", "Pantalon de combat ajusté", "" },
            { "swat_pants_3", "Pantalon renforcé", "605" } } },
        { groupe = "lowerbody extras", libelle = "Genouillères", vide = true, pieces = {
            { "kneepads_1", "Genouillères", "602" }, { "kneepads_2", "Genouillères renforcées", "605" } } },
        { groupe = "shoes", libelle = "Chaussures", vide = false, pieces = {
            { "swat_shoes_1", "Rangers", "" }, { "swat_shoes_2", "Rangers d'assaut", "" } } },
    },
}

 
C.Armoires = { "patrouille", "agent", "swat" }
C.NomArmoire = { patrouille = "Patrouille", agent = "Agent du R.P.D.", swat = "S.W.A.T." }

 
C.PieceParCle = {}
for tenue, groupes in pairs(C.Catalogue) do
    for _, g in ipairs(groupes) do
        for _, p in ipairs(g.pieces) do
            C.PieceParCle[tenue .. "." .. p[1]] = { tenue = tenue, groupe = g.groupe, sous = p[1], libelle = p[2], grade = p[3], service = p[4] == true }
        end
    end
end

 
 
 

C.MetiersDepart = {
    { key = "police", tenue = "patrouille" },
    { key = "motard", tenue = "patrouille" },    
    { key = "chief", tenue = "patrouille", tout = true },
    { key = "swat", tenue = "swat" },
    { key = "commandantswat", tenue = "swat", tout = true },
    { key = "acu", tenue = "civil" },             
    { key = "gardemaire", tenue = "civil" },      
}

 
C.PatrouilleDepart = {
    { key = "101", chemise = "bleu", metal = "argent", galon = "cadet" },
    { key = "102", chemise = "bleu", metal = "argent", galon = "officer" },
    { key = "103", chemise = "bleu", metal = "argent", galon = "senior" },
    { key = "104", chemise = "bleu", metal = "argent", galon = "corporal" },
    { key = "105", chemise = "bleu", metal = "argent", galon = "sergeant" },
    { key = "106", chemise = "bleu", metal = "argent", galon = "sergeant2" },
    { key = "107", chemise = "bleu", metal = "argent", galon = "sergeant3" },
    { key = "108", chemise = "blanc", metal = "or", galon = "lieutenant" },
    { key = "109", chemise = "blanc", metal = "or", galon = "captain" },
    { key = "110", chemise = "blanc", metal = "or", galon = "commander" },
    { key = "201", chemise = "blanc", metal = "or", galon = "chief" },
}

 
C.SwatDepart = {
    { key = "601", insignes = "trainee" }, { key = "602", insignes = "operator" },
    { key = "603", insignes = "senior" }, { key = "604", insignes = "specialist" },
    { key = "605", insignes = "element" }, { key = "606", insignes = "assistant" },
    { key = "607", insignes = "leader" }, { key = "701", insignes = "commander" },
}

 
 
 

if MRP and MRP.Settings then
    MRP.Settings.Addon(ID, "Tenues du R.P.D.",
        "Quelle tenue porte chaque métier, les insignes de chaque grade et les pièces de l'armoire.", "shield")

    local function reg(def) MRP.Settings.Register(ID, def) end

    local function metiers()
        local out = {}
        for _, job in SortedPairs(RPExtraTeams or {}) do
            if isstring(job.command) then out[#out + 1] = { value = string.lower(job.command), label = job.name or job.command } end
        end
        return out
    end

     
    local function grades()
        local out = {}
        local J = MRP_JobRanks
        for _, e in ipairs(J and J.Echelles and J.Echelles() or {}) do
            for _, r in ipairs(e.rangs or {}) do
                out[#out + 1] = { value = tostring(r.uid), label = ("%s : %s"):format(e.nom or "?", r.nom or "?") }
            end
        end
        return out
    end

    local function copie(t)
        local out = {}
        for i, r in ipairs(t) do out[i] = table.Copy(r) end
        return out
    end

    MRP.Settings.Section(ID, "metiers", "Métiers")

    reg({ key = "metiers", type = "rows", default = copie(C.MetiersDepart), depart = true, maxrows = 32, maxkey = 32, lowerkey = true,
        label = "Tenue de chaque métier",
        help = "Un métier de la liste prend son service à l'armurerie et y reçoit sa tenue. En civil : il garde son personnage, "
            .. "l'armurerie ne fait qu'ouvrir et fermer le service. « Toutes les pièces » : l'armoire ne demande aucun grade "
            .. "(un métier à un seul grade).",
        addlabel = "Choisir un métier…",
        options = metiers,
        columns = {
            { key = "tenue", label = "Tenue", type = "choice", default = "patrouille", choices = C.Types },
            { key = "tout", label = "Toutes les pièces", type = "bool", default = false },
        } })

    MRP.Settings.Section(ID, "grades", "Insignes des grades",
        "Un grade sans ligne porte les insignes de celui dont il hérite, sinon ceux du grade juste en dessous.")

    reg({ key = "patrouille", type = "rows", default = copie(C.PatrouilleDepart), depart = true, maxrows = 80, maxkey = 12,
        label = "Grades de patrouille",
        help = "La chemise, le métal de l'étoile et de la casquette, et le galon de l'épaule, en service comme en opération.",
        addlabel = "Choisir un grade…",
        options = grades,
        columns = {
            { key = "chemise", label = "Chemise", type = "choice", default = "bleu", choices = C.Chemises },
            { key = "metal", label = "Métal", type = "choice", default = "argent", choices = C.Metaux },
            { key = "galon", label = "Galon", type = "choice", default = "cadet", choices = C.Galons },
        } })

    reg({ key = "swat", type = "rows", default = copie(C.SwatDepart), depart = true, maxrows = 80, maxkey = 12,
        label = "Grades du S.W.A.T.",
        help = "La planche d'insignes posée sur l'épaule droite et la poitrine du gilet.",
        addlabel = "Choisir un grade…",
        options = grades,
        columns = {
            { key = "insignes", label = "Insignes", type = "choice", default = "trainee", choices = C.Insignes },
        } })

    MRP.Settings.Section(ID, "armoire", "Armoire",
        "En opération, chacun compose sa tenue pièce par pièce parmi ce que son grade ouvre. Hors opération, seules les pièces "
            .. "cochées « Hors opération » se choisissent.")

    do
        local depart = {}
        for _, tenue in ipairs(C.Armoires) do
            for _, g in ipairs(C.Catalogue[tenue]) do
                for _, p in ipairs(g.pieces) do
                    depart[#depart + 1] = { key = tenue .. "." .. p[1], libelle = p[2], grade = p[3], service = p[4] == true, actif = true }
                end
            end
        end

        reg({ key = "pieces", type = "rows", default = depart, depart = true, maxrows = 128, maxkey = 48,
            label = "Pièces de l'armoire",
            help = "Le nom montré à l'armoire, le grade qui ouvre la pièce (vide : dès le premier grade), si elle se porte aussi "
                .. "hors opération. Coupée, une pièce disparaît de l'armoire et de la tenue de ceux qui la portaient.",
            addlabel = "Remettre une pièce…",
            options = function()
                local out = {}
                for _, tenue in ipairs(C.Armoires) do
                    local nom = C.NomArmoire[tenue] or tenue
                    for _, g in ipairs(C.Catalogue[tenue]) do
                        for _, p in ipairs(g.pieces) do
                            out[#out + 1] = { value = tenue .. "." .. p[1], label = ("%s, %s : %s"):format(nom, g.libelle, p[2]) }
                        end
                    end
                end
                return out
            end,
            seed = function(key)
                local p = C.PieceParCle[key]
                return p and { libelle = p.libelle, grade = p.grade, service = p.service, actif = true } or nil
            end,
            columns = {
                { key = "libelle", label = "Nom", type = "text", maxlen = 48, default = "Pièce" },
                { key = "grade", label = "Grade", type = "classes", kind = "grade", single = true, default = "" },
                { key = "service", label = "Hors opération", type = "bool", default = false },
                { key = "actif", label = "Active", type = "bool", default = true },
            } })
    end
end

 
 
 

local function lire(key, depart)
    local v = MRP and MRP.Settings and MRP.Settings.Get and MRP.Settings.Get(ID, key)
    return istable(v) and v or depart
end

 
local index = {}
local function parCle(key, depart)
    local rows = lire(key, depart)
    local ix = index[key]

    if not ix or ix.source ~= rows then
        ix = { source = rows, t = {} }
        for _, r in ipairs(rows) do
            if istable(r) and isstring(r.key) then ix.t[string.lower(r.key)] = r end
        end
        index[key] = ix
    end

    return ix.t
end

 
function C.MetierLigne(cmd)
    return isstring(cmd) and parCle("metiers", C.MetiersDepart)[string.lower(cmd)] or nil
end

 
function C.CommandeDe(ply)
    local job = IsValid(ply) and ply.getJobTable and ply:getJobTable()
    return job and isstring(job.command) and string.lower(job.command) or nil
end

 
function C.LigneDe(ply)
    return C.MetierLigne(C.CommandeDe(ply))
end

 
function C.GradeLigne(liste, uid)
    local depart = liste == "swat" and C.SwatDepart or C.PatrouilleDepart
    return parCle(liste, depart)[tostring(uid)]
end

 
function C.Pieces()
    local depart = {}
    return lire("pieces", nil) or (function()
        for _, tenue in ipairs(C.Armoires) do
            for _, g in ipairs(C.Catalogue[tenue]) do
                for _, p in ipairs(g.pieces) do
                    depart[#depart + 1] = { key = tenue .. "." .. p[1], libelle = p[2], grade = p[3], service = p[4] == true, actif = true }
                end
            end
        end
        return depart
    end)()
end

