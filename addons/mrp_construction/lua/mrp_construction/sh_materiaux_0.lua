-- oink.industries
-- lua source: addons/mrp_construction/lua/mrp_construction/sh_materiaux.lua





















local C = MRP_Construction

C.MateriauxDefaut = {
	 
	{ key = "models/xqm/woodplanktexture", value = "Planches" },
	{ key = "phoenix_storms/wood", value = "Bois verni" },
	{ key = "phoenix_storms/wood_side", value = "Bois brut" },
	{ key = "phoenix_storms/fender_wood", value = "Bois clair" },
	{ key = "models/props_wasteland/wood_fence01a", value = "Planches de clôture" },
	{ key = "models/props/de_inferno/woodfloor008a", value = "Parquet" },
	{ key = "models/props/cs_militia/roofbeams01", value = "Poutres" },
	{ key = "models/props_foliage/driftwood_01a", value = "Bois flotté" },

	 
	{ key = "phoenix_storms/metal_plate", value = "Tôle" },
	{ key = "phoenix_storms/grey_steel", value = "Acier gris" },
	{ key = "phoenix_storms/blue_steel", value = "Acier bleu" },
	{ key = "phoenix_storms/metalbox", value = "Caisson métal" },
	{ key = "phoenix_storms/metalfloor_2-3", value = "Plancher métal" },
	{ key = "phoenix_storms/simplymetallic1", value = "Métal brossé" },
	{ key = "models/props_c17/furnituremetal001a", value = "Métal peint" },
	{ key = "models/props_canal/metalwall005b", value = "Bardage" },
	{ key = "models/props_debris/metalwall001a", value = "Tôle rouillée" },
	{ key = "models/props_pipes/guttermetal01a", value = "Zinc" },
	{ key = "models/props_pipes/pipemetal001a", value = "Tuyauterie" },
	{ key = "phoenix_storms/mat/mat_phx_metallic", value = "Métal lisse" },
	{ key = "models/props_wasteland/metal_tram001a", value = "Métal industriel" },
	{ key = "models/props_canal/metalcrate001d", value = "Caisse métal" },
	{ key = "metal/metal_modular_floor1", value = "Dalles noires" },
	{ key = "metal/metal_modular_floor2", value = "Plancher sombre" },
	{ key = "metal/metalwall1", value = "Panneaux noirs" },
	{ key = "metal/metalwall1_med", value = "Grands panneaux noirs" },
	{ key = "metal/metalwall2", value = "Capitonné" },
	{ key = "metal/metalwall2_med", value = "Grand capitonné" },

	 
	{ key = "brick/brick_model", value = "Brique" },
	{ key = "models/props_animated_breakable/smokestack/brickwall002a", value = "Brique ancienne" },
	{ key = "models/xqm/cinderblock_tex", value = "Parpaing" },
	{ key = "phoenix_storms/concrete0", value = "Béton lisse" },
	{ key = "phoenix_storms/concrete1", value = "Béton clair" },
	{ key = "phoenix_storms/concrete2", value = "Béton gris" },
	{ key = "phoenix_storms/concrete3", value = "Béton sombre" },
	{ key = "models/props_wasteland/concretewall064b", value = "Mur de béton" },
	{ key = "models/props_wasteland/concretewall066a", value = "Béton brut" },
	{ key = "models/props_wasteland/concretefloor010a", value = "Dalle" },
	{ key = "models/props_debris/concretefloor020a", value = "Sol en béton" },
	{ key = "models/props_debris/concretewall019a", value = "Béton usé" },
	{ key = "models/props_wasteland/rockgranite02a", value = "Granit" },
	{ key = "models/props_debris/plasterwall021a", value = "Plâtre" },
	{ key = "models/props_buildings/plasterwall021a", value = "Enduit" },
	{ key = "models/cs_italy/plaster", value = "Crépi" },
	{ key = "models/props_debris/tilefloor001c", value = "Carrelage" },
	{ key = "phoenix_storms/tiles2", value = "Carreaux" },
	{ key = "models/props/de_inferno/tileroof01", value = "Tuiles" },
	{ key = "concrete/concrete_modular_ceiling1", value = "Dalles de plafond" },
	{ key = "concrete/concrete_modular_ceiling2", value = "Dalles de béton" },
	{ key = "concrete/concrete_modular_floor2", value = "Dalles sombres" },
	{ key = "concrete/concrete_modular_floor3", value = "Dallage" },
	{ key = "concrete/concrete_modular_floor4", value = "Damier de béton" },
	{ key = "concrete/concrete_modular_wall1", value = "Panneaux clairs" },
	{ key = "concrete/concrete_modular_wall2", value = "Lambris clair" },
	{ key = "concrete/concrete_modular_wall3", value = "Carreaux clairs" },
	{ key = "concrete/concrete_modular_wall4", value = "Grands carreaux clairs" },
	{ key = "concrete/concrete_modular_wall5", value = "Béton banché" },

	 
	{ key = "models/props_c17/furniturefabric001a", value = "Tissu" },
	{ key = "models/props_c17/furniturefabric002a", value = "Tissu chiné" },
	{ key = "models/props_c17/furniturefabric003a", value = "Velours" },
	{ key = "models/props_c17/furniturecouch001a", value = "Cuir" },
	{ key = "models/props_c17/furniturecouch002a", value = "Cuir sombre" },
	{ key = "models/props_interiors/furniture_couch01a", value = "Simili cuir" },
	{ key = "models/props_c17/paper01", value = "Papier" },
	{ key = "models/props/de_nuke/nukecardboard", value = "Carton" },

	 
	{ key = "models/debug/debugwhite", value = "Blanc uni, à teinter" },
	{ key = "phoenix_storms/fender_white", value = "Blanc laqué" },
	{ key = "hunter/myplastic", value = "Plastique" },
	{ key = "phoenix_storms/plastic", value = "Plastique mat" },
	{ key = "phoenix_storms/mat/mat_phx_plastic", value = "Plastique lisse" },
	{ key = "phoenix_storms/mat/mat_phx_plastic2", value = "Plastique brillant" },
}

 
function C.NormaliserMateriau(chemin)
	if not isstring(chemin) then return "" end

	chemin = string.lower(string.Trim(chemin))
	chemin = string.gsub(chemin, "\\", "/")
	chemin = string.gsub(chemin, "/+", "/")

	return chemin
