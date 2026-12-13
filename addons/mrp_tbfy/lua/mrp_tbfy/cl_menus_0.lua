-- oink.industries
-- lua source: addons/mrp_tbfy/lua/mrp_tbfy/cl_menus.lua

















local T = MRP_TBFY

local function L(id) return (T.Textes and T.Textes[id]) or (RKS_GetLang and RKS_GetLang(id)) or id end

local function envoyer(msg, cible)
	net.Start(msg)
		net.WriteEntity(cible)
	net.SendToServer()
end

 
local function menuCentre(items)
	local x, y = ScrW() / 2, ScrH() / 2
	input.SetCursorPos(x, y)
	MRP.Menu(items, x, y)
end

 
 
 

local function surE(ply, key)
	if not RKidnapConfig or key ~= RKidnapConfig.KEY then return end
	if not IsFirstTimePredicted() or ply ~= LocalPlayer() then return end
	if ply:InVehicle() or ply:GetNWBool("rks_restrained", false) then return end

	local tr = util.TraceLine({ start = ply:GetShootPos(), endpos = ply:GetShootPos() + ply:GetAimVector() * 100, filter = ply })
	local cible = tr.Entity

	if not IsValid(cible) or not cible:IsPlayer() then return end
	if not cible:GetNWBool("rks_restrained", false) or cible:GetNWBool("RKS_Attatched", false) then return end

	menuCentre({
		{ label = L("Drag"), icon = "user", onClick = function() envoyer("rks_drag", cible) end },
		{ label = L("UnRestrain"), icon = "unlock", onClick = function() envoyer("rks_unrestrain", cible) end },
	})
end

 
 
 

