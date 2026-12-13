-- oink.industries
-- lua source: addons/mrp_vendor/lua/mrp_vendor/sh_vendor.lua




























MRP = MRP or {}
MRP.Vendor = MRP.Vendor or {}

local Vendor = MRP.Vendor

Vendor.MaxID = 32
Vendor.MaxLabel = 48
Vendor.MaxTitle = 48

 
 
 
Vendor.TypeRegistry = Vendor.TypeRegistry or {}

local TYPES = Vendor.TypeRegistry

 
 
 

 
 
 
 
 
 
function Vendor.CleanID(id)
	return MRP.CleanID(id, { max = Vendor.MaxID })
end

 
 
 
 
 
 
 
 
 
function Vendor.Register(id, def)
	id = Vendor.CleanID(id)
	if not id then return false, "identifiant invalide" end
	if not istable(def) then return false, "definition invalide" end

	local label = MRP.CleanLine and MRP.CleanLine(def.label, Vendor.MaxLabel)
		or tostring(def.label or "")

	if label == "" then return false, "label manquant" end

	 
	 
	 
	TYPES[id] = {
		id = id,
		label = label,
		icon = isstring(def.icon) and def.icon or "home",
		defaultTitle = MRP.CleanLine and MRP.CleanLine(def.defaultTitle, Vendor.MaxTitle)
			or tostring(def.defaultTitle or label),
		model = isstring(def.model) and def.model or nil,
		robbable = def.robbable ~= false,

		 
		 
		tab = isstring(def.tab) and def.tab or nil,
		models = istable(def.models) and def.models or nil,

		 
		 
		 
		ownPose = def.ownPose == true,

		 
		 
		 
		 
		 
		person = isstring(def.person) and def.person ~= "" and (MRP.CleanLine and MRP.CleanLine(def.person, 40) or def.person) or nil,
		ton = (def.ton == "rue" or def.ton == "poli") and def.ton or nil,
		ownPresence = def.ownPresence == true,

		





		poseFields = SERVER and istable(def.poseFields) and def.poseFields or nil,

		 
		 
		 
		 
		rob = istable(def.rob) and {
			duration = tonumber(def.rob.duration),
			rewardMin = tonumber(def.rob.rewardMin),
			rewardMax = tonumber(def.rob.rewardMax),
			bags = tonumber(def.rob.bags),
			crime = isstring(def.rob.crime) and def.rob.crime or nil,
		} or nil,

		 
		 
		 
		onOpen = isfunction(def.onOpen) and def.onOpen or nil,
		canOpen = isfunction(def.canOpen) and def.canOpen or nil,
		 
		serves = isfunction(def.serves) and def.serves or nil,
		onRobbed = isfunction(def.onRobbed) and def.onRobbed or nil,

		 
		 
		 
		dress = def.dress == true,

		 
		 
		 
		describe = CLIENT and isfunction(def.describe) and def.describe or nil,
	}

	hook.Run("MRP_Vendor.Registered", id)

	return true
end

 
function Vendor.Get(id)
	id = Vendor.CleanID(id)

	return id and TYPES[id] or nil
end

 
function Vendor.Exists(id)
	return Vendor.Get(id) ~= nil
end

 
 
 
 
 
 
function Vendor.Types()
	local out = {}

	for _, def in pairs(TYPES) do out[#out + 1] = def end

	table.sort(out, function(a, b) return a.id < b.id end)

	return out
end

 
function Vendor.Forget(id)
	id = Vendor.CleanID(id)
	if id then TYPES[id] = nil end
end

