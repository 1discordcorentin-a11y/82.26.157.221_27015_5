-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/sh_zgo2_config_pot.lua





zgo2 = zgo2 or {}
zgo2.config = zgo2.config or {}
zgo2.config.Pots = {}
zgo2.config.Pots_ListID = zgo2.config.Pots_ListID or {}

local function AddPot(data)

	 
	data = zgo2.util.ConvertJobCommandToJobID(data)

	local PlantID = table.insert(zgo2.config.Pots,data)

	zgo2.config.Pots_ListID[data.uniqueid] = PlantID
	return PlantID
end








AddPot({
	boost_amount = 1,
	boost_time = 1,
	class = "zgo2_pot",
	hose = false,
	jobs = {},
	name = "Pot de Fortune",
	price = 1500,
	ranks = {},
	scale = 0.8,
	style = {
		blendmode = 0,
		color = Color(205, 180, 140, 255),
		fresnel = 0.6,
		img_color = Color(255, 255, 255, 255),
		phongboost = 0.2,
		phongexponent = 4,
		phongtint = Color(190, 175, 150, 255),
		pos_x = 0,
		pos_y = 0,
		scale = 1,
		url = "",
	},
	type = 6,
	uniqueid = "mrp_pot_p1_fortune",
	water_capacity = 300,
})

AddPot({
	boost_amount = 1,
	boost_time = 1.1,
	class = "zgo2_pot",
	hose = false,
	jobs = {},
	name = "Pot Classique",
	price = 2500,
	ranks = {},
	scale = 0.95,
	style = {
		blendmode = 0,
		color = Color(200, 112, 80, 255),
		fresnel = 0.5,
		img_color = Color(255, 255, 255, 255),
		phongboost = 0.3,
		phongexponent = 6,
		phongtint = Color(200, 112, 80, 255),
		pos_x = 0,
		pos_y = 0,
		scale = 1,
		url = "mrp_pot_classique",
	},
	type = 1,
	uniqueid = "mrp_pot_classique",
	water_capacity = 1000,
})

AddPot({
	boost_amount = 1,
	boost_time = 1.25,
	class = "zgo2_pot",
	hose = true,
	jobs = {},
	mrp_arrosage = 1.0,
	name = "Pot Auto-arrosant",
	price = 4500,
	ranks = {},
	scale = 1.0,
	style = {
		blendmode = 0,
		color = Color(244, 240, 236, 255),
		fresnel = 0.5,
		img_color = Color(255, 255, 255, 255),
		phongboost = 2,
		phongexponent = 10,
		phongtint = Color(220, 220, 225, 255),
		pos_x = 0,
		pos_y = 0,
		scale = 1,
		url = "mrp_pot_arrosant",
	},
	type = 2,
	uniqueid = "mrp_pot_arrosant",
	water_capacity = 1500,
})

AddPot({
	boost_amount = 1.45,
	boost_time = 1,
	class = "zgo2_pot",
	hose = true,
	jobs = {},
	name = "Bac Jumbo",
	price = 7500,
	ranks = {},
	scale = 1.3,
	style = {
		blendmode = 0,
		color = Color(116, 150, 104, 255),
		fresnel = 0.8,
		img_color = Color(255, 255, 255, 255),
		phongboost = 0.5,
		phongexponent = 15,
		phongtint = Color(116, 150, 104, 255),
		pos_x = 0,
		pos_y = 0,
		scale = 1,
		url = "mrp_pot_jumbo",
	},
	type = 3,
	uniqueid = "mrp_pot_jumbo",
	water_capacity = 3000,
})

AddPot({
	boost_amount = 1.35,
	boost_time = 1.2,
	class = "zgo2_pot",
	hose = true,
	jobs = {},
	name = "Cuve Hydro",
	price = 10000,
	ranks = {},
	scale = 1.0,
	style = {
		blendmode = 0,
		color = Color(160, 170, 182, 255),
		fresnel = 1,
		img_color = Color(255, 255, 255, 255),
		phongboost = 4,
		phongexponent = 40,
		phongtint = Color(200, 210, 220, 255),
		pos_x = 0,
		pos_y = 0,
		scale = 1,
		url = "mrp_pot_hydro",
	},
	type = 5,
	uniqueid = "mrp_pot_hydro",
	water_capacity = 1000,
})

AddPot({
	boost_amount = 1.35,
	boost_time = 1.25,
	class = "zgo2_pot",
	hose = true,
	jobs = {},
	mrp_arrosage = 2.0,
	name = "Station Autonome",
	price = 11000,
	ranks = {},
	scale = 1.05,
	style = {
		blendmode = 0,
		color = Color(86, 86, 98, 255),
		fresnel = 0.9,
		img_color = Color(255, 255, 255, 255),
		phongboost = 2,
		phongexponent = 25,
		phongtint = Color(170, 170, 185, 255),
		pos_x = 0,
		pos_y = 0,
		scale = 1,
		url = "mrp_pot_autonome",
	},
	type = 2,
	uniqueid = "mrp_pot_autonome",
	water_capacity = 2500,
})

AddPot({
	boost_amount = 1.4,
	boost_time = 1.3,
	class = "zgo2_pot",
	hose = true,
	jobs = {},
	mrp_arrosage = 3.0,
	name = "Écrin Ultra",
	price = 12000,
	ranks = {
		ultra = true,
	},
	scale = 1.05,
	style = {
		blendmode = 0,
		color = Color(70, 66, 74, 255),
		fresnel = 1,
		img_color = Color(255, 255, 255, 255),
		phongboost = 3,
		phongexponent = 30,
		phongtint = Color(245, 162, 125, 255),
		pos_x = 0,
		pos_y = 0,
		scale = 1,
		url = "mrp_pot_ultra",
	},
	type = 4,
	uniqueid = "mrp_pot_ultra",
	water_capacity = 4000,
})