local function rechargerLiens(self)
	if self.NextRPress and self.NextRPress > CurTime() then return end
	self.NextRPress = CurTime() + 1

	local ply = self:GetOwner()
	if not IsValid(ply) or ply ~= LocalPlayer() then return end

	local cible = ply:GetEyeTrace().Entity

	if not IsValid(cible) or not cible:IsPlayer() then return end
	if ply:EyePos():Distance(cible:GetPos()) > 100 then return end
	if not cible:GetNWBool("rks_restrained", false) then return end

	local items = {}

	if ply:RKS_CanBlind() then
		items[#items + 1] = { label = L("Blindfold"), icon = "eye", onClick = function() envoyer("rks_blindfold", cible) end }
	end

	if ply:RKS_CanGag() then
		items[#items + 1] = { label = L("Gag"), icon = "mic", onClick = function() envoyer("rks_gag", cible) end }
	end

	if ply:RKS_CanSteal() then
		items[#items + 1] = { label = L("Inspect"), icon = "search", onClick = function() envoyer("rks_inspect", cible) end }
	end

	if #items > 0 then menuCentre(items) end
end

 
 
 

 
local function armeDuMetier(ply, class)
	local job = ply.getJobTable and ply:getJobTable() or {}

	if job.weapons and table.HasValue(job.weapons, class) then return true end

	if JobRanks and JobRanksConfig and ply.GetJobRank then
		local t = JobRanks[ply:GetJobRankTableID()]
		local rang = ply:GetJobRank()

		if t and t.ExtraLoadoutSingleRank and t.ExtraLoadoutSingleRank[rang] and table.HasValue(t.ExtraLoadoutSingleRank[rang], class) then
			return true
		end

		if t and t.ExtraLoadout and t.ExtraLoadout[class] and t.ExtraLoadout[class] <= rang then return true end
	end

	return false
end

local function S(n) return MRP.S(n) end

function T.OuvrirFouille(cible, armes)
	if IsValid(T.Fouille) then T.Fouille:Remove() end
	if not IsValid(cible) then return end

	LocalPlayer().LastInspect = cible

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Fouille")
	f:SetSubtitle(cible:Nick() .. (DarkRP and (" - " .. (cible:getDarkRPVar("job") or "")) or ""))
	f:SetResponsiveSize(0.3, 0.6, 460, 420, 640, 760)
	f:Open()

	T.Fouille = f

	local body = vgui.Create("MRPScrollPanel", f.Body)
	body:Dock(FILL)

	local page = body:Add("MRPColumn")
	page:Dock(TOP)
	page:SetGap(MRP.Space.XS)

	 
	if DarkRP then
		local t = page:Add("MRPSectionTitle")
		t:SetText("Argent")

		local portefeuille = page:Add("MRPLabel")
		portefeuille:SetRole("H2")
		portefeuille:SetText(MRP.Money(cible:getDarkRPVar("money") or 0))

		local aleatoire = RKS_GetConf and RKS_GetConf("INSPECT_MoneyStealRandomAmount")

		local row = page:Add("MRPRow")
		row:SetGap(MRP.Space.XS)

		local montant

		if not aleatoire then
			montant = row:Add("MRPTextEntry")
			montant:SetWide(S(180))
			montant:SetPlaceholder("Montant")
			montant:SetNumeric(true)
			montant:SetIcon("money")
			if montant:GetTall() > row:GetTall() then row:SetTall(montant:GetTall()) end
		end

		local prendre = row:Add("MRPButton")
		prendre:SetLabel(aleatoire and "Prendre de l'argent" or "Prendre")
		prendre:SetIcon("wallet")
		prendre:SetVariant("primary")
		prendre:SizeToLabel()
		if prendre:GetTall() > row:GetTall() then row:SetTall(prendre:GetTall()) end

		prendre.DoClick = function()
			if not IsValid(cible) then return end

			net.Start("rks_stealcash")
				net.WriteEntity(cible)
				if not aleatoire then net.WriteFloat(tonumber(montant:GetValue()) or 0) end
			net.SendToServer()

			timer.Simple(1, function()
				if IsValid(portefeuille) and IsValid(cible) then
					portefeuille:SetText(MRP.Money(cible:getDarkRPVar("money") or 0))
				end
			end)
		end
	end

	 
	local titre = page:Add("MRPSectionTitle")
	titre:SetText("Armes")

	local n = 0
	local autorise = RKidnapConfig and RKidnapConfig.AllowStealingWeapons ~= false

	for id, class in SortedPairs(armes) do
		local liste = RKidnapConfig and RKidnapConfig.BlackListedWeapons or {}
		local metier = not (RKidnapConfig and RKidnapConfig.AllowStealingJobWeapons) and armeDuMetier(cible, class)

		if not liste[class] and not metier then
			local swep = weapons.GetStored(class)
			local nom = swep and swep.PrintName or class

			local row = page:Add("MRPRow")
			row:SetGap(MRP.Space.XS)
			row:SetAlign("between")

			local it = row:Add("MRPListItem")
			it:SetWide(S(300))
			it:SetLabel(nom)
			it:SetIcon("weapon")
			if it:GetTall() > row:GetTall() then row:SetTall(it:GetTall()) end

			if autorise then
				local b = row:Add("MRPButton")
				b:SetLabel("Prendre")
				b:SetVariant("secondary")
				b:SizeToLabel()

				b.DoClick = function()
					if not IsValid(cible) then return end

					net.Start("rks_stealweapon")
						net.WriteEntity(cible)
						net.WriteFloat(id)
					net.SendToServer()

					row:Remove()
					page:InvalidateLayout(true)
				end
			end

			n = n + 1
		end
	end

	if n == 0 then
		local vide = page:Add("MRPPlaceholder")
		vide:SetIcon("weapon")
		vide:SetTitle("Aucune arme")
		vide:SetText("Rien à prendre sur lui")
	end

	timer.Simple(0, function()
		if IsValid(page) then page:InvalidateLayout(true) body:InvalidateLayout(true) end
	end)
end





local INSPECT = {}

function INSPECT:Init() self:SetSize(0, 0) self:SetVisible(false) end

function INSPECT:SetupInfo(cible, armes)
	T.OuvrirFouille(cible, armes or {})
	self:Remove()
end

 
 
 

function T.PoserMenus()
	hook.Remove("KeyPress", "RKS_DragKeyPress")
	hook.Add("KeyPress", "MRP_TBFY.Trainer", surE)

	local liens = weapons.GetStored("weapon_r_restrains")
	if liens then liens.Reload = rechargerLiens end

	vgui.Register("rks_inspect_menu", INSPECT, "Panel")
end

