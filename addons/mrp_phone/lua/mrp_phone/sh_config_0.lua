-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/sh_config.lua








local P = MRP_Phone

P.Version = "1.1.0"
P.Class = "mrp_phone"








P.Model = {
	path   = "models/iphone17pro/iphone17pro.mdl",
	screen = 16,                                   
	outer  = { y = 1.689, z = 3.20275 },           
	 
	 
	glass  = { y = 1.374, z = 2.9116, r = 0.46 },  
	nudge  = 1,                                    
}

P.NET = {
	Req      = "mrp_phone.Req",        
	Res      = "mrp_phone.Res",        
	Push     = "mrp_phone.Push",       
	Ready    = "mrp_phone.Ready",      
	Prefs    = "mrp_phone.Prefs",      
	Save     = "mrp_phone.Save",       
	Notif    = "mrp_phone.Notif",      
	History  = "mrp_phone.History",    
	Dismiss  = "mrp_phone.Dismiss",    
	Up       = "mrp_phone.Up",         
	Down     = "mrp_phone.Down",       
}

P.Limits = {
	Args     = 2048,     
	ArgsRaw  = 16384,    
	Prefs    = 8192,     
	PrefsRaw = 32768,
	Id       = 32,       
	Pages    = 5,        
	Dock     = 4,
	Folder   = 9,        
	FolderName = 20,     
	Url      = 250,
	History  = 60,       
	Keep     = 7 * 86400,
	Title    = 48,
	Text     = 220,
	Timeout  = 8,        
	Ref      = 48,       
	Msg      = 280,      
	MsgPerMin = 20,      
	Thread   = 80,       
	Threads  = 40,       
}

 
P.Grids = {
	{ id = "4x6", name = "4 × 6", cols = 4, rows = 6 },
	{ id = "4x5", name = "4 × 5", cols = 4, rows = 5 },
	{ id = "5x6", name = "5 × 6", cols = 5, rows = 6 },
}
P.GridById = {}
for _, g in ipairs(P.Grids) do P.GridById[g.id] = g end

 
 
P.IconStyles = {
	{ id = "app",    name = "Couleurs" },
	{ id = "accent", name = "Accent" },
	{ id = "glass",  name = "Verre" },
}

P.TextSizes = {
	{ id = "s", name = "Petit" },
	{ id = "m", name = "Normal" },
	{ id = "l", name = "Grand" },
}






P.Tones = {
	{ id = "cristal", name = "Cristal",    sound = "modernlyrp/phone/tone_cristal_01.ogg", fallback = "Info" },
	{ id = "marimba", name = "Marimba",    sound = "modernlyrp/phone/tone_marimba_01.ogg", fallback = "Success" },
	{ id = "bulle",   name = "Bulle",      sound = "modernlyrp/phone/tone_bulle_01.ogg",   fallback = "Select" },
	{ id = "cloche",  name = "Cloche",     sound = "modernlyrp/phone/tone_cloche_01.ogg",  fallback = "Info" },
	{ id = "bips",    name = "Bips",       sound = "modernlyrp/phone/tone_bips_01.ogg",    fallback = "Warning" },
	{ id = "brand",   name = "ModernlyRP", sound = "Brand" },
	 
	{ id = "harpe",   name = "Harpe",      sound = "modernlyrp/phone/tone_harpe_01.ogg",   fallback = "Success" },
	{ id = "velours", name = "Velours",    sound = "modernlyrp/phone/tone_velours_01.ogg", fallback = "Info" },
}




P.Sounds = {
	out      = { sound = "modernlyrp/phone/phone_out_01.ogg", fallback = "Open" },     
	["in"]   = { sound = "modernlyrp/phone/phone_in_01.ogg",  fallback = "Close" },    
	unlock   = { sound = "modernlyrp/phone/unlock_01.ogg",    fallback = "ToggleOn" },
	lock     = { sound = "modernlyrp/phone/lock_01.ogg",      fallback = "ToggleOff" },
	appOpen  = { sound = "modernlyrp/phone/app_open_01.ogg",  fallback = "Open" },
	appClose = { sound = "modernlyrp/phone/app_close_01.ogg", fallback = "Close" },
	msgSent  = { sound = "modernlyrp/phone/msg_sent_01.ogg",  fallback = "Click" },
	msgIn    = { sound = "modernlyrp/phone/msg_in_01.ogg",    fallback = "Select" },
	connect  = { sound = "modernlyrp/phone/call_connect_01.ogg", fallback = "Success" },
	hangup   = { sound = "modernlyrp/phone/call_end_01.ogg",  fallback = "Close" },
	post     = { sound = "modernlyrp/phone/post_01.ogg",      fallback = "Success" },
	sos      = { sound = "modernlyrp/phone/sos_01.ogg",       fallback = "Danger" },
}

 
P.Loops = {
	ring = "modernlyrp/phone/call_ring_loop_01.wav",
	back = "modernlyrp/phone/call_back_loop_01.wav",
}

P.ToneById = {}
for _, t in ipairs(P.Tones) do P.ToneById[t.id] = t end






P.Premium = {
	wall  = { nuees = true, nebuleuse = true, abysses = true, orage = true, crepuscule = true },
	tone  = { harpe = true, velours = true },
	frame = { accent = true },
	url   = true,         
	grid  = { ["5x6"] = true },
}





P.Defaults = {
	accent  = "brand",
	wall    = "aube",
	url     = "",
	frame   = "argent",
	shape   = "squircle",
	icons   = "app",
	labels  = true,
	grid    = "4x6",
	text    = "m",
	size    = 1,
	tone    = "cristal",
	silent  = false,
	lockNotifs = true,
}

