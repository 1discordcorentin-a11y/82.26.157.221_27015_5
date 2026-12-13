-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_anchors.lua







local M = MRP_Miner
M.Anchors = M.Anchors or {}

M.Anchors["crate"] = {
		bones = {
			lid = Vector(0, -11, 20),
	},
		lid = {
			open_deg = 105,
	},
		fx = {
			floor = Vector(0, 0, 1.2),
	},
}

M.Anchors["crusher"] = {
		bones = {
			roller_l = Vector(0, -7.3, 46),
			roller_r = Vector(0, 7.3, 46),
			flywheel = Vector(-19, 7.3, 46),
	},
		screen = {
			center = Vector(12.62, -31, 43.4),
			normal = Vector(1, 0, 0),
			w = 9.4,
			h = 15,
	},
		power = Vector(6.2, -33.2, 62.55),
		beacon = Vector(7.5, -28.3, 60.9),
		fx = {
			dust = Vector(0, 0, 54),
			piles_from = Vector(24, 0, 18),
			piles_to = Vector(33, 0, 18),
	},
		bbox = { Vector(37.53, -37.35, 0), Vector(-24.1, 29.87, 98) },
}

M.Anchors["hub"] = {
		bones = {

	},
		screen = {
			center = Vector(25.5, -40.12, 50.4),
			normal = Vector(0, -1, 0),
			w = 9.4,
			h = 15,
	},
		power = Vector(22.2, -35.5, 67.07),
		beacon = Vector(29.1, -35.8, 65.4),
		fx = {
			dump = Vector(0, 0, 55),
			grizzly = Vector(0, 0, 44.3),
			vibrator = Vector(0.4, -23.2, 36.1),
			p1_from = Vector(0, 28.5, 18),
			p1_to = Vector(0, 36, 18),
			p2_from = Vector(-28.5, 0, 18),
			p2_to = Vector(-36, 0, 18),
			p3_from = Vector(28.5, 0, 18),
			p3_to = Vector(36, 0, 18),
	},
}

M.Anchors["packer"] = {
		bones = {
			arm_base = Vector(8, 19, 27.5),
			arm_upper = Vector(8, 19, 32),
			arm_fore = Vector(8, 19, 50),
			arm_wrist = Vector(8, 19, 66),
			arm_hand = Vector(8, 19, 67.5),
			cup_l = Vector(10.4, 19, 69.1),
			cup_r = Vector(5.6, 19, 69.1),
			crate = Vector(8, 0, 6.1),
			lid = Vector(8, -11, 26.1),
	},
		screen = {
			center = Vector(23.42, 18.5, 34.4),
			normal = Vector(1, 0, 0),
			w = 9.4,
			h = 15,
	},
		power = Vector(22.8, 18.5, 15.6),
		beacon = Vector(20.2, 18.5, 47.5),
		arm = {
			l1 = 18,
			l2 = 16,
			grip = 6.97,
			squash = 0.2,
			ingot_scale = 0.53,
	},
		lid = {
			open_deg = 105,
	},
		fx = {
			shoulder = Vector(8, 19, 32),
			pick = Vector(-10, 0, 23),
			crate_floor = Vector(8, 0, 7.3),
			table_end = Vector(-14, 0, 23),
			idle = Vector(6, 4, 36),
			exit = Vector(34, 0, 6.1),
	},
}

