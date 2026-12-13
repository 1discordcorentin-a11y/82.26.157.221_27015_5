-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/sh_vrais_noms.lua
 
 
 
 

MW2TFA.RealNames = MW2TFA.RealNames or {}
MW2TFA.RealConversionNames = MW2TFA.RealConversionNames or {}

local noms = {
	 
	mg_glock = "Glock 21",               
	mg_m9 = "Beretta M9A3",              
	mg_p320 = "SIG Sauer P320",          
	mg_makarov = "Makarov PM",           
	mg_deagle = "Desert Eagle",          
	mg_m1911 = "Colt M1911",             
	mg_357 = "S&W 686",                  

	 
	mg_mpapa5 = "H&K MP5",               
	mg_mpapa7 = "H&K MP7",               
	mg_papa90 = "FN P90",                
	mg_uzulu = "IMI Uzi",                
	mg_beta = "PP-19 Bizon",             
	mg_victor = "KRISS Vector",          
	mg_secho = "CZ Scorpion Evo 3",      
	mg_augolf = "Steyr AUG",             

	 
	mg_mike4 = "Colt M4A1",              
	mg_akilo47 = "AK-47",                
	mg_anovember94 = "AN-94",            
	mg_falpha = "FAMAS",                 
	mg_falima = "FN FAL",                
	mg_galima = "IWI Galil ACE",         
	mg_mcharlie = "SIG MCX Virtus",      
	mg_scharlie = "FN SCAR-H",           
	mg_sierra552 = "SIG SG 552",         

	 
	mg_kilo98 = "Mauser Kar98k",         
	mg_mike14 = "Mk 14 EBR",             
	mg_sbeta = "Marlin 1895",            
	mg_delta = "SVD Dragunov",           
	mg_alpha50 = "AI AX50",              
	mg_hdromeo = "Desert Tech HTI",      
	mg_xmike109 = "Barrett XM109",       
	mg_romeo700 = "Remington 700",       
	mg_lee = "Lee-Enfield No. 4",        
	mg_crossbow = "Arbalète",            

	 
	mg_mkilo3 = "M249 SAW",              
	mg_kilo121 = "H&K MG5",              
	mg_mgolf36 = "H&K MG36",             
	mg_mgolf34 = "MG 34",                
	mg_pkilo = "PKM",                    

	 
	mg_romeo870 = "Remington 870",       
	mg_charlie725 = "Browning Citori",   
	mg_dpapa12 = "SM DP-12",             
	mg_oscar12 = "Fostech Origin 12",    

	 
	mg_rpapa7_mwii = "RPG-7",            

	 
	mg_tac_knife = "Couteau de combat",  
	mg_karambit = "Karambit",            
}

for class, nom in pairs(noms) do
	MW2TFA.RealNames[class] = nom
end

 
 
MW2TFA.RealConversionNames["Sorokin"] = "Makarov PM auto"

 
for class, data in pairs(MW2TFA.Weapons or {}) do
	if MW2TFA.RealNames[class] then
		data.PrintName = MW2TFA.RealNames[class]
	end
end

