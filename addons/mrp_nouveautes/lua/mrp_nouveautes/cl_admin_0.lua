-- oink.industries
-- lua source: addons/mrp_nouveautes/lua/mrp_nouveautes/cl_admin.lua

















MRP_News = MRP_News or {}

local OP = MRP_News.Op

local function send(op, write) MRP_News.SendOp(op, write) end

local function sendId(op, id, more)
	send(op, function()
		MRP.Net.WriteString(id, 96)
		if more then more() end
	end)
end

 
 
 

function MRP_News.AskEntry(cat)
	local label = MRP_News.Category(cat).label

	MRP.Prompt("Annoncer : " .. label, "Le texte que les joueurs liront, en une phrase.", function(text)
		MRP.Prompt("Illustration", "Facultatif : l'adresse d'une image (PNG ou JPEG), ou le nom "
			.. "d'un fichier du dossier des images. Laisser vide pour l'icône.", function(img)
			send(OP.ADD, function()
				MRP.Net.WriteString(cat, 16)
				MRP.Net.WriteString(text, MRP_News.MaxText)
				MRP.Net.WriteString(string.Trim(img or ""), MRP_News.MaxURL)
			end)
		end, { allowEmpty = true, placeholder = "https://… ou capture.png", confirmLabel = "Publier" })
	end, { placeholder = "Soirée course ce samedi à 21 h, départ du port." })
end

 
 
 

function MRP_News.Approve(e)
	sendId(OP.PUBLISH, e.id)
end

function MRP_News.Reject(e)
	MRP.Confirm("Refuser la ligne", "Elle ne sera jamais montrée aux joueurs.", function()
		sendId(OP.REJECT, e.id)
	end)
end

function MRP_News.Rewrite(e)
	MRP.Prompt("Réécrire pour les joueurs", "Une phrase simple, sans code ni vocabulaire d'équipe. "
		.. "Vide : le texte d'origine revient. La ligne reste à publier.", function(text)
		sendId(OP.REWRITE, e.id, function()
			MRP.Net.WriteString(string.Trim(text or ""), MRP_News.MaxText)
		end)
	end, { allowEmpty = true, default = e.x, confirmLabel = "Réécrire" })
end

 
 
 

local SOURCE = { j = "Déploiement", p = "Relevé des prix", m = "Ajoutée en jeu" }

local STATUS = {
	attente = { "warning", "En attente" },
	refusee = { "danger",  "Refusée" },
	masquee = { "danger",  "Masquée" },
	equipe  = { "info",    "Équipe" },
}

local function iconButton(row, icon, tip, onClick, active)
	local b = row:Add("MRPIconButton")
	b:SetIcon(icon)
	b:SetTooltip(tip)
	if active then b:SetIconColor(MRP.Color.Accent) end
	b.DoClick = onClick

	return b
