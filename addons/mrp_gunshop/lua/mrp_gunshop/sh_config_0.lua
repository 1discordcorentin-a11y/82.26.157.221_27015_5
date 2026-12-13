-- oink.industries
-- lua source: addons/mrp_gunshop/lua/mrp_gunshop/sh_config.lua







MRP_GunShop = MRP_GunShop or {}

MRP_GunShop.VendorType = "gunshop"

 
 
 
 
MRP_GunShop.SyncKey = "mrp_gunshop.catalog"
MRP_GunShop.DisplayKey = "mrp_gunshop.displays"








MRP_GunShop.ArmorClass = "mrp_armor"
MRP_GunShop.ArmorModel = "models/lightvest/lightvest.mdl"
MRP_GunShop.ArmorName = "Gilet pare-balles"









MRP_GunShop.Config = MRP_GunShop.Config or {}

for key, value in pairs({
	 
	MaxWeapons = 64,       

	 
	 
	 
	 
	 
	MaxAttsPerWeapon = 96,
	MaxPrice = 10000000,

	 
	 
	MaxGold = 1000000000,
	MaxAmmo = 999,
	MaxName = 48,

	 
	 
	MaxLevel = 100,

	 
	 
	MaxArmor = 255,
	MaxModel = 128,

	 
	MaxDisplays = 48,

	 
	 
	MaxAmmoPacks = 10,

	 
	 
	 
	MaxAttsPerBuy = 12,

	 
	 
	BuyCooldown = 1,

	 
	 
	RobShare = 0.1,
}) do
	MRP_GunShop.Config[key] = value
end

