-- oink.industries
-- lua source: addons/mrp_level/lua/mrp_level/cl_hud.lua





















MRP_Level = MRP_Level or {}

local CFG = MRP_Level.Config

 
 
 

if MRP_HUD and MRP_HUD.SetProvider then
	MRP_HUD.SetProvider("level", function(ply)
		return MRP_Level.Level(ply)
	end)

	MRP_HUD.SetProvider("xp", function(ply)
		return MRP_Level.FractionOf(ply)
	end)
end

 
 
 
 
hook.Add("InitPostEntity", "mrp_level.providers", function()
	if not MRP_HUD or not MRP_HUD.SetProvider then return end

	MRP_HUD.SetProvider("level", function(ply) return MRP_Level.Level(ply) end)
	MRP_HUD.SetProvider("xp", function(ply) return MRP_Level.FractionOf(ply) end)
end)

 
 
 
 
 
 
 

net.Receive("mrp_level.Gain", function()
	local amount = net.ReadUInt(16)
	local source = net.ReadString()
	local reason = MRP.Net.ReadString(64)

	if amount <= 0 then return end

	if MRP_HUD and MRP_HUD.Push then
		MRP_HUD.Push("xp", amount)
	end

	hook.Run("MRP_Level.Gain", amount, source, reason)
end)

 
 
 








local LIFE = 3

local function size()
	return MRP.SH(237), MRP.SH(68)
end

local function paint(card, x, y, w, h, alpha)
	local _, tier = MRP_Level.TierOf(card.level)
	local radius = MRP.SH(MRP.Radius.LG)
	local cx = x + w / 2

	MRP.Draw.Shadow(x, y, w, h, radius, MRP.Elevation.World)
	MRP.Draw.RoundedBox(x, y, w, h, radius,
		MRP.Alpha(MRP.Color.OverlayBg, 235 * alpha))
	MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(MRP.Stroke.Hair),
		MRP.Fade(MRP.Color.OverlayBorder, alpha))

	




	surface.SetAlphaMultiplier(alpha)

	MRP.Draw.Spark(x, y, MRP.Spark.Small)

	MRP.Draw.TextGradient("NIVEAU " .. card.level, MRP.Font.HudNumber,
		cx, y + h * 0.38, MRP.Grad.Brand, TEXT_ALIGN_CENTER,
		TEXT_ALIGN_CENTER)

	surface.SetAlphaMultiplier(1)

	draw.SimpleText("Palier " .. tier, MRP.Font.HudText,
		cx, y + h * 0.72,
		MRP.Alpha(MRP.Color.OverlayMuted, 255 * alpha),
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

net.Receive("mrp_level.Push", function()
	local kind = net.ReadString()
	local level = net.ReadUInt(8)

	if kind ~= "levelup" then return end

	if not MRP_Level.Toast() or not MRP.Moment then
		return MRP.Notify("Niveau " .. level, "success")
	end

	MRP.Moment.Push({
		key = "mrp_level",
		hold = LIFE,
		level = level,
		size = size,
		paint = paint,

		 
		 
		show = function() MRP.Play("Brand", true) end,
	})
end)

 
 
 

concommand.Add("mrp_niveau", function()
	MRP_Level.OpenMenu()
end)

