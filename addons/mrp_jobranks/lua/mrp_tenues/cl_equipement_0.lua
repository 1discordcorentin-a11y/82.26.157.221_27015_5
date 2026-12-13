-- oink.industries
-- lua source: addons/mrp_jobranks/lua/mrp_tenues/cl_equipement.lua










MRP_Tenues = MRP_Tenues or {}

local fenetre

 
 
local function ligne(ply)
    return IsValid(ply) and MRP_Tenues.LigneDe and MRP_Tenues.LigneDe(ply) or nil
end

 
function MRP_Tenues.Equipable(ply)
    return ligne(ply) ~= nil
end

 
function MRP_Tenues.EnCivil(ply)
    local l = ligne(ply)
    return l ~= nil and l.tenue == "civil"
end

 
 
hook.Add("MRP.Service.EnService", "MRP_Tenues", function(ply)
    if not MRP_Tenues.Equipable(ply) then return end

    return ply:GetNW2Bool("MRPEnService", false)
end)

 
function MRP_Tenues.QuitterOperation(apres)
    MRP.Confirm("Terminer votre service ?",
        MRP_Tenues.EnCivil(LocalPlayer()) and "Vos armes prêtées et votre arme de service sont rendues à l'armurerie."
            or "Vos armes prêtées sont rendues à l'armurerie et vous reprenez votre tenue de service.",
        function()
            net.Start("mrp_tenues.Quitter")
            net.SendToServer()

            if apres then apres() end
        end, { confirmLabel = "Fin de service" })
end

function MRP_Tenues.OuvrirEquipement()
     
     
    if MRP_Tenues.EnCivil(LocalPlayer()) then
        if LocalPlayer():GetNW2Bool("MRPEnService", false) then return end

        MRP.Confirm("Prendre votre service ?",
            "Vous gardez votre tenue. L'armurerie vous remet votre arme de service et votre protection, puis ouvre ses prêts.",
            function()
                net.Start("mrp_tenues.Choix")
                    MRP.Net.WriteTable({ operation = {}, service = {}, partir = true })
                net.SendToServer()
            end, { confirmLabel = "Prendre mon service" })

        return
    end

    net.Start("mrp_tenues.Ouvrir")
    net.SendToServer()
end

local function nomSous(nom)
    nom = string.lower(nom or ""):gsub("%.smd$", "")
    nom = nom:match("([^/\\]+)$") or nom

    return (nom == "empty" or nom == "blank") and "" or nom
end

 
 
 
local function habiller(ent, selection, agent)
    if not IsValid(ent) then return end

    if agent then selection = MRP_Tenues.AgentElements(agent, selection) end

    for _, g in ipairs(ent:GetBodyGroups() or {}) do
        local voulu, index = selection[string.lower(g.name or "")], 0

        if voulu then
            for i, nom in pairs(g.submodels or {}) do
                if nomSous(nom) == voulu then index = i break end
            end
        end

        local nom = string.lower(g.name or "")

        if nom == "ranks" and not agent then
             
            for i, sous in pairs(g.submodels or {}) do
                if nomSous(sous):find("recruit", 1, true) then index = i end
            end
        end

        if nom ~= "visage" then ent:SetBodygroup(g.id, index) end
    end
end

