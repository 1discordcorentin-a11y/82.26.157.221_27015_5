-- oink.industries
-- lua source: addons/mrp_zclib/lua/mrp_zclib/cl_pointeur.lua
























MRP_ZCLIB = MRP_ZCLIB or {}

local LinePoints
local gravity = Vector(0, 0, -3)
local DAMPING, LENGTH = 0.9, 10

 
function MRP_ZCLIB.PointeurValide(data)
	if data.MRPValide ~= nil then return data.MRPValide == true end
	if zclib.colors and data.MainColor and data.MainColor == zclib.colors["red01"] then return false end
	return true
end

 
 
local function corde(data, valide)
	if not data.From or not data.Pos then LinePoints = nil return end

	local depart = data.RopeStart
	if IsValid(data.From) then
		depart = data.RopeStart or (isentity(data.From) and data.From:GetPos() or data.From)
	elseif isvector(data.From) then
		depart = data.RopeStart or data.From
	end
	if not depart then LinePoints = nil return end

	if LinePoints == nil then LinePoints = zclib.Rope.Setup(LENGTH, depart) end

	if LinePoints and table.Count(LinePoints) > 0 then
		zclib.Rope.Update(LinePoints, depart, data.Pos, LENGTH, gravity, DAMPING)
	end

	zclib.Rope.Draw(LinePoints, depart, data.Pos, LENGTH, zclib.Materials.Get("beam01"), zclib.Materials.Get("glow01"),
		valide and MRP.Color.Success or MRP.Color.Danger)
end

 
local function touche(x, y, h, cle, texte, fond, encre, ruban)
	local Draw = MRP.Draw
	local pad = MRP.SH(10)
	local wCle = MRP.TextWidth(cle, MRP.Font.HudMicro)
	local wTxt = MRP.TextWidth(texte, MRP.Font.HudStrong)
	local w = pad * 3 + wCle + wTxt

	if ruban then
		Draw.GradientRounded(x, y, w, h, MRP.SH(MRP.Radius.MD), MRP.Grad.Brand)
	else
		Draw.RoundedBox(x, y, w, h, MRP.SH(MRP.Radius.MD), fond)
	end

	Draw.Text(cle, MRP.Font.HudMicro, x + pad, y + h / 2, MRP.Alpha(encre, 190), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	Draw.Text(texte, MRP.Font.HudStrong, x + pad * 2 + wCle, y + h / 2, encre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return w
end

 
local function largeurTouche(cle, texte)
	return MRP.SH(10) * 3 + MRP.TextWidth(cle, MRP.Font.HudMicro) + MRP.TextWidth(texte, MRP.Font.HudStrong)
end

function MRP_ZCLIB.PeindrePointeur()
	local data = zclib.PointerSystem.Data
	if not data then return end

	local valide = MRP_ZCLIB.PointeurValide(data)

	corde(data, valide)

	if MRP.Overlay and MRP.Overlay.Active() then return end

	local Draw = MRP.Draw
	local action = tostring(data.ActionName or "Valider")
	local annuler = tostring(data.CancelName or "Annuler")
	local titre, detail = data.MRPTitre, data.MRPDetail

	local pad = MRP.SH(12)
	local hTouche = MRP.SH(30)
	local gap = MRP.SH(8)
	local w1, w2 = largeurTouche("Clic gauche", action), largeurTouche("Clic droit", annuler)

	local w = math.max(MRP.SH(300), w1 + w2 + gap + pad * 2)
	local hTexte = 0
	if titre then hTexte = hTexte + MRP.SH(19) end
	if detail then hTexte = hTexte + MRP.SH(17) end
	if hTexte > 0 then hTexte = hTexte + MRP.SH(8) end

	local h = pad * 2 + hTexte + hTouche
	local x = math.floor((ScrW() - w) / 2)
	local y = math.floor(ScrH() * 0.74)
	local r = MRP.SH(MRP.Radius.LG)

	Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	local ty = y + pad
	local tw = w - pad * 2

	if titre then
		Draw.Text(MRP.Truncate(tostring(titre), MRP.Font.HudTitle, tw), MRP.Font.HudTitle, x + pad, ty, MRP.Color.OverlayText)
		ty = ty + MRP.SH(19)
	end

	if detail then
		Draw.Text(MRP.Truncate(tostring(detail), MRP.Font.HudText, tw), MRP.Font.HudText, x + pad, ty,
			valide and MRP.Color.OverlayMuted or MRP.Color.Danger)
		ty = ty + MRP.SH(17)
	end

	local by = y + h - pad - hTouche
	local bx = x + (w - (w1 + w2 + gap)) / 2

	 
	if valide then
		touche(bx, by, hTouche, "Clic gauche", action, nil, MRP.Color.OverlayInk, true)
	else
		touche(bx, by, hTouche, "Clic gauche", action, MRP.Color.DangerSoft, MRP.Color.Danger, false)
	end

	touche(bx + w1 + gap, by, hTouche, "Clic droit", annuler, MRP.Color.OverlayRaise, MRP.Color.OverlayText, false)

	if data.HUDLogic then pcall(data.HUDLogic) end
end

function MRP_ZCLIB.PoserPointeur()
	if not zclib or not zclib.PointerSystem or not zclib.Rope then return end
	if not MRP or not MRP.Draw then return end

	if zclib.PointerSystem.Paint ~= MRP_ZCLIB.PeindrePointeur then
		MRP_ZCLIB.PeindrePointeurOrigine = zclib.PointerSystem.Paint
	end

	zclib.PointerSystem.Paint = MRP_ZCLIB.PeindrePointeur
end

