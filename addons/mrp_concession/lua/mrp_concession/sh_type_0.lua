-- oink.industries
-- lua source: addons/mrp_concession/lua/mrp_concession/sh_type.lua





















MRP_Concession = MRP_Concession or {}

local C = MRP_Concession

 
local function catalogField(label, help)
	return {
		key = "catalog", type = "choice", label = label, default = "",
		help = help,
		choices = function() return C.CatalogChoices and C.CatalogChoices("vente") or {} end,
		get = function(entry)
			local cat = C.CatalogOf and C.CatalogOf(entry)

			return (cat and not cat.main) and tostring(cat.id) or ""
		end,
		set = function(entry, value, cb)
			local id = tonumber(value)
			local cat = id and C.Catalogs[id]

			if id and not (cat and cat.mode == "vente") then return cb(false, "Ce catalogue n'existe plus.") end

			local data = istable(entry.data) and table.Copy(entry.data) or {}
			data.catalog = id

			 
			MRP.Vendor.CloseAll(entry.id)
			MRP.Vendor.SetData(entry.id, data, function(ok)
				cb(ok, not ok and "Catalogue non enregistré." or nil)
			end)
		end,
	}
end

 
 
local function register()
	if not MRP.Vendor or not isfunction(MRP.Vendor.Register) then return end

	MRP.Vendor.Register(C.VendorType, {
		label = "Concessionnaire",
		icon = "key",
		defaultTitle = "Concession automobile",
		model = "models/player/group01/male_02.mdl",
		robbable = false,

		 
		poseFields = SERVER and {
			catalogField("Catalogue",
				"Les véhicules que ce concessionnaire vend, et les métiers qui peuvent les acheter. "
					.. "Un nouveau catalogue se crée dans mrp_config, « Catalogues des concessions »."),
		} or nil,

		 
		 
		canOpen = SERVER and function(ply, npc, entry)
			if C.CanOpenVente then return C.CanOpenVente(ply, entry) end
		end or nil,

		onOpen = SERVER and function(ply, npc, entry)
			C.OpenFor(ply, npc, entry)
		end or nil,
	})

	 
	MRP.Vendor.Register(C.GarageType, {
		label = "Garage",
		icon = "key",
		defaultTitle = "Garage",
		model = "models/player/group01/male_04.mdl",
		robbable = false,
		tab = "mrp_concession",

		poseFields = SERVER and {
			catalogField("Concession",
				"Ce garage sort les véhicules achetés dans ce catalogue (vide : le catalogue principal). "
					.. "Un bateau acheté au port ne sort pas sur le parking de la concession automobile. "
					.. "Les sorties de véhicule se rattachent à ce PNJ comme à un concessionnaire."),
		} or nil,

		onOpen = SERVER and function(ply, npc, entry)
			if C.OpenGarageFor then C.OpenGarageFor(ply, npc, entry) end
		end or nil,
	})
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then register() end

hook.Add("MRP.VendorLoaded", "mrp_concession", register)

