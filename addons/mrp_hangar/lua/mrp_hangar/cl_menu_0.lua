-- oink.industries
-- lua source: addons/mrp_hangar/lua/mrp_hangar/cl_menu.lua










local H = MRP_Hangar
local frame

local inside = false  

local function send(action, args)
	net.Start(inside and "mrp_hangar.Cmd" or "mrp_hangar.Act")
		net.WriteString(action)
		MRP.Net.WriteTable(args or {})
	net.SendToServer()
end

local function label(parent, text, role, color)
	local l = vgui.Create("MRPLabel", parent)
	l:Dock(TOP)
	l:SetRole(role or "Body")
	l:SetWrap(true)
	l:SetAutoHeight(true)
	if color then l:SetColor(color) end
	l:SetText(text)
	l:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
	return l
end

local function button(parent, text, icon, variant, onClick)
	local b = vgui.Create("MRPButton", parent)
	b:Dock(TOP)
	b:SetLabel(text)
	b:SetIcon(icon)
	b:SetVariant(variant or "secondary")
	b:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	b.DoClick = onClick
	return b
end

local function card(parent, title, subtitle)
	local p = vgui.Create("MRPPanel", parent)
	p:Dock(TOP)
	p:SetVariant("surface")
	p:DockPadding(MRP.S(MRP.Space.MD), MRP.S(MRP.Space.SM), MRP.S(MRP.Space.MD), MRP.S(MRP.Space.MD))
	p:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	local t = label(p, title, "H3")
	if subtitle then label(p, subtitle, "Small", MRP.Color.TextMuted) end
	 
	function p:PerformLayout()
		local h = 0
		for _, c in ipairs(self:GetChildren()) do
			local _, top, _, bottom = c:GetDockMargin()
			h = h + c:GetTall() + top + bottom
		end
		local _, pt, _, pb = self:GetDockPadding()
		self:SetTall(h + pt + pb)
	end
	return p, t
end

local STATE_TEXT = {
	[0] = "pas encore d'imprimante",
	[1] = "l'imprimante tourne",
	[2] = "l'imprimante attend un membre actif en ligne",
	[3] = "l'imprimante est à l'arrêt : un membre doit la relancer à son écran",
	[4] = "l'imprimante a fini sa journée",
	[5] = "les hangars sont fermés",
	[6] = "le coffre de l'organisation est plein",
}

local function askAmount(nx)
	MRP.Prompt("Verser pour : " .. nx.name, ("Il manque %s. Combien versez-vous ?"):format(H.FormatGold(nx.remaining)),
		function(value)
			local ug = MRP_Gold and MRP_Gold.Parse and MRP_Gold.Parse(value)
			if not ug then return MRP.Notify("Montant invalide.", "warning") end
			ug = math.min(ug, nx.remaining)
			MRP.Confirm("Confirmer le versement", ("Verser %s de votre Gold pour « %s » ? Ce Gold reste à vous " ..
				"tant que vous êtes dans l'organisation, et vous est rendu si vous la quittez avant l'achat.")
				:format(H.FormatGold(ug), nx.name), function()
				send("contribute", { item = nx.id, ug = ug })
			end, { confirmLabel = "Verser" })
		end, { placeholder = "Montant en Gold, par exemple 1,5", confirmLabel = "Continuer" })
end

