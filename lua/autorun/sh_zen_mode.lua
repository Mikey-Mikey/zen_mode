local ply_meta = FindMetaTable( "Player" )

function ply_meta:GetZenMode()
    return self:GetNWBool( "ZenMode" )
end

local function CPPIGetTopOwner( ent )
    if not IsValid( ent ) then return end

    local topParent = ent

    while IsValid( topParent:GetParent() ) do
        topParent = topParent:GetParent()
    end

    return topParent:CPPIGetOwner()
end

local function IsOwnerZen( ent )
    local owner = ent:CPPIGetOwner() or CPPIGetTopOwner( ent )
    return IsValid( owner ) and owner:GetZenMode()
end

hook.Add( "ShouldCollide", "ZenMode_ResolveCollisions", function( ent1, ent2 )
    local ent1Owner = CPPIGetTopOwner( ent1 )
    local ent2Owner = CPPIGetTopOwner( ent2 )

    -- Entity vs Entity collision
    if IsValid( ent1Owner ) and IsValid( ent2Owner ) and ent2Owner ~= ent1Owner and ( ent1Owner:GetZenMode() or ent2Owner:GetZenMode() ) then
        return false
    end

    -- Player vs Player collision
    if ent1:IsPlayer() and ent2:IsPlayer() and ( ent1:GetZenMode() or ent2:GetZenMode() ) then
        return false
    end

    -- Player vs Entity collision
    if ent1:IsPlayer() and not ent2:IsPlayer() and ( ent1:GetZenMode() or IsOwnerZen( ent2 ) ) and IsValid( ent2Owner ) and ent2Owner ~= ent1 then
        return false
    end

    -- Entity vs Player collision
    if ent2:IsPlayer() and not ent1:IsPlayer() and ( ent2:GetZenMode() or IsOwnerZen( ent1 ) ) and IsValid( ent1Owner ) and ent1Owner ~= ent2 then
        return false
    end
end )

hook.Add( "GravGunPunt", "ZenMode_GravGunPunt", function( ply, ent )
    local entOwner = CPPIGetTopOwner( ent )

    if IsValid( entOwner ) and entOwner:GetZenMode() and ply ~= entOwner then
        return false
    end

    if ply:GetZenMode() and ply ~= entOwner then
        return false
    end
end )

hook.Add( "CanTool", "ZenMode_CanTool", function( ply, tr )
    if not IsValid( tr.Entity ) then return end
    local ent = tr.Entity
    local entOwner = CPPIGetTopOwner( ent )

    if IsOwnerZen( ent ) and ply ~= entOwner then
        return false
    end

    if ply:GetZenMode() and ply ~= entOwner then
        return false
    end
end )