-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/sh_cours.lua





















MRP_GROWOP = MRP_GROWOP or {}
MRP_GROWOP.Cours = MRP_GROWOP.Cours or {}

local Co = MRP_GROWOP.Cours

 
 
Co.Taux = Co.Taux or {}
Co.Avant = Co.Avant or {}

Co.UNITES = 1000    

local HERBE = { zgo2_jar = true, zgo2_weedblock = true }

 
function Co.Cle(data)
	if not istable(data) then return nil end
	local classe = data[1]

	if HERBE[classe] then
		local plante = zgo2.Plant.GetData(data[2])
		return "herbe:" .. tostring(plante and plante.uniqueid or data[2])
	end
	if classe == "zmlab2_item_crate" then return "meth:" .. tostring(data[2]) end

	return tostring(classe) .. ":" .. tostring(data[2])
end

 
function Co.CoursDe(marche, cle)
	local t = Co.Taux[marche]
	if t and t[cle] then return t[cle] end
	local m = zgo2.Marketplace.List[marche]
	return m and (m.buy_rate or 100) or 100
end

 
function Co.Nuit(cle)
	local N = MRP_Nuit
	if not (N and N.Taux) or not isstring(cle) then return 1 end
	if string.StartWith(cle, "herbe:") then return N.Taux("herbe") end
	if string.StartWith(cle, "meth:") then return N.Taux("meth") end
	return 1
end

 
 
function Co.TauxDe(marche, cle)
	return Co.CoursDe(marche, cle) * Co.Nuit(cle)
end

 
function Co.Valeur(marche, data, qte)
	local cfg = zgo2.Cargo.Get(data[1])
	if not cfg then return 0 end
	return cfg.GetSellValue(data) * (qte or cfg.GetAmount(data)) * Co.TauxDe(marche, Co.Cle(data)) / 100
end

 
 
 
 
 
function Co.Drogues(ply)
	local vues, liste = {}, {}

	for _, cfg in pairs(zgo2.Cargo.List or {}) do
		if not isfunction(cfg.GetAll) then continue end
		local ok, variantes = pcall(cfg.GetAll)
		if not ok or not istable(variantes) then continue end

		for _, data in pairs(variantes) do
			local cle = Co.Cle(data)
			if not cle or vues[cle] then continue end
			if IsValid(ply) and cfg.CanSell and not cfg.CanSell(data, ply) then continue end
			vues[cle] = true

			liste[#liste + 1] = {
				cle = cle,
				nom = cfg.GetName and cfg.GetName(data) or cle,
				data = data,
				prix = (cfg.GetSellValue(data) or 0) * Co.UNITES,
			}
		end
	end

	 
	 
	table.sort(liste, function(a, b)
		local fa, fb = a.cle:match("^[^:]*"), b.cle:match("^[^:]*")
		if fa ~= fb then return fa < fb end
		if a.prix ~= b.prix then return a.prix < b.prix end
		return tostring(a.nom) < tostring(b.nom)
	end)
	return liste
end

 
 
 
 
 
 

Co.NET = "mrp_growop.Cours"
Co.NET_DEMANDE = "mrp_growop.CoursDemande"

function Co.Ecrire(marches)
	net.WriteUInt(#marches, 6)
	for _, id in ipairs(marches) do
		net.WriteUInt(id, 10)
		local t, a = Co.Taux[id] or {}, Co.Avant[id] or {}
		net.WriteUInt(math.min(table.Count(t), 255), 8)
		local n = 0
		for cle, taux in pairs(t) do
			n = n + 1
			if n > 255 then break end
			net.WriteString(cle)
			net.WriteUInt(math.Clamp(taux, 0, 255), 8)
			net.WriteUInt(math.Clamp(a[cle] or taux, 0, 255), 8)
		end
	end
end

function Co.Lire()
	for _ = 1, net.ReadUInt(6) do
		local id = net.ReadUInt(10)
		local t, a = {}, {}
		for _ = 1, net.ReadUInt(8) do
			local cle = net.ReadString()
			t[cle] = net.ReadUInt(8)
			a[cle] = net.ReadUInt(8)
		end
		Co.Taux[id], Co.Avant[id] = t, a
	end
end

 
 
 
function Co.ProchainChangement(marche)
	local m = zgo2.Marketplace.List[marche]
	local intervalle = zgo2.config.Marketplace.Sell.Interval
	local depuis = zgo2.Marketplace.LastUpdateRate or CurTime()
	local retard = m and (intervalle / 1500) * m.pos.x or 0

	local t = depuis + retard
	while t <= CurTime() do t = t + intervalle end
	return t
end

 
 
 
 
 
 
 
 
 
 
 
 
 

local function thcDe(data)
	local t = tonumber(data and data[4])
	if t and t > 0 then return t end
end

local function thcBase(id)
	local p = zgo2.Plant.GetData(id)
	return p and p.weed and tonumber(p.weed.thc) or 50
end

function MRP_GROWOP.PoserCargaisonTHC()
	local cfg = zgo2 and zgo2.Cargo and zgo2.Cargo.Get and zgo2.Cargo.Get("zgo2_weedblock")
	if not istable(cfg) or cfg.mrp_thc then return end
	cfg.mrp_thc = true

	local getData, merge, preSave, postLoad, valeur =
		cfg.GetData, cfg.Merge, cfg.PreSave, cfg.PostLoad, cfg.GetSellValue

	if getData then
		cfg.GetData = function(ent, ...)
			local d = getData(ent, ...)
			if istable(d) and IsValid(ent) and ent.mrp_thc then d[4] = ent.mrp_thc end
			return d
		end
	end

	if merge then
		cfg.Merge = function(a, b, ...)
			local d = merge(a, b, ...)
			local ta, tb = thcDe(a), thcDe(b)
			if istable(d) and (ta or tb) then
				local ga, gb = tonumber(a[3]) or 0, tonumber(b[3]) or 0
				ta, tb = ta or thcBase(a[2]), tb or thcBase(b[2])
				d[4] = (ga + gb) > 0 and (ta * ga + tb * gb) / (ga + gb) or ta
			end
			return d
		end
	end

	if preSave then
		cfg.PreSave = function(data, ...)
			local d = preSave(data, ...)
			if istable(d) and thcDe(data) then d[4] = thcDe(data) end
			return d
		end
	end

	if postLoad then
		cfg.PostLoad = function(data, ...)
			local d = postLoad(data, ...)
			if istable(d) and thcDe(data) then d[4] = thcDe(data) end
			return d
		end
	end

	if valeur then
		cfg.GetSellValue = function(data, ...)
			local v = valeur(data, ...) or 0
			local t = thcDe(data)
			if t and MRP_GROWOP.FacteurTHC then v = v * MRP_GROWOP.FacteurTHC(data[2], t) end
			return v
		end
	end
end

