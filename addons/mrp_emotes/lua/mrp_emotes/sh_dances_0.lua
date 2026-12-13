-- oink.industries
-- lua source: addons/mrp_emotes/lua/mrp_emotes/sh_dances.lua










































MRP_Emotes = MRP_Emotes or {}

 
 
MRP_Emotes.DanceModel = "models/modernlyrp/danses_02.mdl"

 
MRP_Emotes.DancePrefix = "mrp_dance_"







MRP_Emotes.DanceBones = {
	"Pelvis", "Spine", "Spine1", "Spine2", "Spine4", "Neck1", "Head1",
	"R_Clavicle", "R_UpperArm", "R_Forearm", "R_Hand", "L_Clavicle",
	"L_UpperArm", "L_Forearm", "L_Hand", "R_Thigh", "R_Calf", "R_Foot",
	"R_Toe0", "L_Thigh", "L_Calf", "L_Foot", "L_Toe0", "R_Finger0",
	"R_Finger01", "R_Finger02", "R_Finger1", "R_Finger11", "R_Finger12",
	"R_Finger2", "R_Finger21", "R_Finger22", "R_Finger3", "R_Finger31",
	"R_Finger32", "R_Finger4", "R_Finger41", "R_Finger42", "L_Finger0",
	"L_Finger01", "L_Finger02", "L_Finger1", "L_Finger11", "L_Finger12",
	"L_Finger2", "L_Finger21", "L_Finger22", "L_Finger3", "L_Finger31",
	"L_Finger32", "L_Finger4", "L_Finger41", "L_Finger42",
}







MRP_Emotes.Tiers = MRP_Emotes.Tiers or {}

local tiers = {
	commune   = { name = "Commune",   money = 5000,  gold = nil },
	populaire = { name = "Populaire", money = 15000, gold = nil },
	exclusive = { name = "Exclusive", money = nil,   gold = 300000 },
}

table.Empty(MRP_Emotes.Tiers)

for k, v in pairs(tiers) do MRP_Emotes.Tiers[k] = v end






