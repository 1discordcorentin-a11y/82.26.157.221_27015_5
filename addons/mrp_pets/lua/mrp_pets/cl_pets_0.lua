-- oink.industries
-- lua source: addons/mrp_pets/lua/mrp_pets/cl_pets.lua









local C = MRP_Pets.Config

 
MRP.IconImage("cat", MRP.IconFile("cat", "pet_cat.png"))
MRP.IconImage("dog", MRP.IconFile("dog", "pet_dog.png"))
MRP.IconImage("paw", MRP.IconFile("paw", "pet_paw.png"))

 






local TAG_DIST = 200      
local SEE_MASK = bit.bor(CONTENTS_SOLID, CONTENTS_MONSTER)

local fade = {}







local function paintSticker(St, e, def, name, sc, a)
	local key = MRP.World.UseKey()
	local iconD = MRP.SH(20)
	local gap = MRP.SH(MRP.Space.XS)
	local lh1 = MRP.LineHeight("HudStrong", 1.15)
	local keyH = MRP.SH(18)

	local nameW = MRP.TextWidth(name, MRP.Font.HudStrong)
	local headW = iconD + gap + nameW
	local keyW = MRP.TextWidth(key, MRP.Font.HudStrong) + MRP.SH(6) * 2
	local hintW = keyW + gap + MRP.TextWidth("Caresser", MRP.Font.HudMicro)

	local h = math.max(iconD, lh1) + MRP.SH(4) + keyH
	local top = math.floor(sc.y - h)

	 
	local pop = a < 1 and (0.85 + 0.15 * a) or 1
	local p = St.Push(sc.x, sc.y, pop)

	local hx = math.floor(sc.x - headW / 2)
	local hy = top + math.max(iconD, lh1) / 2

	St.Icon(def.icon or "paw", hx + iconD / 2, hy, iconD, MRP.Brand.Peach, a)
	St.Text(name, MRP.Font.HudStrong, hx + iconD + gap, hy, MRP.Alpha(MRP.Color.OverlayText, 255 * a),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local kx = math.floor(sc.x - hintW / 2)
	local ky = top + math.max(iconD, lh1) + MRP.SH(4) + keyH / 2

	St.Key(key, kx, ky, false, nil, a)
	St.Text("Caresser", MRP.Font.HudMicro, kx + keyW + gap, ky, MRP.Alpha(MRP.Color.OverlaySoft, 255 * a),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	St.Pop(p)
end

local function paintTags()
	local St = MRP.Sticker
	if not (St and St.Icon and St.Text and St.Key and St.Push) then St = nil end

	local eye = EyePos()
	local now = CurTime()
	for _, e in MRP.EachOfClass("mrp_pet") do
		if not e.TimelineAt or e:IsDormant() then continue end
		local def = C.Of(e:GetSpecies())
		 
		 
		local head = (e.HeadPos and now - (e.HeadAt or 0) < 0.2) and (e.HeadPos + Vector(0, 0, 24))
			or e:TimelineAt(now) + Vector(0, 0, def.head * (def.scale or 1))
		local dist = eye:Distance(head)

		local want = 0
		local sc = head:ToScreen()
		if dist < TAG_DIST and sc.visible then
			 
			 
			local tr = util.TraceLine({ start = eye, endpos = head, mask = SEE_MASK, ignoreworld = true,
				filter = function(x) return x:GetClass() == "aptinst_shell" end })
			if not tr.Hit or tr.Fraction >= 0.98 then want = 1 end
		end
		fade[e] = MRP.Approach(fade[e] or 0, want, 6)
		local a = fade[e] * math.Clamp((TAG_DIST - dist) / 40, 0, 1)
		if a <= 0.01 then continue end

		local name = e:GetPetName() ~= "" and e:GetPetName() or def.label

		if St then
			paintSticker(St, e, def, name, sc, a)
			continue
		end

		local hint = ("[%s] Caresser"):format(MRP.World.UseKey())
		 
		local padX, padY = MRP.SH(MRP.Space.MD), MRP.SH(MRP.Space.XS)
		local lh1, lh2 = MRP.LineHeight("HudStrong", 1.15), MRP.LineHeight("HudMicro", 1.15)
		local w = math.max(MRP.TextWidth(name, MRP.Font.HudStrong), MRP.TextWidth(hint, MRP.Font.HudMicro)) + padX * 2
		local h = lh1 + lh2 + padY * 2
		local x, y = math.floor(sc.x - w / 2), math.floor(sc.y - h)

		MRP.Draw.RoundedBox(x, y, w, h, MRP.SH(MRP.Radius.SM), MRP.Alpha(MRP.Color.OverlayBg, 200 * a))
		MRP.Draw.Text(name, MRP.Font.HudStrong, sc.x, y + padY, MRP.Alpha(MRP.Color.OverlayText, 255 * a), TEXT_ALIGN_CENTER)
		MRP.Draw.Text(hint, MRP.Font.HudMicro, sc.x, y + padY + lh1, MRP.Alpha(MRP.Color.OverlayMuted, 255 * a), TEXT_ALIGN_CENTER)
	end
end

 
hook.Add("HUDPaint", "mrp_pets.Tag", function()
	local screen = MRP.Draw.Screen

	if screen then screen(paintTags) else paintTags() end
end)

hook.Add("EntityRemoved", "mrp_pets.Tag", function(e) fade[e] = nil end)

 
local frame

local function send(tbl)
	net.Start("mrp_pets.Act")
	MRP.Net.WriteTable(tbl)
	net.SendToServer()
end

local function priceText(ug)
	if ug <= 0 then return "Gratuit" end
	if MRP_Gold and MRP_Gold.Format then return MRP_Gold.Format(ug) end
	return (string.format("%.2f G", ug / 1000000):gsub("%.", ","))
end

local function combo(parent, label, list, selected)
	local wrap = vgui.Create("Panel", parent)
	wrap:Dock(TOP)
	wrap:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
	wrap:SetTall(MRP.S(64))
	local l = vgui.Create("MRPLabel", wrap)
	l:Dock(TOP)
	l:SetRole("Small")
	l:SetColor(MRP.Color.TextMuted)
	l:SetText(label)
	local cb = vgui.Create("MRPComboBox", wrap)
	cb:Dock(FILL)
	cb:DockMargin(0, MRP.S(MRP.Space.XXS), 0, 0)
	for i, name in ipairs(list) do cb:AddChoice(name, i - 1, i - 1 == selected) end
	return cb
end

 
local PREVIEW = {
	cat = { cam = Vector(70, 40, 30), look = Vector(0, 0, 12), seq = "sitting01" },
	dog = { cam = Vector(118, 68, 48), look = Vector(0, 0, 22), seq = "idle_happypant" },
}

local function build(data)
	if IsValid(frame) then frame:Close() end
	local f = vgui.Create("MRPFrame")
	frame = f
	local current = data.adopted and data.species or nil
	f:SetIcon(current and C.Of(current).icon or "paw")
	f:SetTitle(current and data.name or "Adopter un animal")
	f:SetSubtitle(current and "Votre animal, dans tous vos appartements" or "Un chat ou un chien, qui vivra dans tous vos appartements")
	f:SetResponsiveSize(0.46, 0.7, 680, 560, 980, 820)

	 
	 
	local species = data.species or "cat"
	local picks = {}
	for id in pairs(C.Species) do
		picks[id] = id == current and { skin = data.skin, collar = data.collar, head = data.head, name = data.name }
			or { skin = 0, collar = 1, head = 0, name = "" }
	end

	 
	local preview = vgui.Create("DModelPanel", f.Body)
	preview:Dock(LEFT)
	preview:SetWide(MRP.S(360))
	preview:SetFOV(32)
	local function dress()
		local def, st, view = C.Of(species), picks[species], PREVIEW[species] or PREVIEW.cat
		if preview:GetModel() ~= def.model then preview:SetModel(def.model) end
		preview:SetCamPos(view.cam)
		preview:SetLookAt(view.look)
		local ent = preview:GetEntity()
		if not IsValid(ent) then return end
		ent:SetSkin(st.skin)
		if def.collars then ent:SetBodygroup(ent:FindBodygroupByName("Collar"), st.collar) end
		if def.headWear then ent:SetBodygroup(ent:FindBodygroupByName("HeadWear"), st.head) end
		local seq = ent:LookupSequence(view.seq)
		if seq and seq >= 0 and ent:GetSequence() ~= seq then ent:ResetSequence(seq) end
	end
	preview.LayoutEntity = function(self, ent)
		ent:SetAngles(Angle(0, RealTime() * 18 % 360, 0))
		self:RunAnimation()
	end

	local side = vgui.Create("Panel", f.Body)
	side:Dock(FILL)
	side:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)

	local tabs = vgui.Create("MRPTabs", side)
	tabs:Dock(TOP)
	tabs:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))
	for _, id in ipairs(C.SpeciesOrder) do
		local def = C.Of(id)
		tabs:AddTab(id, def.label, def.icon)
	end

	local form = vgui.Create("Panel", side)
	form:Dock(FILL)

	local bar = vgui.Create("MRPRow", side)
	bar:Dock(BOTTOM)
	bar:SetGap(MRP.Space.SM)
	bar:SetAlign("right")

	local function fill()
		form:Clear()
		bar:Clear()
		local def, st = C.Of(species), picks[species]

		local nameWrap = vgui.Create("Panel", form)
		nameWrap:Dock(TOP)
		nameWrap:SetTall(MRP.S(64))
		nameWrap:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))
		local nl = vgui.Create("MRPLabel", nameWrap)
		nl:Dock(TOP)
		nl:SetRole("Small")
		nl:SetColor(MRP.Color.TextMuted)
		nl:SetText("Son nom")
		local name = vgui.Create("MRPTextEntry", nameWrap)
		name:Dock(FILL)
		name:DockMargin(0, MRP.S(MRP.Space.XXS), 0, 0)
		name:SetPlaceholder(def.defaultName)
		name:SetValue(st.name or "")
		name.OnChange = function(self) st.name = self:GetValue() end

		if #def.skins > 1 then
			local skin = combo(form, "Pelage", def.skins, st.skin)
			skin.OnSelect = function(_, _, v) st.skin = v dress() end
		end
		if def.collars then
			local collar = combo(form, "Collier", def.collars, st.collar)
			collar.OnSelect = function(_, _, v) st.collar = v dress() end
		end
		if def.headWear then
			local head = combo(form, "Sur la tête", def.headWear, st.head)
			head.OnSelect = function(_, _, v) st.head = v dress() end
		end

		local price = data.prices and data.prices[species] or 0
		local switching = current and current ~= species
		local hint = vgui.Create("MRPLabel", form)
		hint:Dock(TOP)
		hint:SetRole("Small")
		hint:SetColor(MRP.Color.TextSoft)
		hint:SetWrap(true)
		hint:SetAutoHeight(true)
		if current == species then
			hint:SetText(("Son nom%s se change quand vous voulez, sans frais. Caressez-le avec {touche:+use}."):format(
				(#def.skins > 1 or def.collars) and ", son pelage et ses accessoires" or ""))
		elseif switching then
			hint:SetText(("Un seul animal par joueur : adopter %s remplace %s, qui quitte vos appartements."):format(
				species == "dog" and "un chien" or "un chat", data.name ~= "" and data.name or C.Of(current).article))
		else
			hint:SetText("Il fait sa tournée dans l'appartement, vient vous saluer quand vous rentrez, et se laisse caresser par vos invités. Le reste se change ensuite sans frais.")
		end

		local btn = bar:Add("MRPButton")
		btn:SetVariant("primary")
		if current == species then
			btn:SetLabel("Enregistrer")
			btn:SetIcon("check")
			btn.DoClick = function()
				send({ act = "edit", species = species, name = name:GetValue(), skin = st.skin, collar = st.collar, head = st.head })
			end
		elseif data.off and data.off[species] then
			 
			btn:SetLabel("Plus proposé à l'adoption")
			btn:SetIcon("heart")
			btn:SetEnabled(false)
		else
			btn:SetLabel("Adopter, " .. priceText(price))
			btn:SetIcon("heart")
			btn.DoClick = function()
				local nm = string.Trim(name:GetValue() or "")
				local shown = nm ~= "" and nm or def.defaultName
				local text = ("%s, pour %s.\n\nPayé depuis votre coffre de Gold, ou votre poche si le coffre ne suffit pas."):format(shown, priceText(price))
				if switching then
					text = text .. ("\n\n%s quittera vos appartements : un seul animal par joueur."):format(data.name ~= "" and data.name or "Votre animal actuel")
				end
				MRP.Confirm(switching and "Changer d'animal" or ("Adopter " .. (species == "dog" and "un chien" or "un chat")),
					text,
					function() send({ act = "adopt", species = species, price = price, name = nm, skin = st.skin, collar = st.collar, head = st.head }) end,
					{ confirmLabel = "Adopter" })
			end
		end
		btn:SizeToLabel()
		dress()
	end

	tabs.OnTabChanged = function(_, id)
		if not C.Species[id] then return end
		species = id
		fill()
	end
	tabs:SetActiveTab(species, true)
	fill()

	f:Open()
end

net.Receive("mrp_pets.Open", function()
	local data = MRP.Net.ReadTable()
	if istable(data) then build(data) end
end)

