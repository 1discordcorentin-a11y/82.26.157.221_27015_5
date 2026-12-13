-- oink.industries
-- lua source: addons/mrp_livreur/lua/mrp_livreur/cl_fx.lua









local L = MRP_Livreur

local function fx(name)
	return MRP.Fx and isfunction(MRP.Fx[name]) and MRP.Fx[name] or nil
end

local function call(name, ...)
	local f = fx(name)
	if not f then return false end
	local ok, err = pcall(f, ...)
	if not ok then ErrorNoHalt("[mrp_livreur] MRP.Fx." .. name .. " : " .. tostring(err) .. "\n") end
	return ok
end

local TONE_KIND = { ok = "success", record = "success", rare = "brand", ko = "danger", success = "success", warning = "warning" }

L.FxHandlers = {
	money = function(d)
		if not call("Money", d.amount or 0, { motif = d.motif }) then
			MRP.Notify(("+%s - %s"):format(MRP.Money(d.amount or 0), d.motif or "Livraison"), "success", 4)
		end
	end,

	stamp = function(d)
		if not call("Stamp", d.text or "", d.tone or "ok") then
			MRP.Notify(d.text or "", TONE_KIND[d.tone] or "info", 4)
		end
	end,

	combo = function(d)
		call("Combo", d.n or 2, d.label or "")
	end,

	burst = function(d)
		if not isvector(d.pos) then return end
		call("Burst", d.pos, d.genre or "poussiere", { petit = d.petit })
	end,

	float = function(d)
		if not isvector(d.pos) then return end
		if not call("FloatText", d.pos + Vector(0, 0, 24), d.text or "", { tone = d.tone }) then
			 
			if LocalPlayer():GetPos():DistToSqr(d.pos) < 1500 * 1500 then
				MRP.Notify(d.text or "", TONE_KIND[d.tone] or "info", 3)
			end
		end
	end,

	 
	tip = function(d)
		if not isvector(d.pos) then return end
		sound.Play("ambient/levels/labs/coinslot1.wav", d.pos, 70, 110)
		call("Burst", d.pos + Vector(0, 0, 12), "billets", {})
		if not call("FloatText", d.pos + Vector(0, 0, 36), ("+%s de pourboire"):format(MRP.Money(d.amount or 0)), { tone = "success" }) then
			MRP.Notify(("Pourboire : +%s"):format(MRP.Money(d.amount or 0)), "success", 4)
		end
	end,

	card = function(d)
		if not call("Card", { titre = d.titre, sous_titre = d.sous_titre, rarete = d.rarete, modele = d.modele }) then
			MRP.Notify(("Colis mystère : %s"):format(d.titre or "?"), "brand", 6)
		end
	end,

	shake = function(d)
		call("Shake", d.force or 1, d.duree or 0.3)
	end,

	say = function(d)
		MRP.Notify(d.text or "", "info", 6)
	end,
}

net.Receive("mrp_livreur.Fx", function()
	local kind = net.ReadString()
	local data = net.ReadTable() or {}
	local h = L.FxHandlers[kind]
	if h then h(data) end
end)

