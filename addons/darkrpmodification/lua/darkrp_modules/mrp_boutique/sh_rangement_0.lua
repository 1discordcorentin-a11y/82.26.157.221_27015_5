-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/mrp_boutique/sh_rangement.lua









































MRP = MRP or {}
MRP.Boutique = MRP.Boutique or {}

local B = MRP.Boutique





























MRP.Jobs = MRP.Jobs or {}

local FORCES = "police, motard, acu, swat, commandantswat, chief, legiste"

B.Droits = {
    imprimer = {
        key = "droit_imprimer_exclus", defaut = "mrp_staff", ordre = 1,
        label = "Ne peuvent pas acheter d'imprimantes",
        aide = "Les autres métiers achètent et gardent leurs imprimantes, forces de l'ordre et maire compris.",
    },
    illegal = {
        key = "droit_illegal_exclus", defaut = FORCES .. ", mayor, mrp_staff", ordre = 2,
        label = "Ne font pas d'illégal",
        aide = "Drogue, matériel illégal, receleur, kidnapping, organisations, atelier d'armes et tabac du hangar. "
            .. "Les autres métiers y ont droit.",
    },
    braquer = {
        key = "droit_braquer_exclus", defaut = FORCES .. ", mayor, medic, chefems, pompier, chefrfd, mrp_staff", ordre = 3,
        label = "Ne braquent pas",
        aide = "Commerces, armurerie, banque, bijouterie, casino, fourgons. Les autres métiers peuvent braquer.",
    },
    police = {
        key = "droit_police_inclus", inclus = true, defaut = "police, motard, acu, swat, commandantswat, chief", ordre = 4,
        label = "Comptent comme policiers en service",
        aide = "Le minimum de policiers en ville qu'un braquage, le receleur ou un crochetage demande, chacun avec son "
            .. "propre nombre. Les autres métiers ne comptent pas.",
    },
    garder_metier = {
        key = "droit_mort_garde", inclus = true, defaut = "", ordre = 5,
        label = "Gardent leur métier à la mort",
        aide = "Les autres redeviennent Citoyen à la réapparition qui suit leur mort (le Staff et le métier de spawn "
            .. "ne changent jamais).",
    },
}

