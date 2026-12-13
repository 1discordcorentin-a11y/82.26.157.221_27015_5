-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/cl_mairie.lua












local M = MRP_Mairie

local function S(n) return MRP.S(n) end

 
 
 

local pending, nextRid = {}, 0

function M.Request(action, args, cb)
	nextRid = (nextRid + 1) % 65536
	pending[nextRid] = cb

	net.Start("mrp_mairie.Req")
		net.WriteUInt(nextRid, 16)
		MRP.Net.WriteString(action, 24)
		MRP.Net.WriteTable(args or {})
	net.SendToServer()
end

net.Receive("mrp_mairie.Rep", function()
	local rid = net.ReadUInt(16)
	local ok = net.ReadBool()
	local msg = MRP.Net.ReadString(200)
	local data = MRP.Net.ReadTable(65000) or {}

	local cb = pending[rid]
	pending[rid] = nil

	if msg ~= "" then MRP.Notify(msg, ok and "success" or "warning") end
	if cb then cb(ok, data) end
end)

 
 
 

local function label(page, text, role, color)
	local l = page:Add("MRPLabel")
	l:SetRole(role or "Body")
	l:SetWrap(true)
	if color then l:SetColor(color) end
	l:SetText(text)
	return l
end







local function section(page, text)
	page:Add("MRPSpacer"):SetSpace(MRP.Space.SM)

	local t = page:Add("MRPSectionTitle")
	t:SetText(text)
	return t
end






local function row(page)
	local r = page:Add("MRPRow")
	r:SetGap(MRP.Space.XS)
	r:SetTall(0)
	return r
end

local function fit(r, child)
	if child:GetTall() > r:GetTall() then r:SetTall(child:GetTall()) end
	return child
end

local function button(r, text, icon, variant, onClick)
	local b = r:Add("MRPButton")
	b:SetLabel(text)
	if icon then b:SetIcon(icon) end
	b:SetVariant(variant or "secondary")
	b:SizeToLabel()
	b.DoClick = onClick
	return fit(r, b)
end

local function item(page, text, icon, meta, metaColor)
	local it = page:Add("MRPListItem")
	it:SetLabel(text)
	if icon then it:SetIcon(icon) end
	if meta then it:SetMeta(meta) end
	if metaColor then it:SetMetaColor(metaColor) end
	return it
end

 
local function placeholder(parent, icon, title, text) return MRP.UI.Placeholder(parent, icon, title, text) end

local function lois(page, s)
	for _, loi in ipairs(s.lois or {}) do
		local it = item(page, ("%d. %s"):format(loi.i, loi.texte), loi.fixe and "lock" or "edit")
		it:SetMuted(loi.fixe)
	end
end

 
 
 

local Pages = {}

function Pages.demarches(page, s, act)
	section(page, "Licence d'arme")

	if s.licence then
		label(page, "Vous avez une licence d'arme. Gardez-la propre : la mairie peut la retirer, et la prison aussi.", "Body")
	elseif s.maLicence then
		label(page, "Votre demande est sur le bureau du maire. Vous serez prévenu de sa réponse.", "Body")
	else
		label(page, ("Elle coûte %s, payés au dépôt et rendus si le maire refuse."):format(MRP.Money(s.prix)), "Body", MRP.Color.TextSoft)

		if not s.maire then
			label(page, "Pas de maire en ce moment : c'est le chef de police qui traite les demandes.", "Caption", MRP.Color.TextMuted)
		end

		local r = row(page)
		button(r, "Demander une licence", "license", "primary", function() act("licence") end)
	end

	section(page, "Écrire au maire")

	if s.maRequete then
		label(page, "Votre requête attend sa réponse.", "Body", MRP.Color.TextSoft)
	else
		local e = page:Add("MRPTextEntry")
		e:SetTall(S(96))
		e:SetMultiline(true)
		e:SetPlaceholder("Une requête, une question, une idée pour la ville…")
		e:SetMaximumCharCount(M.Limits.Motif)

		local r = row(page)
		button(r, "Envoyer", "message", "secondary", function() act("requete", { texte = e:GetValue() or "" }) end)
	end
