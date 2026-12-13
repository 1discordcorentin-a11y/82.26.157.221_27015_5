-- oink.industries
-- lua source: addons/mrp_shop/lua/autorun/mrp_shop.lua















AddCSLuaFile()

MRP_Shop = MRP_Shop or {}

if SERVER then
	AddCSLuaFile("mrp_shop/sh_shop.lua")
	AddCSLuaFile("mrp_shop/cl_visuals.lua")
	AddCSLuaFile("mrp_shop/cl_shop.lua")
	AddCSLuaFile("mrp_shop/cl_screen.lua")
	AddCSLuaFile("mrp_shop/cl_editor.lua")
	AddCSLuaFile("mrp_shop/cl_ledger.lua")
	AddCSLuaFile("mrp_shop/cl_admin.lua")

	include("mrp_shop/sh_shop.lua")
	include("mrp_shop/sv_shop.lua")
	include("mrp_shop/sv_sections.lua")
	include("mrp_shop/sv_packs.lua")
	include("mrp_shop/sv_vouchers.lua")
	include("mrp_shop/sv_ledger.lua")
	include("mrp_shop/sv_restore.lua")
	include("mrp_shop/sv_owners.lua")
	include("mrp_shop/sv_prices.lua")

	return
end

include("mrp_shop/sh_shop.lua")
include("mrp_shop/cl_visuals.lua")
include("mrp_shop/cl_shop.lua")
include("mrp_shop/cl_screen.lua")
include("mrp_shop/cl_editor.lua")
include("mrp_shop/cl_ledger.lua")
include("mrp_shop/cl_admin.lua")

