-- oink.industries
-- lua source: addons/mrp_chasse/lua/mrp_chasse/sh_fusil.lua
























local C = MRP_Chasse

 
 
C.Munition = "mrp_chasse_cartouche"








C.Ameliorations = {
	{ id = "canon", nom = "Canon", icone = "weapon", precision = true,
	  description = "Un canon plus long porte la balle plus loin et la groupe mieux.",
	  effet = "portée", stat = "portee",
	  niveaux = {
		{ prix = 5000,  valeur = 1.35, nom = "Canon long" },
		{ prix = 15000, valeur = 1.75, nom = "Canon lourd" },
	  } },

	{ id = "munitions", nom = "Munitions", icone = "ammo", precision = true,
	  description = "Des balles pleines : plus de dégâts, un tir plus groupé.",
	  effet = "dégâts", stat = "degats",
	  niveaux = {
		{ prix = 4000,  valeur = 1.3, nom = "Balles pleines" },
		{ prix = 12000, valeur = 1.6, nom = "Pointes creuses" },
	  } },

	{ id = "lunette", nom = "Lunette", icone = "eye", precision = true,
	  description = "Grossit la cible, la reconnaît de plus loin et aide à viser juste.",
	  effet = "distance d'identification", stat = "ident",
	  niveaux = {
		{ prix = 4000,  valeur = 1.8, nom = "Lunette 2×" },
		{ prix = 12000, valeur = 2.6, nom = "Lunette 4×" },
		{ prix = 30000, valeur = 3.6, nom = "Lunette de précision" },
	  } },

	{ id = "stabilite", nom = "Crosse et garde-main", icone = "gauge", precision = true,
	  description = "L'arme bouge moins quand on vise.",
	  effet = "balancement", stat = "balancement",
	  niveaux = {
		{ prix = 3500,  valeur = 0.65, nom = "Garde-main stable" },
		{ prix = 11000, valeur = 0.4,  nom = "Crosse lestée" },
	  } },

	{ id = "silencieux", nom = "Modérateur de son", icone = "moon",
	  description = "Le coup de feu porte moins loin : le gibier voisin ne détale pas.",
	  effet = "bruit du tir", stat = "bruit",
	  niveaux = {
		{ prix = 6000,  valeur = 0.6,  nom = "Modérateur" },
		{ prix = 16000, valeur = 0.35, nom = "Silencieux de chasse" },
	  } },

	{ id = "souffle", nom = "Sang-froid", icone = "heart", global = true,
	  description = "Retenir son souffle plus longtemps en visant (touche de sprint), quel que soit le fusil.",
	  effet = "souffle retenu", stat = "souffle",
	  niveaux = {
		{ prix = 3000, valeur = 1.5, nom = "Respiration calme" },
		{ prix = 9000, valeur = 2.2, nom = "Sang-froid" },
	  } },

	{ id = "appeaux", nom = "Appeaux", icone = "mic", global = true,
	  description = "La trompe porte plus loin, le gibier est plus nombreux et plus beau.",
	  effet = "gibier", stat = "appeaux",
	  niveaux = {
		{ prix = 3000,  valeur = 1.25, nom = "Appeau en bois" },
		{ prix = 9000,  valeur = 1.5,  nom = "Appeaux assortis" },
		{ prix = 22000, valeur = 1.8,  nom = "Appeau électronique" },
	  } },
}

C.AmelioParId = {}
for i, a in ipairs(C.Ameliorations) do
	a.ordre = i
	C.AmelioParId[a.id] = a
end



