end

 
 
 
local function buildRow(parent, e, approval)
	local card = parent:Add("MRPPanel")
	card:SetVariant((e.st == "visible" or e.st == "attente") and "elevated" or "sunken")
	card:SetPadding(MRP.Space.MD)

	local actions = vgui.Create("MRPRow", card)
	actions:Dock(RIGHT)
	actions:SetGap(MRP.Space.XXS)

	local col = vgui.Create("MRPColumn", card)
	col:Dock(TOP)
	col:DockMargin(0, 0, MRP.S(MRP.Space.MD), 0)
	col:SetGap(MRP.Space.XXS)

	local meta = col:Add("MRPRow")
	meta:SetGap(MRP.Space.XS)

	local function badge(variant, label)
		local p = meta:Add("MRPBadge")
		p:SetVariant(variant)
		p:SetLabel(label)
	end

	local cat = MRP_News.Category(e.c)
	badge(cat.badge, cat.label)

	local st = STATUS[e.st]
	if st and not approval then badge(st[1], st[2]) end
	if e.u then badge("brand", "À la une") end
	if e.i then badge("neutral", "Image") end
	if e.orig then badge("neutral", "Réécrite") end

	local src = meta:Add("MRPLabel")
	src:SetRole("Caption")
	src:SetColor(MRP.Color.TextMuted)
	src:SetText(MRP_News.ShortDate(e.t) .. " - " .. (SOURCE[e.src] or ""))
	src:SizeToContentsX()

	local text = col:Add("MRPLabel")
	text:SetRole("Body")
	text:SetWrap(true)
	text:SetAutoHeight(true)
	text:SetColor(e.st == "visible" and MRP.Color.Text or MRP.Color.TextSoft)
	text:SetText(e.x)

	 
	if e.why and (e.st == "attente" or approval) then
		local why = col:Add("MRPLabel")
		why:SetRole("Small")
		why:SetColor(MRP.Color.Warning)
		why:SetWrap(true)
		why:SetAutoHeight(true)
		why:SetText("Retenue : " .. e.why)
	end

	if e.orig then
		local orig = col:Add("MRPLabel")
		orig:SetRole("Small")
		orig:SetColor(MRP.Color.TextMuted)
		orig:SetWrap(true)
		orig:SetAutoHeight(true)
		orig:SetText("Texte d'origine : " .. e.orig)
	end

	if e.st == "attente" then
		iconButton(actions, "check", "Publier pour les joueurs", function() MRP_News.Approve(e) end, true)
		iconButton(actions, "edit", "Réécrire", function() MRP_News.Rewrite(e) end)
		iconButton(actions, "close", "Refuser", function() MRP_News.Reject(e) end)
	end

	if not approval then
		if e.st == "visible" or e.st == "masquee" then
			iconButton(actions, "star", e.u and "Retirer de la une" or "Mettre à la une", function()
				sendId(OP.UNE, e.id, function() net.WriteBool(not e.u) end)
			end, e.u)

			iconButton(actions, "eye", e.st == "masquee" and "Afficher aux joueurs" or "Masquer aux joueurs", function()
				sendId(OP.HIDE, e.id, function() net.WriteBool(e.st ~= "masquee") end)
			end, e.st == "masquee")
		end

		if e.st ~= "equipe" and e.st ~= "refusee" then
			iconButton(actions, "image", "Poser une image", function()
				MRP.Prompt("Image de la ligne", "Adresse PNG ou JPEG, ou nom d'un fichier du dossier des "
					.. "images. Vide : l'image d'origine revient.", function(url)
					sendId(OP.IMAGE, e.id, function()
						MRP.Net.WriteString(string.Trim(url or ""), MRP_News.MaxURL)
					end)
				end, { allowEmpty = true, default = e.i or "", placeholder = "https://…" })
			end)
		end

		if e.src == "m" then
			iconButton(actions, "trash", "Retirer la ligne", function()
				MRP.Confirm("Retirer la ligne", "Elle disparaît du journal de tous les joueurs.", function()
					sendId(OP.DELETE, e.id)
				end)
			end)
		end
	end

	 
	local wide, gap = 0, MRP.S(MRP.Space.XXS)
	for i, c in ipairs(actions:GetChildren()) do wide = wide + c:GetWide() + (i > 1 and gap or 0) end
	actions:SetWide(wide)

	card.PerformLayout = function(self)
		local _, t, _, bt = self:GetDockPadding()
		local wanted = math.max(col:GetTall(), actions:GetTall()) + t + bt
		if math.abs(wanted - self:GetTall()) > 0.5 then self:SetTall(wanted) end
	end
end

 
 
 

