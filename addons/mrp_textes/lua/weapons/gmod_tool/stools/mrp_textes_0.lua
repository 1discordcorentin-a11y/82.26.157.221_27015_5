-- oink.industries
-- lua source: addons/mrp_textes/lua/weapons/gmod_tool/stools/mrp_textes.lua












TOOL.Category = "ModernlyRP"
TOOL.Name = "#tool.mrp_textes.name"
TOOL.ClientConVar = { permanent = "0" }

TOOL.Information = {
	{ name = "left" },
	{ name = "right" },
	{ name = "reload" },
	{ name = "info" },
}

if CLIENT then
	language.Add("tool.mrp_textes.name", "Textes")
	language.Add("tool.mrp_textes.desc", "Posez des textes sur les murs : enseignes, horaires, indications.")
	language.Add("tool.mrp_textes.left", "Poser le texte")
	language.Add("tool.mrp_textes.right", "Modifier un de vos textes")
	language.Add("tool.mrp_textes.reload", "Retirer votre texte visé")
	language.Add("tool.mrp_textes.info", "Menu contextuel (C) : éditer le texte")
end

function TOOL:LeftClick(tr)
	local T = MRP_Textes
	if not T then return false end

	if CLIENT then
		 
		return T.Placement(tr, self:GetOwner():EyeAngles().y) ~= nil and not T.Edition
	end

	tr.StartPos = self:GetOwner():EyePos()
	return T.Poser(self:GetOwner(), tr, self:GetClientNumber("permanent", 0) == 1)
end

function TOOL:RightClick(tr)
	local T = MRP_Textes
	if CLIENT and T and IsFirstTimePredicted() and tr.Hit then
		T.Reprendre(tr.HitPos)
	end
	return false
end

function TOOL:Reload(tr)
	local T = MRP_Textes
	if CLIENT or not T then return false end
	return T.RetirerVise(self:GetOwner(), tr)
end

if CLIENT then
	function TOOL:DrawHUD()
		local T = MRP_Textes
		if not (T and T.Compteur and MRP and MRP.Sticker and MRP.Sticker.Pill) or T.EditeurOuvert() then return end

		local txt = ("Textes %s"):format(T.Compteur())
		local aide = (MRP.Keys and MRP.Keys.Bind and MRP.Keys.Bind("+menu_context") or "C") .. " : éditer"
		local font, fontA = MRP.Font.HudStrong, MRP.Font.HudMicro or MRP.Font.Micro

		surface.SetFont(font)
		local w1 = surface.GetTextSize(txt)
		surface.SetFont(fontA)
		local w2 = surface.GetTextSize(aide)

		local pad = MRP.SH(12)
		local h = MRP.SH(34)
		local w = w1 + w2 + pad * 3
		local x, y = (ScrW() - w) / 2, ScrH() - h - MRP.SH(120)

		MRP.Draw.Screen(function()
			MRP.Sticker.Pill(x, y, w, h, MRP.Color.OverlayGlass)
			MRP.Sticker.Text(txt, font, x + pad, y + h / 2, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Sticker.Text(aide, fontA, x + w - pad, y + h / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end)
	end

	function TOOL.BuildCPanel(panel)
		panel:Help("#tool.mrp_textes.desc")
		panel:Help("Prenez l'outil en main puis appuyez sur le menu contextuel (C) pour écrire votre texte : "
			.. "jusqu'à 5 lignes, polices, couleurs, style libre, enseigne ou néon. Vos modèles sont gardés.")
		panel:Button("Ouvrir l'éditeur", "mrp_textes_editeur")
	end
end

