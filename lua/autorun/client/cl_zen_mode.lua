local cl_zenmode_opacity = CreateClientConVar( "cl_zenmode_renderopacity", 0.15, true, false, "opacity of zen mode entities", 0, 1 )

local function CPPIGetTopOwner( ent )
    if not IsValid( ent ) then return end

    if IsValid( ent:CPPIGetOwner() ) then
        return ent:CPPIGetOwner()
    end

    local topParent = ent

    while IsValid( topParent:GetParent() ) do
        topParent = topParent:GetParent()
    end

    return topParent:CPPIGetOwner()
end

local function IsOwnerZen( ent )
    local owner = CPPIGetTopOwner( ent )
    return IsValid( owner ) and owner:GetZenMode()
end

local function RenderZen( ent )
    if not IsValid( ent ) then return end

    local localPlayer = LocalPlayer()

    render.SetBlend( 1 )

    if ent == localPlayer then
        ent:DrawModel()
        return
    end

    local opacity = cl_zenmode_opacity:GetFloat()

    if ent:IsWeapon() then -- Weapon rendering
        if ( ent:GetOwner():GetZenMode() or localPlayer:GetZenMode()  ) and ent:GetOwner() ~= localPlayer then
            render.SetBlend( opacity )
        end
    else
        -- Entity rendering
        if not ent:IsPlayer() and ( IsOwnerZen( ent ) or localPlayer:GetZenMode() ) and CPPIGetTopOwner( ent ) ~= localPlayer then
            render.SetBlend( opacity )
        end

        -- Player Rendering
        if ent:IsPlayer() and ( localPlayer:GetZenMode() or ent:GetZenMode() ) then
            render.SetBlend( opacity )
        end
    end

    ent:DrawModel()

    render.SetBlend( 1 )
end

net.Receive( "SetZenMode", function()
    local localPlayer = LocalPlayer()
    local state = net.ReadBool()

    for _, ent in ents.Iterator() do
        if not IsValid( ent ) or CPPIGetTopOwner( ent ) == localPlayer then continue end

        if state then
            ent.oldRenderOverride = ent.RenderOverride
            ent.RenderOverride = RenderZen
        else
            ent.RenderOverride = ent.oldRenderOverride
            ent.oldRenderOverride = nil
        end
    end
end )

hook.Add( "InitPostEntity", "ZenMode_WaitForClient", function()
    hook.Add( "OnEntityCreated", "ZenMode_SyncClient", function( ent )
        timer.Simple( 0, function()
            if IsValid( ent ) and ( IsOwnerZen( ent ) or LocalPlayer():GetZenMode() ) and CPPIGetTopOwner( ent ) ~= LocalPlayer() then
                ent.RenderOverride = RenderZen
            end
        end )
    end )
end )