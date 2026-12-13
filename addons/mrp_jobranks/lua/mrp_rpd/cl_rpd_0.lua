-- oink.industries
-- lua source: addons/mrp_jobranks/lua/mrp_rpd/cl_rpd.lua



















MRP_RPD = MRP_RPD or {}

local TOUCHE = CreateClientConVar("mrp_rpd_touche", tostring(KEY_F6), true, false,
    "Touche d'ouverture du commandement RPD. 0 pour desactiver.")

local fenetre

function MRP_RPD.Demander()
    net.Start("mrp_rpd.Ouvrir")
    net.SendToServer()
end

concommand.Add("mrp_rpd", MRP_RPD.Demander, nil, "Ouvre le commandement RPD.")

hook.Add("PlayerButtonDown", "MRP_RPD.Touche", function(ply, bouton)
    if not IsFirstTimePredicted() then return end
    if ply ~= LocalPlayer() then return end

    local touche = TOUCHE:GetInt()
    if touche <= 0 or bouton ~= touche then return end

    if gui.IsGameUIVisible() then return end
    if vgui.CursorVisible() then return end
    if IsValid(ply) and ply.IsTyping and ply:IsTyping() then return end

    MRP_RPD.Demander()
end)
















local function themeDe(donnees)
    local def = (MRP.Service.Par(donnees and donnees.service)) or MRP.Service.Defaut
    local th  = MRP.Service.Resolu(def)

    th.tuile = MRP.Grad[def.tuile] or MRP.Grad.Armor

    return th
end








local function mot(th, cle, defaut)
    return MRP.Service.Mot(th and th.def, cle, defaut)
end

local function nomGrade(ref, rang)
    return tostring(ref.noms[rang] or ("Grade " .. rang))
end

local function prefixeGrade(ref, rang)
    local p = ref.prefixes[rang]

    return (p and p ~= "") and p or nil
end







local function court(texte, taille)
    texte = tostring(texte or "")
    taille = taille or 12

    if #texte <= taille then return texte end

    return string.sub(texte, 1, taille - 1) .. "."
end






















