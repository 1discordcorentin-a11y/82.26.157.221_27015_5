-- oink.industries
-- lua source: addons/mrp_npcstore/lua/mrp_npcstore/cl_backdrop.lua



























local PANEL = {}













local ICONS = {
	{ icon = "food",   tone = "Success" },
	{ icon = "heart",  tone = "Danger" },
	{ icon = "wallet", tone = "Warning" },
	{ icon = "money",  tone = "Success" },
	{ icon = "star",   tone = "Warning" },
	{ icon = "bank",   tone = "Primary" },
	{ icon = "shield", tone = "Primary" },
	{ icon = "ammo",   tone = "Danger" },
}

local ICON_COUNT = 26









local function seeded(seed)
	local state = seed

	return function(min, max)
		state = (state * 1103515245 + 12345) % 2147483648

		return min + (state / 2147483648) * (max - min)
	end
end

function PANEL:Init()
	self.m_start = RealTime()
	self.m_icons = {}

	local rand = seeded(7)

	for index = 1, ICON_COUNT do
		local def = ICONS[(index - 1) % #ICONS + 1]

		self.m_icons[index] = {
			icon  = def.icon,
			tone  = def.tone,
			x     = rand(0.02, 0.98),
			y     = rand(0, 1),
			size  = rand(14, 34),
			speed = rand(0.008, 0.026),
			sway  = rand(5, 18),
			phase = rand(0, math.pi * 2),
			alpha = rand(0.10, 0.22),
		}
	end

	self.m_theme = nil
end

 
function PANEL:Resolve()
	if self.m_theme == MRP.ThemeSerial then return end

	self.m_theme = MRP.ThemeSerial

	local dark = MRP.IsDark()

	 
	 
	 
	self.m_iconCols = self.m_iconCols or {}

	for _, name in ipairs({ "Primary", "Success", "Warning", "Danger" }) do
		local base = MRP.Color[name]
		local col = self.m_iconCols[name] or Color(base.r, base.g, base.b)

		col.r, col.g, col.b = base.r, base.g, base.b

		self.m_iconCols[name] = col
	end

	 
	 
	 
	 
	self.m_fade = dark and 0.5 or 1
end

function PANEL:Paint(w, h)
	self:Resolve()

	local time = RealTime() - self.m_start
	local radius = MRP.S(MRP.Radius.LG)

	 
	 
	MRP.Draw.Mask(function()
		MRP.Draw.RoundedBox(0, 0, w, h, radius, color_white)
	end, function()
		 
		for _, part in ipairs(self.m_icons) do
			 
			 
			local y = (part.y - time * part.speed) % 1
			local x = part.x * w + math.sin(time * 0.4 + part.phase) * MRP.S(part.sway)

			 
			 
			local fade = math.min(1, y * 6, (1 - y) * 6)
			local size = MRP.S(part.size)

			local col = self.m_iconCols[part.tone]

			col.a = math.floor(255 * part.alpha * fade * self.m_fade)

			MRP.Icon(part.icon, x - size / 2, y * h - size / 2, size, col)
		end
	end)
end

vgui.Register("MRPStoreBackdrop", PANEL, "Panel")

