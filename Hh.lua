-- ═══════════════════════════════════════════════════════════════
-- BSTS-ID - LuxxyHub v5.3 (English Only + Smart Truck Targeting)
-- ═══════════════════════════════════════════════════════════════

local CONFIG = {
    BrandName = "BSTS-ID - LuxxyHub",
    ConfigFile = "bstsid_luxxyhub_config.json",
    AllowedPlaceIds = { 114375429517112 },
    AllowedNameKeywords = {"bsts", "bus simulator", "bsts-id", "bstsid"},
    LoadFolder = "SEMUA MUATAN",
    TruckSpawnerFolder = "TruckSpawnerRemotes",
    SpawnTruckRemote = "SpawnTruck",
    RemoveTruckRemote = "RemoveTrucks",
    PakanTernakFinishPos = Vector3.new(2471, 380, -600),
    PakanTernakLoadPos = Vector3.new(-535, 97, 342),
}

-- FUSO KAYU DITAMBAHKAN KE PAKAN TERNAK
local FARM_METHODS = {
    ["Pupuk"]           = {"Rebeka", "Dyna", "Ragasa", "Besi Tua", "Giga"},
    ["Pakan Ternak"]    = {"Besi Tua", "Fuso The", "Fuso Kayu", "Giga", "Dyna", "Rebeka", "Ragasa"},
    ["Kayu"]            = {"Fuso Kayu", "Besi Tua", "Giga"},
    ["Kayu Gelondongan"]= {"Giga", "Besi Tua", "Fuso The", "Dyna", "Rebeka", "Ragasa"},
    ["Jerami"]          = {"Trailer Giga"},
    ["Alat Berat"]      = {"Hino Trailer"},
}

local METHOD_PRICES = {
    ["Pupuk"] = "3JT", ["Pakan Ternak"] = "4,5JT", ["Kayu"] = "1JT",
    ["Kayu Gelondongan"] = "7JT", ["Jerami"] = "15JT", ["Alat Berat"] = "6JT",
}
local METHOD_ORDER = {"Pupuk", "Pakan Ternak", "Kayu", "Kayu Gelondongan", "Jerami", "Alat Berat"}
local UNLOCKED_METHODS = {["Pupuk"] = true, ["Pakan Ternak"] = true}

local TRAVEL_METHODS = {"Teleport (Instant)", "Tween"}
local DEFAULT_SLOT19 = Vector3.new(-527, 95, 305)

local IMG_TOGGLE = "rbxassetid://118208923502488"
local IMG_LOGO = "rbxassetid://118208923502488"
local IMG_BG = "rbxassetid://139860874687594"
local ICON_HOME = "rbxassetid://13060262529"
local ICON_CONFIG = "rbxassetid://13312411553"
local ICON_SETTINGS = "rbxassetid://9753762469"
local ICON_EXPLOIT = "rbxassetid://13875972589"
local ICON_BUG = "rbxassetid://12339132641"

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local HttpService      = game:GetService("HttpService")
local TeleportService  = game:GetService("TeleportService")
local VirtualUser      = game:GetService("VirtualUser")
local LocalPlayer      = Players.LocalPlayer

-- ═══ BRIGHT MONOCHROME PALETTE ═══
local COLOR = {
    White = Color3.fromRGB(255, 255, 255),
    Black = Color3.fromRGB(15, 15, 15),
    BG       = Color3.fromRGB(238, 238, 238),
    BG2      = Color3.fromRGB(222, 222, 222),
    GreyDark = Color3.fromRGB(248, 248, 248),
    GreyMed  = Color3.fromRGB(200, 200, 200),
    Text     = Color3.fromRGB(20, 20, 20),
    TextDim  = Color3.fromRGB(100, 100, 100),
    Line     = Color3.fromRGB(80, 80, 80),
    LineSoft = Color3.fromRGB(170, 170, 170),
    Error    = Color3.fromRGB(190, 40, 40),
    Success  = Color3.fromRGB(40, 130, 55),
    Crimson  = Color3.fromRGB(140, 25, 45),
}

local function new(class, props) local i=Instance.new(class); for k,v in pairs(props or {}) do i[k]=v end; return i end
local function corner(p,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 8); c.Parent=p; return c end
local function tween(inst,props,t,s,d) return TweenService:Create(inst,TweenInfo.new(t or 0.2,s or Enum.EasingStyle.Quad,d or Enum.EasingDirection.Out),props) end

