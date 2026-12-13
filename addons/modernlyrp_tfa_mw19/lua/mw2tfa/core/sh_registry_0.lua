-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/sh_registry.lua
 
 
 

MW2TFA.Atts = MW2TFA.Atts or {}
MW2TFA.Weapons = MW2TFA.Weapons or {}
MW2TFA.WeaponEvents = MW2TFA.WeaponEvents or {}

MW2TFA.TFAPrefix = "mw19_"
MW2TFA.AttsFolder = "mw2tfa/atts"
MW2TFA.SoundsFolder = "mw2tfa/sounds"

 
 
 

function MW2TFA.GetAttachmentBaseClass(base)
	MW2TFA.Atts[base] = MW2TFA.Atts[base] or {}
	return MW2TFA.Atts[base]
end

local function compileFile(path)
	 
	 
	local fn = CLIENT and CompileFile(path) or nil

	if not isfunction(fn) then
		local content = file.Read(path, "LUA")

		if content == nil then
			MW2TFA.Error("missing attachment file %s", path)
			return false
		end

		fn = CompileString(content, "MW2TFA_" .. path, false)
	end

	if isstring(fn) then
		MW2TFA.Error("attachment %s failed to compile: %s", path, fn)
		return false
	end

	local ok, err = pcall(fn)

	if not ok then
		MW2TFA.Error("attachment %s errored: %s", path, tostring(err))
		return false
	end

	return true
end

local function loadAttachment(dir, fileName)
	local path = dir .. fileName

	if SERVER then
		AddCSLuaFile(path)
	end

	local previous = ATTACHMENT
	ATTACHMENT = {}

	if compileFile(path) then
		local name = string.StripExtension(fileName)

		if ATTACHMENT.Base == name then
			MW2TFA.Error("attachment %s inherits from itself", path)
		else
			ATTACHMENT.ClassName = name
			ATTACHMENT.Folder = dir
			table.Merge(MW2TFA.GetAttachmentBaseClass(name), table.Copy(ATTACHMENT))
		end
	end

	ATTACHMENT = previous
end

local function loadDir(dir)
	dir = dir .. "/"
	local files, dirs = file.Find(dir .. "*", "LUA")

	for _, f in ipairs(files) do
		if string.EndsWith(f, ".lua") then
			loadAttachment(dir, f)
		end
	end

	for _, d in ipairs(dirs) do
		loadDir(dir .. d)
	end
end

local function inherit(current, base)
	for k, v in pairs(base) do
		if not istable(v) then
			if current[k] == nil then
				current[k] = v
			end
		else
			if current[k] == nil then
				current[k] = {}
			end

			if istable(current[k]) then
				inherit(current[k], v)
			end
		end
	end
end

function MW2TFA.LoadAttachments()
	table.Empty(MW2TFA.Atts)
	loadDir(MW2TFA.AttsFolder)

	 
	for name, att in pairs(MW2TFA.Atts) do
		if name ~= "att_base" then
			if att.Base == nil or MW2TFA.Atts[att.Base] == nil or att.ClassName == nil then
				MW2TFA.Debug("dropping attachment %s (missing base %s)", tostring(name), tostring(att.Base))
				MW2TFA.Atts[name] = nil
			end
		end
	end

	 
	local changed = true
	while changed do
		changed = false
		for name, att in pairs(MW2TFA.Atts) do
			if name ~= "att_base" and MW2TFA.Atts[att.Base] == nil then
				MW2TFA.Atts[name] = nil
				changed = true
			end
		end
	end

	for _, att in pairs(MW2TFA.Atts) do
		local baseClass = MW2TFA.Atts[att.Base or ""]

		while baseClass ~= nil do
			inherit(att, baseClass)
			baseClass = MW2TFA.Atts[baseClass.Base or ""]
		end
	end

	MW2TFA.AttachmentCount = table.Count(MW2TFA.Atts)
	MW2TFA.Debug("loaded %d MW attachments", MW2TFA.AttachmentCount)
	hook.Run("MW2TFA_AttachmentsLoaded")
end

function MW2TFA.GetAttachment(class)
	return MW2TFA.Atts[class]
end

 
function MW2TFA.GetAttachmentCategory(class)
	local att = MW2TFA.Atts[class]
	return att and att.Category or nil
end

 
 
 

local function includeDir(dir)
	dir = dir .. "/"
	local files, dirs = file.Find(dir .. "*", "LUA")

	for _, f in ipairs(files) do
		if string.EndsWith(f, ".lua") then
			AddCSLuaFile(dir .. f)
			include(dir .. f)
		end
	end

	for _, d in ipairs(dirs) do
		includeDir(dir .. d)
	end
end

function MW2TFA.LoadSounds()
	includeDir(MW2TFA.SoundsFolder)
end

 
 
 

 
function MW2TFA.RegisterWeapon(mwClass, data)
	data.MWClass = mwClass
	data.PrintName = MW2TFA.RealNames and MW2TFA.RealNames[mwClass] or data.PrintName
	MW2TFA.Weapons[mwClass] = data
	return data
end

function MW2TFA.RegisterWeaponEvents(mwClass, events)
	MW2TFA.WeaponEvents[mwClass] = events
	return events
end

function MW2TFA.TFAIdFromClass(class)
	return MW2TFA.TFAPrefix .. class
end

function MW2TFA.ClassFromTFAId(id)
	if not isstring(id) then return nil end
	if string.sub(id, 1, #MW2TFA.TFAPrefix) ~= MW2TFA.TFAPrefix then return nil end
	return string.sub(id, #MW2TFA.TFAPrefix + 1)
end

