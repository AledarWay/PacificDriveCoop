-- Called with the mapped pedestal, never retain it across frames.
return function(a, op, when, offset)
    local pc = FindFirstOf("PlayerController")
    local p = pc.Pawn
    if op == "exit" then
        local par = p:GetAttachParentActor()
        if par and par:IsValid() then p["Exit Car"](p, false, true) end
        return "ok"
    end
    if op == "aim" then
        local at = a.GrabbableMesh:K2_GetComponentLocation()
        local x,y,z = at.X,at.Y,at.Z
        p:K2_SetActorLocation({X=x+offset,Y=y,Z=z+5},false,{},true)
        Dev.after(700, function()
            local q = FindFirstOf("PlayerController")
            local e = q.PlayerCameraManager:GetCameraLocation()
            local dx,dy,dz = x-e.X,y-e.Y,z-e.Z
            q:SetControlRotation({Pitch=math.deg(math.atan(dz,math.sqrt(dx*dx+dy*dy))),Yaw=math.deg(math.atan(dy,dx)),Roll=0})
        end)
        return "aim"
    end
    if op == "aimed" then
        local h = FindFirstOf("BP_HighlightManager_C").CurrentHighlight
        return h and h:IsValid() and h:GetAddress()==a.Highlight:GetAddress() and "yes" or "no"
    end
    if op == "deposit" then
        -- AddingAnchorCompleteLogic only charges. Model the inventory removal
        -- normally performed by the earlier part of the deposit animation.
        local item = a.ItemInstance
        FindFirstOf("BP_InventoryManager_C").Inventory_PlayerHand:RemoveItem(item)
        FindFirstOf("BP_Carpart_Internal_Gobbler_C"):AddingAnchorCompleteLogic(item)
        return "deposited"
    end
    if op == "result" then return ANCHOR_USE_RESULT or "missing" end
    if op == "arc" or op == "throw" then
        local use = op
        local ref = CoopNative_RefPath(CoopSync.ref(a))
        ANCHOR_USE_RESULT = "waiting"
        local function attempt()
            local pedestal = CoopNative_Get(ref)
            if not pedestal or os.time() > when + 6 then return end
            if not pedestal.SuccessfullyGrabbed then Dev.after(1, attempt) return end
            local item = pedestal.ItemInstance
            local c = FindFirstOf("BP_InventoryManager_C").Inventory_PlayerHand
            for i=1,c.Slots:GetArrayNum() do
                local s = c.Slots[i]
                for j=1,s.Items:GetArrayNum() do
                    if s.Items[j]:GetAddress() == item:GetAddress() then
                        ANCHOR_USE_RESULT = "available"
                        if use == "arc" then
                            FindFirstOf("BP_Carpart_Internal_Gobbler_C"):AddingAnchorCompleteLogic(item)
                        else
                            local l = pedestal:K2_GetActorLocation()
                            local arch = CoopSync.ref(item.Archetype)
                            c:RemoveItem(item)
                            CoopSync.Loot.spawnWorldItem("W|"..arch, {Translation={X=l.X+150,Y=l.Y,Z=l.Z+100},
                                Rotation=CoopSync.quat(0,0,0),Scale3D={X=1,Y=1,Z=1}})
                        end
                        ANCHOR_USE_RESULT = use
                        return
                    end
                end
            end
            ANCHOR_USE_RESULT = "blocked"
        end
        Dev.after(5,attempt)
        op = "hold"
    end
    if op == "hold" then
        local function press()
            if os.time() < when then Dev.after(5,press) return end
            Dev.after(offset, function()
                local q = FindFirstOf("PlayerController").Pawn
                q["Command Interact"](q,true)
                Dev.after(4500,function()
                    local r = FindFirstOf("PlayerController").Pawn
                    r["Command Interact"](r,false)
                end)
            end)
        end
        if os.time() >= when then return "late" end
        press()
        return "ready"
    end
    local im = FindFirstOf("BP_InventoryManager_C")
    local total, exact, hands = 0,0,0
    for _,field in ipairs({"Inventory_Player","Inventory_PlayerHand"}) do
        local c = im[field]
        for i=1,c.Slots:GetArrayNum() do
            local s = c.Slots[i]
            for j=1,s.Items:GetArrayNum() do
                local item = s.Items[j]
                if item.Archetype:GetFName():ToString():find("^IA_Resource_Anchor_") then
                    total = total+1
                    if field=="Inventory_PlayerHand" and item:GetAddress()==a.ItemInstance:GetAddress() then exact=exact+1 end
                end
            end
        end
    end
    for _,m in ipairs(FindAllOf("BP_HandManifestation_Anchor_C") or {}) do
        local par = m:IsValid() and m:GetAttachParentActor()
        if par and par:IsValid() and par:GetAddress()==p:GetAddress() then hands=hands+1 end
    end
    return string.format("%d/%d/%d/%s", total,exact,hands,tostring(a.SuccessfullyGrabbed))
end
