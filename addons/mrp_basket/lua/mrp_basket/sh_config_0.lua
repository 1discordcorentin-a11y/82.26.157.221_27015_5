-- oink.industries
-- lua source: addons/mrp_basket/lua/mrp_basket/sh_config.lua









local B = MRP_Basket

B.Config = {
	Class = "mrp_basket_panier",
	ModelPanier = "models/modernlyrp/basket/panier_parc.mdl",
	ModelBallon = "models/modernlyrp/basket/ballon.mdl",

	Privilege = "mrp_basket_gerer",

	PorteeJouer = 260,    
	TirMin = 40,          
	TirMax = 420,         
	DeLoin = 264,         
	Laisse = 700,         
	LaisseDelai = 20,
	Diffusion = 1600,     
	FinPause = 7,         
	AttenteDelai = 180,   
	SoloDelai = 180,      

	 
	 
	 
	 
	Descente = 45,
	ArcMin = 20, ArcMax = 75,
	VMin = 225, VMax = 455,    
	Cycle = 3.6,               
	Gravite = 420,             
	DispAngle = 0.5,           
	DispVitesse = 0.006,       
	Aimant = 16,               
}

 
function B.Puissance(t)
	local c = B.Config.Cycle * 0.5
	t = math.max(tonumber(t) or 0, 0)
	local u = (t % (2 * c)) / c
	if u > 1 then u = 2 - u end
	return u
end

 
function B.Vitesse(p)
	local c = B.Config
	return c.VMin + (c.VMax - c.VMin) * math.min(math.max(p, 0), 1)
end

 
 
function B.Elevation(pitchHaut)
	local c = B.Config
	local p = math.min(math.max(pitchHaut, -60), 80)
	local e = math.deg(math.atan(2 * math.tan(math.rad(p)) + math.tan(math.rad(c.Descente))))
	return math.min(math.max(e, c.ArcMin), c.ArcMax)
end

 
B.Sons = {
	Sol = { "physics/rubber/rubber_tire_impact_hard1.wav", "physics/rubber/rubber_tire_impact_hard2.wav", "physics/rubber/rubber_tire_impact_hard3.wav" },
	Cercle = { "physics/metal/metal_solid_impact_soft1.wav", "physics/metal/metal_solid_impact_soft2.wav", "physics/metal/metal_solid_impact_soft3.wav" },
	Panneau = { "physics/metal/metal_sheet_impact_soft2.wav", "physics/metal/metal_box_impact_soft1.wav" },
	Filet = { "physics/cardboard/cardboard_box_impact_soft1.wav", "physics/cardboard/cardboard_box_impact_soft2.wav" },
	Tir = "physics/rubber/rubber_tire_impact_soft1.wav",
}

 
 
B.Teintes = {
	Vert = Color(0x22, 0x47, 0x33), Blanc = Color(0xE6, 0xE4, 0xDC), Orange = Color(0xD9, 0x5B, 0x1F),
	Ballon = Color(0xB8, 0x4E, 0x1E),
}

