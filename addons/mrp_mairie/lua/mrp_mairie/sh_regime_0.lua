-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/sh_regime.lua






















local M = MRP_Mairie

M.Regimes = {
	democratie = { label = "Démocratie", titre = nil,         icon = "flag" },
	dictature  = { label = "Dictature",  titre = "Dictateur", icon = "warning" },
}

 
function M.Regime()
	if not M.RegimeActif() then return "" end

	local r = GetGlobal2String("MRP.MairieRegime", "")

	return M.Regimes[r] and r or ""
end

function M.EstDictature() return M.Regime() == "dictature" end
function M.EstDemocratie() return M.Regime() == "democratie" end

function M.RegimeLabel(r)
	local d = M.Regimes[r or M.Regime()]
	return d and d.label or ""
end

 
function M.TitreRegime()
	local d = M.Regimes[M.Regime()]
	return d and d.titre or nil
end

 
 
 
function M.RegimeEffets(r)
	r = r or M.Regime()

	local t = {}

	if r == "dictature" then
		t[#t + 1] = ("Impôt jusqu'à %d %%, mises à prix jusqu'à %s"):format(M.DictImpotMax(), MRP.Money(M.DictMisePrixMax()))
		t[#t + 1] = M.DictCouvreFeu() > 0 and ("Couvre-feu jusqu'à %s"):format(MRP.Clock(M.DictCouvreFeu()))
			or "Couvre-feu sans limite de durée"
		local mandats = M.MandatsActifs and M.MandatsActifs()
		t[#t + 1] = mandats and "Avis de recherche et mandats sur ordre du dictateur" or "Avis de recherche sur ordre du dictateur"
		t[#t + 1] = "Pas de destitution : le mandat ne tombe qu'avec lui"
		if M.DictPrimeTete() > 0 then
			t[#t + 1] = ("Prime de %s pour qui le fait tomber"):format(MRP.Money(M.DictPrimeTete()))
		end
	elseif r == "democratie" then
		if M.DemoBonusPaie() > 0 then t[#t + 1] = ("+%d %% sur les salaires des habitants"):format(M.DemoBonusPaie()) end
		t[#t + 1] = ("Impôt plafonné à %d %%"):format(M.TauxMaxBase())
		t[#t + 1] = ("Prime aux services de %s"):format(MRP.Money(M.DemoPrimeMontant()))
		if M.DestitutionActive() then t[#t + 1] = "Les habitants peuvent voter sa destitution au guichet" end
		if not M.DemoOrdresMaire() then t[#t + 1] = "Le maire tranche les demandes des agents, sans en lancer" end
	end

	return t
end