end

 
C.Permis = C.Permis or {}

 
function C.ListeMateriaux()
	local v = MRP and MRP.Settings and MRP.Settings.Get("mrp_construction", "materiaux")

	return istable(v) and v or C.MateriauxDefaut
end

 
function C.MateriauPermis(chemin)
	chemin = C.NormaliserMateriau(chemin)
	if chemin == "" then return true end
	if string.find(chemin, "..", 1, true) then return false end

	return C.Permis[chemin] == true
end

 
 
 
 
function C.AppliquerMateriaux()
	local liste = list.GetForEdit("OverrideMaterials")

	if not C.MateriauxSource then
		C.MateriauxSource = {}
		for _, m in ipairs(liste) do C.MateriauxSource[#C.MateriauxSource + 1] = m end
	end

	table.Empty(C.Permis)

	for k in pairs(liste) do liste[k] = nil end

	for _, row in ipairs(C.ListeMateriaux()) do
		local chemin = istable(row) and C.NormaliserMateriau(row.key) or ""

		if chemin ~= "" and not C.Permis[chemin] then
			C.Permis[chemin] = true
			liste[#liste + 1] = chemin
		end
	end
end

 
 
 
local function estFaux(f)
	local info = isfunction(f) and debug.getinfo(f, "S")

	return info and string.find(info.short_src or "", "morematerials", 1, true) ~= nil
end

if not C.IsMountedOrigine and isfunction(engine.IsMounted) and not estFaux(engine.IsMounted) then
	C.IsMountedOrigine = engine.IsMounted
end

local function isMounted(jeu)
	if C.IsMountedOrigine then return C.IsMountedOrigine(jeu) end

	for _, g in ipairs(engine.GetGames()) do
		if g.folder == jeu then return g.mounted == true end
	end

	return false
end

function C.ReparerIsMounted()
	if engine.IsMounted ~= isMounted then engine.IsMounted = isMounted end
end

 
timer.Simple(0, function()
	C.ReparerIsMounted()
	C.AppliquerMateriaux()
end)

hook.Add("InitPostEntity", "MRP_Construction.Materiaux", function()
	C.ReparerIsMounted()
	C.AppliquerMateriaux()
end)

hook.Add("MRP.SettingChanged", "MRP_Construction.Materiaux", function(addon, key)
	if addon == "mrp_construction" and key == "materiaux" then C.AppliquerMateriaux() end
end)

