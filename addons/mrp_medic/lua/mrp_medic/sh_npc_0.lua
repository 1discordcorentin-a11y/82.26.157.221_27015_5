-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/sh_npc.lua












local M = MRP_Medic

M.VendorType = "medic_soigneur"

local function register()
	MRP.Vendor.Register(M.VendorType, {
		label = "Soigneur de l'hôpital",
		icon = "medkit",
		defaultTitle = "Soins",
		model = "models/mrp/character/uniformes/ems_femme_v1.mdl",    
		models = MRP.EMS and MRP.EMS.Modeles or nil,
		tab = "mrp_medic",
		robbable = false,

		 
		describe = CLIENT and function(plate)
			if M.MedicsOnline() > 0 then
				plate.tone = "warning"
				plate.subtitle = "Gilet seulement, ambulanciers en service"
			end
		end or nil,

		onOpen = SERVER and function(ply, npc) M.NPCHeal(ply, npc) end or nil,
		canOpen = SERVER and function(ply) return M.NPCCanHeal(ply) end or nil,
	})
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then register() end

hook.Add("MRP.VendorLoaded", "mrp_medic", register)

