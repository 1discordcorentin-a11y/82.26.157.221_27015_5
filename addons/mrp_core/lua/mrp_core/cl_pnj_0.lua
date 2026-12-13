-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_pnj.lua
































local P = MRP.PNJ

P.Suivis = P.Suivis or setmetatable({}, { __mode = "k" })
local suivis = P.Suivis

local HEAD = "ValveBiped.Bip01_Head1"
local MAX_ACTIFS = 4
local CHOIX = 0.25           
local LACET, TANGAGE = 60, 25
local BOUCHE = { "jaw_drop", "left_part", "right_part", "left_mouth_drop", "right_mouth_drop" }

local voixVar = CreateClientConVar("mrp_pnj_voix", "1", true, false, "Voix des PNJ", 0, 1)
local volVar = CreateClientConVar("mrp_pnj_voix_volume", "0.8", true, false, "Volume de la voix des PNJ (0 à 1)", 0, 1)

local function adopter(ent)
	if P.Est(ent) then suivis[ent] = true end
end

hook.Add("OnEntityCreated", "MRP.PNJ", function(ent)
	timer.Simple(0, function() adopter(ent) end)
end)

 
 
 

local actifs = {}        
local prochainChoix = 0









P.Niveau = 0        

function P.Appliquer(ent)
	local st = ent.mrpPnjCl
	if not st then return end
	ent:SetPoseParameter("head_yaw", st.lacet)
	ent:SetPoseParameter("head_pitch", st.tangage)
	if st.cligneId then ent:SetFlexWeight(st.cligneId, st.cligneW or 0) end
	if P.Parle == ent or st.boucheW then
		local w = P.Parle == ent and P.Niveau or 0
		for _, id in ipairs(st.bouche) do ent:SetFlexWeight(id, w) end
		st.boucheW = w > 0.001 or nil
	end
	ent:InvalidateBoneCache()
end

 
function P.Brancher(ent)
	if ent.mrpPnjRO then return end
	ent.mrpPnjRO = true
	local avant = ent.RenderOverride
	 
	 
	ent.RenderOverride = function(self, flags)
		P.Appliquer(self)
		if avant then return avant(self, flags) end
		if self.Draw then return self:Draw(flags) end
		self:DrawModel(flags)
	end
end