local list = {
	 
	{ id = "wave",           name = "Coucou",              cat = "Gestes", tier = "commune" },
	{ id = "hello_friend",   name = "Salut l'ami",         cat = "Gestes", tier = "commune" },
	{ id = "thumbs_up",      name = "Pouce levé",          cat = "Gestes", tier = "commune" },
	{ id = "respect",        name = "Respect",             cat = "Gestes", tier = "commune" },
	{ id = "slow_clap",      name = "Applaudir lentement", cat = "Gestes", tier = "commune" },
	{ id = "golf_clap",      name = "Applaudir poliment",  cat = "Gestes", tier = "commune" },
	{ id = "sad_claps",      name = "Bravo sans conviction", cat = "Gestes", tier = "commune" },
	{ id = "laugh_it_up",    name = "Éclat de rire",       cat = "Gestes", tier = "commune" },
	{ id = "facepalm",       name = "Consterné",           cat = "Gestes", tier = "commune" },
	{ id = "confused",       name = "Perplexe",            cat = "Gestes", tier = "commune" },
	{ id = "denied",         name = "Refus",               cat = "Gestes", tier = "commune" },
	{ id = "flex_on_em",     name = "Gonfler les bras",    cat = "Gestes", tier = "commune" },
	 
	{ id = "dance_moves",     name = "Pas de danse",       cat = "Incontournables", tier = "populaire" },
	{ id = "floss",           name = "Floss",              cat = "Incontournables", tier = "exclusive" },
	{ id = "orange_justice",  name = "Orange Justice",     cat = "Incontournables", tier = "exclusive" },
	{ id = "take_the_l",      name = "Loser",              cat = "Incontournables", tier = "exclusive" },
	{ id = "best_mates",      name = "Meilleurs potes",    cat = "Incontournables", tier = "populaire" },
	{ id = "electro_shuffle", name = "Électro shuffle",    cat = "Incontournables", tier = "exclusive" },
	{ id = "the_renegade",    name = "Renegade",           cat = "Incontournables", tier = "exclusive" },
	{ id = "boneless",        name = "Désarticulé",        cat = "Incontournables", tier = "populaire" },
	{ id = "hype",            name = "Hype",               cat = "Incontournables", tier = "populaire" },
	{ id = "fresh",           name = "Fresh",              cat = "Incontournables", tier = "populaire" },
	{ id = "groove_jam",      name = "Groove",             cat = "Incontournables", tier = "populaire" },
	{ id = "smooth_moves",    name = "Tout en souplesse",  cat = "Incontournables", tier = "populaire" },
	 
	{ id = "laid_back_shuffle", name = "Shuffle tranquille", cat = "Soirée", tier = "populaire" },
	{ id = "pop_lock",        name = "Pop and lock",       cat = "Soirée", tier = "populaire" },
	{ id = "disco_fever",     name = "Disco",              cat = "Soirée", tier = "populaire" },
	{ id = "electro_swing",   name = "Électro swing",      cat = "Soirée", tier = "populaire" },
	{ id = "get_funky",       name = "Funky",              cat = "Soirée", tier = "populaire" },
	{ id = "billy_bounce",    name = "Billy Bounce",       cat = "Soirée", tier = "populaire" },
	{ id = "blinding_lights", name = "Blinding Lights",    cat = "Soirée", tier = "exclusive" },
	{ id = "toosie_slide",    name = "Toosie Slide",       cat = "Soirée", tier = "exclusive" },
	{ id = "scenario",        name = "Scénario",           cat = "Soirée", tier = "populaire" },
	{ id = "tidy",            name = "Impeccable",         cat = "Soirée", tier = "populaire" },
	{ id = "running_man",     name = "Running man",        cat = "Soirée", tier = "populaire" },
	{ id = "the_robot",       name = "Le robot",           cat = "Soirée", tier = "populaire" },
	 
	{ id = "wiggle",          name = "Déhanché",           cat = "Show", tier = "populaire" },
	{ id = "crazy_feet",      name = "Pieds fous",         cat = "Show", tier = "populaire" },
	{ id = "ride_the_pony",   name = "Au galop",           cat = "Show", tier = "populaire" },
	{ id = "breakin",         name = "Breakdance",         cat = "Show", tier = "exclusive" },
	{ id = "hula",            name = "Hula",               cat = "Show", tier = "populaire" },
	{ id = "rock_out",        name = "Guitare imaginaire", cat = "Show", tier = "populaire" },
	{ id = "jubilation",      name = "Jubilation",         cat = "Show", tier = "populaire" },
	{ id = "gun_show",        name = "Biceps",             cat = "Show", tier = "populaire" },
	{ id = "zany",            name = "Loufoque",           cat = "Show", tier = "populaire" },
	{ id = "capoeira",        name = "Capoeira",           cat = "Show", tier = "populaire" },
	{ id = "poki",            name = "Poki",               cat = "Show", tier = "populaire" },
	{ id = "bhangra_boogie",  name = "Bhangra",            cat = "Show", tier = "populaire" },
	 
	{ id = "macarena_dance",  name = "Macarena",           cat = "Cultes", tier = "populaire" },
	{ id = "caramelldansen",  name = "Caramelldansen",     cat = "Cultes", tier = "populaire" },
	{ id = "take_on_me",      name = "Take On Me",         cat = "Cultes", tier = "populaire", move = true },
	{ id = "friday_night",    name = "Vendredi soir",      cat = "Cultes", tier = "populaire" },
	{ id = "never_gonna",     name = "Never Gonna",        cat = "Cultes", tier = "exclusive" },
	{ id = "heavy_conga",     name = "Conga",              cat = "Cultes", tier = "populaire", move = true },
	{ id = "all_aerobic",     name = "Aérobic",            cat = "Cultes", tier = "populaire" },
	{ id = "dance_therapy",   name = "Thérapie dansée",    cat = "Cultes", tier = "populaire" },
	{ id = "make_it_rain",    name = "Pluie de billets",   cat = "Cultes", tier = "exclusive" },
	{ id = "living_large",    name = "Grand train",        cat = "Cultes", tier = "exclusive" },
	{ id = "star_power",      name = "Star",               cat = "Cultes", tier = "exclusive" },
	{ id = "no_sweat",        name = "Même pas mal",       cat = "Cultes", tier = "populaire" },
}






