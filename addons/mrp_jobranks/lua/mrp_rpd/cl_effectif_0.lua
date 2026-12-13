-- oink.industries
-- lua source: addons/mrp_jobranks/lua/mrp_rpd/cl_effectif.lua















MRP_RPD = MRP_RPD or {}

local GESTE_RENVOI, GESTE_INDICATIF = 1, 2

local function court(texte, taille)
    texte = tostring(texte or "")
    if utf8.len(texte) == nil or utf8.len(texte) <= taille then return texte end

    local fin = utf8.offset(texte, taille) or (#texte + 1)

    return string.sub(texte, 1, fin - 1) .. "."
end

local function envoyerGeste(geste, uid, texte)
    net.Start("mrp_rpd.Geste")
        net.WriteUInt(geste, 4)
        net.WriteUInt(uid, 16)
        MRP.Net.WriteString(texte or "", MRP_RPD.RaisonMax)
    net.SendToServer()
end

 
local function pastille(l)
    if l.etatTexte then
        return l.etatTexte, (l.etat == "absent") and MRP.Color.Warning or MRP.Color.Danger
    end

    if l.service == true then
        return (l.indicatif ~= "" and court(l.indicatif, 12)) or "En service", MRP.Color.Success
    end

    if l.service == false then return "Hors service", nil end

    return l.prefixe or court(l.grade or "", 12), nil
end

 
local function fait(parent, cle, valeur, couleur)
    local ligne = vgui.Create("Panel", parent)
    ligne:Dock(TOP)
    ligne:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)

    local k = vgui.Create("MRPLabel", ligne)
    k:Dock(LEFT)
    k:SetWide(MRP.S(150))
    k:SetRole("Small")
    k:SetColor(MRP.Color.TextMuted)
    k:SetText(cle)

    local v = vgui.Create("MRPLabel", ligne)
    v:Dock(FILL)
    v:SetRole("Body")
    v:SetText(valeur)
    if couleur then v:SetColor(couleur) end

    ligne:SetTall(MRP.S(28))

    return ligne
end

