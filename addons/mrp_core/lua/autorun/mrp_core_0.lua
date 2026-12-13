-- oink.industries
-- lua source: addons/mrp_core/lua/autorun/mrp_core.lua
AddCSLuaFile()













MRP = MRP or {}
MRP.Version = "1.41.0"
MRP.Name = "ModernlyRP"

 
local SHARED_FILES = {
	"sh_text.lua",      
	"sh_format.lua",    
	"sh_net.lua",       
	"sh_perms.lua",     
	"sh_settings.lua",  
	"sh_config.lua",    
	"sh_afk.lua",       
	"sh_arrivee.lua",   
	"sh_services.lua",  
	"sh_jobgroups.lua", 
	"sh_weapon.lua",    
	"sh_outil.lua",     
	"sh_pose.lua",      
	"sh_ragdoll.lua",   
}

local SERVER_FILES = {
	"sv_db.lua",        
	"sv_dbprofile.lua", 
	"sv_sync.lua",      
	"sv_ready.lua",     
	"sv_settings.lua",  
	"sv_jobgroups.lua", 
	"sv_notify.lua",    
	"sv_afk.lua",       
	"sv_vip.lua",       
	"sv_yeux.lua",      
	"sv_pose.lua",      
	"sv_pose_store.lua",  
	"sv_ragdoll.lua",   
	"sv_carte.lua",     
	"sv_durcissement.lua",  
	"sv_logs.lua",      
	"sv_hints.lua",     
	"sv_armes_au_sol.lua",  
	"sv_paiement.lua",   
}

 
 
 
local SHARED_LATE_FILES = {
	"sh_playtime.lua",  
	"sh_vip.lua",       
}

local CLIENT_FILES = {
	"cl_tokens.lua",    
	"cl_scale.lua",     
	"cl_fonts.lua",     
	"cl_util.lua",      
	"cl_recall.lua",    
	"cl_sound.lua",     
	"cl_anim.lua",      
	"cl_draw.lua",      
	"cl_icons.lua",     
	"cl_image.lua",     
	"cl_sync.lua",      
	"cl_afk.lua",       
	"cl_overlay.lua",   
	"cl_world.lua",     
	"cl_interact.lua",  
	"cl_screen.lua",    
	"cl_cam.lua",       
	"cl_weapon.lua",    
	"cl_ragdoll.lua",   
	"cl_repli.lua",     
	"vgui/panel.lua",
	"vgui/label.lua",
	"vgui/button.lua",
	"vgui/divider.lua",
	"vgui/scroll.lua",
	"vgui/textentry.lua",
	"vgui/checkbox.lua",
	"vgui/toggle.lua",    
	"vgui/slider.lua",
	"vgui/combobox.lua",
	"vgui/menu.lua",
	"vgui/avatar.lua",
	"vgui/progress.lua",
	"vgui/badge.lua",
	"vgui/tabs.lua",
	"vgui/grid.lua",
	"vgui/category.lua",
	"vgui/emptystate.lua",
	"vgui/placeholder.lua",  
	"vgui/listitem.lua",
	"vgui/image.lua",
	"vgui/weaponview.lua",  
	"vgui/steps.lua",
	"vgui/frame.lua",
	"vgui/wizard.lua",   
	"cl_vif.lua",       
	"cl_tooltip.lua",   
	"cl_notify.lua",    
	"cl_dialog.lua",    
	"cl_settings.lua",  
	"cl_config_controls.lua",  
	"cl_config.lua",    
	"cl_keys.lua",      
	"cl_hints.lua",     
	"cl_pose_thumbs.lua",  
	"cl_pose.lua",      
	"cl_pose_panel.lua",  
	"cl_context.lua",   
	"cl_demo.lua",      
	"cl_demo_weapon.lua",  
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do
		AddCSLuaFile("mrp_core/" .. f)
		include("mrp_core/" .. f)
	end

	for _, f in ipairs(CLIENT_FILES) do
		AddCSLuaFile("mrp_core/" .. f)
	end

	for _, f in ipairs(SERVER_FILES) do
		include("mrp_core/" .. f)
	end

	for _, f in ipairs(SHARED_LATE_FILES) do
		AddCSLuaFile("mrp_core/" .. f)
		include("mrp_core/" .. f)
	end

	print(("[mrp_core] socle serveur charge (v%s), %d fichier(s) client prets a l'envoi")
		:format(MRP.Version, #CLIENT_FILES))
	return
end

for _, f in ipairs(SHARED_FILES) do
	include("mrp_core/" .. f)
end

for _, f in ipairs(CLIENT_FILES) do
	include("mrp_core/" .. f)
end

for _, f in ipairs(SHARED_LATE_FILES) do
	include("mrp_core/" .. f)
end

hook.Run("MRP.CoreLoaded")
MsgC(Color(0, 100, 253), "[mrp_core] ", color_white, "socle client charge (v" .. MRP.Version .. ")\n")