end

function Pages.elections(page, s, act)
	local e = s.election or {}

	if e.phase == "vote" then
		section(page, "Le vote est ouvert")
		label(page, ("Une voix par personne, définitive. Clôture dans %s, %d votant(s)."):format(MRP.Clock(e.reste or 0), e.votants or 0),
			"Body", MRP.Color.TextSoft)

		for _, c in ipairs(e.cands or {}) do
			local r = row(page)
			r:SetAlign("between")

			local it = r:Add("MRPListItem")
			it:SetWide(S(420))
			it:SetLabel(c.nom .. (c.moi and " (vous)" or ""))
			it:SetIcon("user")
			if e.monVote == c.sid then it:SetMeta("votre vote") it:SetMetaColor(MRP.Color.Success) end
			fit(r, it)

			if not e.monVote then
				button(r, "Voter", "check", "secondary", function() act("voter", { sid = c.sid }) end)
			end
		end

		if e.monVote then label(page, "A voté ! Le résultat tombe à la clôture.", "BodyStrong", MRP.Color.Success) end
		return
	end

	if e.phase == "candidatures" then
		section(page, "Candidatures ouvertes")
		label(page, ("Encore %s pour se présenter. Ensuite, la ville vote."):format(MRP.Clock(e.reste or 0)), "Body", MRP.Color.TextSoft)

		for _, c in ipairs(e.cands or {}) do item(page, c.nom .. (c.moi and " (vous)" or ""), "user") end
		if #(e.cands or {}) == 0 then placeholder(page, "user", "Aucun candidat", "Les candidatures apparaîtront ici") end
	elseif s.maire then
		section(page, "La ville a un maire")
		label(page, "Les prochaines élections s'ouvriront quand le fauteuil sera vide : départ, démission… ou assassinat.", "Body", MRP.Color.TextSoft)

		 
		local d = s.destitution

		if d and not d.maire then
			section(page, "Destitution")

			if d.enCours then
				label(page, "Un vote de destitution est en cours : votez sur la carte à l'écran.", "BodyStrong", MRP.Color.Warning)
			elseif (d.dans or 0) > 0 then
				label(page, ("Prochain vote de destitution possible dans %s."):format(MRP.Clock(d.dans)), "Body", MRP.Color.TextSoft)
			else
				label(page, ("Toute la ville vote. Le maire part s'il y a plus de pour que de contre, et au moins %d pour."):format(d.min or 1),
					"Body", MRP.Color.TextSoft)
				if (d.frais or 0) > 0 then
					label(page, ("Lancer le vote coûte %s, versés à la caisse de la ville."):format(MRP.Money(d.frais)), "Caption", MRP.Color.TextMuted)
				end

				local r = row(page)
				button(r, "Lancer un vote de destitution", "warning", "danger", function() act("destitution") end)
			end
		elseif s.regime == "dictature" then
			label(page, "Sous la dictature, on ne destitue pas le maire.", "Caption", MRP.Color.TextMuted)
		end

		return
	else
		section(page, "Le fauteuil est vide")
		label(page, "Présentez-vous : votre candidature ouvre l'élection, et les autres ont une minute pour vous rejoindre.",
			"Body", MRP.Color.TextSoft)
	end

	if e.candidat then
		label(page, "Vous êtes candidat. Faites campagne !", "BodyStrong", MRP.Color.Success)

		if e.retirable then
			label(page, "Présenté par erreur ? Retirez-vous avant le lancement du vote, les frais vous sont rendus.", "Caption", MRP.Color.TextMuted)

			local r = row(page)
			button(r, "Retirer ma candidature", "close", "danger", function() act("retrait") end)
		end
	elseif e.phase == "candidatures" or e.ouvrable then
		label(page, ("Frais de candidature : %s, versés à la caisse de la ville."):format(MRP.Money(e.frais or 0)), "Caption", MRP.Color.TextMuted)

		local r = row(page)
		button(r, "Se présenter", "flag", "primary", function() act("candidat") end)
	end
