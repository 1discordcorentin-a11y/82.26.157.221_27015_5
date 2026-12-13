-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/autorun/mw2tfa_skins.lua
 
 
AddCSLuaFile()

if not MW2TFA or not MW2TFA.AddCustomizationSlot then include("autorun/mw2tfa_init.lua") end

if MW2TFA and MW2TFA.AddCustomizationSlot then
	MW2TFA.AddCustomizationSlot("mg_oscar12", {"att_skin_default", "att_skin_oscar12_galaxie", "att_skin_oscar12_aurore", "att_skin_oscar12_magma", "att_skin_oscar12_abysses", "att_skin_oscar12_toxique", "att_skin_oscar12_supernova", "att_skin_oscar12_glace"})
	MW2TFA.AddCustomizationSlot("mg_deagle", {"att_skin_default", "att_skin_deagle_orliquide", "att_skin_deagle_dragon", "att_skin_deagle_amethyste", "att_skin_deagle_plasma", "att_skin_deagle_ocean", "att_skin_deagle_soleilnoir", "att_skin_deagle_venin"})
	MW2TFA.AddCustomizationSlot("mg_secho", {"att_skin_default", "att_skin_secho_ferrofluide", "att_skin_secho_lucioles", "att_skin_secho_tigre", "att_skin_secho_kaleidoscope"})
	MW2TFA.AddCustomizationSlot("mg_scharlie", {"att_skin_default", "att_skin_scharlie_topographie", "att_skin_scharlie_paon", "att_skin_scharlie_encre", "att_skin_scharlie_sakura"})
	MW2TFA.AddCustomizationSlot("mg_mkilo3", {"att_skin_default", "att_skin_mkilo3_damas", "att_skin_mkilo3_ondechoc", "att_skin_mkilo3_zebre", "att_skin_mkilo3_braises"})
	MW2TFA.AddCustomizationSlot("mg_mike14", {"att_skin_default", "att_skin_mike14_damasglace", "att_skin_mike14_jade", "att_skin_mike14_lagon", "att_skin_mike14_nuiturbaine"})
	MW2TFA.AddCustomizationSlot("mg_alpha50", {"att_skin_default", "att_skin_alpha50_marbreroyal", "att_skin_alpha50_thermique", "att_skin_alpha50_resonance", "att_skin_alpha50_cameleon"})
end

