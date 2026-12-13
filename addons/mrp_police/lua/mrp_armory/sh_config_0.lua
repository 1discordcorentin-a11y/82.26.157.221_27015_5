-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_armory/sh_config.lua









local A = MRP_Armory

A.Class      = "mrp_armory"

A.Privilege      = "mrp_armory_manage"    
A.AlertPrivilege = "mrp_armory_alert"     

A.SyncCatalog = "mrp_armory.catalog"
A.SyncState   = "mrp_armory.state"
A.SyncArmor   = "mrp_armory.armor"      

A.Net = {
	Open    = "mrp_armory.Open",       
	Rob     = "mrp_armory.Rob",        
	Loan    = "mrp_armory.Loan",       
	Return  = "mrp_armory.Return",     
	Supply  = "mrp_armory.Supply",     
	Alert   = "mrp_armory.Alert",      
	Take    = "mrp_armory.Take",       
	Save    = "mrp_armory.Save",       
	Delete  = "mrp_armory.Delete",     
	Armor   = "mrp_armory.Armor",      
	Mount   = "mrp_armory.Mount",      
	Prefs   = "mrp_armory.Prefs",      
	Ammo    = "mrp_armory.Ammo",       
}

A.Limits = {
	items    = 48,     
	name     = 32,     
	stock    = 50,     
	ammo     = 1000,   
	weight   = 4,      
	rank     = 999999,  
	jobs     = 24,     
	take     = 12,     
	kit      = 48,     
	prefs    = 32,     
}

A.SerialPrefix = "RPD-"

 
A.UseRange = 140

 
A.DefaultArmoryModel = "models/player/police.mdl"

 
function A.FormatSerial(n)
	return A.SerialPrefix .. ("%05d"):format(tonumber(n) or 0)
end