end






local function bandeauRegime(page, s)
	if not s.regime then return end

	local dictature = s.regime == "dictature"

	section(page, dictature and "Dictature" or "Démocratie")

	local r = row(page)
	r:SetTall(0)

	local m = s.maireUid and Player(s.maireUid)

	if dictature and IsValid(m) and MRP.Thumb and MRP.Look then
		local look = MRP.Look.Of(m)
		local portrait = r:Add("Panel")
		portrait:SetSize(S(88), S(88))
		portrait.Paint = function(_, w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.Radius.MD, MRP.Color.Surface)
			MRP.Thumb.Draw(look, 0, 0, w, h)
		end
		fit(r, portrait)
	end

	local col = r:Add("MRPColumn")
	col:SetGap(MRP.Space.XS)
	col:SetWide(S(520))

	local qui = s.maireNom and (dictature and ("La ville est aux mains de %s."):format(s.maireNom)
		or ("%s gouverne la ville en démocratie."):format(s.maireNom)) or ""

	label(col, qui, "BodyStrong", dictature and MRP.Color.Warning or nil)

	for _, ligne in ipairs(s.regimeEffets or {}) do label(col, "- " .. ligne, "Caption", MRP.Color.TextSoft) end

	col:InvalidateLayout(true)
	col:SizeToChildren(false, true)
	fit(r, col)
end

function Pages.lois(page, s)
	bandeauRegime(page, s)

	if s.regime then section(page, "Lois") end
	if s.couvrefeu then label(page, "Couvre-feu en cours : restez chez vous.", "BodyStrong", MRP.Color.Warning) end

	lois(page, s)
end

 
 
 