C.Fusils = {
	{ id = "browning", nom = "Browning Citori", court = "Browning",
	  classe = "mrp_chasse_fusil", base = "tfa_mw19_charlie725", prix = 0, calibre = 1, icone = "vgui/entities/mg_charlie725",
	  gibier = "Lapin, lièvre, écureuil, canard, faisan",
	  description = "Le superposé de tout chasseur : deux coups, léger, pour le petit et le moyen gibier.",
	  stats = { portee = 1, degats = 1, dispersion = 1, balancement = 1, bruit = 1, cadence = 1 },
	  prix_mult = 1,
	  pieces = {
		canon = { { "mw19_attachment_vm_sh_charlie725_barrel_mid" }, { "mw19_attachment_vm_sh_charlie725_barrel_long" } },
		munitions = { { "mw19_att_ammo_slugs" }, { "mw19_att_ammo_slugs" } },
		lunette = { { "mw19_att_vm_charlie725_2x_west01" }, { "mw19_att_vm_4x_west01_tall" }, { "mw19_att_vm_charlie725_scope_mike14" } },
		stabilite = { { "mw19_attachment_vm_sh_charlie725_forendstable" },
			{ "mw19_attachment_vm_sh_charlie725_forendstable", "mw19_attachment_vm_sh_charlie725_stockstable" } },
		silencieux = { { "mw19_attachment_vm_sh_charlie725_silencer01" }, { "mw19_attachment_vm_sh_charlie725_silencer03" } },
	  } },

	{ id = "lee", nom = "Lee-Enfield No. 4", court = "Lee-Enfield",
	  classe = "mrp_chasse_fusil_lee", base = "tfa_mw19_lee", prix = 12000, calibre = 2, icone = "vgui/entities/mg_lee",
	  gibier = "Chevreuil, renard, coyote, sanglier, lynx",
	  description = "Carabine à verrou et chargeur de dix : porte plus loin, frappe plus fort.",
	  stats = { portee = 1.6, degats = 1.35, dispersion = 0.85, balancement = 1.1, bruit = 1.15, cadence = 3 },
	  prix_mult = 1.3,
	  noms = { canon = "Canon et culasse", stabilite = "Bois et bretelle" },
	  pieces = {
		munitions = { { "mw19_att_perk_fmj" }, { "mw19_att_perk_fmj" } },
		lunette = { { "mw19_att_vm_2x_west01" }, { "mw19_att_vm_4x_west01_tall" }, { "mw19_att_vm_scope_mike14" } },
		silencieux = { { "mw19_att_vm_silencer01_s" }, { "mw19_att_vm_silencer03_s" } },
	  } },

	{ id = "remington", nom = "Remington 700", court = "Remington",
	  classe = "mrp_chasse_fusil_remington", base = "tfa_mw19_romeo700", prix = 30000, calibre = 3, icone = "vgui/entities/mg_romeo700",
	  gibier = "Cerf, loup, ours, puma",
	  description = "La carabine du gros gibier : longue portée, balle lourde, un coup à la fois.",
	  stats = { portee = 2.3, degats = 1.8, dispersion = 0.7, balancement = 1.25, bruit = 1.3, cadence = 3.5 },
	  prix_mult = 1.8,
	  pieces = {
		canon = { { "mw19_attachment_vm_sn_romeo700_barlong" }, { "mw19_attachment_vm_sn_romeo700_barhvy" } },
		munitions = { { "mw19_att_perk_fmj" }, { "mw19_att_perk_fmj" } },
		lunette = { { "mw19_att_vm_2x_west01" }, { "mw19_att_vm_4x_west01_tall" }, { "mw19_att_vm_scope_mike14" } },
		stabilite = { { "mw19_attachment_vm_sn_romeo700_stockhvy" },
			{ "mw19_attachment_vm_sn_romeo700_stockhvy", "mw19_attachment_vm_sn_romeo700_bipodgrip" } },
		silencieux = { { "mw19_att_vm_silencer02" }, { "mw19_att_vm_silencer05" } },
	  } },

	{ id = "arbalete", nom = "Arbalète de chasse", court = "Arbalète",
	  classe = "mrp_chasse_fusil_arbalete", base = "tfa_mw19_crossbow", prix = 18000, calibre = 0, icone = "vgui/entities/mg_crossbow",
	  gibier = "Tout gibier, sans abîmer la peau ni faire fuir les voisins",
	  description = "Presque muette : les bêtes d'à côté ne relèvent pas la tête. Portée courte, un carreau à la fois.",
	  stats = { portee = 0.8, degats = 1.6, dispersion = 1.1, balancement = 0.9, bruit = 0.08, cadence = 5 },
	  prix_mult = 1.5,
	  noms = { canon = "Branches et corde", munitions = "Carreaux" },
	  sans = { silencieux = true },
	  pieces = {
		canon = { { "mw19_attachment_vm_sn_crossbow_arms_heavy" },
			{ "mw19_attachment_vm_sn_crossbow_arms_heavy", "mw19_attachment_vm_sn_crossbow_wire_heavy" } },
		munitions = { { "mw19_attachment_vm_sn_crossbow_mag_skullbolt" }, { "mw19_attachment_vm_sn_crossbow_mag_skullbolt" } },
		lunette = { { "mw19_att_vm_2x_west01" }, { "mw19_att_vm_4x_west01_tall" }, { "mw19_attachment_vm_sn_crossbow_scope" } },
		stabilite = { { "mw19_attachment_vm_sn_crossbow_stock_heavy" },
			{ "mw19_attachment_vm_sn_crossbow_stock_heavy", "mw19_attachment_vm_sn_crossbow_vertgrip01" } },
	  } },
}

