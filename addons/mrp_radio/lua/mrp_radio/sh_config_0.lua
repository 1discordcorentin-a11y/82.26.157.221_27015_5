-- oink.industries
-- lua source: addons/mrp_radio/lua/mrp_radio/sh_config.lua





MRP_Radio.Config = {
	 
	 
	DefaultStations = {
		{ name = "FIP", url = "https://icecast.radiofrance.fr/fip-midfi.mp3" },
		{ name = "FIP Groove", url = "https://icecast.radiofrance.fr/fipgroove-midfi.mp3" },
		{ name = "FIP Jazz", url = "https://icecast.radiofrance.fr/fipjazz-midfi.mp3" },
		{ name = "FIP Électro", url = "https://icecast.radiofrance.fr/fipelectro-midfi.mp3" },
		{ name = "FIP Rock", url = "https://icecast.radiofrance.fr/fiprock-midfi.mp3" },
		{ name = "FIP Hip-Hop", url = "https://icecast.radiofrance.fr/fiphiphop-midfi.mp3" },
		{ name = "Mouv'", url = "https://icecast.radiofrance.fr/mouv-midfi.mp3" },
		{ name = "Radio Nova", url = "https://novazz.ice.infomaniak.ch/novazz-128.mp3" },
		{ name = "NRJ", url = "https://scdn.nrjaudio.fm/adwz2/fr/30001/mp3_128.mp3" },
		{ name = "Radio Meuh", url = "https://radiomeuh.ice.infomaniak.ch/radiomeuh-128.mp3" },
	},

	MaxStations = 30,
	MaxName = 32,
	MaxURL = 200,

	




	MaxOutside = 2,
	ScanInterval = 0.25,    
	RetryDelay = 15,        

	 
	 
	FadeMin = 120,
}





MRP_Radio.PosteClass = "mrp_radio_poste"
MRP_Radio.PosteModel = "models/mark2580/gtav/electrical/hifi_01.mdl"
MRP_Radio.PosteModels = {
	"models/mark2580/gtav/electrical/hifi_01.mdl",
	"models/mark2580/gtav/electrical/hifi_02.mdl",
	"models/mark2580/gtav/electrical/hifi_03.mdl",
	"models/mark2580/gtav/electrical/hifi_05.mdl",
	"models/mark2580/gtav/electrical/table_speaker_01.mdl",
	"models/mark2580/gtav/electrical/speaker_system_01.mdl",
	"models/props_lab/citizenradio.mdl",
}







MRP_Radio.PosteModelsRemplaces = {
	["models/props/cs_office/radio.mdl"] = "models/props_lab/citizenradio.mdl",
}
MRP_Radio.PosteReach = 160        
MRP_Radio.PosteRange = 600        
MRP_Radio.PosteRangeMin = 200
MRP_Radio.PosteRangeMax = 1500

