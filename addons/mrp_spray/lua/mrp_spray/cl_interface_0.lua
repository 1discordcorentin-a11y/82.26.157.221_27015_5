-- oink.industries
-- lua source: addons/mrp_spray/lua/mrp_spray/cl_interface.lua









local S = MRP_Spray

local function tient(classe)
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local w = ply:GetActiveWeapon()
	if IsValid(w) and w:GetClass() == classe then return w end
end

 
 
 

local panneau

function S.FermerPalette()
	if IsValid(panneau) then
		panneau:Remove()
		gui.EnableScreenClicker(false)
	end
	panneau = nil
end

local function ouvrirPalette()
	S.FermerPalette()
	if not (MRP and MRP.Draw and MRP.SH) then return end

	local n = #S.Palette
	local d = MRP.SH(26)
	local ecart = MRP.SH(MRP.Space.XS)
	local marge = MRP.SH(MRP.Space.SM)
	local haut = MRP.SH(22)
	local w = n * d + (n - 1) * ecart + marge * 2
	local h = d + marge * 2 + haut

	panneau = vgui.Create("DPanel")
	panneau:SetSize(w, h)
	panneau:SetPos((ScrW() - w) / 2, ScrH() - h - MRP.SH(MRP.Space.Huge) * 2)
	panneau:SetMouseInputEnabled(true)
	panneau:SetKeyboardInputEnabled(false)
	gui.EnableScreenClicker(true)

	local function caseSous(x, y)
		if y < haut + marge - ecart or y > h - marge + ecart then return end
		local i = math.floor((x - marge + ecart / 2) / (d + ecart)) + 1
		if i >= 1 and i <= n then return i end
	end

	function panneau:Paint(pw, ph)
		local wep = tient(S.CLASSE)
		if not wep then return end

		MRP.Draw.RoundedBox(0, 0, pw, ph, MRP.SH(MRP.Radius.LG), MRP.Color.OverlayGlass)

		local mx, my = self:CursorPos()
		local survol = self:IsHovered() and caseSous(mx, my)
		local choisi = wep:GetCouleur()
		local montre = survol or choisi

		MRP.Draw.Text(S.Palette[montre].nom, MRP.Font.HudStrong, pw / 2, marge + haut / 2 - MRP.SH(2),
			MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		for i, p in ipairs(S.Palette) do
			local cx = marge + (i - 1) * (d + ecart) + d / 2
			local cy = haut + marge + d / 2
			local r = d / 2 * (i == survol and 1 or 0.86)
			MRP.Draw.Circle(cx, cy, r, p.col)
			if i == choisi then
				MRP.Draw.Arc(cx, cy, d / 2 + MRP.SH(3), MRP.SH(MRP.Stroke.Thin), 0, 360, MRP.Color.OverlayText)
			end
		end
	end

	function panneau:OnMousePressed(code)
		if code ~= MOUSE_LEFT then return end
		local i = caseSous(self:CursorPos())
		if not i then return end
		net.Start(S.Net.Couleur)
			net.WriteUInt(i - 1, 4)
		net.SendToServer()
		surface.PlaySound("physics/metal/soda_can_impact_soft" .. math.random(1, 3) .. ".wav")
	end

	function panneau:Think()
		if not tient(S.CLASSE) then S.FermerPalette() end
	end
end

hook.Add("PlayerBindPress", "MRP_Spray.Palette", function(ply, bind, presse)
	if not presse or not string.find(bind, "+menu_context", 1, true) then return end
	if not tient(S.CLASSE) then return end
	if IsValid(panneau) then S.FermerPalette() else ouvrirPalette() end
	return true
end)

 
 
 

function S.DessinerJauge(wep)
	if wep.Solvant or not (MRP and MRP.Draw and MRP.SH) then return end

	local w, h = MRP.SH(190), MRP.SH(48)
	local m = MRP.SH(MRP.Space.XL)
	local x, y = ScrW() - w - m, ScrH() - h - m
	local p = MRP.SH(MRP.Space.SM)

	MRP.Draw.RoundedBox(x, y, w, h, MRP.SH(MRP.Radius.LG), MRP.Color.OverlayGlass)

	local col = wep:RGB()
	local aide = MRP.Keys.Bind("+menu_context") .. " : couleur"
	if wep:GetMelange() < 0.35 and wep:GetPeinture() > 0 then aide = MRP.Keys.Bind("+reload") .. " : secouer" end

	MRP.Draw.Text(S.Palette[wep:GetCouleur()] and S.Palette[wep:GetCouleur()].nom or "", MRP.Font.HudStrong,
		x + p, y + p, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	MRP.Draw.Text(aide, MRP.Font.HudMicro, x + w - p, y + p, MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

	local bh = MRP.SH(6)
	local by = y + h - p - bh
	local frac = math.Clamp(wep:GetPeinture() / S.PEINTURE_MAX, 0, 1)
	MRP.Draw.RoundedBox(x + p, by, w - p * 2, bh, bh / 2, MRP.Color.OverlayTrack)
	if frac > 0 then
		MRP.Draw.RoundedBox(x + p, by, math.max(bh, (w - p * 2) * frac), bh, bh / 2, col)
	end
end

 
 
 
 

 
 
 
local function brume(classe)
	for _, w in MRP.EachOfClass(classe) do
		local owner = w:GetOwner()
		if IsValid(owner) and owner:IsPlayer() and owner:GetActiveWeapon() == w
			and w.Brume and w.GetPulverise and w:GetPulverise() then
			w:Brume()
		end
	end
end

hook.Add("Think", "MRP_Spray.Brume", function()
	brume(S.CLASSE)
	brume(S.CLASSE_SOLVANT)
end)

