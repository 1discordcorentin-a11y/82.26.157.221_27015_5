-- oink.industries
-- lua source: addons/mrp_cascadeur/lua/mrp_cascadeur/cl_plates.lua









local B = MRP_Cascadeur

local function vigilance(me)
	local s = me:GetNW2Int("mrpCascadeSusp", 0)
	local thr = B.Num("susp_threshold")
	if s >= thr then return "élevée", "warning" end
	if s >= thr * 0.5 then return "moyenne", "default" end
	return "faible", "default"
end

function B.AttachInsurerPlate(ent)
	MRP.World.Attach(ent, {
		icon = "shield",
		maxDist = 260,
		speed = 9,
		actions = {
			{
				label = "Déclarer mes sinistres", icon = "money", tone = "success",
				enabled = function() return LocalPlayer():GetNW2Int("mrpCascadeClaims", 0) > 0 end,
				onUse = function(e)
					net.Start("mrp_cascadeur.Act")
						net.WriteEntity(e)
					net.SendToServer()
				end,
			},
		},
		update = function(p)
			p.title = B.InsurerName
			local me = LocalPlayer()

			if B.IsStuntman(me) then
				if me:GetNW2Int("mrpCascadeBlack", 0) > 0 then
					p.subtitle, p.tone = "Vous êtes sur liste noire", "danger"
					return
				end

				local n = me:GetNW2Int("mrpCascadeClaims", 0)
				local level, tone = vigilance(me)
				p.subtitle = (n == 0 and "Aucun sinistre à déclarer" or ("%d sinistre%s à déclarer"):format(n, n > 1 and "s" or ""))
					.. " - vigilance " .. level
				p.tone = n > 0 and tone == "default" and "success" or tone
			else
				local rec = GetGlobal2String("mrpCascadeRecord", "")
				p.subtitle = rec ~= "" and ("Record de la ville : " .. rec) or "Accidents, chutes et imprévus"
				p.tone = "default"
			end
		end,
	})
end

 
 
 

local function dossiers(me)
	local rows = {}
	local n = me:GetNW2Int("mrpCascadeClaims", 0)
	rows[#rows + 1] = { "Sinistres à déclarer", n == 0 and "Aucun" or tostring(n) }
	if me:GetNW2Int("mrpCascadeBlack", 0) > 0 then
		rows[#rows + 1] = { "Assureur", "Liste noire" }
	else
		rows[#rows + 1] = { "Vigilance de l'assureur", (vigilance(me)) }
	end
	local rec = GetGlobal2String("mrpCascadeRecord", "")
	if rec ~= "" then rows[#rows + 1] = { "Record de la ville", rec } end
	return rows
end

local function buildDossiers(body, me)
	local intro = body:Add("MRPLabel")
	intro:Dock(TOP)
	intro:SetWrap(true)
	intro:SetColor(MRP.Color.TextMuted)
	intro:SetText(("Un sinistre se déclare chez %s dans les %d minutes."):format(B.InsurerName, B.Num("claim_expire")))
	intro:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))

	local labels = {}
	local function fill()
		for i, r in ipairs(dossiers(me)) do
			local row = labels[i]
			if not row then
				row = body:Add("MRPListItem")
				row:Dock(TOP)
				row:DockMargin(0, 0, 0, MRP.S(MRP.Space.XS))
				row:SetMouseInputEnabled(false)
				labels[i] = row
			end
			row:SetLabel(r[1])
			row:SetMeta(r[2])
			row:SetVisible(true)
		end
		for i = #dossiers(me) + 1, #labels do labels[i]:SetVisible(false) end
	end
	fill()
	local nextT = 0
	body.Think = function()
		if RealTime() < nextT then return end
		nextT = RealTime() + 0.5
		if IsValid(me) then fill() end
	end
end

local function attachBureauTab()
	local M = MRP.Metiers
	if not (M and M.Bureau) then return end
	M.Bureau("fraudeur", {
		onglets = { { id = "dossiers", label = "Mes dossiers", icon = "shield", build = buildDossiers } },
	})
end

hook.Add("Initialize", "MRP_Cascadeur.BureauOnglet", attachBureauTab)
attachBureauTab()

 
for _, e in ipairs(ents.FindByClass(B.Classes.insurer)) do
	MRP.World.Detach(e)
	B.AttachInsurerPlate(e)
end

