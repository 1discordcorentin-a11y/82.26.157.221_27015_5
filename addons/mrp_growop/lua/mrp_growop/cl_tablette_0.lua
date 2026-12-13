-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/cl_tablette.lua



































MRP_GROWOP = MRP_GROWOP or {}
local U = MRP_GROWOP.UI

local ARME = "zgo2_multitool"

 
 
 
 
MRP_GROWOP.RAYONS = {
	{ id = "Seeds", label = "Graines", icon = "grow_seeds", repli = "sparkle" },
	{ id = "Pots", label = "Pots", icon = "grow_pots", repli = "layers" },
	{ id = "Lamps", label = "Lumière", icon = "grow_light", repli = "sun" },
	{ id = "Water", label = "Eau", icon = "grow_water", repli = "gauge" },
	{ id = "Tents", label = "Tentes", icon = "grow_tents", repli = "home" },
	{ id = "Processing", label = "Récolte", icon = "grow_harvest", repli = "tool" },
	{ id = "Production", label = "Cuisine", icon = "grow_kitchen", repli = "food" },
	{ id = "Sell", label = "Revendre", icon = "grow_sell", repli = "money", revente = true },
	{ id = "Guide", label = "Guide", icon = "info", repli = "info", guide = true },
}

local function poserIcones()
	for _, r in ipairs(MRP_GROWOP.RAYONS) do
		local fichier = MRP.IconFile(r.icon, nil)
		if fichier then MRP.IconImage(r.icon, fichier) end
		r.dessin = fichier and r.icon or r.repli
	end
end

 
 
 

 
 
local function pages()
	local use = MRP.Keys.Bind("+use")
	local rembourse = zgo2.config.Shop and zgo2.config.Shop.Refund or 0
	return {
		{ "Le pot et le terreau", ("Tout commence par un pot, dans le rayon Pots. Posez ensuite un Sac de terreau à côté, appuyez sur %s dessus et visez le pot : sans terreau, rien ne pousse. Un meilleur pot donne plus d'herbe, survolez-le dans la tablette pour voir ce qu'il apporte."):format(use),
		  { "Pots" } },
		{ "Semer", ("Dans le rayon Graines, choisissez une variété et visez directement votre pot : vous ne payez qu'une graine. Une boîte de graines posée au sol se plante aussi : %s dessus, puis visez le pot."):format(use),
		  { "Seeds" } },
		{ "L'eau", ("Une plante a soif. Posez une Cuve d'eau : elle se remplit toute seule avec le temps. %s sur la cuve, puis visez le pot pour l'arroser. Une Pompe à eau branchée entre la cuve et vos pots arrose à votre place."):format(use),
		  { "Water" } },
		{ "La lumière", ("Placez une lampe juste au-dessus du pot. Elle a besoin de courant : posez une Batterie contre elle, ou branchez-la à un Groupe électrogène rempli au Jerrican. Certaines variétés veulent une couleur précise : %s sur la lampe pour la changer. Une ampoule grillée se remplace."):format(use),
		  { "Lamps", "Tents" } },
		{ "La récolte", ("Quand la plante est mûre, son étiquette le dit : %s dessus pour la couper, branche par branche. Laisser la plante mûre encore un peu rend l'herbe plus forte."):format(use),
		  { "Processing" } },
		{ "Le séchage", ("Posez un Fil de séchage, %s sur son bout et visez le mur d'en face pour le tendre. Posez les branches contre le fil pour les accrocher. Une fois sèches, %s dessus pour les décrocher."):format(use, use),
		  { "Processing" } },
		{ "Effeuiller et mettre en bocal", ("Posez une branche sèche et un Bocal contre l'Effeuilleuse, puis tapotez %s pour tourner la manivelle : l'herbe tombe dans le bocal. Avec un Moteur d'effeuilleuse et une Batterie, elle tourne toute seule."):format(use),
		  { "Processing" } },
		{ "Vendre", ("Le Revendeur rachète vos bocaux sur place. Pour gagner plus, l'Exportateur envoie la marchandise vers d'autres villes : chacune a ses cours, regardez la carte. Le rayon Revendre de la tablette rend %d %% du prix d'un objet qui vous appartient."):format(rembourse),
		  { "Sell" } },
	}
end

 
 
 

 
function MRP_GROWOP.NomObjet(objet)
	if objet.class == "zgo2_seed" then
		return zgo2.Plant.GetName(objet.id) or objet.name
	end
	return objet.name or objet.class
end

 
function MRP_GROWOP.Possedes(classe)
	local n, ply = 0, LocalPlayer()
	for _, v in MRP.EachOfClass(classe) do
		if IsValid(v) and zclib.Player.IsOwner(ply, v) then n = n + 1 end
	end
	return n
end

 
local function plafond(objet)
	local max = objet.max or 1
	local ply = LocalPlayer()
	local surcharge = zgo2.config.Pot and zgo2.config.Pot.SpawnLimitOverwrite
	if objet.class == "zgo2_pot" and surcharge and surcharge[zclib.Player.GetRank(ply)] then
		max = surcharge[zclib.Player.GetRank(ply)]
	end
	local r = hook.Run("zgo2.Shop.OverwriteSpawnLimit", ply, objet, objet.max)
	if r ~= nil then max = r end
	return max
