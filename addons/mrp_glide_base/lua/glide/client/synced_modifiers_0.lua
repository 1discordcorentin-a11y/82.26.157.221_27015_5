-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/client/synced_modifiers.lua










Glide.syncedModifierRegistry = Glide.syncedModifierRegistry or {}
local syncedModifierRegistry = Glide.syncedModifierRegistry

 
 
 
 
 
 
 
 
 
 
function Glide.RegisterSyncedModifierReceiver( name, onApply, onRemove )
    syncedModifierRegistry[name] = {
        onApply = onApply,
        onRemove = onRemove
    }
end

Glide.entModifierStates = Glide.entModifierStates or {}
local entModifierStates = Glide.entModifierStates

local pairs = pairs
local Entity = Entity
local IsValid = IsValid

timer.Create( "Glide.ApplySynchronizedModifiers", 0.5, 0, function()
    for entIndex, state in pairs( entModifierStates ) do
        state.ent = Entity( entIndex )

         
         
        if IsValid( state.ent ) then
            for name, mod in pairs( state.mods ) do
                 
                if not mod.applied then
                    mod.applied = true

                    local receiver = syncedModifierRegistry[name]

                    if receiver then
                        receiver.onApply( state.ent, mod.json )
                    end

                    Glide.PrintDev( "Synchronized modifier '%s' on entity #%d", name, entIndex )
                end
            end
        end
    end
end )

net.Receive( "glide.sync_entity_modifier", function()
    local entIndex = net.ReadUInt( MAX_EDICT_BITS )
    local name = net.ReadString()
    local hasData = net.ReadBool()

    if hasData then
        local size = net.ReadUInt( 16 )
        local json = net.ReadData( size )

        json = util.Decompress( json )

         
        local state = entModifierStates[entIndex]

         
         
        if not state then
            state = { ent = NULL, mods = {} }
            entModifierStates[entIndex] = state
            Glide.PrintDev( "Started tracking modifiers for entity #%d", entIndex )
        end

         
        state.mods[name] = {
            applied = false,
            json = json
        }

        Glide.PrintDev( "Received modifier '%s' for entity #%d", name, entIndex )
    else
         
        local state = entModifierStates[entIndex]
        if not state then return end

         
        if not state.mods[name] then return end

        if IsValid( state.ent ) then
             
            local receiver = syncedModifierRegistry[name]

            if receiver then
                receiver.onRemove( state.ent )
            end
        end

         
        state.mods[name] = nil
        Glide.PrintDev( "Removed modifier '%s' for entity #%d", name, entIndex )

         
         
        if table.Count( state.mods ) < 1 then
            entModifierStates[entIndex] = nil
            Glide.PrintDev( "Stopped tracking modifiers for entity #%d", entIndex )
        end
    end
end )

 





Glide.RegisterSyncedModifierReceiver(
    "glide_engine_stream",
    function( ent, data )
        ent.streamJSONOverride = data

        if ent.stream then
            ent.stream:Destroy()
            ent.stream = nil
        end
    end,
    function( ent )
        ent.streamJSONOverride = nil
    end
)





local function RestoreMiscSounds( ent )
     
    local sounds = ent.sounds

    if sounds then
        for k, snd in pairs( sounds ) do
            snd:Stop()
            sounds[k] = nil
        end
    end

     
    if ent._originalSounds then
        for k, path in pairs( ent._originalSounds ) do
            ent[k] = path
        end
    end
end

Glide.RegisterSyncedModifierReceiver(
    "glide_misc_sounds",
    function( ent, data )
        RestoreMiscSounds( ent )

         
        data = Glide.FromJSON( data )
        ent._originalSounds = ent._originalSounds or {}

        for k, path in pairs( data ) do
            ent._originalSounds[k] = ent[k]
            ent[k] = path
        end
    end,
    function( ent )
        RestoreMiscSounds( ent )
    end
)

