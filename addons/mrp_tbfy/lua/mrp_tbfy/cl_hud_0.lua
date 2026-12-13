-- oink.industries
-- lua source: addons/mrp_tbfy/lua/mrp_tbfy/cl_hud.lua




















local T = MRP_TBFY
local Draw = MRP.Draw

local function L(id) return (T.Textes and T.Textes[id]) or (RKS_GetLang and RKS_GetLang(id)) or id end

 
 
 

 
 
 
 
 
 
function T.Carte(opts)
	local w = MRP.SH(300)
	local pad = MRP.SH(12)
	local box = MRP.SH(34)
	local h = pad * 2 + box + (opts.frac and MRP.SH(14) or 0)
	local x = (ScrW() - w) / 2
	local y = opts.y or (ScrH() * 0.16)
	local r = MRP.SH(MRP.Radius.LG)

	if MRP.Sticker and MRP.Sticker.Card then
		opts.tone = opts.tone or MRP.Color.Danger
		opts.fracCol = opts.tone
		return MRP.Sticker.Card(opts.id or "mrp_tbfy", x + pad, y + pad, w - pad * 2, opts)
	end

	Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	Draw.RoundedBox(x + pad, y + pad, box, box, MRP.SH(MRP.Radius.MD), opts.tone or MRP.Color.Danger)
	MRP.Icon(opts.icon or "warning", x + pad + (box - MRP.SH(18)) / 2, y + pad + (box - MRP.SH(18)) / 2, MRP.SH(18), MRP.Color.OverlayInk)

	local tx = x + pad + box + MRP.SH(10)
	local tw = w - (tx - x) - pad

	draw.SimpleText(MRP.Truncate(opts.title or "", MRP.Font.HudTitle, tw), MRP.Font.HudTitle, tx, y + pad, MRP.Color.OverlayText)

	if opts.sub then
		draw.SimpleText(MRP.Truncate(opts.sub, MRP.Font.HudText, tw), MRP.Font.HudText, tx, y + pad + MRP.SH(18), MRP.Color.OverlayMuted)
	end

	if opts.frac then
		local by = y + pad + box + MRP.SH(6)
		local bw = w - pad * 2
		local bh = MRP.SH(6)

		Draw.RoundedBox(x + pad, by, bw, bh, bh / 2, MRP.Alpha(MRP.Color.OverlayText, 30))
		Draw.RoundedBox(x + pad, by, math.max(bh, bw * math.Clamp(opts.frac, 0, 1)), bh, bh / 2, opts.tone or MRP.Color.Danger)
	end

	return h
end

 
 
