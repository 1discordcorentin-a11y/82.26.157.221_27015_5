-- oink.industries
-- lua source: addons/mrp_printer/lua/mrp_printer/sh_anchors.lua









local P = MRP_Printer

P.Anchors = {
	printer = {
		bounds = { mins = Vector(-13.47, -21.43, 0), maxs = Vector(13.12, 20.78, 26.23) },
		bones = {
			drum = Vector(0.6, 0, 12.8),
			roller = Vector(4.4, 0, 9.105),
			idler = Vector(4.4, 0, 7.095),
			head = Vector(1.4, 0, 18.9),
			stack_1 = Vector(-0.65, 16.8, 22.68),
			stack_2 = Vector(-0.65, 16.8, 23.73),
			stack_3 = Vector(-0.65, 16.8, 24.78),
			fan = Vector(-12.28, 0, 13),
		},
		motions = {
			drum = { spin = "p", rate = 72 },
			roller = { spin = "p", rate = 338 },
			idler = { spin = "p", rate = -355.8 },
			head = {
				left = { pos = Vector(0, -4, 0) },
				right = { pos = Vector(0, 4, 0) },
				period = 2.6,
			},
			stack_1 = {
				fill = { 0, 0.333 },
			},
			stack_2 = {
				fill = { 0.333, 0.667 },
			},
			stack_3 = {
				fill = { 0.667, 1 },
			},
			fan = { spin = "r", rate = 720 },
		},
		attachments = {
			screen = Vector(9.965, -14.55, 18.235),
			out = Vector(12, 0, 6.05),
			vent_1 = Vector(-3.4, -20.7, 15.4),
			vent_2 = Vector(-3.4, -20.7, 11.8),
			status = Vector(7.25, 0, 21.65),
		},
		screen = {
			origin = Vector(9.012, -19.885, 21.79),
			right = Vector(0, 1, 0),
			down = Vector(0.259, 0, -0.966),
			width = 10.67,
			height = 7.36,
		},
		vents = { { pos = Vector(-3.4, -20.9, 15.4), dir = Vector(0, -1, 0.35) }, { pos = Vector(-3.4, -20.9, 11.8), dir = Vector(0, -1, 0.15) } },
		paper = { speed = 1 },
		skins = { peinture = 0, bronze = 1, argent = 2, ["or"] = 3, emeraude = 4, platine = 5, diamant = 6 },
	},
	rack = {
		bounds = { mins = Vector(-18.62, -57.8, 0), maxs = Vector(16.83, 57.8, 104.82) },
		bones = {
			fan_1 = Vector(-18.2, -31.85, 19.6),
			fan_2 = Vector(-18.2, 31.85, 19.6),
			fan_3 = Vector(-18.2, -31.85, 50.6),
			fan_4 = Vector(-18.2, 31.85, 50.6),
			fan_5 = Vector(-18.2, -31.85, 81.6),
			fan_6 = Vector(-18.2, 31.85, 81.6),
		},
		motions = {
			fan_1 = { spin = "r", rate = 600 },
			fan_2 = { spin = "r", rate = 600 },
			fan_3 = { spin = "r", rate = 600 },
			fan_4 = { spin = "r", rate = 600 },
			fan_5 = { spin = "r", rate = 600 },
			fan_6 = { spin = "r", rate = 600 },
		},
		attachments = {
			printer_1 = Vector(1.8, -31.85, 4.6),
			printer_2 = Vector(1.8, 31.85, 4.6),
			printer_3 = Vector(1.8, -31.85, 35.6),
			printer_4 = Vector(1.8, 31.85, 35.6),
			printer_5 = Vector(1.8, -31.85, 66.6),
			printer_6 = Vector(1.8, 31.85, 66.6),
			screen = Vector(16.05, 0, 56.9),
		},
		screen = {
			origin = Vector(16.05, -7.087, 62.51),
			right = Vector(0, 1, 0),
			down = Vector(0, 0, -1),
			width = 14.173,
			height = 11.22,
		},
		skins = { base = 0 },
	},
}