local COMMON = {
	kind = "dance",
	enter = 0.25,
	exit = 0.3,
	breakOnMove = true,
}

 
 
 
 
 
function MRP_Emotes.AppendDances()
	local poses = MRP_Emotes.Poses
	if not poses then return end

	for i = #poses, 1, -1 do
		if poses[i].kind == "dance" then table.remove(poses, i) end
	end

	for _, d in ipairs(list) do
		local pose = table.Copy(COMMON)

		for k, v in pairs(d) do pose[k] = v end

		pose.seq = MRP_Emotes.DancePrefix .. d.id

		 
		 
		if d.move then pose.breakOnMove = false end
		poses[#poses + 1] = pose
	end
end

 
function MRP_Emotes.IsDance(pose)
	return pose ~= nil and pose.kind == "dance"
end

 
 
 
 
 
function MRP_Emotes.Sellable(pose)
	return pose ~= nil and (pose.kind == "dance" or isnumber(pose.gold))
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_Emotes.Retarget(n, map, orig, animWorld, out, root, origin, scale)
	scale = scale or 1

	for i = 0, n - 1 do
		local o = orig[i]
		local new

		if o then
			local j, p = map.bone[i], map.parent[i]
			local pd = p >= 0 and out[p] or nil

			if j and not pd then
				 
				 
				new = animWorld(j)

				if new and (root or (origin and scale ~= 1)) then
					local pos = new:GetTranslation()

					if origin and scale ~= 1 then pos = origin + (pos - origin) * scale end
					if root then pos = Vector(root.x, root.y, pos.z) end

					new:SetTranslation(pos)
				end
			elseif j and map.bone[p] then
				local ap, am = animWorld(map.bone[p]), animWorld(j)

				if ap and am then
					local loc = ap:GetInverseTR() * am
					loc:SetTranslation((orig[p]:GetInverseTR() * o):GetTranslation())

					new = pd * loc
				end
			end

			






			if not new and pd and orig[p] then
				new = pd * (orig[p]:GetInverseTR() * o)
			end

			new = new or o
		end

		out[i] = new
	end

	return out
end








hook.Add("SetupMove", "MRP_Emotes.DanceWalk", function(ply, mv)
	local pose = MRP_Emotes.Current and MRP_Emotes.Current(ply)
	if not (pose and pose.move) then return end

	local walk = ply:GetWalkSpeed()

	if mv:GetMaxClientSpeed() > walk then mv:SetMaxClientSpeed(walk) end
	if mv:GetMaxSpeed() > walk then mv:SetMaxSpeed(walk) end
end)

 
 
 

 
 
 
 
 
 
 
 
function MRP_Emotes.Price(pose, currency)
	if not MRP_Emotes.Sellable(pose) then return nil end
	 
	if pose.free then return nil end

	




	if not MRP_Emotes.IsDance(pose) then
		if currency ~= "gold" then return nil end

		return MRP_Emotes.GoldPrice(pose, pose.gold)
	end

	local tier = MRP_Emotes.Tiers[pose.tier or ""]
	if not tier then return nil end

	if currency == "money" then
		if not tier.money then return nil end

		local v = MRP_Emotes.Setting("price_" .. pose.tier .. "_money", tier.money)
		v = math.floor(tonumber(v) or 0)

		return v > 0 and v or nil
	end

	if currency == "gold" then
		if not tier.gold then return nil end

		 
		 
		local g = MRP_Emotes.Setting("price_" .. pose.tier .. "_gold", tier.gold / 1e6)
		local v = math.floor((tonumber(g) or 0) * 1e6 + 0.5)

		return MRP_Emotes.GoldPrice(pose, v > 0 and v or nil)
	end

	return nil
end

 
 
 
 
function MRP_Emotes.PriceFor(ply, pose, currency)
	local v = MRP_Emotes.Price(pose, currency)

	if v and currency == "money" and MRP.UltraCosmeticPrice then v = MRP.UltraCosmeticPrice(ply, v) end

	return v
end

 
function MRP_Emotes.GoldPrice(pose, base)
	local fn = MRP_Shop and MRP_Shop.GoldPrice
	if not fn then return base end

	return fn("dances", pose.id, base)
end

 
function MRP_Emotes.FreeDances(ply)
	if MRP_Emotes.Setting("staff_free", false) ~= true then return false end

	return MRP and MRP.HasAccess and MRP.HasAccess(ply, MRP_Emotes.PRIV_ALL) or false
end

 
function MRP_Emotes.DancesEnabled()
	return MRP_Emotes.Setting("dances", true) ~= false
end







MRP_Emotes.PRIV_ALL = "mrp_emotes_alldances"
MRP_Emotes.PRIV_MANAGE = "mrp_emotes_manage"

if MRP and MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(MRP_Emotes.PRIV_ALL, "superadmin",
		"Jouer toutes les danses sans les acheter")
	MRP.RegisterPrivilege(MRP_Emotes.PRIV_MANAGE, "superadmin",
		"Attribuer ou retirer des danses a un joueur")
end

 
 
 

if MRP and MRP.Settings then
	local Settings = MRP.Settings

	Settings.Register("mrp_emotes", {
		key = "dances", type = "bool", default = true,
		label = "Activer les danses",
		help = "Décoché, les danses disparaissent de la roue et ne s'achètent plus. Celles déjà achetées restent acquises.",
	})

	 
	 
	local function grantFlow(grant)
		local players = player.GetHumans()
		table.sort(players, function(a, b) return string.lower(MRP.NomStaff(a)) < string.lower(MRP.NomStaff(b)) end)

		if #players == 0 then return MRP.Notify("Aucun joueur connecté.", "info") end

		local choices = {}
		for i, p in ipairs(players) do choices[i] = { label = MRP.NomStaff(p), icon = "user" } end

		MRP.Choose(grant and "Offrir une danse à qui ?" or "Retirer une danse à qui ?", choices, function(index)
			local target = players[index]
			if not IsValid(target) then return end

			local dances = { { id = "all", name = grant and "Toutes les danses" or "Toutes ses danses" } }
			for _, pose in ipairs(MRP_Emotes.Poses or {}) do
				if MRP_Emotes.Sellable(pose) and not pose.free then dances[#dances + 1] = pose end
			end

			local labels = {}
			for i, pose in ipairs(dances) do labels[i] = { label = pose.name or pose.id, icon = "star" } end

			MRP.Choose(grant and "Quelle danse offrir ?" or "Quelle danse retirer ?", labels, function(j)
				local pose = dances[j]
				if not pose or not IsValid(target) then return end

				net.Start("mrp_emotes.AdminGrant")
					net.WriteUInt(target:UserID(), 32)
					MRP.Net.WriteString(pose.id, 48)
					net.WriteBool(grant)
				net.SendToServer()
			end)
		end)
	end

	Settings.Register("mrp_emotes", {
		key = "staff_grant", type = "action",
		label = "Offrir une danse à un joueur",
		help = "Elle lui appartient sur tous ses personnages, comme s'il l'avait achetée (geste de mrp_emotes_grant).",
		button = "Choisir…", icon = "plus", variant = "secondary",
		onClick = CLIENT and function() grantFlow(true) end or nil,
	})

	Settings.Register("mrp_emotes", {
		key = "staff_revoke", type = "action",
		label = "Retirer une danse à un joueur",
		help = "Pour un remboursement ou une erreur d'attribution. Rien n'est rendu : la danse disparaît de sa roue.",
		button = "Choisir…", icon = "trash", variant = "danger",
		onClick = CLIENT and function() grantFlow(false) end or nil,
	})

	Settings.Register("mrp_emotes", {
		key = "staff_free", type = "bool", default = false,
		label = "Le staff joue toutes les danses sans les acheter",
		help = "Pour ceux qui ont le privilège mrp_emotes_alldances (superadmin par défaut). Décoché, le staff achète comme tout le monde.",
	})

	for _, key in ipairs({ "commune", "populaire", "exclusive" }) do
		local t = tiers[key]

		if t.money then
			Settings.Register("mrp_emotes", {
				key = "price_" .. key .. "_money", type = "number", default = t.money,
				min = 1, max = 10000000, decimals = 0,
				label = ("Danse %s : prix en argent"):format(t.name:lower()),
				help = "Payé une fois, la danse appartient au joueur sur tous ses personnages. "
					.. "Les danses de ce palier ne s'achètent qu'en argent.",
			})
		end

		if t.gold then
			Settings.Register("mrp_emotes", {
				key = "price_" .. key .. "_gold", type = "number", default = t.gold / 1e6,
				min = 0.0001, max = 100, decimals = 4, suffix = " G",
				label = ("Danse %s : prix en Gold"):format(t.name:lower()),
				help = "Les danses exclusives ne s'achètent qu'en Gold, ici ou dans la boutique en jeu.",
			})
		end
	end
end

 
 
if MRP_Emotes.Poses and #MRP_Emotes.Poses > 0 then
	MRP_Emotes.AppendDances()

	if MRP_Emotes.Compile then MRP_Emotes.Compile() end
end

