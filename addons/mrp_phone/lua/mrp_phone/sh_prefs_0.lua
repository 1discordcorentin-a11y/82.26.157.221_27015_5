-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/sh_prefs.lua






















local P = MRP_Phone
local L = P.Limits

local function isId(v)
	return isstring(v) and #v > 0 and #v <= L.Id and string.match(v, "^[%w_]+$") ~= nil
end

local function oneOf(v, list, def)
	for _, e in ipairs(list) do
		if e.id == v then return v end
	end
	return def
end

local function int(v)
	v = tonumber(v)
	if not v or v ~= v or v == math.huge or v == -math.huge then return nil end
	return math.floor(v)
end

 
 
local function cleanLayout(pages, dock, grid, vip)
	local seen = {}
	local outDock = {}

	if istable(dock) then
		 
		for i = 1, math.min(#dock, 16) do
			if #outDock >= L.Dock then break end

			local id = dock[i]
			if isId(id) and P.Apps[id] and not seen[id] then
				seen[id] = true
				outDock[#outDock + 1] = id
			end
		end
	end

	local outPages = {}
	local seenFolder = {}

	if istable(pages) then
		for p = 1, math.min(#pages, L.Pages) do
			local page = pages[p]
			local occupied = {}
			local items = {}

			if istable(page) then
				for i = 1, math.min(#page, grid.cols * grid.rows) do
					local it = page[i]

					if istable(it) then
						local x, y = int(it.x), int(it.y)
						local t = it.t
						local w, h = 1, 1

						if t == "w" then
							w, h = int(it.w) or 0, int(it.h) or 0

							 
							local def = isId(it.id) and P.Widgets[it.id]
							local to = def and def.resize and def.resize[w .. "x" .. h]
							if to then w, h = to[1], to[2] end
						end

						local ok = x and y and isId(it.id)
							and x >= 1 and y >= 1 and x + w - 1 <= grid.cols and y + h - 1 <= grid.rows

						local folderApps

						if ok and t == "a" then
							ok = P.Apps[it.id] ~= nil and not seen[it.id]
						elseif ok and t == "f" then
							 
							 
							ok = not seenFolder[it.id] and istable(it.apps)
							if ok then
								folderApps = {}
								for k = 1, math.min(#it.apps, 16) do
									local id = it.apps[k]
									if #folderApps < L.Folder and isId(id) and P.Apps[id] and not seen[id] then
										seen[id] = true
										folderApps[#folderApps + 1] = id
									end
								end
								ok = #folderApps > 0
							end
						elseif ok and t == "w" then
							ok = P.WidgetFits(it.id, w, h) and (vip or not P.Widgets[it.id].vip)
						else
							ok = false
						end

						 
						if ok then
							for cx = x, x + w - 1 do
								for cy = y, y + h - 1 do
									if occupied[cx .. ":" .. cy] then ok = false end
								end
							end
						end

						if ok then
							for cx = x, x + w - 1 do
								for cy = y, y + h - 1 do occupied[cx .. ":" .. cy] = true end
							end

							if t == "a" then
								seen[it.id] = true
								items[#items + 1] = { t = "a", id = it.id, x = x, y = y }
							elseif t == "f" then
								seenFolder[it.id] = true
								items[#items + 1] = { t = "f", id = it.id, name = P.CleanFolderName(it.name), apps = folderApps, x = x, y = y }
							else
								items[#items + 1] = { t = "w", id = it.id, x = x, y = y, w = w, h = h }
							end
						end
					end
				end
			end

			outPages[#outPages + 1] = items
		end
	end

	return outPages, outDock
end

 
 
 
 
 
function P.CleanPrefs(t, ply, keepPremium)
	t = istable(t) and t or {}

	local d = P.Defaults
	local vip = keepPremium or P.HasUltra(ply)
	local prem = P.Premium
	local out = {}

	out.accent = isId(t.accent) and t.accent or d.accent
	out.wall   = isId(t.wall) and t.wall or d.wall
	out.frame  = isId(t.frame) and t.frame or d.frame
	out.shape  = isId(t.shape) and t.shape or d.shape
	out.icons  = oneOf(t.icons, P.IconStyles, d.icons)
	out.grid   = oneOf(t.grid, P.Grids, d.grid)
	out.text   = oneOf(t.text, P.TextSizes, d.text)
	out.tone   = oneOf(t.tone, P.Tones, d.tone)
	out.labels = t.labels ~= false
	out.silent = t.silent == true
	out.lockNotifs = t.lockNotifs ~= false

	local size = tonumber(t.size)
	out.size = (size and size == size) and math.Round(math.Clamp(size, 0.85, 1.15), 2) or d.size

	local url = isstring(t.url) and string.Trim(t.url) or ""
	out.url = (url ~= "" and MRP.ValidURL(url, L.Url)) and url or ""

	if not vip then
		if prem.wall[out.wall] then out.wall = d.wall end
		if prem.frame[out.frame] then out.frame = d.frame end
		if prem.grid[out.grid] then out.grid = d.grid end
		if prem.tone[out.tone] then out.tone = d.tone end
		if prem.url then out.url = "" end
	end

	 
	if istable(t.pages) or istable(t.dock) then
		out.pages, out.dock = cleanLayout(t.pages, t.dock, P.GridById[out.grid], vip)
	end

	return out
end

 
 
 

 
 
 
 
function P.DefaultLayout(apps, grid)
	local dock, rest = {}, {}

	for _, app in ipairs(apps) do
		if app.dock and #dock < L.Dock then dock[#dock + 1] = app.id else rest[#rest + 1] = app end
	end

	local pages = { {} }

	if P.Widgets.clock and P.WidgetFits("clock", grid.cols, 1) then
		pages[1][1] = { t = "w", id = "clock", x = 1, y = 1, w = grid.cols, h = 1 }
	end

	return P.PlaceMissing(pages, dock, rest, grid, true)
end

 
function P.FoldersOf(pages)
	local out = {}
	for _, page in ipairs(pages) do
		for _, it in ipairs(page) do
			if it.t == "f" then out[it.id] = it end
		end
	end
	return out
end

 
 
 
 
 
function P.PlaceMissing(pages, dock, apps, grid, makeFolders)
	local placed = {}

	for _, id in ipairs(dock) do placed[id] = true end
	for _, page in ipairs(pages) do
		for _, it in ipairs(page) do
			if it.t == "a" then placed[it.id] = true end
			if it.t == "f" then
				for _, id in ipairs(it.apps) do placed[id] = true end
			end
		end
	end

	local folders = P.FoldersOf(pages)

	 
	local missing = {}
	for _, app in ipairs(apps) do
		if not placed[app.id] then missing[#missing + 1] = app end
	end

	local count = {}
	if makeFolders then
		for _, app in ipairs(missing) do
			local f = app.folder
			if f and P.FolderDefs[f] and not folders[f] then count[f] = (count[f] or 0) + 1 end
		end
	end

	local entries = {}
	for _, app in ipairs(missing) do
		local f = app.folder
		local into = f and folders[f]

		if into and #into.apps < L.Folder then
			into.apps[#into.apps + 1] = app.id
		elseif f and (count[f] or 0) >= 2 then
			local folder = { t = "f", id = f, name = P.FolderDefs[f].name, apps = { app.id } }
			folders[f] = folder
			entries[#entries + 1] = folder
		else
			entries[#entries + 1] = { t = "a", id = app.id }
		end
	end

	local function occupancy(page)
		local occ = {}
		for _, it in ipairs(page) do
			for cx = it.x, it.x + (it.w or 1) - 1 do
				for cy = it.y, it.y + (it.h or 1) - 1 do occ[cx .. ":" .. cy] = true end
			end
		end
		return occ
	end

	local p = 1
	local occ = occupancy(pages[1] or {})
	pages[1] = pages[1] or {}

	for _, item in ipairs(entries) do
		local done = false

		while not done and p <= L.Pages do
			for y = 1, grid.rows do
				for x = 1, grid.cols do
					if not done and not occ[x .. ":" .. y] then
						occ[x .. ":" .. y] = true
						item.x, item.y = x, y
						table.insert(pages[p], item)
						done = true
					end
				end
			end

			if not done then
				p = p + 1
				pages[p] = pages[p] or {}
				occ = occupancy(pages[p])
			end
		end
	end

	 
	while #pages > 1 and #pages[#pages] == 0 do pages[#pages] = nil end

	return pages, dock
end

