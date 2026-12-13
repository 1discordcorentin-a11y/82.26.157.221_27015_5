-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_type.lua










MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.VendorType = "tuning"

local function register()
	if not MRP.Vendor or not isfunction(MRP.Vendor.Register) then return end

	MRP.Vendor.Register(T.VendorType, {
		label = "Atelier de préparation",
		icon = "tool",
		defaultTitle = "Atelier de préparation",
		model = "models/player/group03/male_04.mdl",
		robbable = false,

		onOpen = SERVER and function(ply, npc, entry)
			T.OpenAtelier(ply)
		end or nil,
	})
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then register() end

hook.Add("MRP.VendorLoaded", "mrp_tuning", register)

