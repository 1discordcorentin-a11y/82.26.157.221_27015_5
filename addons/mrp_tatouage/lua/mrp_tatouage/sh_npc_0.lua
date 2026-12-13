-- oink.industries
-- lua source: addons/mrp_tatouage/lua/mrp_tatouage/sh_npc.lua










local T = MRP_Tat

T.VendorType = "tatouage"

local function register()
	if not MRP.Vendor or not isfunction(MRP.Vendor.Register) then return end

	MRP.Vendor.Register(T.VendorType, {
		label = "Tatoueur",
		icon = "palette",
		defaultTitle = "Salon de tatouage",
		model = "models/player/group03/male_04.mdl",
		tab = "mrp_tatouage",
		robbable = false,

		onOpen = SERVER and function(ply, npc, entry)
			if not T.OwnerKey(ply) then
				return MRP.NotifyPlayer(ply, "Choisissez d'abord un personnage.", "warning")
			end

			ply.mrpTatFree = nil
			T.SendOpen(ply, (entry.title or "") ~= "" and entry.title or "Salon de tatouage", "tat")
		end or nil,
	})
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then register() end

hook.Add("MRP.VendorLoaded", "mrp_tatouage", register)

