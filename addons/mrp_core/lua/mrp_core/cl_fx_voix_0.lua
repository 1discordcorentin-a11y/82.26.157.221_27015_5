-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_fx_voix.lua



















local Fx = MRP.Fx

Fx.VoixURL = "https://modernlyrp.fr/fx/voix/"

 
 
 
Fx.Voix = {
	pilepoil      = "pile_poil_01.mp3",
	parfait       = "parfait_01.mp3",
	record        = "nouveau_record_01.mp3",
	nouveaurecord = "nouveau_record_01.mp3",
	combo         = "combo_01.mp3",

	 
	coupeparfaite = "coupe_parfaite_01.mp3",
	pateparfaite  = "pate_parfaite_01.mp3",
	 
	pilesurlepaillasson = "pile_sur_le_paillasson_01.mp3",
	enpleindanslemille  = "en_plein_dans_le_mille_01.mp3",
	livraisondechef     = "livraison_de_chef_01.mp3",
	tourneesanscasse    = "tournee_sans_casse_01.mp3",
	 
	ferre         = "ferre_01.mp3",
	lignecassee   = "ligne_cassee_01.mp3",
	 
	deratise      = "deratise_01.mp3",
	inacheve      = "inacheve_01.mp3",
	 
	bellepiece    = "belle_piece_01.mp3",
	pelagerare    = "pelage_rare_01.mp3",
	beautableau   = "beau_tableau_01.mp3",
	 
	caisseexpress = "caisse_express_01.mp3",
	encaisse      = "en_caisse_01.mp3",
	paye          = "paye_01.mp3",
	 
	sabotpose     = "sabot_pose_01.mp3",
	liberee       = "liberee_01.mp3",
	 
	missionaccomplie = "mission_accomplie_01.mp3",
	paiementaccepte  = "paiement_accepte_01.mp3",
	accesautorise    = "acces_autorise_01.mp3",
	 
	viesauvee     = "vie_sauvee_01.mp3",
	piecedemusee  = "piece_de_musee_01.mp3",
	piledaplomb   = "pile_d_aplomb_01.mp3",
	redresse      = "redresse_01.mp3",
}

local onVar = CreateClientConVar("mrp_fx_voix", "1", true, false,
	"Voix de l'annonceur sur les effets des métiers", 0, 1)
local volVar = CreateClientConVar("mrp_fx_voix_volume", "0.8", true, false,
	"Volume de la voix de l'annonceur (0 à 1)", 0, 1)

 
local GAP = 0.9

 
local function key(texte)
	return (string.gsub(MRP.Fold(texte), "[^%w]", ""))
end
Fx.VoixKey = key

 
 
 

local chans = {}      
local pending = {}    
local current         
local lastSay = 0

local open

local function play(ch, file)
	if IsValid(current) and current ~= ch then current:Pause() end
	ch:SetVolume(math.Clamp(volVar:GetFloat(), 0, 1))

	 
	 
	 
	if not pcall(ch.SetTime, ch, 0) then
		ch:Stop()
		if file then
			chans[file] = nil
			open(file, function(c) play(c) end)
		end
		return
	end

	ch:Play()
	current = ch
end

 
 
 
open = function(file, onReady)
	local ch = chans[file]
	if IsValid(ch) then return onReady and onReady(ch) end
	if pending[file] then return end
	pending[file] = true

	 
	 
	 
	sound.PlayURL(Fx.VoixURL .. file, "noplay noblock", function(c, errId, errName)
		pending[file] = nil
		if not IsValid(c) then
			MsgC(Color(255, 170, 60), ("[mrp_core] voix de l'annonceur %s indisponible (%s)\n")
				:format(file, tostring(errName or errId)))
			return
		end
		chans[file] = c
		if onReady then onReady(c) end
	end)
end

 
function Fx.PrechargerVoix()
	if not onVar:GetBool() then return end
	local seen = {}
	for _, file in pairs(Fx.Voix) do
		if not seen[file] then
			seen[file] = true
			open(file)
		end
	end
end

 
 
 
 
function Fx.Say(texte)
	if not onVar:GetBool() or volVar:GetFloat() <= 0 then return false end

	local file = Fx.Voix[key(texte)]
	if not file then return false end

	local now = RealTime()
	if now - lastSay < GAP then return false end
	lastSay = now

	local ch = chans[file]
	if IsValid(ch) then
		play(ch, file)
		return true
	end

	 
	 
	open(file, function(c)
		if RealTime() - now < 0.6 then play(c, file) end
	end)
	return true
end

 
 
 

 
 
 
 
Fx.VoixOrig = Fx.VoixOrig or {}
Fx.VoixWrap = Fx.VoixWrap or {}

local function wrap(nom, after)
	local cur = Fx[nom]
	if not isfunction(cur) then return end
	if cur ~= Fx.VoixWrap[nom] then Fx.VoixOrig[nom] = cur end

	local orig = Fx.VoixOrig[nom]
	local w = function(...)
		local r = orig(...)
		local ok, err = pcall(after, ...)
		if not ok then ErrorNoHalt("[mrp_core] voix de l'annonceur : " .. tostring(err) .. "\n") end
		return r
	end
	Fx.VoixWrap[nom] = w
	Fx[nom] = w
end

wrap("Stamp", function(texte) Fx.Say(texte) end)
wrap("FloatText", function(_, texte) Fx.Say(texte) end)
 
wrap("Combo", function(n) if math.floor(tonumber(n) or 0) == 2 then Fx.Say("Combo") end end)
 
wrap("Card", function(def) if istable(def) and def.record then Fx.Say("Nouveau record") end end)

hook.Add("InitPostEntity", "MRP.Fx.Voix", function() Fx.PrechargerVoix() end)
if IsValid(LocalPlayer()) then Fx.PrechargerVoix() end

cvars.AddChangeCallback("mrp_fx_voix", function(_, _, new)
	if new == "1" then Fx.PrechargerVoix()
	elseif IsValid(current) then current:Pause() end
end, "MRP.Fx.Voix")