local function build(data)
	if IsValid(frame) then frame:Remove() end
	inside = data.inside == true
	frame = vgui.Create("MRPFrame")
	frame:SetTitle(inside and "Améliorations" or "Hangar")
	frame:SetSubtitle(data.gang and data.gang.name or "Digicode")
	frame:SetResponsiveSize(0.34, 0.66, 460, 440, 640, 760)
	frame:SetVeil(false)
	frame:Open()

	local body = vgui.Create("MRPScrollPanel", frame.Body)
	body:Dock(FILL)

	if not data.open then
		label(body, "Les hangars sont fermés pour le moment.", "Body", MRP.Color.TextMuted)
		return
	end

	if data.asleep then
		label(body, "En uniforme, votre appartenance à l'organisation est en sommeil : le hangar vous attend.",
			"Body", MRP.Color.TextMuted)
	end

	local g = data.gang
	if g then
		local h = data.hangar
		local ownNote = false
		local primaryUsed = false

		local pr = data.printer
		if inside and pr and pr.tier > 0 then
			local c = card(body, ("Imprimante, palier %d"):format(pr.tier), STATE_TEXT[pr.state] or "")
			label(c, ("Rendement : %s par heure · %d membre(s) actif(s) en ligne"):format(H.FormatMoney(pr.rate), pr.active),
				"Small", MRP.Color.TextSoft)
			label(c, ("Versé au coffre en 24 h : %s · encore %d h %02d de production aujourd'hui")
				:format(H.FormatMoney(pr.day), math.floor(pr.capLeft / 3600), math.floor(pr.capLeft % 3600 / 60)),
				"Small", MRP.Color.TextSoft)
			if pr.state == 3 and data.member then
				button(c, "Relancer l'imprimante", "refresh", "primary", function() send("restart") end)
				primaryUsed = true
			end
		end

		if h and not inside then
			local c = card(body, "Le hangar de l'organisation",
				(h.inside > 0 and ("%d personne(s) à l'intérieur · "):format(h.inside) or "Personne à l'intérieur · ")
				.. (STATE_TEXT[h.state] or ""))
			if h.tier > 0 then
				label(c, ("Imprimante, palier %d : %s par heure au coffre avec un membre actif en ligne.")
					:format(h.tier, H.FormatMoney(h.rate)), "Small", MRP.Color.TextSoft)
			end
			button(c, "Entrer", "home", "primary", function(b)
				b:SetEnabled(false)  
				send("enter")
				frame:Close()
			end)
			primaryUsed = true
		end

		for _, nx in ipairs((not inside or data.member) and data.offers or {}) do
			local sub
			if nx.line == "pots" then
				sub = ("Culture de tabac : une rangée de trois pots (%d en tout), trois plantes de plus à chaque récolte."):format(nx.n or 0)
			elseif nx.line == "etendoir" then
				sub = "Culture de tabac : un étendoir plus grand, plus de feuilles sèchent en même temps."
			elseif nx.line == "machine" then
				sub = "Culture de tabac : une machine à cigarettes plus rapide ; les cartons partent sur une palette, " ..
					"expédiée pleine au coffre de l'organisation."
			elseif nx.id == "tabac" then
				sub = "Trois pots, un étendoir et une rouleuse au hangar : les paquets se revendent au " ..
					"receleur, et la culture s'agrandit ensuite."
			elseif nx.tier > 0 then
				sub = ("%s par heure au coffre avec un membre actif en ligne, davantage à plusieurs.")
					:format(H.FormatMoney(nx.rate))
			else
				sub = "Un grand hangar fermé pour tous les membres, et la place pour ses améliorations."
			end
			local c = card(body, nx.name, sub)
			if not nx.price then
				label(c, "Pas en vente pour le moment.", "Small", MRP.Color.TextMuted)
			elseif nx.busy then
				label(c, ("%s · cagnotte en cours pour : %s. Elle passe d'abord."):format(H.FormatGold(nx.price), nx.busy),
					"Small", MRP.Color.TextMuted)
			else
				local bar = vgui.Create("MRPProgress", c)
				bar:Dock(TOP)
				bar:SetTall(MRP.S(10))
				bar:DockMargin(0, MRP.S(MRP.Space.XS), 0, MRP.S(MRP.Space.XS))
				bar:SetFraction(nx.price > 0 and nx.sum / nx.price or 1)
				label(c, ("%s réunis sur %s"):format(H.FormatGold(nx.sum), H.FormatGold(nx.price)), "SmallStrong")
				for _, r in ipairs(nx.rows) do
					label(c, ("%s · %s"):format(r.nick, H.FormatGold(r.ug)), "Small", MRP.Color.TextSoft)
				end
				button(c, ("Payer le reste (%s)"):format(H.FormatGold(nx.remaining)), "gold",
					primaryUsed and "secondary" or "primary", function()
					MRP.Confirm("Payer le reste", ("Payer %s de votre Gold pour « %s » ?")
						:format(H.FormatGold(nx.remaining), nx.name), function()
						send("contribute", { item = nx.id, ug = nx.remaining })
					end, { confirmLabel = "Payer" })
				end)
				button(c, "Verser une part…", "users", "secondary", function() askAmount(nx) end)
				primaryUsed = true
				if not ownNote then ownNote = true label(c, "Le hangar appartient à ceux qui l'ont payé : il reste à l'organisation tant que l'un " ..
					"d'eux en fait partie, puis suit le plus gros contributeur. Aussi en vente dans la boutique " ..
					"(rayon Organisation).", "Small", MRP.Color.TextMuted) end
			end
		end

		if h and #h.contributors > 0 then
			local c = card(body, "Ceux qui l'ont payé")
			for _, r in ipairs(h.contributors) do
				label(c, ("%s · %s"):format(r.nick, H.FormatGold(r.ug)), "Small", MRP.Color.TextSoft)
			end
		end
	elseif not data.asleep then
		label(body, "Ce digicode ouvre les hangars des organisations. Sans organisation, vous pouvez sonner chez " ..
			"l'une d'elles si quelqu'un y est.", "Body", MRP.Color.TextSoft)
	end

	if inside then
		if not data.member then
			label(body, "Vous êtes ici en invité : seuls les membres de l'organisation financent ses améliorations.",
				"Small", MRP.Color.TextMuted)
		end
		return
	end

	if data.kept then
		label(body, "Vous gardez un hangar mis de côté : il rejoindra la prochaine organisation que vous fonderez " ..
			"ou rejoindrez, si elle n'en a pas.", "Small", MRP.Color.TextMuted)
	end

	 
	local c = card(body, "Sonner", "Un membre présent au hangar vous ouvrira peut-être.")
	for _, r in ipairs(data.rings or {}) do
		button(c, ("%s [%s]"):format(r.name, r.tag), "bell", "secondary", function() send("ring", { id = r.id }) end)
	end
	button(c, "Composer un code…", "key", "secondary", function()
		MRP.Prompt("Composer un code", "Le nom ou le tag de l'organisation.", function(value)
			send("ring", { code = tostring(value or "") })
		end, { placeholder = "Nom ou tag", confirmLabel = "Sonner" })
	end)