local function aideTouches(rangees)
	local St = MRP.Sticker
	local font, keyFont = MRP.Font.HudText, MRP.Font.HudStrong
	local gap, inner = MRP.SH(MRP.Space.MD), MRP.SH(MRP.Space.XS)
	local lh = MRP.SH(26)
	local y = ScrH() - MRP.SH(150) - #rangees * lh

	for r, liste in ipairs(rangees) do
		local total = 0

		for i, h in ipairs(liste) do
			total = total + MRP.TextWidth(h[1], keyFont) + MRP.SH(12) + inner + MRP.TextWidth(h[2], font) + (i > 1 and gap or 0)
		end

		local x = (ScrW() - total) / 2
		local cy = y + (r - 1) * lh + lh / 2

		for i, h in ipairs(liste) do
			if i > 1 then x = x + gap end
			x = x + St.Key(h[1], x, cy, false) + inner
			St.Text(h[2], font, x, cy, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			x = x + MRP.TextWidth(h[2], font)
		end
	end
end

local function aideScreen(rangees)
	if MRP.Draw.Screen then return MRP.Draw.Screen(aideTouches, rangees) end
	return aideTouches(rangees)
end

 
local TOUCHES_LIENS = {
	{ { "Clic gauche", "attacher" }, { "Clic droit", "sortir d'un véhicule" } },
	{ { "{touche:+reload}", "bander, bâillonner, fouiller" }, { "{touche:+use}", "traîner (visez un objet pour l'y attacher)" } },
}

 
local function aide(lignes)
	local font = MRP.Font.HudMicro
	local lh = draw.GetFontHeight(font) + MRP.SH(4)
	local y = ScrH() - MRP.SH(150) - #lignes * lh

	for i, l in ipairs(lignes) do
		draw.SimpleText(l, font, ScrW() / 2, y + (i - 1) * lh, MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

local function cache() return MRP.Overlay and MRP.Overlay.Active() end

 
 
 

local function ecranNoir(titre, sous, frac)
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, ScrW(), ScrH())

	T.Carte({ id = "mrp_tbfy.noir", icon = "eye", tone = MRP.Color.Danger, title = titre, sub = sous, frac = frac, y = ScrH() * 0.42 })
end

local function fond()
	local me = LocalPlayer()

	if me.RKSBlindfolded then
		ecranNoir("Les yeux bandés", "Vous ne voyez plus rien.")
	elseif me.RKSKO then
		local reste = math.max(0, math.ceil((me.RKSKOStart or 0) - CurTime()))
		local total = RKidnapConfig and RKidnapConfig.KnockoutTime or 20

		ecranNoir("Assommé", ("Vous revenez à vous dans %d s."):format(reste), 1 - reste / math.max(1, total))
	end
end

local function surface_()
	if cache() then return end

	local me = LocalPlayer()
	local fin = me.Surrendering

	 
	 
	if fin then
		if me.mrpSurrFin ~= fin then me.mrpSurrFin, me.mrpSurrDebut = fin, CurTime() end

		local total = math.max(0.1, fin - me.mrpSurrDebut)
		local reste = math.max(0, fin - CurTime())

		T.Carte({ id = "mrp_tbfy.reddition", icon = "user", tone = MRP.Color.Warning, title = "Vous levez les mains",
			sub = ("Reddition dans %.1f s"):format(reste), frac = 1 - reste / total })
	end
end

 
 
 

local ARMES = {
	tbfy_surrendered = function(self)
		if cache() then return end

		T.Carte({ id = "mrp_tbfy.rendu", icon = "user", tone = MRP.Color.Warning, title = L("SurrenderedText"),
			sub = "Gardez les mains en l'air." })
	end,

	weapon_r_restrained = function(self)
		if cache() then return end

		local fuite = RKS_GetConf and RKS_GetConf("RESTRAINS_EnableEscape") and self.GetRestrainsHP

		T.Carte({ id = "mrp_tbfy.attache", icon = "lock", tone = MRP.Color.Danger, title = L("RestrainedText"),
			sub = fuite and "Débattez-vous pour desserrer les liens." or "Attendez qu'on vous détache.",
			frac = fuite and (self:GetRestrainsHP() / 100) or nil })
	end,

	weapon_r_restrains = function(self)
		if cache() then return end

		if MRP.Sticker and MRP.Sticker.Key then
			aideScreen(TOUCHES_LIENS)
		else
			aide({
				"Clic gauche : attacher, clic droit : sortir d'un véhicule",
				MRP.Keys.Fill("{touche:+reload} : bander, bâillonner, fouiller, {touche:+use} : traîner (visez un objet pour l'y attacher)"),
			})
		end

		local cible = self.AttemptToRestrain
		if not IsValid(cible) then return end

		local total = math.max(0.01, (self.AttemptRestrainFinish or 0) - (self.AttemptRestrainStart or 0))
		local frac = math.Clamp((CurTime() - (self.AttemptRestrainStart or 0)) / total, 0, 1)
		local nom = self.RestrainingRagdoll and L("KnockedOutPlayer") or cible:Nick()

		T.Carte({ id = "mrp_tbfy.attacher", icon = "lock", tone = MRP.Color.Primary, title = (L("RestrainingText")):format(nom),
			sub = ("%d %%"):format(math.floor(frac * 100)), frac = frac, y = ScrH() * 0.62 })
	end,
}

 
 
 

function T.PoserHUD()
	hook.Remove("HUDPaint", "TBFY_Surr")
	hook.Remove("HUDPaintBackground", "RKS_PaintHUD")

	hook.Add("HUDPaint", "MRP_TBFY.HUD", surface_)
	hook.Add("HUDPaintBackground", "MRP_TBFY.Fond", fond)

	for class, fn in pairs(ARMES) do
		local swep = weapons.GetStored(class)
		if swep then swep.DrawHUD = fn end
	end

	 
	 
	 
	local outil = weapons.GetStored("tbfy_manager")
	if outil then
		outil.mrpDrawHUD = outil.mrpDrawHUD or outil.DrawHUD
		outil.Instructions = MRP.Keys.Fill("Clic gauche : poser l'objet\n{touche:+reload} : choisir l'objet")
		outil.DrawHUD = function(self)
			if self.ETbl then
				if self.mrpDrawHUD then return self:mrpDrawHUD() end
				return
			end
			draw.SimpleTextOutlined(MRP.Keys.Fill("Appuyez sur {touche:+reload} pour choisir l'objet à poser"), "Trebuchet24",
				ScrW() / 2, 5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2, color_black)
		end
	end
end












local function poserObjets()
	if not (TBFY_SH and TBFY_SH.DrawPlayerEquips) then return end

	local orig = TBFY_SH.mrpDrawPlayerEquips or TBFY_SH.DrawPlayerEquips
	TBFY_SH.mrpDrawPlayerEquips = orig

	 
	 
	 
	TBFY_SH.DrawPlayerEquips = function(self, ply)
		local all = TBFY_SH.PEquips
		if not all or next(all) == nil then return end

		local list = all[TBFY_SH:SID(ply)]
		if not list or next(list) == nil then return end

		orig(self, ply)

		for _, v in pairs(list) do
			local c = v.CEnt

			if IsValid(c) and not c.mrpNoDraw then
				c:SetNoDraw(true)
				c.mrpNoDraw = true
			end
		end
	end
end

hook.Add("Initialize", "MRP_TBFY.Objets", poserObjets)
hook.Add("InitPostEntity", "MRP_TBFY.Objets", poserObjets)
poserObjets()

timer.Create("MRP_TBFY.Objets", 5, 0, function()
	for _, list in pairs(TBFY_SH and TBFY_SH.PEquips or {}) do
		for _, v in pairs(list) do
			local c = v.CEnt

			if IsValid(c) and not IsValid(c:GetParent()) then
				c:Remove()
				v.CEnt = nil
			end
		end
	end
end)

