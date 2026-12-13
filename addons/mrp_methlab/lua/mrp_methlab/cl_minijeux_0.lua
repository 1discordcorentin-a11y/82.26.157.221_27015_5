-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/cl_minijeux.lua
























local Draw = MRP.Draw

 
MRP_METHLAB.Sequences = MRP_METHLAB.Sequences or setmetatable({}, { __mode = "k" })

local function sequence(Machine, id)
	local s = MRP_METHLAB.Sequences[Machine]
	return s and s.id == id and s.seq or nil
end

local function recevoirPartie()
	local Machine = net.ReadEntity()
	local id = net.ReadString()
	local n = net.ReadUInt(4)
	local seq = {}
	for i = 1, n do seq[i] = net.ReadUInt(4) end

	if IsValid(Machine) then MRP_METHLAB.Sequences[Machine] = { id = id, seq = seq } end
end

 
 
 

local function fenetre(titre, sous, w, h)
	local f = vgui.Create("MRPFrame")
	f:SetTitle(titre)
	f:SetSubtitle(sous)
	f:SetSize(MRP.S(w), MRP.S(h))
	f:SetVeil(false)
	f:Open()

	return f
end

 
 
 
 
local function partie(GAME, Machine, f, boucle)
	local p = { fini = false }

	if boucle and IsValid(Machine) then
		p.son = CreateSound(Machine, boucle)
		if p.son then p.son:Play() p.son:ChangeVolume(1, 1) end
	end

	function p.couper()
		if p.son and p.son:IsPlaying() then p.son:Stop() end
	end

	function p.finir(ok, jouee)
		if p.fini then return end
		p.fini = true
		p.couper()

		if jouee then
			if GAME.OnFinish then pcall(GAME.OnFinish, GAME, Machine, LocalPlayer(), ok) end

			net.Start(MRP_METHLAB.NET_REPONSE)
			net.WriteEntity(Machine)
			net.WriteString(GAME.GameID)
			net.WriteUInt(#jouee, 4)
			for _, v in ipairs(jouee) do net.WriteUInt(v, 4) end
			net.SendToServer()
		else
			zmlab2.MiniGame.Finish(GAME.GameID, Machine, ok)
		end
	end

	 
	function p.issue(ok, jouee, delai)
		p.resultat = ok
		p.finir(ok, jouee)
		surface.PlaySound(ok and "zmlab2/minigame_won.wav" or "zmlab2/minigame_lost.wav")

		timer.Simple(delai or 1, function() if IsValid(f) then f:Close() end end)
	end

	f.OnClose = function() p.finir(false) end
	f.OnRemove = function(self)
		p.finir(false)
		if IsValid(self.m_backdrop) then self.m_backdrop:Remove() end
	end

	return p
end

 
local function dessinerIssue(p, w, h)
	if p.resultat == nil then return end

	local ok = p.resultat
	local col = ok and MRP.Color.Success or MRP.Color.Danger

	Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Alpha(MRP.Color.Base, 235))
	MRP.Icon(ok and "success" or "error", w / 2 - MRP.S(22), h / 2 - MRP.S(52), MRP.S(44), col)
	Draw.Text(ok and zmlab2.language["Won"] or zmlab2.language["Lost"], MRP.Font.H2, w / 2, h / 2 + MRP.S(16), col,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function difficulte(Machine)
	return IsValid(Machine) and Machine.GetMethType and zmlab2.Meth.GetDifficulty(Machine:GetMethType()) or 1
end

 
 
 

local function memorize(self, Machine)
	local L = zmlab2.language
	local f = fenetre("Incident : séquence", "Retenez les boutons qui s'allument, puis rejouez-les", 620, 360)
	local p = partie(self, Machine, f, "zmlab2_minigame_loop")

	local COULEURS = { MRP.Color.Primary, MRP.Color.Info, MRP.Color.Success }
	local t0 = CurTime()
	local phase = "attente"       
	local idx, prochain = 1, 0
	local jouee = {}
	local flash = {}

	local function allumer(id)
		flash[id] = CurTime() + 0.5
		surface.PlaySound(("zmlab2/minigame_filter_button0%d.wav"):format(id))
	end

	local zone = vgui.Create("Panel", f.Body)
	zone:Dock(FILL)

	local bandeau = vgui.Create("Panel", zone)
	bandeau:Dock(TOP)
	bandeau:SetTall(MRP.S(44))
	bandeau.Paint = function(_, w, h)
		local seq = sequence(Machine, "memorize")
		local txt

		if phase == "attente" then
			txt = seq and (L["Remember"] .. " dans " .. math.max(0, math.ceil(3 - (CurTime() - t0))) .. " s")
				or "Préparation"
		elseif phase == "apercu" then
			txt = L["Remember"]
		else
			txt = L["Repeat"] .. " : " .. #jouee .. " sur " .. #(seq or {})
		end

		Draw.Text(txt, MRP.Font.H3, w / 2, h / 2, MRP.Color.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local rang = vgui.Create("Panel", zone)
	rang:Dock(FILL)
	rang:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)

	for id = 1, 3 do
		local b = vgui.Create("DButton", rang)
		b:SetText("")
		b.Paint = function(s, w, h)
			local r = MRP.S(MRP.Radius.XL)
			local allume = (flash[id] or 0) > CurTime()
			local col = COULEURS[id]

			Draw.RoundedBox(0, 0, w, h, r, allume and col or MRP.Alpha(col, phase == "saisie" and (s:IsHovered() and 90 or 55) or 30))
			Draw.Outline(0, 0, w, h, r, MRP.S(allume and MRP.Stroke.Medium or MRP.Stroke.Hair),
				allume and MRP.Color.Text or MRP.Color.Border)
		end
		b.DoClick = function()
			if phase ~= "saisie" or p.fini or p.resultat ~= nil then return end

			local seq = sequence(Machine, "memorize")
			allumer(id)
			jouee[#jouee + 1] = id

			if seq[#jouee] ~= id then
				p.issue(false, jouee, 1.25)
			elseif #jouee >= #seq then
				 
				 
				p.resultat = true
				surface.PlaySound("zmlab2/minigame_won.wav")
				timer.Simple(1.25, function()
					p.finir(true, jouee)
					if IsValid(f) then f:Close() end
				end)
			end
		end
		rang["b" .. id] = b
	end

	rang.PerformLayout = function(s, w, h)
		local gap = MRP.S(MRP.Space.MD)
		local bw = (w - gap * 2) / 3
		for id = 1, 3 do
			s["b" .. id]:SetPos((id - 1) * (bw + gap), 0)
			s["b" .. id]:SetSize(bw, h)
		end
	end

	zone.PaintOver = function(_, w, h) dessinerIssue(p, w, h) end

	zone.Think = function()
		if not IsValid(Machine) then p.finir(false) f:Close() return end

		local seq = sequence(Machine, "memorize")
		if not seq or p.fini then return end

		if phase == "attente" and CurTime() - t0 >= 3 then
			 
			phase, idx, prochain = "apercu", 1, CurTime() + 1
		elseif phase == "apercu" and CurTime() >= prochain then
			if idx > #seq then
				phase = "saisie"
			else
				allumer(seq[idx])
				idx = idx + 1
				prochain = CurTime() + 1
			end
		end
	end
end

 
 
 

local SYMBOLES = {}
for i = 1, 10 do SYMBOLES[i] = ("zerochain/zmlab2/ui/callback_symbols/symbol%02d.png"):format(i) end

local function callback(self, Machine)
	local f = fenetre("Incident : rappel", "Cliquez les cinq symboles dans l'ordre, avant la fin du temps", 760, 600)
	local p = partie(self, Machine, f)

	local duree = Lerp(difficulte(Machine) / 10, 30, 30 * 0.3)
	local fin
	local etape = 1

	local zone = vgui.Create("Panel", f.Body)
	zone:Dock(FILL)

	local cibles = vgui.Create("Panel", zone)
	cibles:Dock(TOP)
	cibles:SetTall(MRP.S(110))
	cibles.Paint = function(_, w, h)
		local seq = sequence(Machine, "callback")
		if not seq then
			Draw.Text("Préparation", MRP.Font.H3, w / 2, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end

		local s = math.min(h - MRP.S(16), (w - MRP.S(MRP.Space.SM) * 4) / 5)
		local x0 = (w - (s * 5 + MRP.S(MRP.Space.SM) * 4)) / 2

		for i, v in ipairs(seq) do
			local x = x0 + (i - 1) * (s + MRP.S(MRP.Space.SM))
			local fait, courant = i < etape, i == etape

			Draw.RoundedBox(x, 0, s, s, MRP.S(MRP.Radius.LG), courant and MRP.Color.SurfaceHover or MRP.Color.Surface)
			Draw.Outline(x, 0, s, s, MRP.S(MRP.Radius.LG), MRP.S(courant and MRP.Stroke.Thin or MRP.Stroke.Hair),
				courant and MRP.Color.Primary or MRP.Color.Border)
			Draw.Image(SYMBOLES[v], x + s * 0.15, s * 0.15, s * 0.7, s * 0.7,
				fait and MRP.Color.Success or courant and MRP.Color.Text or MRP.Color.TextMuted)
		end

		 
		local frac = fin and math.Clamp((fin - CurTime()) / duree, 0, 1) or 1
		local bw = w
		Draw.RoundedBox(0, h - MRP.S(8), bw, MRP.S(6), MRP.S(3), MRP.Color.ControlBg)
		if frac > 0 then
			Draw.Clip(0, h - MRP.S(8), bw, MRP.S(6), MRP.S(3), Draw.GradientBox, 0, h - MRP.S(8),
				math.max(MRP.S(6), bw * frac), MRP.S(6), MRP.Grad.Brand, 0)
		end
	end

	local grille = vgui.Create("MRPGrid", zone)
	grille:Dock(FILL)
	grille:DockMargin(0, MRP.S(MRP.Space.LG), 0, 0)
	grille:SetColumns(5)
	grille:SetGap(MRP.Space.SM)

	local ordre = {}
	for i = 1, 10 do ordre[i] = i end
	table.Shuffle(ordre)

	for _, id in ipairs(ordre) do
		local b = grille:Add("DButton")
		b:SetText("")
		b:SetTall(MRP.S(120))
		b.Paint = function(s, w, h)
			local r = MRP.S(MRP.Radius.LG)
			Draw.RoundedBox(0, 0, w, h, r, s:IsHovered() and MRP.Color.SurfaceHover or MRP.Color.Surface)
			Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), s:IsHovered() and MRP.Color.Primary or MRP.Color.Border)
			local t = math.min(w, h) * 0.7
			Draw.Image(SYMBOLES[id], (w - t) / 2, (h - t) / 2, t, t, s:IsHovered() and MRP.Color.Primary or MRP.Color.Text)
		end
		b.DoClick = function()
			local seq = sequence(Machine, "callback")
			if not seq or p.fini then return end

			MRP.Play("Click")

			 
			if id == seq[etape] then
				etape = etape + 1
				if etape > #seq then p.issue(true, seq, 0.8) end
			end
		end
	end

	zone.PaintOver = function(_, w, h) dessinerIssue(p, w, h) end

	zone.Think = function()
		if not IsValid(Machine) then p.finir(false) f:Close() return end
		if p.fini then return end

		 
		if not fin and sequence(Machine, "callback") then fin = CurTime() + duree end
		if fin and CurTime() >= fin then p.issue(false, nil, 1) end
	end
end

 
 
 

local function quicktime(self, Machine)
	local f = fenetre("Incident : réflexe", zmlab2.language["SPACE"] .. " quand le curseur est dans la zone", 620, 250)
	local p = partie(self, Machine, f, "zmlab2_errorgame_loop")

	 
	local diff = 1
	if IsValid(Machine) and Machine.GetMethType then
		local d = zmlab2.config.MethTypes[Machine:GetMethType()]
		diff = d and d.difficulty or 1
	end

	local game_time = 1.5
	local safe_pos = math.random(4, 8) / 10
	local safe_size = 1 - diff / 10
	local safe_mul = 0.1 + 0.1 * safe_size
	local safe_start = game_time * safe_pos
	local safe_end = safe_start + game_time * safe_mul
	local t0 = CurTime()

	local zone = vgui.Create("Panel", f.Body)
	zone:Dock(FILL)
	zone.Paint = function(_, w, h)
		local bh = MRP.S(44)
		local y = (h - bh) / 2
		local r = MRP.S(MRP.Radius.MD)
		local ecoule = math.Clamp((p.fin or CurTime()) - t0, 0, game_time)

		Draw.RoundedBox(0, y, w, bh, r, MRP.Alpha(MRP.Color.Danger, 50))
		Draw.RoundedBox(w * safe_start / game_time, y, w * safe_mul, bh, r, MRP.Alpha(MRP.Color.Success, 170))

		 
		local cx = w * ecoule / game_time
		Draw.GradientRounded(cx - MRP.S(4), y - MRP.S(8), MRP.S(8), bh + MRP.S(16), MRP.S(4), MRP.Grad.Brand)
	end
	zone.PaintOver = function(_, w, h) dessinerIssue(p, w, h) end

	zone.Think = function()
		if not IsValid(Machine) then p.finir(false) f:Close() return end
		if p.fini then return end

		local t = CurTime() - t0

		if input.IsKeyDown(KEY_SPACE) or t > game_time then
			p.fin = CurTime()
			p.issue(t >= safe_start and t < safe_end, nil, 0.8)
		end
	end
end

 
 
 

local function hoseon(self, Machine)
	local L = zmlab2.language
	local f = fenetre("Raccorder l'aspiration", L["SPACE"] .. " quand le tuyau est au-dessus du raccord", 560, 520)
	local p = partie(self, Machine, f, "zmlab2_minigame_loop")

	 
	local marge = 0.2
	if IsValid(Machine) and Machine:GetClass() == "zmlab2_machine_mixer" then
		marge = marge + 0.2 * ((10 - difficulte(Machine)) / 10)
	end

	local posX, chute, depart = 0, nil, CurTime()

	local zone = vgui.Create("Panel", f.Body)
	zone:Dock(FILL)
	zone.Paint = function(_, w, h)
		local piste = w * 0.8
		local x0 = (w - piste) / 2
		local r = MRP.S(MRP.Radius.MD)

		 
		local ry = h - MRP.S(70)
		local zw = piste * marge
		Draw.RoundedBox(w / 2 - zw, ry, zw * 2, MRP.S(16), r, MRP.Alpha(MRP.Color.Success, 170))
		Draw.RoundedBox(x0, ry + MRP.S(20), piste, MRP.S(4), MRP.S(2), MRP.Color.ControlBg)

		 
		local k = chute and math.Clamp((CurTime() - chute) / 0.5, 0, 1) or 0
		k = math.EaseInOut(k, 1, 0)
		local ty = Lerp(k, MRP.S(20), ry - MRP.S(150))
		local tx = w / 2 + posX * piste / 2

		Draw.GradientRounded(tx - MRP.S(14), ty, MRP.S(28), MRP.S(150), MRP.S(MRP.Radius.SM), MRP.Grad.Brand)
		MRP.Icon("arrowdown", tx - MRP.S(12), ty + MRP.S(150) - MRP.S(30), MRP.S(24), MRP.Color.TextOnBrand)

		if not chute then
			Draw.Text(L["SPACE"], MRP.Font.H3, w / 2, h - MRP.S(24), MRP.Color.TextSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	zone.PaintOver = function(_, w, h)
		if p.resultat == nil then return end
		local ok = p.resultat
		Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Alpha(MRP.Color.Base, 235))
		Draw.Text(ok and L["Connected"] or L["Missed"], MRP.Font.H1, w / 2, h / 2, ok and MRP.Color.Success or MRP.Color.Danger,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	zone.Think = function()
		if not IsValid(Machine) then p.finir(false) f:Close() return end
		if p.fini or p.resultat ~= nil then return end

		if not chute then
			posX = math.sin((CurTime() - depart) * 2)

			if input.IsKeyDown(KEY_SPACE) then
				chute = CurTime()
				p.couper()
				surface.PlaySound("zmlab2/minigame_hit.wav")
			end
		elseif CurTime() - chute >= 0.5 then
			local ok = math.abs(posX) < marge
			if ok then posX = 0 end

			 
			p.resultat = ok
			surface.PlaySound(ok and "zmlab2/minigame_won.wav" or "zmlab2/minigame_lost.wav")
			timer.Simple(1.25, function()
				p.finir(ok)
				if IsValid(f) then f:Close() end
			end)
		end
	end
end

 
 
 

function MRP_METHLAB.PoserMinijeux()
	local List = zmlab2.MiniGame.List
	local R = MRP_METHLAB.Remplacer

	R("Interface_memorize", List.memorize, "Interface", memorize)
	R("Interface_callback", List.callback, "Interface", callback)
	R("Interface_quicktime", List.quicktime, "Interface", quicktime)
	if List.hoseon then R("Interface_hoseon", List.hoseon, "Interface", hoseon) end

	MRP_METHLAB.R[MRP_METHLAB.NET_PARTIE] = recevoirPartie
	net.Receive(MRP_METHLAB.NET_PARTIE, recevoirPartie)
end