C.FusilParId, C.FusilParClasse = {}, {}
for i, f in ipairs(C.Fusils) do
	f.ordre = i
	f.pieces = f.pieces or {}
	f.noms = f.noms or {}
	f.sans = f.sans or {}
	C.FusilParId[f.id] = f
	C.FusilParClasse[f.classe] = f
end

 
C.Fusil = { classe = C.Fusils[1].classe, base = C.Fusils[1].base, munition = C.Munition }

 
function C.FusilA(f, aid)
	local a = C.AmelioParId[aid]
	return a ~= nil and not f.sans[aid]
end






function C.AmelioId(f, aid)
	local a = C.AmelioParId[aid]
	if not a or a.global or not f or f.id == "browning" then return aid end
	return f.id .. "_" .. aid
end

 
function C.AchatId(f) return "fusil_" .. f.id end
C.ActifId = "fusil_actif"

 
function C.AmelioNom(f, aid)
	local a = C.AmelioParId[aid]
	return (f and f.noms[aid]) or (a and a.nom) or aid
end

 
function C.ToutesAmeliorations()
	local out, seen = {}, {}
	for _, f in ipairs(C.Fusils) do
		for _, a in ipairs(C.Ameliorations) do
			local id = C.AmelioId(f, a.id)
			if C.FusilA(f, a.id) and not seen[id] then
				seen[id] = true
				local niveaux = {}
				local mult = a.global and 1 or (f.prix_mult or 1)
				for n, lv in ipairs(a.niveaux) do
					niveaux[n] = { prix = math.Round(lv.prix * mult / 100) * 100, valeur = lv.valeur, nom = lv.nom }
				end
				out[#out + 1] = {
					id = id, type = a.id, fusil = not a.global and f.id or nil, icone = a.icone,
					nom = a.global and a.nom or (C.AmelioNom(f, a.id) .. " - " .. f.court),
					description = a.description, niveaux = niveaux,
				}
			end
		end
		if f.prix > 0 then
			out[#out + 1] = { id = C.AchatId(f), achat = f.id, icone = "weapon", nom = f.nom,
				description = f.description, niveaux = { { prix = f.prix, valeur = 1, nom = "Acheté" } } }
		end
	end
	return out
end

 
 
 

 
function C.NiveauNW(ply, id)
	if not IsValid(ply) then return 0 end
	return ply:GetNW2Int("mrp_chasse.n_" .. id, 0)
end

 
function C.Palier(id, n)
	local M = MRP.Metiers
	if M and M.Palier then
		local p = M.Palier(C.Metier, id, n)
		if p then return p end
	end
	for _, d in ipairs(C.ToutesAmeliorationsCache or {}) do
		if d.id == id then return d.niveaux[n] end
	end
	return nil
end
C.ToutesAmeliorationsCache = C.ToutesAmeliorations()

 
function C.ValeurNiveau(id, n)
	if not n or n <= 0 then return 1 end
	local p = C.Palier(id, n)
	return p and p.valeur or 1
end

 
function C.ValeurNW(ply, id)
	return C.ValeurNiveau(id, C.NiveauNW(ply, id))
end

 
function C.PossedeNW(ply, f)
	if not f then return false end
	return f.prix <= 0 or C.NiveauNW(ply, C.AchatId(f)) > 0
end

 
function C.FusilActifNW(ply)
	local f = C.Fusils[IsValid(ply) and ply:GetNW2Int("mrp_chasse.fusil", 1) or 1] or C.Fusils[1]
	if not C.PossedeNW(ply, f) then f = C.Fusils[1] end
	return f
end

 
function C.FusilDeArme(wep)
	return IsValid(wep) and C.FusilParClasse[wep:GetClass()] or nil
end

 
function C.FusilEnMain(ply)
	if not IsValid(ply) then return nil end
	local wep = ply:GetActiveWeapon()
	local f = C.FusilDeArme(wep)
	if f then return wep, f end
	return nil
end

 
function C.FusilPorte(ply)
	if not IsValid(ply) then return nil end
	for _, f in ipairs(C.Fusils) do
		local w = ply:GetWeapon(f.classe)
		if IsValid(w) then return w, f end
	end
	return nil
