-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_services.lua
































































MRP = MRP or {}
MRP.Service = MRP.Service or {}

MRP.Service.Registre = MRP.Service.Registre or {}





MRP.Service.Defaut = {
    id      = "",
    nom     = "Commandement",
    court   = "",
    ordre   = 999,
    degrade = "Brand",
    accent  = "Primary",
    icone   = "users",
    embleme = nil,
    rayon      = "MD",
    majuscules = false,
    filigrane  = 12,
    metiers = {},
    mots    = {},
}







function MRP.Service.Declarer(id, def)
    if not isstring(id) or id == "" then return end
    if not istable(def) then return end

    def.id      = id
    def.nom     = tostring(def.nom or id)
    def.court   = tostring(def.court or id)
    def.ordre   = tonumber(def.ordre) or 100
    def.degrade = tostring(def.degrade or MRP.Service.Defaut.degrade)
    def.accent  = tostring(def.accent  or MRP.Service.Defaut.accent)
    def.icone   = tostring(def.icone   or MRP.Service.Defaut.icone)

     
     
     
     
    def.rayon      = tostring(def.rayon or "MD")
    def.majuscules = def.majuscules == true
    def.filigrane  = math.Clamp(tonumber(def.filigrane) or 12, 0, 60)
    def.metiers = istable(def.metiers) and def.metiers or {}
    def.mots    = istable(def.mots)    and def.mots    or {}

    MRP.Service.Registre[id] = def

    return def
end










function MRP.EnService(ply, defaut)
    if not IsValid(ply) then return false end

    local r = hook.Run("MRP.Service.EnService", ply)
    if r ~= nil then return r == true end

    return defaut == true
end




function MRP.Service.Par(id)
    return isstring(id) and MRP.Service.Registre[id] or nil
end








function MRP.Service.De(cible)
    local equipe

    if isnumber(cible) then
        equipe = cible
    elseif IsValid(cible) and cible.Team then
        equipe = cible:Team()
    end

    if not isnumber(equipe) then return end

     
     
     
    if MRP.Service.Resoudre then
        local job = RPExtraTeams and RPExtraTeams[equipe]
        local id = job and isstring(job.command) and MRP.Service.Resoudre(string.lower(job.command))

        return isstring(id) and MRP.Service.Registre[id] or nil
    end

    for _, def in pairs(MRP.Service.Registre) do
        for _, nomGlobale in ipairs(def.metiers) do
            if _G[nomGlobale] == equipe then return def end
        end
    end
end







function MRP.Service.Tous()
    local liste = {}

    for _, def in pairs(MRP.Service.Registre) do liste[#liste + 1] = def end

    table.sort(liste, function(a, b)
        if a.ordre ~= b.ordre then return a.ordre < b.ordre end

        return a.id < b.id
    end)

    return liste
end








function MRP.Service.Mot(def, cle, defaut)
    def = def or MRP.Service.Defaut

    local mot = def.mots and def.mots[cle]

    if isstring(mot) and mot ~= "" then return mot end

    return defaut
end


if not CLIENT then return end









function MRP.Service.Resolu(def)
    def = def or MRP.Service.Defaut

    local embleme

    if def.embleme then
         
         
         
         
         
        local mat = Material(def.embleme, "smooth")

        if mat and not mat:IsError() then embleme = mat end
    end

    return {
        def        = def,
        nom        = def.nom,
        court      = def.court,
        degrade    = MRP.Grad[def.degrade] or MRP.Grad.Brand,
        accent     = MRP.Color[def.accent] or MRP.Color.Primary,
        icone      = def.icone,
        embleme    = embleme,
        rayon      = MRP.Radius[def.rayon] or MRP.Radius.MD,
        majuscules = def.majuscules == true,
        filigrane  = def.filigrane or 12,
    }
end










function MRP.Service.Filigrane(panel, resolu, alpha)
    if not IsValid(panel) or not resolu or not resolu.embleme then return end

    alpha = math.Clamp(tonumber(alpha) or resolu.filigrane or 6, 0, 40)

    local peintureExistante = panel.Paint

    panel.Paint = function(self, w, h)
        if peintureExistante then peintureExistante(self, w, h) end

         
         
        local taille = h * 0.80
        local x      = w - taille * 0.62
        local y      = h - taille * 0.88

        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(resolu.embleme)
        surface.DrawTexturedRect(x, y, taille, taille)
    end
end














function MRP.Service.Banniere(parent, resolu, sousTitre, mention)
    resolu = resolu or MRP.Service.Resolu(MRP.Service.Defaut)

    local b = vgui.Create("MRPPanel", parent)
    b:Dock(TOP)
    b:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))
    b:SetTall(MRP.S(116))

     
     
     
     
     
    b:SetVariant("gradient")
    b:SetGradient(resolu.degrade)
    b:SetRadius(resolu.rayon)
    b:SetPadding(MRP.S(MRP.Space.SM))

     
     
     
     
     
     
     
    local plaque = vgui.Create("MRPPanel", b)
    plaque:Dock(LEFT)
    plaque:SetWide(MRP.S(104))
    plaque:SetVariant("sunken")
    plaque:SetRadius(resolu.rayon)
    plaque:SetPadding(MRP.S(MRP.Space.XS))

    local embleme = vgui.Create("MRPImage", plaque)
    embleme:Dock(FILL)
    embleme:SetFit("contain")

    if resolu.embleme then
        embleme:SetMaterial(resolu.embleme)
    else
        embleme:SetIcon(resolu.icone)
    end

    local texte = vgui.Create("MRPPanel", b)
    texte:Dock(FILL)
    texte:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
    texte:SetVariant("ghost")

     
     
     
     
    local titre = vgui.Create("MRPLabel", texte)
    titre:Dock(TOP)
    titre:SetRole("H1")
    titre:SetText(resolu.nom)
    titre:SetUppercase(resolu.majuscules)
    titre:SetColor(MRP.Color.TextOnBrand)
    titre:SetAutoHeight(true)

     
     
     
     
     
     
     
     
     
    if mention and mention.texte and mention.texte ~= "" then
        sousTitre = (sousTitre and sousTitre ~= "")
            and (sousTitre .. "     " .. mention.texte)
            or mention.texte
    end

    if sousTitre then
        local sous = vgui.Create("MRPLabel", texte)
        sous:Dock(TOP)
        sous:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
        sous:SetRole("Small")
        sous:SetText(sousTitre)
        sous:SetColor(MRP.Alpha(MRP.Color.TextOnBrand, 205))
        sous:SetWrap(true)
        sous:SetAutoHeight(true)
    end

    return b
end

