-- oink.industries
-- lua source: addons/mrp_gold/lua/mrp_gold/sh_events.lua
























MRP_Gold = MRP_Gold or {}

 
 
 
if not MRP_Events or not MRP_Events.RegisterEffect then return end

 
 
 
local MAX_G = 0.2

MRP_Events.RegisterEffect({
	id = "gold", label = "Gold", icon = "gold",

	help = "Versé au joueur qui l'emporte, EN POCHE, donc exposé jusqu'à ce " ..
		"qu'il rentre le déposer. Le montant est tiré entre les deux bornes ; " ..
		"les mettre à la même valeur donne une somme fixe. Un évènement " ..
		"rapporte de l'ordre de 0,005 à 0,02 G.",

	 
	 
	 
	moments = { take = true },

	fields = {
		{ key = "min", type = "number", label = "Minimum",
			min = 0, max = MAX_G, default = 0.005, decimals = 4, suffix = " G" },
		{ key = "max", type = "number", label = "Maximum",
			min = 0, max = MAX_G, default = 0.02, decimals = 4, suffix = " G" },
	},

	run = SERVER and function(ctx, fx)
		if not IsValid(ctx.player) then return end
		if not MRP_Gold.Disponible() then return end

		 
		 
		 
		local bas  = math.floor((tonumber(fx.min) or 0) * MRP_Gold.UG)
		local haut = math.floor((tonumber(fx.max) or 0) * MRP_Gold.UG)

		if haut < bas then bas, haut = haut, bas end

		local ug = math.random(bas, haut)

		if ug <= 0 then return end

		 
		 
		 
		 
		 
		 
		 
		 
		 
		 
		if not IsValid(ctx.ent) or not ctx.ent.GetCreationID then
			ErrorNoHalt("[mrp_gold] effet « gold » sans entite : aucun versement\n")

			return
		end

		local tx = ("event:%s:%d"):format(
			ctx.event and ctx.event.id or "?", ctx.ent:GetCreationID())

		MRP_Gold.Emettre(ctx.player, ug, "event", true, tx,
			ctx.event and ctx.event.name or nil, nil,
			function(ok, data)
				if not IsValid(ctx.player) then return end

				if not ok then
					 
					 
					 
					 
					return
				end

				if data.statut ~= "ok" then return end

				MRP.NotifyPlayer(ctx.player,
					("+ %s"):format(MRP_Gold.Format(ug)), "success")

				MRP_Gold.Push(ctx.player)
			end)
	end or nil,
})

