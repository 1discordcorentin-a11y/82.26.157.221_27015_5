-- oink.industries
-- lua source: addons/mrp_classement/lua/mrp_classement/cl_classement.lua












local C = MRP_Classement
local S = MRP.Screen

 
 
 

 
 
 
 
function C.BuildPanel(parent, opts)
	local p = vgui.Create("Panel", parent)
	p:Dock(FILL)

	local paintOpts = { mural = false, sansEntete = opts and opts.sansEntete or nil }

	






	local minW = paintOpts.sansEntete and 1100 or 1170

	p.Paint = function(self, w, h)
		local u = MRP.S(1)
		local W, H = w / u, h / u
		local s = math.min(1, W / minW)

		if s >= 0.999 then
			S.Begin(nil, nil, nil, 1)
			C.Paint(W, H, paintOpts)
			S.End()
			return
		end

		local x, y = self:LocalToScreen(0, 0)
		local m = Matrix()
		m:Translate(Vector(x, y, 0))
		m:Scale(Vector(s, s, 1))
		m:Translate(Vector(-x, -y, 0))

		







		local clipped = DisableClipping(true)
		render.PushFilterMag(TEXFILTER.ANISOTROPIC)
		render.PushFilterMin(TEXFILTER.ANISOTROPIC)
		cam.PushModelMatrix(m, true)
		local ok, err = pcall(function()
			S.Begin(nil, nil, nil, 1)
			C.Paint(minW, H / s, paintOpts)
			S.End()
		end)
		cam.PopModelMatrix()
		DisableClipping(clipped)
		render.PopFilterMin()
		render.PopFilterMag()
		if not ok then ErrorNoHalt("[mrp_classement] " .. tostring(err) .. "\n") end
	end

	 
	 
	if not C.Recu or (os.time() - (C.RecuLe or 0)) > C.Rafraichir() then C.Demander() end

	return p
end

 
 
 

local function declarerOption()
	if not (MRP_Pause and MRP_Pause.AddOption and MRP_Pause.AddOptionSection) then return end

	 
	 
	if MRP_Pause.AddPage and MRP_Pause.AddEntry then
		MRP_Pause.AddPage("classement", {
			title = "Classement",
			subtitle = function()
				return C.Recu and C.Recu.organisations
					and "Dépensiers, fortunes en Gold et organisations de la saison"
					or "Dépensiers et fortunes en Gold de la ville"
			end,
			bare = true,
			build = function(body) C.BuildPanel(body, { sansEntete = true }) end,
		})

		MRP_Pause.AddEntry({
			 
			id = "classement", group = "links", order = 45,
			label = "Classement", icon = "star", page = "classement",
			hint = "Le tableau d'honneur de la ville.",
		})
	end

	MRP_Pause.AddOptionSection("classements", "Classements", 35)

	MRP_Pause.AddOption({
		id = "classement_visible", section = "classements", kind = "toggle", order = 10,
		label = "Apparaître dans les classements",
		help = "Tableau d'honneur de la mairie et page Classement de la boutique : vos dépenses et votre fortune en Gold. "
			.. "Désactivé, vos achats ne sont pas non plus annoncés sur le Discord.",
		get = function() return C.Masque and 0 or 1 end,
		set = function(v) C.SetMasque(tonumber(v) == 0) end,
	})
end

 
declarerOption()
hook.Add("InitPostEntity", "MRP_Classement.Option", declarerOption)