end

 
local function bonus(v)
	v = tonumber(v) or 1
	if math.abs(v - 1) < 0.001 then return nil end
	return (v > 1 and "+" or "") .. math.Round((v - 1) * 100) .. MRP_GROWOP.NB .. "%"
end

 
function MRP_GROWOP.Caracteristiques(objet)
	local lignes = {}
	local function add(a, b) if b then lignes[#lignes + 1] = { a, b } end end
	local NB = MRP_GROWOP.NB

	if objet.class == "zgo2_seed" then
		local p = zgo2.Plant.GetData(objet.id)
		if p then
			add("Pousse", U.Duree(p.grow and p.grow.time))
			add("Récolte", U.Grammes(p.weed and p.weed.amount))
			add("Revente", U.Argent(zgo2.Plant.GetSellValue(objet.id)) .. NB .. "/" .. NB .. "g")
			add("Eau", MRP.Number(p.grow and p.grow.water or 0))
			if p.grow and p.grow.pref_lightcolor_req then add("Lampe", "couleur imposée") end
		end
	elseif objet.class == "zgo2_pot" then
		local d = zgo2.Pot.GetData(objet.id)
		add("Vitesse", bonus(d and d.boost_time))
		add("Récolte", bonus(d and d.boost_amount))
		if d then add("Réserve", MRP.Number(d.water_capacity or 0)) end
		local debit = MRP_GROWOP.DebitArrosage and MRP_GROWOP.DebitArrosage(d) or 0
		if debit > 0 then add("Arrosage auto", MRP.Number(debit * 60) .. NB .. "/" .. NB .. "min") end
		if d and d.hose then add("Tuyau", "oui") end
	elseif objet.class == "zgo2_watertank" then
		local d = zgo2.Watertank.GetData(objet.id)
		if d then
			add(U.L("Capacity"), MRP.Number(d.Capacity or 0))
			add(U.L("RefillRate"), MRP.Number(d.RefillRate or 0) .. NB .. "/" .. NB .. "s")
		end
	elseif objet.class == "zgo2_generator" then
		local d = zgo2.Generator.GetData(objet.id)
		if d then
			add(U.L("Fuel Capacity"), MRP.Number(d.Capacity or 0))
			add(U.L("PowerRate"), MRP.Number(d.PowerRate or 0))
		end
	end

	add("Possédés", MRP_GROWOP.Possedes(objet.class) .. NB .. "/" .. NB .. plafond(objet))

	return lignes
end

 
local function prixGraine(prix)
	return (prix or 0) / math.max(1, zgo2.config.Seedbox.Count or 10)
end

 
local function etat(cat, id, objet)
	local permis, mauvaisMetier, mauvaisRang = zgo2.Shop.CanBuy(LocalPlayer(), cat, id)
	if permis ~= true then
		if MRP_GROWOP.ReserveUltra and MRP_GROWOP.ReserveUltra(objet) then return false, "Réservé aux Ultra" end
		if mauvaisMetier then return false, "Réservé à un autre métier" end
		if mauvaisRang then return false, "Réservé à un autre rang" end
		return false, "Indisponible"
	end
	if MRP_GROWOP.Possedes(objet.class) >= plafond(objet) then return false, "Maximum atteint" end
	return true
end

 
 
 







local VUE = {}

function VUE:Init()
	self:SetFOV(30)
	self:SetMouseInputEnabled(false)
	self:SetAmbientLight(Color(90, 90, 100))
	self:SetDirectionalLight(BOX_TOP, Color(255, 250, 245))
	self:SetDirectionalLight(BOX_FRONT, Color(170, 170, 180))
	self.cap = 35
	self.centre = vector_origin
	self.rayon = 10
end

function VUE:Regler(objet)
	self:SetModel(objet.mdl or "models/props_junk/cardboard_box004a.mdl")

	local ent = self.Entity
	if not IsValid(ent) then return end

	if objet.class == "zgo2_pot" then
		local d = zgo2.Pot.GetData(objet.id)
		if d then
			pcall(zgo2.Pot.RebuildMaterial, d)
			pcall(zgo2.Pot.ApplyMaterial, ent, d)
		end
	elseif objet.class == "zgo2_seed" then
		local p = zgo2.Plant.GetData(objet.id)
		if p then pcall(zgo2.Seed.UpdateMaterial, ent, p) end
	end

	local mn, mx = ent:GetRenderBounds()
	self.centre = (mn + mx) * 0.5
	self.rayon = math.max((mx - mn):Length() * 0.5, 1)
end

function VUE:LayoutEntity(ent)
	 
	 
	if self.vif then self.cap = (self.cap + FrameTime() * 45) % 360 end

	local dist = self.rayon / math.sin(math.rad(self:GetFOV() * 0.5)) * 1.02
	 
	 
	 
	self:SetCamPos(self.centre - Angle(25, self.cap, 0):Forward() * dist)
	self:SetLookAt(self.centre)
	ent:SetAngles(angle_zero)
end

 
 
 
function VUE:Paint(w, h)
	local p = self.borne
	if IsValid(p) then
		local x, y = p:LocalToScreen(0, 0)
		render.SetScissorRect(x, y, x + p:GetWide(), y + p:GetTall(), true)
	end
	local base = baseclass.Get("DModelPanel")
	if base and base.Paint then base.Paint(self, w, h) end
	if IsValid(p) then render.SetScissorRect(0, 0, 0, 0, false) end
end

vgui.Register("MRPGrowVue", VUE, "DModelPanel")

 
 
 
 
function U.Vue3D(parent, objet)
	local v = vgui.Create("MRPGrowVue", parent)
	v:Regler(objet)
	if MRP.Photo then MRP.Photo.Wrap(v, { live = function(self) return self.vif end }) end
	return v
end

 
 
 

local G = {
	Anneau   = 104,    
	Disque   = 56,     
	Pastille = 20,     
	Arc      = 240,    
	Bulle    = 48,     
	Places   = 6,      
	Etiquette = 140,   
	Fiche    = 40,     
	Ecart    = 10,     
}
local PAS = 180 / (G.Places - 1)

local etatMenu = {
	choix = 1,           
	ouvert = false,      
	defile = 0,          
	defileVu = 0,
	deploi = 0,          
	page = 1,            
}

local menu    
local dernierBasculement    

 
local function rayons()
	local out = {}
	for _, r in ipairs(MRP_GROWOP.RAYONS) do
		local data = zgo2.Shop.List[r.id]
		if r.guide then
			out[#out + 1] = r
		elseif r.revente then
			if (zgo2.config.Shop and zgo2.config.Shop.Refund or 0) > 0 then out[#out + 1] = r end
		elseif data and data.items and table.Count(data.items) > 0 then
			out[#out + 1] = r
		end
	end
	return out
end

 
local function rayonDe(liste, i)
	local n = #liste
	if n == 0 then return nil end
	return liste[((i - 1) % n) + 1]
end

 
local function placeDe(liste, i)
	return ((i - 1) % math.max(#liste, 1)) + 1
end

 
local function objetsDe(cat)
	local data = zgo2.Shop.List[cat]
	local out = {}
	for id, objet in pairs(data and data.items or {}) do out[#out + 1] = { id = id, objet = objet } end
	table.sort(out, function(a, b)
		local pa, pb = a.objet.price or 0, b.objet.price or 0
		if pa == pb then return a.id < b.id end
		return pa < pb
	end)
	return out
end

 
local function taille()
	local w = MRP.S((G.Arc + G.Etiquette / 2) * 2)
	local h = MRP.S(G.Fiche + MRP.Space.SM + G.Arc + G.Bulle + G.Anneau)
	return w, h
end

 
 
 
local function ancrage(w, h)
	return math.floor((ScrW() - w) / 2), ScrH() - MRP.S(G.Ecart) - h
end

 
local function polaire(cx, cy, r, deg)
	local a = math.rad(deg)
	return cx + math.cos(a) * r, cy - math.sin(a) * r
end

 
 
 

local fermer, ouvrir, acheter, revendre

local PANNEAU = {}

function PANNEAU:Init()
	self.cartes = {}
	self.liste = rayons()
	self:SetMouseInputEnabled(true)
	self:SetKeyboardInputEnabled(false)
	self:MRPFadeIn()
end

 
function PANNEAU:Rayon()
	return rayonDe(self.liste, etatMenu.choix)
end

 
function PANNEAU:Centre()
	return self:GetWide() / 2, self:GetTall() - MRP.S(G.Anneau)
end

 
 
function PANNEAU:AnglePastille(j)
	return 90 - (j - 1) * 360 / math.max(#self.liste, 1)
end

 
function PANNEAU:PastilleSous(mx, my)
	local cx, cy = self:Centre()
	local d = math.Distance(mx, my, cx, cy)
	if d <= MRP.S(G.Disque) then return "centre" end
	if d > MRP.S(G.Anneau) then return nil end
	local r = MRP.S((G.Anneau + G.Disque) / 2)
	local meilleur, dist
	for j = 1, #self.liste do
		local px, py = polaire(cx, cy, r, self:AnglePastille(j))
		local dd = math.Distance(mx, my, px, py)
		if not dist or dd < dist then meilleur, dist = j, dd end
	end
	return meilleur
end

 
function PANNEAU:Remplir()
	for _, c in ipairs(self.cartes) do if IsValid(c) then c:Remove() end end
	self.cartes = {}
	self.survol = nil
	etatMenu.defile, etatMenu.defileVu = 0, 0
	etatMenu.deploi = 0

	local r = self:Rayon()
	if not etatMenu.ouvert or not r or r.revente or r.guide then return end

	for _, e in ipairs(objetsDe(r.id)) do
		local carte = vgui.Create("DButton", self)
		carte:SetText("")
		carte.cat, carte.id, carte.objet = r.id, e.id, e.objet
		carte.ok, carte.raison = etat(r.id, e.id, e.objet)
		carte.ultra = MRP_GROWOP.ReserveUltra and MRP_GROWOP.ReserveUltra(e.objet)
		carte.voile = 1

		carte.vue = U.Vue3D(carte, e.objet)

		carte.Paint = function(s, w, h)
			local survol = MRP.Motion(s, "survol", s:IsHovered() and 1 or 0, MRP.Speed.Fast)
			local br = MRP.S(G.Bulle)
			local bx, by = w / 2, br

			MRP.Draw.Circle(bx, by, br, MRP.Mix(MRP.Color.OverlayBg, MRP.Color.OverlayRaise, survol))
			MRP.Draw.Arc(bx, by, br, MRP.S(MRP.Stroke.Hair), 0, 360,
				survol > 0.5 and MRP.Color.OverlayTrack or MRP.Color.OverlayBorder)

			local y = by * 2 + MRP.S(4)
			local col = s.ok and MRP.Color.OverlayText or MRP.Color.OverlayMuted
			U.Texte(MRP_GROWOP.NomObjet(s.objet), "Caption", w / 2, y, col, w, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			U.Texte(U.Argent(s.objet.price or 0), "Micro", w / 2, y + MRP.S(19),
				s.ok and MRP.Color.OverlaySoft or MRP.Color.OverlayMuted, w, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

			if s.ultra then
				 
				local t = "ULTRA"
				local f = MRP.Font.Micro
				local tw = MRP.TextWidth(t, f) + MRP.S(12)
				local th = MRP.S(18)
				MRP.Draw.RoundedBox(bx - tw / 2, 0, tw, th, MRP.S(MRP.Radius.XS), MRP.Brand.Coral)
				MRP.Draw.Text(t, f, bx, th / 2, MRP.Color.OverlayInk, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			if not s.ok then
				local ic = MRP.S(16)
				MRP.Icon("lock", bx + br * 0.7 - ic / 2, by + br * 0.7 - ic / 2, ic, MRP.Color.OverlayMuted)
			end
		end

		carte.PerformLayout = function(s, w, h)
			 
			 
			local cote = MRP.S(G.Bulle) * 1.6
			s.vue:SetSize(cote, cote)
			s.vue:SetPos((w - cote) / 2, MRP.S(G.Bulle) - cote / 2)
		end

		carte.Think = function(s)
			s.vue.vif = s:IsHovered()
			if s:IsHovered() then self.survol = s end
		end

		carte.DoClick = function(s)
			if not s.ok then
				MRP.Play("Warning")
				return
			end
			MRP.Play("Click")
			acheter(s.cat, s.id, s.objet, function() ouvrir(s.cat, true) end)
		end

		 
		carte.DoRightClick = function() fermer("clic droit") end

		carte.OnMouseWheeled = function(_, delta) return self:OnMouseWheeled(delta) end

		self.cartes[#self.cartes + 1] = carte
	end

	self:InvalidateLayout(true)
end

 
function PANNEAU:DefileMax()
	return math.max(0, #self.cartes - G.Places)
end

 
function PANNEAU:PlacerBulles()
	local cx, cy = self:Centre()
	local n = #self.cartes
	 
	local decal = n < G.Places and (G.Places - n) / 2 or 0
	local cw, ch = MRP.S(G.Etiquette), MRP.S(G.Bulle * 2 + 40)
	local k = MRP.Ease and MRP.Ease.OutCubic and MRP.Ease.OutCubic(etatMenu.deploi) or etatMenu.deploi
	local rayon = MRP.S(G.Anneau) + (MRP.S(G.Arc) - MRP.S(G.Anneau)) * k

	for i, c in ipairs(self.cartes) do
		local place = (i - 1) + decal - etatMenu.defileVu
		local angle = 180 - place * PAS
		local bx, by = polaire(cx, cy, rayon, angle)

		 
		local hors = math.max(0, -place, place - (G.Places - 1))
		local a = math.Clamp(1 - hors / 0.6, 0, 1) * k
		c.voile = a

		c:SetSize(cw, ch)
		c:SetPos(bx - cw / 2, by - MRP.S(G.Bulle))
		c:SetAlpha(a * 255)
		c.vue:SetAlpha(a * 255)
		local visible = a > 0.02
		if c:IsVisible() ~= visible then c:SetVisible(visible) end
	end
end

function PANNEAU:PerformLayout()
	local w, h = taille()
	local x, y = ancrage(w, h)
	self:SetPos(x, y)
	self:SetSize(w, h)
	self:PlacerBulles()
end

function PANNEAU:Think()
	local avant, avantD = etatMenu.defileVu, etatMenu.deploi
	etatMenu.defileVu = MRP.Approach(etatMenu.defileVu, etatMenu.defile, MRP.Speed.Fast)
	etatMenu.deploi = MRP.Approach(etatMenu.deploi, #self.cartes > 0 and 1 or 0, MRP.Speed.Base)

	local w, h = taille()
	local x, y = ancrage(w, h)
	if self:GetY() ~= y or self:GetX() ~= x or self:GetWide() ~= w
		or math.abs(avant - etatMenu.defileVu) > 0.001 or math.abs(avantD - etatMenu.deploi) > 0.001 then
		self:InvalidateLayout()
	end

	if not self:IsHovered() and not self:IsChildHovered() then self.survol = nil end
end

 
function PANNEAU:Choisir(j)
	local r = self.liste[j]
	if not r then return end
	MRP.Play("Click")

	local n = #self.liste
	local courant = placeDe(self.liste, etatMenu.choix)
	etatMenu.choix = etatMenu.choix + (j - courant)

	if r.revente then
		revendre()
		return
	end

	 
	 
	if r.guide then
		etatMenu.ouvert = true
		self:Remplir()
		return
	end

	if j == courant and etatMenu.ouvert then
		etatMenu.ouvert = false
	else
		etatMenu.ouvert = true
	end
	self:Remplir()
end

function PANNEAU:OnMousePressed(code)
	if code == MOUSE_RIGHT then fermer("clic droit") return end
	if code ~= MOUSE_LEFT then return end

	local mx, my = self:CursorPos()
	if self:SurGuide(mx, my) then
		 
		self:TournerPage(mx < self:GetWide() / 2 and -1 or 1)
		return
	end

	local j = self:PastilleSous(mx, my)
	if j == "centre" then
		 
		self:Choisir(placeDe(self.liste, etatMenu.choix))
	elseif j then
		self:Choisir(j)
	end
end

 
function PANNEAU:CadreGuide()
	local _, cy = self:Centre()
	return 0, 0, self:GetWide(), cy - MRP.S(G.Anneau) - MRP.S(12)
end

 
function PANNEAU:SurGuide(mx, my)
	local r = self:Rayon()
	if not r or not r.guide then return false end
	local _, y, _, h = self:CadreGuide()
	return my >= y and my <= y + h
end

 
function PANNEAU:TournerPage(sens)
	local p = math.Clamp(etatMenu.page + sens, 1, #pages())
	if p ~= etatMenu.page then
		etatMenu.page = p
		MRP.Play("Tab")
	end
end

 
 
 
function PANNEAU:OnMouseWheeled(delta)
	local mx, my = self:CursorPos()
	if self:SurGuide(mx, my) then
		self:TournerPage(delta > 0 and -1 or 1)
		return true
	end
	local cx, cy = self:Centre()
	if self:DefileMax() > 0 and math.Distance(mx, my, cx, cy) > MRP.S(G.Anneau) then
		etatMenu.defile = math.Clamp(etatMenu.defile - delta, 0, self:DefileMax())
		return true
	end

	self:Tourner(-delta)
	return true
end

 
function PANNEAU:Tourner(sens)
	if #self.liste == 0 then return end
	local pas = sens > 0 and 1 or -1
	etatMenu.choix = etatMenu.choix + pas
	local r = self:Rayon()
	if r and r.revente and #self.liste > 1 then
		etatMenu.choix = etatMenu.choix + pas
	end
	MRP.Play("Tab")
	if etatMenu.ouvert then self:Remplir() end
end

local function peindreAnneau(self)
	local cx, cy = self:Centre()
	local R, D = MRP.S(G.Anneau), MRP.S(G.Disque)
	local mx, my = self:CursorPos()
	local survol = self:PastilleSous(mx, my)
	local courant = placeDe(self.liste, etatMenu.choix)

	 
	MRP.Draw.Circle(cx, cy, R, MRP.Color.OverlayBg)
	MRP.Draw.Arc(cx, cy, R, MRP.S(MRP.Stroke.Hair), 0, 360, MRP.Color.OverlayBorder)
	MRP.Draw.Circle(cx, cy, D, survol == "centre" and MRP.Color.OverlayRaise or MRP.Color.OverlayGlass)
	MRP.Draw.Arc(cx, cy, D, MRP.S(MRP.Stroke.Hair), 0, 360, MRP.Color.OverlayBorder)

	local rp = MRP.S(G.Pastille)
	local rm = MRP.S((G.Anneau + G.Disque) / 2)
	local ic = MRP.S(20)
	for j, r in ipairs(self.liste) do
		local px, py = polaire(cx, cy, rm, self:AnglePastille(j))
		local choisi = j == courant
		if choisi then
			 
			MRP.Draw.GradientRounded(px - rp, py - rp, rp * 2, rp * 2, rp, MRP.Grad.Brand)
		elseif survol == j then
			MRP.Draw.Circle(px, py, rp, MRP.Color.OverlayRaise)
		end
		local col = choisi and MRP.Color.OverlayInk or MRP.Alpha(MRP.Color.OverlayText, survol == j and 255 or 210)
		MRP.Icon(r.dessin or r.repli, px - ic / 2, py - ic / 2, ic, col)
	end

	 
	local montre = (isnumber(survol) and self.liste[survol]) or self:Rayon()
	if montre then
		U.Texte(montre.label, "SmallStrong", cx, cy - MRP.S(8), MRP.Color.OverlayText, D * 1.8,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		local sous
		if montre.revente then
			sous = "pointer un objet"
		elseif montre.guide then
			sous = "comment ça marche"
		else
			local nb = table.Count(zgo2.Shop.List[montre.id] and zgo2.Shop.List[montre.id].items or {})
			sous = nb .. MRP_GROWOP.NB .. (nb > 1 and "objets" or "objet")
		end
		U.Texte(sous, "Micro", cx, cy + MRP.S(12), MRP.Color.OverlayMuted, D * 1.8, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function peindreFiche(self, w)
	if #self.cartes == 0 then return end

	local s = self.survol
	local txt, col
	if IsValid(s) then
		local morceaux = { MRP_GROWOP.NomObjet(s.objet) }
		if not s.ok and s.raison then morceaux[#morceaux + 1] = s.raison end
		for _, l in ipairs(MRP_GROWOP.Caracteristiques(s.objet)) do
			morceaux[#morceaux + 1] = l[1] .. MRP_GROWOP.NB .. l[2]
		end
		txt, col = table.concat(morceaux, " - "), s.ok and MRP.Color.OverlaySoft or MRP.Color.Warning
	else
		local NB = MRP_GROWOP.NB
		txt = "Clic" .. NB .. ":" .. NB .. "poser, molette" .. NB .. ":" .. NB ..
			(self:DefileMax() > 0 and "défiler" or "changer de rayon") .. ", clic droit" .. NB .. ":" .. NB .. "fermer"
		col = MRP.Color.OverlayMuted
	end

	local f = MRP.Font.Caption
	local pad = MRP.S(14)
	txt = MRP.Truncate(txt, f, w - pad * 2)
	local fw = MRP.TextWidth(txt, f) + pad * 2
	local fh = MRP.S(G.Fiche) * 0.8
	local a = etatMenu.deploi
	surface.SetAlphaMultiplier(a)
	MRP.Draw.RoundedBox((w - fw) / 2, 0, fw, fh, MRP.S(MRP.Radius.LG), MRP.Color.OverlayBg)
	MRP.Draw.Outline((w - fw) / 2, 0, fw, fh, MRP.S(MRP.Radius.LG), MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
	MRP.Draw.Text(txt, f, w / 2, fh / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

local function peindreGuide(self)
	local liste = pages()
	etatMenu.page = math.Clamp(etatMenu.page, 1, #liste)
	local page = liste[etatMenu.page]
	local x, y, w, h = self:CadreGuide()
	local r = MRP.S(MRP.Radius.LG)

	MRP.Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(x, y, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	local pad = MRP.S(20)
	local cote = MRP.S(48)
	local icones = page[3]
	local icol = #icones > 0 and cote + MRP.S(12) or 0
	local tx, tw = x + pad, w - pad * 2 - icol

	MRP.Draw.Text(etatMenu.page .. "/" .. #liste, MRP.Font.Micro, tx, y + pad, MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	MRP.Draw.Text(MRP.Truncate(page[1], MRP.Font.Title, tw), MRP.Font.Title, tx, y + pad + MRP.S(18), MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local f = MRP.Font.Small
	local lh = MRP.S(21)
	local ly = y + pad + MRP.S(50)
	for _, ligne in ipairs(MRP.WrapText(page[2], f, tw)) do
		if ly + lh > y + h - MRP.S(24) then break end
		MRP.Draw.Text(ligne, f, tx, ly, MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		ly = ly + lh
	end

	 
	local ix, iy = x + w - pad - cote, y + pad
	local ic = MRP.S(24)
	for _, id in ipairs(icones) do
		for _, rr in ipairs(MRP_GROWOP.RAYONS) do
			if rr.id == id and iy + cote <= y + h - MRP.S(20) then
				MRP.Draw.RoundedBox(ix, iy, cote, cote, MRP.S(MRP.Radius.MD), MRP.Color.OverlayRaise)
				MRP.Icon(rr.dessin or rr.repli, ix + (cote - ic) / 2, iy + (cote - ic) / 2, ic, MRP.Color.OverlayText)
				iy = iy + cote + MRP.S(8)
			end
		end
	end

	 
	local point, ecart = MRP.S(6), MRP.S(8)
	local total = #liste * point + (#liste - 1) * ecart
	local dx, dy = x + (w - total) / 2, y + h - MRP.S(14)
	for i = 1, #liste do
		MRP.Draw.Circle(dx + (i - 1) * (point + ecart) + point / 2, dy, point / 2,
			i == etatMenu.page and MRP.Color.OverlayText or MRP.Color.OverlayTrack)
	end
	local fl = MRP.S(16)
	if etatMenu.page > 1 then MRP.Icon("chevronleft", x + MRP.S(4), dy - fl / 2, fl, MRP.Color.OverlaySoft) end
	if etatMenu.page < #liste then MRP.Icon("chevronright", x + w - MRP.S(4) - fl, dy - fl / 2, fl, MRP.Color.OverlaySoft) end
end

function PANNEAU:Paint(w, h)
	local r = self:Rayon()
	if r and r.guide then
		peindreGuide(self)
	else
		peindreFiche(self, w)
	end
	peindreAnneau(self)

	 
	local cx, cy = self:Centre()
	local R = MRP.S(G.Anneau)
	MRP.Draw.Spark(cx - R, cy - R, MRP.Spark.Small)
end

vgui.Register("MRPGrowTablette", PANNEAU, "EditablePanel")

 
 
 






















function MRP_GROWOP.ReprendreArme(t)
	if not istable(t) or t.MRPArmeReprise then return end
	t.MRPArmeReprise = true

	 
	 
	 
	 
	local rangement = t.Holster
	t.Holster = function(self, ...)
		if rangement then pcall(rangement, self, ...) end
		return true
	end

	t.PrimaryAttack = function(self)
		if not IsFirstTimePredicted() then return end
		local ply = LocalPlayer()
		if ply.zgo2_LockSwep and ply.zgo2_LockSwep > CurTime() then return end
		if not IsValid(menu) and ouvrir then ouvrir(nil, true) end
	end

	t.SecondaryAttack = function(self)
		if not IsFirstTimePredicted() then return end
		if fermer then fermer("clic droit") end
	end
end

local function tientTablette()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return false end
	local w = ply:GetActiveWeapon()
	return IsValid(w) and w:GetClass() == ARME
end

 
 
MRP_GROWOP.TabletteJournal = MRP_GROWOP.TabletteJournal or {}

fermer = function(raison)
	 
	 
	if not IsValid(menu) then return end

	local J = MRP_GROWOP.TabletteJournal
	J[#J + 1] = { t = RealTime(), raison = raison or "?" }
	if #J > 12 then table.remove(J, 1) end

	local m = menu
	menu = nil
	 
	 
	 
	local ply = LocalPlayer()
	if IsValid(ply) then ply.zgo2_LockSwep = CurTime() + 0.5 end
	m:SetMouseInputEnabled(false)
	m:MRPFadeOut(MRP.Duration and MRP.Duration.Fast or 0.12, function() if IsValid(m) then m:Remove() end end)
	gui.EnableScreenClicker(false)
	MRP.Play("Close")
end

 
 
ouvrir = function(cat, rouvrir)
	if not U.Pret() then return end

	 
	 
	if not cat and not rouvrir then
		if dernierBasculement and RealTime() - dernierBasculement < 0.3 then return menu end
		dernierBasculement = RealTime()
	end

	if IsValid(menu) and not rouvrir and not cat then fermer("bascule") return end
	if not tientTablette() then return end
	if IsValid(menu) then menu:Remove() end

	local liste = rayons()
	if #liste == 0 then return end

	 
	if cat then
		local actuel = rayonDe(liste, etatMenu.choix)
		if not actuel or actuel.id ~= cat then
			for i, r in ipairs(liste) do
				if r.id == cat then
					etatMenu.choix = etatMenu.choix + (i - placeDe(liste, etatMenu.choix))
					break
				end
			end
		end
		etatMenu.ouvert = true
	end

	local arme = LocalPlayer():GetActiveWeapon()
	if IsValid(arme) then MRP_GROWOP.ReprendreArme(arme:GetTable()) end

	menu = vgui.Create("MRPGrowTablette")
	menu:Remplir()
	menu:InvalidateLayout(true)

	 
	gui.EnableScreenClicker(true)
	MRP.Play("Open")
	return menu
end

 
hook.Add("PlayerBindPress", "MRP_GROWOP.Tablette", function(_, bind, pressed)
	if not IsValid(menu) or not pressed then return end
	if bind == "invnext" then menu:Tourner(1) return true end
	if bind == "invprev" then menu:Tourner(-1) return true end
	if string.find(bind, "+reload", 1, true) then fermer("R") return true end
end)

 
hook.Add("GUIMousePressed", "MRP_GROWOP.Tablette", function(code)
	if IsValid(menu) and code == MOUSE_RIGHT then fermer("clic droit") end
end)

 
 
 
 
hook.Remove("PlayerSwitchWeapon", "MRP_GROWOP.Tablette")

 
 
 
local DELAI_SANS_TABLETTE = 0.3
local sansTabletteDepuis

 
hook.Add("Think", "MRP_GROWOP.Tablette", function()
	local tient = tientTablette()
	if tient then
		sansTabletteDepuis = nil
		local arme = LocalPlayer():GetActiveWeapon()
		if not arme.MRPArmeReprise then MRP_GROWOP.ReprendreArme(arme:GetTable()) end
	end
	if not IsValid(menu) then return end

	if gui.IsGameUIVisible() then return fermer("menu Echap") end
	if tient then return end
	if not IsValid(LocalPlayer()) or not LocalPlayer():Alive() then return fermer("mort") end

	sansTabletteDepuis = sansTabletteDepuis or RealTime()
	if RealTime() - sansTabletteDepuis >= DELAI_SANS_TABLETTE then
		sansTabletteDepuis = nil
		local arme = LocalPlayer():GetActiveWeapon()
		fermer("arme changee : " .. (IsValid(arme) and arme:GetClass() or "aucune"))
	end
end)

 
 
 

 
 
 
 
acheter = function(category, itemid, ItemData, OnClose)
	local ply = LocalPlayer()
	local nom = MRP_GROWOP.NomObjet(ItemData)

	 
	if IsValid(menu) then menu:Remove() menu = nil end
	gui.EnableScreenClicker(false)

	local ItemScale = 1
	if ItemData.class == "zgo2_pot" then
		local dat = zgo2.Pot.GetData(ItemData.id)
		ItemScale = dat and dat.scale or 1
	end

	zclib.PointerSystem.Start(ply, function()
		local D = zclib.PointerSystem.Data
		D.MainColor = zclib.colors["green01"]
		D.ActionName = "Poser"
		D.CancelName = U.L("Cancel", "Annuler")
		D.MRPTitre = nom
		D.MRPDetail = U.Argent(ItemData.price or 0)
	end, function()
		net.Start("zgo2.Shop.Purchase")
		net.WriteString(category)
		net.WriteUInt(itemid, 32)
		net.SendToServer()
	end, function()
		local D = zclib.PointerSystem.Data
		local IsPlaceTarget, SnapToEntity = zgo2.Multitool.IsPlaceTarget(ply, ItemData.class, D.Pos, D.HitEntity, category, itemid)

		D.MainColor = IsPlaceTarget and zclib.colors["green01"] or zclib.colors["red01"]
		D.MRPValide = IsPlaceTarget and true or false

		 
		 
		local prix = ItemData.price or 0
		local ent = D.HitEntity
		if ItemData.class == "zgo2_seed" and IsValid(ent) and ent:GetClass() == "zgo2_pot" then prix = prixGraine(prix) end
		D.MRPDetail = IsPlaceTarget and U.Argent(prix) or "Impossible de le poser ici"

		ply.zgo2_LockSwep = CurTime() + 1

		local pm = D.PreviewModel
		if not IsValid(pm) then return end

		if zgo2.Multitool.IsHitTarget(ent) and IsPlaceTarget then
			if SnapToEntity then
				pm:SetModel(ItemData.mdl)
				pm:SetColor(D.MainColor)
				local ang = (ply:GetPos() - D.Pos):Angle()
				ang = Angle(0, 180 + ang.y + zgo2.Multitool.GetOffset(pm:GetModel()), 0)
				pm:SetPos(D.Pos)
				pm:SetAngles(ang)
				pm:SetModelScale(1)
			else
				pm:SetModel(ent:GetModel())
				pm:SetColor(D.MainColor)
				pm:SetPos(ent:GetPos())
				pm:SetAngles(ent:GetAngles())
				pm:SetModelScale(ent:GetModelScale() or 1)
			end
		else
			pm:SetModel(ItemData.mdl)
			pm:SetColor(D.MainColor)

			local ang, pos
			if ItemData.class == "zgo2_dryline" then
				ang, pos = D.Ang, D.Pos
			else
				ang = (ply:GetPos() - D.Pos):Angle()
				ang = Angle(0, 180 + ang.y + zgo2.Multitool.GetOffset(pm:GetModel()), 0)
				pos = D.Pos
			end

			local min, max = pm:GetCollisionBounds()
			local height = math.abs(min.z) + math.abs(max.z)
			pm:SetPos(pos + Vector(0, 0, height - math.abs(max.z)))
			pm:SetAngles(ang)
			pm:SetModelScale(ItemScale)
		end
	end, nil, function()
		 
		if OnClose and tientTablette() then
			timer.Simple(0, function() pcall(OnClose) end)
		end
	end, nil, function() end)
end

 
 
 

 
 
function MRP_GROWOP.Remboursement(ent)
	local prix = ent.zgo2_shop_price
	if not prix then return 0 end

	if ent:GetClass() == "zgo2_seed" and ent.GetCount then
		local total = math.max(1, zgo2.config.Seedbox.Count or 10)
		local reste = math.Clamp(math.floor(ent:GetCount() or 0), 0, total)
		prix = prix * reste / total
	end

	return zgo2.Shop.GetItemRefund(prix) or 0
end

local function cibleRevente(pos)
	if not pos then return nil end
	for _, v in ipairs(ents.FindInSphere(pos, 5)) do
		if IsValid(v) and v.zgo2_shop_price then return v end
	end
end

 
revendre = function()
	U.Fermer()
	if IsValid(menu) then menu:Remove() menu = nil end
	gui.EnableScreenClicker(false)

	local ply = LocalPlayer()
	 
	 
	 
	ply.zgo2_LockSwep = CurTime() + 1

	zclib.PointerSystem.Start(ply, function()
		local D = zclib.PointerSystem.Data
		D.MainColor = zclib.colors["green01"]
		D.ActionName = "Revendre"
		D.CancelName = U.L("Cancel", "Annuler")
		D.MRPTitre = "Revendre du matériel"
		D.MRPDetail = "Visez un objet qui vous appartient"
	end, function()
		local ent = cibleRevente(zclib.PointerSystem.Data.Pos)
		if not IsValid(ent) then return end

		net.Start("zgo2.Shop.Sell")
		net.WriteEntity(ent)
		net.SendToServer()
	end, function()
		local D = zclib.PointerSystem.Data
		ply.zgo2_LockSwep = CurTime() + 1
		local pm = D.PreviewModel
		if not IsValid(pm) then return end

		local ent = cibleRevente(D.Pos)
		local ok = IsValid(ent) and zgo2.Shop.IsItem[ent:GetClass()] and zclib.Player.IsOwner(ply, ent)

		D.MainColor = ok and zclib.colors["green01"] or zclib.colors["red01"]
		D.MRPValide = ok and true or false

		if ok then
			local pct = zgo2.config.Shop.Refund or 0
			D.MRPTitre = ent.PrintName or "Revendre du matériel"
			D.MRPDetail = U.Argent(MRP_GROWOP.Remboursement(ent)) .. " - " .. pct .. MRP_GROWOP.NB .. "% du prix"
				.. ((ent:GetClass() == "zgo2_seed") and ", au prorata des graines" or "")

			pm:SetModel(ent:GetModel())
			pm:SetColor(D.MainColor)
			pm:SetPos(ent:GetPos())
			pm:SetAngles(ent:GetAngles())
			pm:SetModelScale(ent:GetModelScale() or 1)
			pm:SetNoDraw(false)
		else
			D.MRPTitre = "Revendre du matériel"
			D.MRPDetail = "Visez un objet qui vous appartient"
			pm:SetNoDraw(true)
		end
	end, nil, function()
		if tientTablette() then timer.Simple(0, function() ouvrir(nil, true) end) end
	end)
end

function MRP_GROWOP.PoserTablette()
	if not zgo2.Multitool then return false end

	poserIcones()

	 
	 
	zgo2.Multitool.OpenMenu = ouvrir
	zgo2.Multitool.BuyItem = acheter
	zgo2.Multitool.SellItem = revendre

	 
	 
	local swep = weapons.GetStored(ARME)
	if swep then MRP_GROWOP.ReprendreArme(swep) end

	MRP_GROWOP.Tablette = { Ouvrir = ouvrir, Fermer = fermer, Acheter = acheter, Revendre = revendre,
		Panneau = function() return IsValid(menu) and menu or nil end }
	return true
end

