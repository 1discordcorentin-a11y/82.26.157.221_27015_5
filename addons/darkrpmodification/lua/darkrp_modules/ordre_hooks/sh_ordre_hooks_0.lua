-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/ordre_hooks/sh_ordre_hooks.lua





















local EVENTS = { "loadCustomDarkRPItems", "postLoadCustomDarkRPItems" }

 
MRP_OrdreHooks = MRP_OrdreHooks or {}

local function dispatcherName(event)
    return "mrp_ordre_hooks." .. event
end

local function takeOver(event)
    local registry = MRP_OrdreHooks[event] or {}
    MRP_OrdreHooks[event] = registry

    local own = dispatcherName(event)
    local tbl = hook.GetTable()[event] or {}

     
     
     
    local names = {}
    for name in pairs(tbl) do
        if isstring(name) and name ~= own then names[#names + 1] = name end
    end

    for _, name in ipairs(names) do
        registry[name] = tbl[name]
        hook.Remove(event, name)
    end

    hook.Add(event, own, function(...)
        local sorted = table.GetKeys(registry)
        table.sort(sorted)

        for _, name in ipairs(sorted) do
            local ok, a, b, c, d, e, f = xpcall(registry[name], function(err)
                ErrorNoHaltWithStack(("[ordre_hooks] %s / %s : %s\n"):format(event, name, tostring(err)))
            end, ...)

             
            if ok and a ~= nil then return a, b, c, d, e, f end
        end
    end)
end

for _, event in ipairs(EVENTS) do takeOver(event) end

