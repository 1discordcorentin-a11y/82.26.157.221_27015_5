-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/sh_mrp_politique.lua







if not ( MRP and MRP.Settings and MRP.Settings.Register ) then return end

local S = MRP.Settings
local ID = "mrp_glide"

Glide.MRPConvars = {
    { key = "pol_degats_balles", cvar = "glide_bullet_damage_multiplier", type = "number", default = 0.5, min = 0, max = 3, decimals = 2,
      label = "Dégâts des balles sur les véhicules",
      help = "Multiplicateur sur la caisse et le moteur (0,5 : moitié moins). Les pneus ont leur propre santé." },
    { key = "pol_degats_explosions", cvar = "glide_blast_damage_multiplier", type = "number", default = 0.3, min = 0, max = 3, decimals = 2,
      label = "Dégâts des explosions sur les véhicules",
      help = "Multiplicateur. 0,3 : pas de réaction en chaîne sur un parking." },
    { key = "pol_debris_collisions", cvar = "glide_gib_enable_collisions", type = "bool", default = false,
      label = "Les débris bloquent les joueurs" },
    { key = "pol_debris_duree", cvar = "glide_gib_lifetime", type = "number", default = 5, min = 1, max = 120, decimals = 0, suffix = " s",
      label = "Durée des débris" },
    { key = "pol_pacifiste", cvar = "glide_pacifist_mode", type = "bool", default = true,
      label = "Mode pacifiste",
      help = "Coché : aucune arme de véhicule. Le fork n'en livre plus." },
}

 
local REFUSEES = { "collision", "gravity", "keepupright", "skin", "bodygroups", "editentity", "drive", "persist" }

S.Addon( ID, "Véhicules" )

if S.Section then
    S.Section( ID, "politique", "Dégâts, débris et menu C",
        "Ce que les véhicules Glide encaissent, et ce que le menu C ne permet pas sur eux (le staff garde tout)." )
end

for _, c in ipairs( Glide.MRPConvars ) do
    S.Register( ID, { key = c.key, type = c.type, default = c.default, min = c.min, max = c.max, decimals = c.decimals,
        suffix = c.suffix, label = c.label, help = c.help } )
end

local depart = {}
for _, p in ipairs( REFUSEES ) do depart[#depart + 1] = { key = p, refusee = true } end

S.Register( ID, {
    key = "pol_proprietes", type = "rows", default = depart, depart = true, maxrows = 48, maxkey = 32,
    label = "Menu C : propriétés refusées sur un véhicule",
    help = "Hors staff (accès glide_outils). Décocher une ligne la rend permise.",
    addlabel = "Ajouter une propriété",
    options = CLIENT and function()
        local out = {}
        for name, p in SortedPairs( properties and properties.List or {} ) do
            out[#out + 1] = { value = name, label = ( isstring( p.MenuLabel ) and language.GetPhrase( p.MenuLabel ) or name ) .. " (" .. name .. ")" }
        end
        return out
    end or nil,
    columns = {
        { key = "refusee", label = "Refusée", type = "bool", default = true },
    },
} )

