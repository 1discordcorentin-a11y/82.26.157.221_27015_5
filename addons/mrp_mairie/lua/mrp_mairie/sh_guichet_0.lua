-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/sh_guichet.lua









local M = MRP_Mairie

local function register()
	MRP.Vendor.Register(M.VendorType, {
		label = "Guichet de la mairie",
		icon = "flag",
		defaultTitle = "Mairie",
		model = "models/player/mossman.mdl",
		robbable = false,

		onOpen = SERVER and function(ply)
			M.Ouvrir(ply, "guichet")
		end or nil,
	})
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then register() end

hook.Add("MRP.VendorLoaded", "mrp_mairie", register)

