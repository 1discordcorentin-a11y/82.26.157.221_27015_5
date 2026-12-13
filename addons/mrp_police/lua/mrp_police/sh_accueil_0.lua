-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/sh_accueil.lua














local P = MRP_Police

P.VendorType = "police_accueil"
P.GreffeType = "police_greffe"

local function register()
	MRP.Vendor.Register(P.VendorType, {
		label = "Accueil du commissariat",
		icon = "shield",
		defaultTitle = "Commissariat",
		model = "models/player/police.mdl",
		robbable = false,
		tab = "mrp_police",

		onOpen = SERVER and function(ply, npc)
			P.OuvrirAccueil(ply, npc)
		end or nil,
	})

	MRP.Vendor.Register(P.GreffeType, {
		label = "Cellules du commissariat",
		icon = "lock",
		defaultTitle = "Cellules",
		model = "models/player/police.mdl",
		robbable = false,
		tab = "mrp_police",

		 
		 
		canOpen = SERVER and function(ply)
			if not P.EstAgent(ply) then return false, "Réservé aux forces de l'ordre." end
		end or nil,

		onOpen = SERVER and function(ply, npc)
			P.OuvrirGreffe(ply, npc)
		end or nil,
	})
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then register() end

hook.Add("MRP.VendorLoaded", "mrp_police", register)

