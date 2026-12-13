-- oink.industries
-- lua source: addons/mrp_sreport/lua/mrp_sreport/cl_signalement.lua
















local T = MRP_SReport

local function S(n) return MRP.S(n) end

local function phrase(id, ...) return slib.getLang("sreport", sReport.config.language, id, ...) end

local function refus(texte)
	MRP.Notify({ title = "Signalement", text = texte, kind = "danger" })
end

 
 
 

 
local function envoyer(cible, motif, message)
	net.Start("sReport:Networking")
		net.WriteUInt(0, 3)
		net.WriteBit(0)
		net.WriteEntity(IsValid(cible) and cible or Entity(0))
		net.WriteUInt(motif, 5)
		net.WriteString(message)
	net.SendToServer()
end

 
local function noter(id, bien)
	net.Start("sReport:Networking")
		net.WriteUInt(0, 3)
		net.WriteBit(1)
		net.WriteUInt(id, 16)
		net.WriteBool(bien)
	net.SendToServer()
end

T.Envoyer, T.Noter = envoyer, noter

 
 
function T.Verifier(cible, motif, message)
	local cfg = sReport.config
	local nom = cfg.reasons[motif or 0]

	if not nom then return "Choisissez un motif." end
	if not IsValid(cible) and not cfg.no_player_reasons[nom] then return phrase("select_a_player") end

	local mine = 0
	for _, r in pairs(sReport.reports or {}) do
		if r.reporter == LocalPlayer() then mine = mine + 1 end
	end

	if mine >= cfg.max_reports then return phrase("reached_max_reports_limit", cfg.max_reports) end

	local n = #(message or "")
	if n < cfg.char_limit.min then return phrase("min_comment_reached", cfg.char_limit.min) end
	if n > cfg.char_limit.max then return phrase("max_comment_reached", cfg.char_limit.max) end
end

 
 
 

local function titre(parent, texte, marge)
	local t = vgui.Create("MRPSectionTitle", parent)
	t:SetText(texte)
	t:Dock(TOP)
	t:DockMargin(0, marge and S(MRP.Space.MD) or 0, 0, S(MRP.Space.XS))

	return t
