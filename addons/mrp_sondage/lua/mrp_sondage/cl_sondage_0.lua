-- oink.industries
-- lua source: addons/mrp_sondage/lua/mrp_sondage/cl_sondage.lua













local S = MRP_Sondage
local NET = S.NET

local R = MRP.Settings.Reader(S.ID)

 
 
 

local function envoyer(sd, etat)
	net.Start(NET.Repondre)
		net.WriteUInt(sd.id, 32)
		net.WriteUInt(sd.version or 1, 16)
		net.WriteUInt(#sd.questions, 3)

		for i = 1, #sd.questions do net.WriteUInt(etat.choix[i] or 0, 3) end

		MRP.Net.WriteString(MRP.CleanLine(etat.texte or "", S.Max.Commentaire), S.Max.Commentaire * 4)
	net.SendToServer()
end

 
local function boutons(list, w, sd, etat, i)
	local q = sd.questions[i]
	local tous = {}

	local function peindre()
		for j, b in ipairs(tous) do
			if IsValid(b) then
				local choisi = etat.choix[i] == j

				b:SetVariant(choisi and "success" or "secondary")
				b:SetIcon(choisi and "check" or nil)
				b:SetLabel(q.r[j])
			end
		end
	end

	for j, texte in ipairs(q.r) do
		local b = list:Add("MRPButton")
		b:SetLabel(texte)
		b.DoClick = function()
			etat.choix[i] = j
			peindre()

			 
			if i < #sd.questions or sd.commentaire then
				timer.Simple(0.22, function()
					if IsValid(w) and w:GetIndex() == i then w:GoNext() end
				end)
			end
		end

		tous[j] = b
	end

	peindre()
end

 
 
 
 
function S.Ouvrir(sd, apercu)
	if not istable(sd) or not istable(sd.questions) or #sd.questions == 0 then return end

	if IsValid(S.Fenetre) then S.Fenetre:Remove() end

	local etat = { choix = {}, texte = "", fini = false }

	local f = vgui.Create("MRPFrame")
	f:SetTitle(sd.titre ~= "" and sd.titre or "Sondage")
	f:SetSubtitle(apercu and "Aperçu : rien n'est envoyé" or "Votre avis compte")
	f:SetResponsiveSize(0.4, 0.66, 560, 520, 820, 820)
	f:Open()

	S.Fenetre = f

	 
	local argent = tonumber(sd.argent) or 0
	local badge = isstring(sd.badge) and sd.badge or ""

	if argent > 0 or badge ~= "" then
		local head = vgui.Create("MRPRow", f.Body)
		head:Dock(TOP)
		head:SetTall(MRP.S(30))
		head:SetGap(MRP.Space.XS)
		head:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

		local titre = head:Add("MRPLabel")
		titre:SetRole("SmallStrong")
		titre:SetColor(MRP.Color.TextMuted)
		titre:SetText("Récompense")
		titre:SizeToContentsX()
		titre:SizeToContentsY()

		if argent > 0 then
			local b = head:Add("MRPBadge")
			b:SetVariant("success")
			b:SetIcon("money")
			b:SetLabel("+" .. MRP.Money(argent))
		end

		if badge ~= "" then
			local b = head:Add("MRPBadge")
			b:SetVariant("info")
			b:SetIcon("star")
			b:SetLabel(("Badge « %s »"):format(badge))
		end
	end

	 
	local w = vgui.Create("MRPWizard", f.Body)
	w:Dock(FILL)

	local steps = {}

	for i, q in ipairs(sd.questions) do
		steps[i] = {
			caption = ("Question %d sur %d"):format(i, #sd.questions),
			title = q.q,
			question = i,
			build = function(list) boutons(list, w, sd, etat, i) end,
		}
	end

	if sd.commentaire then
		steps[#steps + 1] = {
			caption = "Pour finir",
			title = "Un mot à ajouter ?",
			text = "Facultatif : une idée, un souci, ce qui vous plaît.",
			build = function(list)
				local e = list:Add("MRPTextEntry")
				e:SetMultiline(true)
				e:SetTall(MRP.S(140))
				e:SetPlaceholder("Votre commentaire…")
				e:SetMaximumCharCount(S.Max.Commentaire)
				e:SetValue(etat.texte)
				e.OnChange = function(s) etat.texte = s:GetValue() end
			end,
		}
	end

	w:SetFinishLabel("Envoyer")
	w:SetSkipLabel("Plus tard")
	w:SetOptOutLabel("Ne plus me le proposer")
	w:SetSteps(steps)
	w:BindKeys(f)

	 
	local suivant = w.GoNext
	w.GoNext = function(self)
		local step = self:GetSteps()[self:GetIndex()]

		if step and step.question and not etat.choix[step.question] then
			return MRP.Notify("Choisissez une réponse.", "warning")
		end

		return suivant(self)
	end

	w.OnFinish = function()
		for i = 1, #sd.questions do
			if not etat.choix[i] then
				w:GoTo(i)
				return MRP.Notify("Une question attend encore sa réponse.", "warning")
			end
		end

		etat.fini = true

		if apercu then
			MRP.Notify("Aperçu : rien n'a été envoyé.", "info")
		else
			envoyer(sd, etat)
			S.Propose = nil
		end

		f:Close()
	end

	w.OnSkip = function(_, nePlus)
		etat.fini = true

		if nePlus and not apercu then
			net.Start(NET.Refuser)
				net.WriteUInt(sd.id, 32)
			net.SendToServer()

			S.Propose = nil
		end

		f:Close()
	end

	 
	local fermer = f.OnClose
	f.OnClose = function(self, ...)
		if not etat.fini and not apercu and w:GetOptOut() then
			etat.fini = true

			net.Start(NET.Refuser)
				net.WriteUInt(sd.id, 32)
			net.SendToServer()

			S.Propose = nil
		end

		if fermer then return fermer(self, ...) end
	end

	return f
end

 
 
 

local File = MRP.Arrivee

if File and File.Register then
	File.Register("sondage", {
		label = "Sondage", order = 40,
		delay = function() return R.Num("delai") end,
		wanted = function() return S.Propose ~= nil and S.Actif() end,
		open = function() return S.Ouvrir(S.Propose) end,
	})
end

net.Receive(NET.Propose, function()
	local sd = MRP.Net.ReadTable(32000)
	if not istable(sd) or not tonumber(sd.id) then return end

	S.Propose = sd

	if File and File.Request then File.Request("sondage") end
end)

 
 
 

hook.Add("MRP.PlayerTags", "MRP_Sondage.Badge", function(ply, add)
	if not R.Bool("badge", true) then return end

	local badges = MRP.Sync.Get(S.SyncBadges)
	if not istable(badges) then return end

	local label = badges[ply:SteamID64() or ""]

	if isstring(label) and label ~= "" then
		add(label, "info", R.Text("badge_icone", "clipboard"), "a répondu à un sondage du serveur")
	end
end)

