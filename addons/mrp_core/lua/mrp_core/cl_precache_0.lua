-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_precache.lua






local PC = MRP.Precache

local function mo(bytes)
	return string.format("%s Mo", MRP.Number(math.Round((bytes or 0) / 1048576)))
end

local STATES = {
	attente = "En attente des catalogues",
	collecte = "Lecture des catalogues",
	chargement = "Préchargement en cours",
	fait = "Préchargé",
	coupe = "Coupé dans les réglages",
}

local function label(parent, text, role, soft)
	local l = parent:Add("MRPLabel")
	l:SetRole(role or "Body")
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)

	if soft then l:SetColor(MRP.Color.TextSoft) end

	return l
end

local function title(parent, text)
	local l = label(parent, text, "H3")
	l:DockMargin(0, MRP.S(MRP.Space.MD), 0, MRP.S(MRP.Space.XS))

	return l
end

function PC.OpenBilan(b)
	if IsValid(PC.Frame) then PC.Frame:Close() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Préchargement des modèles")
	frame:SetSubtitle(STATES[b.state] or b.state)
	frame:SetBodyPadding(MRP.Space.LG)
	frame:SetResponsiveSize(0.42, 0.78, 560, 480, 820, 980)
	PC.Frame = frame

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	 
	local total = b.total or { n = 0, bytes = 0 }
	local margin = (b.limit or PC.Limit) - total.n

	label(list, ("%s modèles préchargés, %s (hors textures)"):format(MRP.Number(total.n), mo(total.bytes)), "H2")

	local bar = list:Add("MRPProgress")
	bar:SetProgress(total.n, b.limit or PC.Limit)

	label(list, ("Limite du moteur : %s modèles. Le préchargement en prend %s %%, il reste %s places pour les cartes, props et le reste du jeu.")
		:format(MRP.Number(b.limit or PC.Limit), math.Round(total.n / (b.limit or PC.Limit) * 100, 1), MRP.Number(margin)), "Small", true)

	if b.duration then
		label(list, ("Durée au démarrage : %s s."):format(math.Round(b.duration, 1)), "Small", true)
	elseif b.state == "chargement" then
		label(list, ("%s / %s modèles chargés."):format(MRP.Number(b.done or 0), MRP.Number(b.queued or 0)), "Small", true)
	end

	if not b.on then
		label(list, "Le préchargement est coupé : il reprendra au prochain redémarrage si vous le rallumez.", "Small", true)
	end

	for _, late in ipairs(b.late or {}) do
		label(list, ("Catalogue pas prêt à temps : %s. Ses modèles manquent jusqu'au prochain redémarrage."):format(late), "Small", true)
	end

	 
	title(list, "Par catégorie")

	for _, c in ipairs(b.cats or {}) do
		label(list, ("%s : %s modèles, %s%s"):format(c.label, MRP.Number(c.n), mo(c.bytes), c.on and "" or " - coupé"), "SmallStrong")

		for _, t in ipairs(c.top or {}) do
			label(list, ("    %s  %s  (%s)"):format(mo(t.bytes), t.model, t.source), "Caption", true)
		end
	end

	 
	title(list, ("Introuvables (%d)"):format(#(b.missing or {})))

	if #(b.missing or {}) == 0 then
		label(list, "Tous les modèles des catalogues sont présents sur le serveur.", "Small", true)
	end

	for _, m in ipairs(b.missing or {}) do
		label(list, ("%s  (%s)"):format(m.model, m.source), "Caption", true)
	end

	 
	title(list, ("Chargés en jeu hors catalogue (%d)"):format(#(b.forgot or {})))

	if #(b.forgot or {}) == 0 then
		label(list, "Aucun modèle n'est apparu en jeu en dehors de la liste depuis le démarrage.", "Small", true)
	end

	for _, f in ipairs(b.forgot or {}) do
		label(list, ("%s  %s  (%s)"):format(os.date("%H:%M", f.t or 0), f.model, f.class), "Caption", true)
	end

	frame:Open()
end

net.Receive(PC.Net, function()
	local b = MRP.Net.ReadTable(256 * 1024)

	if istable(b) then PC.OpenBilan(b) end
end)