end

net.Receive("mrp_hangar.Menu", function()
	local data = MRP.Net.ReadTable(32000)
	if istable(data) then build(data) end
end)

 







local pframe, pupitre

local function pupitreSend(action, args)
	if not IsValid(pupitre) then return end
	net.Start("mrp_hangar.Ecran")
		net.WriteEntity(pupitre)
		net.WriteString(action)
		MRP.Net.WriteTable(args or {})
	net.SendToServer()
end

local function pupitreAsk(nx)
	MRP.Prompt("Verser pour : " .. nx.name, ("Il manque %s. Combien versez-vous ?"):format(H.FormatGold(nx.remaining)),
		function(value)
			local ug = MRP_Gold and MRP_Gold.Parse and MRP_Gold.Parse(value)
			if not ug then return MRP.Notify("Montant invalide.", "warning") end
			ug = math.min(ug, nx.remaining)
			MRP.Confirm("Confirmer le versement", ("Verser %s de votre Gold pour « %s » ? Ce Gold reste à vous " ..
				"tant que vous êtes dans l'organisation, et vous est rendu si vous la quittez avant l'achat.")
				:format(H.FormatGold(ug), nx.name), function()
				pupitreSend("contribute", { item = nx.id, ug = ug })
			end, { confirmLabel = "Verser" })
		end, { placeholder = "Montant en Gold, par exemple 0,5", confirmLabel = "Continuer" })
end

