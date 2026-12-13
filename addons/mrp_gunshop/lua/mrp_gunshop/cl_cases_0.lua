-- oink.industries
-- lua source: addons/mrp_gunshop/lua/mrp_gunshop/cl_cases.lua





















MRP_GunShop = MRP_GunShop or {}

local function part()
	return math.max(0, math.floor((1 - MRP_GunShop.CaseCost()) * 100 + 0.5))
end

 
 
 





local CRATES = {
	{
		kind = "accessoires", label = "Caisse d'accessoires", icon = "weapon",
		meta = function()
			local n = MRP_GunShop.CaseStock()
			return ("%d pièce%s - gratuite"):format(n, n > 1 and "s" or "")
		end,
		text = function()
			return ("Les clients s'y présentent l'arme en main et choisissent un accessoire du "
				.. "catalogue pour cette arme, au prix de l'armurerie, %d pièces en tout. "
				.. "Vous touchez %d %% de chaque vente. Elle part avec vous si vous quittez le métier.")
				:format(MRP_GunShop.CaseStock(), part())
		end,
	},
	{
		kind = "munitions", label = "Caisse de munitions", icon = "ammo",
		meta = function()
			local n = MRP_GunShop.AmmoStock()
			return ("%d recharge%s - gratuite"):format(n, n > 1 and "s" or "")
		end,
		text = function()
			return ("Les clients s'y servent pour l'arme qu'ils tiennent, au prix de l'armurerie, "
				.. "%d recharges en tout. Vous touchez %d %% de chaque recharge vendue. "
				.. "Elle part avec vous si vous quittez le métier.")
				:format(MRP_GunShop.AmmoStock(), part())
		end,
	},
}

local PANEL = {}

function PANEL:Init()
	self.m_signature = nil

	self:DockPadding(0, 0, 0, 0)
	self:Rebuild()
end

 
function PANEL:Signature()
	local ply = LocalPlayer()

	return ("%s|%d|%d|%d"):format(IsValid(ply) and tostring(ply:Team()) or "?",
		MRP_GunShop.CaseStock(), MRP_GunShop.AmmoStock(), part())
end

function PANEL:Think()
	 
	if (self.m_next or 0) > RealTime() then return end

	self.m_next = RealTime() + 0.5

	if self:Signature() ~= self.m_signature then self:Rebuild() end
end

function PANEL:Rebuild()
	self:Clear()

	self.m_signature = self:Signature()

	if not MRP_GunShop.IsDealer(LocalPlayer()) then
		local warn = self:Add("MRPEmptyState")
		warn:Dock(FILL)
		warn:SetIcon("lock")
		warn:SetTitle("Réservé au vendeur d'armes")
		warn:SetDescription("Le comptoir ne sert que ceux qui en vivent.")

		return
	end

	local list = self:Add("MRPScrollPanel")
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	local title = list:Add("MRPSectionTitle")
	title:SetText("Poser une caisse")

	for _, crate in ipairs(CRATES) do
		local row = list:Add("MRPListItem")
		row:SetLabel(crate.label)
		row:SetMeta(crate.meta())
		row:SetIcon(crate.icon)
		row.DoClick = function()
			MRP.Confirm("Poser une " .. string.lower(crate.label), crate.text(), function()
				MRP_GunShop.RequestCrate(crate.kind)
			end)
		end
	end
end

vgui.Register("MRPGunShopCases", PANEL, "MRPPanel")








hook.Add("F4MenuTabs", "mrp_gunshop.Cases", function()
	if not DarkRP or not isfunction(DarkRP.addF4MenuTab) then return end

	DarkRP.addF4MenuTab("Caisses", vgui.Create("MRPGunShopCases"), 45)
end)

 
 
 

local REACH = 160

 
local function menuSignature(ent)
	local wep = LocalPlayer():GetActiveWeapon()
	local key = { IsValid(wep) and wep:EntIndex() or 0, ent:GetStock() }

	for _, offer in ipairs(MRP_GunShop.CaseOffers(wep) or {}) do
		key[#key + 1] = (MRP_Weapons and MRP_Weapons.Allows(wep, offer.att)) and 1 or 0
	end

	return table.concat(key, "|")
end

local function buildMenu(frame, list, ent)
	list:Clear()
	frame:SetTitle("Caisse d'accessoires")

	local wep = LocalPlayer():GetActiveWeapon()
	local offers, name = MRP_GunShop.CaseOffers(wep)
	local stock = ent:GetStock()

	frame:SetSubtitle(("%s%d pièce%s en caisse. Vous payez le prix de l'armurerie.")
		:format(ent:GetDealerName() ~= "" and ("De " .. ent:GetDealerName() .. ", ") or "",
			stock, stock > 1 and "s" or ""))

	if not offers then
		local none = list:Add("MRPSectionTitle")
		none:SetText(name or "Sortez une arme de l'armurerie.")

		return
	end

	frame:SetTitle("Caisse d'accessoires - " .. name)

	 
	 
	local class, slot = wep:GetClass(), nil

	for _, offer in ipairs(offers) do
		if offer.slot ~= slot then
			slot = offer.slot

			local title = list:Add("MRPSectionTitle")
			title:SetText(MRP.Weapon.SlotLabel(class, slot))
		end

		local mounted = MRP_Weapons and MRP_Weapons.Allows(wep, offer.att)

		local row = list:Add("MRPListItem")
		row:SetLabel(offer.name)
		row:SetIcon("weapon")

		if mounted then
			row:SetMeta("Déjà sur l'arme")
			row:SetMetaColor(MRP.Color.Success)
		else
			row:SetMeta(MRP.Money(offer.price))
			row.DoClick = function()
				MRP.Confirm("Acheter " .. offer.name,
					("Montée sur votre %s, pour %s."):format(name, MRP.Money(offer.price)), function()
						if not IsValid(ent) then return end

						net.Start("mrp_gunshop.CaseBuy")
							net.WriteEntity(ent)
							MRP.Net.WriteString(offer.att, 64)
						net.SendToServer()
					end)
			end
		end
	end
end

function MRP_GunShop.OpenCaseMenu(ent)
	if not IsValid(ent) then return end
	if IsValid(MRP_GunShop.CaseMenuUI) then MRP_GunShop.CaseMenuUI:Remove() end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Caisse d'accessoires")
	frame:SetShowLogo(true)
	frame:SetResponsiveSize(0.32, 0.6, 440, 360, 600, 720)
	frame:Open()

	MRP_GunShop.CaseMenuUI = frame

	frame.OnClose = function() MRP_GunShop.CaseMenuUI = nil end

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)

	local signature = menuSignature(ent)

	buildMenu(frame, list, ent)

	 
	 
	local watch = vgui.Create("Panel", frame.Body)
	watch:SetSize(0, 0)
	watch:SetMouseInputEnabled(false)

	local nextCheck, closing = 0, false

	watch.Think = function()
		if closing or nextCheck > RealTime() then return end

		nextCheck = RealTime() + 0.25

		local ply = LocalPlayer()

		if not IsValid(ent) or not IsValid(ply) or not ply:Alive()
			or ply:GetPos():DistToSqr(ent:GetPos()) > (REACH + 40) ^ 2 then
			closing = true

			return frame:Close()
		end

		local now = menuSignature(ent)

		if now ~= signature then
			signature = now
			buildMenu(frame, list, ent)
		end
	end
end

net.Receive("mrp_gunshop.CaseMenu", function()
	MRP_GunShop.OpenCaseMenu(net.ReadEntity())
end)

