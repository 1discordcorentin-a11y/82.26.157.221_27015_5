-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/sh_services.lua


















local M = MRP_Mairie

M.ServicesApp = "services"

 
M.Alertes = {
	renfort   = { label = "Renfort",   icon = "shield", texte = "Renfort demandé à ma position !", pour = "police" },
	ambulance = { label = "Ambulance", icon = "medkit", texte = "Ambulance demandée à ma position !", pour = "medic" },
	position  = { label = "Position",  icon = "pin",    texte = "Je partage ma position.", pour = "tous" },
}

local function register()
	local Ph = MRP_Phone

	if not Ph or not Ph.RegisterApp then return end

	local app = Ph.RegisterApp(M.ServicesApp, {
		name = "Services",
		icon = "users",
		accent = "azur",
		order = 16,
		desc = "Le canal de la police, des médecins et du maire, avec des contacts rapides.",
		check = function(ply) return M.EstService(ply) end,
		rates = { fetch = 0.5, send = 1, alerte = 15 },
	})

	 
	if SERVER then
		if M.ServicesServeur then M.ServicesServeur(app) end
		return
	end

	 
	local UI = Ph.UI

	 
	Ph.Listen(M.ServicesApp, "mrp_mairie.balise", function(data)
		local b = data.balise
		if not b or not Ph.SetWaypoint then return end

		Ph.SetWaypoint(Vector(b.x, b.y, b.z), b.label, nil, { job = true })
	end)

	 
	hook.Add("MRP_Phone.ShouldNotify", "mrp_mairie.services", function(it)
		if it.app == M.ServicesApp and Ph.OS.app and Ph.OS.app.id == M.ServicesApp then return false end
	end)

	function app.build(page, A)
		 
		 
		local quick = vgui.Create("Panel", page)
		quick:Dock(TOP)
		quick:SetTall(Ph.S(52))
		quick:DockPadding(Ph.S(10), Ph.S(8), Ph.S(10), Ph.S(4))

		local chat

		for _, k in ipairs({ "renfort", "ambulance", "position" }) do
			local a = M.Alertes[k]

			local b = UI.Button(quick, a.label, a.icon, function()
				A:Request("alerte", { k = k }, function(ok, msg, res)
					Ph.OS.Toast(msg or (ok and "Envoyé." or "Échec."), ok and "success" or "warning")
					if ok and chat and res and res.m then chat.add(res.m) end
				end)
			end, "secondary")
			b:SetButtonSize("sm")
			b:Dock(LEFT)
			b:DockMargin(0, 0, Ph.S(6), 0)
			b:SizeToLabel()
		end

		chat = UI.Chat(page, A, {
			empty = "Le canal est calme.",
			placeholder = "Message aux services",
			max = M.Limits.Canal,
			load = function(cb) A:Request("fetch", nil, cb) end,
			send = function(text, cb) A:Request("send", { text = text }, cb) end,
		})

		Ph.Listen(M.ServicesApp, page, function(data)
			if data.kind ~= "msg" or not data.m then return end

			chat.add(data.m)
			Ph.Sfx("msgIn")
		end)
	end
end

register()

hook.Add("MRP_Phone.Loaded", "mrp_mairie.services", register)

