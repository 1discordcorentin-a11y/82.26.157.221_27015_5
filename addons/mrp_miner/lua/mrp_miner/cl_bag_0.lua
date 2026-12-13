-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_bag.lua












local M = MRP_Miner

local KINDS = {
	{ kind = "raw",     label = "Brut",     model = function(i) return M.Model("raw", i) end, pure = true },
	{ kind = "crushed", label = "Concassé", model = function() return M.Models.rubble end, pure = true, tint = true },
	{ kind = "ingot",   label = "Lingot",   model = function(i) return M.IngotModel(i) end },
}

 
local function crusherNear()
	local me = LocalPlayer()
	local best, bestD

	for _, e in ipairs(ents.FindByClass(M.Classes.crusher)) do
		local d = e:NearestPoint(me:EyePos()):DistToSqr(me:EyePos())
		if d < M.UseRange * M.UseRange and (not bestD or d < bestD) then best, bestD = e, d end
	end

	return best
end







local function turnOnHover(view, card)
	local function hovered() return card:IsHovered() or card:IsChildHovered() end

	view.m_yaw = 0

	function view:LayoutEntity(e)
		if hovered() then self.m_yaw = (self.m_yaw + FrameTime() * 25) % 360 end
		e:SetAngles(Angle(0, self.m_yaw, 0))
	end

	if MRP.Photo then MRP.Photo.Wrap(view, { live = hovered }) end
end

local function tile(grid, def, index, crusher)
	local n = M.Bag[def.kind][index]
	local ore = M.Ores[index]

	local card = vgui.Create("MRPPanel", grid)
	card:SetVariant("elevated")
	card:SetPadding(MRP.Space.SM)

	 
	 
	 
	local view = vgui.Create("DModelPanel", card)
	view:Dock(TOP)
	view:SetTall(MRP.S(92))
	view:SetMouseInputEnabled(false)
	view:SetModel(def.model(index))
	view:SetFOV(30)

	local ent = view:GetEntity()
	if IsValid(ent) then
		local mn, mx = ent:GetRenderBounds()
		local size = math.max((mx - mn):Length(), 4)
		local center = (mn + mx) / 2
		view:SetLookAt(center)
		view:SetCamPos(center + Vector(size * 1.25, size * 1.25, size * 0.8))
		local mat = def.pure and M.PureMaterial(index)
		if mat then
			ent:SetMaterial(mat)
			if def.tint then view:SetColor(Color(200, 200, 200)) end
		elseif def.tint then
			view:SetColor(ore.color)
		end
	end
	turnOnHover(view, card)

	local name = vgui.Create("MRPLabel", card)
	name:Dock(TOP)
	name:SetRole("BodyStrong")
	name:SetAlign(TEXT_ALIGN_CENTER)
	name:SetText(ore.name .. " ×" .. n)

	local sub = vgui.Create("MRPLabel", card)
	sub:Dock(TOP)
	sub:SetRole("Small")
	sub:SetAlign(TEXT_ALIGN_CENTER)
	sub:SetColor(MRP.Color.TextMuted)
	sub:SetText(def.label)

	if def.kind == "raw" and IsValid(crusher) then
		local row = vgui.Create("MRPRow", card)
		row:Dock(BOTTOM)
		row:SetGap(MRP.Space.XS)
		row:SetAlign("center")

		local one = row:Add("MRPButton")
		one:SetLabel("+1")
		one:SetVariant("outline")
		one:SetButtonSize("sm")
		one:SizeToLabel()
		one.DoClick = function() if IsValid(crusher) then M.Send(crusher, "ld" .. index .. "1") end end

		local all = row:Add("MRPButton")
		all:SetLabel("Tout")
		all:SetVariant("primary")
		all:SetButtonSize("sm")
		all:SizeToLabel()
		all.DoClick = function() if IsValid(crusher) then M.Send(crusher, "ld" .. index .. "a") end end
	end

	return card
end

 
local function coalTile(grid)
	local card = vgui.Create("MRPPanel", grid)
	card:SetVariant("elevated")
	card:SetPadding(MRP.Space.SM)

	local view = vgui.Create("DModelPanel", card)
	view:Dock(TOP)
	view:SetTall(MRP.S(92))
	view:SetMouseInputEnabled(false)
	view:SetModel(M.Model("raw", 1))
	view:SetFOV(30)

	local ent = view:GetEntity()
	if IsValid(ent) then
		local mn, mx = ent:GetRenderBounds()
		local size = math.max((mx - mn):Length(), 4)
		local center = (mn + mx) / 2
		view:SetLookAt(center)
		view:SetCamPos(center + Vector(size * 1.25, size * 1.25, size * 0.8))
		ent:SetMaterial("models/industrial_mining/v5/coal")    
	end
	turnOnHover(view, card)

	local name = vgui.Create("MRPLabel", card)
	name:Dock(TOP)
	name:SetRole("BodyStrong")
	name:SetAlign(TEXT_ALIGN_CENTER)
	name:SetText("Charbon ×" .. (M.Bag.coal or 0))

	local sub = vgui.Create("MRPLabel", card)
	sub:Dock(TOP)
	sub:SetRole("Small")
	sub:SetAlign(TEXT_ALIGN_CENTER)
	sub:SetColor(MRP.Color.TextMuted)
	sub:SetText("Combustible de la centrale")

	return card
end

 
function M.AllowList()
	local s = LocalPlayer():GetNW2String("mrpMinerAllow", "")
	return s == "" and {} or string.Explode(",", s)
