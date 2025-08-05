local assets =
{
    Asset("ANIM", "anim/vacuum_bag.zip"),
    Asset("ANIM", "anim/swap_vacuum_bag.zip"),
    Asset("ANIM", "anim/ui_backpack_2x4.zip"),
}

local prefabs =
{
    "ash",
}

local function onequip(inst, owner)
    inst.components.machine:TurnOff()
    local skin_build = inst:GetSkinBuild()
    owner.AnimState:OverrideSymbol("backpack", "swap_vacuum_bag", "backpack")
    owner.AnimState:OverrideSymbol("swap_body", "swap_vacuum_bag", "swap_body")

    if inst.components.container ~= nil then
        inst.components.container:Open(owner)
    end
end

local function onunequip(inst, owner)
    inst.components.machine:TurnOff()
    local skin_build = inst:GetSkinBuild()
    if skin_build ~= nil then
        owner:PushEvent("unequipskinneditem", inst:GetSkinName())
    end
    owner.AnimState:ClearOverrideSymbol("swap_body")
    owner.AnimState:ClearOverrideSymbol("backpack")
    if inst.components.container ~= nil then
        inst.components.container:Close(owner)
    end
    inst.AnimState:PlayAnimation("closed")
end

local function onburnt(inst)
    if inst.components.container ~= nil then
        inst.components.container:DropEverything()
        inst.components.container:Close()
    end

    SpawnPrefab("ash").Transform:SetPosition(inst.Transform:GetWorldPosition())

    inst:Remove()
end

local function onignite(inst)
    if inst.components.container ~= nil then
        inst.components.container.canbeopened = false
    end
end

local function onextinguish(inst)
    if inst.components.container ~= nil then
        inst.components.container.canbeopened = true
    end
end

local function UpdateLoot(inst)
    if not inst.looting_loot or not inst.looting_loot:IsValid() or inst.looting_loot:HasTag("INLIMBO") then
        local x, y, z = inst.Transform:GetWorldPosition()
        local ents = TheSim:FindEntities(x, y, z, inst.looting_range, inst.looting_must_tags, inst.looting_cant_tags)
        if #ents > 0 then
            inst.looting_loot=ents[1]
            if inst.looting_loot.components.stackable then
               local pos=inst.looting_loot:GetPosition()
               inst.looting_loot=inst.looting_loot.components.stackable:Get(1)
               inst.looting_loot.Transform:SetPosition(pos:Get())
            end
            if not inst.looting_loot.components.vacuumlooting then
                inst.looting_loot:AddComponent("vacuumlooting")
            end
            if not inst.looting_loot.components.vacuumlooting.looter then
                inst.looting_loot.components.vacuumlooting:SetLooter(inst)
            end
        end 
    end
end

local function UpdateForce(inst)
    if not inst.looting_loot or not inst.looting_loot:IsValid() or not inst.looting_loot.components.vacuumlooting then
        inst.looting_loot=nil
        return
    end
    local pos=inst.looting_loot:GetPosition()
    if pos.y < 0.1 then
        if inst.looting_loot.components.vacuumlooting.looter==inst then
            inst.looting_loot.components.vacuumlooting:AddForce(inst.looting_force)
        end
    end

end

local function TurnOn(inst)
    inst.looting_loot=nil
    if inst._looting_task == nil then
        inst._looting_task = inst:DoPeriodicTask(inst.looting_period, UpdateLoot,0)
    end
    if inst._looting_force_task == nil then
        inst._looting_force_task = inst:DoPeriodicTask(inst.looting_force_period, UpdateForce)
    end
    inst.AnimState:PlayAnimation("opening")
    inst.AnimState:PushAnimation("looting")
end

local function TurnOff(inst)
    if inst._looting_task ~= nil then
        inst._looting_task:Cancel()
        inst._looting_task=nil
    end
    if inst._looting_force_task ~= nil then
        inst._looting_force_task:Cancel()
        inst._looting_force_task=nil
    end
    inst.AnimState:PlayAnimation("closing")
    inst.AnimState:PushAnimation("closed")

end


local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddSoundEmitter()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)

    inst.AnimState:SetBank("vacuum_bag")
    inst.AnimState:SetBuild("vacuum_bag")
    inst.AnimState:PlayAnimation("closed")

    inst:AddTag("backpack")

    inst.foleysound = "dontstarve/movement/foley/backpack"

    MakeInventoryFloatable(inst, "small", 0.2)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.cangoincontainer = false
    inst.components.inventoryitem.atlasname = "images/inventoryimages/vacuum_bag.xml"
    inst.components.inventoryitem.imagename = "vacuum_bag"
    
    inst:AddComponent("machine")
    inst.components.machine.turnonfn = TurnOn
    inst.components.machine.turnofffn = TurnOff
    inst.components.machine.cooldowntime = 0.5
    
    inst.looting_period=1
    inst.looting_force_period=FRAMES
    inst.looting_range=10
    inst.looting_force=3
    inst.looting_must_tags = { "_inventoryitem" }
    inst.looting_cant_tags = { "INLIMBO", "NOCLICK", "knockbackdelayinteraction",
                                "catchable", "fire", "minesprung", "mineactive",
                                "birds", "trap", "canbetrapped", "smallcreature",
                                "backpack", "_container", "_equippable"}
    inst.looting_loot=nil
    inst.UpdateLoot = UpdateLoot


    inst:AddComponent("equippable")
    inst.components.equippable.equipslot = EQUIPSLOTS.BODY
    inst.components.equippable:SetOnEquip(onequip)
    inst.components.equippable:SetOnUnequip(onunequip)

    inst:AddComponent("container")
    inst.components.container:WidgetSetup("vacuum_bag")
    inst.components.container.skipclosesnd = true
    inst.components.container.skipopensnd = true

    MakeSmallBurnable(inst)
    MakeSmallPropagator(inst)
    inst.components.burnable:SetOnBurntFn(onburnt)
    inst.components.burnable:SetOnIgniteFn(onignite)
    inst.components.burnable:SetOnExtinguishFn(onextinguish)
    

    MakeHauntableLaunchAndDropFirstItem(inst)
    inst.components.machine:TurnOff()

    return inst
end

return Prefab("vacuum_bag", fn, assets, prefabs)
