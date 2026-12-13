-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/sh_sounds.lua

















local C = MRP_Cooking

local DIR = "modernlyrp/cooking/"

 
local SOUNDS = {
	 
	 
	Chop       = { { "tac_01", "tac_02", "tac_03", "tac_04" }, 65, 0.9, { 94, 108 } },
	ChopTomato = { { "tac_01", "tac_02", "tac_03", "tac_04" }, 65, 0.85, { 90, 100 } },
	Sear       = { { "saisie_01", "saisie_02" },             70, 1.0, { 96, 104 } },
	PlaceCold  = { { "pose_froid_01", "pose_froid_02" },     60, 0.8, { 96, 106 } },
	Toss       = { { "sauter_02" },                          68, 1.0, { 94, 106 } },
	Knob       = { { "manette_01" },                         55, 0.7, { 95, 108 } },
	Ignite     = { { "allumage_01" },                        65, 0.9, { 97, 103 } },
	Bin        = { { "bac_01", "bac_02" },                   60, 0.8, { 94, 108 } },
	Plate      = { { "assiette_01", "assiette_02" },         58, 0.8, { 94, 110 } },
	FridgeOpen  = { { "porte_frigo_ouvre_01", "porte_frigo_ouvre_02" }, 62, 0.85, { 96, 104 } },
	FridgeClose = { { "porte_frigo_ferme_01", "porte_frigo_ferme_02" }, 62, 0.9, { 96, 104 } },
	Ticket     = { { "ticket_01" },                          60, 0.7, { 98, 102 } },
	Bell       = { { "sonnette_01" },                        75, 0.9, { 99, 101 } },
	 
	Roll       = { { "rouleau_01", "rouleau_02" },           58, 0.8, { 92, 108 } },
	Pour       = { { "sauce_01", "sauce_02" },               58, 0.8, { 95, 105 } },
	Stir       = { { "remuer_01", "remuer_02", "remuer_03" }, 58, 0.7, { 94, 106 } },
	Drain      = { { "egoutter_01" },                        65, 0.9, { 96, 104 } },
	Plunge     = { { "plonger_01", "plonger_02" },           62, 0.85, { 96, 104 } },
	OvenOpen   = { { "porte_four_ouvre_01", "porte_four_ouvre_02" }, 64, 0.85, { 96, 104 } },
	OvenClose  = { { "porte_four_ferme_01", "porte_four_ferme_02" }, 64, 0.85, { 96, 104 } },
	OvenDing   = { { "minuterie_01" },                       72, 0.9, { 99, 101 } },
}

for name, def in pairs(SOUNDS) do
	local files = {}
	for i, f in ipairs(def[1]) do files[i] = DIR .. f .. ".ogg" end

	sound.Add({
		name = "MRPCooking." .. name,
		channel = CHAN_AUTO,
		level = def[2],
		volume = def[3],
		pitch = def[4],
		sound = #files == 1 and files[1] or files,
	})
end

 
 
 
 
 
function C.PlayAt(name, pos)
	local def = SOUNDS[name]
	if not def or CLIENT == false then return end
	local file = DIR .. def[1][math.random(#def[1])] .. ".ogg"
	sound.Play(file, pos, def[2] + 10, math.random(def[4][1], def[4][2]), def[3])
end

 
C.SizzleLoop = DIR .. "grille_boucle_01.wav"

