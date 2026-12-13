-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/cl_hud.lua












local P = MRP_Police

local function hidden()
	return not MRP.Draw or (MRP.Overlay and MRP.Overlay.Active())
end







local function SH(n) return MRP.SH(n) end

local function sticker() return MRP.Sticker and MRP.Sticker.Key and MRP.Sticker end

 
local function screen(fn, ...)
	if MRP.Draw.Screen then return MRP.Draw.Screen(fn, ...) end
	return fn(...)
end

 
local function stickerPill(St, text, y, icon, tone, col, key)
	local font = MRP.Font.HudStrong
	local tw, th = MRP.TextSize(text, font)
	local d = icon and math.max(th, SH(24)) or 0
	local gap = icon and SH(8) or 0
	local w = d + gap + tw
	local h = math.max(th, d)
	local x = (ScrW() - w) / 2
	local cy = y + h / 2

	local age = key and St.Since(key) or 99
	local pushed = St.Push(ScrW() / 2, cy, 1 + 0.25 * St.Bounce(age, 0.35),
		age < 0.45 and 8 * math.sin(age * 32) * (1 - age / 0.45) or 0)

	if icon then St.Icon(icon, x + d / 2, cy, d, tone or MRP.Color.OverlayBg) end

	St.Text(text, font, x + d + gap, cy, tone and MRP.Color.OverlayText or (col or MRP.Color.OverlayText),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	St.Pop(pushed)

	return h
end

 
 
 
 
 
local function pill(text, y, icon, tone, col, key)
	local St = sticker()
	if St then return stickerPill(St, text, y, icon, tone, col, key) end

	surface.SetFont(MRP.Font.HudStrong)

	local tw, th = surface.GetTextSize(text)
	local padX, padY = MRP.SH(MRP.Space.SM), MRP.SH(MRP.Space.XS)
	local iconSize = icon and MRP.SH(13) or 0
	local gap = icon and MRP.SH(MRP.Space.XS) or 0
	local w, h = tw + iconSize + gap + padX * 2, math.max(th, iconSize) + padY * 2
	local x = (ScrW() - w) / 2

	col = tone or col or MRP.Color.OverlayText

	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.OverlayBg)

	if tone then
		MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Alpha(tone, 40))
		MRP.Draw.Outline(x, y, w, h, h / 2, MRP.SH(MRP.Stroke.Hair), tone)
	else
		MRP.Draw.Outline(x, y, w, h, h / 2, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	end

	if icon then MRP.Icon(icon, x + padX, y + (h - iconSize) / 2, iconSize, col) end

	MRP.Draw.Text(text, MRP.Font.HudStrong, x + padX + iconSize + gap, y + h / 2,
		col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	return h
end

 
local function stickerHints(St, list)
	local font, keyFont = MRP.Font.HudText, MRP.Font.HudStrong
	local gap, inner = SH(MRP.Space.MD), SH(MRP.Space.XS)
	local total = 0

	for i, h in ipairs(list) do
		h.kw = MRP.TextWidth(h[1], keyFont) + SH(6) * 2
		h.lw = MRP.TextWidth(h[2], font)
		total = total + h.kw + inner + h.lw + (i > 1 and gap or 0)
	end

	local cx = (ScrW() - total) / 2
	local cy = ScrH() - SH(111) - SH(12)

	for i, hnt in ipairs(list) do
		if i > 1 then cx = cx + gap end

		St.Key(hnt[1], cx, cy, false)
		cx = cx + hnt.kw + inner

		St.Text(hnt[2], font, cx, cy, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx + hnt.lw
	end
end

 
local function hints(list)
	local St = sticker()
	if St then return screen(stickerHints, St, list) end

	local font = MRP.Font.HudText
	local keyFont = MRP.Font.HudStrong
	local gap = MRP.SH(MRP.Space.MD)
	local inner = MRP.SH(MRP.Space.XS)

	surface.SetFont(keyFont)
	local _, th = surface.GetTextSize("M")

	local widths, total = {}, 0

	for i, h in ipairs(list) do
		surface.SetFont(keyFont)
		local kw = surface.GetTextSize(h[1])
		surface.SetFont(font)
		local lw = surface.GetTextSize(h[2])

		widths[i] = { kw, lw }
		total = total + kw + inner + lw + (i > 1 and gap or 0)
	end

	local padX, padY = MRP.SH(MRP.Space.SM), MRP.SH(MRP.Space.XS)
	local w, h = total + padX * 2, th + padY * 2
	local x, y = (ScrW() - w) / 2, ScrH() - h - MRP.SH(111)
	local r = MRP.SH(MRP.Radius.MD)

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayGlass)
	MRP.Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	local cx = x + padX

	for i, hnt in ipairs(list) do
		if i > 1 then cx = cx + gap end

		 
		MRP.Draw.Text(hnt[1], keyFont, cx, y + padY, MRP.Brand.Peach)
		cx = cx + widths[i][1] + inner

		MRP.Draw.Text(hnt[2], font, cx, y + h / 2, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		cx = cx + widths[i][2]
	end
end

 
 
P.Consignes = hints
P.Pastille = pill

 
 
 

 
 
local function aimed(ply, range)
	local tr = ply:GetEyeTrace()
	local ent = tr.Entity

	if IsValid(ent) and ent:IsPlayer() and tr.HitPos:DistToSqr(tr.StartPos) <= range * range then
		return ent
	end
end

 
local cuffRing

function P.DrawCuffTool(wep)
	if hidden() then return end

	local ply = LocalPlayer()

	local busy = wep:EnCours()

	if MRP.HoldRing then
		cuffRing = cuffRing or MRP.HoldRing.New()
		MRP.HoldRing.Paint(cuffRing, busy, wep:GetDebut(), wep:GetFin(), "Menottage", { key = false })
	end

	if busy then return end

	local range = P.CuffRange() * 1.5
	local target = aimed(ply, range)
	local tr = ply:GetEyeTrace()
	local veh = tr.HitPos:DistToSqr(tr.StartPos) <= 160 * 160 and P.VehiculeDe(tr.Entity) or nil

	if IsValid(P.EscorteParAgent(ply)) then
		hints({ { MRP.Keys.Bind("+reload"), veh and "Installer dans le véhicule" or "Lâcher le suspect" } })
	elseif veh then
		hints({ { MRP.Keys.Bind("+reload"), "Sortir un suspect du véhicule" } })
	elseif IsValid(target) and P.EstMenotte(target) then
		hints({ { "Clic droit", "Actions" }, { MRP.Keys.Bind("+reload"), "Escorter" } })
	elseif IsValid(target) then
		hints({ { "Clic gauche", "Menotter" }, { "Clic droit", "Verbaliser, contrôler" } })
	end
end

 
 
 

 
 
local FRISK = P.Action.Frisk or 6
local SEIZE = P.Action.Seize or 7

local FINE_FREE = P.Action.FineFree or 8

local function send(action, arg)
	net.Start("mrp_police.Action")
		net.WriteUInt(action, 4)
		if action == P.Action.Fine or action == SEIZE then net.WriteUInt(arg or 0, 8) end
	net.SendToServer()
end

 
 
local function sendLibre(target, montant, motif)
	net.Start("mrp_police.Action")
		net.WriteUInt(FINE_FREE, 4)
		net.WriteEntity(target)
		net.WriteUInt(math.Clamp(math.floor(tonumber(montant) or 0), 0, 4294967295), 32)
		MRP.Net.WriteString(motif, (P.MotifLibreMax or 80) * 4)
	net.SendToServer()
end

 
local function demanderLibre(target)
	if not IsValid(target) or not P.AmendeLibreBornes or not P.MotifLibre then return end

	local min, max = P.AmendeLibreBornes()

	MRP.Prompt("Contravention", "Le motif, en quelques mots.", function(texte)
		local motif, why = P.MotifLibre(texte)

		if not motif then return MRP.Notify(why, "warning") end

		MRP.Prompt("Contravention : " .. motif, ("Le montant, entre %s et %s."):format(MRP.Money(min), MRP.Money(max)),
			function(montant)
				if IsValid(target) then sendLibre(target, montant, motif) end
			end, { numeric = true, min = min, max = max, default = min, suffix = " $", confirmLabel = "Verbaliser" })
	end, { placeholder = "Ex. : refus d'obtempérer", confirmLabel = "Suivant" })
end

local function menuAt(items)
	MRP.Menu(items, ScrW() / 2 + MRP.S(24), ScrH() / 2)
end







net.Receive("mrp_police.Fouille", function()
	local permis = net.ReadBool()
	local n = net.ReadUInt(6)
	local items = {
		{ label = permis and "Permis de port d'arme : oui" or "Permis de port d'arme : non",
			icon = permis and "check" or "close", enabled = false },
		{ separator = true },
	}

	for i = 1, n do
		local name = MRP.Net.ReadString(64)
		local sac = net.ReadBool()
		local note = MRP.Net.ReadString(32)
		local seize = net.ReadBool()
		local where = sac and "dans son sac" or "sur lui"

		if seize then
			items[#items + 1] = { label = ("Saisir : %s (%s)"):format(name, where), icon = "weapon", variant = "danger",
				onClick = function() send(SEIZE, i) end }
		else
			items[#items + 1] = { label = ("%s (%s, %s)"):format(name, where, note ~= "" and note or "non saisissable"),
				icon = "weapon", enabled = false }
		end
	end

	if n == 0 then items[#items + 1] = { label = "Aucune arme sur lui", icon = "shield", enabled = false } end

	menuAt(items)
end)

 
 
local function menuContraventions(who, target)
	local items = {}

	if who then items[1] = { label = who, icon = "user", enabled = false } end

	 
	 
	local lock, speeding

	if MRP_Radar and MRP_Radar.ExcessFor then lock, speeding = MRP_Radar.ExcessFor(LocalPlayer(), target) end

	if lock then
		items[#items + 1] = { label = ("%s : %d km/h pour %d  (%s)"):format(speeding.label, lock.speed, lock.limit, MRP.Money(speeding.amende)),
			icon = "gauge", onClick = function() send(P.Action.Fine, speeding.id) end }
		items[#items + 1] = { separator = true }
	end

	for _, c in ipairs(P.Contraventions()) do
		items[#items + 1] = { label = ("%s  (%s)"):format(c.label, MRP.Money(c.amende)), icon = "license",
			onClick = function() send(P.Action.Fine, c.id) end }
	end

	local libre = IsValid(target) and P.AmendeLibre and P.AmendeLibre()

	if #P.Contraventions() == 0 and not libre then
		items[#items + 1] = { label = "Aucune contravention au code", icon = "info", enabled = false }
	end

	if libre then
		items[#items + 1] = { label = "Autre motif…", icon = "edit",
			onClick = function() timer.Simple(0, function() demanderLibre(target) end) end }
	end

	menuAt(items)
end

 
 
function P.OuvrirMenuSuspect()
	local ply = LocalPlayer()
	local target = aimed(ply, P.CuffRange() * 2)

	 
	 
	local extra = {}

	if not IsValid(target) then
		 
		 
		local tr = ply:GetEyeTrace()
		local veh = tr.HitPos:DistToSqr(tr.StartPos) <= 200 * 200 and P.VehiculeDe(tr.Entity) or nil

		if not veh then return end

		hook.Run("MRP_Police.MenuSuspect", extra, nil, false, veh)

		if #extra > 0 then menuAt(extra) end

		return
	end

	 
	if not P.EstMenotte(target) then
		hook.Run("MRP_Police.MenuSuspect", extra, target, false)

		if #extra == 0 then return menuContraventions(nil, target) end

		table.insert(extra, 1, { label = "Verbaliser", icon = "license",
			onClick = function() timer.Simple(0, function() menuContraventions(nil, target) end) end })

		return menuAt(extra)
	end

	hook.Run("MRP_Police.MenuSuspect", extra, target, true)

	local masked = target:GetNW2Bool("MRPHeistMasked", false)
	 
	 
	local armes = (not P.FouilleArmes or P.FouilleArmes()) and util.NetworkStringToID("mrp_police.Fouille") ~= 0
	local canSearch = armes or util.NetworkStringToID("mrp_inventory.SearchStart") ~= 0

	local items = {
		{ label = "Relever l'identité", icon = "user", onClick = function() send(P.Action.Identify) end },
		{ label = "Fouiller", icon = "search", enabled = canSearch, onClick = function()
			if armes then return send(FRISK) end

			net.Start("mrp_inventory.SearchStart")
			net.SendToServer()
		end },
		{ label = "Retirer le masque", icon = "eye", enabled = masked, onClick = function() send(P.Action.Unmask) end },
		{ label = P.EscorteDe(target) == ply and "Escorte en cours" or "Escorter", icon = "users",
			enabled = P.EscorteDe(target) == nil, onClick = function() send(P.Action.Escort) end },
		{ label = "Verbaliser", icon = "license", onClick = function() timer.Simple(0, function() menuContraventions(nil, target) end) end },
	}

	for _, item in ipairs(extra) do items[#items + 1] = item end

	items[#items + 1] = { separator = true }
	items[#items + 1] = { label = "Démenotter", icon = "unlock", variant = "danger",
		onClick = function() send(P.Action.Uncuff) end }

	menuAt(items)
end

 
 
 

 
 
 
local function carnetCible(ply)
	local target = aimed(ply, P.CuffRange() * 2)

	if IsValid(target) then return target end

	local tr = ply:GetEyeTrace()

	if tr.HitPos:DistToSqr(tr.StartPos) > 250 * 250 then return nil end

	local veh = P.VehiculeDe(tr.Entity)

	 
	local driver = IsValid(veh) and veh.GetDriver and veh:GetDriver()

	if IsValid(driver) and driver:IsPlayer() then return driver end

	 
	 
	if IsValid(veh) and P.PVVoiture and P.PVVoiture() then return veh end
end

local function nomCible(target)
	if target:IsPlayer() then return target:Nick() end

	return "Voiture garée : sur le pare-brise"
end

function P.OuvrirCarnet()
	local target = carnetCible(LocalPlayer())

	if not IsValid(target) then
		surface.PlaySound("buttons/button10.wav")
		return
	end

	menuContraventions(nomCible(target), target)
end

function P.DrawCarnet()
	if hidden() then return end

	local target = carnetCible(LocalPlayer())

	if IsValid(target) then
		local lock = MRP_Radar and MRP_Radar.ExcessFor and MRP_Radar.ExcessFor(LocalPlayer(), target)

		if lock then
			hints({ { "Clic gauche", ("Verbaliser %s : %d km/h pour %d"):format(target:Nick(), lock.speed, lock.limit) } })
			return
		end

		if not target:IsPlayer() then
			hints({ { "Clic gauche", "Laisser une contravention sur le pare-brise" } })
			return
		end

		hints({ { "Clic gauche", "Verbaliser " .. target:Nick() } })
	else
		hints({ { "Clic gauche", "Visez une personne, un conducteur ou une voiture garée" } })
	end
end

 
 
 

 
local K_DETENU, K_MENOTTE, K_ESCORTE = "police.detenu", "police.menotte", "police.escorte"
local was = {}

local function rise(key, on)
	if on and not was[key] and MRP.Sticker then MRP.Sticker.Mark(key) end
	was[key] = on
end

local function paintCuffed()
	local ply = LocalPlayer()

	if not IsValid(ply) or hidden() then return end

	 
	local fin = ply:GetNW2Float(P.NW.Fin or "MRPPol.FinPeine", 0)
	local detenu = fin > 0 and ply.isArrested and ply:isArrested() or false

	rise(K_DETENU, detenu)

	if detenu then
		pill(("DÉTENU  %s"):format(MRP.Clock(math.max(0, math.ceil(fin - CurTime())))), MRP.SH(MRP.Space.MD), "lock",
			MRP.Color.Danger, nil, K_DETENU)

		return
	end

	local menotte = P.EstMenotte(ply) and true or false
	rise(K_MENOTTE, menotte)

	if not menotte then
		rise(K_ESCORTE, false)
		return
	end

	local y = MRP.SH(MRP.Space.MD)
	local h = pill("MENOTTÉ", y, "lock", MRP.Color.Danger, nil, K_MENOTTE)

	local escorte = P.EscorteDe(ply) and true or false
	rise(K_ESCORTE, escorte)

	if escorte then
		pill("Un agent vous escorte", y + h + MRP.SH(MRP.Space.XS), "shield", nil, MRP.Color.OverlaySoft, K_ESCORTE)
	end
end

hook.Add("HUDPaint", "MRP_Police.Cuffed", function() screen(paintCuffed) end)

 
 
 
 
 
 

local AVIS = {
	[1] = { title = "Avis de recherche", kind = "warning", icon = "search" },
	[2] = { title = "Avis levé", kind = "info", icon = "check" },
	[3] = { title = "Mandat de perquisition", kind = "warning", icon = "shield" },
}

net.Receive("mrp_police.Avis", function()
	local def = AVIS[net.ReadUInt(2)]
	local nom, motif = net.ReadString(), net.ReadString()

	if not def or nom == "" then return end

	local text

	if def.kind == "info" then
		text = ("%s n'est plus recherché."):format(nom)
	elseif motif ~= "" then
		text = ("%s - %s"):format(nom, motif)
	else
		text = nom
	end

	MRP.Notify({ title = def.title, text = text, kind = def.kind, icon = def.icon, life = 8 })
end)

 
 
 
 
 
 
 
 
 

local amendeFenetre

local function repondreAmende(id, paye)
	net.Start("mrp_police.ContraventionReponse")
		net.WriteUInt(id, 32)
		net.WriteBool(paye)
	net.SendToServer()
end

net.Receive("mrp_police.Contravention", function()
	local id = net.ReadUInt(32)

	if not net.ReadBool() then
		if IsValid(amendeFenetre) and amendeFenetre.mrpAmende == id then amendeFenetre:Close() end
		return
	end

	local motif = MRP.Net.ReadString(120)
	local amende = net.ReadUInt(32)
	local peut = net.ReadBool()
	local manque = net.ReadUInt(32)
	local delai = net.ReadUInt(16)
	local pv = net.ReadBool()

	if IsValid(amendeFenetre) then amendeFenetre:Close() end

	local texte = ("Motif : %s.\nMontant : %s, pris sur le portefeuille puis le compte en banque."):format(motif, MRP.Money(amende))

	if pv then texte = "Une contravention vous attendait sur le pare-brise.\n\n" .. texte end

	if peut then
		texte = texte .. ("\n\nSans réponse dans %d s, elle sera notée impayée à votre casier."):format(delai)
	else
		texte = texte .. ("\n\nIl vous manque %s pour la payer : elle sera notée impayée à votre casier."):format(MRP.Money(manque))
	end

	amendeFenetre = MRP.Confirm("Contravention", texte, function()
		repondreAmende(id, true)
	end, {
		confirmLabel = peut and ("Payer " .. MRP.Money(amende)) or "Je ne peux pas payer",
		cancelLabel = "Refuser",
		onCancel = function() repondreAmende(id, false) end,
	})

	if IsValid(amendeFenetre) then amendeFenetre.mrpAmende = id end
end)

 
 
 
 
 
 
 
 

local PORTEE_PORTE = 160

local function porteOccupee(ply)
	local tr = ply:GetEyeTrace()
	local door = tr.Entity

	if not IsValid(door) or not door.isDoor or not door:isDoor() then return false end
	if tr.HitPos:DistToSqr(ply:GetShootPos()) > PORTEE_PORTE * PORTEE_PORTE then return false end

	local Pr = MRP_Property
	local etat = Pr and Pr.OfDoor and Pr.OfDoor(door)

	if etat then return etat.o == true end

	return door.isKeysOwned and door:isKeysOwned() or false
end

local function provideMandat()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_police.mandat_porte", {
		label = "Mandat",
		icon = "search",
		order = 30,
		canSee = function(ply) return P.MandatsActifs() and P.EstAgent(ply) and porteOccupee(ply) end,
		run = function()
			MRP.Prompt("Mandat de perquisition", "Pour entrer dans cette propriété. Un gradé l'accorde, ou vous-même si vous le pouvez.",
				function(motif)
					net.Start("mrp_police.MandatPorte")
						MRP.Net.WriteString(string.sub(motif or "", 1, 80), 80)
					net.SendToServer()
				end, { placeholder = "Motif" })
		end,
	})
end

hook.Add("Initialize", "MRP_Police.MandatPorte", function() timer.Simple(0, provideMandat) end)
if MRP_Context and MRP_Context.Provide then provideMandat() end

