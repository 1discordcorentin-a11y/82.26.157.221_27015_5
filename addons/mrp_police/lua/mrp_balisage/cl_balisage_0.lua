-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_balisage/cl_balisage.lua










local B = MRP_Balisage
local St = MRP.Sticker

local ghost

function B.ClearGhost()
	if IsValid(ghost) then ghost:Remove() end
	ghost = nil
end

hook.Add("PostDrawTranslucentRenderables", "mrp_balisage.ghost", function(depth, sky)
	if depth or sky then return end

	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()

	if not IsValid(wep) or wep:GetClass() ~= B.Weapon or not wep.mrpPos then
		B.ClearGhost()
		return
	end

	local o = B.Objets[wep.mrpIdx or 1]
	if not o then return end

	if not IsValid(ghost) or ghost:GetModel() ~= o.model then
		B.ClearGhost()
		ghost = ClientsideModel(o.model, RENDERGROUP_TRANSLUCENT)
		if not IsValid(ghost) then return end
		ghost:SetNoDraw(true)
	end

	ghost:SetPos(wep.mrpPos)
	ghost:SetAngles(wep.mrpAng)
	ghost:SetupBones()

	local col = MRP.Color.Success
	render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
	render.SetBlend(0.5)
	ghost:DrawModel()
	render.SetBlend(1)
	render.SetColorModulation(1, 1, 1)
end)

 
 
 

function B.DrawMenu(wep)
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local ply = LocalPlayer()
	local cx = ScrW() / 2

	 
	if wep.mrpWhy and wep.mrpWhy ~= "" then
		MRP.Draw.TextShadow(wep.mrpWhy, MRP.Font.HudStrong, cx, ScrH() / 2 + MRP.SH(28),
			MRP.Color.Danger, TEXT_ALIGN_CENTER)
	end

	local font = MRP.Font.HudStrong
	local h = MRP.SH(30)
	local pad = MRP.SH(14)
	local gap = MRP.SH(8)

	surface.SetFont(font)

	local widths, total = {}, 0
	for i, o in ipairs(B.Objets) do
		widths[i] = surface.GetTextSize(o.nom) + pad * 2
		total = total + widths[i] + (i > 1 and gap or 0)
	end

	local y = ScrH() - MRP.SH(150)
	local x = cx - total / 2

	MRP.Draw.Screen(function()
		for i, o in ipairs(B.Objets) do
			local on = i == (wep.mrpIdx or 1)
			local fill = on and MRP.Brand.Coral or MRP.Brand.Ink
			local alpha = on and 1 or 0.8

			if St then St.Pill(x, y, widths[i], h, fill, alpha) else MRP.Draw.RoundedBox(x, y, widths[i], h, h / 2, fill) end

			local ink = St and St.InkOn(fill) or MRP.Brand.Paper
			draw.SimpleText(o.nom, font, x + widths[i] / 2, y + h / 2, MRP.Fade(ink, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

			x = x + widths[i] + gap
		end
	end)

	local n, max = B.CountOf(ply), B.Max()
	local line = ("%d / %d posés     Clic gauche : poser     Clic droit : changer     %s : pivoter     %s maintenu : reprendre"):format(n, max, MRP.Keys.Bind("+reload"), MRP.Keys.Bind("+use"))

	if St then
		St.Text(line, MRP.Font.HudText, cx, y + h + MRP.SH(8), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	else
		MRP.Draw.TextShadow(line, MRP.Font.HudText, cx, y + h + MRP.SH(8), MRP.Color.OverlayText, TEXT_ALIGN_CENTER)
	end
end

