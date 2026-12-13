-- oink.industries
-- lua source: addons/mrp_flechettes/lua/mrp_flechettes/sh_config.lua









local F = MRP_Flechettes

F.Config = {
	Class = "mrp_flechettes_cible",
	ModelCible = "models/modernlyrp/flechettes/cible.mdl",
	ModelFleche = "models/modernlyrp/flechettes/fleche.mdl",

	Privilege = "mrp_flechettes_gerer",

	Recul = 70,           
	LargeurTir = 30,      
	PorteeJouer = 170,    
	Laisse = 420,         
	LaisseDelai = 20,
	Diffusion = 1600,     
	Pause = 1.8,          
	FinPause = 7,         
	AttenteDelai = 180,   
	SoloDelai = 240,      
	Vol = 0.34,           

	 
	 
	 
	 
	DeriveMax = 1.5,
	DeriveMin = 0.28,
	Calme = 0.85,         
	Tenue = 2.3,          
	Tremble = 0.75,       
	Disp = 0.26,
	Rebond = 0.15,        
}

 
function F.Amplitude(t)
	local c = F.Config
	t = math.max(t or 0, 0)
	if t < c.Calme then
		local u = t / c.Calme
		u = u * u * (3 - 2 * u)
		return c.DeriveMax + (c.DeriveMin - c.DeriveMax) * u
	end
	if t < c.Tenue then return c.DeriveMin end
	return math.min(c.DeriveMax * 1.2, c.DeriveMin + (t - c.Tenue) * c.Tremble)
end

 
function F.Derive(graine, t)
	local a = F.Amplitude(t)
	local p1 = (graine % 97) / 97 * math.pi * 2
	local p2 = (graine % 89) / 89 * math.pi * 2
	local du = math.sin(t * 2.3 + p1) * 0.85 + math.sin(t * 5.9 + p2) * 0.15
	local dv = math.sin(t * 3.1 + p2) * 0.8 + math.sin(t * 7.3 + p1) * 0.2
	return du * a, dv * a
end

 
function F.Stabilite(t)
	local c = F.Config
	return math.Clamp(1 - (F.Amplitude(t) - c.DeriveMin) / (c.DeriveMax - c.DeriveMin), 0, 1)
end

 
 
 
F.Teintes = {
	Noir = Color(0x1F, 0x1D, 0x1B), Creme = Color(0xD6, 0xC6, 0x9E),
	Rouge = Color(0xB4, 0x24, 0x2A), Vert = Color(0x1C, 0x76, 0x44),
	Bois = Color(0x4A, 0x24, 0x14), Liege = Color(0x98, 0x68, 0x40),
	Ailettes = { Color(0xC6, 0x1F, 0x26), Color(0x1F, 0x5B, 0xB4) },
}

 
 
F.Sons = {
	Lancer = "modernlyrp/flechettes/lancer_01.wav",
	Sisal = { "modernlyrp/flechettes/sisal_01.wav", "modernlyrp/flechettes/sisal_02.wav" },
	Fil = "modernlyrp/flechettes/fil_01.wav",
	Bois = "modernlyrp/flechettes/bois_01.wav",
	Sol = "modernlyrp/flechettes/sol_01.wav",
	Retirer = "modernlyrp/flechettes/retirer_01.wav",
}

