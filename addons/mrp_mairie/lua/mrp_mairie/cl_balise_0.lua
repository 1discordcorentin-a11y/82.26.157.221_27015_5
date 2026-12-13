-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/cl_balise.lua
















local M = MRP_Mairie

local LIFE = 90
local ARRIVE = 150

local balise

net.Receive("mrp_mairie.Balise", function()
	local pos = net.ReadVector()
	local label = MRP.Net.ReadString(40)

	 
	 
	balise = { pos = pos, label = label, born = RealTime(), team = LocalPlayer():Team() }

	MRP.Play("Danger", true)
end)

local function paintBalise()
	local b = balise
	if not b then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ply = LocalPlayer()
	local dist = ply:GetPos():Distance(b.pos)

	if dist < ARRIVE or RealTime() - b.born > LIFE or not ply:Alive() or ply:Team() ~= b.team then
		balise = nil
		return
	end

	local sp = (b.pos + Vector(0, 0, 48)):ToScreen()
	local sw, sh = ScrW(), ScrH()
	local m = MRP.SH(40)
	local x, y = sp.x, sp.y

	 
	local devant = sp.visible
	if not devant then x, y = sw - x, sh - m end
	x, y = math.Clamp(x, m, sw - m), math.Clamp(y, m, sh - m)

	 
	 
	if devant and MRP_GPS and MRP_GPS.PointVise then
		MRP_GPS.PointVise("mairie", x, y, function() balise = nil end)
	end

	local pulse = 0.5 + 0.5 * math.sin(RealTime() * 6)
	local r = MRP.SH(7)

	MRP.Draw.Circle(x, y, r + MRP.SH(4) * pulse, MRP.Alpha(MRP.Color.Danger, 90 * (1 - pulse)))

	




	local St = MRP.Sticker

	if St and St.Icon and St.Text and St.Push then
		local age = RealTime() - b.born
		local p = St.Push(x, y, 1 + 0.3 * St.Bounce(age, 0.4))

		St.Icon("warning", x, y, r * 2, MRP.Color.Danger)

		St.Pop(p)

		if age < 0.5 and MRP.Vif and MRP.Vif.Burst then
			MRP.Vif.Burst(x, y, age / 0.5, r * 1.6, MRP.Color.Danger, 8)
		end

		St.Text(b.label, MRP.Font.HudStrong, x, y + r + MRP.SH(4), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		St.Text(("%d m"):format(math.floor(dist * 0.019)), MRP.Font.HudMicro, x, y + r + MRP.SH(21),
			MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		return
	end

	MRP.Draw.Circle(x, y, r, MRP.Color.Danger)
	MRP.Icon("warning", x - MRP.SH(6), y - MRP.SH(6), MRP.SH(12), MRP.Color.OverlayInk)

	draw.SimpleText(b.label, MRP.Font.HudStrong, x, y + r + MRP.SH(4), MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	draw.SimpleText(("%d m"):format(math.floor(dist * 0.019)), MRP.Font.HudMicro, x, y + r + MRP.SH(21),
		MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

 
hook.Add("HUDPaint", "MRP_Mairie.Balise", function()
	if not balise then return end

	local screen = MRP.Draw.Screen

	if screen then screen(paintBalise) else paintBalise() end
end)

 
 
 

if MRP.Keys and MRP.Keys.Register then
	MRP.Keys.Register({
		id = "mairie_panique", group = "Mairie", label = "Alerte du maire",
		help = "Maire seulement : prévient la police et les médecins de votre position.",
		convar = "mrp_mairie_panique_key", order = 10,
	})
end

hook.Add("PlayerButtonDown", "MRP_Mairie.Panique", function(ply, button)
	if not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end
	if not MRP.Keys or button ~= MRP.Keys.Get("mairie_panique") or button == 0 then return end
	if vgui.GetKeyboardFocus() or gui.IsGameUIVisible() or not M.EstMaire(ply) then return end

	M.Request("panique")
end)