local function etat(ent)
	local st = ent.mrpPnjCl
	if st then
		if not ent.mrpPnjRO then P.Brancher(ent) end
		return st
	end

	st = { lacet = 0, tangage = 0, cligne = RealTime() + math.Rand(1, 4) }
	st.os = ent:LookupBone(HEAD)
	st.cligneId = ent:GetFlexIDByName("blink")
	st.bouche = {}
	for _, n in ipairs(BOUCHE) do
		local id = ent:GetFlexIDByName(n)
		if id then st.bouche[#st.bouche + 1] = id end
	end
	ent.mrpPnjCl = st
	P.Brancher(ent)
	return st
end

local function choisir(lp)
	local eye = lp:EyePos()
	local dir = lp:GetAimVector()
	local portee = P.Reglage("regard_portee", 250)
	local loin = (portee * 1.5) ^ 2

	local cands = {}
	for ent in pairs(suivis) do
		if IsValid(ent) and not ent:IsDormant() and not P.Absent(ent) then
			local pos = ent:GetPos()
			local d2 = pos:DistToSqr(eye)
			if d2 < loin then
				local v = pos - eye
				v:Normalize()
				 
				if v:Dot(dir) > 0.2 or d2 < 80 * 80 then
					cands[#cands + 1] = { ent, d2 }
				end
			end
		elseif not IsValid(ent) then
			suivis[ent] = nil
		end
	end
	table.sort(cands, function(a, b) return a[2] < b[2] end)

	local garde = {}
	local nouveaux = {}
	for i = 1, math.min(MAX_ACTIFS, #cands) do
		local ent = cands[i][1]
		garde[ent] = true
		nouveaux[#nouveaux + 1] = ent
		local st = etat(ent)
		 
		st.tete = st.os and ent:GetBonePosition(st.os) or (ent:GetPos() + Vector(0, 0, 64))
		st.vise = true
	end

	 
	for _, ent in ipairs(actifs) do
		if IsValid(ent) and not garde[ent] then
			local st = ent.mrpPnjCl
			if st and (math.abs(st.lacet) > 0.5 or math.abs(st.tangage) > 0.5 or P.Parle == ent) then
				st.vise = false
				nouveaux[#nouveaux + 1] = ent
			end
		end
	end

	actifs = nouveaux
end

 
 
 

 
 
 
P.VoixURL = "https://modernlyrp.fr/pnj/voix/1/"

 
 
local TIMBRES = { "h1", "h2", "f1", "f2" }

 
P.Phrases = {}
local function lot(cat, groupe, nums)
	local t = {}
	for _, tb in ipairs(TIMBRES) do
		local l = {}
		for _, n in ipairs(nums) do l[#l + 1] = ("%s_%02d_%s.mp3"):format(groupe, n, tb) end
		t[tb] = l
	end
	P.Phrases[cat] = t
end

lot("accueil", "accueil", { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 16 })
lot("rebonjour", "accueil", { 15 })
 
 
lot("salut", "accueil", { 4, 8, 10, 11, 12 })    
lot("salut_garde", "accueil", { 14 })            
lot("ouverture", "accueil", { 5, 6, 9, 16 })     
lot("merci", "merci", { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 })
lot("refus_argent", "refus", { 1, 2, 3, 4 })
lot("refus", "refus", { 5, 6, 8, 9, 10 })
lot("ferme", "refus", { 7 })
lot("aurevoir", "aurevoir", { 1, 2, 3, 4, 5, 6 })

 
local METIERS = {
	police = { 1, 2 }, service = { 3 }, banque = { 4, 5 }, mairie = { 5, 6 },
	armurerie = { 7 }, contrebandier = { 8, 9 }, receleur = { 8, 10, 11 }, fentanyl = { 9, 10 },
	concession = { 12, 13 }, garage = { 14, 3 }, tuning = { 15 }, soins = { 16 },
	epicerie = { 17, 30 }, vetements = { 18 }, chirurgie = { 19 }, coach = { 20 },
	personnage = { 21 }, bucheron = { 22 }, chasse = { 23 }, mineur = { 23 }, criee = { 24 },
	antiquaire = { 25 }, cascadeur = { 26 }, casino = { 27, 28 }, bijouterie = { 29 },
}
 
 
 
local SALUE = {}
for _, n in ipairs({ 2, 3, 4, 5, 6, 7, 12, 13, 14, 16, 17, 18, 19, 27, 28, 29, 30 }) do SALUE[n] = true end

for fam, nums in pairs(METIERS) do
	lot("m_" .. fam, "metiers", nums)
	local s, o = {}, {}
	for _, n in ipairs(nums) do
		if SALUE[n] then s[#s + 1] = n else o[#o + 1] = n end
	end
	if #s > 0 then lot("ms_" .. fam, "metiers", s) end
	if #o > 0 then lot("mo_" .. fam, "metiers", o) end
end

local PAR_VENDEUR = {
	police_accueil = "police", police_greffe = "police", concession_service = "service",
	service_garage = "garage", gunshop = "armurerie", heist_fence = "receleur", receleur = "receleur",
	concession_fence = "receleur", concession = "concession", tuning = "tuning",
	medic_soigneur = "soins", clothes = "vetements", style_chirurgien = "chirurgie",
	style_coach = "coach", characters = "personnage", mairie_guichet = "mairie",
}
local PAR_CLASSE = {
	mrp_armory = "service", mrp_bank_counter = "banque", mrp_bank_depot = "service",
	mrp_delits_receleur = "receleur", mrp_fentanyl_npc = "fentanyl", mrp_npc_store = "epicerie",
	mrp_bucheron_acheteur = "bucheron", mrp_chasse_comptoir = "chasse", mrp_miner_negociant = "mineur",
	mrp_peche_criee = "criee", mrp_tresors_antiquaire = "antiquaire", mrp_cascadeur_assureur = "cascadeur",
	mrp_casino_cashier = "casino", mrp_jewelry_clerk = "bijouterie",
}

 
function P.Famille(ent)
	if isstring(ent.MRPPnjFamille) then return ent.MRPPnjFamille end
	if ent.GetVendorType then
		local typ = ent:GetVendorType()
		if typ == "gunshop" and ent.GetVendorTitle
			and string.find(string.lower(ent:GetVendorTitle() or ""), "contreband", 1, true) then
			return "contrebandier"
		end
		return PAR_VENDEUR[typ]
	end
	return PAR_CLASSE[ent:GetClass()]
end

local canal           
local jeton = 0       
local derniere = {}   
local repos = setmetatable({}, { __mode = "k" })     
local accueilli = setmetatable({}, { __mode = "k" })  
local salue = setmetatable({}, { __mode = "k" })      
local enCharge        
local suite           

 
function P.Genre(ent)
	if P.GenreDe then return P.GenreDe(ent) end
	return "h"
end

 
 
function P.Timbre(ent)
	 
	 
	local impose = ent.GetNW2String and ent:GetNW2String("mrp_pnj_timbre", "") or ""
	if impose ~= "" then return impose end

	local p = ent:GetPos()
	local n = math.floor(math.abs(p.x) / 16) + math.floor(math.abs(p.y) / 16)
	return P.Genre(ent) .. tostring(1 + n % 2)
end

local function arreter()
	if IsValid(canal) then canal:Stop() end
	canal = nil
end

 
 
function P.Jouer(ent, url)
	if not IsValid(ent) or not isstring(url) then return end
	jeton = jeton + 1
	local mien = jeton
	enCharge = ent
	sound.PlayURL(url, "3d noplay noblock", function(ch)
		if mien == jeton then enCharge = nil end
		if not IsValid(ch) then return end
		if mien ~= jeton or not IsValid(ent) then ch:Stop() return end
		arreter()
		local st = etat(ent)
		ch:SetPos(st.tete or ent:GetPos() + Vector(0, 0, 64))
		ch:Set3DFadeDistance(160, 0)
		ch:SetVolume(math.Clamp(volVar:GetFloat(), 0, 1))
		ch:Play()
		canal = ch
		P.Parle = ent
		P.Niveau = 0
	end)
end

local function tirer(cat, timbre)
	local liste = P.Phrases[cat] and P.Phrases[cat][timbre]
	if not liste or #liste == 0 then return nil end
	local cle = cat .. timbre
	local f = liste[math.random(#liste)]
	for _ = 1, 4 do
		if #liste < 2 or f ~= derniere[cle] then break end
		f = liste[math.random(#liste)]
	end
	derniere[cle] = f
	return f
end

 
function P.ParleEncore(ent)
	if enCharge == ent then return true end
	return P.Parle == ent and IsValid(canal) and canal:GetState() ~= GMOD_CHANNEL_STOPPED
end

 
local function duMetier(ent, prefixe)
	local fam = P.Famille(ent)
	if fam and P.Phrases[prefixe .. fam] and math.random() < 0.5 then return prefixe .. fam end
end

 
local function accueil(ent, now, prefixe)
	local avant = accueilli[ent]
	accueilli[ent] = now
	if avant and now - avant < 600 and not ent.mrpPnjRebonjour then
		ent.mrpPnjRebonjour = true
		return "rebonjour"
	end
	if not avant or now - avant >= 600 then ent.mrpPnjRebonjour = nil end
	return duMetier(ent, prefixe)
end

 
 
 
 
 
function P.Dire(ent, categorie)
	if not P.Est(ent) or P.Absent(ent) or not voixVar:GetBool() or not P.Reglage("voix", true) then return false end

	local now = RealTime()
	local cat = categorie

	if categorie == "ouverture" then
		if salue[ent] and now - salue[ent] < 90 then
			cat = duMetier(ent, "mo_") or "ouverture"
		else
			 
			categorie = "accueil"
		end
	end

	if categorie == "salut" or categorie == "accueil" then
		if (repos[ent] or 0) > now or P.ParleEncore(ent) then return false end
		if categorie == "salut" then
			 
			local car = P.Caractere(ent)
			if car == "louche" then return false end
			salue[ent] = now
			cat = accueil(ent, now, "ms_") or (car == "garde" and "salut_garde") or "salut"
		else
			cat = accueil(ent, now, "m_") or "accueil"
		end
	end

	local f = tirer(cat, P.Timbre(ent)) or (cat ~= categorie and tirer(categorie, P.Timbre(ent)))
	if not f then return false end
	if categorie == "salut" or categorie == "accueil" then repos[ent] = now + 6 end

	if P.ParleEncore(ent) then
		 
		if categorie == "aurevoir" then return false end
		if categorie == "ouverture" then
			suite = { ent = ent, url = P.VoixURL .. f, t = now }
			return true
		end
	end

	P.Jouer(ent, P.VoixURL .. f)
	return true
end

 
local conv

net.Receive("mrp_pnj_dire", function()
	local ent = net.ReadEntity()
	local quoi = net.ReadString()
	if not IsValid(ent) then return end
	if quoi == "salut" then P.Dire(ent, "salut") return end
	if conv and conv.ent == ent then
		if quoi == "merci" then conv.achat = true end
		if quoi ~= "merci" then conv = nil end    
	end
	P.Dire(ent, quoi)
end)

 
hook.Add("KeyPress", "MRP.PNJ", function(ply, key)
	if key ~= IN_USE or not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end
	local tr = ply:GetEyeTrace()
	local ent = tr.Entity
	if not suivis[ent] or tr.HitPos:DistToSqr(ply:EyePos()) > P.PorteeE * P.PorteeE then
		 
		ent = P.Vise(ply)
		if not suivis[ent] then return end
	end
	local now = RealTime()
	if conv and conv.ent == ent and now - conv.t < 1 then return end    
	conv = { ent = ent, t = now, ouvert = false }
	 
	 
	if not (salue[ent] and now - salue[ent] < 90) then
		conv.parle = P.Dire(ent, "accueil")
	end
end)

 
local function suivreConversation(now)
	 
	 
	if suite and not P.ParleEncore(suite.ent) then
		local s = suite
		suite = nil
		if IsValid(s.ent) and now - s.t < 5 and conv and conv.ent == s.ent and conv.ouvert then
			P.Jouer(s.ent, s.url)
		end
	end

	if not conv then return end
	if not IsValid(conv.ent) then conv = nil return end
	local curseur = vgui.CursorVisible()
	if not conv.ouvert then
		if curseur then
			conv.ouvert = true
			if not conv.parle then P.Dire(conv.ent, "ouverture") end
		elseif now - conv.t > 1.5 then conv = nil end    
		return
	end
	if curseur then return end
	local c = conv
	conv = nil
	if suite and suite.ent == c.ent then suite = nil end
	P.Dire(c.ent, "aurevoir")
end

 
 
 

local exp, abs, Clamp, NormalizeAngle = math.exp, math.abs, math.Clamp, math.NormalizeAngle

local function cligner(ent, st, now)
	if not st.cligneId then return end
	if now < st.cligne then
		st.cligneW = nil
		return
	end
	 
	local t = now - st.cligne
	local w = t < 0.06 and t / 0.06 or (t < 0.10 and 1 or 1 - (t - 0.10) / 0.10)
	if w <= 0 then
		w = 0
		st.cligne = now + math.Rand(3, 6)
	end
	st.cligneW = w
end

local function bouche(ent, st, dt)
	local cible = 0
	if IsValid(canal) and canal:GetState() == GMOD_CHANNEL_PLAYING then
		local g, d = canal:GetLevel()
		cible = Clamp(math.max(g or 0, d or 0) * 2.2, 0, 1)
	end
	 
	local k = 1 - exp(-dt * (cible > P.Niveau and 30 or 14))
	P.Niveau = P.Niveau + (cible - P.Niveau) * k
end

hook.Add("Think", "MRP.PNJ", function()
	local lp = LocalPlayer()
	if not IsValid(lp) then return end

	local now = RealTime()
	suivreConversation(now)
	if now >= prochainChoix then
		prochainChoix = now + CHOIX
		choisir(lp)
	end

	local dt = math.min(FrameTime(), 0.1)

	 
	 
	local parle = P.Parle
	if parle ~= nil then
		if not IsValid(parle) then
			arreter()
			P.Parle = nil
		else
			if parle:GetPos():DistToSqr(lp:EyePos()) > 400 * 400 then arreter() end
			local st = etat(parle)
			bouche(parle, st, dt)
			local fini = not IsValid(canal) or canal:GetState() == GMOD_CHANNEL_STOPPED
			if fini and P.Niveau < 0.01 then
				P.Niveau = 0
				P.Parle = nil
			end
		end
	end

	if #actifs == 0 then return end

	local regard = P.Reglage("regard", true)
	local clignement = P.Reglage("clignement", true)
	local portee2 = P.Reglage("regard_portee", 250) ^ 2
	local eye = lp:EyePos()
	local k = 1 - exp(-dt * 4)

	for i = 1, #actifs do
		local ent = actifs[i]
		if IsValid(ent) then
			local st = ent.mrpPnjCl or etat(ent)
			local lacet, tangage = 0, 0

			if regard and st.vise and st.tete and st.tete:DistToSqr(eye) < portee2 then
				local a = (eye - st.tete):Angle()
				local l = NormalizeAngle(a.y - ent:GetAngles().y)
				 
				if abs(l) < 100 then
					lacet = Clamp(l, -LACET, LACET)
					tangage = Clamp(NormalizeAngle(a.p), -TANGAGE, TANGAGE)
				end
			end

			st.lacet = st.lacet + (lacet - st.lacet) * k
			st.tangage = st.tangage + (tangage - st.tangage) * k

			 
			if clignement and st.vise then
				cligner(ent, st, now)
			else
				st.cligneW = nil
			end
		end
	end
end)

 
for _, ent in ipairs(ents.GetAll()) do adopter(ent) end

