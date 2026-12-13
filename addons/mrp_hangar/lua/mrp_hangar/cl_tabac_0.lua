-- oink.industries
-- lua source: addons/mrp_hangar/lua/mrp_hangar/cl_tabac.lua








local H = MRP_Hangar
local T = H.Tabac

local PLACES = {
	{ id = "culture", label = "Les pots de culture (la rangée part devant vous)", icon = "pin" },
	{ id = "sechoir", label = "L'étendoir", icon = "pin" },
	{ id = "machine", label = "La machine à cigarettes (elle s'étend sur votre gauche)", icon = "pin" },
	{ id = "pupitre", label = "Le pupitre du tabac", icon = "pin" },
	{ id = "repos", label = "Le coin repos des ouvriers (les canapés regardent comme vous)", icon = "pin" },
	{ id = "trophees", label = "Le mur des trophées (centré sur vous, face à votre regard)", icon = "star" },
}

local function send(action, kind)
	net.Start("mrp_hangar.TabacStaff")
		net.WriteString(action)
		net.WriteString(kind or "")
	net.SendToServer()
end

function T.StaffAction(act)
	if act == "place" then
		local choices = {}
		for _, p in ipairs(PLACES) do choices[#choices + 1] = { label = p.label, icon = p.icon, data = p.id } end
		MRP.Choose("Placer ici…", choices, function(_, _, id) send("place", id) end,
			{ subtitle = "Depuis l'intérieur d'un hangar : vaut pour tous les hangars." })
	elseif act == "place_reset" then
		MRP.Confirm("Emplacements d'origine", "Remettre les pots, l'étendoir, la machine, le pupitre et le mur des trophées à leur place " ..
			"d'origine, dans tous les hangars ?", function() send("place_reset") end)
	elseif act == "coup_undo" and H.StaffAction then
		H.StaffAction("coup_undo")
	end
end

 
function T.Duree(secs)
	secs = math.max(0, math.ceil(secs))
	if secs < 60 then return ("%d s"):format(secs) end
	local m = math.ceil(secs / 60)
	if m < 60 then return ("%d min"):format(m) end
	return ("%d h %02d"):format(math.floor(m / 60), m % 60)
end

 







local frame, pupitre

local MACHINE_NAMES = { "Rouleuse d'atelier", "Machine semi-automatique", "Ligne automatique" }
local ETENDOIR_NAMES = { "Petit étendoir", "Étendoir moyen", "Grand étendoir" }
local STATE_TEXT = {
	[0] = "attend des feuilles sèches",
	[1] = "tourne",
	[2] = "en pause",
	[3] = "à l'arrêt : la culture est fermée",
}

local function pupitreSend(action, args)
	if not IsValid(pupitre) then return end
	net.Start("mrp_hangar.Tabac")
		net.WriteEntity(pupitre)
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
	label(p, title, "H3")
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
	return p
end

local function askAmount(nx)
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

 
local function gain(line, n, cfg)
	if line == "pots" then return ("Une rangée de trois pots au hangar : %d en tout."):format(n) end
	if line == "etendoir" then
		return ("%s : %d feuilles sèchent en même temps."):format(ETENDOIR_NAMES[n] or "Étendoir", cfg.etendoir[n] or 0)
	end
	local s = ("%s : un paquet toutes les %d s."):format(MACHINE_NAMES[n] or "Machine", cfg.cadence[n] or 0)
	if n >= 2 then
		s = s .. (" Les cartons de %d paquets vont sur une palette de %d, expédiée pleine : %s au coffre de " ..
			"l'organisation, sans passer par le receleur."):format(cfg.carton, cfg.palette,
			H.FormatMoney(cfg.carton * cfg.palette * cfg.expedition))
	end
	return s
end

local function current(line, lv, cfg)
	if line == "pots" then return ("%d pots sur 12"):format(lv) end
	if line == "etendoir" then return ("%s, %d feuilles"):format(ETENDOIR_NAMES[lv] or "", cfg.etendoir[lv] or 0) end
	return ("%s, un paquet toutes les %d s"):format(MACHINE_NAMES[lv] or "", cfg.cadence[lv] or 0)
end

local function buildPupitre(data)
	if IsValid(frame) then frame:Remove() end
	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Pupitre du tabac")
	frame:SetSubtitle(data.gang and data.gang.name or "")
	frame:SetResponsiveSize(0.34, 0.7, 460, 460, 640, 800)
	frame:SetVeil(false)
	frame:Open()
	local body = vgui.Create("MRPScrollPanel", frame.Body)
	body:Dock(FILL)

	local cfg, pr = data.cfg or {}, data.prod or {}
	local mlv = 1
	for _, l in ipairs(data.lines or {}) do if l.id == "machine" then mlv = l.level end end
	local c = card(body, "La production", (MACHINE_NAMES[mlv] or "La machine") .. " " .. (STATE_TEXT[pr.state] or ""))
	label(c, ("Graines au hangar : %d · étendoir : %d / %d feuilles · trémie : %d feuille(s) sèche(s)")
		:format(pr.seeds or 0, pr.fresh or 0, pr.cap or 0, pr.hopper or 0), "Small", MRP.Color.TextSoft)
	if mlv >= 2 then
		label(c, ("Carton : %d / %d paquets · palette : %d / %d cartons. Pleine, elle part en expédition : %s au coffre.")
			:format(pr.packs or 0, pr.carton or 0, pr.pallet or 0, cfg.palette or 0,
			H.FormatMoney((cfg.carton or 0) * (cfg.palette or 0) * (cfg.expedition or 0))), "Small", MRP.Color.TextSoft)
		if pr.full then label(c, "Le coffre de l'organisation est plein : la palette attend.", "Small", MRP.Color.Warning) end
	else
		label(c, ("Carton : %d / %d paquets. Prenez-le à la machine et revendez les paquets au receleur : %s le paquet.")
			:format(pr.packs or 0, pr.carton or 0, H.FormatMoney(cfg.prix or 0)), "Small", MRP.Color.TextSoft)
	end

	local gc = card(body, "Graines", ("%d graine(s) au hangar : une par pot planté."):format(pr.seeds or 0))
	button(gc, ("Commander un sachet (%d graines, %s)"):format(cfg.sachet or 0, H.FormatMoney(cfg.prixSachet or 0)), "box",
		(pr.seeds or 0) <= 0 and "primary" or "secondary", function(b)
		b:SetEnabled(false)
		pupitreSend("seeds")
	end)

	local primaryUsed = (pr.seeds or 0) <= 0
	for _, l in ipairs(data.lines or {}) do
		local nx = l.next
		local cc = card(body, l.name, "Aujourd'hui : " .. current(l.id, l.level, cfg))
		if not nx then
			label(cc, "Au maximum.", "SmallStrong", MRP.Color.Success)
		else
			label(cc, ("Ensuite : %s"):format(gain(l.id, nx.n, cfg)), "Small", MRP.Color.TextSoft)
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
				button(cc, "Verser une part…", "users", "secondary", function() askAmount(nx) end)
				primaryUsed = true
			end
		end
	end
	label(body, "Une seule cagnotte à la fois pour tout le hangar. Ces améliorations sont aussi en vente dans la " ..
		"boutique (rayon Hangar d'organisation).", "Small", MRP.Color.TextMuted)
end

net.Receive("mrp_hangar.Tabac", function()
	local ent = net.ReadEntity()
	local data = MRP.Net.ReadTable(64000)
	if not istable(data) then return end
	pupitre = ent
	buildPupitre(data)
end)

