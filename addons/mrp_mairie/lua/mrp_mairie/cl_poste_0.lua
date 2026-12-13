-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/cl_poste.lua





























local M = MRP_Mairie
local S = MRP.Screen
local Col = S.Col

local W, H = 640, 360
local PAD = 16
local HEAD = 44                
local SIDE = 160               
local CX = SIDE + PAD          
local CW = W - CX - PAD        
local CT = HEAD + 14           
local CB = H - PAD             

 
local P = { ent = nil, s = nil, tab = "demandes", page = {}, fields = {}, confirm = nil }
M.PosteVue = P

local cur           

 
 
 

local function act(action, args)
	M.Request(action, args, function(_, data)
		if istable(data) and data.ctx then P.s = data end
	end)
end

 
local function hit(id, x, y, w, h, sound)
	if not S.Hover(x, y, w, h) then return false, false end

	S.HotEnt = cur
	S.HotID = id
	S.HotFrame = FrameNumber()

	if S.Click then
		S.Click = false
		MRP.Play(sound or "Click")
		return true, true
	end

	return false, true
end

local function label(text, x, y)
	S.Text(MRP.Upper(text), MRP.Font.Label, x, y, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function fit(text, font, w) return S.Fit(tostring(text or ""), font, w) end

 
local function pager(key, count, x, y)
	local page = math.Clamp(P.page[key] or 1, 1, math.max(1, count))
	P.page[key] = page

	if count <= 1 then return page end

	if S.Arrow(key .. ".prev", x, y, 30, 30, "left", page <= 1) then P.page[key] = page - 1 end
	S.Dots(x + 30 + 24, y + 15, page, count)
	if S.Arrow(key .. ".next", x + 78, y, 30, 30, "right", page >= count) then P.page[key] = page + 1 end

	return page
end

 
local function armed(id)
	return P.confirm and P.confirm.id == id and P.confirm.t > RealTime()
end

local function arm(id) P.confirm = { id = id, t = RealTime() + 3 } end

 
 
 

local Input = {}

local function blur()
	if IsValid(Input.frame) then Input.frame:Remove() end
	Input.frame, Input.id = nil, nil
end

local function focusField(id, max, numeric, onEnter)
	blur()

	local fr = vgui.Create("DFrame")
	fr:SetSize(8, 8)
	fr:SetPos(-64, -64)
	fr:SetTitle("")
	fr:ShowCloseButton(false)
	fr:SetDraggable(false)
	fr.Paint = function() end
	fr:MakePopup()

	local e = vgui.Create("DTextEntry", fr)
	e:SetSize(8, 8)
	e:SetNumeric(numeric == true)
	e:SetValue(P.fields[id] or "")

	e.OnChange = function(self)
		local v = self:GetValue() or ""

		if (utf8.len(v) or #v) > max then
			v = MRP.Cut(v, max)
			self:SetValue(v)
			self:SetCaretPos(#v)
		end

		P.fields[id] = v
	end

	e.OnEnter = function()
		blur()
		if onEnter then onEnter() end
	end

	e:RequestFocus()
	e:SetCaretPos(#(P.fields[id] or ""))

	Input.frame, Input.id = fr, id
end

 
 
local function field(id, x, y, w, h, opts)
	local on = Input.id == id and IsValid(Input.frame)
	local pressed, hover = hit("field." .. id, x, y, w, h, "Select")

	if pressed and not on then focusField(id, opts.max or 120, opts.numeric, opts.onEnter) on = true end

	S.Rect(x, y, w, h, MRP.Radius.SM, Col("Raise"))
	S.Outline(x, y, w, h, MRP.Radius.SM, on and 2 or 1, (on or hover) and MRP.Color.Primary or Col("Border"))

	local v = P.fields[id] or ""
	local font = MRP.Font.Body
	local tx = x + 12

	if v == "" and not on then
		S.Text(fit(opts.placeholder, font, w - 24), font, tx, y + h / 2, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		 
		local shown = v

		while S.TextW(shown, font) > w - 30 and #shown > 0 do
			shown = utf8.sub and utf8.sub(shown, 2) or string.sub(shown, 2)
		end

		S.Text(shown, font, tx, y + h / 2, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if on and math.floor(RealTime() * 2) % 2 == 0 then
			S.Rect(tx + S.TextW(shown, font) + 2, y + 8, 2, h - 16, 1, Col("Text"))
		end
	end
end

 
local function take(id)
	local v = string.Trim(P.fields[id] or "")
	P.fields[id] = nil
	if Input.id == id then blur() end
	return v
end

 
hook.Add("GUIMousePressed", "MRP_Mairie.Poste", function()
	if Input.id and not (S.HotID == "field." .. Input.id and S.HotFrame >= FrameNumber() - 1) then
		blur()
	end
end)

 
 
 

 
local NOMS = { cameras = "Caméras" }

 
 
 
 
local function onglets(s)
	local t = { { "demandes", "Demandes", "message", #(s.demandes or {}) } }

	if s.estMaire then
		t[#t + 1] = { "caisse", "Caisse", "bank" }
		t[#t + 1] = { "mises", "Mises à prix", "target" }
	end

	t[#t + 1] = { "licences", "Licences", "license" }
	if s.estMaire then t[#t + 1] = { "ville", "Ville", "flag" } end

	 
	if s.estMaire and s.regimeActif then
		t[#t + 1] = { "regime", "Régime", s.regime == "dictature" and "warning" or "flag" }
		if s.ordres then t[#t + 1] = { "ordres", "Ordres", "target" } end
	end

	local more = {}
	hook.Run("MRP_Mairie.PosteOnglets", more, s)

	for _, e in ipairs(more) do
		if isstring(e[1]) then
			t[#t + 1] = { e[1], e[3] or NOMS[e[1]] or e[1], e[2] or "more" }
		end
	end

	return t
end

local function header(s)
	S.Text("Mairie", MRP.Font.H3, PAD, HEAD / 2 + 1, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local right = W - PAD - 30 - 8 - (s.estMaire and (104 + 8) or 0)
	local sx = PAD + S.TextW("Mairie", MRP.Font.H3) + 12
	local sub = s.estMaire and (s.regime == "dictature" and "Bureau du dictateur" or "Bureau du maire") or "Intérim du maire"

	S.Text(fit(sub, MRP.Font.Small, right - sx - 8), MRP.Font.Small, sx, HEAD / 2 + 2, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if S.IconButton("close", W - PAD - 30, 7, 30, 30, "close", { size = 0.5 }) then
		S.Unfocus()
	end

	 
	if s.estMaire then
		local dans = s.paniqueDans or 0
		if S.Button("panique", W - PAD - 30 - 8 - 104, 7, 104, 30, dans > 0 and (dans .. " s") or "Alerte",
			{ variant = "danger", icon = "warning", disabled = dans > 0, font = MRP.Font.Caption }) then
			act("panique")
		end
	end

	S.Rect(0, HEAD, W, 1, 0, Col("Border"))
end

local function menu(s)
	local tabs = onglets(s)
	local valid = false

	for _, t in ipairs(tabs) do if t[1] == P.tab then valid = true end end
	if not valid then P.tab = tabs[1][1] end

	S.Rect(0, HEAD + 1, SIDE, H - HEAD - 1, 0, Col("Raise"))
	S.Rect(SIDE - 1, HEAD + 1, 1, H - HEAD - 1, 0, Col("Border"))

	local x, w, h = 8, SIDE - 16, 32
	local y = HEAD + 10

	for _, t in ipairs(tabs) do
		local on = P.tab == t[1]
		local pressed, hover = hit("tab." .. t[1], x, y, w, h, "Tab")

		if pressed and not on then P.tab = t[1] blur() end

		if on then
			S.Rect(x, y, w, h, MRP.Radius.SM, Col("Track"))
			S.Rect(x, y + 8, 3, h - 16, 2, MRP.Brand.Peach)
		elseif hover then
			S.Outline(x, y, w, h, MRP.Radius.SM, 1, MRP.Color.Primary)
		end

		S.Icon(t[3] or "info", x + 12, y + (h - 16) / 2, 16, on and MRP.Brand.Peach or Col("Muted"))

		 
		local tw = w - 36 - 8
		local n = t[4] or 0

		if n > 0 then
			local txt = n > 99 and "99+" or tostring(n)
			local bw = math.max(18, S.TextW(txt, MRP.Font.Caption) + 10)

			S.Rect(x + w - 6 - bw, y + (h - 18) / 2, bw, 18, MRP.Radius.Pill, MRP.Color.Warning)
			S.Text(txt, MRP.Font.Caption, x + w - 6 - bw / 2, y + h / 2, MRP.Color.TextOnBrand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			tw = tw - bw - 4
		end

		local font = on and MRP.Font.SmallStrong or MRP.Font.Small
		S.Text(fit(t[2], font, tw), font, x + 36, y + h / 2,
			on and Col("Text") or Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		y = y + h + 4
	end
end

 
local function titre(text, y)
	S.Text(fit(text, MRP.Font.BodyStrong, CW - 130), MRP.Font.BodyStrong, CX, y or (CT + 15), Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
local function vide(text, sub)
	local my = (CT + CB) / 2

	S.Text(fit(text, MRP.Font.BodyStrong, CW - 20), MRP.Font.BodyStrong, CX + CW / 2, sub and my - 10 or my, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if sub then
		S.Text(fit(sub, MRP.Font.Small, CW - 20), MRP.Font.Small, CX + CW / 2, my + 14, Col("Muted"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

 
 
 

local PER_DEM = 2

local function demandes(s)
	local liste = s.demandes or {}

	if #liste == 0 then
		vide("Aucune demande sur le bureau.", "La ville est calme.")
		return
	end

	local pages = math.ceil(#liste / PER_DEM)
	field("mot", CX, CT, CW - (pages > 1 and 120 or 0), 32,
		{ placeholder = "Un mot pour le demandeur (facultatif)", max = M.Limits.Motif })
	local page = pager("dem", pages, CX + CW - 108, CT + 1)

	local y = CT + 42
	local ch = (CB - y + 8) / PER_DEM
	local tw = CW - 58

	for i = (page - 1) * PER_DEM + 1, math.min(#liste, page * PER_DEM) do
		local d = liste[i]
		local def = M.Types[d.type] or { label = d.type, icon = "info" }
		local qui = d.cible and (d.nom .. " → " .. d.cible) or d.nom
		local bh = ch - 8
		local tx = CX + 44

		S.Rect(CX, y, CW, bh, MRP.Radius.MD, Col("Raise"))
		S.Icon(def.icon, CX + 12, y + 12, 20, d.type == "mandat" and MRP.Color.Warning or MRP.Brand.Peach)

		S.Text(fit(def.label .. " - " .. qui, MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong,
			tx, y + 22, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local meta = "Expire dans " .. MRP.Clock(d.reste)
		if d.prix and d.prix > 0 then meta = meta .. (", %s déjà payés"):format(MRP.Money(d.prix)) end
		S.Text(fit(meta, MRP.Font.Small, tw), MRP.Font.Small, tx, y + 44, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		 
		local motif = d.motif ~= "" and ("« " .. d.motif .. " »") or "Sans motif."
		S.Text(fit(motif, MRP.Font.Small, tw), MRP.Font.Small, tx, y + 66, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local bw, by = 112, y + bh - 10 - 32
		if S.Button("dem.non." .. d.id, CX + CW - 12 - bw * 2 - 8, by, bw, 32, "Refuser", { variant = "danger", icon = "close" }) then
			act("decider", { id = d.id, ok = false, mot = take("mot") })
		end
		if S.Button("dem.oui." .. d.id, CX + CW - 12 - bw, by, bw, 32, d.type == "rancon" and "Payer" or "Accepter",
			{ variant = "success", icon = d.type == "rancon" and "money" or "check" }) then
			act("decider", { id = d.id, ok = true, mot = take("mot") })
		end

		y = y + ch
	end
end

 
 
 

local function attente(sec)
	return sec and sec > 0 and ("dans " .. MRP.Clock(sec)) or nil
end

local function caisse(s)
	local L, LW = CX, 214

	label("Caisse de la ville", L, CT + 8)
	S.Text(fit(MRP.Money(s.solde), MRP.Font.H2, LW), MRP.Font.H2, L, CT + 38, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	 
	label("Impôt sur les salaires", L, CT + 72)

	local taux = P.taux or s.taux
	local max = s.tauxMax or 15
	local ry = CT + 86

	if S.IconButton("taux.moins", L, ry, 32, 32, "minus", { disabled = taux <= 0 }) then
		P.taux, P.tauxAt = math.max(0, taux - 1), RealTime() + 0.7
	end
	S.Text(taux .. " %", MRP.Font.H3, L + 70, ry + 16, Col("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if S.IconButton("taux.plus", L + 108, ry, 32, 32, "plus", { disabled = taux >= max }) then
		P.taux, P.tauxAt = math.min(max, taux + 1), RealTime() + 0.7
	end
	S.Text(fit(("max %d %%"):format(max), MRP.Font.Small, LW - 152), MRP.Font.Small, L + 152, ry + 16, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if P.taux and RealTime() > (P.tauxAt or 0) then
		if P.taux ~= s.taux then act("taux", { taux = P.taux }) end
		P.taux = nil
	end

	local p, f = s.prime or {}, s.fete or {}

	if S.Button("prime", L, CT + 132, LW, 48, "Verser la prime", { icon = "shield",
		sub = attente(p.dans) or (MRP.Money(p.montant or 0) .. " aux services"),
		disabled = (p.dans or 0) > 0 }) then
		act("prime")
	end

	 
	local armedFete = armed("fete")
	if S.Button("fete", L, CT + 188, LW, 48, armedFete and "Confirmer la fête" or "Lancer la fête", { variant = "primary", icon = "sparkle",
		sub = attente(f.dans) or ("%s par habitant"):format(MRP.Money(f.par or 0)),
		disabled = (f.dans or 0) > 0 }) then
		if armedFete then P.confirm = nil act("fete") else arm("fete") end
	end

	if not attente(f.dans) and (f.cout or 0) > 0 then
		S.Text(fit(("Coût total : %s"):format(MRP.Money(f.cout)), MRP.Font.Small, LW), MRP.Font.Small,
			L, CT + 250, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	local R = L + LW + 24
	local rw = CX + CW - R

	S.Rect(R - 12, CT, 1, CB - CT, 0, Col("Border"))
	label("Journal", R, CT + 8)

	local j = s.journal or {}
	if #j == 0 then S.Text("Aucun mouvement.", MRP.Font.Small, R, CT + 34, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end

	local step = 26
	local rows = math.floor((CB - (CT + 34)) / step) + 1

	for i = 1, math.min(#j, rows) do
		local e = j[i]
		local y = CT + 34 + (i - 1) * step
		local amount = (e.d >= 0 and "+" or "−") .. MRP.Money(math.abs(e.d))
		local aw = S.TextW(amount, MRP.Font.SmallStrong)

		S.Text(fit(e.l, MRP.Font.Small, rw - aw - 10), MRP.Font.Small, R, y, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text(amount, MRP.Font.SmallStrong, CX + CW, y, e.d >= 0 and MRP.Color.Success or MRP.Color.Danger, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

 
 
 

local PER_WANTED = 4

local function mises(s)
	local FW = 150

	label("Mises à prix", CX, CT + 8)
	S.Text(fit(("Payées à l'agent qui écroue, %s au plus"):format(MRP.Money(s.misePrixMax or 0)), MRP.Font.Small, CW - FW - 12),
		MRP.Font.Small, CX, CT + 28, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	field("montant", CX + CW - FW, CT + 2, FW, 32, { placeholder = "Montant", max = 7, numeric = true })

	local w = s.recherches or {}

	if #w == 0 then
		vide("Personne n'est recherché en ce moment.")
		return
	end

	local pages = math.ceil(#w / PER_WANTED)
	local page = pager("wanted", pages, CX + CW - 108, CB - 30)
	local y = CT + 46
	local rh = 46
	local bw = 140

	for i = (page - 1) * PER_WANTED + 1, math.min(#w, page * PER_WANTED) do
		local r = w[i]
		local tw = CW - 44 - bw - 20

		S.Rect(CX, y, CW, rh, MRP.Radius.MD, Col("Raise"))
		S.Icon("target", CX + 12, y + (rh - 20) / 2, 20, MRP.Color.Warning)
		S.Text(fit(r.nom, MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong, CX + 44, y + 16, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text(fit(r.raison ~= "" and r.raison or "Sans motif", MRP.Font.Small, tw), MRP.Font.Small, CX + 44, y + 33, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if r.prime then
			S.Text(fit(MRP.Money(r.prime), MRP.Font.H3, bw), MRP.Font.H3, CX + CW - 14, y + rh / 2, MRP.Color.Warning, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		elseif S.Button("mise." .. r.uid, CX + CW - 8 - bw, y + 7, bw, 32, "Mettre à prix", { icon = "target", font = MRP.Font.SmallStrong }) then
			act("miseprix", { uid = r.uid, montant = tonumber(take("montant")) or 0 })
		end

		y = y + rh + 6
	end
end

 
 
 

local PER_LIC = 4

local function licences(s)
	local l = s.licences or {}

	titre(#l == 1 and "1 licence d'arme délivrée" or ("%d licences d'arme délivrées"):format(#l), CT + 16)
	local page = pager("lic", math.ceil(#l / PER_LIC), CX + CW - 108, CT + 1)

	if #l == 0 then
		vide("Aucune licence en circulation.")
		return
	end

	local y = CT + 42
	local rh = 54
	local bw = 120

	for i = (page - 1) * PER_LIC + 1, math.min(#l, page * PER_LIC) do
		local x = l[i]
		local id = "lic." .. x.cle
		local tw = CW - 44 - bw - 20

		S.Rect(CX, y, CW, rh, MRP.Radius.MD, Col("Raise"))
		S.Icon("license", CX + 12, y + (rh - 20) / 2, 20, x.on and MRP.Brand.Peach or Col("Muted"))
		S.Text(fit(x.nom, MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong, CX + 44, y + 18, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text(fit(("Délivrée le %s%s"):format(os.date("%d/%m", x.t), x.on and ", en ville" or ""), MRP.Font.Small, tw), MRP.Font.Small,
			CX + 44, y + 37, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local sure = armed(id)
		if S.Button(id, CX + CW - 10 - bw, y + 11, bw, 32, sure and "Confirmer" or "Retirer", { variant = "danger", icon = "trash", font = MRP.Font.SmallStrong }) then
			if sure then P.confirm = nil act("retirer_licence", { cle = x.cle }) else arm(id) end
		end

		y = y + rh + 6
	end
end

 
 
 

local PER_LOI = 4

local function ville(s)
	local L, LW = CX, 196

	 
	label("Annonce à la ville", L, CT + 8)

	local function annoncer() act("annonce", { texte = take("annonce") }) end

	field("annonce", L, CT + 22, LW, 34, { placeholder = "Votre annonce", max = M.Limits.Annonce, onEnter = annoncer })

	local dans = s.annonceDans or 0
	if S.Button("annonce", L, CT + 62, LW, 40, dans > 0 and ("Dans %d s"):format(dans) or "Annoncer",
		{ variant = "primary", icon = "bell", disabled = dans > 0 }) then
		annoncer()
	end

	 
	label("Couvre-feu", L, CT + 128)
	S.Text(fit(s.couvrefeu and "En place." or "La ville circule librement.", MRP.Font.Small, LW), MRP.Font.Small, L, CT + 148,
		s.couvrefeu and MRP.Color.Warning or Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local sure = armed("cf")
	local lbl = s.couvrefeu and "Lever" or (sure and "Confirmer" or "Décréter")
	if S.Button("couvrefeu", L, CT + 164, LW, 40, lbl, { variant = s.couvrefeu and "ghost" or "danger", icon = "warning" }) then
		if s.couvrefeu then
			act("couvrefeu", { on = false })
		elseif sure then
			P.confirm = nil
			act("couvrefeu", { on = true })
		else
			arm("cf")
		end
	end

	 
	local R = L + LW + 24
	local rw = CX + CW - R
	local lois = s.lois or {}

	S.Rect(R - 12, CT, 1, CB - CT, 0, Col("Border"))
	label(("Lois (%d)"):format(#lois), R, CT + 8)

	local function ajouter() act("loi_plus", { texte = take("loi") }) end

	field("loi", R, CT + 22, rw - 40, 34, { placeholder = "Nouvelle loi", max = M.Limits.Loi, onEnter = ajouter })
	if S.IconButton("loi.plus", CX + CW - 34, CT + 22, 34, 34, "plus") then ajouter() end

	local page = pager("lois", math.ceil(#lois / PER_LOI), CX + CW - 108, CB - 30)
	local y = CT + 66
	local tw = rw - 40

	for i = (page - 1) * PER_LOI + 1, math.min(#lois, page * PER_LOI) do
		local loi = lois[i]

		S.Wrap(("%d. %s"):format(loi.i, loi.texte), MRP.Font.Small, R, y + 2, tw,
			loi.fixe and Col("Muted") or Col("Text"), 2, 17)

		if loi.fixe then
			S.Icon("lock", CX + CW - 26, y + 7, 18, Col("Muted"))
		else
			local id = "loi." .. loi.i
			if S.IconButton(id, CX + CW - 30, y + 2, 30, 30, armed(id) and "check" or "trash", { size = 0.55 }) then
				if armed(id) then P.confirm = nil act("loi_moins", { i = loi.i }) else arm(id) end
			end
		end

		y = y + 44
	end
end

 
 
 

local REGIMES = {
	{ id = "democratie", nom = "Démocratie", icon = "flag",    bouton = "Gouverner en démocratie" },
	{ id = "dictature",  nom = "Dictature",  icon = "warning", bouton = "Proclamer la dictature" },
}

local function regime(s)
	label("Régime en place", CX, CT + 8)

	local libre = s.regimeLibre == true
	local dans = s.regimeDans or 0
	local sub = libre and "Choix d'installation : vous pouvez encore changer d'avis librement."
		or dans > 0 and ("Prochain changement possible dans %s."):format(MRP.Clock(dans))
		or "Vous pouvez changer de régime."

	S.Text(fit(sub, MRP.Font.Small, CW), MRP.Font.Small, CX, CT + 28, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local gap = 12
	local cw = (CW - gap) / 2
	local y, ch = CT + 44, CB - CT - 44

	for i, r in ipairs(REGIMES) do
		local x = CX + (i - 1) * (cw + gap)
		local on = s.regime == r.id

		S.Rect(x, y, cw, ch, MRP.Radius.MD, Col("Raise"))
		if on then S.Outline(x, y, cw, ch, MRP.Radius.MD, 2, MRP.Brand.Peach) end

		S.Icon(r.icon, x + 12, y + 12, 18, on and MRP.Brand.Peach or Col("Muted"))
		S.Text(r.nom, MRP.Font.BodyStrong, x + 38, y + 21, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if on then
			S.Text("En place", MRP.Font.Caption, x + cw - 12, y + 21, MRP.Brand.Peach, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		local ly = y + 40
		for _, ligne in ipairs((s.regimeAutres or {})[r.id] or {}) do
			if ly > y + ch - 66 then break end
			ly = ly + S.Wrap("- " .. ligne, MRP.Font.Small, x + 12, ly, cw - 24, Col("Soft"), 2, 16) + 2
		end

		if not on then
			local id = "regime." .. r.id
			local sure = armed(id)
			local bloque = not libre and dans > 0

			if S.Button(id, x + 10, y + ch - 46, cw - 20, 36, sure and "Confirmer" or r.bouton,
				{ variant = r.id == "dictature" and "danger" or "primary", icon = r.icon, disabled = bloque, font = MRP.Font.SmallStrong }) then
				if sure then P.confirm = nil act("regime", { r = r.id }) else arm(id) end
			end
		end
	end
end

local PER_CIT = 4

local function ordres(s)
	local FW = 190

	label("Ordres à la police", CX, CT + 8)
	S.Text(fit(s.mandats and "Avis de recherche et mandats, sans demande d'un agent." or "Avis de recherche, sans demande d'un agent.",
		MRP.Font.Small, CW - FW - 12), MRP.Font.Small,
		CX, CT + 28, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	field("ordre", CX + CW - FW, CT + 2, FW, 32, { placeholder = "Motif", max = M.Limits.Motif })

	local c = s.citoyens or {}

	if #c == 0 then
		vide("Personne d'autre en ville.")
		return
	end

	local page = pager("cit", math.ceil(#c / PER_CIT), CX + CW - 108, CB - 30)
	local y = CT + 46
	local rh = 46
	local bw = 86
	local mandats = s.mandats == true

	local function motif() return string.Trim(P.fields.ordre or "") end

	for i = (page - 1) * PER_CIT + 1, math.min(#c, page * PER_CIT) do
		local r = c[i]
		local tw = CW - 44 - bw * (mandats and 2 or 1) - 30
		local etat = r.wanted and (r.warrant and "Recherché, mandat en cours" or "Recherché")
			or r.warrant and "Mandat en cours" or "Rien contre lui"

		S.Rect(CX, y, CW, rh, MRP.Radius.MD, Col("Raise"))
		S.Icon("user", CX + 12, y + (rh - 20) / 2, 20, (r.wanted or r.warrant) and MRP.Color.Warning or Col("Muted"))
		S.Text(fit(r.nom, MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong, CX + 44, y + 16, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text(fit(etat, MRP.Font.Small, tw), MRP.Font.Small, CX + 44, y + 33, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if S.Button("ordre.avis." .. r.uid, CX + CW - 8 - bw * (mandats and 2 or 1) - (mandats and 6 or 0), y + 7, bw, 32, "Avis",
			{ icon = "warning", disabled = r.wanted, font = MRP.Font.SmallStrong }) then
			act("ordre", { uid = r.uid, type = "avis", motif = motif() })
		end

		if mandats and S.Button("ordre.mandat." .. r.uid, CX + CW - 8 - bw, y + 7, bw, 32, "Mandat",
			{ icon = "search", disabled = r.warrant, font = MRP.Font.SmallStrong }) then
			act("ordre", { uid = r.uid, type = "mandat", motif = motif() })
		end

		y = y + rh + 6
	end
end

 
 
 

local PAGES = { demandes = demandes, caisse = caisse, mises = mises, licences = licences, ville = ville, regime = regime, ordres = ordres }

local function veille()
	S.Rect(0, 0, W, H, 0, Col("Bg"))
	S.Rect(PAD + 6, 70, 6, 92, 3, MRP.Brand.Peach)

	S.Text("Mairie", MRP.Font.H1, PAD + 30, 96, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text("Bureau du maire", MRP.Font.H3, PAD + 30, 138, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local n = GetGlobal2Int("MRPMairie.N", 0)

	S.Text(("Demandes en attente : %d"):format(n), MRP.Font.BodyStrong, PAD + 30, 214,
		n > 0 and MRP.Color.Warning or Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text("Caisse : " .. MRP.Money(GetGlobal2Int("MRPMairie.Solde", 0)), MRP.Font.BodyStrong, PAD + 30, 248,
		Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text("[{touche:+use}] Ouvrir le bureau", MRP.Font.Caption, PAD + 30, 312, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
local function bureau(s)
	S.Rect(0, 0, W, H, 0, Col("Bg"))
	header(s)
	menu(s)

	local fn = PAGES[P.tab]
	if fn then
		fn(s)
	else
		 
		hook.Run("MRP_Mairie.PostePage", P.tab, s, CX, CT, CW, CB - CT)
	end
end

function M.DrawPoste(ent)
	local D = MRP.Device
	local eye = EyePos()
	local dist = eye:DistToSqr(ent:GetPos())

	if dist > D.DrawDist * D.DrawDist then return end

	local surf = M.Config.Ecran
	local o, ang, right, down, normal = S.Place(ent, surf)

	if (eye - o):Dot(normal) <= 0 then return end

	local focused = S.Focused(ent) and P.ent == ent and istable(P.s)
	local cx, cy

	if focused then cx, cy = S.Aim(ent, o, right, down, normal, surf.width, W, H) end

	local tier = S.Resolution and S.Resolution(ent, o, right, surf.width, W) or 1

	cur = ent

	cam.Start3D2D(o, ang, S.Scale(surf.width, W, tier))
		S.Begin(ent, cx, cy, tier)

		if focused then bureau(P.s) else veille() end

		S.End()
	cam.End3D2D()

	cur = nil
end

 
 
 

function M.OuvrirPoste(ent, s)
	if not IsValid(ent) then return end

	P.ent, P.s = ent, s
	P.confirm, P.taux = nil, nil
	P.fields = {}
	P.next = RealTime() + 3

	if not S.Focused(ent) then S.Focus(ent, M.Config.Ecran) end
end

hook.Add("Think", "MRP_Mairie.Poste", function()
	if not IsValid(P.ent) then return end

	if not S.Focused(P.ent) then
		 
		blur()
		P.ent, P.s = nil, nil
		return
	end

	 
	if RealTime() > (P.next or 0) then
		P.next = RealTime() + 3
		M.Request("etat", nil, function(ok, data)
			if ok and istable(data) and data.ctx and IsValid(P.ent) then P.s = data end
		end)
	end
end)

 
 
 
 
 
 
 
 
 
 

do
	local ONGLET = "mairie_demandes"
	local OP = { Accepter = 1, Refuser = 2, Lever = 3 }
	local vue = { page = 1, mode = nil, confirm = nil }

	local function donnees(s)
		local l = istable(s) and s.mairieDemandes
		if not istable(l) then return nil end

		l.types = l.types or {}
		l.demandes = l.demandes or {}
		l.miennes = l.miennes or {}

		return l
	end

	hook.Add("MRP_Police.PosteOnglets", "MRP_Mairie.Demandes", function(t, s)
		 
		if not istable(t) or ispanel(t) then return end

		local l = donnees(s)
		if not l or (next(l.types) == nil and #l.miennes == 0) then return end

		t[#t + 1] = { ONGLET, ("Demandes (%d)"):format(#l.demandes), "bell" }
	end)

	hook.Remove("MRP_Police.PosteOnglets", "MRP_Mairie.Licences")
	hook.Remove("MRP_Police.PostePage", "MRP_Mairie.Licences")

	local function geste(op, n)
		net.Start("mrp_mairie.PoliceDemande")
			net.WriteUInt(op, 2)
			net.WriteUInt(n, 32)
		net.SendToServer()
	end

	local function arme(id) return vue.confirm and vue.confirm.id == id and vue.confirm.t > RealTime() end

	 
	local function quoi(l)
		local mots = {}

		if l.types.licence then mots[#mots + 1] = "LICENCES D'ARME" end
		if l.types.mandat then mots[#mots + 1] = "MANDATS" end
		if l.types.avis then mots[#mots + 1] = "AVIS DE RECHERCHE" end

		if #mots == 0 then return "VOS DEMANDES EN ATTENTE" end

		return (l.relais and "SANS MAIRE NI CHEF, " or "") .. "VOUS TRANCHEZ : " .. table.concat(mots, ", ")
	end

	local function titreDe(d)
		if d.type == "licence" then return tostring(d.nom or "?") end
		return ("%s → %s"):format(d.nom or "?", d.cible or "?")
	end

	hook.Add("MRP_Police.PostePage", "MRP_Mairie.Demandes", function(id, s, x, y, w, h)
		if id ~= ONGLET or not istable(s) then return end

		local Sc = MRP.Screen
		local C = Sc.Col
		local l = donnees(s) or { types = {}, demandes = {}, miennes = {} }
		local tranche = next(l.types) ~= nil

		 
		local modes = {}
		if tranche then modes[#modes + 1] = { "file", ("À trancher (%d)"):format(#l.demandes), "bell" } end
		if l.mandats then modes[#modes + 1] = { "mandats", ("Mandats en cours (%d)"):format(#l.mandats), "search" } end
		modes[#modes + 1] = { "miennes", ("Mes demandes (%d)"):format(#l.miennes), "user" }

		local valide = false
		for _, m in ipairs(modes) do if m[1] == vue.mode then valide = true end end
		if not valide then vue.mode = modes[1][1] end

		local bx = x
		for _, m in ipairs(modes) do
			local bw = 168
			if Sc.Button("dem.mode." .. m[1], bx, y, bw, 28, m[2],
				{ variant = vue.mode == m[1] and "primary" or "ghost", icon = m[3], font = MRP.Font.Small }) then
				vue.mode, vue.page = m[1], 1
			end
			bx = bx + bw + 6
		end

		Sc.Text(quoi(l), MRP.Font.MonoSmall, x, y + 44, C("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local top = y + 58
		local list = vue.mode == "mandats" and l.mandats or vue.mode == "miennes" and l.miennes or l.demandes

		if #list == 0 then
			local vide = vue.mode == "mandats" and { "search", "Aucun mandat en cours", "Les mandats accordés apparaissent ici jusqu'à leur fin" }
				or vue.mode == "miennes" and { "user", "Aucune demande en attente", "Téléphone (Fichier), onglet Avis et mandats, ou C devant une porte" }
				or { "bell", "Aucune demande", "Les demandes du guichet, des agents et du téléphone arrivent ici" }

			Sc.Rect(x, top, w, 58, MRP.Radius.MD, C("Sunken"))
			Sc.Icon(vide[1], x + 14, top + 17, 24, C("Muted"))
			Sc.Text(vide[2], MRP.Font.BodyStrong, x + 50, top + 20, C("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			Sc.Text(vide[3], MRP.Font.Small, x + 50, top + 40, C("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return true
		end

		local rh = 46
		local par = math.max(1, math.floor((h - 58 - 34) / rh))
		local pages = math.ceil(#list / par)
		vue.page = math.Clamp(vue.page, 1, pages)

		local ly = top
		for i = (vue.page - 1) * par + 1, math.min(#list, vue.page * par) do
			local d = list[i]
			local def = M.Types[d.type] or { label = "Mandat de perquisition", icon = "search" }
			local bw1, bw2 = 104, 96
			local by = ly + (rh - 6 - 28) / 2

			Sc.Rect(x, ly, w, rh - 6, MRP.Radius.SM, C("Raise"))

			if vue.mode == "mandats" then
				Sc.Icon("search", x + 10, ly + 12, 16, C("Muted"))
				Sc.Text(Sc.Fit(tostring(d.nom or "?"), MRP.Font.BodyStrong, w - 34 - bw2 - 16), MRP.Font.BodyStrong, x + 34, ly + 13,
					C("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				Sc.Text("Mandat de perquisition en cours", MRP.Font.Small, x + 34, ly + 29, C("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

				local cid = "dem.lever." .. d.uid
				if Sc.Button(cid, x + w - 8 - bw2, by, bw2, 28, arme(cid) and "Confirmer" or "Lever",
					{ variant = "ghost", icon = "close", font = MRP.Font.Small }) then
					if arme(cid) then vue.confirm = nil geste(OP.Lever, d.uid) else vue.confirm = { id = cid, t = RealTime() + 3 } end
				end
			else
				local mienne = vue.mode == "miennes"
				local room = mienne and (w - 50) or (w - 34 - bw1 - bw2 - 24)
				local detail = d.type == "licence" and ("%s, %s"):format(def.label, MRP.Money(d.prix or 0))
					or (def.label .. ((d.motif or "") ~= "" and (" : " .. d.motif) or ""))

				Sc.Icon(def.icon, x + 10, ly + 12, 16, C("Muted"))
				Sc.Text(Sc.Fit(mienne and (d.cible or def.label) or titreDe(d), MRP.Font.BodyStrong, room), MRP.Font.BodyStrong,
					x + 34, ly + 13, C("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				Sc.Text(Sc.Fit(("%s, expire dans %s"):format(detail, MRP.Clock(d.reste or 0)), MRP.Font.Small, room), MRP.Font.Small,
					x + 34, ly + 29, C("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

				if not mienne then
					local bx2 = x + w - 8 - bw1

					if Sc.Button("dem.ok." .. d.id, bx2, by, bw1, 28, "Accorder", { variant = "success", icon = "check", font = MRP.Font.Small }) then
						vue.confirm = nil
						geste(OP.Accepter, d.id)
					end

					bx2 = bx2 - 6 - bw2
					local cid = "dem.non." .. d.id

					if Sc.Button(cid, bx2, by, bw2, 28, arme(cid) and "Confirmer" or "Refuser", { variant = "ghost", icon = "close", font = MRP.Font.Small }) then
						if arme(cid) then vue.confirm = nil geste(OP.Refuser, d.id) else vue.confirm = { id = cid, t = RealTime() + 3 } end
					end
				end
			end

			ly = ly + rh
		end

		if pages > 1 then
			if Sc.Arrow("dem.prev", x + w - 70, y + h - 28, 28, 28, "left", vue.page <= 1) then vue.page = vue.page - 1 end
			if Sc.Arrow("dem.next", x + w - 32, y + h - 28, 28, 28, "right", vue.page >= pages) then vue.page = vue.page + 1 end
		end

		return true
	end)
end

