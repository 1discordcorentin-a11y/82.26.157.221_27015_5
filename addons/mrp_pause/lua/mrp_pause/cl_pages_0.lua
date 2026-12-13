-- oink.industries
-- lua source: addons/mrp_pause/lua/mrp_pause/cl_pages.lua













local P = MRP.Pause

 
 
 

local function section(body, text)
	local sec = body:Add("MRPPauseSection")
	sec:SetLabel(text)

	return sec
end

local function paragraph(body, text, role, color)
	local lbl = body:Add("MRPLabel")
	lbl:SetRole(role or "Small")
	lbl:SetColor(color or MRP.Color.TextMuted)
	lbl:SetWrap(true)
	lbl:SetAutoHeight(true)
	lbl:SetText(text)

	return lbl
end

 
 
 
local function tile(parent, icon, label, value, plus)
	local t = vgui.Create("Panel", parent)
	t:SetTall(MRP.S(108))

	 
	 
	local b = plus and MRP_Gold and MRP_Gold.BoutonPlus and MRP_Gold.BoutonPlus(t, plus, 32)

	t:SetMouseInputEnabled(b ~= nil)

	if b then
		t.PerformLayout = function(_, w)
			b:SetPos(w - b:GetWide() - MRP.S(MRP.Space.MD) + MRP.S(4), MRP.S(MRP.Space.MD) - MRP.S(6))
		end
	end

	local caption = MRP.Upper(label)

	t.Paint = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local is = MRP.S(20)

		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Color.ControlBg)
		MRP.Icon(icon, pad, pad, is, MRP.Color.Accent)

		MRP.Draw.Text(MRP.Truncate(caption, MRP.Font.Label, w - pad * 3 - is), MRP.Font.Label,
			pad + is + MRP.S(MRP.Space.SM), pad + is / 2, MRP.Color.TextMuted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local v = MRP_Pause.Safe(value, "-") or "-"

		MRP.Draw.Text(MRP.Truncate(tostring(v), MRP.Font.H2, w - pad * 2), MRP.Font.H2,
			pad, h - pad, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	return t
end

local function money(ply)
	local n = ply.getDarkRPVar and ply:getDarkRPVar("money") or 0
	return MRP.Money(tonumber(n) or 0)
end

local function goldTotal()
	if not (MRP_Gold and MRP_Gold.Mien) then return nil end

	local s = MRP_Gold.Mien()
	if not s or not s.ok then return "-" end

	 
	return MRP_Gold.Format((tonumber(s.coffre) or 0) + (tonumber(s.poche) or 0))
end

local function openTebex()
	local url = MRP_Pause.URL("tebex_url")
	if not url then return false end

	gui.OpenURL(url)

	return true
end

MRP_Pause.OpenTebex = openTebex

 
 
 
 
 
function MRP_Pause.QuitGame()
	RunConsoleCommand("disconnect")
end

 
 
 

 
local function announcement(body, text)
	local box = body:Add("Panel")
	box:SetMouseInputEnabled(false)
	box.m_lines = {}

	local pad = MRP.S(MRP.Space.MD)
	local is = MRP.S(22)

	box.PerformLayout = function(self, w)
		local lines = MRP.WrapText(text, MRP.Font.BodyStrong, w - pad * 3 - is)
		self.m_lines = lines

		local tall = math.max(is, #lines * MRP.LineHeight("BodyStrong")) + pad * 2
		if self:GetTall() ~= tall then self:SetTall(tall) end
	end

	box.Paint = function(self, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Color.PrimarySoft)
		MRP.Icon("bell", pad, pad, is, MRP.Color.Accent)

		local y = pad
		for _, line in ipairs(self.m_lines) do
			MRP.Draw.Text(line, MRP.Font.BodyStrong, pad * 2 + is, y, MRP.Color.Text)
			y = y + MRP.LineHeight("BodyStrong")
		end
	end

	return box
end

local function playerCard(body)
	local ply = LocalPlayer()

	local card = body:Add("Panel")
	card:SetTall(MRP.S(104))

	local av = vgui.Create("MRPAvatar", card)
	av:SetSize(MRP.S(72), MRP.S(72))
	av:SetPos(MRP.S(MRP.Space.MD), MRP.S(16))
	av:SetPlayer(ply)
	if av.FollowJob then av:FollowJob(ply) end

	card.Paint = function(_, w, h)
		if not IsValid(ply) then return end

		local pad = MRP.S(MRP.Space.MD)
		local x = pad + MRP.S(72) + MRP.S(MRP.Space.LG)

		MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Color.ControlBg)

		 
		local right = w - pad

		if MRP_Level and MRP_Level.Level then
			local barW = MRP.S(180)
			local lvl = MRP_Level.Level(ply)
			local frac = MRP_Level.FractionOf and MRP_Pause.Safe(function() return MRP_Level.FractionOf(ply) end, 0) or 0
			local bh = MRP.S(8)

			MRP.Draw.Text("Niveau " .. lvl, MRP.Font.BodyStrong, right, h / 2 - MRP.S(8),
				MRP.Color.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
			MRP.Draw.RoundedBox(right - barW, h / 2 + MRP.S(6), barW, bh, bh / 2, MRP.Color.Border)

			if frac > 0 then
				MRP.Draw.RoundedBox(right - barW, h / 2 + MRP.S(6), math.max(bh, barW * frac), bh, bh / 2,
					MRP.Color.Primary)
			end

			right = right - barW - MRP.S(MRP.Space.LG)
		end

		local room = math.max(0, right - x)

		MRP.Draw.Text(MRP.Truncate(ply:Nick(), MRP.Font.H2, room), MRP.Font.H2, x, h / 2 + MRP.S(2),
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

		local job = team.GetName(ply:Team()) or ""
		local dot = MRP.S(10)
		local jy = h / 2 + MRP.S(18)

		MRP.Draw.RoundedBox(x, jy - dot / 2, dot, dot, dot / 2, team.GetColor(ply:Team()))
		MRP.Draw.Text(MRP.Truncate(job, MRP.Font.Body, room - dot - MRP.S(MRP.Space.SM)), MRP.Font.Body,
			x + dot + MRP.S(MRP.Space.SM), jy, MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	return card
end

MRP_Pause.AddPage("home", {
	title = "Pause",
	subtitle = function()
		 
		 
		local n = #player.GetHumans()
		return ("%d joueur%s en ville sur %d places"):format(n, n > 1 and "s" or "", game.MaxPlayers())
	end,
	build = function(body, menu)
		local ply = LocalPlayer()

		local announce = string.Trim(tostring(MRP_Pause.Setting("announce", "") or ""))
		if announce ~= "" then announcement(body, announce) end

		playerCard(body)

		 
		if MRP_Gold and MRP_Gold.DemanderSiVide then MRP_Pause.Safe(MRP_Gold.DemanderSiVide) end

		local grid = body:Add("MRPGrid")
		grid:SetMinColumn(170)
		grid:SetGap(MRP.Space.SM)

		tile(grid, "wallet", "Argent", function() return money(ply) end)

		if MRP_Gold and MRP_Gold.Mien then
			tile(grid, "gold", "Gold", goldTotal, "solde_echap")
		end

		if MRP.Playtime and MRP.Playtime.Get then
			tile(grid, "clock", "Temps de jeu", function() return MRP.FormatDuration(MRP.Playtime.Get(ply)) end)
		end

		tile(grid, "users", "En ligne", function()
			return ("%d / %d"):format(#player.GetHumans(), game.MaxPlayers())
		end)

		local links = MRP_Pause.EntriesOf("links")

		if #links > 0 then
			section(body, "Raccourcis")

			local lg = body:Add("MRPGrid")
			lg:SetMinColumn(240)
			lg:SetGap(MRP.Space.SM)

			for _, def in ipairs(links) do
				local card = vgui.Create("MRPPauseCard", lg)
				card:Setup({
					icon = def.icon, title = def.label, text = def.hint,
					external = def.external, disabled = not MRP_Pause.IsEnabled(def),
					badge = function() return MRP_Pause.BadgeOf(def) end,
				})
				card.DoClick = function()
					if not MRP_Pause.IsEnabled(def) then return end

					MRP_Pause.Sound("click")
					menu:Activate(def)
				end
			end
		end
	end,
})

 
 
 

local function convarOf(def)
	return def.convar and GetConVar(def.convar) or nil
end

local function readValue(def)
	if def.get then return MRP_Pause.Safe(def.get, 0) end

	local cv = convarOf(def)
	return cv and cv:GetFloat() or 0
end

local function writeValue(def, v)
	if def.set then
		local ok, err = pcall(def.set, v)
		if not ok then ErrorNoHalt("[mrp_pause] " .. tostring(err) .. "\n") end
		return
	end

	if def.convar then RunConsoleCommand(def.convar, tostring(v)) end
end

local BUILDERS = {}

BUILDERS.toggle = function(body, def)
	local t = body:Add("MRPToggle")
	t:SetLabel(def.label)
	if def.help then t:SetDescription(def.help) end
	t:SetChecked(readValue(def) ~= 0, true)

	t.OnChange = function(_, on) writeValue(def, on and 1 or 0) end

	return t
end

BUILDERS.slider = function(body, def)
	local s = body:Add("MRPSlider")
	s:SetLabel(def.label)

	if def.percent then
		 
		s:SetMin(def.min or 0)
		s:SetMax(def.max or 100)
		s:SetDecimals(0)
		s:SetSuffix(" %")
		s:SetValue(readValue(def) * 100, true)

		s.OnValueCommitted = function(_, v)
			writeValue(def, ("%.2f"):format(v / 100))
		end
	else
		s:SetMin(def.min or 0)
		s:SetMax(def.max or 1)
		s:SetDecimals(def.decimals or 0)
		if def.suffix then s:SetSuffix(def.suffix) end
		s:SetValue(readValue(def), true)

		s.OnValueCommitted = function(_, v) writeValue(def, v) end
	end

	if def.help then paragraph(body, def.help) end

	return s
end

BUILDERS.button = function(body, def, menu)
	local row = body:Add("Panel")
	row:SetTall(MRP.S(64))

	local btn = vgui.Create("MRPButton", row)
	btn:SetVariant("secondary")
	btn:SetLabel(def.button or "Ouvrir")
	if def.icon then btn:SetIcon(def.icon) end
	btn:SizeToLabel()

	btn.DoClick = function()
		MRP_Pause.Sound("click")

		local ok, err = pcall(def.run, menu)
		if not ok then ErrorNoHalt("[mrp_pause] " .. tostring(err) .. "\n") end
	end

	row.PerformLayout = function(_, w, h)
		btn:SetPos(w - btn:GetWide(), (h - btn:GetTall()) / 2)
	end

	row.Paint = function(_, w, h)
		local room = w - btn:GetWide() - MRP.S(MRP.Space.LG)

		if def.help then
			MRP.Draw.Text(MRP.Truncate(def.label, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong,
				0, h / 2 - MRP.S(12), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(MRP.Truncate(def.help, MRP.Font.Small, room), MRP.Font.Small,
				0, h / 2 + MRP.S(12), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			MRP.Draw.Text(MRP.Truncate(def.label, MRP.Font.Body, room), MRP.Font.Body,
				0, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	return row
end

BUILDERS.custom = function(body, def, menu)
	return def.build(body, menu)
end

MRP_Pause.AddPage("options", {
	title = "Options",
	subtitle = "Retenues sur votre machine, d'une session à l'autre",
	build = function(body, menu)
		local tree = MRP_Pause.OptionTree()

		for _, node in ipairs(tree) do
			section(body, node.section.label)

			for _, def in ipairs(node.options) do
				local fn = BUILDERS[def.kind or "toggle"]

				if fn then
					local ok, err = pcall(fn, body, def, menu)
					if not ok then ErrorNoHalt("[mrp_pause] option " .. def.id .. " : " .. tostring(err) .. "\n") end
				end
			end
		end
	end,
})







MRP_Pause.AddPage("keys", {
	title = "Touches",
	subtitle = "Vos raccourcis, retenus d'une partie à l'autre",
	build = function(body)
		MRP.Keys.Build(body, { hint = true })
	end,
})

 
 
 
 
 
 

 
local function fakeGame(x, y, w, h)
	MRP.Draw.Box(x, y, w, h, MRP.Color.Sunken)
	MRP.Draw.Box(x, y + h * 0.62, w, h * 0.38, MRP.Mix(MRP.Color.Sunken, MRP.Color.Border, 0.6))
	MRP.Draw.Box(x + w * 0.58, y + h * 0.22, w * 0.16, h * 0.42, MRP.Color.Border)
	MRP.Draw.Box(x + w * 0.78, y + h * 0.34, w * 0.12, h * 0.30, MRP.Mix(MRP.Color.Border, MRP.Color.BorderStrong, 0.5))
end

 
local function fakeNav(x, y, w, rows, gap)
	local bh = math.max(2, math.floor(gap * 0.32))

	for i = 1, rows do
		local ry = y + (i - 1) * gap
		local bw = w * (i == 1 and 0.62 or (0.45 + (i % 3) * 0.08))

		MRP.Draw.RoundedBox(x, ry, bw, bh, bh / 2, i == 1 and MRP.Color.Text or MRP.Color.TextMuted)

		if i == 1 then
			MRP.Draw.RoundedBox(x - bh * 1.6, ry - bh * 0.3, math.max(2, bh * 0.5), bh * 1.6, bh / 4, MRP.Color.Primary)
		end
	end
end

local PREVIEWS = {
	plein = function(x, y, w, h)
		MRP.Draw.Ambient(x, y, w, h)

		local m = w * 0.05
		MRP.Draw.RoundedBox(x + m, y + m, w * 0.2, h * 0.08, 3, MRP.Color.TextSoft)
		fakeNav(x + m + 4, y + h * 0.3, w * 0.28, 5, h * 0.11)

		local px = x + w * 0.42
		MRP.Draw.RoundedBox(px, y + m, w - (px - x) - m, h - m * 2, 5, MRP.Color.Surface)
	end,

	colonne = function(x, y, w, h)
		fakeGame(x, y, w, h)

		local cw = w * 0.3
		MRP.Draw.Box(x, y, cw, h, MRP.Color.Base)
		MRP.Draw.RoundedBox(x + w * 0.04, y + h * 0.08, cw * 0.55, h * 0.07, 3, MRP.Color.TextSoft)
		fakeNav(x + w * 0.05, y + h * 0.3, cw * 0.75, 6, h * 0.1)
	end,

	carte = function(x, y, w, h)
		fakeGame(x, y, w, h)

		local cw, ch = w * 0.7, h * 0.72
		local cx, cy = x + (w - cw) / 2, y + (h - ch) / 2

		MRP.Draw.RoundedBox(cx, cy, cw, ch, 5, MRP.Color.Base)
		MRP.Draw.Outline(cx, cy, cw, ch, 5, 1, MRP.Color.Border)
		MRP.Draw.Box(cx + cw * 0.34, cy + ch * 0.08, 1, ch * 0.84, MRP.Color.BorderSoft)
		fakeNav(cx + cw * 0.07, cy + ch * 0.28, cw * 0.22, 5, ch * 0.12)
		MRP.Draw.RoundedBox(cx + cw * 0.42, cy + ch * 0.12, cw * 0.4, ch * 0.1, 3, MRP.Color.TextSoft)
		MRP.Draw.RoundedBox(cx + cw * 0.42, cy + ch * 0.32, cw * 0.5, ch * 0.5, 4, MRP.Color.ControlBg)
	end,
}

function MRP_Pause.StylePicker(body, menu)
	local grid = body:Add("MRPGrid")
	grid:SetMinColumn(200)
	grid:SetGap(MRP.Space.SM)

	for _, st in ipairs(MRP_Pause.Styles) do
		local card = vgui.Create("MRPPauseCard", grid)
		card:Setup({
			title = st.label,
			preview = PREVIEWS[st.value],
			selected = function() return IsValid(menu) and menu:GetStyle() == st.value end,
		})
		card.DoClick = function()
			if not IsValid(menu) or menu:GetStyle() == st.value then return end

			MRP_Pause.Sound("click")
			menu:ApplyStyle(st.value)
		end
	end

	return grid
end

 
 
 

 
if not (MRP_Pause.Pages.shop and MRP_Pause.Pages.shop.ready) then
MRP_Pause.AddPage("shop", {
	title = "Boutique en jeu",
	subtitle = "Dépenser ses Gold sans quitter la ville",
	build = function(body, menu)
		local hero = body:Add("Panel")
		hero:SetMouseInputEnabled(false)
		hero.m_lines = {}

		local title = "Elle ouvre bientôt"
		local text = "Tenues, accessoires, véhicules et avantages s'achèteront ici avec vos Gold, "
			.. "en quelques clics et sans quitter la partie. Nous la préparons."

		hero.PerformLayout = function(self, w)
			local tw = math.min(w, MRP.S(600))
			self.m_lines = MRP.WrapText(text, MRP.Font.Body, tw)

			local tall = MRP.S(MRP.Space.XL) + MRP.S(96) + MRP.S(MRP.Space.LG)
				+ MRP.LineHeight("H2") + MRP.S(MRP.Space.SM)
				+ #self.m_lines * MRP.LineHeight("Body") + MRP.S(MRP.Space.XL)

			if self:GetTall() ~= tall then self:SetTall(tall) end
		end

		hero.Paint = function(self, w)
			local cx = w / 2
			local y = MRP.S(MRP.Space.XL)
			local d = MRP.S(96)

			 
			local breathe = 1 + math.sin(RealTime() * 2) * 0.04
			local is = MRP.S(44) * breathe

			MRP.Draw.RoundedBox(cx - d / 2, y, d, d, MRP.S(MRP.Radius.XL), MRP.Color.PrimarySoft)
			MRP.Icon("bag", cx - is / 2, y + d / 2 - is / 2, is, MRP.Color.Accent)

			y = y + d + MRP.S(MRP.Space.LG)
			MRP.Draw.Text(title, MRP.Font.H2, cx, y, MRP.Color.Text, TEXT_ALIGN_CENTER)

			y = y + MRP.LineHeight("H2") + MRP.S(MRP.Space.SM)
			for _, line in ipairs(self.m_lines) do
				MRP.Draw.Text(line, MRP.Font.Body, cx, y, MRP.Color.TextMuted, TEXT_ALIGN_CENTER)
				y = y + MRP.LineHeight("Body")
			end
		end

		if MRP_Gold and MRP_Gold.Mien then
			local grid = body:Add("MRPGrid")
			grid:SetColumns(1)
			tile(grid, "gold", "Votre solde Gold", goldTotal, "solde_echap")
		end

		if MRP_Pause.URL("tebex_url") then
			local card = body:Add("MRPPauseCard")
			card:Setup({
				icon = "star", title = "En attendant : la boutique en ligne",
				text = "VIP, Gold et packs sur Tebex. S'ouvre dans l'overlay Steam.",
				external = true,
			})
			card.DoClick = function()
				MRP_Pause.Sound("click")
				menu:Close(true)
				openTebex()
			end
		end
	end,
})
end

 
 
 

MRP_Pause.AddPage("quit", {
	title = "Quitter",
	subtitle = "On vous attend au prochain passage en ville",
	build = function(body, menu)
		local choices = {
			{
				icon = "logout", title = "Se déconnecter", tone = "danger",
				text = "Retour au menu principal de Garry's Mod.",
				run = function() RunConsoleCommand("disconnect") end,
			},
			{
				 
				 
				icon = "refresh", title = "Se reconnecter", hold = 5,
				text = "Relance la connexion au serveur : utile si un modèle, un son ou une texture manque.",
				run = function() RunConsoleCommand("retry") end,
			},
		}

		for _, c in ipairs(choices) do
			local card = body:Add("MRPPauseCard")
			card:Setup(c)

			if c.hold then
				card.OnHoldComplete = function() c.run() end
			else
				card.DoClick = function()
					MRP_Pause.Sound("click")
					c.run()
				end
			end
		end

		local row = body:Add("MRPRow")
		row:SetAlign("left")
		row:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)

		local stay = row:Add("MRPButton")
		stay:SetVariant("secondary")
		stay:SetIcon("play")
		stay:SetLabel("Rester en jeu")
		stay:SizeToLabel()
		stay.DoClick = function()
			MRP_Pause.Sound("click")
			menu:Close()
		end
	end,
})

