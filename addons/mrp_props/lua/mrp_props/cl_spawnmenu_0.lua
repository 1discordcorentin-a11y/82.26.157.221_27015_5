-- oink.industries
-- lua source: addons/mrp_props/lua/mrp_props/cl_spawnmenu.lua

























local construitLibre = false







MRP_Props.Revision = MRP_Props.Revision or 0
local construitRevision = -1
local interditsDemandes = false

MRP.Sync.OnChange("mrp_props.listes", "mrp_props", function(listes)
	MRP_Props.Listes = istable(listes) and listes or {}
	MRP_Props.Reconstruire()
	MRP_Props.Revision = MRP_Props.Revision + 1
end)

local function demanderInterdits()
	if interditsDemandes or not MRP_Props.HorsListe(LocalPlayer()) then return end
	interditsDemandes = true

	net.Start("mrp_props.Interdits")
	net.SendToServer()
end

net.Receive("mrp_props.Interdits", function()
	local liste = MRP.Net.ReadTable()
	if not istable(liste) then return end

	MRP_Props.Interdits = liste
	MRP_Props.Reconstruire()
	MRP_Props.Revision = MRP_Props.Revision + 1
end)

hook.Add("InitPostEntity", "MRP_Props_Interdits", function() timer.Simple(5, demanderInterdits) end)

local function filtrer()
	local listes = spawnmenu.GetPropTable()
	for _, info in pairs(listes) do
		local garde, intertitre = {}, nil
		for _, objet in SortedPairs(info.contents or {}) do
			if objet.type == "header" then
				intertitre = objet
			elseif objet.type ~= "model" or (construitLibre and not MRP_Props.EstInterdit(objet.model))
				or MRP_Props.EstAutorise(objet.model) then
				 
				if intertitre then garde[#garde + 1] = intertitre intertitre = nil end
				garde[#garde + 1] = objet
			end
		end
		info.contents = garde
	end

	 
	local parents = {}
	for _, info in pairs(listes) do parents[info.parentid] = true end
	for fichier, info in pairs(listes) do
		if #info.contents == 0 and not parents[info.id] then listes[fichier] = nil end
	end
end

local function envelopper()
	if MRP_Props.LectureOrigine then return end
	MRP_Props.LectureOrigine = spawnmenu.PopulateFromEngineTextFiles
	spawnmenu.PopulateFromEngineTextFiles = function(...)
		MRP_Props.LectureOrigine(...)
		filtrer()
	end
end

 
 
 
 
 
 
 
local enRecherche = nil

local function envelopperRecherche()
	if MRP_Props.RechercheOrigine then return end
	MRP_Props.RechercheOrigine = search.GetResults
	MRP_Props.InutileOrigine = IsUselessModel

	search.GetResults = function(...)
		enRecherche = MRP_Props.HorsListe(LocalPlayer()) and "staff" or "joueur"
		local ok, resultats = pcall(MRP_Props.RechercheOrigine, ...)
		enRecherche = nil
		if not ok then error(resultats, 0) end
		return resultats
	end

	IsUselessModel = function(modele, ...)
		if MRP_Props.InutileOrigine(modele, ...) then return true end
		if enRecherche == "staff" then return MRP_Props.EstInterdit(modele) end
		return enRecherche == "joueur" and not MRP_Props.EstAutorise(modele)
	end
	UTIL_IsUselessModel = IsUselessModel
end

envelopperRecherche()

hook.Add("PopulatePropMenu", "MRP_Props_Listes", function()
	construitLibre = MRP_Props.HorsListe(LocalPlayer())
	construitRevision = MRP_Props.Revision
	envelopper()

	for i, liste in ipairs(MRP_Props.Listes or {}) do
		local contenu = {}
		for _, entree in ipairs(liste.contenu) do
			if istable(entree) then
				contenu[#contenu + 1] = { type = "header", text = entree.header }
			else
				contenu[#contenu + 1] = { type = "model", model = entree }
			end
		end
		 
		spawnmenu.AddPropCategory(string.format("mrp_props_%02d", i), liste.nom, contenu, liste.icone)
	end
end)

hook.Add("PopulateContent", "MRP_Props_Listes", function(_, _, parcourir)
	if IsValid(parcourir) then parcourir:SetVisible(construitLibre) end
end)

hook.Add("OnSpawnMenuOpen", "MRP_Props_Listes", function()
	 
	 
	demanderInterdits()

	if MRP_Props.HorsListe(LocalPlayer()) ~= construitLibre or MRP_Props.Revision ~= construitRevision then
		concommand.Run(LocalPlayer(), "spawnmenu_reload", {}, "")
	end

	local perso = g_SpawnMenu and g_SpawnMenu.CustomizableSpawnlistNode
	if not IsValid(perso) then return end
	local racine = perso:GetParentNode()
	if not IsValid(racine) then return end
	for _, noeud in ipairs(racine:GetChildNodes()) do
		if noeud.AddonSpawnlist then
			noeud:SetText("Props du serveur")
			break
		end
	end
end)

