-- oink.industries
-- lua source: addons/mrp_delits/lua/mrp_delits/cl_receleur.lua










local D = MRP_Delits

local S = D.ClientState or {}
D.ClientState = S

local function texte(parent, txt, couleur)
	local l = parent:Add("MRPLabel")
	l:Dock(TOP)
	l:DockMargin(MRP.S(MRP.Space.XS), 0, 0, MRP.S(MRP.Space.SM))
	l:SetRole("Body")
	l:SetColor(couleur or MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(txt)
	return l
end

net.Receive(D.Net.Receleur, function()
	local npc = net.ReadEntity()
	local etat = MRP.Net.ReadTable(4000)
	if not IsValid(npc) or not istable(etat) then return end

	if IsValid(S.fenetre) then S.fenetre:Close() end

	local frame = vgui.Create("MRPFrame")
	S.fenetre = frame
	frame:SetTitle("Vol à la tire")
	frame:SetSubtitle("« Pas de nom, pas de questions. »")
	frame:SetResponsiveSize(0.26, 0.4, 420, 320, 560, 480)
	frame:Open()

	local think = frame.Think
	function frame:Think(...)
		if think then think(self, ...) end
		local me = LocalPlayer()
		if not IsValid(npc) or not IsValid(me) or not me:Alive()
			or me:GetPos():DistToSqr(npc:GetPos()) > 220 * 220 then
			self:Close()
		end
	end

	local body = vgui.Create("DPanel", frame.Body)
	body:Dock(FILL)
	body.Paint = nil

	texte(body, ("Dans le dos de quelqu'un, garde E le temps qu'il faut sans qu'il se retourne. "
		.. "Tu lui prends entre %s et %s, jamais plus que ce qu'il a sur lui. Poches vides : rien."):format(
		MRP.Money(etat.min or 0), MRP.Money(etat.max or 0)))

	if etat.appris then
		texte(body, "« Tu sais déjà faire. Maintenant, file. »", MRP.Color.Text)
		return
	end

	if not etat.peut and etat.raison ~= "" then texte(body, "« " .. etat.raison .. " »", MRP.Color.Warning) end

	local b = vgui.Create("MRPButton", frame.Body)
	b:Dock(BOTTOM)
	b:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	b:SetVariant("primary")
	b:SetIcon("eye")
	b:SetLabel(("Apprendre pour %s (niveau %d)"):format(MRP.Money(etat.prix or 0), etat.niveau or 0))
	b:SetEnabled(etat.peut == true)
	b.DoClick = function()
		MRP.Confirm("Apprendre le vol à la tire ?", ("Prix : %s, une fois pour toutes, pour ce personnage."):format(
			MRP.Money(etat.prix or 0)), function()
			net.Start(D.Net.Action)
				net.WriteEntity(npc)
				net.WriteUInt(D.ACT_APPRENDRE, 4)
			net.SendToServer()
		end)
	end
end)

