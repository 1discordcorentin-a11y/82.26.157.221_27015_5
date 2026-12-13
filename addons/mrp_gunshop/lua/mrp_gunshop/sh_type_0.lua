-- oink.industries
-- lua source: addons/mrp_gunshop/lua/mrp_gunshop/sh_type.lua











MRP_GunShop = MRP_GunShop or {}

 
 
 
 
 
local function register()
	MRP.Vendor.Register(MRP_GunShop.VendorType, {
		label = "Armurier",
		icon = "shield",
		defaultTitle = "Armurerie",
		robbable = true,

		








		rob = {
			duration = 90,
			rewardMin = 5000,
			rewardMax = 14000,
			bags = 6,
			crime = "Braquage d'une armurerie",
		},

		 
		 
		poseFields = SERVER and {
			{
				key = "shop", type = "choice", label = "Armurerie", default = "default",
				help = "Le catalogue que ce PNJ vend (éditeur de catalogue).",
				choices = function()
					local out = {}

					for _, shop in ipairs(MRP_GunShop.ShopList()) do
						out[#out + 1] = { value = shop.key, label = shop.label ~= "" and shop.label or shop.key }
					end

					return out
				end,
				get = function(entry) return MRP_GunShop.ShopOf(entry) end,
				set = function(entry, value, cb)
					local data = istable(entry.data) and table.Copy(entry.data) or {}

					data.shop = MRP_GunShop.CleanShopKey(value) or "default"

					MRP.Vendor.SetData(entry.id, data, function(ok)
						cb(ok, not ok and "Affectation impossible." or nil)
					end)
				end,
			},
		} or nil,

		onOpen = SERVER and function(ply, npc, entry)
			MRP_GunShop.OpenFor(ply, npc, entry)
		end or nil,

		 
		 
		 
		canOpen = SERVER and function()
			for _, weapon in ipairs((MRP_GunShop.Catalog or {}).weapons or {}) do
				if weapon.enabled then return end
			end

			return false, "L'armurerie n'a rien en rayon"
		end or nil,
	})
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then register() end

hook.Add("MRP.VendorLoaded", "mrp_gunshop", register)

