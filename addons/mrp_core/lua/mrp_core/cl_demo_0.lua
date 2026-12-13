-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_demo.lua
















local function section(parent, title)
	local header = parent:Add("MRPSectionTitle")
	header:SetText(title)
	header:SetTall(MRP.S(24))
	header:DockMargin(0, MRP.S(MRP.Space.LG), 0, MRP.S(MRP.Space.XS))

	return header
end

 
local function row(parent, height, gap)
	local r = parent:Add("MRPRow")
	r:SetTall(MRP.S(height or 56))
	r:SetGap(gap or MRP.Space.SM)

	return r
end

local function open()
	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Charte ModernlyRP")
	frame:SetSubtitle("Charte 2026 : composants, palette, logo et etincelle")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.62, 0.86, 760, 560, 1180, 1120)
	frame:Open()

	 
	local bar = vgui.Create("MRPRow", frame.Body)
	bar:Dock(TOP)
	bar:SetTall(MRP.S(56))
	bar:SetAlign("between")

	local tabs = bar:Add("MRPTabs")
	tabs:SetTall(MRP.S(56))
	tabs:AddTab("composants", "Composants", "settings")
	tabs:AddTab("charte", "Charte", "sparkle")
	tabs:AddTab("etats", "Etats", "bell")
	tabs:AddTab("metiers", "Métiers", "briefcase")
	tabs:SetWide(MRP.S(740))

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	list:SetItemSpacing(MRP.Space.SM)

	 
	local function buildComponents()
		section(list, "Boutons")

		local r1 = row(list)

		for _, v in ipairs({ "primary", "secondary", "outline", "ghost", "danger" }) do
			local b = r1:Add("MRPButton")
			b:SetVariant(v)
			b:SetLabel(v)
			b:SizeToLabel()
			b:MRPTooltip("Variante " .. v)
		end

		local r2 = row(list)

		local deposit = r2:Add("MRPButton")
		deposit:SetVariant("secondary")
		deposit:SetLabel("Deposer")
		deposit:SetIcon("money")
		deposit:SizeToLabel()
		deposit.DoClick = function()
			MRP.Prompt("Depot", "Montant a deposer", function(v)
				MRP.Notify("Depot de " .. MRP.Money(v) .. " enregistre", "success")
			end, { numeric = true, min = 1, max = 1000000, placeholder = "0", suffix = "EUR" })
		end

		local small = r2:Add("MRPButton")
		small:SetVariant("secondary")
		small:SetButtonSize("sm")
		small:SetLabel("Petit")
		small:SizeToLabel()

		local large = r2:Add("MRPButton")
		large:SetVariant("secondary")
		large:SetButtonSize("lg")
		large:SetLabel("Grand")
		large:SizeToLabel()

		local loading = r2:Add("MRPButton")
		loading:SetVariant("secondary")
		loading:SetLabel("En cours")
		loading:SetWide(MRP.S(155))
		loading:SetLoading(true)

		local disabled = r2:Add("MRPButton")
		disabled:SetLabel("Indisponible")
		disabled:SizeToLabel()
		disabled:SetEnabled(false)

		local iconBtn = r2:Add("MRPIconButton")
		iconBtn:SetIcon("settings")
		iconBtn:MRPTooltip("Bouton icone")

		r2:SizeToChildren()

		 
		section(list, "Saisie")

		local entry = list:Add("MRPTextEntry")
		entry:SetPlaceholder("Nom du compte")
		entry:SetIcon("user")

		list:Add("MRPSearch")

		local combo = list:Add("MRPComboBox")
		combo:SetPlaceholder("Choisir un metier")
		combo:SetIcon("users")
		combo:AddChoice("Citoyen", "citizen")
		combo:AddChoice("Policier", "police")
		combo:AddChoice("Medecin", "medic")
		combo:AddChoice("Gerant de banque", "banker")

		local check = list:Add("MRPCheckBox")
		check:SetLabel("Se souvenir de ce compte")

		local toggle = list:Add("MRPToggle")
		toggle:SetLabel("Afficher le HUD etendu")
		toggle:SetDescription("Ajoute la faim et la soif sous la barre de vie")
		toggle:SetChecked(true, true)

		local slider = list:Add("MRPSlider")
		slider:SetLabel("Volume des annonces")
		slider:SetSuffix(" %")
		slider:SetValue(70, true)

		 
		section(list, "Menu contextuel")

		 
		 
		 
		local menuRow = list:Add("MRPRow")
		menuRow:Dock(TOP)
		menuRow:SetGap(MRP.Space.SM)

		local menuBtn = menuRow:Add("MRPButton")
		menuBtn:SetVariant("secondary")
		menuBtn:SetLabel("Ouvrir le menu")
		menuBtn:SetIcon("more")
		menuBtn:SizeToLabel()
		menuBtn.DoClick = function()
			MRP.Menu({
				{ label = "Prendre en main", icon = "shield",
				  onClick = function() MRP.Notify("Pris en main", "success") end },
				{ label = "Examiner", icon = "search",
				  onClick = function() MRP.Notify("Examiné", "info") end },
				{ label = "Indisponible", icon = "lock", enabled = false },
				{ separator = true },
				{ label = "Jeter au sol", icon = "trash", variant = "danger",
				  onClick = function() MRP.Notify("Jeté", "warning") end },
			})
		end

		menuRow:SizeToChildren()

		section(list, "Affichage")

		local badges = row(list, 32, MRP.Space.XS)

		for _, v in ipairs({ "brand", "success", "warning", "danger", "info", "neutral" }) do
			local b = badges:Add("MRPBadge")
			b:SetVariant(v)
			b:SetLabel(v)
			b:SizeToLabel()
		end

		local progress = list:Add("MRPProgress")
		progress:SetLabel("Progression du braquage")
		progress:SetShowValue(true)
		progress:SetFraction(0.64)

		local showcase = row(list, 112, MRP.Space.XL)

		local ring = showcase:Add("MRPProgressRing")
		ring:SetSize(MRP.S(104), MRP.S(104))
		ring:SetFraction(0.72)
		ring:SetText("72%")

		 
		local avatar = showcase:Add("MRPAvatar")
		avatar:SetSize(MRP.S(82), MRP.S(82))
		avatar:SetPlayer(LocalPlayer(), 184)
		avatar:FollowJob(LocalPlayer())

		 
		local wordmark = showcase:Add("Panel")
		wordmark:SetSize(MRP.S(MRP.LogoSize.Menu * MRP.Logo.WordmarkRatio), MRP.S(MRP.LogoSize.Menu))
		wordmark.Paint = function(_, w, h)
			MRP.Logo.DrawWord(0, 0, h)
		end

		list:Add("MRPDivider"):SetLabel("Etat vide")

		local empty = list:Add("MRPEmptyState")
		empty:SetTall(MRP.S(236))
		empty:SetTitle("Aucune transaction")
		empty:SetDescription("Les virements que vous recevrez apparaitront ici.")
		empty:SetAction("Faire un virement", function()
			MRP.Notify("Ouverture du formulaire de virement", "brand")
		end, "arrowright")

		section(list, "Listes")

		 
		 
		for _, def in ipairs({
			{ title = "Citoyens", accent = MRP.Color.Success, count = 4, open = true },
			{ title = "Services publics", accent = MRP.Color.Info, count = 2, open = false },
		}) do
			local cat = list:Add("MRPCategory")
			cat:Dock(TOP)
			cat:SetTitle(def.title)
			cat:SetCount(def.count)
			cat:SetAccent(def.accent)
			cat:SetExpanded(def.open, true)
			cat:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))

			local grid = cat:Add("MRPGrid")
			grid:SetColumns(2)
			grid:SetGap(MRP.Space.XS)

			for i = 1, def.count do
				local card = grid:Add("MRPPanel")
				card:SetVariant("outline")
				card:SetRadius(MRP.Radius.MD)
				card:SetTall(MRP.S(56))

				local label = card:Add("MRPLabel")
				label:Dock(FILL)
				label:SetRole("Body")
				label:SetColor(MRP.Color.TextSoft)
				label:SetText("  Element " .. i)
			end
		end

		section(list, "Lignes de liste")

		 
		 
		local column = list:Add("MRPColumn")
		column:Dock(TOP)
		column:SetGap(MRP.Space.XXS)

		local items = {}

		for index, def in ipairs({
			{ label = "Citoyen", meta = "4 et.", icon = "home" },
			{ label = "Police", meta = "Actif", icon = "shield", color = MRP.Color.Success },
			{ label = "Vendeur d'armes", meta = "Refusé", icon = "ammo", color = MRP.Color.Danger },
			{ label = "Cuisinier", meta = "Inactif", icon = "food", muted = true },
		}) do
			local item = column:Add("MRPListItem")
			item:SetLabel(def.label)
			item:SetMeta(def.meta)
			 
			 
			item:SetMetaColor(def.color)
			item:SetIcon(def.icon)
			item:SetMuted(def.muted)
			item:SetSelected(index == 1)

			item.DoClick = function()
				for _, other in ipairs(items) do other:SetSelected(other == item) end
			end

			items[#items + 1] = item
		end

		section(list, "Illustrations")

		 
		 
		 
		local gallery = row(list, 140)

		for _, def in ipairs({
			{ icon = "bank", fit = "cover" },
			{ icon = "money", fit = "contain" },
			{ icon = "shield", fit = "cover" },
		}) do
			local img = gallery:Add("MRPImage")
			img:SetSize(MRP.S(210), MRP.S(118))
			img:SetIcon(def.icon)
			img:SetFit(def.fit)
			img:MRPTooltip("Cadrage " .. def.fit)
		end

		section(list, "Parcours en plusieurs etapes")

		local progress = list:Add("MRPSteps")
		progress:Dock(TOP)
		progress:SetCount(4)
		progress:SetActive(2)
		progress:SetReached(4)
		progress.OnStepClicked = function(panel, index) panel:SetActive(index) end

		local parcours = row(list)

		local demo = parcours:Add("MRPButton")
		demo:SetVariant("secondary")
		demo:SetIcon("chevronright")
		demo:SetIconRight(true)
		demo:SetLabel("Ouvrir un parcours")
		demo:SizeToLabel()
		demo.DoClick = function()
			local window = vgui.Create("MRPFrame")
			window:SetTitle("Parcours d'exemple")
			window:SetResponsiveSize(0.42, 0.64, 560, 460, 860, 780)
			window:Open()

			local wizard = vgui.Create("MRPWizard", window.Body)
			wizard:Dock(FILL)
			wizard:SetSkipLabel("Passer")
			wizard:SetOptOutLabel("Ne plus afficher")
			wizard:BindKeys(window)
			wizard:SetSteps({
				{
					caption = "Etape 1", title = "Une idee par ecran", icon = "info",
					text = "Un parcours se lit vite : un titre, quelques phrases, " ..
						"une illustration. Tout ce qui peut attendre l'ecran suivant " ..
						"l'attend.",
				},
				{
					caption = "Etape 2", title = "L'illustration porte le propos", icon = "bank",
					text = "Une image distante arrive apres coup, sans decaler la mise " ..
						"en page : le cadre a deja sa taille.",
				},
				{
					caption = "Etape 3", title = "Et une sortie", icon = "check",
					text = "Le dernier bouton devient Terminer. La case et le bouton " ..
						"Passer remontent le choix du joueur a l'appelant.",
				},
			})

			wizard.OnFinish = function() window:Close() MRP.Notify("Parcours termine", "success") end
			wizard.OnSkip = function() window:Close() end
		end
	end

	 
	local function buildCharter()
		section(list, "Couleurs de marque")

		 
		 
		 
		local swatches = row(list, 88, MRP.Space.SM)

		for _, name in ipairs({ "Ink", "Paper", "Peach", "Coral", "CoralInk" }) do
			local col = MRP.Brand[name]
			local sw = swatches:Add("Panel")
			sw:SetSize(MRP.S(136), MRP.S(86))

			sw.Paint = function(_, w, h)
				local r = MRP.S(MRP.Radius.SM)

				MRP.Draw.RoundedBox(0, 0, w, MRP.S(50), r, col)
				MRP.Draw.Outline(0, 0, w, MRP.S(50), r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
				MRP.Draw.Text(name, MRP.Font.Micro, 0, MRP.S(57), MRP.Color.TextSoft)
				MRP.Draw.Text(MRP.ToHex(col), MRP.Font.Micro, 0, MRP.S(72), MRP.Color.TextMuted)
			end
		end

		section(list, "Le ruban")

		 
		 
		 
		local ruban = list:Add("MRPPanel")
		ruban:SetTall(MRP.S(62))
		ruban:SetVariant("ghost")

		ruban.Paint = function(_, w, h)
			local grad = MRP.Grad.Ruban

			MRP.Draw.GradientRounded(0, 0, w, h, MRP.S(MRP.Radius.MD), grad)
			MRP.Draw.Text("MRP.Grad.Ruban", MRP.Font.SmallStrong,
				MRP.S(MRP.Space.MD), h / 2, MRP.Color.TextOnBrand,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text("une fois par ecran", MRP.Font.Micro,
				w - MRP.S(MRP.Space.MD), h / 2, MRP.Alpha(MRP.Color.TextOnBrand, 200),
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		section(list, "Etats en aplats")

		 
		 
		 
		local states = row(list, 56, MRP.Space.SM)

		for _, def in ipairs({
			{ "Success", "check" }, { "Warning", "warning" }, { "Danger", "error" }, { "Info", "info" },
		}) do
			local name, icon = def[1], def[2]
			local cell = states:Add("Panel")
			cell:SetSize(MRP.S(172), MRP.S(52))

			cell.Paint = function(_, w, h)
				local col = MRP.Color[name]
				local s = MRP.S(20)

				MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color[name .. "Soft"])
				MRP.Icon(icon, MRP.S(MRP.Space.MD), (h - s) / 2, s, col)
				MRP.Draw.Text(name, MRP.Font.SmallStrong, MRP.S(MRP.Space.MD) + s + MRP.S(MRP.Space.XS),
					h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		section(list, "Logo")

		





		local logos = row(list, MRP.LogoSize.Menu + 40, MRP.Space.SM)

		for _, def in ipairs({
			{ bg = MRP.Brand.Ink,   dark = true },
			{ bg = MRP.Brand.Paper, dark = false },
			{ bg = nil,             mono = true },
		}) do
			local card = logos:Add("Panel")
			card:SetSize(MRP.S(MRP.LogoSize.Min * MRP.Logo.WordmarkRatio + 40), MRP.S(MRP.LogoSize.Menu + 36))

			card.Paint = function(_, w, h)
				local r = MRP.S(MRP.Radius.LG)
				local lh = MRP.S(MRP.LogoSize.Min)

				MRP.Draw.RoundedBox(0, 0, w, h, r, def.bg or MRP.Color.Surface)
				MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)

				if def.mono then
					MRP.Logo.DrawWord((w - lh * MRP.Logo.WordmarkRatio) / 2, (h - lh) / 2, lh, MRP.Color.Text)
				else
					MRP.Logo.DrawWord((w - lh * MRP.Logo.WordmarkRatio) / 2, (h - lh) / 2, lh, nil, def.dark)
				end
			end
		end

		local marks = row(list, MRP.LogoSize.Menu + 8, MRP.Space.LG)

		for _, col in ipairs({ false, MRP.Color.Text, MRP.Color.Accent }) do
			local mark = marks:Add("Panel")
			mark:SetSize(MRP.S(MRP.LogoSize.Menu), MRP.S(MRP.LogoSize.Menu))
			mark.Paint = function(_, w, h)
				MRP.Logo.DrawMark(0, 0, h, col or nil)
			end
		end

		section(list, "Etincelle")

		 
		 
		 
		local sparkRow = row(list, 150, MRP.Space.Huge)
		sparkRow:DockMargin(MRP.S(MRP.Spark.Size + 16), MRP.S(MRP.Spark.Size + 8), 0, MRP.S(MRP.Space.SM))

		local win = sparkRow:Add("Panel")
		win:SetSize(MRP.S(260), MRP.S(140))
		win.Paint = function(_, w, h)
			local r = MRP.S(MRP.Radius.XL)

			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Elevated)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
			MRP.Draw.Text("Fenetre", MRP.Font.BodyStrong, MRP.S(MRP.Space.LG), MRP.S(MRP.Space.LG), MRP.Color.Text)
			MRP.Draw.Text("MRP.Spark.Size", MRP.Font.Micro, MRP.S(MRP.Space.LG), MRP.S(MRP.Space.LG + 30),
				MRP.Color.TextMuted)
			MRP.Draw.Spark(0, 0)
		end

		local moment = sparkRow:Add("Panel")
		moment:SetSize(MRP.S(220), MRP.S(140))
		moment.Paint = function(_, w, h)
			local r = MRP.S(MRP.Radius.LG)

			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
			MRP.Draw.Text("Niveau atteint", MRP.Font.Small, MRP.S(MRP.Space.LG), MRP.S(MRP.Space.LG),
				MRP.Color.TextSoft)
			 
			MRP.Draw.TextGradient("12", MRP.Font.MoneyLarge, MRP.S(MRP.Space.LG), h - MRP.S(MRP.Space.LG),
				MRP.Grad.Ruban, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			MRP.Draw.Spark(0, 0, MRP.Spark.Small)
		end

		section(list, "Ecran plein")

		 
		 
		 
		local ambient = list:Add("Panel")
		ambient:SetTall(MRP.S(180))
		ambient.Paint = function(_, w, h)
			MRP.Draw.Clip(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Draw.Ambient, 0, 0, w, h)
			MRP.Draw.Outline(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.S(MRP.Stroke.Hair), MRP.Color.Border)

			local lh = MRP.S(MRP.LogoSize.Min)

			MRP.Logo.DrawWord((w - lh * MRP.Logo.WordmarkRatio) / 2, (h - lh) / 2, lh)
		end

		section(list, "Surfaces")

		local surfaces = row(list, 74, MRP.Space.SM)

		for _, name in ipairs({ "Sunken", "Base", "Surface", "Elevated", "Border", "BorderStrong" }) do
			local col = MRP.Color[name]
			local sw = surfaces:Add("Panel")
			sw:SetSize(MRP.S(124), MRP.S(70))

			sw.Paint = function(_, w, h)
				MRP.Draw.RoundedBox(0, 0, w, MRP.S(44), MRP.S(MRP.Radius.SM), col)
				MRP.Draw.Outline(0, 0, w, MRP.S(44), MRP.S(MRP.Radius.SM), MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
				MRP.Draw.Text(name, MRP.Font.Micro, 0, MRP.S(52), MRP.Color.TextMuted)
			end
		end

		section(list, "Typographie")

		for _, role in ipairs({ "Display", "H1", "H2", "H3", "Title", "Body", "Small", "Micro" }) do
			local line = list:Add("MRPPanel")
			line:SetVariant("ghost")
			line:SetTall(MRP.LineHeight(role, 1.6))

			line.Paint = function(_, w, h)
				MRP.Draw.Text("Modernly " .. role, MRP.Font[role], 0, h / 2,
					MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				MRP.Draw.Text(MRP.FontSize[role] .. " px", MRP.Font.Micro, w, h / 2,
					MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end

		




		local hudRoles = { "HudNumber", "HudValue", "HudTitle", "HudStrong", "HudText", "HudMicro" }
		local hud = list:Add("Panel")
		local hudLine = MRP.SH(30)

		hud:SetTall(hudLine * #hudRoles + MRP.SH(20))
		hud.Paint = function(_, w, h)
			local r = MRP.SH(MRP.Radius.LG)
			local pad = MRP.SH(MRP.Space.MD)

			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.OverlayBg)
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

			for i, role in ipairs(hudRoles) do
				local y = MRP.SH(10) + (i - 0.5) * hudLine

				MRP.Draw.Text("Modernly " .. role, MRP.Font[role], pad, y,
					MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				MRP.Draw.Text(math.Round(MRP.FontSize[role] or 0) .. " px", MRP.Font.HudMicro,
					w - pad, y, MRP.Color.OverlayMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end

		section(list, "Icones")

		local names = {}

		for name in pairs(MRP.Icons) do names[#names + 1] = name end

		table.sort(names)

		local perRow = MRP.Responsive({ sm = 6, md = 8, lg = 10 })
		local grid

		for i, name in ipairs(names) do
			if (i - 1) % perRow == 0 then
				grid = row(list, 78, MRP.Space[0])
			end

			local cell = grid:Add("Panel")
			cell:SetSize(MRP.S(76), MRP.S(76))
			cell:MRPTooltip(name)
			cell:SetMouseInputEnabled(true)

			cell.Paint = function(pnl, w, h)
				local hover = MRP.Motion(pnl, "h", pnl:IsHovered() and 1 or 0, MRP.Speed.Fast)
				local s = MRP.S(30)

				if hover > 0.01 then
					MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.SM),
						MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover))
				end

				MRP.Icon(name, (w - s) / 2, MRP.S(13), s,
					MRP.Mix(MRP.Color.TextSoft, MRP.Color.Primary, hover))
				MRP.Draw.Text(name, MRP.Font.Micro, w / 2, h - MRP.S(15),
					MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end

	 
	local function buildStates()
		section(list, "Notifications")

		local r = row(list)

		for _, kind in ipairs({ "info", "success", "warning", "danger", "brand" }) do
			local b = r:Add("MRPButton")
			b:SetVariant("secondary")
			b:SetButtonSize("sm")
			b:SetLabel(kind)
			b:SizeToLabel()
			b.DoClick = function()
				MRP.Notify("Notification de type " .. kind
					.. " : le texte passe a la ligne tout seul quand il est long.", kind)
			end
		end

		




		local r2 = row(list)

		local detailed = r2:Add("MRPButton")
		detailed:SetVariant("secondary")
		detailed:SetButtonSize("sm")
		detailed:SetLabel("titre et icone")
		detailed:SizeToLabel()
		detailed.DoClick = function()
			MRP.Notify({
				title = "Banque", icon = "bank", kind = "brand", life = 8,
				text = "Virement de " .. MRP.Money(1200) .. " envoyé au destinataire.",
			})
		end

		local repeated = r2:Add("MRPButton")
		repeated:SetVariant("secondary")
		repeated:SetButtonSize("sm")
		repeated:SetLabel("doublons")
		repeated:SizeToLabel()
		repeated.DoClick = function()
			 
			for _ = 1, 3 do MRP.Notify("Fonds insuffisants", "danger") end
		end

		local progress = r2:Add("MRPButton")
		progress:SetVariant("secondary")
		progress:SetButtonSize("sm")
		progress:SetLabel("avancement")
		progress:SizeToLabel()
		progress.DoClick = function()
			local at = 0

			timer.Create("MRP.DemoProgress", 0.25, 20, function()
				at = at + 0.05

				if at >= 1 then
					MRP.NotifyKill("demo")
					MRP.Notify("Téléchargement terminé", "success")
					return
				end

				MRP.NotifyProgress("demo", "Téléchargement du contenu", at)
			end)
		end

		section(list, "Dialogues")

		local r2 = row(list)

		local confirm = r2:Add("MRPButton")
		confirm:SetVariant("danger")
		confirm:SetButtonSize("sm")
		confirm:SetLabel("Confirmer")
		confirm:SizeToLabel()
		confirm.DoClick = function()
			MRP.Confirm("Vendre le vehicule ?",
				"Vous toucherez 12 000 EUR et perdrez les ameliorations installees.", function()
					MRP.Notify("Vehicule vendu", "success")
				end, { confirmLabel = "Vendre", variant = "danger" })
		end

		local choose = r2:Add("MRPButton")
		choose:SetVariant("secondary")
		choose:SetButtonSize("sm")
		choose:SetLabel("Choisir")
		choose:SizeToLabel()
		choose.DoClick = function()
			MRP.Choose("Ou deposer l'argent ?", {
				{ label = "Compte courant", data = "bank", icon = "money" },
				{ label = "Coffre du domicile", data = "safe", icon = "lock" },
				{ label = "Garder sur soi", data = "self", icon = "user" },
			}, function(_, label)
				MRP.Notify("Destination : " .. label, "brand")
			end)
		end

		section(list, "Hauteur sans ombre")

		 
		 
		local elev = row(list, 126, MRP.Space.XL)

		for _, name in ipairs({ "Sunken", "Surface", "Elevated", "Overlay" }) do
			local cell = elev:Add("Panel")
			cell:SetSize(MRP.S(164), MRP.S(90))

			cell.Paint = function(_, w, h)
				MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.Color[name])
				MRP.Draw.Outline(0, 0, w, h, MRP.S(MRP.Radius.MD),
					MRP.S(MRP.Stroke.Hair), MRP.Color.BorderSoft)
				MRP.Draw.Text(name, MRP.Font.Small, w / 2, h / 2, MRP.Color.TextSoft,
					TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end

		section(list, "Densite")

		local density = list:Add("MRPSlider")
		density:SetLabel("Taille de l'interface")
		density:SetSuffix(" %")
		density:SetMin(80)
		density:SetMax(150)
		density:SetValue(math.Round(MRP.UIScale() * 100), true)
		 
		 
		density.OnValueCommitted = function(_, value)
			MRP.SetUIScale(value / 100)
		end

		local hint = list:Add("MRPLabel")
		hint:SetRole("Small")
		hint:SetColor(MRP.Color.TextMuted)
		hint:SetWrap(true)
		hint:SetText("Reglage propre a chaque joueur, conserve entre deux sessions. "
			.. "Aussi accessible en console : mrp_ui_scale 1.2. Les fenetres deja "
			.. "ouvertes gardent leur taille : rouvrir celle-ci pour voir l'effet.")
		hint:SetTall(MRP.S(62))

		section(list, "Contexte")

		local info = list:Add("MRPPanel")
		info:SetVariant("outline")
		info:SetTall(MRP.S(100))

		info.Paint = function(pnl, w, h)
			MRP.PaintSurface(pnl, 0, 0, w, h, "outline", MRP.S(MRP.Radius.MD))

			local pad = MRP.S(MRP.Space.LG)

			MRP.Draw.Text(("Resolution : %d x %d"):format(ScrW(), ScrH()),
				MRP.Font.Body, pad, MRP.S(21), MRP.Color.Text)
			MRP.Draw.Text(("Echelle : %.2f (dont reglage %d %%)    Rupture : %s")
				:format(MRP.Scale(), math.Round(MRP.UIScale() * 100),
					MRP.Breakpoint()),
				MRP.Font.Small, pad, MRP.S(56), MRP.Color.TextMuted)
		end
	end

	 
	 
	 
	local function buildMetiers()
		section(list, "Effets des métiers")

		local Fx = MRP.Fx
		if not (Fx and Fx.Demo) then
			local e = list:Add("MRPLabel")
			e:SetText("MRP.Fx n'est pas chargé (Stop/Start du serveur nécessaire).")
			return
		end

		local labels = {
			{ "Money", "Paie", "money" }, { "Stamp", "Tampon", "check" }, { "FloatText", "Texte qui monte", "arrowup" },
			{ "Combo", "Combo", "plus" }, { "Stars", "Étoiles", "star" }, { "Card", "Carte de trouvaille", "box" },
			{ "Burst", "Particules (visez le sol)", "sparkle" }, { "Shake", "Secousse", "target" },
		}
		local r
		for i, d in ipairs(labels) do
			if (i - 1) % 4 == 0 then r = row(list) end
			local b = r:Add("MRPButton")
			b:SetVariant(i == 1 and "primary" or "secondary")
			b:SetIcon(d[3])
			b:SetLabel(d[2])
			b:SizeToLabel()
			b.DoClick = function() Fx.Demo[d[1]]() end
		end

		local reduit = list:Add("MRPToggle")
		reduit:SetIcon("eye")
		reduit:SetLabel("Effets réduits")
		reduit:SetDescription("Moins de particules, pas de secousse ni de pluie de billets (mrp_fx_reduit)")
		reduit:SetChecked(Fx.Reduit(), true)
		reduit.OnChange = function(_, on) RunConsoleCommand("mrp_fx_reduit", on and "1" or "0") end

		section(list, "Carnet de collection")

		local r2 = row(list)
		local c = r2:Add("MRPButton")
		c:SetVariant("secondary")
		c:SetIcon("box")
		c:SetLabel("Ouvrir un carnet d'exemple")
		c:SizeToLabel()
		c.DoClick = function()
			if MRP.Metiers and MRP.Metiers.CarnetExemple then MRP.Metiers.CarnetExemple()
			else MRP.Notify("mrp_metiers n'est pas chargé.", "warning") end
		end
	end

	local pages = {
		composants = buildComponents,
		charte = buildCharter,
		etats = buildStates,
		metiers = buildMetiers,
	}

	 
	 
	 
	local function show(id)
		list:Clear()
		pages[id]()
		list:InvalidateLayout(true)

		MRP.StaggerIn(list:GetCanvas():GetChildren(), 0.022)
	end

	tabs.OnTabChanged = function(_, id) show(id) end

	show("composants")

	return frame
end

concommand.Add("mrp_ui", open, nil, "Ouvre la galerie de composants de mrp_core")