local function construireFiche(parent, donnees, th, l, ouvrirGrade)
    parent:Clear()

    if not l then
        local vide = vgui.Create("MRPEmptyState", parent)
        vide:Dock(FILL)
        vide:SetIcon(th.icone)
        vide:SetTitle("Aucune sélection")
        vide:SetDescription("Choisissez quelqu'un dans la liste de gauche pour voir où il en est.")

        return
    end

     
    local entete = vgui.Create("MRPPanel", parent)
    entete:Dock(TOP)
    entete:SetTall(MRP.S(62))
    entete:SetVariant("elevated")
    entete:SetRadius(th.rayon)
    entete:SetPadding(MRP.S(MRP.Space.XS))

    local portrait = vgui.Create("MRPAvatar", entete)
    portrait:Dock(LEFT)
    portrait:SetWide(MRP.S(44))
    portrait:SetRingColor(th.accent)

    local cible = Player(l.uid)
    if IsValid(cible) then portrait:SetPlayer(cible) elseif l.steamid then portrait:SetSteamID(l.steamid) end

    local identite = vgui.Create("MRPPanel", entete)
    identite:Dock(FILL)
    identite:DockMargin(MRP.S(MRP.Space.SM), 0, 0, 0)
    identite:SetVariant("ghost")

    local nom = vgui.Create("MRPLabel", identite)
    nom:Dock(TOP)
    nom:SetRole("H3")
    nom:SetText(l.nom .. (l.moi and "  (vous)" or ""))
    nom:SetAutoHeight(true)

    local grade = vgui.Create("MRPLabel", identite)
    grade:Dock(TOP)
    grade:DockMargin(0, MRP.S(MRP.Space.XXS), 0, 0)
    grade:SetRole("Small")
    grade:SetColor(th.accent)
    grade:SetText(l.metier .. ((l.grade and l.grade ~= "" and l.grade ~= l.metier)
        and ("     " .. l.grade .. (l.prefixe and (" (" .. l.prefixe .. ")") or "")) or ""))
    grade:SetAutoHeight(true)

     
     
    local function bouton(label, icone, variante, clic)
        local b = vgui.Create("MRPButton", parent)
        b:Dock(BOTTOM)
        b:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
        b:SetVariant(variante)
        b:SetIcon(icone)
        b:SetLabel(label)
        b:SetFullWidth(true)
        b.DoClick = clic

        return b
    end

    local gestes = 0

    if l.peutRenvoyer then
        gestes = gestes + 1

        bouton("Renvoyer du service", "logout", "danger", function()
            local r = donnees.reglages or {}

            MRP.Prompt("Renvoyer " .. l.nom .. " du service",
                "Fin de sa prise de service : ses armes prêtées sont rendues, son métier ne change pas. Le motif est noté au journal.",
                function(motif)
                    envoyerGeste(GESTE_RENVOI, l.uid, string.Trim(tostring(motif or "")))
                end, {
                    placeholder = r.raison_obligatoire
                        and ("Motif (" .. (r.raison_min or 4) .. " caractères minimum)") or "Motif (facultatif)",
                    allowEmpty = not r.raison_obligatoire,
                    confirmLabel = "Renvoyer",
                })
        end)
    end

    if l.peutIndicatif then
        gestes = gestes + 1

        bouton(l.indicatif ~= "" and "Changer l'indicatif" or "Donner un indicatif", "flag", "secondary", function()
            MRP.Prompt("Indicatif de " .. l.nom,
                "Un indicatif court (« Adam-12 »), 16 caractères au plus. Il reste jusqu'à son changement de métier. Laisser vide pour le retirer.",
                function(txt)
                    envoyerGeste(GESTE_INDICATIF, l.uid, string.Trim(tostring(txt or "")))
                end, {
                    placeholder = "Adam-12",
                    default = l.indicatif ~= "" and l.indicatif or nil,
                    allowEmpty = true,
                    confirmLabel = "Valider",
                })
        end)
    end

    if l.peutGrade and ouvrirGrade then
        gestes = gestes + 1

        bouton("Promouvoir ou rétrograder", "star", "secondary", function() ouvrirGrade(l.uid) end)
    end

    if gestes == 0 and not l.moi then
        local rien = vgui.Create("MRPPlaceholder", parent)
        rien:Dock(BOTTOM)
        rien:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
        rien:SetIcon("lock")
        rien:SetTitle("Consultation")
        rien:SetText("Votre grade ne vous donne pas autorité sur cette personne")
    end

     
    local faits = vgui.Create("Panel", parent)
    faits:Dock(FILL)
    faits:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)

    if l.matricule then fait(faits, "Matricule", tostring(l.matricule)) end

    fait(faits, "Indicatif", l.indicatif ~= "" and l.indicatif or "Aucun")

    if l.service == true then
        fait(faits, "Service", l.depuis and ("En service depuis " .. MRP_RPD.Duree(l.depuis)) or "En service",
            MRP.Color.Success)
    elseif l.service == false then
        fait(faits, "Service", "Hors service", MRP.Color.TextMuted)
    end

    if l.etatTexte then
        fait(faits, "État", l.etatTexte, l.etat == "absent" and MRP.Color.Warning or MRP.Color.Danger)
    end

    if l.lieu then fait(faits, "Position", l.lieu) end
end