local function fill(frame)
	local scroll = frame.m_scroll
	if not IsValid(scroll) then return end

	scroll:GetCanvas():Clear()

	local entries = MRP_News.Entries(true)

	if #entries == 0 then
		local empty = scroll:Add("MRPEmptyState")
		empty:SetIcon("bell")
		empty:SetTitle("Le journal est vide")
		empty:SetDescription("Il se remplit à chaque déploiement qui porte une ligne pour les joueurs, "
			.. "et à chaque changement de prix de la boutique.")
		empty:SetTall(MRP.S(300))
		return
	end

	 
	local pending = MRP_News.PendingEntries()

	if #pending > 0 then
		local title = scroll:Add("MRPSectionTitle")
		title:SetText(("En attente d'un superadmin (%d)"):format(#pending))

		for _, e in ipairs(pending) do buildRow(scroll, e) end
	end

	local day

	for _, e in ipairs(entries) do
		if e.st ~= "attente" then
			local d = MRP_News.Day(e.t)

			if d ~= day then
				day = d

				local title = scroll:Add("MRPSectionTitle")
				title:SetText(MRP_News.DayLabel(e.t))
			end

			buildRow(scroll, e)
		end
	end
end

function MRP_News.OpenAdmin()
	if IsValid(MRP_News.AdminFrame) then MRP_News.AdminFrame:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Journal des nouveautés")
	frame:SetSubtitle("Tout ce qui passe par le journal, avec son statut")
	frame:SetVeil(false)
	frame:SetResponsiveSize(0.56, 0.8, 680, 520, 1120, 980)
	frame:Open()

	MRP_News.AdminFrame = frame

	local foot = vgui.Create("MRPRow", frame.Body)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	foot:SetAlign("right")
	foot:SetGap(MRP.Space.SM)

	local add = foot:Add("MRPButton")
	add:SetVariant("secondary")
	add:SetLabel("Annoncer un événement")
	add:SetIcon("calendar")
	add:SizeToLabel()
	add.DoClick = function() MRP_News.AskEntry("evenement") end

	local preview = foot:Add("MRPButton")
	preview:SetLabel("Aperçu joueur")
	preview:SetIcon("eye")
	preview:SizeToLabel()
	preview.DoClick = function() MRP_News.Open({ preview = true }) end

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.SM)
	frame.m_scroll = scroll

	fill(frame)

	return frame
end

 
 
 

local function fillApproval(frame)
	local scroll = frame.m_scroll
	if not IsValid(scroll) then return end

	local pending = MRP_News.PendingEntries()

	 
	if #pending == 0 then
		frame:Close()
		MRP.Notify("Plus aucune ligne en attente.", "success")
		return
	end

	frame:SetSubtitle(#pending == 1 and "1 ligne retenue avant publication"
		or (#pending .. " lignes retenues avant publication"))

	scroll:GetCanvas():Clear()

	local intro = scroll:Add("MRPLabel")
	intro:SetRole("Small")
	intro:SetColor(MRP.Color.TextSoft)
	intro:SetWrap(true)
	intro:SetAutoHeight(true)
	intro:SetText("Ces lignes ressemblent à de l'administratif ou contiennent du code. Publiez-les "
		.. "telles quelles, réécrivez-les pour les joueurs, ou refusez-les. Sans décision, elles "
		.. "restent masquées et la question revient à votre prochaine connexion.")

	for _, e in ipairs(pending) do buildRow(scroll, e, true) end
end

function MRP_News.OpenApproval(auto)
	if IsValid(MRP_News.ApprovalFrame) then MRP_News.ApprovalFrame:Remove() end
	if #MRP_News.PendingEntries() == 0 then return end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Nouveautés à approuver")
	frame:SetVeil(false)
	if auto then frame:SetSound(false) end
	frame:SetResponsiveSize(0.5, 0.7, 640, 460, 1000, 860)
	frame:Open()

	MRP_News.ApprovalFrame = frame

	local foot = vgui.Create("MRPRow", frame.Body)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	foot:SetAlign("right")

	local later = foot:Add("MRPButton")
	later:SetVariant("secondary")
	later:SetLabel("Plus tard")
	later:SizeToLabel()
	later.DoClick = function() frame:Close() end

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.SM)
	frame.m_scroll = scroll

	fillApproval(frame)

	return frame
end

 
hook.Add("MRP_News.StaffChanged", "mrp_nouveautes.admin", function()
	if IsValid(MRP_News.AdminFrame) then fill(MRP_News.AdminFrame) end
	if IsValid(MRP_News.ApprovalFrame) then fillApproval(MRP_News.ApprovalFrame) end
end)

 
 
 
 
local File = MRP.Arrivee and MRP.Arrivee.Register and MRP.Arrivee

if File then
	File.Register("nouveautes_approbation", {
		label = "Nouveautés à approuver (superadmin)", order = 10,
		delay = 1,
		wanted = function() return #MRP_News.PendingEntries() > 0 end,
		open = function() return MRP_News.OpenApproval(true) end,
	})
end

timer.Create("mrp_nouveautes.Approval", 0.5, 0, function()
	if not MRP_News.AskApproval then return end

	if File then
		MRP_News.AskApproval = false
		return File.Request("nouveautes_approbation")
	end
	if not MRP_News.Free or not MRP_News.Free() then return end

	MRP_News.AskApproval = false
	MRP_News.OpenApproval(true)
end)

concommand.Add("mrp_nouveautes_approuver", function() MRP_News.OpenApproval() end, nil,
	"Ouvre les lignes du journal en attente d'approbation (superadmin)")

