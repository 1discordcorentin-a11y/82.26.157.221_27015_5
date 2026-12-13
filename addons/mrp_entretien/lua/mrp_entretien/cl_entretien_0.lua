-- oink.industries
-- lua source: addons/mrp_entretien/lua/mrp_entretien/cl_entretien.lua








local E = MRP_Entretien

E.Mine = E.Mine or nil  

net.Receive("mrp_entretien.Etat", function()
	if net.ReadBool() then
		E.Mine = { staff = MRP.Net.ReadString(64), since = RealTime() }
	else
		E.Mine = nil
	end
end)

local function SH(n) return MRP.SH and MRP.SH(n) or MRP.S(n) end

hook.Add("HUDPaint", "MRP_Entretien.Bandeau", function()
	local m = E.Mine
	if not m or E.Get("bandeau") == false then return end

	local Draw = MRP.Draw
	local title = "Entretien en cours"
	local sub = ("Avec %s. Le reste attend la fin de l'entretien."):format(m.staff ~= "" and m.staff or "le staff")

	local fT, fS = MRP.Font.HudStrong, MRP.Font.HudText
	local pad = SH(14)
	local w = math.max(MRP.TextWidth(title, fT), MRP.TextWidth(sub, fS)) + pad * 2 + SH(10)
	local h = SH(58)
	local x, y = math.floor((ScrW() - w) / 2), SH(18)

	 
	local a = math.Clamp((RealTime() - (m.since or 0)) / 0.3, 0, 1)
	surface.SetAlphaMultiplier(a)

	Draw.RoundedBox(x, y, w, h, SH(10), MRP.Color.OverlayBg)
	Draw.EdgeBar(x, y, w, h, SH(10), SH(4), MRP.Brand.Coral, "left")
	Draw.Text(title, fT, x + pad + SH(6), y + SH(18), MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	Draw.Text(sub, fS, x + pad + SH(6), y + SH(40), MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	surface.SetAlphaMultiplier(1)
end)