function MRP_RPD.ConstruireEffectif(corps, donnees, th, ouvrirGrade)
    local eff = donnees.effectif or {}
    local lignes = istable(eff.lignes) and eff.lignes or {}

    local gauche = vgui.Create("MRPPanel", corps)
    gauche:Dock(LEFT)
    gauche:SetWide(MRP.S(300))
    gauche:SetVariant("sunken")
    gauche:SetRadius(th.rayon)
    gauche:SetPadding(MRP.S(MRP.Space.SM))

    local droite = vgui.Create("MRPPanel", corps)
    droite:Dock(FILL)
    droite:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
    droite:SetVariant("surface")
    droite:SetRadius(th.rayon)
    droite:SetPadding(MRP.S(MRP.Space.MD))

    MRP.Service.Filigrane(droite, th, 6)

     
    local enService = 0
    for _, l in ipairs(lignes) do if l.service == true then enService = enService + 1 end end

    local rafraichir = vgui.Create("MRPButton", gauche)
    rafraichir:Dock(TOP)
    rafraichir:SetVariant("ghost")
    rafraichir:SetIcon("refresh")
    rafraichir:SetLabel(("%d en service sur %d"):format(enService, #lignes))
    rafraichir:SetFullWidth(true)
    rafraichir.DoClick = function()
        rafraichir:SetLoading(true)
        MRP_RPD.Demander()
    end

    if #lignes == 0 then
        local vide = vgui.Create("MRPEmptyState", gauche)
        vide:Dock(FILL)
        vide:SetIcon(th.icone)
        vide:SetTitle("Personne de connecté")
        vide:SetDescription(MRP.Service.Mot(th.def, "vide", "Aucun membre connecté."))

        construireFiche(droite, donnees, th, nil)

        return
    end

    local recherche = vgui.Create("MRPSearch", gauche)
    recherche:Dock(TOP)
    recherche:DockMargin(0, MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.SM))
    recherche:SetPlaceholder("Nom, indicatif, matricule...")

    local defilement = vgui.Create("MRPScrollPanel", gauche)
    defilement:Dock(FILL)
    defilement:SetItemSpacing(MRP.S(MRP.Space.SM))

     
    local parUnite, ordre = {}, {}

    for _, l in ipairs(lignes) do
        if not parUnite[l.metier] then
            parUnite[l.metier] = {}
            ordre[#ordre + 1] = l.metier
        end

        table.insert(parUnite[l.metier], l)
    end

    table.sort(ordre)

    local items = {}

    local function selectionner(l)
        for _, it in ipairs(items) do it.panel:SetSelected(it.uid == l.uid) end

         
         
        MRP_RPD.EffectifRetenu = l.uid

        construireFiche(droite, donnees, th, l, ouvrirGrade)
    end

    for _, unite in ipairs(ordre) do
        local liste = parUnite[unite]

         
        table.sort(liste, function(a, b)
            local sa, sb = a.service == true, b.service == true
            if sa ~= sb then return sa end
            if (a.rang or 0) ~= (b.rang or 0) then return (a.rang or 0) > (b.rang or 0) end

            return a.nom < b.nom
        end)

        local cat = defilement:Add("MRPCategory")
        cat:Dock(TOP)
        cat:SetTitle(unite)
        cat:SetCount(#liste)
        cat:SetIcon(th.icone)
        cat:SetAccent(th.accent)
        cat:SetExpanded(true)

        local colonne = cat:Add("MRPColumn")
        colonne:SetGap(MRP.Space.XS)

        for _, l in ipairs(liste) do
            local ligne = colonne:Add("MRPListItem")
            ligne:SetTall(MRP.S(52))
            ligne:SetRadius(th.rayon)
            ligne:SetLabel(court(l.nom, 18))
            ligne:SetIcon(l.moi and "star" or "user")

            local texte, couleur = pastille(l)
            ligne:SetMeta(texte)
            if couleur then ligne:SetMetaColor(couleur) end
            if l.service == false and not l.etatTexte then ligne:SetMuted(true) end

            ligne.DoClick = function() selectionner(l) end

            items[#items + 1] = {
                panel = ligne, uid = l.uid,
                cherche = string.lower(l.nom .. " " .. (l.indicatif or "") .. " " .. tostring(l.matricule or "")),
            }
        end
    end

    recherche.OnChange = function(self)
        local q = string.lower(string.Trim(self:GetValue() or ""))

        for _, it in ipairs(items) do
            it.panel:SetVisible(q == "" or string.find(it.cherche, q, 1, true) ~= nil)
        end

        defilement:InvalidateLayout(true)
    end

     
    local retenu = MRP_RPD.EffectifRetenu

    for _, l in ipairs(lignes) do
        if retenu and l.uid == retenu then
            selectionner(l)

            return
        end
    end

    construireFiche(droite, donnees, th, nil)
end

