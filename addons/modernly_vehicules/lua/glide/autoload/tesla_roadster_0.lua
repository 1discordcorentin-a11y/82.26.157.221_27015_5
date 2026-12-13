-- oink.industries
-- lua source: addons/modernly_vehicules/lua/glide/autoload/tesla_roadster.lua
 
 
 
 
 
 
 
 
local GROUP = "tesla_jet_controls"

local ACTIONS = {
    { "tesla_lift", MOUSE_RIGHT, "Tesla : saut / vol stationnaire", "Maintenir pour rester en l'air." },
    { "tesla_roll", MOUSE_LEFT, "Tesla : tonneau", "Du côté où vous tournez (droite si vous ne tournez pas)." },
    { "tesla_fan", KEY_V, "Tesla : ventouse", "Colle la voiture aux murs et aux plafonds." },
    { "tesla_spoiler", KEY_B, "Tesla : aileron", "Monter ou baisser l'aileron." },
}

 
 
 
Glide.SetupInputGroup( GROUP )

for _, a in ipairs( ACTIONS ) do
    Glide.AddInputAction( GROUP, a[1], a[2] )
end

if CLIENT then
    language.Add( "glide.input." .. GROUP, "Tesla Roadster : propulseurs" )

    for i, a in ipairs( ACTIONS ) do
        language.Add( "glide.input." .. a[1], a[3] )

        if Glide.MRP_AddKeyAction then
            Glide.MRP_AddKeyAction( {
                group = GROUP, action = a[1], label = a[3], help = a[4],
                section = "Véhicules", context = "vehicule", order = 30 + i,
            } )
        end
    end
end

