-- oink.industries
-- lua source: addons/mrp_emotes/lua/mrp_emotes/sh_pose.lua












































MRP_Emotes = MRP_Emotes or {}

local DEFAULT_ENTER = 0.2
local DEFAULT_EXIT  = 0.25

 
 
 

 
 
 
 
 
 
 
local function boneList(frames)
	local seen, names = {}, {}

	for _, frame in ipairs(frames) do
		for bone in pairs(frame.bones or {}) do
			if not seen[bone] then
				seen[bone] = true
				names[#names + 1] = bone
			end
		end
	end

	table.sort(names)

	return names
end

 
 
 
 
 
 
local function keyframes(pose)
	if pose.frames then return pose.frames end

	local enter = pose.enter or DEFAULT_ENTER
	local frames = {
		{ t = 0 },
		{ t = enter, bones = pose.bones },
	}

	





	if pose.kind == "once" then
		local exit = pose.exit or DEFAULT_EXIT
		local hold = pose.hold or 0

		if hold > 0 then
			frames[#frames + 1] = { t = enter + hold, bones = pose.bones }
		end

		frames[#frames + 1] = { t = enter + hold + exit }
	end

	return frames
end

 
 
 
 
 
local function compile(pose, index)
	local frames = keyframes(pose)
	local names = boneList(frames)
	local count = #names

	local out = {}

	for i, frame in ipairs(frames) do
		local a = {}

		for b = 1, count do
			local ang = frame.bones and frame.bones[names[b]]
			local o = (b - 1) * 3

			a[o + 1] = ang and ang[1] or 0
			a[o + 2] = ang and ang[2] or 0
			a[o + 3] = ang and ang[3] or 0
		end

		out[i] = { t = frame.t or 0, a = a }
	end

	table.SortByMember(out, "t", true)

	pose.index = index
	pose.bones_ = names
	pose.count = count
	pose.keys = out
	pose.length = out[#out] and out[#out].t or 0
	pose.enterTime = pose.enter or DEFAULT_ENTER
	pose.exitTime = pose.exit or DEFAULT_EXIT

	




	local from = tonumber(pose.loop)

	if from and pose.kind ~= "once" and pose.length - from > 0 then
		pose.loopFrom = from
		pose.loopSpan = pose.length - from
	else
		pose.loopFrom, pose.loopSpan = nil, nil
	end

	return pose
end

 
MRP_Emotes.ByID = MRP_Emotes.ByID or {}

 
MRP_Emotes.Cats = MRP_Emotes.Cats or {}

 
 
 
function MRP_Emotes.Compile()
	local poses = MRP_Emotes.Poses or {}

	table.Empty(MRP_Emotes.ByID)
	table.Empty(MRP_Emotes.Cats)

	local cats = {}

	for i, pose in ipairs(poses) do
		compile(pose, i)

		MRP_Emotes.ByID[pose.id] = pose

		local cat = pose.cat or "Emotes"

		if not cats[cat] then
			cats[cat] = { name = cat, poses = {} }

			MRP_Emotes.Cats[#MRP_Emotes.Cats + 1] = cats[cat]
		end

		local into = cats[cat].poses
		into[#into + 1] = pose
	end

	





	MRP_Emotes.Bits = math.max(1, math.ceil(math.log(#poses + 2, 2)))

	return poses
end

 
 
 

 
function MRP_Emotes.Get(index)
	if not isnumber(index) then return nil end

	return MRP_Emotes.Poses[index]
end

 
function MRP_Emotes.Find(id)
	return MRP_Emotes.ByID[id]
end

 
 
 
function MRP_Emotes.Length(pose)
	return pose and pose.length or 0
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
function MRP_Emotes.Sample(pose, t, out, scale)
	local keys = pose.keys
	local n = #keys

	if n == 0 then return false end

	scale = scale or 1

	 
	 
	local from = pose.loopFrom

	if from and t > from then
		t = from + (t - from) % pose.loopSpan
	end

	 
	 
	 
	if t <= keys[1].t then
		for i = 1, pose.count * 3 do out[i] = 0 end

		return true
	end

	 
	 
	 
	if t >= keys[n].t then
		local a = keys[n].a

		for i = 1, pose.count * 3 do out[i] = a[i] * scale end

		return pose.kind ~= "once"
	end

	 
	 
	local from, to = keys[1], keys[2]

	for i = 2, n do
		if t <= keys[i].t then
			from, to = keys[i - 1], keys[i]
			break
		end
	end

	local span = to.t - from.t
	local f = span > 0 and (t - from.t) / span or 1

	









	local a, b = from.a, to.a

	for i = 1, pose.count * 3 do
		out[i] = (a[i] + (b[i] - a[i]) * f) * scale
	end

	return true
end

MRP_Emotes.Compile()

