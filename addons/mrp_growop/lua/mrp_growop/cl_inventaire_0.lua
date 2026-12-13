-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/cl_inventaire.lua






local FORMES = MRP_GROWOP.FormesInventaire
local pret = MRP_GROWOP.HerbePrete
local NB = "\194\160"    

 
local function variete(w)
	if not pret() or w == nil then return nil end
	return zgo2.Plant.GetData(w)
end

local function grammes(n)
	return MRP.Number(math.Round(tonumber(n) or 0)) .. NB .. ((zgo2.config and zgo2.config.UoM) or "g")
end

 
hook.Add("MRP.Inventory.ItemDetail", "MRP_GROWOP.Herbe", function(item)
	local f = FORMES[item.class]
	if not f or not pret() then return end

	local d = istable(item.data) and item.data or {}
	local v = variete(d.w)
	local parts = { f.nom }

	if item.class == "zgo2_weedblock" then
		parts[#parts + 1] = grammes(zgo2.config.Packer and zgo2.config.Packer.Capacity)
	elseif item.class == "zgo2_seed" then
		parts[1] = (MRP.Number(d.c or 0)) .. NB .. "graines"
	elseif item.class == "zgo2_edible" then
		if v then parts[#parts + 1] = zgo2.Plant.GetName(d.w) end
	elseif v then
		parts[#parts + 1] = grammes(d.a)
		parts[#parts + 1] = "THC" .. NB .. MRP.Number(d.t or 0) .. NB .. "%"
	end

	return table.concat(parts, " - ")
end)

 
 
hook.Add("MRP.Inventory.CardModel", "MRP_GROWOP.Herbe", function(ent, item)
	if not FORMES[item.class] or not pret() then return end

	local d = istable(item.data) and item.data or {}
	local v = variete(d.w)
	if not v then return end

	if item.class == "zgo2_seed" then
		if zgo2.Seed and zgo2.Seed.UpdateMaterial then zgo2.Seed.UpdateMaterial(ent, v, false) end
		return
	end

	if item.class == "zgo2_jar" then
		for i = 0, 4 do ent:SetBodygroup(i, 0) end

		local poids = tonumber(d.a) or 0
		if poids > 0 then
			local n = math.Clamp(math.Round((5 / math.max(1, zgo2.config.Jar.Capacity)) * poids), 1, 5)
			for i = 0, n - 1 do ent:SetBodygroup(i, 1) end
		end
	elseif item.class == "zgo2_edible" then
		ent:SetBodygroup(0, 1)
	end

	zgo2.Plant.UpdateMaterial(ent, v, nil, zgo2.Plant.IsDried and zgo2.Plant.IsDried(ent) or nil)
end)