local function buildPrinter(data)
	if IsValid(pframe) then pframe:Remove() end
	pframe = vgui.Create("MRPFrame")
	pframe:SetTitle("Pupitre de l'imprimante")
	pframe:SetSubtitle(data.gang and data.gang.name or "")
	pframe:SetResponsiveSize(0.34, 0.6, 460, 420, 640, 720)
	pframe:SetVeil(false)
	pframe:Open()
	local body = vgui.Create("MRPScrollPanel", pframe.Body)
	body:Dock(FILL)

	local rates, tier = data.rates or {}, data.tier or 0
	local primaryUsed = false
	local c = card(body, tier > 0 and ("Imprimante, palier %d sur %d"):format(tier, data.max or 3) or "L'imprimante",
		STATE_TEXT[data.state] or "")
	if tier > 0 then
		label(c, ("Au coffre : %s par heure avec un membre actif en ligne, davantage à plusieurs. Au plus %d h par jour.")
			:format(H.FormatMoney(rates[tier] or 0), data.capHours or 8), "Small", MRP.Color.TextSoft)
		label(c, ("Versé au coffre en 24 h : %s"):format(H.FormatMoney(data.day or 0)), "Small", MRP.Color.TextSoft)
		if data.state == 3 then
			button(c, "Relancer l'imprimante", "refresh", "primary", function() pupitreSend("restart") end)
			primaryUsed = true
		end
	end

	local nx = data.next
	local cc = card(body, "Paliers", tier > 0 and ("Aujourd'hui : palier %d, %s par heure"):format(tier, H.FormatMoney(rates[tier] or 0))
		or "Pas encore de presse au hangar.")
	if not nx then
		label(cc, "Au maximum.", "SmallStrong", MRP.Color.Success)
	else
		label(cc, ("Ensuite : palier %d, une presse de plus. %s par heure au coffre."):format(nx.n, H.FormatMoney(rates[nx.n] or 0)),
			"Small", MRP.Color.TextSoft)
		if not nx.price then
			label(cc, "Pas en vente pour le moment.", "Small", MRP.Color.TextMuted)
		elseif nx.busy then
			label(cc, ("%s · une cagnotte est en cours pour : %s. Elle passe d'abord."):format(H.FormatGold(nx.price), nx.busy),
				"Small", MRP.Color.TextMuted)
		else
			local bar = vgui.Create("MRPProgress", cc)
			bar:Dock(TOP)
			bar:SetTall(MRP.S(10))
			bar:DockMargin(0, MRP.S(MRP.Space.XS), 0, MRP.S(MRP.Space.XS))
			bar:SetFraction(nx.price > 0 and nx.sum / nx.price or 1)
			label(cc, ("%s réunis sur %s"):format(H.FormatGold(nx.sum), H.FormatGold(nx.price)), "SmallStrong")
			for _, r in ipairs(nx.rows or {}) do
				label(cc, ("%s · %s"):format(r.nick, H.FormatGold(r.ug)), "Small", MRP.Color.TextSoft)
			end
			button(cc, ("Payer le reste (%s)"):format(H.FormatGold(nx.remaining)), "gold",
				primaryUsed and "secondary" or "primary", function()
				MRP.Confirm("Payer le reste", ("Payer %s de votre Gold pour « %s » ?")
					:format(H.FormatGold(nx.remaining), nx.name), function()
					pupitreSend("contribute", { item = nx.id, ug = nx.remaining })
				end, { confirmLabel = "Payer" })
			end)
			button(cc, "Verser une part…", "users", "secondary", function() pupitreAsk(nx) end)
		end
	end
	label(body, "Une seule cagnotte à la fois pour tout le hangar. Ces paliers sont aussi en vente dans la " ..
		"boutique (rayon Organisation).", "Small", MRP.Color.TextMuted)
end

net.Receive("mrp_hangar.Ecran", function()
	local ent = net.ReadEntity()
	local data = MRP.Net.ReadTable(32000)
	if not istable(data) then return end
	pupitre = ent
	buildPrinter(data)
end)

 
local pending

local function staffSend(action, gid, value)
	net.Start("mrp_hangar.Staff")
		net.WriteString(action)
		net.WriteUInt(gid or 0, 32)
		net.WriteInt(value or 0, 8)
	net.SendToServer()
end

local function pickGang(list, title, filter, cb)
	local choices = {}
	for _, g in ipairs(list.gangs) do
		if filter(g) then
			choices[#choices + 1] = { label = ("%s [%s]%s"):format(g.name, g.tag, g.hangar and (" · palier " .. g.tier) or ""), data = g }
		end
	end
	if #choices == 0 then return MRP.Notify("Aucune organisation concernée.", "info") end
	MRP.Choose(title, choices, function(_, _, g) cb(g) end)
end

local function showList(list)
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Les hangars")
	f:SetSubtitle("Organisations, paliers, imprimantes")
	f:SetResponsiveSize(0.36, 0.6, 480, 420, 680, 760)
	f:Open()
	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)
	local n = 0
	for _, g in ipairs(list.gangs) do
		if g.hangar then
			n = n + 1
			label(body, ("%s [%s] · palier %d%s · %s"):format(g.name, g.tag, g.tier, g.tabac and " · tabac" or "",
				STATE_TEXT[g.state or 0] or ""), "Body")
		end
	end
	if n == 0 then
		local slot = body:Add("MRPPlaceholder")
		slot:SetIcon("home")
		slot:SetTitle("Aucun hangar")
		slot:SetText("Un hangar acheté ou offert apparaîtra ici")
	end
	for _, k in ipairs(list.kept) do
		label(body, ("Mis de côté pour %s · palier %d"):format(k.keeper, k.tier), "Small", MRP.Color.TextSoft)
	end
