-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/sh_anchors.lua









local G = MRP_GPS

G.Anchors = {
	dart = {
		bounds = { mins = Vector(-3.73, -0.98, -0.98), maxs = Vector(0, 0.98, 1.02) },
		attachments = { light = Vector(-3.72, 0, 0), trail = Vector(-3.6, 0, 0) },
		dirs = { trail = Vector(-1, 0, 0), light = Vector(-1, 0, 0) },
		skins = { off = 0, green = 1, red = 2 },
	},
	launcher_c = {
		bounds = { mins = Vector(-5.92, -2.89, -5.27), maxs = Vector(18.6, 2.21, 5.48) },
		bones = {
			trigger = Vector(1.25, 0, -0.2),
			safety = Vector(-0.4, 1.95, 1.2),
			needle = Vector(11.4, 0.98, 0.82),
			cassette = Vector(3.6, 0, -0.45),
			lever = Vector(3.3, 1.55, -0.1),
			dart1 = Vector(5.87, 0, -1.7),
			dart2 = Vector(9.77, 0, -1.7),
			dart3 = Vector(5.87, 0, -3.75),
			dart4 = Vector(9.77, 0, -3.75),
		},
		motions = {
			trigger = {
				pull = { ang = Angle(15, 0, 0) },
			},
			safety = {
				fire = { ang = Angle(-60, 0, 0) },
			},
			needle = {
				max = { ang = Angle(-270, 0, 0) },
			},
			cassette = {
				out = { pos = Vector(0, 0, -4) },
			},
			lever = {
				open = { ang = Angle(-30, 0, 0) },
			},
			dart1 = {
				empty = { scale = Vector(0, 0, 0) },
			},
			dart2 = {
				empty = { scale = Vector(0, 0, 0) },
			},
			dart3 = {
				empty = { scale = Vector(0, 0, 0) },
			},
			dart4 = {
				empty = { scale = Vector(0, 0, 0) },
			},
		},
		attachments = {
			muzzle = Vector(18.65, 0, 3),
			screen = Vector(-5.52, 0, 3.05),
			light = Vector(-3.6, 1.22, 4.98),
			laser = Vector(16.65, -1.92, 2.7),
		},
		dirs = { muzzle = Vector(1, 0, 0), laser = Vector(1, 0, 0), light = Vector(0, 0, 1), screen = Vector(-1, 0, 0) },
		display = {
			center = Vector(-5.49, 0, 3.05),
			normal = Vector(-1, 0, 0),
			up = Vector(0, 0, 1),
			right = Vector(0, -1, 0),
			w = 2.7,
			h = 1.7,
		},
		skins = { off = 0, green = 1, amber = 2, red = 3 },
	},
	traceur = {
		bounds = { mins = Vector(-6.17, -2.64, -5.56), maxs = Vector(18.6, 1.65, 5.29) },
		bones = {
			trigger = Vector(1.25, 0, -0.2),
			safety = Vector(-0.75, 1, 0.85),
			needle = Vector(12.95, 0.8, 0.55),
			cassette = Vector(3.6, 0, -0.45),
			lever = Vector(3.05, 1.02, 0.15),
			dart1 = Vector(5.87, 0, -1.7),
			dart2 = Vector(9.77, 0, -1.7),
			dart3 = Vector(5.87, 0, -3.75),
			dart4 = Vector(9.77, 0, -3.75),
		},
		motions = {
			trigger = {
				pull = { ang = Angle(15, 0, 0) },
			},
			safety = {
				fire = { ang = Angle(-60, 0, 0) },
			},
			needle = {
				max = { ang = Angle(-270, 0, 0) },
			},
			cassette = {
				out = { pos = Vector(0, 0, -4) },
			},
			lever = {
				open = { ang = Angle(-30, 0, 0) },
			},
			dart1 = {
				empty = { scale = Vector(0, 0, 0) },
			},
			dart2 = {
				empty = { scale = Vector(0, 0, 0) },
			},
			dart3 = {
				empty = { scale = Vector(0, 0, 0) },
			},
			dart4 = {
				empty = { scale = Vector(0, 0, 0) },
			},
		},
		attachments = {
			muzzle = Vector(18.65, 0, 3),
			screen = Vector(-5.88, 0, 3.05),
			light = Vector(-5.05, 0.98, 4.65),
			laser = Vector(16.35, -2.01, 3.3),
		},
		dirs = { muzzle = Vector(1, 0, 0), laser = Vector(1, 0, 0), light = Vector(0, 0, 1), screen = Vector(-1, 0, 0) },
		display = {
			center = Vector(-5.785, 0, 3.05),
			normal = Vector(-1, 0, 0),
			up = Vector(0, 0, 1),
			right = Vector(0, -1, 0),
			w = 2.7,
			h = 1.7,
		},
		skins = { off = 0, green = 1, amber = 2, red = 3 },
	},
	tracker = {
		bounds = { mins = Vector(-1.51, -1.3, 0), maxs = Vector(1.51, 1.3, 1.1) },
		attachments = { light = Vector(1.02, 0.42, 1.12) },
		dirs = { light = Vector(0, 0, 1) },
		skins = { off = 0, green = 1, red = 2 },
	},
	tracker_box = {
		bounds = { mins = Vector(-2.5, -1.8, 0), maxs = Vector(2.5, 1.8, 1.37) },
	},
}