local function onglets(s)
	local e = s.election or {}

	return {
		{ "demarches", "Démarches", "license" },
		{ "elections", e.phase and "Élections (en cours)" or "Élections", "flag" },
		{ "lois", s.regime and ("Lois et régime (%d)"):format(#(s.lois or {})) or ("Lois (%d)"):format(#(s.lois or {})), "edit" },
	}
end

function M.OpenFrame(ctx, s)
	if IsValid(M.Frame) then M.Frame:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Guichet de la mairie")
	f:SetSubtitle(("Impôt sur les salaires : %d %%"):format(s.taux or 0))
	f:SetResponsiveSize(0.46, 0.8, 600, 560, 920, 980)
	f:Open()

	M.Frame = f

	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)

	local tabs = body:Add("MRPTabs")
	tabs:Dock(TOP)

	for _, t in ipairs(onglets(s)) do tabs:AddTab(t[1], t[2], t[3]) end

	 
	if s.election and s.election.phase then tabs:SetActiveTab("elections", true) end

	local page = body:Add("MRPColumn")
	page:Dock(TOP)
	page:DockMargin(0, S(MRP.Space.MD), 0, 0)
	page:SetGap(MRP.Space.XS)

	local current = s
	local render

	local function act(action, args)
		M.Request(action, args, function(_, data)
			if not IsValid(f) or not istable(data) or not data.ctx then return end
			render(data)
		end)
	end

	function render(data)
		current = data

		page:Clear()

		local fn = Pages[tabs:GetActiveTab()]
		if fn then fn(page, data, act) end

		page:InvalidateLayout(true)
		body:InvalidateLayout(true)

		 
		timer.Simple(0, function()
			if not IsValid(page) then return end
			page:InvalidateLayout(true)
			body:InvalidateLayout(true)
		end)
	end

	function tabs:OnTabChanged() render(current) end

	render(s)
end

 
net.Receive("mrp_mairie.Ouvrir", function()
	local ctx = net.ReadString()
	local ent = net.ReadEntity()
	local s = MRP.Net.ReadTable(65000)

	if not istable(s) then return end

	if ctx == "pc" then return M.OuvrirPoste(ent, s) end

	M.OpenFrame(ctx, s)
end)

 
 
 






function M.StaffSend(geste, write)
	net.Start("mrp_mairie.Staff")
	MRP.Net.WriteString(geste, 24)
	if write then write() end
	net.SendToServer()
end

function M.StaffConfirm(geste, titre, message)
	MRP.Confirm(titre, message, function() M.StaffSend(geste) end,
		{ confirmLabel = "Retirer", variant = "danger" })
end

 
local caisseFrame

local function staffLabel(parent, text, role, color)
	local l = vgui.Create("MRPLabel", parent)
	l:Dock(TOP)
	l:SetRole(role)
	if color then l:SetColor(color) end
	l:SetText(text)
	l:SizeToContentsY()
	return l
end

local function remplirCaisse(v)
	local body = caisseFrame.Body
	body:Clear()

	staffLabel(body, "Solde", "Caption", MRP.Color.TextMuted)
	staffLabel(body, MRP.Money(v.solde or 0), "MoneyLarge")
	local impot = staffLabel(body, ("Impôt sur les salaires : %d %% (au plus %d %%), plafond %s"):format(
		v.taux or 0, v.tauxMax or 0, MRP.Money(v.plafond or 0)), "Small", MRP.Color.TextSoft)
	impot:DockMargin(0, MRP.S(MRP.Space.XS), 0, MRP.S(MRP.Space.SM))

	local actions = vgui.Create("MRPRow", body)
	actions:Dock(BOTTOM)
	actions:SetAlign("right")
	actions:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)

	local corriger = actions:Add("MRPButton")
	corriger:SetLabel("Corriger le solde")
	corriger:SetIcon("edit")
	corriger:SizeToLabel()
	corriger.DoClick = function()
		MRP.Prompt("Corriger la caisse", "Nouveau solde de la caisse de la ville (inscrit au journal)", function(value)
			M.StaffSend("caisse_corriger", function()
				net.WriteUInt(math.Clamp(math.floor(tonumber(value) or 0), 0, v.plafond or 0), 32)
			end)
		end, { numeric = true, min = 0, max = v.plafond, default = v.solde, confirmLabel = "Corriger" })
	end

	staffLabel(body, "Journal", "Label", MRP.Color.TextMuted)

	local scroll = vgui.Create("MRPScrollPanel", body)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)

	local j = istable(v.journal) and v.journal or {}

	if #j == 0 then
		local empty = vgui.Create("MRPEmptyState", scroll)
		empty:Dock(TOP)
		empty:SetTall(MRP.S(200))
		empty:SetIcon("money")
		empty:SetTitle("Aucun mouvement")
		empty:SetDescription("Impôt, licences, amendes, primes : tout s'inscrit ici.")
		return
	end

	for _, e in ipairs(j) do
		local d = tonumber(e.d) or 0
		local item = scroll:Add("MRPListItem")
		item:Dock(TOP)
		item:SetLabel((e.t and os.date("%d/%m %H:%M - ", e.t) or "") .. tostring(e.l or ""))
		item:SetMeta((d >= 0 and "+" or "−") .. MRP.Money(math.abs(d)))
		item:SetMetaColor(d >= 0 and MRP.Color.Success or MRP.Color.Danger)
	end
end

net.Receive("mrp_mairie.Staff", function()
	local v = MRP.Net.ReadTable(32000)
	if not istable(v) then return end

	 
	if not IsValid(caisseFrame) then
		caisseFrame = vgui.Create("MRPFrame")
		caisseFrame:SetTitle("Caisse de la ville")
		caisseFrame:SetSubtitle("Solde, impôt et journal des mouvements")
		caisseFrame:SetResponsiveSize(0.34, 0.6, 480, 420, 680, 820)
		caisseFrame:Open()
	end

	remplirCaisse(v)
end)

 
 
 





