end

 
 
 
function T.DerniereAction()
	local logs = sReport.logs or {}
	local last = logs[#logs]
	if not last then return end

	local motif = last.action == 1 and T.IndexMotif("RDM") or last.action == 2 and T.IndexMotif("RDA") or nil

	return IsValid(last.attacker) and last.attacker:IsPlayer() and last.attacker or nil, motif
end

 
local function confirmer(f)
	if f.mrpConfirme then return end
	f.mrpConfirme = true

	local delai = tonumber(sReport.config.close_after_report) or 5
	if delai <= 0 then f:Close() return end

	f.Body:Clear()
	f.Body:SetMouseInputEnabled(true)

	local box = vgui.Create("Panel", f.Body)
	box:Dock(FILL)
	box.Paint = function(_, w, h)
		local ic = S(64)
		MRP.Icon("success", w / 2 - ic / 2, h * 0.32 - ic / 2, ic, MRP.Color.Success)
		MRP.Draw.Text(phrase("you_submitted_report"), MRP.Font.H2, w / 2, h * 0.32 + ic * 0.75, MRP.Color.Text,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		MRP.Draw.Text("Un membre du staff va s'en occuper.", MRP.Font.Body, w / 2, h * 0.32 + ic * 0.75 + S(34),
			MRP.Color.TextSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		local reste = math.max(0, math.ceil(delai - (SysTime() - (f.closing or SysTime()))))
		MRP.Draw.Text(phrase("closing_in", reste), MRP.Font.Small, w / 2, h - S(MRP.Space.LG), MRP.Color.TextMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	f.mrpFermeA = SysTime() + delai
end

function T.OuvrirSignalement(texte)
	if IsValid(T.Fenetre) then T.Fenetre:Remove() end

	local cfg = sReport.config

	local f = vgui.Create("MRPFrame")
	f:SetTitle(phrase("create_ticket"))
	f:SetSubtitle("Le staff en ligne le reçoit aussitôt")
	f:SetResponsiveSize(0.3, 0.6, 460, 520, 600, 640)

	T.Fenetre = f
	sReport.report_menu = f
	f.frame = f.Body    

	local body = f.Body

	 
	titre(body, phrase("reason"))

	local motif = vgui.Create("MRPComboBox", body)
	motif:Dock(TOP)
	motif:SetPlaceholder("Choisir un motif")
	motif:SetIcon("flag")

	for i, nom in ipairs(cfg.reasons) do motif:AddChoice(nom, i) end

	 
	titre(body, phrase("offender"), true)

	local cible = vgui.Create("MRPComboBox", body)
	cible:Dock(TOP)
	cible:SetPlaceholder("Choisir un joueur")
	cible:SetIcon("user")

	local joueurs = {}
	for _, ply in ipairs(player.GetAll()) do
		if IsValid(ply) and ply ~= LocalPlayer() and not ply:IsBot() then joueurs[#joueurs + 1] = ply end
	end
	table.sort(joueurs, function(a, b) return string.lower(MRP_SReport.Nom(a)) < string.lower(MRP_SReport.Nom(b)) end)

	cible:AddChoice("Personne en particulier", false)
	for _, ply in ipairs(joueurs) do cible:AddChoice(MRP_SReport.Nom(ply), ply) end

	 
	titre(body, phrase("comment"), true)

	local message = vgui.Create("MRPTextEntry", body)
	message:Dock(TOP)
	message:SetMultiline(true)
	message:SetTall(S(120))
	message:SetPlaceholder(("Ce qui s'est passé, en quelques mots (%d à %d caractères)"):format(cfg.char_limit.min, cfg.char_limit.max))
	if texte and texte ~= "" then message:SetValue(string.sub(texte, 1, cfg.char_limit.max)) end

	local compteur = vgui.Create("MRPLabel", body)
	compteur:Dock(TOP)
	compteur:DockMargin(0, S(MRP.Space.XS), 0, 0)
	compteur:SetRole("Small")
	compteur:SetColor(MRP.Color.TextMuted)
	compteur:SetText("0 / " .. cfg.char_limit.max)

	 
	local actions = vgui.Create("MRPRow", body)
	actions:Dock(BOTTOM)
	actions:SetGap(MRP.Space.SM)
	actions:SetAlign("right")

	local annuler = actions:Add("MRPButton")
	annuler:SetVariant("secondary")
	annuler:SetLabel("Annuler")
	annuler:SizeToLabel()
	annuler.DoClick = function() f:Close() end

	local go = actions:Add("MRPButton")
	go:SetVariant("primary")
	go:SetIcon("flag")
	go:SetLabel(phrase("submit"))
	go:SizeToLabel()
	actions:SetTall(go:GetTall())

	go.DoClick = function()
		local _, idx = motif:GetSelected()
		local _, ply = cible:GetSelected()
		local txt = string.Trim(message:GetValue() or "")

		local err = T.Verifier(ply or nil, idx, txt)
		if err then refus(err) return end

		envoyer(ply or nil, idx, txt)
	end

	 
	local attaquant, idx = T.DerniereAction()
	if idx then motif:ChooseByData(idx, true) end
	if attaquant then cible:ChooseByData(attaquant, true) end

	local think = f.Think
	f.Think = function(self, ...)
		if think then think(self, ...) end

		 
		if self.closing and not self.mrpConfirme then confirmer(self) end
		if self.mrpFermeA and SysTime() >= self.mrpFermeA then self.mrpFermeA = nil self:Close() return end

		if IsValid(message) and IsValid(compteur) then
			local n = #(message:GetValue() or "")
			if n ~= self.mrpLongueur then
				self.mrpLongueur = n
				compteur:SetText(n .. " / " .. cfg.char_limit.max)
				compteur:SetColor(n > cfg.char_limit.max and MRP.Color.Danger or MRP.Color.TextMuted)
			end
		end
	end

	f:Open()

	return f
end

 
 
 

function T.OuvrirNotation(id)
	if IsValid(T.Notation) then T.Notation:Remove() end

	local f = vgui.Create("MRPFrame")
	f:SetTitle(phrase("rate_report_title"))
	f:SetSubtitle(phrase("how_was_report_handeled"))
	f:SetResponsiveSize(0.24, 0.3, 420, 260, 520, 300)
	f:SetSound(false)    

	T.Notation = f

	local texte = vgui.Create("MRPLabel", f.Body)
	texte:Dock(TOP)
	texte:SetRole("Body")
	texte:SetColor(MRP.Color.TextSoft)
	texte:SetText("Votre avis compte dans le suivi du staff.")

	local actions = vgui.Create("MRPRow", f.Body)
	actions:Dock(BOTTOM)
	actions:SetGap(MRP.Space.SM)
	actions:SetAlign("right")

	local mal = actions:Add("MRPButton")
	mal:SetVariant("secondary")
	mal:SetIcon("close")
	mal:SetLabel("Pas satisfait")
	mal:SizeToLabel()
	mal.DoClick = function() noter(id, false) f:Close() end

	local bien = actions:Add("MRPButton")
	bien:SetVariant("success")
	bien:SetIcon("like")
	bien:SetLabel("Satisfait")
	bien:SizeToLabel()
	bien.DoClick = function() noter(id, true) f:Close() end

	actions:SetTall(bien:GetTall())

	f:Open()

	return f
end

 
 
 

function T.PoserSignalement()
	sReport.openReportMenu = T.OuvrirSignalement
	sReport.RequestRating = T.OuvrirNotation
end

 
 
 
 
 
 
 
 

local function fournirContact()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_sreport.contact", {
		label = "Contacter un admin", icon = "message", order = 85,
		canSee = function(ply)
			return sReport ~= nil and sReport.HasPermission ~= nil
				and sReport.HasPermission(ply, "sReport_CreateReport") == true
		end,
		run = function() RunConsoleCommand("sreport_menu") end,
	})
end

 
hook.Add("Initialize", "MRP_SReport.Contact", function() timer.Simple(0, fournirContact) end)
fournirContact()

