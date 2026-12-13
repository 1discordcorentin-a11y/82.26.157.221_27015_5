-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/sh_anchors.lua









local F = MRP_Fentanyl

F.Anchors = {
	bags = {
		bounds = { mins = Vector(-5.53, -3.78, 0), maxs = Vector(6.28, 3.78, 8.63) },
		bones = { bag = Vector(4.86, 0.18, 0.17) },
		motions = {
			bag = {
				out = { pos = Vector(0.48, -0.32, 4.56) },
			},
		},
		attachments = { mouth = Vector(5.3, 0, 5.1) },
		dirs = { mouth = Vector(0.1, -0.07, 0.99) },
		focus = {
			mouth = { target = Vector(3.2, 0.2, 5.3), dir = Vector(0.74, -0.36, 0.57), height = 10 },
		},
	},
	binder = {
		bounds = { mins = Vector(-4.59, -8.07, 0), maxs = Vector(4.61, 8.28, 20.79) },
		attachments = { mouth = Vector(0.39, 5.2, 18.78) },
		dirs = { mouth = Vector(0.46, 0.05, 0.89) },
		focus = {
			mouth = { target = Vector(1, 2.8, 17.4), dir = Vector(0.78, 0.38, 0.5), height = 11 },
		},
	},
	drum = {
		bounds = { mins = Vector(-8.05, -7.4, 0), maxs = Vector(7.66, 7.4, 21.97) },
		bones = { lid = Vector(-7.78, 0, 20.7) },
		motions = {
			lid = {
				open = { ang = Angle(-150, 0, 0) },
			},
		},
		attachments = { mouth = Vector(6.82, 0, 21.1) },
		dirs = { mouth = Vector(0, 0, 1) },
		focus = {
			mouth = { target = Vector(-1, 0, 19.5), dir = Vector(0.8, 0.3, 0.55), height = 24 },
		},
	},
	dryer = {
		bounds = { mins = Vector(-15.08, -19, 0.04), maxs = Vector(15.48, 19, 63) },
		bones = { door = Vector(13.05, -18.05, 40), handle = Vector(13.2, 14.7, 44.5), knob = Vector(13, 4, 56.4) },
		motions = {
			door = {
				open = { ang = Angle(0, -105, 0) },
			},
			handle = {
				open = { ang = Angle(0, 0, -50) },
			},
			knob = {
				max = { ang = Angle(0, 0, -180) },
			},
		},
		attachments = {
			door = Vector(15, 0, 40),
			tray_1 = Vector(1.8, 0, 30.5),
			tray_2 = Vector(1.8, 0, 37.5),
			tray_3 = Vector(1.8, 0, 44.5),
			light = Vector(13.64, 13.8, 56.4),
		},
		dirs = {
			door = Vector(1, 0, 0),
			tray_1 = Vector(1, 0, 0),
			tray_2 = Vector(1, 0, 0),
			tray_3 = Vector(1, 0, 0),
			light = Vector(1, 0, 0),
		},
		focus = {
			door = { target = Vector(12, 0, 40.5), dir = Vector(0.9, 0.3, 0.32), height = 32 },
			panel = { target = Vector(13, 2.8, 55.8), dir = Vector(0.88, 0.2, 0.42), height = 13.5 },
		},
		display = { center = Vector(13.2, -5.4, 56.4), normal = Vector(1, 0, 0), up = Vector(0, 0, 1), w = 6.6, h = 2.6 },
		skins = { off = 0, heat = 1, done = 2 },
	},
	hood = {
		bounds = { mins = Vector(-12.89, -13.3, 0.04), maxs = Vector(12.98, 13.3, 79.56) },
		bones = { rotor = Vector(0.9, 0, 59), switch = Vector(3.74, 0, 42.8) },
		motions = {
			rotor = { spin = "r" },
			switch = {
				on = { ang = Angle(-70, 0, 0) },
			},
		},
		attachments = { intake = Vector(4.7, 0, 59), exhaust = Vector(-9.807, 0, 77.405), light = Vector(4.04, 0, 46.6) },
		dirs = { exhaust = Vector(-0.643, 0, 0.766), intake = Vector(1, 0, 0) },
		focus = {
			switch = { target = Vector(3.6, 0, 45.2), dir = Vector(0.88, 0.4, 0.22), height = 23 },
		},
		skins = { off = 0, on = 1 },
	},
	jar = {
		bounds = { mins = Vector(-3.3, -3.3, 0), maxs = Vector(3.33, 3.3, 9.6) },
		bones = { fill = Vector(0, 0, 0.6), lid = Vector(0, 0, 9.3) },
		motions = {
			fill = {
				empty = { scale = Vector(0, 0, 0) },
			},
			lid = {
				open = { pos = Vector(0, 0, 2.6), ang = Angle(0, 100, 0) },
			},
		},
		attachments = { mouth = Vector(0, 0, 9.3) },
		dirs = { mouth = Vector(0, 0, 1) },
		focus = {
			mouth = { target = Vector(0, 0, 8.6), dir = Vector(0.8, 0.3, 0.55), height = 10 },
		},
	},
	pills = {
		bounds = { mins = Vector(-4.25, -5.5, 0), maxs = Vector(4.25, 5.5, 2.75) },
		attachments = { mouth = Vector(0, -5.34, 0.3) },
		dirs = { mouth = Vector(0, -1, 0) },
		focus = {
			mouth = { target = Vector(0.6, -3.3, 0.6), dir = Vector(0.6, -0.55, 0.55), height = 8 },
			bag = { target = Vector(0, -0.2, 1), dir = Vector(0.75, 0.3, 0.6), height = 11 },
		},
	},
	ppe = {
		bounds = { mins = Vector(-7.44, -10, 0), maxs = Vector(7.53, 10, 11.85) },
		focus = {
			kit = { target = Vector(0.4, 0, 7.4), dir = Vector(0.8, 0.3, 0.55), height = 15.5 },
		},
	},
	press = {
		bounds = { mins = Vector(-12.8, -15.8, 0), maxs = Vector(12.8, 15.8, 58.96) },
		bones = {
			wheel = Vector(-1.5, 0, 51),
			punch = Vector(-1.5, 0, 37.2),
			shoe = Vector(-3.7, 0, 34.6),
			pills = Vector(8.9, 0, 26.22),
			dose = Vector(11, 12, 34.75),
		},
		motions = {
			wheel = { spin = "p" },
			punch = {
				down = { pos = Vector(0, 0, -3.2) },
			},
			shoe = {
				fwd = { pos = Vector(1.6, 0, 0) },
			},
			pills = {
				empty = { scale = Vector(0, 0, 0) },
				full = { scale = Vector(1, 1, 1) },
			},
			dose = {
				low = { ang = Angle(0, 0, 45) },
				normal = { ang = Angle(0, 0, 0) },
				high = { ang = Angle(0, 0, -45) },
			},
		},
		attachments = {
			hopper = Vector(2.5, -8.8, 58),
			out = Vector(8.9, 0, 28.32),
			die = Vector(-1.5, 0, 34.6),
			light = Vector(11.57, 12, 37.95),
		},
		dirs = {
			hopper = Vector(0, 0, 1),
			out = Vector(1, 0, 0),
			die = Vector(0, 0, 1),
			light = Vector(1, 0, 0),
			chute = Vector(0.719, 0, -0.695),
		},
		focus = {
			hopper = { target = Vector(0.5, -5.5, 52.5), dir = Vector(0.78, -0.36, 0.5), height = 22 },
			out = { target = Vector(11.5, -1.5, 29.5), dir = Vector(0.72, -0.4, 0.57), height = 25 },
			panel = { target = Vector(10.6, 10.6, 34), dir = Vector(0.86, 0.28, 0.3), height = 16 },
		},
		skins = { off = 0, run = 1, done = 2 },
	},
	reactor = {
		bounds = { mins = Vector(-15.58, -13.75, 0), maxs = Vector(15.65, 16.6, 59.88) },
		bones = {
			liquid = Vector(0, 0, 27),
			stir = Vector(0, 0, 43),
			needle = Vector(14.2, 12.6, 36.75),
			knob = Vector(14.2, 11.05, 31.1),
			valve = Vector(3, 0, 16.2),
		},
		motions = {
			liquid = {
				empty = { scale = Vector(0, 0, 0) },
				full = { scale = Vector(1, 1, 1) },
			},
			stir = { spin = "y" },
			needle = {
				max = { ang = Angle(0, 0, -270) },
			},
			knob = {
				max = { ang = Angle(0, 0, -180) },
			},
			valve = {
				open = { ang = Angle(0, 0, -90) },
			},
		},
		attachments = {
			funnel = Vector(8.8, -5.8, 52),
			spout = Vector(0, -4.2, 12),
			steam = Vector(-4.2, -4.2, 60),
			light = Vector(14.77, 14.95, 32.8),
			shelf = Vector(0, 0, 5),
		},
		dirs = {
			funnel = Vector(0.548, -0.12, 0.828),
			spout = Vector(0, 0, -1),
			steam = Vector(0, 0, 1),
			light = Vector(1, 0, 0),
			shelf = Vector(1, 0, 0),
		},
		focus = {
			pour = { target = Vector(3.5, -2.5, 47.5), dir = Vector(0.82, -0.3, 0.48), height = 24 },
			drain = { target = Vector(1, 0, 11.6), dir = Vector(0.9, 0.22, 0.32), height = 18 },
			panel = { target = Vector(14.2, 12.6, 34), dir = Vector(0.9, 0.22, 0.25), height = 15 },
		},
		skins = { off = 0, amber = 1, green = 2, red = 3 },
	},
	scale = {
		bounds = { mins = Vector(-10.8, -11.8, 0), maxs = Vector(10.8, 11.8, 37.54) },
		bones = { pan = Vector(-1, 0, 35.07) },
		motions = {
			pan = {
				down = { pos = Vector(0, 0, -0.15) },
			},
		},
		attachments = { plate = Vector(-1, 0, 35.07), display = Vector(4.31, -2.3, 32.868) },
		dirs = { plate = Vector(0, 0, 1), display = Vector(0.611, 0, 0.792) },
		focus = {
			plate = { target = Vector(0.5, 0, 37.2), dir = Vector(0.85, 0.3, 0.42), height = 18 },
		},
		display = {
			center = Vector(4.31, -2.3, 32.868),
			normal = Vector(0.611, 0, 0.792),
			up = Vector(-0.792, 0, 0.611),
			w = 6.2,
			h = 1.25,
		},
	},
	solvent = {
		bounds = { mins = Vector(-8.02, -5.53, 0), maxs = Vector(8.02, 5.53, 22) },
		bones = { cap = Vector(4.4, 0, 21.62) },
		motions = {
			cap = {
				open = { pos = Vector(0, 0, 2.4), ang = Angle(0, 120, 0) },
				off = { scale = Vector(0, 0, 0) },
			},
		},
		attachments = { mouth = Vector(4.4, 0, 21.62) },
		dirs = { mouth = Vector(0, 0, 1) },
		focus = {
			mouth = { target = Vector(2.4, 0, 19.6), dir = Vector(0.8, 0.35, 0.5), height = 13 },
		},
	},
	tray = {
		bounds = { mins = Vector(-7.9, -10.5, 0), maxs = Vector(7.9, 10.5, 4.2) },
		bones = { fill = Vector(0, 0, 0.12) },
		motions = {
			fill = {
				empty = { scale = Vector(0, 0, 0) },
			},
		},
		attachments = { mouth = Vector(7.75, 0, 4.2) },
		dirs = { mouth = Vector(1, 0, 0) },
		focus = {
			fill = { target = Vector(0, 0, 2.5), dir = Vector(0.75, 0.3, 0.6), height = 20 },
		},
		skins = { paste = 0, cake = 1 },
	},
}