end

 
 
 






function C.Posture(ply)
	if MRP_Prone and MRP_Prone.IsProne and MRP_Prone.IsProne(ply) then return "allonge" end
	if ply:Crouching() then return "accroupi" end
	return "debout"
end

C.PostureMult = { debout = 1, accroupi = 0.5, allonge = 0.22 }

 
 
 

 
function C.NiveauxDe(ply, f)
	local out = {}
	for _, a in ipairs(C.Ameliorations) do
		out[a.id] = C.FusilA(f, a.id) and C.NiveauNW(ply, C.AmelioId(f, a.id)) or 0
	end
	return out
end

 
function C.ProgresPrecision(f, niveaux)
	local fait, total = 0, 0
	for _, a in ipairs(C.Ameliorations) do
		if a.precision and C.FusilA(f, a.id) then
			total = total + #a.niveaux
			fait = fait + math.Clamp(niveaux[a.id] or 0, 0, #a.niveaux)
		end
	end
	return total > 0 and fait / total or 0
end






function C.FicheFusil(ply, f, niveaux)
	if istable(f) and not f.classe then niveaux, f = f, nil end  
	f = f or C.FusilActifNW(ply)
	niveaux = niveaux or C.NiveauxDe(ply, f)
	local st = f.stats

	local function val(aid)
		if not C.FusilA(f, aid) then return 1 end
		return C.ValeurNiveau(C.AmelioId(f, aid), niveaux[aid] or 0)
	end

	local d0, d1 = C.Num("dispersion_nu"), C.Num("dispersion_fin")
	local progres = C.ProgresPrecision(f, niveaux)
	local souffleN = niveaux.souffle
	if souffleN == nil then souffleN = C.NiveauNW(ply, "souffle") end
	local appeauxN = niveaux.appeaux
	if appeauxN == nil then appeauxN = C.NiveauNW(ply, "appeaux") end

	return {
		portee = math.Round(C.Num("portee") * st.portee * val("canon")),
		degats = math.Round(C.Num("degats") * st.degats * val("munitions")),
		dispersion = Lerp(progres, d0, math.min(d1, d0)) * st.dispersion,
		precision = progres,
		ident = math.Round(C.Num("ident_portee") * val("lunette")),
		balancement = C.Num("balancement_nu") * st.balancement * val("stabilite"),
		souffle = C.Num("souffle_duree") * C.ValeurNiveau("souffle", souffleN),
		bruit = math.Round(C.Num("bruit") * st.bruit * val("silencieux")),
		appeaux = C.ValeurNiveau("appeaux", appeauxN),
		cadence = C.Num("cadence") * (st.cadence or 1),
	}
end

 
function C.PiecesPour(f, niveaux)
	local out, seen = {}, {}
	for _, a in ipairs(C.Ameliorations) do
		local liste = f.pieces[a.id]
		local n = liste and C.FusilA(f, a.id) and (niveaux[a.id] or 0) or 0
		for _, att in ipairs(n > 0 and liste[math.min(n, #liste)] or {}) do
			if not seen[att] then seen[att] = true out[#out + 1] = att end
		end
	end
	return out
end







function C.QualiteArme(fusil, e)
	local cal = fusil and fusil.calibre
	if not cal or cal <= 0 or not e then return 1 end
	local ecart = math.abs(cal - (e.arme or 1))
	if ecart <= 0 then return 1 end
	return 0.5 ^ ecart
end

 
function C.EcartArme(fusil, e)
	local cal = fusil and fusil.calibre
	if not cal or cal <= 0 or not e then return nil end
	if cal > (e.arme or 1) then return "trop grosse" end
	if cal < (e.arme or 1) then return "trop petite" end
end

 
function C.GibierDuFusil(f)
	if not f then return "" end
	if (f.calibre or 0) <= 0 then return f.gibier or "" end
	local noms = {}
	for _, e in ipairs(C.Especes or {}) do
		if e.actif and (e.arme or 1) == f.calibre then noms[#noms + 1] = e.nom end
	end
	if #noms == 0 then return f.gibier or "" end
	return table.concat(noms, ", ")
end

 
function C.FusilsPour(e)
	local out = {}
	for _, f in ipairs(C.Fusils) do
		if (f.calibre or 0) == (e.arme or 1) then out[#out + 1] = f.nom end
	end
	for _, f in ipairs(C.Fusils) do
		if (f.calibre or 0) <= 0 then out[#out + 1] = f.nom end
	end
	return out
end


