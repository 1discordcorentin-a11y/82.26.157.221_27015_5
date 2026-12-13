-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/client/mrp_marque.lua












local PHRASES = {
    ["glide.settings_window"] = "Paramètres des véhicules",
    ["glide.swep.repair.desc"] = "Maintenez le clic gauche pour réparer un véhicule.",
    ["glide.swep.homing_launcher.desc"] = "Maintenez le clic droit pour verrouiller un véhicule.",
    ["tool.glide_engine_stream.desc"] = "Modifie les sons du moteur des voitures et motos",
    ["tool.glide_material.desc"] = "Change le matériau de peinture d'un véhicule",
    ["tool.glide_misc_sounds.desc"] = "Modifie les sons supplémentaires des voitures et motos",
    ["tool.glide_turret.desc"] = "Tire des balles, avec effets et sons",
    ["tool.glide_water_driving.desc"] = "Permet aux véhicules à roues de rouler sur l'eau",
    ["tool.glide_water_driving.no_wheels"] = "Ce véhicule n'a pas de roues !",
    ["tool.glide_make_amphibious.desc"] = "Permet aux voitures de flotter et de rouler sur l'eau",
    ["SBoxLimit_glide_vehicles"] = "Vous avez atteint la limite de véhicules !",
    ["SBoxLimit_glide_trailers"] = "Vous avez atteint la limite de remorques !",
    ["SBoxLimit_glide_turret"] = "Vous avez atteint la limite de tourelles !",
    ["SBoxLimit_glide_missile_launcher"] = "Vous avez atteint la limite de lance-missiles !",
    ["SBoxLimit_glide_projectile_launcher"] = "Vous avez atteint la limite de lance-projectiles !",
    ["SBoxLimit_glide_flare_launcher"] = "Vous avez atteint la limite de lanceurs de contre-mesures !",
    ["Cleanup_glide_vehicles"] = "Véhicules",
    ["Cleanup_glide_trailers"] = "Remorques",
    ["Cleanup_glide_standalone_turrets"] = "Tourelles",
    ["Cleanup_glide_missile_launchers"] = "Lance-missiles",
    ["Cleanup_glide_projectile_launchers"] = "Lance-projectiles",
    ["Cleanup_glide_flare_launchers"] = "Lanceurs de contre-mesures",
}

for key, text in pairs( PHRASES ) do
    language.Add( key, text )
end

 
list.Set( "ContentCategoryIcons", "Véhicules", "materials/glide/icons/car.png" )

 
do
    function Glide.Print( str, ... )
         
        local accent = MRP and MRP.Color and IsColor( MRP.Color.Primary ) and MRP.Color.Primary or color_white

        MsgC( color_white, "[", accent, "Véhicules", color_white, "] ", string.format( str, ... ), "\n" )
    end
end

