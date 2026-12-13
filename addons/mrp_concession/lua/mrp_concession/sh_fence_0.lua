-- oink.industries
-- lua source: addons/mrp_concession/lua/mrp_concession/sh_fence.lua























MRP_Concession = MRP_Concession or {}

local C = MRP_Concession

C.FenceType = "concession_fence"







C.FenceDefaults = {
	{ key = "Utilitaires", value = "1 000 - 2 000" },
	{ key = "Deux-roues", value = "1 500 - 3 000" },
	{ key = "Citadines et compactes", value = "3 000 - 5 500" },
	{ key = "Pick-up", value = "4 000 - 8 000" },
	{ key = "Véhicules spéciaux", value = "4 500 - 9 000" },
	{ key = "Compétition et circuit", value = "5 500 - 10 500" },
	{ key = "Berlines et luxe", value = "5 500 - 11 000" },
	{ key = "Classiques américaines", value = "6 500 - 12 500" },
	{ key = "SUV et 4×4", value = "6 500 - 13 500" },
	{ key = "Muscle cars", value = "16 000 - 31 500" },
	{ key = "Coupés et sportives", value = "19 000 - 38 500" },
	{ key = "Supersportives", value = "50 000 - 100 000" },
	{ key = "Hypercars", value = "141 500 - 283 500" },
}

 
 
 
function C.FenceParseRange(text)
	if not isstring(text) then return nil end

	 
	 
	 
	local s = text:gsub("\194\160", ""):gsub("\226\128\175", ""):gsub("[%s%.]", "")

	local nums = {}
	for n in string.gmatch(s, "%d+") do nums[#nums + 1] = math.floor(tonumber(n) or 0) end

	local lo, hi = nums[1], nums[2] or nums[1]
	if not lo then return nil end

	if lo > hi then lo, hi = hi, lo end
	if hi <= 0 then return nil end

	return math.min(lo, C.MaxPrice), math.min(hi, C.MaxPrice)
end

 
 
 

local function register()
	if not MRP.Vendor or not isfunction(MRP.Vendor.Register) then return end

	MRP.Vendor.Register(C.FenceType, {
		label = "Receleur auto",
		icon = "tool",
		defaultTitle = "Receleur auto",
		model = "models/Humans/Group03/male_07.mdl",
		robbable = false,
		tab = "mrp_concession",

		canOpen = SERVER and function(ply)
			if C.FenceCanOpen then return C.FenceCanOpen(ply) end
		end or nil,

		onOpen = SERVER and function(ply, npc, entry)
			if C.FenceOpenFor then C.FenceOpenFor(ply, npc, entry) end
		end or nil,
	})
end

if MRP.Vendor and isfunction(MRP.Vendor.Register) then register() end

hook.Add("MRP.VendorLoaded", "mrp_concession.Fence", register)

 
 
 













 
function C.IsGoldVehicle(ent)
	return IsValid(ent) and ent:GetNW2Bool("MRPConcessionGold", false) == true
end

 
function C.GoldProtected(ent)
	if not C.IsGoldVehicle(ent) then return false end

	return not (MRP.Settings and MRP.Settings.Get("mrp_concession", "gold_protect") == false)
end

hook.Add("canLockpick", "mrp_concession.GoldProtect", function(ply, ent)
	if not C.GoldProtected(ent) then return end

	 
	if SERVER and IsValid(ply) and (ply.mrpGoldLockRefus or 0) < CurTime() then
		ply.mrpGoldLockRefus = CurTime() + 3
		MRP.NotifyPlayer(ply, "Ce véhicule de prestige ne se crochète pas.", "danger", 4)
	end

	return false
end, HOOK_HIGH)

 
 
 

if not MRP.Settings then return end

local function reg(def) MRP.Settings.Register("mrp_concession", def) end

reg({ key = "fence_section", type = "section", label = "Receleur auto" })

reg({
	key = "gold_protect", type = "bool", default = true,
	label = "Véhicules achetés en Gold : jamais crochetés",
	help = "Un véhicule payé en Gold (boutique en jeu ou PNJ de prestige) ne se crochète pas, "
		.. "et le receleur ne le reprend jamais, que cette case soit cochée ou non.",
})

reg({
	key = "fence_prices", type = "pairlist", default = C.FenceDefaults,
	maxrows = 48, maxkey = 64, maxlen = 24,
	label = "Tranches de rachat par catégorie",
	help = "Ce que le receleur paie un véhicule volé : un montant tiré au hasard dans la tranche "
		.. "de sa catégorie (« 8 500 - 17 000 », ou un seul montant). Une catégorie absente ou à 0 "
		.. "n'est pas rachetée. Le receleur se pose dans l'éditeur de pose ({touche:@mrp_pose}), type « Receleur auto ».",
	valuelabel = "Tranche en $",
	addlabel = "Choisir une catégorie…",
	options = CLIENT and function()
		local data = MRP.Sync.Get("mrp_concession.catalog")
		local seen, out = {}, {}

		for _, v in ipairs(istable(data) and data.vehicles or {}) do
			local cat = v.category

			 
			 
			if isstring(cat) and cat ~= "" and not v.gold and not seen[cat] then
				seen[cat] = true
				out[#out + 1] = { value = cat, label = cat, suggest = "0 - 0" }
			end
		end

		table.sort(out, function(a, b) return a.label < b.label end)

		return out
	end or nil,
})

reg({
	key = "fence_duration", type = "number", default = 60,
	min = 10, max = 600, decimals = 0, suffix = " s",
	label = "Durée du rachat",
	help = "Le temps que le receleur met à reprendre le véhicule. Le voleur reste près du véhicule "
		.. "tout du long : s'il s'éloigne, ou si quelqu'un reprend le volant, le rachat est annulé.",
})

reg({
	key = "fence_min_police", type = "number", default = 2,
	min = 0, max = 32, decimals = 0,
	label = "Policiers en ville pour revendre",
	help = "En dessous de ce nombre, le receleur ne rachète rien : il ne prend pas le risque "
		.. "quand la ville est vide de police. 0 : aucun minimum.",
})

reg({
	key = "fence_vehicle_cooldown", type = "number", default = 120,
	min = 0, max = 1440, decimals = 0, suffix = " min",
	label = "Délai avant de racheter le même véhicule",
	help = "Un véhicule racheté ne peut plus l'être avant ce délai, même ressorti par son "
		.. "propriétaire. 0 : aucun délai.",
})

reg({
	key = "fence_thief_cooldown", type = "number", default = 20,
	min = 0, max = 240, decimals = 0, suffix = " min",
	label = "Délai entre deux rachats d'un même voleur",
	help = "0 : aucun délai.",
})

reg({
	key = "fence_owner_cooldown", type = "number", default = 120,
	min = 0, max = 1440, decimals = 0, suffix = " min",
	label = "Délai avant de racheter un véhicule du même propriétaire",
	help = "Un propriétaire dont un véhicule vient d'être racheté ne se fait plus receler, "
		.. "aucun de ses véhicules, avant ce délai. 0 : aucun délai.",
})

reg({
	key = "fence_impound", type = "number", default = 30,
	min = 0, max = 1440, decimals = 0, suffix = " min",
	label = "Immobilisation du véhicule racheté",
	help = "Le véhicule racheté repart au garage de son propriétaire, qui ne peut pas le ressortir "
		.. "avant ce délai. 0 : il le ressort aussitôt.",
})

reg({
	key = "fence_same_gang", type = "bool", default = true,
	label = "Refuser entre membres d'une même bande",
	help = "Le receleur ne rachète pas le véhicule d'un membre de la bande du voleur (mrp_gang).",
})

reg({
	key = "fence_distance", type = "number", default = 600,
	min = 150, max = 3000, decimals = 0, suffix = " u",
	label = "Distance du véhicule au receleur",
	help = "Le véhicule doit être garé à moins de cette distance du PNJ, et y rester pendant le rachat.",
})

reg({
	key = "fence_stay", type = "number", default = 300,
	min = 100, max = 1500, decimals = 0, suffix = " u",
	label = "Distance du voleur au véhicule",
	help = "Le voleur reste à moins de cette distance de son véhicule pendant le rachat.",
})