M.Anchors["plant"] = {
		bones = {
			shaft = Vector(5, 13.3, 38),
	},
		screen = {
			center = Vector(48.37, 64, 48.4),
			normal = Vector(1, 0, 0),
			w = 9.4,
			h = 15,
	},
		beacon = Vector(44, 84.5, 65.9),
		ramp = { -90, -5 },
		line = { Vector(-45.5, 60, 150), Vector(-45.5, 73.25, 150), Vector(-45.5, 86.5, 150) },
		drop = Vector(-43.225, 66.6, 137.1),
		fx = {
			smoke = Vector(-35, -75, 229),
			fire = Vector(27.28, -41, 33.5),
			ramp = Vector(5, -90, 76),
			coal_in = Vector(36, -76, 46),
			bunker_in = Vector(5, -83.3, 65),
			peephole = Vector(26.1, -41, 46),
			steam_valve = Vector(14.4, -7.2, 49),
	},
		shaft = {
			axis = Vector(0, 1, 0),
			rim_radius = 9.6,
			guard_inner_radius = 11.1,
	},
		hand_hopper = {
			lo = Vector(46, -84.5, 46),
			hi = Vector(26, -67.5, 46),
			rim_z = 46,
	},
		walkway = {
			deck_z = 14,
			lo = Vector(34.6, -14, 14),
			hi = Vector(19, 50, 14),
			step1_z = 6.667,
			step2_z = 10.333,
	},
}

M.Anchors["pole"] = {
		wires = { Vector(18, 0, 150), Vector(0, 0, 150.3), Vector(-18, 0, 150) },
		drop = Vector(0, -2.275, 137.1),
		box = Vector(5.3, 0, 64.5),
}

M.Anchors["press"] = {
		bones = {
			ram = Vector(0, 0, 41),
	},
		ram = {
			axis = Vector(0, 0, 1),
			rest = 7,
			strike = -1,
			die_bottom_z = 38.5,
			die_footprint = { 7, 15 },
			die_y = { -9.5, 5.5 },
	},
		screen = {
			center = Vector(14.62, -29, 47.4),
			normal = Vector(1, 0, 0),
			w = 9.4,
			h = 15,
	},
		power = Vector(4.5, -29, 56.1),
		beacon = Vector(9.2, -31.5, 62.4),
		fx = {
			moulds = { Vector(1, -10, 32.3), Vector(1, 0, 32.3), Vector(1, 10, 32.3) },
			pour = { Vector(-7.3, -10, 36.4), Vector(-7.3, 0, 36.4), Vector(-7.3, 10, 36.4) },
			pour_dir = Vector(0.832, 0, -0.555),
			tundish_in = Vector(-21, 0, 50),
			table_end = Vector(36, 0, 23),
			chute_top = Vector(12.6, 0, 34.96),
			chute_foot = Vector(24.2, 0, 23),
			sight = { Vector(-21, -12.3, 46.85), Vector(-21, 12.3, 46.85) },
	},
		mould = {
			size = Vector(-18, 7.8, 2.7),
			floor = 32.3,
			top = 35,
	},
}

M.Anchors["smelter"] = {
		bones = {
			lid = Vector(-20.5, 0, 53),
	},
		screen = {
			center = Vector(12.62, 30, 34.4),
			normal = Vector(1, 0, 0),
			w = 9.4,
			h = 15,
	},
		power = Vector(7.2, 32.6, 52.6),
		beacon = Vector(7.5, 27.2, 50.9),
		fx = {
			lava = Vector(0, 0, 30),
			mouth = Vector(0, 0, 52),
			spout_tip = Vector(31, 0, 20.5),
			hopper_in = Vector(0, -29.75, 64.9),
			stack_top = Vector(-14, 22, 91),
	},
		lid = {
			axis = Vector(0, 1, 0),
			open_deg = -90,
			max_deg = -95,
	},
		cavity = {
			radius = 10.6,
			floor = 26,
			mouth = 52,
	},
}

M.Anchors["splitter"] = {
		bones = {
			turret = Vector(0, 0, 18),
	},
		screen = {
			center = Vector(23.267, -23.267, 44.4),
			normal = Vector(0.707, -0.707, 0),
			w = 9.4,
			h = 15,
	},
		power = Vector(22.83, -22.83, 28.6),
		beacon = Vector(20.88, -20.88, 57.3),
		fx = {
			deck = Vector(0, 0, 18.1),
	},
}