local function addBorder(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Thickness = thickness or 1.5
    s.Color = color or COLOR.Line
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function getSafeGuiParent()
    if gethui then local ok,hui=pcall(gethui); if ok and hui then return hui end end
    local ok2,cg=pcall(function() return game:GetService("CoreGui") end)
    if ok2 and cg then local t=pcall(function() local f=Instance.new("Frame"); f.Parent=cg; f:Destroy() end); if t then return cg end end
    return LocalPlayer:FindFirstChild("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui",10)
end

local _animations={}
task.spawn(function()
    local t=0
    while true do
        t=t+0.05
        for i=#_animations,1,-1 do
            local item=_animations[i]
            if not item.gradient or not item.gradient.Parent then table.remove(_animations,i)
            else pcall(function()
                if item.mode=="rotate" then item.gradient.Rotation=(t*60)%360
                elseif item.mode=="offset" then item.gradient.Offset=Vector2.new((math.sin(t*2)*0.5), 0) end
            end) end
        end
        task.wait(0.05)
    end
end)

local function normalizeTruckName(str)
    if not str then return "" end
    str=string.lower(str):gsub("[_%-%.]"," "):gsub("%s+"," ")
    return str:gsub("^%s+",""):gsub("%s+$","")
end

local TRUCK_ALIASES = {
    ["besi tua"]={"besi tua","besi lama","besitua","besi tue","besi"},
    ["besi lama"]={"besi tua","besi lama","besitua","besi tue","besi"},
    ["fuso"]={"fuso","phuso"}, ["giga"]={"giga","g1ga","gig4"},
    ["hino"]={"hino","hin0","h1no"}, ["trailer"]={"trailer","treler","treiler"},
    ["l300"]={"l300","l 300"}, ["dyna"]={"dyna","dina"},
    ["rebeka"]={"rebeka","rebela","rebel"}, ["ragasa"]={"ragasa","ragasa kuning","kuning"},
    ["the fuso"]={"the fuso","fuso the great"}, ["canter"]={"canter","kanter"},
    ["jerami"]={"trailer giga","semi trailer","giga trailer"},
    ["alat berat"]={"hino trailer","trailer hino"},
}
local function expandTruckKeyword(kw)
    local n=normalizeTruckName(kw)
    if TRUCK_ALIASES[n] then return TRUCK_ALIASES[n] end
    for k,v in pairs(TRUCK_ALIASES) do if n:find(k,1,true) then return v end end
    return {n}
end
local function truckNameMatches(truckName, keyword)
    local h=normalizeTruckName(truckName)
    for _,v in ipairs(expandTruckKeyword(keyword)) do if h:find(v,1,true) then return true end end
    return false
end

-- ═══ CONFIG ═══
local defaultConfig = {
    flySpeed=60, guiX=0, guiY=0, toggleOffsetX=nil, toggleOffsetY=nil,
    savedPositions={}, slotCounter=0, autoFarmTruck=nil,
    disabledFarmTrucks={}, lastTruckTab="Truk",
    farmMethod="Pakan Ternak", farmDelay=0.12,
    walkSpeed=16, jumpPower=50, uiKeybind=Enum.KeyCode.RightShift.Name,
    travelMethod="Teleport (Instant)",
    autoRejoin=false, autoExecute=false, antiAfk=false,
    bugReports = {},
}

local function saveConfig(data)
    if not writefile then return end
    local saveData = {}
    for k,v in pairs(data) do saveData[k]=v end
    if saveData.savedPositions then
        local tmp={}
        for i,slot in ipairs(saveData.savedPositions) do
            local pos=slot.pos
            if typeof(pos)=="Vector3" then pos={X=pos.X,Y=pos.Y,Z=pos.Z} end
            tmp[i]={name=slot.name, pos=pos}
        end
        saveData.savedPositions=tmp
    end
    local ok,encoded=pcall(function() return HttpService:JSONEncode(saveData) end)
    if ok and encoded then pcall(function() writefile(CONFIG.ConfigFile, encoded) end) end
end

local function loadConfig()
    if not isfile or not readfile then return defaultConfig end
    local ok,content = pcall(function() if isfile(CONFIG.ConfigFile) then return readfile(CONFIG.ConfigFile) end end)
    if ok and content and content~="" then
        local ok2,data=pcall(function() return HttpService:JSONDecode(content) end)
        if ok2 and type(data)=="table" then
            for k,v in pairs(defaultConfig) do if data[k]==nil then data[k]=v end end
            if data.savedPositions then
                for _,slot in ipairs(data.savedPositions) do
                    if typeof(slot.pos)~="Vector3" and type(slot.pos)=="table" and slot.pos.X and slot.pos.Y and slot.pos.Z then
                        slot.pos = Vector3.new(slot.pos.X, slot.pos.Y, slot.pos.Z)
                    end
                end
            end
            if not data.bugReports then data.bugReports = {} end
            return data
        end
    end
    return defaultConfig
end

local userConfig = loadConfig()
userConfig.guiX = userConfig.guiX or 0
userConfig.guiY = userConfig.guiY or 0
userConfig.bugReports = userConfig.bugReports or {}
saveConfig(userConfig)

local function isBSTSGame()
    for _,id in ipairs(CONFIG.AllowedPlaceIds) do if game.PlaceId==id then return true end end
    local n=string.lower(game.Name)
    for _,kw in ipairs(CONFIG.AllowedNameKeywords) do if string.find(n,kw,1,true) then return true end end
    return false
end

local function startCarTool()
    if _G.BSTS_LuxxyHub_Cleanup then pcall(_G.BSTS_LuxxyHub_Cleanup) end
    local activeConnections, activeInstances = {}, {}
    _G.BSTS_LuxxyHub_Cleanup = function()
        for _,c in pairs(activeConnections) do pcall(function() c:Disconnect() end) end
        for _,i in pairs(activeInstances) do pcall(function() if i and i.Parent then i:Destroy() end end) end
        activeConnections, activeInstances = {}, {}
    end
    local function bind(sig,cb) local c=sig:Connect(cb); table.insert(activeConnections,c); return c end
    local function track(i) table.insert(activeInstances,i); return i end

    pcall(function()
        local pg = getSafeGuiParent()
        if pg then local old=pg:FindFirstChild("BSTS_LuxxyHub"); if old then old:Destroy() end end
    end)

    local savedPositions = userConfig.savedPositions or {}
    local slotCounter = #savedPositions
    local targetVehicleRoot = nil
    local flyEnabled = false
    local noclipEnabled = false
    local flySpeed = userConfig.flySpeed or 60
    local flyBV, flyBG = nil, nil
    local farmEnabled = false
    local farmThread = nil
    local speedEnabled, jumpEnabled = false, false
    local currentCargo, maxCargo = 0, 100

    local playerModule, controls
    pcall(function()
        playerModule = require(LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
        controls = playerModule:GetControls()
    end)

    local saveDirty = false
    local function markSaveDirty() saveDirty = true end
    task.spawn(function()
        while true do
            task.wait(2)
            if saveDirty then
                saveDirty = false
                userConfig.savedPositions = savedPositions
                userConfig.slotCounter = slotCounter
                userConfig.flySpeed = flySpeed
                saveConfig(userConfig)
            end
        end
    end)

    -- ═══ CORE HELPERS ═══
    local function isVehicleOwnedByOther(vehicle)
        local ownerId = vehicle:GetAttribute("OwnerId") or vehicle:GetAttribute("Owner")
        if ownerId and typeof(ownerId)=="number" and ownerId~=LocalPlayer.UserId then return true end
        local ov = vehicle:FindFirstChild("Owner") or vehicle:FindFirstChild("PlayerName") or vehicle:FindFirstChild("Driver")
        if ov then
            if ov:IsA("ObjectValue") and ov.Value and ov.Value:IsA("Player") and ov.Value~=LocalPlayer then return true
            elseif ov:IsA("StringValue") and ov.Value~="" and ov.Value~=LocalPlayer.Name then return true end
        end
        return false
    end

    local function findNearestCar(keyword)
        local char = LocalPlayer.Character
        if not char then return nil end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end
        local nearest, shortest = nil, math.huge
        for _,obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("VehicleSeat") then
                local occupied=false
                if obj.Occupant then
                    local op = Players:GetPlayerFromCharacter(obj.Occupant.Parent)
                    if op and op~=LocalPlayer then occupied=true end
                end
                local vModel = obj:FindFirstAncestorOfClass("Model") or obj.Parent
                local root, cur = vModel, vModel
                while cur and cur.Parent and cur.Parent~=workspace do
                    cur = cur.Parent
                    if cur:IsA("Model") then root = cur end
                end
                if not occupied and not isVehicleOwnedByOther(root) then
                    local matches = true
                    if keyword then
                        matches = truckNameMatches(root.Name, keyword) or truckNameMatches(obj.Name, keyword)
                    end
                    if matches then
                        local d = (obj.Position-hrp.Position).Magnitude
                        if d<shortest then shortest=d; nearest=root end
                    end
                end
            end
        end
        return nearest
    end

    local function getDrivenVehicle()
        local char = LocalPlayer.Character
        if not char then return nil,{} end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or not hum.SeatPart then return nil,{} end
        local seat = hum.SeatPart
        local names = {}
        local cur, depth = seat, 0
        while cur and cur~=game and depth<15 do
            depth = depth+1
            pcall(function() if cur.Name and cur.Name~="" then table.insert(names,cur.Name) end end)
            cur = cur.Parent
        end
        local topModel, c2 = seat, seat
        while c2 and c2.Parent and c2.Parent~=workspace do
            c2 = c2.Parent
            if c2:IsA("Model") then topModel = c2 end
        end
        return topModel, names
    end

    local function isTruckDisabled(name)
        local n = normalizeTruckName(name)
        for _,d in ipairs(userConfig.disabledFarmTrucks or {}) do
            if normalizeTruckName(d)==n then return true end
        end
        return false
    end

    local function isDrivingFarmTruck()
        local vehicle, names = getDrivenVehicle()
        if not vehicle or #names==0 then return false,nil end
        if userConfig.autoFarmTruck then
            for _,name in ipairs(names) do
                if truckNameMatches(name, userConfig.autoFarmTruck) then return true, vehicle end
            end
        end
        local allowed = FARM_METHODS[userConfig.farmMethod or "Pakan Ternak"] or {}
        for _,name in ipairs(names) do
            local nm = normalizeTruckName(name)
            for _,kw in ipairs(allowed) do
                if not isTruckDisabled(kw) and truckNameMatches(nm, kw) then
                    local isTrailerOnly = false
                    if nm:find("trailer",1,true) then
                        if not nm:find("hino",1,true) and not nm:find("besi",1,true) and not nm:find("giga",1,true) and not nm:find("semi",1,true) then
                            isTrailerOnly = true
                        end
                    end
                    if not isTrailerOnly then return true, vehicle end
                end
            end
        end
        return false, vehicle
    end

    local function teleportCarToPos(pos, extraY)
        if not pos then return end
        local vehicle = getDrivenVehicle()
        if not vehicle then vehicle = targetVehicleRoot end
        if not vehicle or not vehicle:IsA("Model") then return end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local targetCFrame = CFrame.new(pos + Vector3.new(0, extraY or 0, 0))
        for i=1,3 do
            pcall(function() vehicle:PivotTo(targetCFrame) end)
            if hrp then
                if hum and hum.SeatPart then hrp.CFrame = hum.SeatPart.CFrame * CFrame.new(0,2,0)
                else hrp.CFrame = targetCFrame * CFrame.new(0,5,0) end
            end
            task.wait(0.1)
        end
        for _,p in pairs(vehicle:GetDescendants()) do
            if p:IsA("BasePart") then pcall(function() if p:CanSetNetworkOwnership() then p:SetNetworkOwner(LocalPlayer) end end) end
        end
    end

    local function tweenCarToPos(pos, extraY)
        if not pos then return end
        local vehicle = getDrivenVehicle()
        if not vehicle then vehicle = targetVehicleRoot end
        if not vehicle or not vehicle:IsA("Model") then return end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local startCF = vehicle:GetPivot()
        local targetCF = CFrame.new(pos + Vector3.new(0, extraY or 0, 0))
        local midPos = (startCF.Position + targetCF.Position) / 2
        midPos = Vector3.new(midPos.X, math.max(startCF.Y, targetCF.Y) + 50, midPos.Z)
        for i=1,60 do
            local t = i/60
            local curPos = startCF.Position:Lerp(midPos, t)
            pcall(function() vehicle:PivotTo(CFrame.new(curPos, curPos+startCF.LookVector)) end)
            if hrp and hum and hum.SeatPart then hrp.CFrame = hum.SeatPart.CFrame * CFrame.new(0,2,0) end
            task.wait(0.02)
        end
        for i=1,60 do
            local t = i/60
            local curPos = midPos:Lerp(targetCF.Position, t)
            pcall(function() vehicle:PivotTo(CFrame.new(curPos, curPos+startCF.LookVector)) end)
            if hrp and hum and hum.SeatPart then hrp.CFrame = hum.SeatPart.CFrame * CFrame.new(0,2,0) end
            task.wait(0.02)
        end
        for _,p in pairs(vehicle:GetDescendants()) do
            if p:IsA("BasePart") then pcall(function() if p:CanSetNetworkOwnership() then p:SetNetworkOwner(LocalPlayer) end end) end
        end
    end

    local function doTravel(pos, extraY)
        if userConfig.travelMethod == "Tween" then tweenCarToPos(pos, extraY)
        else teleportCarToPos(pos, extraY) end
    end

    local function teleportPlayerToPos(pos)
        if not pos then return end
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.CFrame = CFrame.new(pos + Vector3.new(0,4,0)) end
    end

    local function fireCollect()
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not hrp then return false end
        local bestPrompt, shortest = nil, math.huge
        local folder = workspace:FindFirstChild(CONFIG.LoadFolder) or workspace
        local selected = string.lower(userConfig.farmMethod or "pakan ternak")
        for _,o in pairs(folder:GetDescendants()) do
            if o:IsA("ProximityPrompt") and o.Enabled then
                local action = string.lower(o.ActionText or "")
                local objText = string.lower(o.ObjectText or "")
                local isMatch = false
                if selected=="pakan ternak" then
                    if objText:find("ternak",1,true) or objText:find("pakan",1,true) or objText:find("makanan",1,true) then
                        if not objText:find("pupuk",1,true) then isMatch=true; pcall(function() o.MaxActivationDistance = math.max(o.MaxActivationDistance, 35) end) end
                    end
                elseif selected=="pupuk" then
                    if objText:find("pupuk",1,true) then isMatch=true end
                else
                    if objText:find(selected,1,true) then isMatch=true end
                end
                if isMatch and (action:find("muat",1,true) or action:find("memuat",1,true)) then
                    local parent = o.Parent
                    local bp = parent
                    if parent and not parent:IsA("BasePart") then bp = parent:FindFirstChildWhichIsA("BasePart") end
                    if bp then
                        local d = (bp.Position - hrp.Position).Magnitude
                        if d < shortest then shortest = d; bestPrompt = o end
                    end
                end
            end
        end
        if bestPrompt then
            if fireproximityprompt then
                if pcall(function() fireproximityprompt(bestPrompt) end) then return true end
            end
            pcall(function()
                bestPrompt:InputHoldBegin()
                task.wait((bestPrompt.HoldDuration or 1) + 0.2)
                bestPrompt:InputHoldEnd()
            end)
            return true
        end
        return false
    end

    local allTrucksCache = nil
    local function loadTruckData()
        if allTrucksCache then return allTrucksCache end
        local trucks = {}
        local RS = game:GetService("ReplicatedStorage")
        local function merge(cfgName, keyName)
            local cfg = RS:FindFirstChild(cfgName)
            if not cfg then return end
            local ok,data = pcall(require, cfg)
            if not ok or type(data)~="table" then return end
            for name,val in pairs(data) do trucks[name] = trucks[name] or {}; trucks[name][keyName] = val end
        end
        merge("TruckPriceConfig","price"); merge("TruckPhotoConfig","photo"); merge("TruckPassConfig","passId")
        local extra = {"BESI TUA","Trailer Besi Tua","Canter Horeg","DYNA","Fuso Kayu","Fuso Panjang","FUSO YANG HEBAT","GIGA","GIGA TRAILER","HINO","Trailer HINO","L300","L300 HOREG","Ragasa Kuning","REDEKA","Trailer Pencocokan","SEMI TRAILER","Trailer Lowboy","FUSO THE GREAT","FUSO LONG","FUSO KAYU","REBEKA","LOGGING TRAILER"}
        for _,n in ipairs(extra) do if not trucks[n] then trucks[n]={} end end
        local arr = {}
        for name,info in pairs(trucks) do table.insert(arr, {name=name, price=tonumber(info.price) or 0, photo=info.photo, passId=info.passId}) end
        table.sort(arr, function(a,b) if a.price~=b.price then return a.price>b.price end return a.name<b.name end)
        allTrucksCache = arr
        return arr
    end

    local function spawnTruckByName(name)
        local RS = game:GetService("ReplicatedStorage")
        local folder = RS:FindFirstChild(CONFIG.TruckSpawnerFolder)
        if not folder then return false end
        local r = folder:FindFirstChild(CONFIG.SpawnTruckRemote)
        if not r then return false end
        return pcall(function() r:FireServer(name) end)
    end

    local function removeAllTrucks()
        local RS = game:GetService("ReplicatedStorage")
        local folder = RS:FindFirstChild(CONFIG.TruckSpawnerFolder)
        if not folder then return false end
        local r = folder:FindFirstChild(CONFIG.RemoveTruckRemote)
        if not r then return false end
        return pcall(function() r:FireServer() end)
    end

    local function toggleFly()
        flyEnabled = not flyEnabled
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return end
        if flyEnabled then
            hum.PlatformStand = true
            flyBV = Instance.new("BodyVelocity", hrp); flyBV.MaxForce = Vector3.new(math.huge,math.huge,math.huge); flyBV.Velocity = Vector3.new(0,0,0)
            flyBG = Instance.new("BodyGyro", hrp); flyBG.MaxTorque = Vector3.new(math.huge,math.huge,math.huge); flyBG.P = 10000; flyBG.D = 100
        else
            if flyBV then flyBV:Destroy() end
            if flyBG then flyBG:Destroy() end
            hum.PlatformStand = false
        end
    end

    local function toggleNoClip()
        noclipEnabled = not noclipEnabled
        local char = LocalPlayer.Character
        if not char then return end
        for _,part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = not noclipEnabled end
        end
    end

    local function toggleFPSBoost(state)
        local L = game:GetService("Lighting")
        if state then
            L.GlobalShadows = false; L.FogEnd = 10000
            L.EnvironmentDiffuseScale = 0; L.EnvironmentSpecularScale = 0
            for _,o in ipairs(workspace:GetDescendants()) do
                if o:IsA("Texture") or o:IsA("Decal") then o.Transparency = 1
                elseif o:IsA("ParticleEmitter") or o:IsA("Smoke") or o:IsA("Fire") or o:IsA("Sparkles") or o:IsA("Trail") or o:IsA("Beam") then o.Enabled = false end
            end
        else
            L.GlobalShadows = true; L.FogEnd = 100000
            L.EnvironmentDiffuseScale = 1; L.EnvironmentSpecularScale = 1
            for _,o in ipairs(workspace:GetDescendants()) do
                if o:IsA("Texture") or o:IsA("Decal") then o.Transparency = 0
                elseif o:IsA("ParticleEmitter") or o:IsA("Smoke") or o:IsA("Fire") or o:IsA("Sparkles") or o:IsA("Trail") or o:IsA("Beam") then o.Enabled = true end
            end
        end
    end

    local dLight = {Ambient=game:GetService("Lighting").Ambient, OutdoorAmbient=game:GetService("Lighting").OutdoorAmbient, Brightness=game:GetService("Lighting").Brightness, ClockTime=game:GetService("Lighting").ClockTime, FogEnd=game:GetService("Lighting").FogEnd}
    local function toggleFullBright(state)
        local L = game:GetService("Lighting")
        if state then
            L.Ambient = Color3.fromRGB(255,255,255); L.OutdoorAmbient = Color3.fromRGB(255,255,255)
            L.Brightness = 3; L.ClockTime = 12; L.FogEnd = 100000
        else
            L.Ambient = dLight.Ambient; L.OutdoorAmbient = dLight.OutdoorAmbient
            L.Brightness = dLight.Brightness; L.ClockTime = dLight.ClockTime; L.FogEnd = dLight.FogEnd
        end
    end

    bind(RunService.RenderStepped, function()
        if not flyEnabled or not flyBV or not flyBG then return end
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local cam = workspace.CurrentCamera
        local dir = Vector3.new(0,0,0)
        if controls then
            local ok,mv = pcall(function() return controls:GetMoveVector() end)
            if ok and mv and mv.Magnitude>0 then dir = (cam.CFrame.LookVector * -mv.Z + cam.CFrame.RightVector * mv.X) end
        end
        if dir.Magnitude==0 then
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0,1,0) end
        flyBV.Velocity = dir.Magnitude>0 and dir.Unit*flySpeed or Vector3.new(0,0,0)
        flyBG.CFrame = CFrame.new(hrp.Position, hrp.Position+cam.CFrame.LookVector)
    end)

    bind(RunService.Heartbeat, function()
        local char = LocalPlayer.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        hum.WalkSpeed = speedEnabled and (userConfig.walkSpeed or 16) or 16
        hum.JumpPower = jumpEnabled and (userConfig.jumpPower or 50) or 50
    end)

    local function getSlot19Pos()
        local s = savedPositions[2]
        return s and s.pos or DEFAULT_SLOT19
    end

    local function stopFarm()
        farmEnabled = false
        if farmThread then pcall(function() task.cancel(farmThread) end); farmThread = nil end
    end

    -- ═══ FARM LOOP (SMART TRUCK TARGETING) ═══
    local function startFarm()
        if farmEnabled then return end
        farmEnabled = true
        farmThread = task.spawn(function()
            while farmEnabled do
                local isDriving = isDrivingFarmTruck()
                if not isDriving then
                    -- Pastikan keluar dari kursi jika sedang duduk di truck yang salah
                    local char = LocalPlayer.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    if hum and hum.SeatPart then
                        hum.Sit = false
                        hum.Jump = true
                        task.wait(0.5)
                    end

                    local targetTruck = userConfig.autoFarmTruck
                    if not targetTruck then
                        local allowed = FARM_METHODS[userConfig.farmMethod or "Pakan Ternak"]
                        if allowed and #allowed>0 then targetTruck = allowed[1] end
                    end
                    if not targetTruck then
                        task.wait(3)
                    elseif userConfig.farmMethod == "Pakan Ternak" then
                        local existing = {}
                        for _,v in pairs(workspace:GetDescendants()) do
                            if v:IsA("Model") and v:FindFirstChildWhichIsA("VehicleSeat") then existing[v]=true end
                        end
                        removeAllTrucks(); task.wait(1.5)
                        spawnTruckByName(targetTruck); task.wait(2.5)

                        -- 1. Cari truck baru yang di-spawn dan pastikan namanya cocok
                        local truck
                        for _,v in pairs(workspace:GetDescendants()) do
                            if v:IsA("Model") and v:FindFirstChildWhichIsA("VehicleSeat") and not existing[v] and not isVehicleOwnedByOther(v) then
                                if truckNameMatches(v.Name, targetTruck) then
                                    truck = v
                                    break
                                end
                            end
                        end
                        -- 2. Jika tidak ketemu, cari truck terdekat yang namanya cocok
                        if not truck then truck = findNearestCar(targetTruck) end

                        if not truck then
                            task.wait(3)
                        else
                            if hrp and hum then
                                local driverSeat
                                for _,obj in pairs(truck:GetDescendants()) do
                                    if obj:IsA("VehicleSeat") and not obj.Occupant then
                                        local sn = string.lower(obj.Name)
                                        if sn:find("drive") or sn:find("supir") then driverSeat = obj; break
                                        elseif not driverSeat then driverSeat = obj end
                                    end
                                end

                                if driverSeat then
                                    hrp.CFrame = driverSeat.CFrame * CFrame.new(0, 3, 0)
                                    task.wait(0.4)
                                    hum.Sit = true
                                    task.wait(0.8)
                                end

                                local loadAttempts = 0
                                local MAX_ATTEMPTS = 80
                                while farmEnabled and currentCargo < maxCargo and loadAttempts < MAX_ATTEMPTS do
                                    loadAttempts = loadAttempts + 1

                                    if hum.SeatPart then
                                        hum.Sit = false
                                        hum.Jump = true
                                        task.wait(0.5)
                                    end

                                    teleportPlayerToPos(CONFIG.PakanTernakLoadPos)
                                    task.wait(0.8)

                                    local prev = currentCargo
                                    fireCollect()

                                    local wStart = tick()
                                    while currentCargo <= prev and (tick() - wStart) < 6 do
                                        task.wait(0.15)
                                    end

                                    if truck and truck.Parent then
                                        local safeCF = truck:GetPivot() * CFrame.new(0, 15, 15)
                                        TweenService:Create(hrp, TweenInfo.new(0.8), {CFrame=safeCF}):Play()
                                        task.wait(1)
                                    end
                                end

                                if not farmEnabled then break end

                                if currentCargo >= maxCargo then
                                    if driverSeat and not hum.SeatPart then
                                        hrp.CFrame = driverSeat.CFrame * CFrame.new(0, 3, 0)
                                        task.wait(0.5)
                                        hum.Sit = true
                                        task.wait(1)
                                    end

                                    doTravel(CONFIG.PakanTernakFinishPos, 50)
                                    task.wait(2)

                                    local RS = game:GetService("ReplicatedStorage")
                                    local fN = RS:FindFirstChild("CargoFullNotify")
                                    local pU = RS:FindFirstChild("CargoProgressUpdate")
                                    if pU then pcall(function() firesignal(pU.OnClientEvent, "\xF0\x9F\x8C\xBE PAKAN TERNAK", 8, 94, 20000, false, false) end) end
                                    if fN then pcall(function() firesignal(fN.OnClientEvent, CONFIG.PakanTernakFinishPos) end) end
                                    task.wait(4)
                                    currentCargo = 0

                                    if hum.SeatPart then hum.Sit = false; hum.Jump = true; task.wait(1) end
                                else
                                    if hum.SeatPart then hum.Sit = false; hum.Jump = true; task.wait(1) end
                                    task.wait(2)
                                end
                            end
                        end
                    else
                        -- Logic for other methods
                        removeAllTrucks(); task.wait(1.5); spawnTruckByName(targetTruck); task.wait(3)
                        local nearest
                        if hrp and hum then
                            local shortDist = math.huge
                            for _,obj in pairs(workspace:GetDescendants()) do
                                if obj:IsA("VehicleSeat") and not obj.Occupant then
                                    local d = (obj.Position - hrp.Position).Magnitude
                                    if d < shortDist then shortDist = d; nearest = obj end
                                end
                            end
                            if nearest then
                                hrp.CFrame = nearest.CFrame * CFrame.new(0, 3, 0)
                                task.wait(0.5); hum.Sit = true; task.wait(1)
                            end
                        end
                    end
                else
                    if currentCargo >= maxCargo and currentCargo > 0 then
                        doTravel(CONFIG.PakanTernakFinishPos, 50); task.wait(2)
                        local RS = game:GetService("ReplicatedStorage")
                        local fN = RS:FindFirstChild("CargoFullNotify")
                        local pU = RS:FindFirstChild("CargoProgressUpdate")
                        if pU then pcall(function() firesignal(pU.OnClientEvent, "\xF0\x9F\x8C\xBE PAKAN TERNAK", 8, 94, 20000, false, false) end) end
                        if fN then pcall(function() firesignal(fN.OnClientEvent, CONFIG.PakanTernakFinishPos) end) end
                        task.wait(4); currentCargo = 0
                        local char = LocalPlayer.Character
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        if hum and hum.SeatPart then hum.Sit = false; hum.Jump = true; task.wait(1) end
                    else
                        local char = LocalPlayer.Character
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        if hum and hum.SeatPart then hum.Sit = false; hum.Jump = true; task.wait(1) end
                        task.wait(0.5)
                    end
                end
            end
        end)
    end

    -- ═══════════════════════════════════════════════════════════════
    -- 🎨 UI BUILD
    -- ═══════════════════════════════════════════════════════════════
    local cam = workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280,720)
    if vp.X<=0 or vp.Y<=0 then vp = Vector2.new(1280,720) end
    local guiW, guiH = 550, math.clamp(500, 300, vp.Y-60)

    local ScreenGui = track(new("ScreenGui", {Name="BSTS_LuxxyHub", ResetOnSpawn=false, ZIndexBehavior=Enum.ZIndexBehavior.Global, IgnoreGuiInset=true, DisplayOrder=9999, Parent=getSafeGuiParent()}))

    local ToggleWrapper = track(new("Frame", {Name="ToggleWrapper", Size=UDim2.new(0,60,0,60), Position=UDim2.new(0,15,0,100), BackgroundTransparency=1, ZIndex=500, Parent=ScreenGui}))
    local ToggleBtn = new("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundColor3=COLOR.White, Text="", ZIndex=501, Parent=ToggleWrapper})
    corner(ToggleBtn, 30)
    local ts = Instance.new("UIStroke", ToggleBtn); ts.Thickness=2.5; ts.Color=COLOR.Line
    local tg = Instance.new("UIGradient", ts)
    tg.Color = ColorSequence.new({ColorSequenceKeypoint.new(0,COLOR.White),ColorSequenceKeypoint.new(0.5,COLOR.Line),ColorSequenceKeypoint.new(1,COLOR.White)})
    tg.Rotation = 45
    table.insert(_animations, {gradient=tg, mode="rotate"})
    new("ImageLabel", {Size=UDim2.new(0.85,0,0.85,0), Position=UDim2.new(0.5,0,0.5,0), AnchorPoint=Vector2.new(0.5,0.5), BackgroundTransparency=1, Image=IMG_TOGGLE, ScaleType=Enum.ScaleType.Fit, ZIndex=502, Parent=ToggleBtn})

    local MainWrapper = track(new("Frame", {Name="MainWrapper", AnchorPoint=Vector2.new(0.5,0.5), Size=UDim2.new(0,0,0,0), Position=UDim2.new(0.5, userConfig.guiX, 0.5, userConfig.guiY), BackgroundTransparency=1, Visible=false, ZIndex=400, Parent=ScreenGui}))

    local MainFrame = track(new("Frame", {Size=UDim2.new(1,0,1,0), BackgroundColor3=COLOR.BG, BorderSizePixel=0, ClipsDescendants=true, ZIndex=401, Parent=MainWrapper}))
    corner(MainFrame, 12)

    local BgImage = new("ImageLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Image = IMG_BG, ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.4, ZIndex = 402, Parent = MainFrame})
    corner(BgImage, 12)

    addBorder(MainFrame, COLOR.Line, 2.5)

    local isOpen, isAnimatingToggle = false, false
    local isMinimized = false
    local MinimizeBtn, Sidebar, Content, Divider, Header
    local origSize = UDim2.new(0, guiW, 0, guiH)
    local unminimizedPos = UDim2.new(0.5, 0, 0.5, 0)

    local function openUI()
        if isMinimized then
            isMinimized = false
            if MinimizeBtn then MinimizeBtn.Text = "-" end
            if Sidebar then Sidebar.Visible = true end
            if Content then Content.Visible = true end
            if Divider then Divider.Visible = true end
            MainWrapper.Size = UDim2.new(0, guiW, 0, guiH)
        end
        local vpx = workspace.CurrentCamera.ViewportSize
        if vpx.Y<=0 then vpx = Vector2.new(1280,720) end
        local maxX = (vpx.X/2) - (guiW/2) - 10
        local maxY = (vpx.Y/2) - (guiH/2) - 10
        local tx = math.clamp(userConfig.guiX or 0, -maxX, maxX)
        local ty = math.clamp(userConfig.guiY or 0, -maxY, maxY)
        MainWrapper.Position = UDim2.new(0.5, tx, 0.5, ty)
        MainWrapper.Visible = true
        MainWrapper.Size = UDim2.new(0,0,0,0)
        tween(MainWrapper, {Size=UDim2.new(0,guiW,0,guiH)}, 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out):Play()
        isOpen = true
    end

    local function closeUI()
        tween(MainWrapper, {Size=UDim2.new(0,0,0,0)}, 0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In):Play()
        task.wait(0.3)
        MainWrapper.Visible = false
        isOpen = false
    end

    local toggleDragStart, toggleDragPos, toggleMoved = nil, nil, false
    bind(ToggleBtn.InputBegan, function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            toggleDragStart = Vector2.new(input.Position.X, input.Position.Y)
            toggleDragPos = ToggleWrapper.Position
            toggleMoved = false
        end
    end)
    bind(UserInputService.InputChanged, function(input)
        if not toggleDragStart then return end
        if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then
            local cur = Vector2.new(input.Position.X, input.Position.Y)
            local delta = cur - toggleDragStart
            if delta.Magnitude > 10 then toggleMoved = true end
            if toggleMoved then
                local nx = math.clamp(toggleDragPos.X.Offset + delta.X, 10, workspace.CurrentCamera.ViewportSize.X - 70)
                local ny = math.clamp(toggleDragPos.Y.Offset + delta.Y, 10, workspace.CurrentCamera.ViewportSize.Y - 70)
                ToggleWrapper.Position = UDim2.new(0, nx, 0, ny)
            end
        end
    end)
    bind(UserInputService.InputEnded, function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            if toggleDragStart and toggleMoved then
                userConfig.toggleOffsetX = ToggleWrapper.Position.X.Offset
                userConfig.toggleOffsetY = ToggleWrapper.Position.Y.Offset
                markSaveDirty()
            elseif toggleDragStart and not toggleMoved and not isAnimatingToggle then
                isAnimatingToggle = true
                if isOpen then closeUI() else openUI() end
                task.wait(0.4); isAnimatingToggle = false
            end
            toggleDragStart = nil
        end
    end)

    bind(UserInputService.InputBegan, function(input, gp)
        if gp then return end
        if input.KeyCode.Name == userConfig.uiKeybind then
            if isOpen then closeUI() else openUI() end
        end
    end)

    Header = new("Frame", {Size=UDim2.new(1,0,0,50), BackgroundColor3=COLOR.White, BorderSizePixel=0, Active=true, ZIndex=410, Parent=MainFrame})
    corner(Header, 12)
    addBorder(Header, COLOR.Line, 2)

    new("ImageLabel", {Size=UDim2.new(0,32,0,32), Position=UDim2.new(0,10,0.5,-16), BackgroundTransparency=1, Image=IMG_LOGO, ScaleType=Enum.ScaleType.Fit, ZIndex=411, Parent=Header})

    local HeaderTitle = new("TextLabel", {Size=UDim2.new(1,-140,0,20), Position=UDim2.new(0,50,0,8), BackgroundTransparency=1, Text="LUXXY HUB", TextColor3=COLOR.White, Font=Enum.Font.GothamBlack, TextSize=18, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=411, Parent=Header})
    
    local tGrad = Instance.new("UIGradient")
    tGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(20,20,20)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200,200,200)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(20,20,20)),
    })
    tGrad.Rotation = 45
    tGrad.Parent = HeaderTitle
    table.insert(_animations, {gradient=tGrad, mode="rotate"})

    local HeaderSub = new("TextLabel", {Size=UDim2.new(0,150,0,12), Position=UDim2.new(0,50,1,-18), BackgroundTransparency=1, Text="BSTS-ID v5", TextColor3=COLOR.TextDim, Font=Enum.Font.GothamBold, TextSize=9, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=411, Parent=Header})

    MinimizeBtn = new("TextButton", {Size=UDim2.new(0,28,0,28), Position=UDim2.new(1,-70,0.5,-14), BackgroundColor3=COLOR.BG, Text="-", TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=18, BorderSizePixel=0, ZIndex=411, Parent=Header})
    corner(MinimizeBtn, 6); addBorder(MinimizeBtn, COLOR.Line, 1.5)

    local CloseBtn = new("TextButton", {Size=UDim2.new(0,28,0,28), Position=UDim2.new(1,-38,0.5,-14), BackgroundColor3=COLOR.BG, Text="X", TextColor3=COLOR.Error, Font=Enum.Font.GothamBold, TextSize=14, BorderSizePixel=0, ZIndex=411, Parent=Header})
    corner(CloseBtn, 6); addBorder(CloseBtn, COLOR.Error, 1.5)

    local dragging = false
    local dragStart, startPos
    local dragThreshold = 5
    local dragged = false
    bind(Header.InputBegan, function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            dragging = true; dragged = false
            dragStart = input.Position; startPos = MainWrapper.Position
        end
    end)
    bind(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            if not dragged and delta.Magnitude > dragThreshold then dragged = true end
            if dragged then
                local vpx = workspace.CurrentCamera.ViewportSize
                local curSize = isMinimized and Vector2.new(guiW, 50) or Vector2.new(guiW, guiH)
                local maxX = (vpx.X/2) - (curSize.X/2) - 10
                local maxY = (vpx.Y/2) - (curSize.Y/2) - 10
                local tx = math.clamp(startPos.X.Offset + delta.X, -maxX, maxX)
                local ty = math.clamp(startPos.Y.Offset + delta.Y, -maxY, maxY)
                MainWrapper.Position = UDim2.new(0.5, tx, 0.5, ty)
                userConfig.guiX = tx; userConfig.guiY = ty; markSaveDirty()
            end
        end
    end)
    bind(UserInputService.InputEnded, function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging = false end
    end)

    Sidebar = new("Frame", {Size=UDim2.new(0,130,1,-50), Position=UDim2.new(0,0,0,50), BackgroundColor3=COLOR.White, BackgroundTransparency=0.5, BorderSizePixel=0, ZIndex=420, Parent=MainFrame})
    Divider = new("Frame", {Size=UDim2.new(0,2,1,-50), Position=UDim2.new(0,130,0,50), BackgroundColor3=COLOR.Line, BorderSizePixel=0, ZIndex=421, Parent=MainFrame})
    Content = new("Frame", {Size=UDim2.new(1,-132,1,-50), Position=UDim2.new(0,132,0,50), BackgroundTransparency=1, ZIndex=420, Parent=MainFrame})

    local Pages = {}
    local function createPage(name)
        local p = new("ScrollingFrame", {Name=name, Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, ScrollBarThickness=3, ScrollBarImageColor3=COLOR.Line, AutomaticCanvasSize=Enum.AutomaticSize.Y, Visible=false, ZIndex=430, Parent=Content})
        new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,8), Parent=p})
        new("UIPadding", {PaddingTop=UDim.new(0,10), PaddingBottom=UDim.new(0,10), PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10), Parent=p})
        Pages[name] = p
        return p
    end
    local HomePage = createPage("Home")
    local ConfigPage = createPage("Config")
    local SettingsPage = createPage("Settings")
    local ExploitPage = createPage("Exploit")
    local BugReportPage = createPage("BugReport")

    local activeTab = nil
    local pageOpenHooks = {}
    local function switchTab(name)
        for n,p in pairs(Pages) do p.Visible = false end
        if Pages[name] then
            Pages[name].Visible = true
            activeTab = name
            if pageOpenHooks[name] then pcall(pageOpenHooks[name]) end
        end
    end

    local function makeNavBtn(text, iconId, order, pageName, isRed)
        local btn = new("TextButton", {Size=UDim2.new(1,-10,0,38), Position=UDim2.new(0,5,0,10+((order-1)*44)), BackgroundColor3=isRed and Color3.fromRGB(250,240,240) or COLOR.White, BackgroundTransparency=0.2, Text="", ZIndex=425, Parent=Sidebar})
        corner(btn, 6)
        addBorder(btn, isRed and COLOR.Error or COLOR.Line, 1.5)

        local icon = new("ImageLabel", {Size=UDim2.new(0,18,0,18), Position=UDim2.new(0,8,0.5,-9), BackgroundTransparency=1, Image=iconId, ImageColor3=isRed and COLOR.Error or COLOR.TextDim, ZIndex=426, Parent=btn})
        local lbl = new("TextLabel", {Size=UDim2.new(1,-32,1,0), Position=UDim2.new(0,32,0,0), BackgroundTransparency=1, Text=text, TextColor3=isRed and COLOR.Error or COLOR.TextDim, Font=Enum.Font.GothamBold, TextSize=11, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=426, Parent=btn})

        btn.Activated:Connect(function()
            switchTab(pageName)
            for _,ch in pairs(Sidebar:GetChildren()) do
                if ch:IsA("TextButton") then
                    local isThisRed = ch:FindFirstChild("BUGICON")
                    ch.BackgroundColor3 = isThisRed and Color3.fromRGB(250,240,240) or COLOR.White
                    for _,c in pairs(ch:GetChildren()) do
                        if c:IsA("ImageLabel") then
                            c.ImageColor3 = isThisRed and COLOR.Error or COLOR.TextDim
                        end
                        if c:IsA("TextLabel") then
                            c.TextColor3 = isThisRed and COLOR.Error or COLOR.TextDim
                        end
                    end
                end
            end
            btn.BackgroundColor3 = isRed and Color3.fromRGB(240,220,220) or COLOR.BG2
            icon.ImageColor3 = isRed and COLOR.Error or COLOR.Text
            lbl.TextColor3 = isRed and COLOR.Error or COLOR.Text
        end)
        if activeTab==nil then
            switchTab(pageName)
            btn.BackgroundColor3 = isRed and Color3.fromRGB(240,220,220) or COLOR.BG2
            icon.ImageColor3 = isRed and COLOR.Error or COLOR.Text
            lbl.TextColor3 = isRed and COLOR.Error or COLOR.Text
        end
        return btn
    end

    makeNavBtn("HOME", ICON_HOME, 1, "Home", false)
    makeNavBtn("CONFIG", ICON_CONFIG, 2, "Config", false)
    makeNavBtn("SETTINGS", ICON_SETTINGS, 3, "Settings", false)
    makeNavBtn("EXPLOITER", ICON_EXPLOIT, 4, "Exploit", false)
    local BUGTAB = makeNavBtn("REPORT", ICON_BUG, 5, "BugReport", true)
    new("StringValue", {Name="BUGICON", Parent=BUGTAB})

    local function makePremiumBtn(parent, text)
        local btn = new("TextButton", {Size=UDim2.new(1,0,0,35), BackgroundColor3=COLOR.White, Text="", BorderSizePixel=0, ZIndex=435, Parent=parent})
        corner(btn, 6); addBorder(btn, COLOR.Line, 1.5)
        local lbl = new("TextLabel", {Size=UDim2.new(1,-20,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1, Text=text, TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=436, Parent=btn})
        btn.MouseEnter:Connect(function() pcall(function() tween(btn, {BackgroundColor3=COLOR.BG2}, 0.15):Play() end) end)
        btn.MouseLeave:Connect(function() pcall(function() tween(btn, {BackgroundColor3=COLOR.White}, 0.15):Play() end) end)
        return btn, lbl
    end

    local layoutCounter = 0
    local function createAccordion(parent, title, isOpenDefault)
        layoutCounter = layoutCounter + 1
        local container = new("Frame", {Size=UDim2.new(1,0,0,0), AutomaticSize=Enum.AutomaticSize.Y, BackgroundTransparency=1, LayoutOrder=layoutCounter, ZIndex=440, Parent=parent})
        new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,8), Parent=container})
        local h = new("TextButton", {Size=UDim2.new(1,0,0,35), BackgroundColor3=COLOR.White, Text="", LayoutOrder=1, ZIndex=441, Parent=container})
        corner(h, 6); addBorder(h, COLOR.Line, 1.5)
        local lbl = new("TextLabel", {Size=UDim2.new(1,-30,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1, Text=title, TextColor3=COLOR.Text, Font=Enum.Font.GothamBlack, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=442, Parent=h})
        local chev = new("TextLabel", {Size=UDim2.new(0,20,0,20), Position=UDim2.new(1,-25,0.5,-10), BackgroundTransparency=1, Text=">", TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=14, Rotation=isOpenDefault and 90 or 0, ZIndex=442, Parent=h})
        local wrapper = new("Frame", {Size=UDim2.new(1,0,0,0), AutomaticSize=Enum.AutomaticSize.Y, BackgroundTransparency=1, Visible=isOpenDefault, LayoutOrder=2, ZIndex=440, Parent=container})
        local content = new("Frame", {Size=UDim2.new(1,0,0,0), AutomaticSize=Enum.AutomaticSize.Y, BackgroundTransparency=1, LayoutOrder=1, ZIndex=440, Parent=wrapper})
        new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,6), Parent=content})
        new("UIPadding", {PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4), Parent=content})
        local open = isOpenDefault
        h.Activated:Connect(function()
            open = not open
            tween(chev, {Rotation=open and 90 or 0}, 0.2):Play()
            wrapper.Visible = open
        end)
        return content
    end

    -- ═══════════════════════════════════════════════════════════════
    -- HOME PAGE
    -- ═══════════════════════════════════════════════════════════════
    local FarmContent = createAccordion(HomePage, "AUTOMATIC", true)
    local FarmRow = new("Frame", {Size=UDim2.new(1,0,0,45), BackgroundColor3=COLOR.White, LayoutOrder=1, ZIndex=443, Parent=FarmContent})
    corner(FarmRow, 6); addBorder(FarmRow, COLOR.Line, 1.5)
    new("TextLabel", {Size=UDim2.new(0.65,0,1,0), Position=UDim2.new(0,12,0,0), BackgroundTransparency=1, Text="AUTO FARM", TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=444, Parent=FarmRow})
    local SwitchBg = new("Frame", {Size=UDim2.new(0,50,0,24), Position=UDim2.new(1,-62,0.5,-12), BackgroundColor3=COLOR.Black, ZIndex=444, Parent=FarmRow})
    corner(SwitchBg, 12); addBorder(SwitchBg, COLOR.Line, 1)
    local SwitchBtn = new("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="", ZIndex=445, Parent=SwitchBg})
    local SwitchKnob = new("Frame", {Size=UDim2.new(0,18,0,18), Position=UDim2.new(0,3,0.5,-9), BackgroundColor3=COLOR.White, ZIndex=446, Parent=SwitchBg})
    corner(SwitchKnob, 9)

    local DelayRow = new("Frame", {Size=UDim2.new(1,0,0,35), BackgroundColor3=COLOR.White, LayoutOrder=2, ZIndex=443, Parent=FarmContent})
    corner(DelayRow, 6); addBorder(DelayRow, COLOR.Line, 1.5)
    new("TextLabel", {Size=UDim2.new(0.42,0,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1, Text="Delay (s):", TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=11, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=444, Parent=DelayRow})
    local DelayBox = new("TextBox", {Size=UDim2.new(0.52,0,1,-8), Position=UDim2.new(0.44,0,0,4), BackgroundColor3=COLOR.BG, Text=tostring(userConfig.farmDelay), TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=12, BorderSizePixel=0, ZIndex=444, Parent=DelayRow})
    corner(DelayBox, 4); addBorder(DelayBox, COLOR.LineSoft, 1)

    local ProgRow = new("Frame", {Size=UDim2.new(1,0,0,35), BackgroundColor3=COLOR.White, LayoutOrder=3, ZIndex=443, Parent=FarmContent})
    corner(ProgRow, 6); addBorder(ProgRow, COLOR.Line, 1.5)
    new("TextLabel", {Size=UDim2.new(0.6,0,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1, Text="Cargo:", TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=11, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=444, Parent=ProgRow})
    local ProgLabel = new("TextLabel", {Size=UDim2.new(0.35,0,1,0), Position=UDim2.new(0.6,0,0,0), BackgroundTransparency=1, Text="0 / 0", TextColor3=COLOR.Success, Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Right, ZIndex=444, Parent=ProgRow})

    new("TextLabel", {Size=UDim2.new(1,0,0,20), BackgroundTransparency=1, Text="TRUCK SUPPORT", TextColor3=COLOR.Text, Font=Enum.Font.GothamBlack, TextSize=11, TextXAlignment=Enum.TextXAlignment.Left, LayoutOrder=4, ZIndex=443, Parent=FarmContent})

    local SupportGrid = new("ScrollingFrame", {Size=UDim2.new(1,0,0,200), BackgroundColor3=COLOR.White, BackgroundTransparency=0.3, ScrollBarThickness=2, ScrollBarImageColor3=COLOR.Line, LayoutOrder=5, ZIndex=443, Parent=FarmContent})
    corner(SupportGrid, 6); addBorder(SupportGrid, COLOR.Line, 1.5)
    new("UIPadding", {PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6), PaddingLeft=UDim.new(0,6), PaddingRight=UDim.new(0,6), Parent=SupportGrid})
    new("UIGridLayout", {CellSize=UDim2.new(0,85,0,100), CellPadding=UDim2.new(0,6,0,6), Parent=SupportGrid})

    local function renderSupportGrid()
        for _,c in pairs(SupportGrid:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        local allowed = FARM_METHODS[userConfig.farmMethod or "Pakan Ternak"] or {}
        local ok,tData = pcall(loadTruckData)
        if not ok or type(tData)~="table" then tData = {} end
        for _,allowedName in ipairs(allowed) do
            local tInfo
            for _,t in ipairs(tData) do if truckNameMatches(t.name, allowedName) then tInfo = t; break end end
            if not tInfo then tInfo = {name=allowedName, price=0, photo=nil} end
            local isSel = userConfig.autoFarmTruck == tInfo.name or (userConfig.autoFarmTruck and truckNameMatches(tInfo.name, userConfig.autoFarmTruck))
            local bg = isSel and COLOR.Black or COLOR.White
            local txtCol = isSel and COLOR.White or COLOR.Text
            local card = new("Frame", {Size=UDim2.new(0,85,0,100), BackgroundColor3=bg, ZIndex=444, Parent=SupportGrid})
            corner(card, 6); addBorder(card, COLOR.Line, 1.5)
            local imgId = tInfo.photo and ("rbxassetid://"..tostring(tInfo.photo)) or IMG_LOGO
            new("ImageLabel", {Size=UDim2.new(1,-6,0,55), Position=UDim2.new(0,3,0,3), BackgroundColor3=COLOR.White, Image=imgId, ScaleType=Enum.ScaleType.Fit, ZIndex=445, Parent=card})
            new("TextLabel", {Size=UDim2.new(1,0,0,15), Position=UDim2.new(0,0,0,60), BackgroundColor3=isSel and COLOR.Black or COLOR.White, BackgroundTransparency=0.3, Text=tInfo.name, TextColor3=txtCol, Font=Enum.Font.GothamBold, TextSize=9, TextTruncate=Enum.TextTruncate.AtEnd, ZIndex=445, Parent=card})
            
            -- Teks tidak hilang lagi saat di-klik
            local selText = isSel and "ACTIVE" or "SELECT"
            local selBtn = new("TextButton", {Size=UDim2.new(1,-6,0,18), Position=UDim2.new(0,3,1,-20), BackgroundColor3=isSel and COLOR.White or COLOR.BG2, Text=selText, TextColor3=isSel and COLOR.Black or COLOR.Text, Font=Enum.Font.GothamBold, TextSize=9, ZIndex=446, Parent=card})
            corner(selBtn, 3); addBorder(selBtn, COLOR.Line, 1)
            
            selBtn.Activated:Connect(function()
                userConfig.autoFarmTruck = tInfo.name
                markSaveDirty()
                renderSupportGrid()
            end)
        end
    end

    local RS = game:GetService("ReplicatedStorage")
    local pU = RS:FindFirstChild("CargoProgressUpdate")
    if pU then
        pU.OnClientEvent:Connect(function(item, current, max)
            pcall(function() currentCargo = current; maxCargo = max; ProgLabel.Text = current.." / "..max end)
        end)
    end

    local PosContent = createAccordion(HomePage, "SAVE POSITION", false)
    local SaveBtn, SaveLbl = makePremiumBtn(PosContent, "[Save] Position to New Slot"); SaveBtn.LayoutOrder = 1
    local FindBtn, FindLbl = makePremiumBtn(PosContent, "[Find] Nearest Target"); FindBtn.LayoutOrder = 2

    local PositionsList = new("ScrollingFrame", {Size=UDim2.new(1,0,0,220), BackgroundColor3=COLOR.White, BackgroundTransparency=0.3, ScrollBarThickness=2, ScrollBarImageColor3=COLOR.Line, LayoutOrder=3, ZIndex=443, Parent=PosContent})
    corner(PositionsList, 6); addBorder(PositionsList, COLOR.Line, 1.5)
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,6), Parent=PositionsList})
    new("UIPadding", {PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6), PaddingLeft=UDim.new(0,6), PaddingRight=UDim.new(0,6), Parent=PositionsList})

    local refreshPosList
    local function buildSlotRow(posData, index)
        if type(posData)~="table" or typeof(posData.pos)~="Vector3" then return end
        local row = new("Frame", {Size=UDim2.new(1,0,0,45), BackgroundColor3=COLOR.BG2, LayoutOrder=index, ZIndex=444, Parent=PositionsList})
        corner(row, 4); addBorder(row, COLOR.Line, 1)
        new("TextLabel", {Size=UDim2.new(1,-10,0,15), Position=UDim2.new(0,5,0,5), BackgroundTransparency=1, Text=string.format("%s X:%d Y:%d Z:%d", posData.name or "Slot", math.floor(posData.pos.X), math.floor(posData.pos.Y), math.floor(posData.pos.Z)), TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=9, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=445, Parent=row})
        local tpBtn = new("TextButton", {Size=UDim2.new(0.4,-4,0,18), Position=UDim2.new(0,4,0,22), BackgroundColor3=COLOR.Black, Text="TP", TextColor3=COLOR.White, Font=Enum.Font.GothamBold, TextSize=9, ZIndex=445, Parent=row})
        corner(tpBtn, 3); addBorder(tpBtn, COLOR.Line, 1)
        local delBtn = new("TextButton", {Size=UDim2.new(0.2,-4,0,18), Position=UDim2.new(0.8,0,0,22), BackgroundColor3=COLOR.White, Text="Delete", TextColor3=COLOR.Error, Font=Enum.Font.GothamBold, TextSize=9, ZIndex=445, Parent=row})
        corner(delBtn, 3); addBorder(delBtn, COLOR.Error, 1)
        tpBtn.Activated:Connect(function() teleportCarToPos(posData.pos) end)
        delBtn.Activated:Connect(function()
            for i,p in ipairs(savedPositions) do if p==posData then table.remove(savedPositions,i); break end end
            for i,p in ipairs(savedPositions) do p.name = "Slot "..i end
            slotCounter = #savedPositions
            markSaveDirty(); refreshPosList()
        end)
    end
    refreshPosList = function()
        for _,c in pairs(PositionsList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
        for i,pd in ipairs(savedPositions) do buildSlotRow(pd, i) end
    end
    task.spawn(refreshPosList)

    -- ═══════════════════════════════════════════════════════════════
    -- CONFIG PAGE
    -- ═══════════════════════════════════════════════════════════════
    new("TextLabel", {Size=UDim2.new(1,0,0,25), BackgroundTransparency=1, Text="FARM CONFIG", TextColor3=COLOR.Text, Font=Enum.Font.GothamBlack, TextSize=14, TextXAlignment=Enum.TextXAlignment.Left, LayoutOrder=1, ZIndex=431, Parent=ConfigPage})

    local MethRow = new("Frame", {Size=UDim2.new(1,0,0,45), BackgroundColor3=COLOR.White, LayoutOrder=2, ZIndex=431, Parent=ConfigPage})
    corner(MethRow, 6); addBorder(MethRow, COLOR.Line, 1.5)
    new("TextLabel", {Size=UDim2.new(1,-140,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1, Text="Selected Method", TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=432, Parent=MethRow})
    local MethBtn = new("TextButton", {Size=UDim2.new(0,130,0,32), Position=UDim2.new(1,-140,0.5,-16), BackgroundColor3=COLOR.BG, Text=userConfig.farmMethod, TextColor3=COLOR.Black, Font=Enum.Font.GothamBold, TextSize=11, ZIndex=432, Parent=MethRow})
    corner(MethBtn, 4); addBorder(MethBtn, COLOR.Line, 1)

    local TravRow = new("Frame", {Size=UDim2.new(1,0,0,45), BackgroundColor3=COLOR.White, LayoutOrder=3, ZIndex=431, Parent=ConfigPage})
    corner(TravRow, 6); addBorder(TravRow, COLOR.Line, 1.5)
    new("TextLabel", {Size=UDim2.new(1,-140,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1, Text="Travel Method", TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=432, Parent=TravRow})
    local TravBtn = new("TextButton", {Size=UDim2.new(0,130,0,32), Position=UDim2.new(1,-140,0.5,-16), BackgroundColor3=COLOR.BG, Text=userConfig.travelMethod, TextColor3=COLOR.Black, Font=Enum.Font.GothamBold, TextSize=11, ZIndex=432, Parent=TravRow})
    corner(TravBtn, 4); addBorder(TravBtn, COLOR.Line, 1)

    local DropFrame = new("Frame", {Size=UDim2.new(1,0,0,0), BackgroundColor3=COLOR.BG2, ClipsDescendants=true, Visible=false, LayoutOrder=4, ZIndex=432, Parent=ConfigPage})
    corner(DropFrame, 6); addBorder(DropFrame, COLOR.Line, 1.5)
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,4), Parent=DropFrame})
    new("UIPadding", {PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6), PaddingLeft=UDim.new(0,6), PaddingRight=UDim.new(0,6), Parent=DropFrame})

    local isDropOpen = false
    MethBtn.Activated:Connect(function()
        isDropOpen = not isDropOpen
        if isDropOpen then
            DropFrame.Visible = true; DropFrame.Size = UDim2.new(1,0,0,0)
            tween(DropFrame, {Size=UDim2.new(1,0,0,290)}, 0.3):Play()
        else
            tween(DropFrame, {Size=UDim2.new(1,0,0,0)}, 0.3):Play()
            task.wait(0.3); DropFrame.Visible = false
        end
    end)

    local travDrop = new("Frame", {Size=UDim2.new(1,0,0,0), BackgroundColor3=COLOR.BG2, ClipsDescendants=true, Visible=false, LayoutOrder=5, ZIndex=432, Parent=ConfigPage})
    corner(travDrop, 6); addBorder(travDrop, COLOR.Line, 1.5)
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,4), Parent=travDrop})
    new("UIPadding", {PaddingTop=UDim.new(0,6), PaddingBottom=UDim.new(0,6), PaddingLeft=UDim.new(0,6), PaddingRight=UDim.new(0,6), Parent=travDrop})

    local isTravOpen = false
    TravBtn.Activated:Connect(function()
        isTravOpen = not isTravOpen
        if isTravOpen then
            travDrop.Visible = true; travDrop.Size = UDim2.new(1,0,0,0)
            tween(travDrop, {Size=UDim2.new(1,0,0,100)}, 0.3):Play()
        else
            tween(travDrop, {Size=UDim2.new(1,0,0,0)}, 0.3):Play()
            task.wait(0.3); travDrop.Visible = false
        end
    end)

    for _, mName in ipairs(METHOD_ORDER) do
        local locked = not UNLOCKED_METHODS[mName]
        local price = METHOD_PRICES[mName] or "?"
        local disp = mName .. "  (" .. price .. ")" .. (locked and "  [LOCK]" or "")
        local b = new("TextButton", {Size=UDim2.new(1,0,0,32), BackgroundColor3=locked and COLOR.BG or COLOR.White, Text=disp, TextColor3=locked and COLOR.TextDim or COLOR.Text, Font=Enum.Font.GothamBold, TextSize=11, Active=not locked, ZIndex=433, Parent=DropFrame})
        corner(b, 4); addBorder(b, locked and COLOR.LineSoft or COLOR.Line, 1)
        b.Activated:Connect(function()
            if locked then return end
            userConfig.farmMethod = mName
            MethBtn.Text = mName
            userConfig.autoFarmTruck = nil
            markSaveDirty(); renderSupportGrid()
            isDropOpen = false
            tween(DropFrame, {Size=UDim2.new(1,0,0,0)}, 0.3):Play(); task.wait(0.3); DropFrame.Visible = false
        end)
    end

    for _,m in ipairs(TRAVEL_METHODS) do
        local b = new("TextButton", {Size=UDim2.new(1,0,0,28), BackgroundColor3=COLOR.White, Text=m, TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=11, ZIndex=433, Parent=travDrop})
        corner(b, 4); addBorder(b, COLOR.Line, 1)
        b.Activated:Connect(function()
            userConfig.travelMethod = m; TravBtn.Text = m; markSaveDirty()
            isTravOpen = false
            tween(travDrop, {Size=UDim2.new(1,0,0,0)}, 0.3):Play(); task.wait(0.3); travDrop.Visible = false
        end)
    end

    local SpawnToggleBtn, SpawnToggleLbl = makePremiumBtn(ConfigPage, "[Spawn] Truck & Trailer Menu"); SpawnToggleBtn.LayoutOrder = 6
    local SpawnFrame = new("Frame", {Size=UDim2.new(1,0,0,0), AutomaticSize=Enum.AutomaticSize.Y, BackgroundTransparency=1, LayoutOrder=7, ZIndex=440, Parent=ConfigPage})
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,6), Parent=SpawnFrame})
    local TruckCatBtn = makePremiumBtn(SpawnFrame, "Spawn Truck")
    local TrailerCatBtn = makePremiumBtn(SpawnFrame, "Spawn Trailer")
    SpawnFrame.Visible = false
    SpawnToggleBtn.Activated:Connect(function() SpawnFrame.Visible = not SpawnFrame.Visible end)

    local SpawnListModal = new("Frame", {Size=UDim2.new(0,300,0,400), Position=UDim2.new(0.5,-150,0.5,-200), BackgroundColor3=COLOR.BG, Visible=false, ZIndex=1002, Parent=ScreenGui})
    corner(SpawnListModal, 12); addBorder(SpawnListModal, COLOR.Line, 2)
    local SpawnTitle = new("TextLabel", {Size=UDim2.new(1,0,0,40), BackgroundTransparency=1, Text="", TextColor3=COLOR.Text, Font=Enum.Font.GothamBlack, TextSize=16, ZIndex=1003, Parent=SpawnListModal})
    local SpawnList = new("ScrollingFrame", {Size=UDim2.new(1,-20,1,-60), Position=UDim2.new(0,10,0,50), BackgroundTransparency=1, ScrollBarThickness=3, ScrollBarImageColor3=COLOR.Line, ZIndex=1003, Parent=SpawnListModal})
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,6), Parent=SpawnList})

    local function popSpawn(filterType)
        for _,c in pairs(SpawnList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        SpawnTitle.Text = (filterType=="TRUCK" and "SELECT TRUCK" or "SELECT TRAILER")
        local ok,tData = pcall(loadTruckData)
        if not ok or type(tData)~="table" then return end
        for i,truck in ipairs(tData) do
            local nl = string.lower(truck.name)
            local match = false
            if filterType=="TRUCK" then match = not (nl:find("trailer") or nl:find("semi"))
            elseif filterType=="TRAILER" then match = (nl=="logging trailer" or nl=="semi trailer" or nl=="trailer lowboy") end
            if match then
                local b = new("TextButton", {Size=UDim2.new(1,0,0,30), BackgroundColor3=COLOR.White, Text=truck.name, TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=12, LayoutOrder=i, ZIndex=1004, Parent=SpawnList})
                corner(b, 4); addBorder(b, COLOR.Line, 1)
                b.Activated:Connect(function()
                    spawnTruckByName(truck.name)
                    b.Text = "Spawned!"; b.TextColor3 = COLOR.Success
                    task.wait(1); SpawnListModal.Visible = false
                end)
            end
        end
    end
    bind(TruckCatBtn.Activated, function() popSpawn("TRUCK"); SpawnListModal.Visible = true end)
    bind(TrailerCatBtn.Activated, function() popSpawn("TRAILER"); SpawnListModal.Visible = true end)

    -- ═══════════════════════════════════════════════════════════════
    -- SETTINGS PAGE
    -- ═══════════════════════════════════════════════════════════════
    new("TextLabel", {Size=UDim2.new(1,0,0,25), BackgroundTransparency=1, Text="SETTINGS", TextColor3=COLOR.Text, Font=Enum.Font.GothamBlack, TextSize=14, TextXAlignment=Enum.TextXAlignment.Left, LayoutOrder=1, ZIndex=431, Parent=SettingsPage})

    local ProfFrame = new("Frame", {Size=UDim2.new(1,0,0,80), BackgroundColor3=COLOR.White, LayoutOrder=2, ZIndex=431, Parent=SettingsPage})
    corner(ProfFrame, 6); addBorder(ProfFrame, COLOR.Line, 1.5)
    local thumbType = Enum.ThumbnailType.HeadShot
    local thumbSize = Enum.ThumbnailSize.Size150x150
    local thumb, _ = Players:GetUserThumbnailAsync(LocalPlayer.UserId, thumbType, thumbSize)
    local ProfPic = new("ImageLabel", {Size=UDim2.new(0,60,0,60), Position=UDim2.new(0,10,0.5,-30), BackgroundColor3=COLOR.White, Image=thumb, ZIndex=432, Parent=ProfFrame})
    corner(ProfPic, 30); addBorder(ProfPic, COLOR.Line, 1.5)
    new("TextLabel", {Size=UDim2.new(1,-90,0,20), Position=UDim2.new(0,80,0,15), BackgroundTransparency=1, Text=LocalPlayer.DisplayName, TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=14, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=432, Parent=ProfFrame})
    new("TextLabel", {Size=UDim2.new(1,-90,0,20), Position=UDim2.new(0,80,0,35), BackgroundTransparency=1, Text="@"..LocalPlayer.Name, TextColor3=COLOR.TextDim, Font=Enum.Font.Gotham, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=432, Parent=ProfFrame})

    local KeyRow = new("Frame", {Size=UDim2.new(1,0,0,45), BackgroundColor3=COLOR.White, LayoutOrder=3, ZIndex=431, Parent=SettingsPage})
    corner(KeyRow, 6); addBorder(KeyRow, COLOR.Line, 1.5)
    new("TextLabel", {Size=UDim2.new(1,-140,1,0), Position=UDim2.new(0,10,0,0), BackgroundTransparency=1, Text="UI Keybind (PC)", TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=432, Parent=KeyRow})
    local KeyBtn = new("TextButton", {Size=UDim2.new(0,130,0,32), Position=UDim2.new(1,-140,0.5,-16), BackgroundColor3=COLOR.BG, Text=userConfig.uiKeybind, TextColor3=COLOR.Black, Font=Enum.Font.GothamBold, TextSize=11, ZIndex=432, Parent=KeyRow})
    corner(KeyBtn, 4); addBorder(KeyBtn, COLOR.Line, 1)
    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        KeyBtn.Text = "Mobile"; KeyBtn.Active = false
    else
        KeyBtn.Activated:Connect(function()
            KeyBtn.Text = "Press Key..."
            local conn
            conn = UserInputService.InputBegan:Connect(function(inp, gp)
                if gp then return end
                if inp.UserInputType==Enum.UserInputType.Keyboard then
                    userConfig.uiKeybind = inp.KeyCode.Name
                    KeyBtn.Text = inp.KeyCode.Name
                    markSaveDirty(); conn:Disconnect()
                end
            end)
        end)
    end

    local SaveCfgBtn = makePremiumBtn(SettingsPage, "[Save] Project Config"); SaveCfgBtn.LayoutOrder = 4
    local LoadCfgBtn = makePremiumBtn(SettingsPage, "[Load] Project Config"); LoadCfgBtn.LayoutOrder = 5
    local ResetUIBtn, ResetUILbl = makePremiumBtn(SettingsPage, "[UI] Reset Position"); ResetUIBtn.LayoutOrder = 6
    bind(ResetUIBtn.Activated, function()
        MainWrapper.Position = UDim2.new(0.5,0,0.5,0)
        userConfig.guiX = 0; userConfig.guiY = 0; markSaveDirty()
        ResetUILbl.Text = "UI Reset!"
        task.wait(1.5)
        ResetUILbl.Text = "[UI] Reset Position"
    end)

    local function makeSettingToggle(parent, text, order, default, callback)
        local row = new("Frame", {Size=UDim2.new(1,0,0,40), BackgroundColor3=COLOR.White, LayoutOrder=order, ZIndex=443, Parent=parent})
        corner(row, 6); addBorder(row, COLOR.Line, 1.5)
        new("TextLabel", {Size=UDim2.new(0.65,0,1,0), Position=UDim2.new(0,12,0,0), BackgroundTransparency=1, Text=text, TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=444, Parent=row})
        local bg = new("Frame", {Size=UDim2.new(0,50,0,24), Position=UDim2.new(1,-62,0.5,-12), BackgroundColor3=default and COLOR.White or COLOR.Black, ZIndex=444, Parent=row})
        corner(bg, 12); addBorder(bg, COLOR.Line, 1)
        local btn = new("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="", ZIndex=445, Parent=bg})
        local knob = new("Frame", {Size=UDim2.new(0,18,0,18), Position=default and UDim2.new(1,-21,0.5,-9) or UDim2.new(0,3,0.5,-9), BackgroundColor3=default and COLOR.Black or COLOR.White, ZIndex=446, Parent=bg})
        corner(knob, 9)
        local on = default
        local function upd(st)
            on = st
            if st then
                tween(bg, {BackgroundColor3=COLOR.White}, 0.2):Play()
                tween(knob, {BackgroundColor3=COLOR.Black, Position=UDim2.new(1,-21,0.5,-9)}, 0.2):Play()
            else
                tween(bg, {BackgroundColor3=COLOR.Black}, 0.2):Play()
                tween(knob, {BackgroundColor3=COLOR.White, Position=UDim2.new(0,3,0.5,-9)}, 0.2):Play()
            end
        end
        btn.Activated:Connect(function() upd(not on); callback(on) end)
    end
    makeSettingToggle(SettingsPage, "Auto Rejoin", 7, userConfig.autoRejoin, function(s) userConfig.autoRejoin = s; markSaveDirty() end)
    makeSettingToggle(SettingsPage, "Auto Execute", 8, userConfig.autoExecute, function(s) userConfig.autoExecute = s; markSaveDirty() end)
    makeSettingToggle(SettingsPage, "Anti AFK", 9, userConfig.antiAfk, function(s) userConfig.antiAfk = s; markSaveDirty() end)

    -- ═══════════════════════════════════════════════════════════════
    -- EXPLOIT PAGE
    -- ═══════════════════════════════════════════════════════════════
    new("TextLabel", {Size=UDim2.new(1,0,0,25), BackgroundTransparency=1, Text="EXPLOITER", TextColor3=COLOR.Text, Font=Enum.Font.GothamBlack, TextSize=14, TextXAlignment=Enum.TextXAlignment.Left, LayoutOrder=1, ZIndex=431, Parent=ExploitPage})

    local function makeToggleRow(parent, text, order, cb)
        local row = new("Frame", {Size=UDim2.new(1,0,0,45), BackgroundColor3=COLOR.White, LayoutOrder=order, ZIndex=443, Parent=parent})
        corner(row, 6); addBorder(row, COLOR.Line, 1.5)
        new("TextLabel", {Size=UDim2.new(0.65,0,1,0), Position=UDim2.new(0,12,0,0), BackgroundTransparency=1, Text=text, TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=444, Parent=row})
        local bg = new("Frame", {Size=UDim2.new(0,50,0,24), Position=UDim2.new(1,-62,0.5,-12), BackgroundColor3=COLOR.Black, ZIndex=444, Parent=row})
        corner(bg, 12); addBorder(bg, COLOR.Line, 1)
        local btn = new("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text="", ZIndex=445, Parent=bg})
        local knob = new("Frame", {Size=UDim2.new(0,18,0,18), Position=UDim2.new(0,3,0.5,-9), BackgroundColor3=COLOR.White, ZIndex=446, Parent=bg})
        corner(knob, 9)
        local on = false
        local function upd(st)
            on = st
            if st then
                tween(bg, {BackgroundColor3=COLOR.White}, 0.2):Play()
                tween(knob, {BackgroundColor3=COLOR.Black, Position=UDim2.new(1,-21,0.5,-9)}, 0.2):Play()
            else
                tween(bg, {BackgroundColor3=COLOR.Black}, 0.2):Play()
                tween(knob, {BackgroundColor3=COLOR.White, Position=UDim2.new(0,3,0.5,-9)}, 0.2):Play()
            end
        end
        btn.Activated:Connect(function() upd(not on); cb(on) end)
    end

    local function makeSliderRow(parent, text, order, mn, mx, cur, cb)
        local row = new("Frame", {Size=UDim2.new(1,0,0,65), BackgroundColor3=COLOR.White, LayoutOrder=order, ZIndex=443, Parent=parent})
        corner(row, 6); addBorder(row, COLOR.Line, 1.5)
        new("TextLabel", {Size=UDim2.new(1,-50,0,20), Position=UDim2.new(0,12,0,5), BackgroundTransparency=1, Text=text, TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=444, Parent=row})
        local valLbl = new("TextLabel", {Size=UDim2.new(0,40,0,20), Position=UDim2.new(1,-45,0,5), BackgroundTransparency=1, Text=tostring(cur), TextColor3=COLOR.Success, Font=Enum.Font.GothamBold, TextSize=12, TextXAlignment=Enum.TextXAlignment.Right, ZIndex=444, Parent=row})
        local barBg = new("Frame", {Size=UDim2.new(1,-20,0,14), Position=UDim2.new(0,10,0,40), BackgroundColor3=COLOR.BG2, ZIndex=444, Parent=row})
        corner(barBg, 7); addBorder(barBg, COLOR.Line, 1)
        local pct = (cur-mn)/(mx-mn)
        local fill = new("Frame", {Size=UDim2.new(pct,0,1,0), BackgroundColor3=COLOR.Black, ZIndex=445, Parent=barBg})
        corner(fill, 7)
        local knob = new("Frame", {Size=UDim2.new(0,20,0,20), Position=UDim2.new(pct,0,0.5,-10), BackgroundColor3=COLOR.White, ZIndex=446, Parent=barBg})
        corner(knob, 10); addBorder(knob, COLOR.Line, 1.5)
        local dragging = false
        local function upd(input)
            local p = math.clamp((input.Position.X - barBg.AbsolutePosition.X) / barBg.AbsoluteSize.X, 0, 1)
            fill.Size = UDim2.new(p,0,1,0); knob.Position = UDim2.new(p,0,0.5,-10)
            local v = math.floor(mn + p*(mx-mn))
            valLbl.Text = tostring(v); cb(v)
        end
        bind(barBg.InputBegan, function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging = true; upd(i) end end)
        bind(UserInputService.InputChanged, function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then upd(i) end end)
        bind(UserInputService.InputEnded, function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging = false; markSaveDirty() end end)
    end

    makeToggleRow(ExploitPage, "Fly", 2, function() toggleFly() end)
    makeSliderRow(ExploitPage, "Fly Speed", 3, 10, 200, userConfig.flySpeed or 60, function(v) flySpeed = v; userConfig.flySpeed = v end)
    makeToggleRow(ExploitPage, "No Clip", 4, function() toggleNoClip() end)
    makeToggleRow(ExploitPage, "FPS Boost", 5, function(s) toggleFPSBoost(s) end)
    makeToggleRow(ExploitPage, "Full Bright", 6, function(s) toggleFullBright(s) end)
    makeToggleRow(ExploitPage, "Speed Boost", 7, function(s) speedEnabled = s end)
    makeSliderRow(ExploitPage, "WalkSpeed", 8, 16, 200, userConfig.walkSpeed or 16, function(v) userConfig.walkSpeed = v end)
    makeToggleRow(ExploitPage, "Jump Boost", 9, function(s) jumpEnabled = s end)
    makeSliderRow(ExploitPage, "JumpPower", 10, 50, 300, userConfig.jumpPower or 50, function(v) userConfig.jumpPower = v end)

    local TPPlayerBtn = makePremiumBtn(ExploitPage, "[TP] To Player"); TPPlayerBtn.LayoutOrder = 11

    local JoinFrame = new("Frame", {Size=UDim2.new(1,0,0,45), BackgroundColor3=COLOR.White, LayoutOrder=12, ZIndex=443, Parent=ExploitPage})
    corner(JoinFrame, 6); addBorder(JoinFrame, COLOR.Line, 1.5)
    new("TextLabel", {Size=UDim2.new(0.4,0,1,0), Position=UDim2.new(0,12,0,0), BackgroundTransparency=1, Text="[Join] Player", TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=444, Parent=JoinFrame})
    local JoinInput = new("TextBox", {Size=UDim2.new(0.4,0,1,-10), Position=UDim2.new(0.42,0,0,5), BackgroundColor3=COLOR.BG, PlaceholderText="Username...", PlaceholderColor3=COLOR.TextDim, TextColor3=COLOR.Text, Font=Enum.Font.Gotham, TextSize=12, ZIndex=445, Parent=JoinFrame})
    corner(JoinInput, 4); addBorder(JoinInput, COLOR.LineSoft, 1)
    local JoinBtn = new("TextButton", {Size=UDim2.new(0.15,0,1,-10), Position=UDim2.new(0.84,0,0,5), BackgroundColor3=COLOR.Black, Text="Go", TextColor3=COLOR.White, Font=Enum.Font.GothamBold, TextSize=12, ZIndex=445, Parent=JoinFrame})
    corner(JoinBtn, 4); addBorder(JoinBtn, COLOR.Line, 1)
    bind(JoinBtn.Activated, function()
        local tn = JoinInput.Text
        if tn~="" then
            local tgt
            for _,p in ipairs(Players:GetPlayers()) do if string.lower(p.Name):find(string.lower(tn)) then tgt = p; break end end
            if tgt then
                JoinBtn.Text = "..."
                pcall(function() TeleportService:TeleportToPlayerAsync(tgt.UserId) end)
                task.wait(2); JoinBtn.Text = "Go"
            else
                JoinBtn.Text = "X"; JoinBtn.BackgroundColor3 = COLOR.Error
                task.wait(1.5); JoinBtn.Text = "Go"; JoinBtn.BackgroundColor3 = COLOR.Black
            end
        end
    end)

    local PlrListModal = new("Frame", {Size=UDim2.new(0,300,0,400), Position=UDim2.new(0.5,-150,0.5,-200), BackgroundColor3=COLOR.BG, Visible=false, ZIndex=1002, Parent=ScreenGui})
    corner(PlrListModal, 12); addBorder(PlrListModal, COLOR.Line, 2)
    new("TextLabel", {Size=UDim2.new(1,0,0,40), BackgroundTransparency=1, Text="SELECT PLAYER", TextColor3=COLOR.Text, Font=Enum.Font.GothamBlack, TextSize=16, ZIndex=1003, Parent=PlrListModal})
    local PlrList = new("ScrollingFrame", {Size=UDim2.new(1,-20,1,-60), Position=UDim2.new(0,10,0,50), BackgroundTransparency=1, ScrollBarThickness=3, ScrollBarImageColor3=COLOR.Line, ZIndex=1003, Parent=PlrListModal})
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,6), Parent=PlrList})

    local function popPlayerList()
        for _,c in pairs(PlrList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LocalPlayer then
                local b = new("TextButton", {Size=UDim2.new(1,0,0,30), BackgroundColor3=COLOR.White, Text=p.Name, TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=12, ZIndex=1004, Parent=PlrList})
                corner(b, 4); addBorder(b, COLOR.Line, 1)
                b.Activated:Connect(function()
                    local char = p.Character
                    if char then
                        local hrp = char:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local vehicle = getDrivenVehicle()
                            if vehicle then teleportCarToPos(hrp.Position) else teleportPlayerToPos(hrp.Position) end
                            PlrListModal.Visible = false
                        end
                    end
                end)
            end
        end
    end
    bind(TPPlayerBtn.Activated, function() popPlayerList(); PlrListModal.Visible = true end)

    -- ═══════════════════════════════════════════════════════════════
    -- BUG REPORT PAGE
    -- ═══════════════════════════════════════════════════════════════
    new("TextLabel", {Size=UDim2.new(1,0,0,26), BackgroundTransparency=1, Text="BUG REPORT / FEEDBACK", TextColor3=COLOR.Text, Font=Enum.Font.GothamBlack, TextSize=15, TextXAlignment=Enum.TextXAlignment.Left, LayoutOrder=1, ZIndex=431, Parent=BugReportPage})
    new("TextLabel", {Size=UDim2.new(1,0,0,32), BackgroundTransparency=1, Text="Write your complaint / bug / suggestion below. All saved.", TextColor3=COLOR.Text, Font=Enum.Font.Gotham, TextSize=11, TextWrapped=true, TextXAlignment=Enum.TextXAlignment.Left, LayoutOrder=2, ZIndex=431, Parent=BugReportPage})

    local ChatScroll = new("ScrollingFrame", {
        Size=UDim2.new(1,0,0,200),
        BackgroundColor3=COLOR.White,
        BackgroundTransparency=0.1,
        BorderSizePixel=0,
        ScrollBarThickness=4,
        ScrollBarImageColor3=COLOR.Line,
        AutomaticCanvasSize=Enum.AutomaticSize.Y,
        CanvasSize=UDim2.new(0,0,0,0),
        LayoutOrder=3,
        ZIndex=432,
        Parent=BugReportPage,
    })
    corner(ChatScroll, 6); addBorder(ChatScroll, COLOR.Line, 1.5)
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,8), Parent=ChatScroll})
    new("UIPadding", {PaddingTop=UDim.new(0,8), PaddingBottom=UDim.new(0,8), PaddingLeft=UDim.new(0,8), PaddingRight=UDim.new(0,8), Parent=ChatScroll})

    local InputRow = new("Frame", {
        Size=UDim2.new(1,0,0,42),
        BackgroundColor3=COLOR.White,
        LayoutOrder=4,
        ZIndex=432,
        Parent=BugReportPage
    })
    corner(InputRow, 6); addBorder(InputRow, COLOR.Line, 1.5)

    local ChatInput = new("TextBox", {
        Size=UDim2.new(1,-85,1,-8),
        Position=UDim2.new(0,4,0,4),
        BackgroundColor3=COLOR.BG,
        PlaceholderText="Type a message...",
        PlaceholderColor3=COLOR.TextDim,
        Text="",
        TextColor3=COLOR.Text,
        Font=Enum.Font.Gotham,
        TextSize=12,
        TextXAlignment=Enum.TextXAlignment.Left,
        ClearTextOnFocus=false,
        ZIndex=433,
        Parent=InputRow
    })
    corner(ChatInput, 4); addBorder(ChatInput, COLOR.LineSoft, 1)
    new("UIPadding", {PaddingLeft=UDim.new(0,8), Parent=ChatInput})

    local SendChatBtn = new("TextButton", {
        Size=UDim2.new(0,75,1,-8),
        Position=UDim2.new(1,-79,0,4),
        BackgroundColor3=COLOR.Black,
        Text="SEND",
        TextColor3=COLOR.White,
        Font=Enum.Font.GothamBold,
        TextSize=11,
        ZIndex=433,
        Parent=InputRow
    })
    corner(SendChatBtn, 4); addBorder(SendChatBtn, COLOR.Line, 1)

    local function renderChat()
        for _,c in pairs(ChatScroll:GetChildren()) do
            if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
        end

        local msgs = userConfig.bugReports or {}
        if #msgs == 0 then
            new("TextLabel", {
                Size=UDim2.new(1,0,0,60),
                BackgroundTransparency=1,
                Text="No messages yet. Be the first!",
                TextColor3=COLOR.Text,
                Font=Enum.Font.GothamBold,
                TextSize=12,
                TextWrapped=true,
                LayoutOrder=1,
                ZIndex=433,
                Parent=ChatScroll
            })
            return
        end

        for i, msg in ipairs(msgs) do
            local row = new("Frame", {
                Size=UDim2.new(1,0,0,0),
                AutomaticSize=Enum.AutomaticSize.Y,
                BackgroundTransparency=1,
                LayoutOrder=i,
                ZIndex=433,
                Parent=ChatScroll
            })

            local avatar = new("ImageLabel", {
                Size=UDim2.new(0,36,0,36),
                Position=UDim2.new(0,0,0,4),
                BackgroundColor3=COLOR.BG2,
                Image="rbxasset://textures/ui/GuiImagePlaceholder.png",
                ZIndex=434,
                Parent=row
            })
            corner(avatar, 18); addBorder(avatar, COLOR.Line, 1.5)
            if msg.userId then
                task.spawn(function()
                    local ok, url = pcall(function()
                        return Players:GetUserThumbnailAsync(msg.userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                    end)
                    if ok and url then avatar.Image = url end
                end)
            end

            local bubble = new("Frame", {
                Size=UDim2.new(1,-44,0,0),
                AutomaticSize=Enum.AutomaticSize.Y,
                Position=UDim2.new(0,42,0,0),
                BackgroundColor3=COLOR.BG2,
                ZIndex=434,
                Parent=row
            })
            corner(bubble, 6); addBorder(bubble, COLOR.LineSoft, 1)
            new("UIPadding", {PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4), PaddingLeft=UDim.new(0,8), PaddingRight=UDim.new(0,8), Parent=bubble})
            new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,2), Parent=bubble})

            local nameStr = (msg.displayName or "Unknown") .. "  ·  " .. (msg.time or "--:--")
            new("TextLabel", {
                Size=UDim2.new(1,0,0,14),
                BackgroundTransparency=1,
                Text=nameStr,
                TextColor3=COLOR.TextDim,
                Font=Enum.Font.GothamBold,
                TextSize=10,
                TextXAlignment=Enum.TextXAlignment.Left,
                LayoutOrder=1,
                ZIndex=435,
                Parent=bubble
            })

            new("TextLabel", {
                Size=UDim2.new(1,0,0,0),
                AutomaticSize=Enum.AutomaticSize.Y,
                BackgroundTransparency=1,
                Text=msg.message or "",
                TextColor3=COLOR.Text,
                Font=Enum.Font.Gotham,
                TextSize=12,
                TextWrapped=true,
                TextXAlignment=Enum.TextXAlignment.Left,
                TextYAlignment=Enum.TextYAlignment.Top,
                LayoutOrder=2,
                ZIndex=435,
                Parent=bubble
            })
        end

        task.wait(0.1)
        ChatScroll.CanvasPosition = Vector2.new(0, math.max(0, ChatScroll.AbsoluteCanvasSize.Y - ChatScroll.AbsoluteSize.Y))
    end

    pageOpenHooks["BugReport"] = function() renderChat() end

    SendChatBtn.Activated:Connect(function()
        local txt = ChatInput.Text
        if txt == "" or #txt < 3 then return end

        if not userConfig.bugReports then userConfig.bugReports = {} end
        table.insert(userConfig.bugReports, {
            displayName = LocalPlayer.DisplayName,
            username = LocalPlayer.Name,
            userId = LocalPlayer.UserId,
            message = txt,
            time = os.date("%H:%M"),
            fullDate = os.date("%Y-%m-%d %H:%M:%S"),
        })

        ChatInput.Text = ""
        saveConfig(userConfig)
        renderChat()

        local fullText = "=== BSTS-ID LUXXYHUB - BUG REPORTS ===\n"
        for _, m in ipairs(userConfig.bugReports) do
            fullText = fullText .. string.format("[%s] %s (@%s):\n%s\n\n", m.fullDate or m.time, m.displayName or "?", m.username or "?", m.message)
        end
        if writefile then pcall(function() writefile("bstsid_bugreports.txt", fullText) end) end
        if setclipboard then pcall(function() setclipboard(fullText) end) end
    end)

    -- ═══════════════════════════════════════════════════════════════
    -- MODAL SAVE/LOAD CONFIG
    -- ═══════════════════════════════════════════════════════════════
    local SaveModal = new("Frame", {Size=UDim2.new(0,300,0,200), Position=UDim2.new(0.5,-150,0.5,-100), BackgroundColor3=COLOR.BG, Visible=false, ZIndex=1000, Parent=ScreenGui})
    corner(SaveModal, 12); addBorder(SaveModal, COLOR.Line, 2)
    new("TextLabel", {Size=UDim2.new(1,-20,0,50), Position=UDim2.new(0,10,0,20), BackgroundTransparency=1, Text="SURE TO SAVE\nTHIS PROJECT CONFIG??", TextColor3=COLOR.Text, Font=Enum.Font.GothamBlack, TextSize=14, TextWrapped=true, ZIndex=1001, Parent=SaveModal})
    local YesBtn = new("TextButton", {Size=UDim2.new(0,100,0,35), Position=UDim2.new(0,30,0,130), BackgroundColor3=COLOR.Black, Text="YES", TextColor3=COLOR.White, Font=Enum.Font.GothamBold, TextSize=14, ZIndex=1001, Parent=SaveModal})
    corner(YesBtn, 6); addBorder(YesBtn, COLOR.Line, 1)
    local NoBtn = new("TextButton", {Size=UDim2.new(0,100,0,35), Position=UDim2.new(1,-130,0,130), BackgroundColor3=COLOR.White, Text="NO", TextColor3=COLOR.Error, Font=Enum.Font.GothamBold, TextSize=14, ZIndex=1001, Parent=SaveModal})
    corner(NoBtn, 6); addBorder(NoBtn, COLOR.Error, 1)

    local SlotModal = new("Frame", {Size=UDim2.new(0,300,0,400), Position=UDim2.new(0.5,-150,0.5,-200), BackgroundColor3=COLOR.BG, Visible=false, ZIndex=1002, Parent=ScreenGui})
    corner(SlotModal, 12); addBorder(SlotModal, COLOR.Line, 2)
    new("TextLabel", {Size=UDim2.new(1,0,0,40), BackgroundTransparency=1, Text="SELECT PROJECT CONFIG", TextColor3=COLOR.Text, Font=Enum.Font.GothamBlack, TextSize=16, ZIndex=1003, Parent=SlotModal})
    local SlotList = new("ScrollingFrame", {Size=UDim2.new(1,-20,1,-60), Position=UDim2.new(0,10,0,50), BackgroundTransparency=1, ScrollBarThickness=3, ScrollBarImageColor3=COLOR.Line, ZIndex=1003, Parent=SlotModal})
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,6), Parent=SlotList})

    local LoadModal = new("Frame", {Size=UDim2.new(0,300,0,400), Position=UDim2.new(0.5,-150,0.5,-200), BackgroundColor3=COLOR.BG, Visible=false, ZIndex=1002, Parent=ScreenGui})
    corner(LoadModal, 12); addBorder(LoadModal, COLOR.Line, 2)
    new("TextLabel", {Size=UDim2.new(1,0,0,40), BackgroundTransparency=1, Text="SELECT CONFIG TO LOAD", TextColor3=COLOR.Text, Font=Enum.Font.GothamBlack, TextSize=16, ZIndex=1003, Parent=LoadModal})
    local LoadList = new("ScrollingFrame", {Size=UDim2.new(1,-20,1,-60), Position=UDim2.new(0,10,0,50), BackgroundTransparency=1, ScrollBarThickness=3, ScrollBarImageColor3=COLOR.Line, ZIndex=1003, Parent=LoadModal})
    new("UIListLayout", {SortOrder=Enum.SortOrder.LayoutOrder, Padding=UDim.new(0,6), Parent=LoadList})

    local function populateSlotList()
        for _,c in pairs(SlotList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for i=1,10 do
            local b = new("TextButton", {Size=UDim2.new(1,0,0,30), BackgroundColor3=COLOR.White, Text="Project "..i, TextColor3=COLOR.Text, Font=Enum.Font.GothamBold, TextSize=12, LayoutOrder=i, ZIndex=1004, Parent=SlotList})
            corner(b, 4); addBorder(b, COLOR.Line, 1)
            b.Activated:Connect(function()
                local fn = "bstsid_luxxyhub_project"..i..".json"
                local ok, enc = pcall(function() return HttpService:JSONEncode(userConfig) end)
                if ok and enc and writefile then
                    pcall(function() writefile(fn, enc) end)
                    b.Text = "Project "..i.." (Saved!)"; b.TextColor3 = COLOR.Success
                    task.wait(1.5); b.Text = "Project "..i; b.TextColor3 = COLOR.Text
                    SlotModal.Visible = false
                end
            end)
        end
    end

    local function populateLoadList()
        for _,c in pairs(LoadList:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        for i=1,10 do
            local fn = "bstsid_luxxyhub_project"..i..".json"
            local exists = isfile and isfile(fn)
            local b = new("TextButton", {Size=UDim2.new(1,0,0,30), BackgroundColor3=exists and COLOR.White or COLOR.BG2, Text="Project "..i..(exists and "" or " (Empty)"), TextColor3=exists and COLOR.Text or COLOR.TextDim, Font=Enum.Font.GothamBold, TextSize=12, LayoutOrder=i, ZIndex=1004, Parent=LoadList})
            corner(b, 4); addBorder(b, exists and COLOR.Line or COLOR.LineSoft, 1)
            if exists then
                b.Activated:Connect(function()
                    local okr, ct = pcall(function() return readfile(fn) end)
                    if okr and ct then
                        local okd, data = pcall(function() return HttpService:JSONDecode(ct) end)
                        if okd and type(data)=="table" then
                            for k,v in pairs(data) do userConfig[k] = v end
                            saveConfig(userConfig)
                            MethBtn.Text = userConfig.farmMethod
                            TravBtn.Text = userConfig.travelMethod
                            DelayBox.Text = tostring(userConfig.farmDelay)
                            renderSupportGrid()
                            b.Text = "Loaded!"; task.wait(1); LoadModal.Visible = false
                        end
                    end
                end)
            end
        end
    end

    bind(YesBtn.Activated, function() SaveModal.Visible = false; populateSlotList(); SlotModal.Visible = true end)
    bind(NoBtn.Activated, function() SaveModal.Visible = false end)
    bind(SaveCfgBtn.Activated, function() SaveModal.Visible = true end)
    bind(LoadCfgBtn.Activated, function() populateLoadList(); LoadModal.Visible = true end)

    -- ═══════════════════════════════════════════════════════════════
    -- HANDLERS
    -- ═══════════════════════════════════════════════════════════════
    bind(MinimizeBtn.Activated, function()
        isMinimized = not isMinimized
        if isMinimized then
            unminimizedPos = MainWrapper.Position
            MinimizeBtn.Text = "+"
            Sidebar.Visible = false; Content.Visible = false; Divider.Visible = false
            tween(MainWrapper, {Size=UDim2.new(0,guiW,0,50)}, 0.3):Play()
        else
            MinimizeBtn.Text = "-"
            Sidebar.Visible = true; Content.Visible = true; Divider.Visible = true
            tween(MainWrapper, {Size=origSize, Position=unminimizedPos}, 0.3):Play()
        end
    end)
    bind(CloseBtn.Activated, function()
        if _G.BSTS_LuxxyHub_Cleanup then pcall(_G.BSTS_LuxxyHub_Cleanup) end
        ScreenGui:Destroy()
    end)
    bind(DelayBox.FocusLost, function()
        local v = tonumber(DelayBox.Text)
        if v and v>=0 then userConfig.farmDelay = v; markSaveDirty()
        else DelayBox.Text = tostring(userConfig.farmDelay) end
    end)
    bind(SaveBtn.Activated, function()
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        slotCounter = slotCounter + 1
        table.insert(savedPositions, {name="Slot "..slotCounter, pos=hrp.Position})
        markSaveDirty(); refreshPosList()
    end)
    bind(FindBtn.Activated, function()
        targetVehicleRoot = findNearestCar()
    end)
    local farmActive = false
    bind(SwitchBtn.Activated, function()
        farmActive = not farmActive
        if farmActive then
            tween(SwitchBg, {BackgroundColor3=COLOR.White}, 0.2):Play()
            tween(SwitchKnob, {BackgroundColor3=COLOR.Black, Position=UDim2.new(1,-21,0.5,-9)}, 0.2):Play()
            startFarm()
        else
            tween(SwitchBg, {BackgroundColor3=COLOR.Black}, 0.2):Play()
            tween(SwitchKnob, {BackgroundColor3=COLOR.White, Position=UDim2.new(0,3,0.5,-9)}, 0.2):Play()
            stopFarm()
        end
    end)
    bind(LocalPlayer.Idled, function()
        if userConfig.antiAfk then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end
    end)

    -- ═══ INIT ═══
    task.spawn(renderSupportGrid)
    task.spawn(renderChat)

    print("[BSTS-ID] v5.3 Loaded!")
end

task.spawn(function()
    if not isBSTSGame() then print("[BSTS-ID] Map tidak sesuai: "..game.Name); return end
    print("[BSTS-ID] Loading v5.3...")
    LocalPlayer.CharacterAdded:Connect(function()
        task.wait(3)
        if userConfig.autoExecute then startCarTool() end
    end)
    startCarTool()
end)

task.spawn(function()
    while true do
        task.wait(10)
        if not game:IsLoaded() or not LocalPlayer.Parent then
            if userConfig.autoRejoin then pcall(function() TeleportService:Teleport(game.PlaceId) end) end
        end
    end
end)

print("[BSTS-ID - LuxxyHub] v5.3 Loaded!")
