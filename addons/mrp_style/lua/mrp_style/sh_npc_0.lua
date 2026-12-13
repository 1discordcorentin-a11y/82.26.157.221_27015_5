-- oink.industries
-- lua source: addons/mrp_style/lua/mrp_style/sh_npc.lua













local S = MRP_Style

 
 
S.VendorShops = {
	style_chirurgien = {
		label = "Chirurgien", icon = "smiley", title = "Chirurgie esthétique",
		model = "models/player/group01/female_01.mdl", kinds = "face",
	},
	style_coach = {
		label = "Coach en attitude", icon = "user", title = "Coach en attitude",
		model = "models/player/group01/male_07.mdl", kinds = "walk,run,idle",
	},
	style_studio = {
		label = "Studio de style", icon = "smiley", title = "Studio de style",
		model = "models/player/group01/female_04.mdl", kinds = "walk,run,idle,face",
	},
}

if MRP.Settings then
	 
	 
	 
	 
	local VENDOR_IDS = { "style_chirurgien", "style_coach", "style_studio" }

	MRP.Settings.Register("mrp_style", {
		key = "vendeurs", type = "rows", depart = true, maxrows = 8, maxkey = 32, lowerkey = true,
		default = (function()
			local rows = {}
			for _, id in ipairs(VENDOR_IDS) do
				local shop = S.VendorShops and S.VendorShops[id]
				local row = { key = id }
				for part in string.gmatch(tostring(shop and shop.kinds or ""), "[^,%s]+") do row[part] = true end
				rows[#rows + 1] = row
			end
			return rows
		end)(),
		label = "Ce que vend chaque vendeur",
		help = "Une ligne par type de vendeur (ses emplacements se posent au F7). Une démarche vendue ouvre aussi "
			.. "les courses. Un vendeur sans ligne, ou sans rien de coché, ne vend rien.",
		addlabel = "Ajouter un vendeur…",
		options = CLIENT and function()
			local out = {}
			for _, id in ipairs(VENDOR_IDS) do
				local shop = S.VendorShops and S.VendorShops[id]
				out[#out + 1] = { value = id, label = shop and shop.label or id }
			end
			return out
		end or nil,
		columns = (function()
			local cols = {}
			for _, k in ipairs(S.Kinds) do cols[#cols + 1] = { key = k.id, label = k.name, type = "bool", default = false } end
			return cols
		end)(),
	})

end

local function register()
	if not MRP.Vendor or not isfunction(MRP.Vendor.Register) then return end

	for id, shop in pairs(S.VendorShops) do
		MRP.Vendor.Register(id, {
			label = shop.label,
			icon = shop.icon,
			defaultTitle = shop.title,
			model = shop.model,
			tab = "mrp_style",
			robbable = false,

			onOpen = SERVER and function(ply, npc, entry)
				if not S.OwnerKey(ply) then
					return MRP.NotifyPlayer(ply, "Choisissez d'abord un personnage.", "warning")
				end

				ply.mrpStyleFree = nil
				S.SendOwned(ply)
				local kinds = S.VendorKinds(id)
				if not kinds then return MRP.NotifyPlayer(ply, "« Je n'ai rien à vous proposer pour le moment. »", "info") end

				S.SendOpen(ply, "shop", kinds,
					(entry.title or "") ~= "" and entry.title or shop.title)
			end or nil,
		})
	end
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then register() end

hook.Add("MRP.VendorLoaded", "mrp_style", register)

