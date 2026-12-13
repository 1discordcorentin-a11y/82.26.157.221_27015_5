-- oink.industries
-- lua source: addons/mrp_billard/lua/mrp_billard/sh_config.lua








local B = MRP_Billard

B.Config = {
	Class = "mrp_billard_table",
	ModelTable = "models/modernlyrp/billard/table.mdl",
	ModelBoule = "models/modernlyrp/billard/boule.mdl",
	ModelQueue = "models/modernlyrp/billard/queue.mdl",
	Ombre = "modernlyrp/billard/bil_ombre",

	Privilege = "mrp_billard_gerer",

	Portee = 110,        
	Laisse = 500,        
	LaisseDelai = 20,
	Diffusion = 2000,    
	ViseeHz = 12,        
	FinPause = 7,        
	SoloDelai = 240,     
	AttenteDelai = 180,  

	 
	 
	VitesseMin = 6,
	VitesseMax = 340,
	Courbe = 1.6,
}

 
function B.Vitesse(force)
	local c = B.Config
	force = math.min(math.max(force or 0, 0), 1)
	return c.VitesseMin + (c.VitesseMax - c.VitesseMin) * force ^ c.Courbe
end

 
 
B.Teintes = {
	[0] = Color(0xF3, 0xF0, 0xE6),
	Color(0xF2, 0xB4, 0x12), Color(0x1C, 0x3C, 0xA6), Color(0xCE, 0x1E, 0x22), Color(0x55, 0x26, 0x86),
	Color(0xEE, 0x66, 0x10), Color(0x0E, 0x76, 0x3C), Color(0x76, 0x1C, 0x18), Color(0x14, 0x14, 0x16),
}
for n = 9, 15 do B.Teintes[n] = B.Teintes[n - 8] end

 
B.Teintes.Tapis = Color(0x1B, 0x6A, 0x3B)
B.Teintes.Bois = Color(0x4A, 0x2C, 0x1A)
B.OmbreAlpha = 150       

 
 
B.Sons = {
	Queue = "modernlyrp/billard/queue_01.wav",
	Bille = { "modernlyrp/billard/bille_01.wav", "modernlyrp/billard/bille_02.wav" },
	Bande = "modernlyrp/billard/bande_01.wav",
	Poche = "modernlyrp/billard/poche_01.wav",
}