local function construire(cat)
    if IsValid(fenetre) then fenetre:Remove() end

    local ply = LocalPlayer()

     
     
    local selections = { service = {}, operation = {} }
    local sections = { service = cat.service or {}, operation = cat.groupes }

    for nom, groupes in pairs(sections) do
        for _, g in ipairs(groupes) do
             
             
            local premier = ""
            if not g.vide then
                for _, o in ipairs(g.options) do if o.permis then premier = o.sous break end end
            end

            selections[nom][g.groupe] = g.choix ~= nil and g.choix or premier
        end
    end

    local vue = cat.enOperation and "operation" or "service"

    local f = vgui.Create("MRPFrame")
    f:SetTitle(cat.enOperation and "Ma tenue" or "Prise de service")
    f:SetSubtitle(cat.grade .. (cat.enOperation and " : en service" or " : hors service"))
    f:SetResponsiveSize(0.62, 0.86, 900, 640, 1240, 980)
     
     
    f:SetSpark(false)
    f:Open()
    fenetre = f

    local service = MRP.Service and MRP.Service.De(ply)
    if service and service.id and service.id ~= "" then
        MRP.Service.Banniere(f.Body, MRP.Service.Resolu(service),
            cat.enOperation and "Vous êtes en service." or "Choisissez votre tenue, puis prenez votre service.")
    end

     
    local bar = vgui.Create("MRPRow", f.Body)
    bar:Dock(BOTTOM)
    bar:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
    bar:SetGap(MRP.Space.SM)

    local partir = bar:Add("MRPButton")
    partir:SetVariant("primary")
    partir:SetLabel(cat.enOperation and "Mettre à jour ma tenue" or "Prendre mon service")
    partir:SetIcon("check")
    partir:SizeToLabel()

    local enregistrer = bar:Add("MRPButton")
    enregistrer:SetVariant("secondary")
    enregistrer:SetLabel("Enregistrer sans partir")
    enregistrer:SetIcon("edit")
    enregistrer:SizeToLabel()
    enregistrer:SetVisible(not cat.enOperation)

    if cat.enOperation then
        local quitter = bar:Add("MRPButton")
        quitter:SetVariant("ghost")
        quitter:SetLabel("Fin de service")
        quitter:SetIcon("arrowleft")
        quitter:SizeToLabel()
        quitter.DoClick = function()
            MRP_Tenues.QuitterOperation(function() if IsValid(f) then f:Close() end end)
        end
    end

     
    local gauche = vgui.Create("MRPPanel", f.Body)
    gauche:Dock(LEFT)
    gauche:SetWide(MRP.S(340))
    gauche:SetVariant("sunken")
    gauche:SetRadius(MRP.Radius.MD)

    local legende = vgui.Create("MRPLabel", gauche)
    legende:Dock(BOTTOM)
    legende:DockMargin(MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.SM), MRP.S(MRP.Space.SM))
    legende:SetRole("Small")
    legende:SetColor(MRP.Color.TextMuted)
    legende:SetAutoHeight(true)

    local apercu = vgui.Create("DModelPanel", gauche)
    apercu:Dock(FILL)
    apercu:SetModel(ply:GetModel())
     
     
     
     
     
     
     
    local FOV, REMPLISSAGE, COIFFE = 30, 0.95, 7
    apercu:SetFOV(FOV)

    function apercu:PerformLayout(w, h)
        local ent = self.Entity
        if not IsValid(ent) or w <= 0 or h <= 0 then return end

        local mini, maxi = ent:GetModelBounds()
        local haut = (maxi.z - mini.z) + COIFFE
        local centre = mini.z + haut / 2
        local demiVertical = math.tan(math.rad(FOV / 2)) * (h / w)
        local distance = (haut / 2) / (demiVertical * REMPLISSAGE)

        self:SetLookAt(Vector(0, 0, centre))
        self:SetCamPos(Vector(distance, 0, centre))
    end

    function apercu:LayoutEntity(ent) ent:SetAngles(Angle(0, 25 + math.sin(CurTime() * 0.6) * 35, 0)) end

     
    if IsValid(apercu.Entity) then
        for i = 0, #(ply:GetMaterials() or {}) - 1 do
            local m = ply:GetSubMaterial(i)
            if m ~= "" then apercu.Entity:SetSubMaterial(i, m) end
        end
    end

    local function montrer(nom)
        vue = nom
        habiller(apercu.Entity, selections[nom], cat.agent)
        legende:SetText(nom == "operation" and "Aperçu : tenue d'opération" or "Aperçu : tenue de service")
    end

     
    local liste = vgui.Create("MRPScrollPanel", f.Body)
    liste:Dock(FILL)
    liste:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
    liste:SetItemSpacing(MRP.S(MRP.Space.XS))

    local menus = {}

    local function remplir(nom, g, menu)
        menu:Clear()

        if g.vide then menu:AddChoice("Aucun", "", selections[nom][g.groupe] == "") end

        for _, o in ipairs(g.options) do
            if o.permis then menu:AddChoice(o.libelle, o.sous, selections[nom][g.groupe] == o.sous) end
        end
    end

    local function section(nom, titre)
        local t = liste:Add("MRPSectionTitle")
        t:Dock(TOP)
        t:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
        t:SetText(titre)

        for _, g in ipairs(sections[nom]) do
            local ligne = liste:Add("MRPPanel")
            ligne:Dock(TOP)
            ligne:SetTall(MRP.S(64))
            ligne:SetVariant("elevated")
            ligne:SetRadius(MRP.Radius.MD)
            ligne:SetPadding(MRP.S(MRP.Space.SM))

            local menu = vgui.Create("MRPComboBox", ligne)
            menu:Dock(RIGHT)
            menu:SetWide(MRP.S(300))
            remplir(nom, g, menu)
            menu.OnSelect = function(_, _, sous)
                selections[nom][g.groupe] = sous
                montrer(nom)
            end
            menus[#menus + 1] = { nom = nom, menu = menu, g = g }

            local libelle = vgui.Create("MRPLabel", ligne)
            libelle:Dock(TOP)
            libelle:SetRole("Body")
            libelle:SetText(g.libelle)
            libelle:SetAutoHeight(true)

             
            local fermes = {}
            for _, o in ipairs(g.options) do
                if not o.permis then fermes[#fermes + 1] = o.libelle .. " (" .. o.grade .. ")" end
            end

            local note = vgui.Create("MRPLabel", ligne)
            note:Dock(TOP)
            note:SetRole("Small")
            note:SetColor(MRP.Color.TextMuted)
            note:SetText(#fermes > 0 and ("À débloquer : " .. table.concat(fermes, ", ")) or "Tout est ouvert à votre grade")
            note:SetAutoHeight(true)
        end
    end

    section("service", "Tenue de service : le reste est à 0")
    section("operation", "Tenue d'opération")

    local vider = liste:Add("MRPButton")
    vider:Dock(TOP)
    vider:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
    vider:SetVariant("ghost")
    vider:SetLabel("Tout retirer de la tenue d'opération")
    vider:SetIcon("refresh")
    vider.DoClick = function()
        for _, m in ipairs(menus) do
            if m.nom == "operation" then
                local premier = ""
                if not m.g.vide then
                    for _, o in ipairs(m.g.options) do if o.permis then premier = o.sous break end end
                end

                selections.operation[m.g.groupe] = premier
                remplir("operation", m.g, m.menu)
            end
        end

        montrer("operation")
    end

    local function envoyer(depart)
        net.Start("mrp_tenues.Choix")
            MRP.Net.WriteTable({ operation = selections.operation, service = selections.service, partir = depart })
        net.SendToServer()

        f:Close()
    end

    partir.DoClick = function() envoyer(true) end
    enregistrer.DoClick = function() envoyer(false) end

    montrer(vue)
end

net.Receive("mrp_tenues.Catalogue", function()
    local cat = MRP.Net.ReadTable()
    if not istable(cat) or not istable(cat.groupes) then return end

    construire(cat)
end)