local function declarerDroits()
    local S = MRP.Settings
    if not S or not S.Register then return end

    if S.Addon then S.Addon("mrp_metiers", "Métiers", nil, "briefcase") end
    if S.Section then
        S.Section("mrp_metiers", "droits", "Droits des métiers",
            "Qui imprime, qui fait de l'illégal, qui braque, qui compte comme policier, qui garde son métier à la mort : "
            .. "une seule grille, lue par le F4 et par tous les addons. Changer de métier ne détruit rien : ce que le "
            .. "nouveau métier n'a pas le droit d'avoir est mis de côté et revient quand on reprend un métier qui y a droit.")
    end

    local liste = {}
    for _, d in pairs(B.Droits) do liste[#liste + 1] = d end
    table.sort(liste, function(a, b) return a.ordre < b.ordre end)

    for _, d in ipairs(liste) do
        S.Register("mrp_metiers", { key = d.key, type = "jobs", default = d.defaut, maxlen = 600, label = d.label, help = d.aide })
    end

     
     
    S.Register("mrp_metiers", { key = "police_vivants", type = "bool", default = true,
        label = "Policiers morts : ne comptent pas",
        help = "Un policier mort n'est pas compté dans le minimum de police d'un braquage, du receleur ou d'un crochetage." })
    S.Register("mrp_metiers", { key = "police_en_service", type = "bool", default = false,
        label = "Seulement les policiers en service",
        help = "Un policier qui n'a pas pris son service (tenue d'opération à l'armoire) ne compte pas. "
            .. "Sans case cochée, tout policier compte." })
end

declarerDroits()
hook.Add("Initialize", "mrp_boutique.droits", declarerDroits)
hook.Add("DarkRPFinishedLoading", "mrp_boutique.droits", declarerDroits)

local function dansLaListe(d, cmd)
    local S = MRP.Settings
    local liste = S and S.Get and S.Get("mrp_metiers", d.key)
    if liste == nil then liste = d.defaut end

    for c in string.gmatch(tostring(liste), "[^,%s]+") do
        if c == cmd then return true end
    end

    return false
end

 
function MRP.Jobs.MetierPeut(cmd, droit)
    local d = B.Droits[droit]
    if not d or not isstring(cmd) then return true end

    local liste = dansLaListe(d, cmd)
    if d.inclus then return liste end
    return not liste
end

 
 
 
function MRP.Jobs.Peut(ply, droit)
    local d = B.Droits[droit]
    if not d or not IsValid(ply) then return d == nil end

    local job = ply.getJobTable and ply:getJobTable()
    local cmd = job and job.command
    if not cmd then return not d.inclus end

    return MRP.Jobs.MetierPeut(cmd, droit)
end

local function reglage(cle, defaut)
    local S = MRP.Settings
    local v = S and S.Get and S.Get("mrp_metiers", cle)
    if v == nil then return defaut end
    return v == true
end

 
 
function MRP.Jobs.CompteCommePolicier(ply)
    if not IsValid(ply) or not MRP.Jobs.Peut(ply, "police") then return false end
    if reglage("police_vivants", true) and not ply:Alive() then return false end
    if reglage("police_en_service", false) and hook.Run("MRP.Service.EnService", ply) == false then return false end

    return true
end

 
 
function MRP.Jobs.PoliciersEnService(sauf)
    local n = 0

    for _, p in player.Iterator() do
        if p ~= sauf and MRP.Jobs.CompteCommePolicier(p) then n = n + 1 end
    end

    return n
end

local function droit(nom)
    return function(ply) return MRP.Jobs.Peut(ply, nom) end
end

B.Categories = {
    ["Commerce"]          = {},
    ["Sécurité"]          = {},
    ["Vidéosurveillance"] = {},
    ["Santé"]             = {},
    ["Communication"]     = {},

    ["Bûcheron"]          = { metiers = { "bucheron" }, refus = "Réservé au bûcheron." },
     

     
     
    ["Imprimantes"]       = { metiers = droit("imprimer"), illegal = true, refus = "Votre métier ne peut pas acheter d'imprimante." },
    ["Cannabis"]          = { metiers = droit("illegal"), illegal = true, refus = "Ce matériel ne se trouve pas dans votre milieu." },
    ["Méthamphétamine"]   = { metiers = droit("illegal"), illegal = true, refus = "Ce matériel ne se trouve pas dans votre milieu." },
    ["Fentanyl"]          = { metiers = droit("illegal"), illegal = true, refus = "Ce matériel ne se trouve pas dans votre milieu." },
    ["Matériel illégal"]  = { metiers = droit("illegal"), illegal = true, refus = "Ce matériel ne se trouve pas dans votre milieu." },
}




















B.Entites = {
     
    buyterminal          = { categorie = "Commerce" },   

     
     

     
    buydronejammer       = { categorie = "Matériel illégal" },   

     
    tipjar               = { retirer = true },   
    buytbfycomputer      = { retirer = true },   
     
     
     
    buymine              = { retirer = true },
    buyfondoir           = { retirer = true },
    buypanierraffinage   = { retirer = true },
    buycaissegravier     = { retirer = true },
    buycaissestockage    = { retirer = true },
}

B.Armes = {
     
     
     
     
     
    mrp_bank_hacktool = { retirer = true },
    weapon_mrp_scanner = { retirer = true },
     
     
    weapon_r_restrains = { retirer = true },
}

 
B.CargaisonsRetirees = {}

B.Munitions = {
     
     
    stungun = { retirer = true },
}





local function categorieExiste(kind, nom)
    for _, c in ipairs(DarkRP.getCategories()[kind] or {}) do
        if c.name == nom then return true end
    end

    return false
end

local function deplacer(item, kinds, nom)
    if item.category == nom then return end

    for _, kind in ipairs(kinds) do
        if not categorieExiste(kind, nom) then
            MsgC(Color(255, 160, 0), "[ModernlyRP] boutique : catégorie « " .. nom .. " » (" .. kind .. ") absente.\n")
            return
        end
    end

     
     
     
     
    for _, kind in ipairs(kinds) do
        DarkRP.removeFromCategory(item, kind)
    end

    for _, kind in ipairs(kinds) do
        DarkRP.addToCategory(item, kind, nom)
    end
end

local function kindsArme(item)
    local kinds = { "weapons" }
    if not item.noship then kinds[2] = "shipments" end
    return kinds
end

function B.Ranger()
    if not DarkRPEntities or not DarkRP.getCategories then return end

     
    for i, item in pairs(DarkRPEntities) do
        local regle = istable(item) and B.Entites[item.cmd]

        if regle then
            if regle.retirer then
                DarkRP.removeEntity(i)
            else
                if regle.nom then item.name = regle.nom end
                if regle.prix then item.price = regle.prix end
                if regle.max then item.max = regle.max end
                if regle.categorie then deplacer(item, { "entities" }, regle.categorie) end
                item.mrpBoutique = regle
            end
        end
    end

    for i, item in pairs(CustomShipments or {}) do
        if not istable(item) then continue end

        if B.CargaisonsRetirees[item.name] then
            DarkRP.removeShipment(i)
            continue
        end

        local regle = B.Armes[item.entity]

        if regle and regle.retirer then
            DarkRP.removeShipment(i)
        elseif regle then
            if regle.nom then item.name = regle.nom end

            if regle.prix then
                item.separate = true
                item.seperate = true
                item.pricesep = regle.prix
            end

             
             
            if regle.ouvert then item.allowed = {} end
            if regle.categorie then deplacer(item, kindsArme(item), regle.categorie) end
            item.mrpBoutique = regle
        end
    end

    for _, ammo in pairs(GAMEMODE and GAMEMODE.AmmoTypes or {}) do
        local regle = istable(ammo) and B.Munitions[ammo.ammoType]

         
         
         
        if regle then
            if regle.nom then ammo.name = regle.nom end
            if regle.prix then ammo.price = regle.prix end
            if regle.categorie then deplacer(ammo, { "ammo" }, regle.categorie) end
            ammo.mrpBoutique = regle
        end
    end

    if CLIENT and DarkRP.getF4MenuPanel and IsValid(DarkRP.getF4MenuPanel()) then
        DarkRP.getF4MenuPanel():Remove()
    end
end





local function commande(ply)
    local job = ply.getJobTable and ply:getJobTable()
    return job and job.command
end

local function autorise(ply, metiers)
    if metiers == nil then return true end
    if isfunction(metiers) then return metiers(ply) == true end

    local cmd = commande(ply)
    return cmd ~= nil and table.HasValue(metiers, cmd)
end

 
function B.Autorise(ply, item)
    if not IsValid(ply) or not istable(item) then return true end

    local cat = B.Categories[item.category]
    local regle = item.mrpBoutique

    if regle and regle.retirer then return false, "Plus en vente." end
    local metiers = regle and regle.metiers

    if metiers == nil and cat then metiers = cat.metiers end
    if autorise(ply, metiers) then return true end

    return false, cat and cat.refus or "Réservé à un autre métier."
end

local function verifier(ply, item)
    local ok, refus = B.Autorise(ply, item)

     
    if not ok then return false, true, refus end
end

hook.Add("canBuyCustomEntity", "mrp_boutique.metiers", verifier)
hook.Add("canBuyPistol", "mrp_boutique.metiers", verifier)
hook.Add("canBuyShipment", "mrp_boutique.metiers", verifier)
hook.Add("canBuyAmmo", "mrp_boutique.metiers", verifier)





local function planifier()
    for _, delai in ipairs({ 0, 2, 7, 12 }) do
        timer.Simple(delai, B.Ranger)
    end
end

hook.Add("loadCustomDarkRPItems", "mrp_boutique.rangement", planifier)
hook.Add("InitPostEntity", "mrp_boutique.rangement", planifier)

 
if GAMEMODE and DarkRPEntities and #DarkRP.getCategories().entities > 0 then
    planifier()
end

