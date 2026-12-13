-- oink.industries
-- lua source: addons/mrp_f4/lua/autorun/mrp_f4.lua
AddCSLuaFile()















MRP_F4 = MRP_F4 or {}
MRP_F4.Version = "1.3.0"

local FILES = {
	"sh_config.lua",            
	"cl_lang.lua",              
	"cl_favorites.lua",         
	"cl_data.lua",              
	"sh_badges.lua",            
	"cl_badges.lua",            
	"cl_badges_editor.lua",     
	"vgui/cl_item.lua",         
	"vgui/cl_job_preview.lua",  
	"vgui/cl_tab_dashboard.lua",
	"vgui/cl_tab_jobs.lua",
	"vgui/cl_tab_shop.lua",
	"vgui/cl_frame.lua",        
	"cl_open.lua",              
}

if SERVER then
	for _, f in ipairs(FILES) do
		AddCSLuaFile("mrp_f4/" .. f)
	end

	include("mrp_f4/sh_config.lua")
	include("mrp_f4/sh_badges.lua")
	include("mrp_f4/sv_badges.lua")    

	print(("[mrp_f4] menu F4 v%s pret a l'envoi (%d fichier(s) client)")
		:format(MRP_F4.Version, #FILES))
	return
end

for _, f in ipairs(FILES) do
	include("mrp_f4/" .. f)
end

MsgC(Color(0, 100, 253), "[mrp_f4] ", color_white, "menu F4 charge (v" .. MRP_F4.Version .. ")\n")

