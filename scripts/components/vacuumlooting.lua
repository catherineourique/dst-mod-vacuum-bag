local VacuumLooting = Class(function(self, inst)
    self.inst = inst
    self.force=0
    self.v=0
    self.damping=0.1
    self.threshold=1
    self.is_looting=false
    self.looting_frames=6
end)

function VacuumLooting:SetLooter(looter)
    self.looter=looter
    if not self.looter or not self.looter:IsValid() or not self.inst.Physics then
        self.inst:StopUpdatingComponent(self)
        self.inst:RemoveComponent("vacuumlooting")
        return
    end
    self.inst:StartUpdatingComponent(self)
end

function VacuumLooting:AddForce(value)
    self.force=value
end

function VacuumLooting:BeginLooting()
    self.is_looting=true
    for i=1,self.looting_frames do
        self.inst:DoTaskInTime((i-1)*FRAMES, function(inst)
            if self.inst.AnimState then
                local ratio = (self.looting_frames-i)/self.looting_frames
                inst.AnimState:SetScale(ratio, ratio)
            end
        end)
    end
    self.inst:DoTaskInTime(self.looting_frames*FRAMES, function(inst)
        if inst.components.vacuumlooting and inst.components.vacuumlooting.looter and inst.components.vacuumlooting.looter:IsValid() then
            if inst.Physics then
                inst.Physics:Stop()
            end
            inst.components.vacuumlooting.looter.components.container:GiveItem(inst)
            if inst.components.vacuumlooting.looter.UpdateLoot ~= nil then
                inst.components.vacuumlooting.looter.UpdateLoot(inst.components.vacuumlooting.looter)
            end
            inst:RemoveComponent("vacuumlooting")
        end
        inst.AnimState:SetScale(1, 1)
    end)
end


function VacuumLooting:OnUpdate(dt)
    if not self.looter or not self.looter:IsValid() or not self.inst.Physics then
        self.inst:StopUpdatingComponent(self)
        self.inst.Physics:Stop()
        self.inst:RemoveComponent("vacuumlooting")
        return
    end
    local tpos=self.looter:GetPosition()
    local pos=self.inst:GetPosition()
    local dist=(tpos-pos):Length()
    
    self.inst:FacePoint(tpos)
    self.v=(1-self.damping)*self.v+self.force
    self.inst.Physics:SetMotorVel(self.v,0,0)
    
    if dist < self.threshold and not self.is_looting then
        self:BeginLooting()
    end
    
    if self.v < 0.01 then
        self.v=0
        self.inst:StopUpdatingComponent(self)
        self.inst.Physics:Stop()
        self.inst:RemoveComponent("vacuumlooting")
    end
    
    self.force=0
end

-- r=3 pos=ThePlayer:GetPosition() for i=1,100 do v=SpawnPrefab("log") v.Transform:SetPosition(pos.x+2*r*(math.random()-0.5),0,pos.z+2*r*(math.random()-0.5)) end

return VacuumLooting