end

net.Receive("mrp_hangar.StaffList", function()
	local list = MRP.Net.ReadTable(64000)
	local act = pending
	pending = nil
	if not istable(list) or not act then return end
	if act == "list" then return showList(list) end
	if act == "grant" then
		pickGang(list, "Offrir un hangar à…", function(g) return not g.hangar end, function(g)
			MRP.Confirm("Offrir un hangar", ("Offrir un hangar à %s ?"):format(g.name), function() staffSend("grant", g.id) end)
		end)
	elseif act == "revoke" then
		pickGang(list, "Retirer le hangar de…", function(g) return g.hangar end, function(g)
			MRP.Confirm("Retirer le hangar", ("Retirer le hangar de %s et ses améliorations ? Rien n'est remboursé.")
				:format(g.name), function() staffSend("revoke", g.id) end, { variant = "danger", confirmLabel = "Retirer" })
		end)
	elseif act == "restart" then
		pickGang(list, "Relancer l'imprimante de…", function(g) return g.hangar and g.tier > 0 end, function(g)
			staffSend("restart", g.id)
		end)
	elseif act == "coup_undo" then
		pickGang(list, "Effacer le dernier coup de…", function(g) return (g.coups or 0) > 0 end, function(g)
			MRP.Confirm("Effacer un coup", ("Retirer du palmarès le dernier braquage réussi de %s ?"):format(g.name),
				function() staffSend("coup_undo", g.id) end, { variant = "danger", confirmLabel = "Effacer" })
		end)
	elseif act == "tabac" then
		pickGang(list, "Culture de tabac de…", function(g) return g.hangar end, function(g)
			MRP.Choose(("Culture de tabac : %s"):format(g.name), {
				{ label = "Installer la culture", icon = "check", data = 1 },
				{ label = "Retirer la culture", icon = "trash", data = 0 },
			}, function(_, _, v) staffSend("tabac", g.id, v) end,
			{ subtitle = g.tabac and "Installée aujourd'hui" or "Pas installée aujourd'hui" })
		end)
	elseif act == "tabac_lv" then
		pickGang(list, "Agrandir la culture de…", function(g) return g.hangar and g.tabac end, function(g)
			MRP.Choose(("Culture de tabac : %s"):format(g.name), {
				{ label = ("Pots (%d aujourd'hui)"):format(g.pots or 3), icon = "box", data = "pots" },
				{ label = ("Étendoir (niveau %d)"):format(g.etendoir or 1), icon = "layers", data = "etendoir" },
				{ label = ("Machine à cigarettes (niveau %d)"):format(g.machine or 1), icon = "settings", data = "machine" },
			}, function(_, _, line)
				local lo, hi = H.TabacStart[line], H.TabacMax[line]
				local choices = {}
				for v = lo, hi, line == "pots" and H.TabacRow or 1 do    
					choices[#choices + 1] = { label = line == "pots" and (v .. " pots") or ("Niveau " .. v), data = v }
				end
				MRP.Choose("Régler", choices, function(_, _, v) staffSend("tabac_" .. line, g.id, v) end)
			end)
		end)
	elseif act == "tier" then
		pickGang(list, "Régler l'imprimante de…", function(g) return g.hangar end, function(g)
			MRP.Choose("Palier d'imprimante", { "Aucun", "Palier 1", "Palier 2", "Palier 3" }, function(i)
				staffSend("tier", g.id, i - 1)
			end)
		end)
	end
end)

function H.StaffAction(act)
	pending = act
	staffSend("list")
end

