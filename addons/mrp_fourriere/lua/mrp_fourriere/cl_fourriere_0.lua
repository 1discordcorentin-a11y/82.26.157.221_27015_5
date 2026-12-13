-- oink.industries
-- lua source: addons/mrp_fourriere/lua/mrp_fourriere/cl_fourriere.lua







local F = MRP_Fourriere

 
 
 

local function aimedCar()
	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() or me:InVehicle() then return nil end

	local tr = util.TraceLine({
		start = me:GetShootPos(),
		endpos = me:GetShootPos() + me:GetAimVector() * F.Reach(),
		filter = me,
		mask = MASK_SHOT,
	})

	return F.VehicleOf(tr.Entity)
end

local function act(action, motif)
	net.Start("mrp_fourriere.Act")
		MRP.Net.WriteString(action, 8)
		if action == "pose" then MRP.Net.WriteString(motif or "", 64) end
	net.SendToServer()
end

 
local function poser()
	local motifs = F.Motifs()
	if #motifs == 0 then return act("pose") end

	MRP.Choose("Motif du sabot", motifs, function(_, label) act("pose", label) end,
		{ subtitle = "Le propriétaire le lira en voulant repartir." })
end

 
 
 

local function registerTiles()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_fourriere.pose", {
		label = "Poser un sabot",
		icon  = "lock",
		order = 20,
		canSee = function()
			if not F.CanClamp(LocalPlayer()) then return false end

			local car = aimedCar()

			return IsValid(car) and not F.IsClamped(car) and F.InZone(car:GetPos())
		end,
		run = poser,
	})

	MRP_Context.Provide("mrp_fourriere.retire", {
		label = "Retirer le sabot",
		icon  = "close",
		order = 21,
		canSee = function()
			if not F.CanClamp(LocalPlayer()) then return false end

			local car = aimedCar()

			return IsValid(car) and F.IsClamped(car)
		end,
		run = function() act("retire") end,
	})
end

hook.Add("InitPostEntity", "mrp_fourriere.Tiles", function() timer.Simple(0, registerTiles) end)
registerTiles()

 
 
 

net.Receive("mrp_fourriere.Open", function()
	local car = net.ReadEntity()
	local price = net.ReadUInt(20)
	local motif = MRP.Net.ReadString(64)
	if not IsValid(car) then return end

	local amount = DarkRP and DarkRP.formatMoney(price) or ("$" .. price)

	MRP.Confirm("Fourrière",
		("Votre voiture est à la fourrière : un sabot bloque sa roue avant, le moteur ne démarre pas. %s"
			.. "Payez %s pour qu'il soit retiré."):format(motif ~= "" and ("Motif\194\160: " .. motif .. ". ") or "", amount),
		function()
			net.Start("mrp_fourriere.Pay")
				net.WriteEntity(car)
			net.SendToServer()
		end,
		{ confirmLabel = "Payer " .. amount, cancelLabel = "Plus tard" })
end)

 
 
 

local forced = false

 
function F.ToggleZone()
	forced = not forced

	if not F.HasZones() then
		MRP.Notify("Aucune fourrière active : posez-en une dans l'éditeur de pose.", "warning")
	else
		MRP.Notify(forced and "Contour des fourrières affiché." or "Contour des fourrières masqué.", "info")
	end
end

hook.Add("PostDrawTranslucentRenderables", "mrp_fourriere.Zone", function(depth, sky)
	if depth or sky then return end

	 
	 
	 
	if not forced then return end

	 
	for _, z in ipairs(F.ZoneList()) do
		render.DrawWireframeBox(vector_origin, angle_zero, z.mins, Vector(z.maxs.x, z.maxs.y, z.mins.z + 40), MRP.Color.Primary, true)
	end
end)