local B = M.Bulletin or {}
M.Bulletin = B

local BM = {
	Width  = 330,
	Pad    = MRP.Space.MD,
	Tile   = 28,
	Glyph  = 14,
	Gap    = MRP.Space.SM,
	Bar    = 4,
	Button = 34,
	Slide  = 24,
	Max    = 6,      
}

local function phaseVote()
	return GetGlobal2String("MRP.ElectionPhase", "") == "vote"
end

 
local function bulletinRows(st)
	local pad = S(BM.Pad)
	local y = pad + st.headH + S(BM.Gap) + S(BM.Bar) + S(BM.Gap)
	local out = {}

	for i = 1, math.min(#st.cands, BM.Max) do
		out[i] = { x = pad, y = y, w = st.w - pad * 2, h = S(BM.Button), c = st.cands[i] }
		y = y + S(BM.Button) + S(MRP.Space.XS)
	end

	return out, y
end

local function bulletinLayout(st)
	st.w = S(BM.Width)

	local tx = S(BM.Pad) + S(BM.Tile) + S(BM.Gap)
	st.sous = st.monVote and "A voté ! Le résultat tombe à la clôture."
		or "Une voix par personne, définitive."
	st.lines = MRP.WrapText(st.sous, MRP.Font.WorldBody, st.w - tx - S(BM.Pad))
	st.headH = math.max(S(BM.Tile), MRP.LineHeight("PlateTitle", 1.25) + #st.lines * MRP.LineHeight("WorldBody", 1.3))

	local _, y = bulletinRows(st)

	st.h = y - S(MRP.Space.XS) + S(MRP.Space.SM) + MRP.LineHeight("WorldBody", 1.3) + S(BM.Pad)
	st.scrW, st.scrH = ScrW(), ScrH()
end

local function aideCurseur(st)
	local key = MRP.Keys and MRP.Keys.Bind and MRP.Keys.Bind("gm_showspare1") or "F3"

	if st.monVote then
		return vgui.CursorVisible() and ("%s : ranger le curseur"):format(key) or "Merci d'avoir voté."
	end
	if vgui.CursorVisible() then return "Cliquez sur votre candidat" end

	return ("%s : curseur pour voter"):format(key)
end

local function paintBulletin(pnl, st, alpha)
	local Draw, fade = MRP.Draw, MRP.Fade
	local w, h = st.w, st.h
	local pad = S(BM.Pad)
	local r = S(MRP.Radius.LG)

	Draw.RoundedBox(0, 0, w, h, r, fade(MRP.Color.OverlayBg, alpha))
	Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair), fade(MRP.Color.OverlayBorder, alpha))

	 
	local tile = S(BM.Tile)
	Draw.RoundedBox(pad, pad, tile, tile, S(MRP.Radius.MD), fade(MRP.Color.OverlayRaise, alpha))
	MRP.Icon("flag", pad + (tile - S(BM.Glyph)) / 2, pad + (tile - S(BM.Glyph)) / 2, S(BM.Glyph), fade(MRP.Brand.Peach, alpha))

	local tx, ty = pad + tile + S(BM.Gap), pad
	Draw.Text("Élection du maire", MRP.Font.PlateTitle, tx, ty, fade(MRP.Color.OverlayText, alpha))

	local left = math.max(0, GetGlobal2Float("MRP.ElectionFin", 0) - CurTime())
	Draw.Text(MRP.Clock(math.ceil(left)), MRP.Font.WorldBodyStrong, w - pad, ty + MRP.LineHeight("PlateTitle", 1.25) / 2,
		fade(left < 10 and MRP.Color.Danger or MRP.Brand.Peach, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	ty = ty + MRP.LineHeight("PlateTitle", 1.25)
	for _, line in ipairs(st.lines) do
		Draw.Text(line, MRP.Font.WorldBody, tx, ty, fade(st.monVote and MRP.Color.Success or MRP.Color.OverlaySoft, alpha))
		ty = ty + MRP.LineHeight("WorldBody", 1.3)
	end

	 
	local barY, barW, barH = pad + st.headH + S(BM.Gap), w - pad * 2, S(BM.Bar)
	local frac = st.duree > 0 and math.Clamp(left / st.duree, 0, 1) or 0
	Draw.RoundedBox(pad, barY, barW, barH, barH / 2, fade(MRP.Color.OverlayTrack, alpha))
	if frac > 0 then
		Draw.RoundedBox(pad, barY, math.max(barW * frac, barH), barH, barH / 2, fade(MRP.Color.OverlayText, alpha))
	end

	 
	local mx, my = pnl:CursorPos()
	local over = vgui.CursorVisible() and pnl:IsHovered() and not st.monVote and not st.envoi
	local rr = S(MRP.Radius.MD)
	st.survol = nil

	for _, b in ipairs((bulletinRows(st))) do
		local hovered = over and mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h
		local mien = st.monVote == b.c.sid
		local ink

		if hovered then
			st.survol = b.c.sid
			surface.SetAlphaMultiplier(alpha)
			Draw.GradientRounded(b.x, b.y, b.w, b.h, rr, MRP.Grad.Brand)
			surface.SetAlphaMultiplier(1)
			ink = fade(MRP.Color.OverlayInk, alpha)
		else
			Draw.RoundedBox(b.x, b.y, b.w, b.h, rr, fade(MRP.Color.OverlayRaise, alpha))
			if mien then Draw.Outline(b.x, b.y, b.w, b.h, rr, S(MRP.Stroke.Hair), fade(MRP.Color.Success, alpha)) end
			ink = fade((st.monVote and not mien) and MRP.Color.OverlayMuted or MRP.Color.OverlayText, alpha)
		end

		local gx = b.x + S(MRP.Space.SM)
		MRP.Icon(mien and "check" or "user", gx, b.y + (b.h - S(BM.Glyph)) / 2, S(BM.Glyph),
			mien and not hovered and fade(MRP.Color.Success, alpha) or ink)

		local nom = b.c.nom .. (b.c.moi and " (vous)" or "")
		Draw.Text(nom, MRP.Font.WorldBodyStrong, gx + S(BM.Glyph) + S(MRP.Space.SM), b.y + b.h / 2, ink,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if mien then
			Draw.Text("votre vote", MRP.Font.WorldMicro, b.x + b.w - S(MRP.Space.SM), b.y + b.h / 2,
				fade(MRP.Color.Success, alpha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	Draw.Text(aideCurseur(st), MRP.Font.WorldBody, w / 2, h - pad - MRP.LineHeight("WorldBody", 1.3),
		fade(MRP.Color.OverlayMuted, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

local function bulletinVoter(st, sid)
	if st.monVote or st.envoi then return end

	st.envoi = true
	MRP.Play("Select", true)

	M.Request("voter", { sid = sid }, function(ok, data)
		st.envoi = nil

		local e = istable(data) and data.election
		if istable(e) then B.Appliquer(e) end
	end)
end

local function bulletinPanel(st)
	local pnl = vgui.Create("EditablePanel")
	pnl:SetMouseInputEnabled(true)
	pnl:SetKeyboardInputEnabled(false)    
	pnl:SetCursor("hand")

	function pnl:Paint()
		if MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active() then return true end

		paintBulletin(self, st, MRP.Ease.OutCubic(st.anim))
		return true
	end

	function pnl:OnMousePressed(code)
		if code ~= MOUSE_LEFT or st.monVote or st.envoi then return end

		local mx, my = self:CursorPos()

		for _, b in ipairs((bulletinRows(st))) do
			if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then
				return bulletinVoter(st, b.c.sid)
			end
		end
	end

	return pnl
end

 
function B.Appliquer(e)
	if e.phase ~= "vote" or not istable(e.cands) or #e.cands == 0 then
		if B.St then B.St.closing = true end
		return
	end

	local st = B.St

	 
	if e.monVote then B.Fini = true end
	if e.monVote and (not st or st.closing) then return end

	if not st or st.closing then
		if st and IsValid(st.panel) then st.panel:Remove() end

		st = { anim = 0, duree = math.max(1, GetGlobal2Float("MRP.ElectionFin", 0) - CurTime()) }
		B.St = st
	end

	st.cands, st.monVote = e.cands, e.monVote
	 
	if st.monVote and not st.closeAt then st.closeAt = RealTime() + 5 end
	bulletinLayout(st)

	if not IsValid(st.panel) then st.panel = bulletinPanel(st) end
	st.panel:SetSize(st.w, st.h)
end

local function bulletinDemander()
	B.NextFetch = RealTime() + 8

	M.Request("bulletin", {}, function(ok, data)
		local e = istable(data) and data.election
		if ok and istable(e) then B.Appliquer(e) end
	end)
end

hook.Add("Think", "MRP_Mairie.Bulletin", function()
	if not IsValid(LocalPlayer()) then return end

	local st = B.St
	local vote = phaseVote()

	if not vote then B.Fini = nil end
	if vote and not st and not B.Fini and RealTime() >= (B.NextFetch or 0) then return bulletinDemander() end
	if not st then return end

	if not vote or (st.closeAt and RealTime() >= st.closeAt) then st.closing = true end

	 
	if vote and not st.closing and not st.monVote and RealTime() >= (B.NextFetch or 0) then bulletinDemander() end

	st.anim = MRP.Approach(st.anim, st.closing and 0 or 1, MRP.Speed.Base)

	if st.closing and st.anim <= 0.01 then
		if IsValid(st.panel) then st.panel:Remove() end
		B.St = nil
		return
	end

	if not IsValid(st.panel) then B.St = nil return end
	if st.scrW ~= ScrW() or st.scrH ~= ScrH() then bulletinLayout(st) st.panel:SetSize(st.w, st.h) end

	 
	local hc = MRP_HUD and MRP_HUD.Config and MRP_HUD.Config.Votes or {}
	local y = math.floor(ScrH() * (hc.Top or 0.26))

	for _, card in ipairs(MRP_HUD and MRP_HUD.Votes and MRP_HUD.Votes.Cards or {}) do
		y = y + (card.h or 0) * MRP.Ease.OutCubic(card.anim or 0) + S(MRP.Space.SM)
	end

	local slide = S(BM.Slide) * (1 - MRP.Ease.OutCubic(st.anim))
	local hidden = MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active()

	st.panel:SetPos(S(hc.MarginX or 28) - slide, y)
	st.panel:SetMouseInputEnabled(not hidden and not st.monVote)
end)

 
if B.St and IsValid(B.St.panel) then B.St.panel:Remove() end
B.St, B.NextFetch = nil, 0

 
 
 

net.Receive("mrp_mairie.RegimeChoix", function()
	local delai = net.ReadUInt(10)

	if not MRP.Choose then return end

	MRP.Choose("Votre régime", {
		{ label = "Démocratie", icon = "flag", data = "democratie" },
		{ label = "Dictature", icon = "warning", data = "dictature" },
	}, function(_, _, r)
		M.Request("regime", { r = r })
	end, {
		subtitle = ("Vous êtes élu. Sans choix d'ici %s, la ville reste en démocratie. Vous pourrez en changer depuis votre bureau."):format(MRP.Clock(delai)),
		cancelLabel = "Plus tard",
	})
end)