end

 
 
function M.OpenAllow()
	local set = {}
	for _, sid in ipairs(M.AllowList()) do set[sid] = true end

	local people = {}
	for _, ply in ipairs(player.GetHumans()) do
		if ply ~= LocalPlayer() then people[#people + 1] = ply end
	end
	if #people == 0 then return MRP.Notify("Personne d'autre n'est connecté.", "info", 3) end

	 
	table.sort(people, function(a, b)
		local ca, cb = set[a:SteamID64()] == true, set[b:SteamID64()] == true
		if ca ~= cb then return ca end
		return string.lower(a:Nick()) < string.lower(b:Nick())
	end)

	local choices = {}
	for _, ply in ipairs(people) do
		local on = set[ply:SteamID64()] == true
		choices[#choices + 1] = { label = ply:Nick() .. (on and " - a accès" or ""), icon = on and "check" or "user", data = ply:SteamID64() }
	end

	MRP.Choose("Qui peut utiliser vos machines ?", choices, function(_, _, sid)
		net.Start("mrp_miner.Allow")
			MRP.Net.WriteString(sid, 20)
		net.SendToServer()
		timer.Simple(0.35, function() M.OpenAllow() end)
	end, { subtitle = "Un clic sur un nom lui donne accès, un second le retire. L'accès vaut pour toutes vos machines, caisse de l'emballeur comprise.", cancelLabel = "Fermer" })
end

function M.OpenBag(crusher)
	if IsValid(M.BagFrame) then M.BagFrame:Close() end

	crusher = IsValid(crusher) and crusher or crusherNear()

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Sac de minerai")
	f:SetVeil(false)
	f:SetResponsiveSize(0.34, 0.6, 520, 480, 720, 780)
	f:Open()
	M.BagFrame = f

	 
	if M.Bool("talents", true) then
		local bar = vgui.Create("Panel", f.Body)
		bar:Dock(TOP)
		bar:SetTall(MRP.S(44))
		bar:DockMargin(0, 0, 0, MRP.Space.MD)

		local btn = vgui.Create("MRPButton", bar)
		btn:Dock(FILL)
		btn:SetIcon("star")
		local function free() return math.max(0, M.TalentPoints(M.MyLevel(), M.TalentBonus()) - M.TalentSpent(M.MyTalents)) end
		local function relabel()
			local n = free()
			btn:SetVariant(n > 0 and "primary" or "secondary")
			btn:SetLabel(n > 0 and ("Arbre des talents (%d point%s à placer)"):format(n, n > 1 and "s" or "") or "Arbre des talents")
		end
		relabel()
		btn.DoClick = function() M.OpenTalents() end
		hook.Add("MRP_Miner.TalentsChanged", btn, relabel)
		hook.Add("MRP_Miner.BagChanged", btn, relabel)
	end

	 
	do
		local bar = vgui.Create("Panel", f.Body)
		bar:Dock(TOP)
		bar:SetTall(MRP.S(44))
		bar:DockMargin(0, 0, 0, MRP.Space.MD)

		local btn = vgui.Create("MRPButton", bar)
		btn:Dock(FILL)
		btn:SetIcon("users")
		btn:SetVariant("secondary")
		btn.DoClick = function() M.OpenAllow() end
		btn.Think = function(self)
			local n = #M.AllowList()
			local l = n == 0 and "Donner accès à mes machines" or ("Accès à mes machines (%d personne%s)"):format(n, n > 1 and "s" or "")
			if l ~= self.mrpLabel then self.mrpLabel = l self:SetLabel(l) end
		end
	end

	local list = vgui.Create("MRPScrollPanel", f.Body)
	list:Dock(FILL)

	local function fill()
		if not IsValid(f) then return end
		list:Clear()

		local total = M.BagTotal()
		f:SetSubtitle(("%d/%d pièces - mineur niveau %d%s"):format(total, M.BagCap(LocalPlayer()), M.MyLevel(),
			IsValid(crusher) and " - concasseur à portée : choisissez quoi charger" or ""))

		if total <= 0 then
			local empty = list:Add("MRPEmptyState")
			empty:SetIcon("bag")
			empty:SetTitle("Le sac est vide")
			empty:SetDescription("Frappez un gisement avec la pioche : le minerai vient ici.")
			empty:SetTall(MRP.S(200))
			return
		end

		local grid = list:Add("MRPGrid")
		grid:SetColumns(3)
		grid:SetGap(MRP.Space.SM)
		grid:SetRowHeight(IsValid(crusher) and 205 or 160)

		for _, def in ipairs(KINDS) do
			for i = 1, M.ORES do
				if M.Bag[def.kind][i] > 0 then tile(grid, def, i, crusher) end
			end
		end
		if (M.Bag.coal or 0) > 0 then coalTile(grid) end
	end

	fill()

	hook.Add("MRP_Miner.BagChanged", f, function() fill() end)
	f.OnClose = function() hook.Remove("MRP_Miner.BagChanged", f) end
end

concommand.Add("mrp_miner_sac", function() M.OpenBag() end)

 
 
hook.Add("PlayerBindPress", "MRP_Miner.Bag", function(ply, bind, pressed)
	if not pressed or not string.find(string.lower(bind), "+attack2", 1, true) then return end
	if M.EditorActive and M.EditorActive() then return end
	if not M.HoldingPickaxe(ply) then return end

	M.OpenBag()
	return true
end)

