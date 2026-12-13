-- oink.industries
-- lua source: addons/mrp_methlab/lua/mrp_methlab/cl_plaques.lua















local E = MRP_METHLAB.E

local function caisse(plate, ent)
	local t, a, q = ent:GetMethType(), ent:GetMethAmount(), ent:GetMethQuality()

	if a <= 0 or t <= 0 then
		plate.title = "Caisse vide"
		plate.subtitle = "Capacité " .. E.Grammes(zmlab2.config.Crate.Capacity)
		plate.progress = nil
		plate.tone = nil
		return
	end

	plate.title = E.NomMeth(t)
	plate.subtitle = E.Grammes(a) .. ", qualité " .. q .. " %"
	plate.progress = a / zmlab2.config.Crate.Capacity
	plate.progressLabel = nil
	plate.tone = q < 40 and "warning" or nil
end

local function sachet(plate, ent)
	plate.title = E.NomMeth(ent:GetMethType())
	plate.subtitle = E.Grammes(ent:GetMethAmount()) .. ", qualité " .. ent:GetMethQuality() .. " %"
end

local function palette(plate, ent)
	local n = table.Count(ent.MethList or {})
	plate.subtitle = n == 0 and "Vide : poussez-y des caisses"
		or (n .. " caisse" .. (n > 1 and "s" or "") .. ", " .. tostring(ent.Money or ""))
	plate.progress = n / zmlab2.config.Palette.Limit
end

local function depot(plate, ent)
	local reste = ent:GetNextPurchase() - CurTime()
	plate.subtitle = "Appuyez sur " .. E.Touche() .. " pour commander"
	plate.progress = reste > 0 and (1 - reste / zmlab2.config.Storage.BuyInterval) or nil
end

local function plaque(plate, ent)
	local st = ent:GetProcessState()
	if st == 1 then
		plate.subtitle = "Liquide, à congeler"
		plate.tone = "info"
	elseif st == 2 then
		plate.subtitle = "Gelée, à casser sur la table"
		plate.tone = "success"
	else
		plate.subtitle = "Vide"
		plate.tone = nil
	end
end

 
local PLAQUES = {
	zmlab2_item_crate = function() return { icon = "box", title = "Caisse", update = caisse } end,
	zmlab2_item_meth = function() return { icon = "bag", title = "Meth", update = sachet, maxDist = 120 } end,
	zmlab2_item_palette = function() return { icon = "layers", title = zmlab2.language["palette_title"], update = palette } end,
	zmlab2_npc = function()
		return { icon = "money", title = MRP_METHLAB.NomPNJ, subtitle = "Rachète la meth, contre un point de livraison" }
	end,
	zmlab2_storage = function() return { icon = "bag", title = zmlab2.language["Storage"], update = depot } end,
	zmlab2_item_frezzertray = function()
		return { icon = "layers", title = "Plaque de congélation", update = plaque, maxDist = 90 }
	end,
}

MRP_METHLAB.Plaques = PLAQUES

function MRP_METHLAB.Attacher(ent)
	if not IsValid(ent) then return end

	local f = PLAQUES[ent:GetClass()]
	if not f then return end

	 
	if MRP.World.Get(ent) then return end

	MRP.World.Attach(ent, f())
end

local function rien() end

function MRP_METHLAB.PoserPlaques()
	local R = MRP_METHLAB.Remplacer

	 
	R("Meth.DrawHUD", zmlab2.Meth, "DrawHUD", rien)
	R("Palette.Draw", zmlab2.Palette, "Draw", rien)
	R("Storage.DrawUI", zmlab2.Storage, "DrawUI", rien)
	R("FrezzerTray.Draw", zmlab2.FrezzerTray, "Draw", rien)
	R("NPC.Draw", zmlab2.NPC, "Draw", function(NPC) NPC:DrawModel() end)

	 
	local function envelopper(nom, tbl)
		local orig = MRP_METHLAB.Garder(nom, tbl.Initialize)
		R(nom, tbl, "Initialize", function(ent, ...)
			if orig then orig(ent, ...) end
			MRP_METHLAB.Attacher(ent)
		end)
	end

	envelopper("Crate.Initialize", zmlab2.Crate)
	envelopper("Meth.Initialize", zmlab2.Meth)
	envelopper("Palette.Initialize", zmlab2.Palette)

	 
	 
	 
	 
	local thinkOrig = MRP_METHLAB.Garder("Palette.Think", zmlab2.Palette.Think)
	R("Palette.Think", zmlab2.Palette, "Think", function(Palette, ...)
		if Palette:GetNW2Bool("MRPTrunkHeld", false) then
			if Palette.ClientProps and next(Palette.ClientProps) then zmlab2.Palette.RemoveClientModels(Palette) end
			Palette.UpdateClientProps = true
			return
		end
		if thinkOrig then return thinkOrig(Palette, ...) end
	end)
	envelopper("NPC.Initialize", zmlab2.NPC)
	envelopper("Storage.Initialize", zmlab2.Storage)
	envelopper("FrezzerTray.Initialize", zmlab2.FrezzerTray)

	 
	for classe in pairs(PLAQUES) do
		for _, ent in ipairs(ents.FindByClass(classe)) do MRP_METHLAB.Attacher(ent) end
	end
end

 
 
 
 

hook.Add("MRP.Inventory.ItemDetail", "MRP_METHLAB.Palette", function(item)
	if item.class ~= "zmlab2_item_palette" or not zmlab2 or not zmlab2.config then return end

	local d = istable(item.data) and item.data or {}
	local n = tonumber(d.n) or 0
	if n == 0 then return "Vide" end

	local mult = MRP_METHLAB.MultiplicateurVente and MRP_METHLAB.MultiplicateurVente(LocalPlayer()) or 1

	return ("%d caisse%s - %s - %s"):format(n, n > 1 and "s" or "", E.Grammes(d.g), MRP.Money((tonumber(d.v) or 0) * mult))
end)


