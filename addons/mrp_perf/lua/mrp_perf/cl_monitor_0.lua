-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/cl_monitor.lua

















local P = MRP_Perf

local SIZE = 600
local ring = {}
local head, filled = 0, 0

local bench    

local function playing()
	return system.HasFocus() and not gui.IsGameUIVisible()
end

hook.Add("Think", "MRP_Perf.Monitor", function()
	local ft = RealFrameTime()

	if ft <= 0 or not playing() then return end

	head = head % SIZE + 1
	ring[head] = ft
	if filled < SIZE then filled = filled + 1 end

	if bench then
		bench.times[#bench.times + 1] = ft

		local elapsed = RealTime() - bench.t0

		if bench.onProgress then bench.onProgress(math.min(elapsed / bench.duration, 1)) end

		if elapsed >= bench.duration then
			local done = bench

			bench = nil
			done.onDone(P.Summarize(done.times))
		end
	end
end)

 
 
 
function P.Summarize(times)
	local n = #times

	if n == 0 then return { fps = 0, low = 0, frames = 0 } end

	local total = 0

	for i = 1, n do total = total + times[i] end

	local sorted = table.Copy(times)

	table.sort(sorted, function(a, b) return a > b end)

	 
	local worst = sorted[math.max(1, math.ceil(n * 0.01))]

	return {
		fps = math.Round(n / total),
		low = math.Round(1 / worst),
		frames = n,
	}
end

 
function P.FPS(seconds)
	seconds = seconds or 2

	local total, n = 0, 0
	local i = head

	while n < filled and total < seconds do
		total = total + ring[i]
		n = n + 1
		i = i - 1
		if i < 1 then i = SIZE end
	end

	if total <= 0 then return 0 end

	return math.Round(n / total)
end

 
function P.Recent()
	local times = {}
	local i = head

	for _ = 1, filled do
		times[#times + 1] = ring[i]
		i = i - 1
		if i < 1 then i = SIZE end
	end

	return P.Summarize(times)
end

 
 
 

P.Bench = P.Bench or P.Load("bench", {})

function P.Measuring()
	return bench ~= nil
end

 
 
 
 
function P.Measure(duration, onDone, onProgress)
	bench = {
		t0 = RealTime(),
		duration = duration or 10,
		times = {},
		onProgress = onProgress,
		onDone = function(result)
			local preset = P.Choice.preset == "custom" and "custom" or P.EffectivePreset()

			result.at = os.time()
			result.preset = preset

			P.Bench[preset] = result
			P.Save("bench", P.Bench)

			if onDone then onDone(result) end
		end,
	}
end

function P.CancelMeasure()
	bench = nil
end

 
 
 

local WEEK = 7 * 24 * 3600
local low = 0

local function suggest()
	if not P.ModuleOn() or P.Setting("suggest") == false then return end
	if P.EffectivePreset() ~= "off" then return end
	if os.time() - (tonumber(cookie.GetString("mrp_perf.suggested", "0")) or 0) < WEEK then return end
	if not playing() or P.Measuring() then return end

	local threshold = tonumber(P.Setting("suggest_fps")) or 40

	 
	 
	if P.FPS(5) >= threshold then
		low = 0
		return
	end

	low = low + 1
	if low < 3 then return end

	timer.Remove("MRP_Perf.Suggest")
	cookie.Set("mrp_perf.suggested", tostring(os.time()))

	MRP.Notify({
		title = "Performances",
		text = ("Votre jeu tourne autour de %d images par seconde. Ouvrez Performances depuis le menu {touche:gm_showspare2}, ou menu Échap puis Options : un clic peut en faire gagner."):format(P.FPS(5)),
		kind = "brand",
		icon = "gauge",
		life = 14,
	})
end

hook.Add("InitPostEntity", "MRP_Perf.Suggest", function()
	 
	 
	timer.Simple(120, function()
		timer.Create("MRP_Perf.Suggest", 10, 0, suggest)
	end)
end)

 
 
 

 
 
 
 
function P.Recommend(result)
	if not result or (result.fps or 0) <= 0 then return nil end

	local fps, low = result.fps, result.low or result.fps

	if fps < 40 or low < 20 then return "max" end
	if fps < 60 or low < 30 then return "performance" end

	return "balanced"
end

 
 
 
 
 
 
 

P.Overlay = cookie.GetString("mrp_perf.overlay", "0") == "1"

function P.SetOverlay(on)
	P.Overlay = on == true
	cookie.Set("mrp_perf.overlay", P.Overlay and "1" or "0")
end

local overlayLow, overlayAt = 0, 0
local overlayRect = { x = 0, y = 0, w = 0, h = 0, visible = false }

hook.Add("HUDPaint", "MRP_Perf.Overlay", function()
	if not P.Overlay or not MRP.Draw then return end
	if MRP.Overlay and MRP.Overlay.Active() then return end

	if RealTime() - overlayAt > 1 then
		overlayLow = P.Recent().low
		overlayAt = RealTime()
	end

	local fps = P.FPS(1)

	






	local column = MRP_HUD and MRP_HUD.TopLeftColumn
	local x = MRP_HUD and MRP_HUD.Config and MRP.SH(MRP_HUD.Config.MarginX) or MRP.SH(MRP.Space.LG)
	local y

	overlayRect.visible = false

	local bottom = MRP_HUD and MRP_HUD.TopLeftBottom and MRP_HUD.TopLeftBottom()
	y = bottom and (bottom + MRP.SH(MRP.Space.SM)) or x

	local value = ("%d FPS"):format(fps)
	local low = ("1 %% bas %d"):format(overlayLow)
	local vw, vh = MRP.TextSize(value, MRP.Font.HudValue)
	local lw, lh = MRP.TextSize(low, MRP.Font.HudMicro)

	 
	local text = MRP.Sticker and MRP.Sticker.Text or MRP.Draw.Text

	text(value, MRP.Font.HudValue, x, y, P.FpsColor(fps), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	text(low, MRP.Font.HudMicro, x, y + vh, MRP.Sticker and MRP.Color.OverlaySoft or MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	overlayRect.x, overlayRect.y, overlayRect.w, overlayRect.h = x, y, math.max(vw, lw), vh + lh
	overlayRect.visible, overlayRect.frame = true, FrameNumber()

	if column then column.fps = overlayRect end
end)

 
function P.FpsColor(fps)
	if fps >= 60 then return MRP.Color.Success end
	if fps >= 35 then return MRP.Color.Warning end

	return MRP.Color.Danger
end

 
 
 
















local profiling = false

concommand.Add("mrp_perf_hooks", function(_, _, args)
	if profiling then return print("[mrp_perf] profil déjà en cours.") end

	local seconds = math.Clamp(tonumber(args[1]) or 5, 1, 20)
	local stats, undo = {}, {}

	local function wrap(event, name, fn)
		local rec = { event = tostring(event), name = tostring(name), t = 0, n = 0 }
		stats[#stats + 1] = rec

		return function(...)
			local t0 = SysTime()
			local a, b, c, d, e, f = fn(...)

			rec.t = rec.t + (SysTime() - t0)
			rec.n = rec.n + 1

			return a, b, c, d, e, f
		end
	end

	 
	local function swap(tbl, key, field, event, name)
		local holder = field and tbl[key] or tbl
		local slot = field or key
		local fn = holder[slot]
		if not isfunction(fn) then return end

		local wrapped = wrap(event, name, fn)

		holder[slot] = wrapped
		undo[#undo + 1] = function()
			if holder[slot] == wrapped then holder[slot] = fn end
		end
	end

	






	local events = {}
	local ulib = isfunction(hook.GetULibTable) and hook.GetULibTable() or nil
	local list = {}

	for event, hooks in pairs(hook.GetTable()) do
		events[event] = true

		for name, fn in pairs(hooks) do
			if isfunction(fn) then list[#list + 1] = { event, name, fn } end
		end
	end

	for _, h in ipairs(list) do
		local event, name, fn = h[1], h[2], h[3]
		local priority

		for p, byName in pairs(ulib and istable(ulib[event]) and ulib[event] or {}) do
			if istable(byName) and byName[name] ~= nil then priority = p end
		end

		local wrapped = wrap(event, name, fn)

		hook.Add(event, name, wrapped, priority)
		undo[#undo + 1] = function()
			local now = hook.GetTable()[event]

			if now and now[name] == wrapped then hook.Add(event, name, fn, priority) end
		end
	end

	 
	local gm = GAMEMODE or GM

	if istable(gm) then
		for event in pairs(events) do
			if isfunction(gm[event]) then swap(gm, event, nil, event, "(gamemode)") end
		end
	end

	profiling = true

	local frames, started = 0, SysTime()

	hook.Add("Think", "MRP_Perf.HookProfile", function()
		frames = frames + 1
		if SysTime() - started < seconds then return end

		hook.Remove("Think", "MRP_Perf.HookProfile")
		 
		timer.Simple(0, function()
			for _, fn in ipairs(undo) do fn() end
			profiling = false
		end)

		local elapsed = SysTime() - started
		local n = math.max(frames, 1)
		local total = 0

		for _, rec in ipairs(stats) do total = total + rec.t end

		table.sort(stats, function(a, b) return a.t > b.t end)

		local fpsMax = GetConVar("fps_max")
		local out = {
			("[mrp_perf] profil des hooks - %d images en %.1f s (%.1f ips, %.2f ms/image), fps_max %s, %dx%d"):format(
				frames, elapsed, n / elapsed, elapsed / n * 1000, fpsMax and fpsMax:GetString() or "?", ScrW(), ScrH()),
			("  Lua des hooks : %.2f ms/image au total (%d hooks suivis)"):format(total / n * 1000, #stats),
		}

		for i = 1, math.min(#stats, 25) do
			local rec = stats[i]
			if rec.t <= 0 then break end

			out[#out + 1] = ("  %6.3f ms/image  %5.1f appels/image  %s - %s"):format(
				rec.t / n * 1000, rec.n / n, rec.event, rec.name)
		end

		local text = table.concat(out, "\n")

		print(text)
		file.Write("mrp_perf_hooks.txt", text)
		SetClipboardText(text)

		if MRP.Notify then MRP.Notify("Profil terminé : résultat copié dans le presse-papiers (et en console).", "success") end
	end)

	if MRP.Notify then MRP.Notify(("Profil des hooks en cours (%d s) : jouez normalement."):format(seconds), "info") end
end)

 
 
 



























local CP_NET = "mrp_perf.ClientProfile"
local CP_EVENTS_ENT = {
	"Draw", "DrawTranslucent", "RenderOverride", "Think", "DrawWorldModel",
	"DrawWorldModelTranslucent", "ViewModelDrawn", "PreDrawViewModel",
	"PostDrawViewModel", "DrawHUD", "GetViewModelPosition", "CalcView",
}

local cp    

local function cpSrc(fn)
	local info = isfunction(fn) and debug.getinfo(fn, "S")

	if not info then return "?" end

	local src = (info.short_src or "?"):gsub("^addons/[^/]+/lua/", ""):gsub("^lua/", "")

	return ("%s:%d"):format(src, info.linedefined or 0)
end

 
 
local function cpAddon(src)
	local path = src:match("^(.-):%d+$") or src
	local a, b = path:match("^([^/]+)/([^/]+)")

	if a == "entities" or a == "weapons" or a == "effects" then return b:gsub("%.lua$", "") end
	if a == "autorun" then return "autorun/" .. (path:match("([^/]+)%.lua$") or "?") end

	return a or path
end

local function cpRecord(store, key, info)
	local rec = store[key]

	if not rec then
		rec = { t = 0, n = 0, max = 0, kb = 0 }

		for k, v in pairs(info or {}) do rec[k] = v end

		store[key] = rec
	end

	return rec
end

 
 
 
 
local cpDepth = 0
local cpCurrent       

 
local function cpTimed(rec, fn, kind)
	return function(...)
		local run = cp

		if not run then return fn(...) end

		local d = cpDepth

		cpDepth = d + 1

		if d == 0 then cpCurrent = rec end

		local m0 = collectgarbage("count")
		local t0 = SysTime()
		local a, b, c, e, f, g = fn(...)
		local dt = SysTime() - t0
		local dm = collectgarbage("count") - m0

		cpDepth = d

		rec.t = rec.t + dt
		rec.n = rec.n + 1
		if dt > rec.max then rec.max = dt end
		if dm > 0 then rec.kb = rec.kb + dm end
		if d == 0 then
			run.top[kind] = run.top[kind] + dt
			cpCurrent = nil
		end

		return a, b, c, e, f, g
	end
end

 
 

local function cpSrlionEvents()
	for i = 1, 30 do
		local name, value = debug.getupvalue(hook.GetTable, i)

		if not name then break end
		if name == "events" and istable(value) then return value end
	end
end

local function cpWrapHooks(run)
	local events = cpSrlionEvents()

	if events then
		run.backend = "srlion"

		for event, ev in pairs(events) do
			local lists = istable(ev) and ev[0]

			for li = 1, 3 do
				local list = istable(lists) and lists[li]

				for j = 1, istable(list) and (list[0] or 0) or 0 do
					local node = list[j]
					local fn = istable(node) and rawget(node, 0)

					if isfunction(fn) then
						local rec = cpRecord(run.hooks, fn, { event = event, name = tostring(node.name), fn = fn })
						local w = cpTimed(rec, fn, 1)

						node[0] = w
						run.undo[#run.undo + 1] = function() if node[0] == w then node[0] = fn end end
					end
				end
			end
		end

		return
	end

	local ulib = isfunction(hook.GetULibTable) and hook.GetULibTable()
	local sample

	 
	if istable(ulib) then sample = select(2, next(ulib)) end

	if istable(ulib) and (sample == nil or (istable(sample) and istable(sample[0]))) then
		run.backend = "ulib"

		for event, byPriority in pairs(ulib) do
			for priority = -2, 2 do
				for name, entry in pairs(byPriority[priority] or {}) do
					if istable(entry) and isfunction(entry.fn) then
						local fn = entry.fn
						local rec = cpRecord(run.hooks, fn, { event = event, name = tostring(name), fn = fn })
						local w = cpTimed(rec, fn, 1)

						entry.fn = w
						run.undo[#run.undo + 1] = function() if entry.fn == w then entry.fn = fn end end
					end
				end
			end
		end

		return
	end

	 
	run.backend = "gmod"

	for event, byName in pairs(hook.GetTable()) do
		for name, fn in pairs(byName) do
			if isfunction(fn) then
				local rec = cpRecord(run.hooks, fn, { event = event, name = tostring(name), fn = fn })
				local w = cpTimed(rec, fn, 1)

				byName[name] = w
				run.undo[#run.undo + 1] = function() if byName[name] == w then byName[name] = fn end end
			end
		end
	end
end

 
 
local function cpWrapGamemode(run)
	local gm = GAMEMODE or GM

	if not istable(gm) then return end

	for key, fn in pairs(gm) do
		if isstring(key) and isfunction(fn) then
			local rec = cpRecord(run.hooks, fn, { event = key, name = "(gamemode)", fn = fn })
			local w = cpTimed(rec, fn, 1)

			rawset(gm, key, w)
			run.undo[#run.undo + 1] = function() if rawget(gm, key) == w then rawset(gm, key, fn) end end
		end
	end
end

 
 

local function cpWrapField(run, store, kind, tbl, field, key, info)
	local fn = rawget(tbl, field)

	if not isfunction(fn) or run.wrapped[fn] then return end

	local rec = cpRecord(store, key or fn, info)
	local w = cpTimed(rec, fn, kind)

	run.wrapped[w] = true
	rec.fn = rec.fn or fn
	tbl[field] = w
	run.undo[#run.undo + 1] = function() if rawget(tbl, field) == w then tbl[field] = fn end end
end

local function cpWalkPanels(run, pnl, depth)
	if depth > 40 or not IsValid(pnl) or not pnl:IsVisible() then return end

	local tbl = pnl:GetTable()

	if istable(tbl) and not run.seenPanels[pnl] then
		run.seenPanels[pnl] = true

		local class = tbl.ClassName or pnl:GetClassName() or "?"

		cpWrapField(run, run.panels, 2, tbl, "Paint", nil, { class = class })
		cpWrapField(run, run.panels, 2, tbl, "PaintOver", nil, { class = class .. " (over)" })
	end

	for _, child in ipairs(pnl:GetChildren()) do cpWalkPanels(run, child, depth + 1) end
end

local function cpScan(run)
	cpWalkPanels(run, vgui.GetWorldPanel(), 0)
	if GetHUDPanel then cpWalkPanels(run, GetHUDPanel(), 0) end

	for _, ent in ents.Iterator() do
		if IsValid(ent) and not run.seenEnts[ent] then
			local tbl = ent:GetTable()

			if istable(tbl) then
				run.seenEnts[ent] = true

				local class = ent:GetClass()

				for _, field in ipairs(CP_EVENTS_ENT) do
					cpWrapField(run, run.ents, 3, tbl, field, class .. ":" .. field, { class = class, field = field })
				end
			end
		end
	end

	for name, fn in pairs(net.Receivers) do
		if isfunction(fn) and not run.wrapped[fn] then
			cpWrapField(run, run.net, 4, net.Receivers, name, name, { name = name })
		end
	end
end

 
 

local function cpPercentile(sorted, p)
	if #sorted == 0 then return 0 end

	return sorted[math.Clamp(math.ceil(#sorted * p), 1, #sorted)]
end

local function cpConVar(name)
	local cv = GetConVar(name)

	return cv and cv:GetString() or nil
end

local function cpContext()
	local lp = LocalPlayer()
	local pos = IsValid(lp) and lp:GetPos() or Vector()
	local visible, total, clientside, pvs = 0, 0, 0, {}
	local csModels = {}

	for _, ply in player.Iterator() do
		total = total + 1
		if ply ~= lp and not ply:IsDormant() then visible = visible + 1 end
	end

	local entCount = 0

	for _, ent in ents.Iterator() do
		entCount = entCount + 1

		if ent:EntIndex() < 0 then
			clientside = clientside + 1

			local m = ent:GetModel() or "?"
			csModels[m] = (csModels[m] or 0) + 1
		elseif not ent:IsDormant() then
			local c = ent:GetClass()
			pvs[c] = (pvs[c] or 0) + 1
		end
	end

	local function top(map, n)
		local out = {}

		for k, v in pairs(map) do out[#out + 1] = { k, v } end

		table.sort(out, function(a, b) return a[2] > b[2] end)

		for i = #out, n + 1, -1 do out[i] = nil end

		return out
	end

	return {
		arch = jit and jit.arch or "?",
		branch = BRANCH or "?",
		os = system.IsWindows() and "windows" or system.IsLinux() and "linux" or system.IsOSX() and "mac" or "?",
		dx = render.GetDXLevel and render.GetDXLevel() or 0,
		w = ScrW(), h = ScrH(),
		preset = P.EffectivePreset and P.EffectivePreset() or "?",
		cvars = {
			fps_max = cpConVar("fps_max"), mat_queue_mode = cpConVar("mat_queue_mode"),
			gmod_mcore_test = cpConVar("gmod_mcore_test"), cl_threaded_bone_setup = cpConVar("cl_threaded_bone_setup"),
			r_shadows = cpConVar("r_shadows"), mat_antialias = cpConVar("mat_antialias"),
			r_3dsky = cpConVar("r_3dsky"), mat_picmip = cpConVar("mat_picmip"), r_lod = cpConVar("r_lod"),
			cl_tfa_3dscope_quality = cpConVar("cl_tfa_3dscope_quality"), mat_hdr_level = cpConVar("mat_hdr_level"),
			cl_threaded_client_leaf_system = cpConVar("cl_threaded_client_leaf_system"),
			r_threaded_renderables = cpConVar("r_threaded_renderables"), r_threaded_particles = cpConVar("r_threaded_particles"),
			studio_queue_mode = cpConVar("studio_queue_mode"), snd_mix_async = cpConVar("snd_mix_async"),
		},
		 
		refused = (function()
			local out = {}

			for name in pairs(P.Failed or {}) do out[#out + 1] = name end

			table.sort(out)

			return table.concat(out, " ")
		end)(),
		pos = ("%d %d %d"):format(pos.x, pos.y, pos.z),
		players = total, playersVisible = visible,
		ents = entCount, clientside = clientside,
		pvs = top(pvs, 15), csModels = top(csModels, 10),
	}
end

 
 











local SAMPLE = 10000

local function cpLabel(rec)
	if not rec then return "(hors hooks)" end

	return tostring(rec.event or rec.class or rec.name or "?") .. " " .. tostring(rec.name or rec.field or "")
end

local PROFILER_SRC = "mrp_perf/cl_monitor.lua"

local function cpStartSampling(run)
	if not debug.sethook or not debug.gethook or debug.gethook() then return false end

	local getinfo = debug.getinfo
	local find = string.find
	local files, total = {}, 0

	run.sampleFiles = files

	debug.sethook(function()
		local info = getinfo(2, "Sl")

		 
		if info and find(info.short_src or "", PROFILER_SRC, 1, true) then info = getinfo(3, "Sl") end
		if not info then return end

		local src = info.short_src or "?"
		local byLine = files[src]

		if not byLine then
			byLine = {}
			files[src] = byLine
		end

		local line = info.currentline or 0
		local rec = byLine[line]

		if not rec then
			rec = { n = 0, owners = {} }
			byLine[line] = rec
		end

		rec.n = rec.n + 1

		local owner = cpCurrent
		if owner then rec.owners[owner] = (rec.owners[owner] or 0) + 1 end

		total = total + 1
		run.samples = total
	end, "", SAMPLE)

	return true
end

local function cpStopSampling(run)
	if run.sampleFiles then debug.sethook() end
end

local function cpSampleRows(run, limit)
	local out = {}

	for src, byLine in pairs(run.sampleFiles or {}) do
		for line, rec in pairs(byLine) do out[#out + 1] = { src = src, line = line, rec = rec } end
	end

	table.sort(out, function(a, b) return a.rec.n > b.rec.n end)

	local total = math.max(run.samples or 0, 1)
	local rows = {}

	for i = 1, math.min(#out, limit) do
		local rec = out[i].rec
		local top, topN = nil, 0

		for owner, n in pairs(rec.owners) do
			if n > topN then top, topN = owner, n end
		end

		local src = out[i].src:gsub("^addons/[^/]+/lua/", ""):gsub("^lua/", "")

		rows[i] = {
			src = ("%s:%d"):format(src, out[i].line), pct = math.Round(rec.n / total * 100, 1),
			hook = cpLabel(top),
		}
	end

	return rows
end

local function cpFinish(run)
	local frames = run.frames
	local n = #frames

	cpStopSampling(run)

	for i = #run.undo, 1, -1 do run.undo[i]() end

	hook.Remove("Think", "MRP_Perf.CP.Frame")
	hook.Remove("PrePlayerDraw", "MRP_Perf.CP.Pre")
	hook.Remove("PostPlayerDraw", "MRP_Perf.CP.Post")

	local total = 0
	local sorted = {}

	for i = 1, n do
		total = total + frames[i]
		sorted[i] = frames[i]
	end

	table.sort(sorted)

	local over = { 0, 0, 0 }

	for i = 1, n do
		local f = frames[i]

		if f > 0.033 then over[1] = over[1] + 1 end
		if f > 0.050 then over[2] = over[2] + 1 end
		if f > 0.100 then over[3] = over[3] + 1 end
	end

	local nf = math.max(n, 1)
	local ms = function(s) return math.Round(s * 1000 / nf, 3) end

	local function list(store, limit, fill)
		local out = {}

		for _, rec in pairs(store) do
			if rec.t > 0 then out[#out + 1] = rec end
		end

		table.sort(out, function(a, b) return a.t > b.t end)

		for i = #out, limit + 1, -1 do out[i] = nil end

		for i, rec in ipairs(out) do
			local row = { ms = ms(rec.t), calls = math.Round(rec.n / nf, 2), max = math.Round(rec.max * 1000, 2),
				kbs = math.Round(rec.kb / math.max(run.elapsed, 0.1), 1) }

			fill(row, rec)
			out[i] = row
		end

		return out
	end

	local hooks = list(run.hooks, 40, function(row, rec)
		row.event, row.name, row.src = rec.event, rec.name, cpSrc(rec.fn)
	end)

	local byAddon = {}

	for _, rec in pairs(run.hooks) do
		local a = cpAddon(cpSrc(rec.fn))

		byAddon[a] = byAddon[a] or { t = 0, n = 0, max = 0, kb = 0, addon = a }
		byAddon[a].t = byAddon[a].t + rec.t
		byAddon[a].n = byAddon[a].n + rec.n
		byAddon[a].kb = byAddon[a].kb + rec.kb
	end

	 
	local byEvent = {}

	for _, rec in pairs(run.hooks) do
		local ev = byEvent[rec.event]

		if not ev then
			ev = { t = 0, n = 0, max = 0, kb = 0, name = rec.event }
			byEvent[rec.event] = ev
		end

		ev.t = ev.t + rec.t
		ev.n = ev.n + rec.n
		ev.kb = ev.kb + rec.kb
		if rec.max > ev.max then ev.max = rec.max end
	end

	local result = {
		v = 1,
		backend = run.backend,
		seconds = math.Round(run.elapsed, 1),
		frames = n,
		fps = math.Round(n / math.max(total, 0.001), 1),
		p50 = math.Round(cpPercentile(sorted, 0.50) * 1000, 2),
		p95 = math.Round(cpPercentile(sorted, 0.95) * 1000, 2),
		p99 = math.Round(cpPercentile(sorted, 0.99) * 1000, 2),
		worst = math.Round((sorted[n] or 0) * 1000, 1),
		over = over,
		luaTop = ms(run.top[1]), panels = ms(run.top[2]), entsDraw = ms(run.top[3]), netIn = ms(run.top[4]),
		gcKbs = math.Round(run.alloc / math.max(run.elapsed, 0.1), 1),
		gcCycles = run.gcCycles,
		heapMin = run.heapMin < math.huge and math.Round(run.heapMin / 1024, 1) or 0,
		heapMax = math.Round(run.heapMax / 1024, 1),
		playerDraws = math.Round(run.playerDraws / nf, 2), playerDrawMs = ms(run.playerDrawTime),
		wrappedCalls = 0,
		hooks = hooks,
		addons = list(byAddon, 20, function(row, rec) row.addon = rec.addon end),
		events = list(byEvent, 25, function(row, rec) row.name = rec.name end),
		panelList = list(run.panels, 20, function(row, rec) row.class, row.src = rec.class, cpSrc(rec.fn) end),
		entsList = list(run.ents, 20, function(row, rec) row.class, row.field, row.src = rec.class, rec.field, cpSrc(rec.fn) end),
		net = list(run.net, 10, function(row, rec) row.name = rec.name end),
		ctx = run.ctx,
		ctxEnd = cpContext(),
		unfocused = math.Round(run.unfocused / nf * 100),
		menu = math.Round(run.menu / nf * 100),
		samples = run.samples or 0,
		sampled = run.sampleFiles ~= nil,
		lines = run.sampleFiles and cpSampleRows(run, 30) or nil,
	}

	for _, rec in pairs(run.hooks) do result.wrappedCalls = result.wrappedCalls + rec.n end

	result.wrappedCalls = math.Round(result.wrappedCalls / nf, 1)

	return result
end

 
 
 
 
function P.ClientProfile(seconds, onDone, sample)
	if cp then return false end

	local run = {
		hooks = {}, panels = {}, ents = {}, net = {}, top = { 0, 0, 0, 0 },
		undo = {}, wrapped = setmetatable({}, { __mode = "k" }),
		seenPanels = setmetatable({}, { __mode = "k" }), seenEnts = setmetatable({}, { __mode = "k" }),
		frames = {}, alloc = 0, gcCycles = 0, unfocused = 0, menu = 0,
		heapMin = math.huge, heapMax = 0,
		playerDraws = 0, playerDrawTime = 0,
		ctx = cpContext(),
	}

	 
	local ok, err = pcall(function()
		cpWrapHooks(run)
		cpWrapGamemode(run)
		cpScan(run)
	end)

	if not ok then
		for i = #run.undo, 1, -1 do pcall(run.undo[i]) end
		if onDone then onDone({ v = 1, error = "mise en place : " .. tostring(err) }) end

		return false
	end

	local started, nextScan = SysTime(), SysTime() + 1
	local lastHeap = collectgarbage("count")
	local preAt = setmetatable({}, { __mode = "k" })

	 
	 
	local function sentinel()
		if not newproxy then return end

		local p = newproxy(true)

		getmetatable(p).__gc = function()
			if cp ~= run then return end

			run.gcCycles = run.gcCycles + 1
			sentinel()
		end
	end

	sentinel()

	hook.Add("PrePlayerDraw", "MRP_Perf.CP.Pre", function(ply)
		preAt[ply] = SysTime()
	end, HOOK_MONITOR_HIGH)

	hook.Add("PostPlayerDraw", "MRP_Perf.CP.Post", function(ply)
		local t0 = preAt[ply]

		if t0 then
			run.playerDraws = run.playerDraws + 1
			run.playerDrawTime = run.playerDrawTime + (SysTime() - t0)
			preAt[ply] = nil
		end
	end, HOOK_MONITOR_LOW)

	hook.Add("Think", "MRP_Perf.CP.Frame", function()
		local now = SysTime()

		cpDepth = 0

		run.frames[#run.frames + 1] = RealFrameTime()

		 
		 
		if not system.HasFocus() then run.unfocused = run.unfocused + 1 end
		if gui.IsGameUIVisible() then run.menu = run.menu + 1 end

		local heap = collectgarbage("count")
		local d = heap - lastHeap

		if d > 0 then run.alloc = run.alloc + d end

		lastHeap = heap
		if heap < run.heapMin then run.heapMin = heap end
		if heap > run.heapMax then run.heapMax = heap end

		if now - started < seconds then
			if now >= nextScan then
				nextScan = now + 1

				 
				 
				local h0 = collectgarbage("count")

				pcall(cpScan, run)

				lastHeap = lastHeap + math.max(0, collectgarbage("count") - h0)
			end

			return
		end

		run.elapsed = now - started
		cp = nil

		 
		timer.Simple(0, function()
			local ok, result = pcall(cpFinish, run)

			if not ok then
				pcall(cpStopSampling, run)

				for i = #run.undo, 1, -1 do pcall(run.undo[i]) end
				result = { v = 1, error = tostring(result) }
			end

			if onDone then onDone(result) end
		end)
	end)

	cp = run

	if sample then cpStartSampling(run) end

	return true
end

 
 
net.Receive(CP_NET, function()
	local token = net.ReadUInt(32)
	local seconds = math.Clamp(net.ReadUInt(8), 3, 60)
	local delay = math.Clamp(net.ReadUInt(8), 0, 30)
	local sample = net.ReadBool()

	if cp then return end

	MsgC(Color(245, 162, 125), "[mrp_perf] ", color_white,
		("mesure des performances du jeu demandée par le staff : %d s%s\n"):format(seconds,
			delay > 0 and (", dans %d s"):format(delay) or ""))

	timer.Simple(delay, function()
		P.ClientProfile(seconds, function(result)
			net.Start(CP_NET)
				net.WriteUInt(token, 32)
				MRP.Net.WriteTable(result)
			net.SendToServer()
		end, sample)
	end)
end)

