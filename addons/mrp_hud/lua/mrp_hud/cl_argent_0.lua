-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_argent.lua














local CLASS = "spawned_money"

local function montant(ent)
	local n = ent.Getamount and ent:Getamount() or 0

	return DarkRP and DarkRP.formatMoney and DarkRP.formatMoney(n) or (MRP.Number(n) .. " $")
end

local function etat(plate, ent)
	local n = ent.Getamount and ent:Getamount() or 0

	if plate.m_amount == n then return end

	plate.m_amount = n
	plate.title = montant(ent)
end

local function attacher(ent)
	if MRP.World.Get(ent) then return end

	MRP.World.Attach(ent, {
		title = montant(ent),
		icon = "money",
		center = true,
		update = etat,
	})
end

local function modeleSeul(self) self:DrawModel() end

local function poser()
	local stored = scripted_ents.GetStored(CLASS)
	if stored and stored.t then stored.t.Draw = modeleSeul end

	for _, ent in ipairs(ents.FindByClass(CLASS)) do
		ent.Draw = modeleSeul
		attacher(ent)
	end
end

 
hook.Add("OnEntityCreated", "MRP_HUD.Argent", function(ent)
	if not IsValid(ent) or ent:GetClass() ~= CLASS then return end

	ent.Draw = modeleSeul

	timer.Simple(0, function()
		if IsValid(ent) then attacher(ent) end
	end)
end)

 
hook.Add("InitPostEntity", "MRP_HUD.Argent", poser)
if IsValid(LocalPlayer()) then poser() end