local function construireFiche(parent, donnees, fiche)
    parent:Clear()

    local th = themeDe(donnees)

    if not fiche then
        local vide = vgui.Create("MRPEmptyState", parent)
        vide:Dock(FILL)
        vide:SetIcon(th.icone)
        vide:SetTitle("Aucune selection")
        vide:SetDescription("Choisissez quelqu'un dans la liste de gauche " ..
            (donnees.consultation and "pour voir sa fiche."
                or "pour voir sa carriere et agir dessus."))

        return
    end

    local ref = donnees.tables[fiche.tbl]
    if not ref then return end

    local pre = prefixeGrade(ref, fiche.rang)

     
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

    local cible = Player(fiche.uid)

    if IsValid(cible) then
        portrait:SetPlayer(cible)
    elseif fiche.steamid then
        portrait:SetSteamID(fiche.steamid)
    end

    local identite = vgui.Create("MRPPanel", entete)
    identite:Dock(FILL)
    identite:DockMargin(MRP.S(MRP.Space.SM), 0, 0, 0)
    identite:SetVariant("ghost")

    local nom = vgui.Create("MRPLabel", identite)
    nom:Dock(TOP)
    nom:SetRole("H3")
    nom:SetText(fiche.nom)
    nom:SetAutoHeight(true)

     
     
    local grade = vgui.Create("MRPLabel", identite)
    grade:Dock(TOP)
    grade:DockMargin(0, MRP.S(MRP.Space.XXS), 0, 0)
    grade:SetRole("Small")
     
     
    local intitule = nomGrade(ref, fiche.rang)

    grade:SetText(intitule == fiche.metier and fiche.metier
        or (fiche.metier .. "     " .. intitule .. (pre and (" (" .. pre .. ")") or "")))
    grade:SetColor(th.accent)
    grade:SetAutoHeight(true)

     
     
     
    local chiffres = vgui.Create("MRPLabel", parent)
    chiffres:Dock(TOP)
    chiffres:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
    chiffres:SetRole("Small")
    chiffres:SetColor(MRP.Color.TextMuted)
    chiffres:SetAutoHeight(true)

    local morceaux = {}

     
     
    if ref.max > 1 then
        morceaux[#morceaux + 1] = "Echelon " .. fiche.rang .. " / " .. ref.max
    end

    if ref.bonus > 0 then
        morceaux[#morceaux + 1] = "prime +" .. (ref.bonus * fiche.rang) .. " $"
    end

    local armureMax = 0

    for r = 1, ref.max do
        armureMax = math.max(armureMax, (ref.armures and ref.armures[r]) or 0)
    end

    if armureMax > 0 then
        morceaux[#morceaux + 1] = "armure " .. (ref.armures[fiche.rang] or 0) .. " pts"
    end

     
     
    if not isstring(fiche.tbl) then
        morceaux[#morceaux + 1] = MRP_RPD.Duree(fiche.temps) .. " de service"
    end

    if donnees.consultation then
        table.insert(morceaux, 1, mot(th, "garde", "en service"))
    end

     
     
     
     
    if donnees.reglages.afficher_temps and fiche.rang < ref.max then
        local automatique = ref.auto and ref.auto[fiche.rang + 1]
        local suivant     = ref.seuils[fiche.rang + 1]

        if not automatique then
            morceaux[#morceaux + 1] = nomGrade(ref, fiche.rang + 1) .. " sur decision"
        elseif suivant and suivant > fiche.temps then
            morceaux[#morceaux + 1] = MRP_RPD.Duree(suivant - fiche.temps) ..
                " avant " .. nomGrade(ref, fiche.rang + 1)
        end
    end

    chiffres:SetWrap(true)
    chiffres:SetText(table.concat(morceaux, "     "))

     
     
     
     
    if donnees.consultation then
        local note = vgui.Create("MRPLabel", parent)
        note:Dock(TOP)
        note:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
        note:SetRole("Small")
        note:SetText("Un seul role dans ce corps : ni grade a attribuer, " ..
            "ni commandement. Cette fiche se consulte.")
        note:SetColor(MRP.Color.TextMuted)
        note:SetWrap(true)
        note:SetAutoHeight(true)

        return
    end

     
     
     
     
    local bas  = donnees.reglages.retrogradation and fiche.min or fiche.rang
    local haut = fiche.max

    local premier, dernier = math.max(1, bas), math.min(ref.max, haut)
    local possible = false

    for rang = premier, dernier do
        if rang ~= fiche.rang then possible = true break end
    end

    local choisi, echelons, appliquer = nil, {}, nil

    if possible then
        appliquer = vgui.Create("MRPButton", parent)
        appliquer:Dock(BOTTOM)
        appliquer:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
        appliquer:SetVariant("primary")
        appliquer:SetIcon(th.icone)
        appliquer:SetLabel("Choisissez un grade dans la liste")
        appliquer:SetFullWidth(true)

        local motif = vgui.Create("MRPTextEntry", parent)
        motif:Dock(BOTTOM)
        motif:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
        motif:SetIcon("edit")
        motif:SetPlaceholder(donnees.reglages.raison_obligatoire
            and ("Motif (" .. donnees.reglages.raison_min .. " caracteres minimum)")
            or "Motif (facultatif)")

        appliquer.DoClick = function()
            if not choisi then
                return MRP.Notify("Choisissez d'abord un grade.", "warning")
            end

            local raison = string.Trim(motif:GetValue() or "")

            if donnees.reglages.raison_obligatoire
                and #raison < donnees.reglages.raison_min then
                return MRP.Notify("Motif trop court : " ..
                    donnees.reglages.raison_min .. " caracteres au minimum.", "warning")
            end

            net.Start("mrp_rpd.Decision")
                net.WriteUInt(fiche.uid, 16)
                net.WriteUInt(choisi, 8)
                MRP.Net.WriteString(raison, MRP_RPD.RaisonMax)
            net.SendToServer()

            appliquer:SetLoading(true)
        end
    else
        local rien = vgui.Create("MRPPlaceholder", parent)
        rien:Dock(BOTTOM)
        rien:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
        rien:SetIcon("lock")
        rien:SetTitle("Aucun mouvement")
        rien:SetText("Son grade est hors de ce que le vôtre vous autorise")
    end

     
    local titre = vgui.Create("MRPSectionTitle", parent)
    titre:Dock(TOP)
    titre:DockMargin(0, MRP.S(MRP.Space.MD), 0, MRP.S(MRP.Space.XS))
    titre:SetText(mot(th, "echelle", "Echelle des grades"))
    titre:SetUppercase(th.majuscules)

    local echelle = vgui.Create("MRPScrollPanel", parent)
    echelle:Dock(FILL)
    echelle:SetItemSpacing(MRP.S(MRP.Space.SM))

    local function selectionnerGrade(rang)
        choisi = rang

        for r, ligne in pairs(echelons) do
            ligne:SetSelected(r == rang)
        end

        if IsValid(appliquer) then
            local monte = rang > fiche.rang

            appliquer:SetLabel((monte and "Promouvoir : " or "Retrograder : ") ..
                nomGrade(ref, rang))
            appliquer:SetVariant(monte and "primary" or "danger")
            appliquer:SetIcon(monte and "arrowup" or "arrowdown")
        end
    end

     
    for rang = ref.max, 1, -1 do
        local ligne = echelle:Add("MRPListItem")
        ligne:Dock(TOP)
        ligne:SetTall(MRP.S(48))
        ligne:SetRadius(th.rayon)

        local p = prefixeGrade(ref, rang)

        ligne:SetLabel(rang .. ".  " .. nomGrade(ref, rang) ..
            (p and ("  (" .. p .. ")") or ""))

        if rang == fiche.rang then
            ligne:SetIcon("check")
            ligne:SetMeta("Actuel")
            ligne:SetMetaColor(MRP.Color.Success)

        elseif rang >= premier and rang <= dernier then
            local monte = rang > fiche.rang

            ligne:SetIcon(monte and "arrowup" or "arrowdown")
            ligne:SetMeta("+" .. (ref.bonus * rang) .. " $")
            ligne:SetMetaColor(monte and MRP.Color.Info or MRP.Color.Warning)
            ligne.DoClick = function() selectionnerGrade(rang) end

            echelons[rang] = ligne

        else
            ligne:SetIcon("lock")
            ligne:SetMuted(true)
        end
    end
end









local function construireCommandement(corps, donnees, th)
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

    if #donnees.personnel == 0 then
        local vide = vgui.Create("MRPEmptyState", gauche)
        vide:Dock(FILL)
        vide:SetIcon(th.icone)
        vide:SetTitle("Personne sous vos ordres")
        vide:SetDescription(mot(th, "vide", "Aucun membre connecte."))

        construireFiche(droite, donnees, nil)

        return function() end
    end

    local recherche = vgui.Create("MRPSearch", gauche)
    recherche:Dock(TOP)
    recherche:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
    recherche:SetPlaceholder("Chercher un " .. mot(th, "membre", "membre") .. "...")

    local defilement = vgui.Create("MRPScrollPanel", gauche)
    defilement:Dock(FILL)
    defilement:SetItemSpacing(MRP.S(MRP.Space.SM))

     
     
    local parUnite, ordre = {}, {}

    for _, fiche in ipairs(donnees.personnel) do
        if not parUnite[fiche.metier] then
            parUnite[fiche.metier] = {}
            ordre[#ordre + 1] = fiche.metier
        end

        table.insert(parUnite[fiche.metier], fiche)
    end

    table.sort(ordre)

    local lignes = {}

    local function selectionner(fiche)
        for _, l in ipairs(lignes) do l.panel:SetSelected(l.uid == fiche.uid) end

        construireFiche(droite, donnees, fiche)
    end

     
     
    local function selectionnerUid(uid)
        for _, fiche in ipairs(donnees.personnel) do
            if fiche.uid == uid then return selectionner(fiche) end
        end
    end

    for _, unite in ipairs(ordre) do
        local fiches = parUnite[unite]

         
        table.sort(fiches, function(a, b)
            if a.rang ~= b.rang then return a.rang > b.rang end

            return a.nom < b.nom
        end)

        local cat = defilement:Add("MRPCategory")
        cat:Dock(TOP)
        cat:SetTitle(unite)
        cat:SetCount(#fiches)
        cat:SetIcon(th.icone)
        cat:SetAccent(th.accent)
        cat:SetExpanded(true)

         
         
         
         
        local colonne = cat:Add("MRPColumn")
        colonne:SetGap(MRP.Space.XS)

        for _, fiche in ipairs(fiches) do
            local ref = donnees.tables[fiche.tbl]

            local ligne = colonne:Add("MRPListItem")
            ligne:SetTall(MRP.S(52))
            ligne:SetRadius(th.rayon)
            ligne:SetLabel(court(fiche.nom, 18))
            ligne:SetIcon("user")

            if fiche.moi then
                ligne:SetMeta("Vous")
                ligne:SetMetaColor(th.accent)
            elseif ref and not donnees.consultation then
                 
                 
                ligne:SetMeta(court(prefixeGrade(ref, fiche.rang)
                    or nomGrade(ref, fiche.rang), 12))
                ligne:SetMetaColor(th.accent)
            end

            ligne.DoClick = function() selectionner(fiche) end

            lignes[#lignes + 1] = { panel = ligne, uid = fiche.uid,
                nom = string.lower(fiche.nom), categorie = cat }
        end
    end

     
     
    recherche.OnChange = function(self)
        local q = string.lower(string.Trim(self:GetValue() or ""))

        for _, l in ipairs(lignes) do
            l.panel:SetVisible(q == "" or string.find(l.nom, q, 1, true) ~= nil)
        end

        defilement:InvalidateLayout(true)
    end

     
     
    for _, fiche in ipairs(donnees.personnel) do
        if fiche.moi then
            selectionner(fiche)

            return selectionnerUid
        end
    end

    construireFiche(droite, donnees, nil)

    return selectionnerUid
end


local function construire(donnees)
     
     
    local th = themeDe(donnees)

    local f = vgui.Create("MRPFrame")
    f:SetTitle(mot(th, "fenetre", "Commandement " .. tostring(donnees.service or "")))
    f:SetSubtitle(mot(th, "effectif", "Effectif") .. (donnees.consultation
        and " : qui est en service." or " : promotions et retrogradations."))
    f:SetResponsiveSize(0.68, 0.92, 980, 760, 1340, 1080)
    f:Open()

     
     
     
     
    local effectif = #donnees.personnel
    local texte

    if effectif > 0 then
        texte = effectif .. " " ..
            (effectif > 1 and mot(th, "membres", "membres") or mot(th, "membre", "membre")) ..
            " " .. mot(th, "garde", "en service") ..
            (donnees.consultation and "." or " sous votre autorite.")
    elseif istable(donnees.effectif) and istable(donnees.effectif.lignes) and #donnees.effectif.lignes > 0 then
         
        local n, actifs = #donnees.effectif.lignes, 0
        for _, l in ipairs(donnees.effectif.lignes) do if l.service == true then actifs = actifs + 1 end end

        texte = ("%d %s, %d %s."):format(n, n > 1 and "connectés" or "connecté", actifs, mot(th, "garde", "en service"))
    else
        texte = mot(th, "vide", "Aucun membre en service actuellement.")
    end

    MRP.Service.Banniere(f.Body, th, texte,
        donnees.staff and {
            icone = "key", variante = "warning",
            texte = "Droits du staff, aucune borne de grade",
        } or nil)

     
     
    if not (istable(donnees.effectif) and MRP_RPD.ConstruireEffectif) then
        local corps = vgui.Create("Panel", f.Body)
        corps:Dock(FILL)

        construireCommandement(corps, donnees, th)

        return f
    end

     
     
    local onglets = vgui.Create("MRPTabs", f.Body)
    onglets:Dock(TOP)
    onglets:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
    onglets:AddTab("commandement", "Commandement", th.icone)
    onglets:AddTab("effectif", mot(th, "effectif", "Effectif"), "user")

    local corps = vgui.Create("Panel", f.Body)
    corps:Dock(FILL)

    function onglets:OnTabChanged(id)
        corps:Clear()
        MRP_RPD.Onglet = id

        if id == "effectif" then
            MRP_RPD.ConstruireEffectif(corps, donnees, th, function(uid)
                onglets:SetActiveTab("commandement", true)
                corps:Clear()
                MRP_RPD.Onglet = "commandement"

                local choisir = construireCommandement(corps, donnees, th)
                if choisir then choisir(uid) end
            end)
        else
            construireCommandement(corps, donnees, th)
        end
    end

     
     
     
    local depart = (#donnees.personnel == 0 and "effectif") or MRP_RPD.Onglet or "commandement"

    onglets:SetActiveTab(depart, true)
    onglets:OnTabChanged(depart)

    return f
end

net.Receive("mrp_rpd.Effectif", function()
    local donnees = MRP.Net.ReadTable()
    if not istable(donnees) or not istable(donnees.personnel) then return end

     
     
    if IsValid(fenetre) then fenetre:Close() end

    fenetre = construire(donnees)
end)

