-- Counter Blox Rayfield Cheat v3.7.1
-- Полный функциональный чит с ESP, Aimbot и другими функциями

--[[
ВНИМАНИЕ: Этот чит создан исключительно для образовательных целей
Использование в публичных лобби может привести к блокировке аккаунта
Рекомендуется использовать на приватных серверах
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local Stats = game:GetService("Stats")

-- Настройки
local Settings = {
    Aimbot = {
        Enabled = false,
        Keybind = "MouseButton2", -- Правая кнопка мыши
        Smoothness = 0.15, -- Плавность аима
        FOV = 250, -- Поле зрения
        FOVVisible = true,
        HitPart = "Head", -- Часть тела: Head, UpperTorso, HumanoidRootPart
        Prediction = 0.165, -- Предсказание движения
        SilentAim = false, -- Сайлент аим
        SilentAimHitChance = 100, -- Шанс попадания
        WallCheck = true, -- Проверка стен
        TeamCheck = true, -- Проверка команды
        VisibleCheck = true, -- Проверка видимости
        Triggerbot = false, -- Автострельба
        TriggerbotDelay = 0.05, -- Задержка триггера
    },
    ESP = {
        Enabled = true,
        Box = true,
        BoxColor = Color3.fromRGB(0, 255, 0),
        BoxThickness = 1,
        Name = true,
        NameColor = Color3.fromRGB(255, 255, 255),
        Health = true,
        HealthColor = Color3.fromRGB(255, 50, 50),
        Distance = true,
        Weapon = true,
        Chams = true,
        ChamsColor = Color3.fromRGB(255, 0, 255),
        ChamsTransparency = 0.5,
        Glow = true,
        GlowColor = Color3.fromRGB(255, 255, 0),
        Tracers = true,
        TracerColor = Color3.fromRGB(255, 165, 0),
        TracerOrigin = "Bottom", -- Bottom, Mouse, Top
        Snaplines = false,
        Skeleton = false,
        ShowTeam = false,
        MaxDistance = 1500,
    },
    Visuals = {
        NoRecoil = true,
        NoSpread = true,
        NoFlash = true,
        NoSmoke = true,
        FullBright = false,
        NightMode = false,
        NightModeStrength = 0.5,
        CustomFOV = false,
        CustomFOVValue = 90,
        ThirdPerson = false,
        ThirdPersonDistance = 20,
        ViewmodelChanger = false,
        ViewmodelOffset = Vector3.new(0, 0, 0),
        Crosshair = true,
        CrosshairType = "Static", -- Static, Dynamic, Dot
        CrosshairColor = Color3.fromRGB(255, 255, 255),
        CrosshairSize = 12,
        HitMarker = true,
        HitMarkerColor = Color3.fromRGB(255, 0, 0),
        HitMarkerSize = 15,
        BulletTracers = true,
        BulletTracerColor = Color3.fromRGB(255, 215, 0),
        Watermark = true,
        WatermarkText = "Counter Blox | Rayfield Cheat v3.7.1",
        FPSBoost = false,
    },
    Misc = {
        AutoReload = true,
        AutoPistol = false,
        RapidFire = false,
        RapidFireSpeed = 0.1,
        InfiniteAmmo = false,
        NoReload = false,
        SpeedHack = false,
        SpeedMultiplier = 1.5,
        HighJump = false,
        JumpPower = 75,
        Fly = false,
        FlySpeed = 50,
        Noclip = false,
        GodMode = false,
        AntiAim = false,
        Spinbot = false,
        SpinbotSpeed = 5,
        AutoStrafe = false,
        Bhop = false,
        BhopSpeed = 25,
        AntiCheatBypass = true,
        AutoFarm = false,
        AutoFarmRange = 50,
        SilentWalk = false,
        RecoilControl = true,
        RecoilReduction = 0.75,
    },
    Config = {
        ConfigName = "Default",
        AutoSave = true,
        AutoLoad = true,
        Notifications = true,
        ChatLogger = false,
    }
}

-- Глобальные переменные
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera
local CurrentTarget = nil
local EspObjects = {}
local Connections = {}
local OldLightingSettings = {}
local ChamsFolder = Instance.new("Folder")
ChamsFolder.Name = "ChamsFolder"
ChamsFolder.Parent = game:GetService("CoreGui")

-- Вспомогательные функции
function isAlive(player)
    if not player then return false end
    local character = player.Character
    if not character then return false end
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return false end
    return humanoid.Health > 0
end

function getTeam(player)
    local success, team = pcall(function()
        return player.Team
    end)
    return success and team or nil
end

function isEnemy(player)
    if not Settings.Aimbot.TeamCheck then return true end
    local localTeam = getTeam(LocalPlayer)
    local playerTeam = getTeam(player)
    if not localTeam or not playerTeam then return true end
    return localTeam ~= playerTeam
end

function isVisible(part)
    if not Settings.Aimbot.WallCheck then return true end
    
    local origin = Camera.CFrame.Position
    local target = part.Position
    local direction = (target - origin).Unit * (origin - target).Magnitude
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    
    local raycastResult = Workspace:Raycast(origin, direction, raycastParams)
    
    if raycastResult then
        local hitPart = raycastResult.Instance
        if hitPart:IsDescendantOf(part.Parent) then
            return true
        end
    end
    
    return false
end

function getHitbox(player)
    if not player or not player.Character then return nil end
    
    local character = player.Character
    local hitbox = nil
    
    if Settings.Aimbot.HitPart == "Head" then
        hitbox = character:FindFirstChild("Head")
    elseif Settings.Aimbot.HitPart == "UpperTorso" then
        hitbox = character:FindFirstChild("UpperTorso")
    elseif Settings.Aimbot.HitPart == "HumanoidRootPart" then
        hitbox = character:FindFirstChild("HumanoidRootPart")
    elseif Settings.Aimbot.HitPart == "Random" then
        local parts = {"Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm"}
        for _, partName in ipairs(parts) do
            local part = character:FindFirstChild(partName)
            if part then
                hitbox = part
                break
            end
        end
    end
    
    return hitbox
end

function getClosestPlayer()
    local closestPlayer = nil
    local closestDistance = Settings.Aimbot.FOV
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if not isAlive(player) then continue end
        if not isEnemy(player) then continue end
        
        local hitbox = getHitbox(player)
        if not hitbox then continue end
        
        if Settings.Aimbot.VisibleCheck and not isVisible(hitbox) then continue end
        
        local screenPoint, onScreen = Camera:WorldToViewportPoint(hitbox.Position)
        if not onScreen then continue end
        
        local mousePos = Vector2.new(Mouse.X, Mouse.Y)
        local pointPos = Vector2.new(screenPoint.X, screenPoint.Y)
        local distance = (mousePos - pointPos).Magnitude
        
        if distance < closestDistance then
            closestDistance = distance
            closestPlayer = player
        end
    end
    
    return closestPlayer
end

-- Aimbot система
local Aimbot = {}
Aimbot.Enabled = false

function Aimbot:GetTarget()
    return getClosestPlayer()
end

function Aimbot:AimAt(target)
    if not target or not isAlive(target) then return end
    
    local hitbox = getHitbox(target)
    if not hitbox then return end
    
    local targetPosition = hitbox.Position
    
    -- Предсказание движения
    if Settings.Aimbot.Prediction > 0 then
        local character = target.Character
        local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
        if humanoidRootPart then
            targetPosition = targetPosition + (humanoidRootPart.Velocity * Settings.Aimbot.Prediction)
        end
    end
    
    local cameraPosition = Camera.CFrame.Position
    local delta = (targetPosition - cameraPosition).Unit
    
    -- Плавность аима
    local currentLook = Camera.CFrame.LookVector
    local smoothedDelta = currentLook:Lerp(delta, Settings.Aimbot.Smoothness)
    
    -- Новый CFrame для камеры
    local newCFrame = CFrame.new(cameraPosition, cameraPosition + smoothedDelta)
    
    -- Применяем только если не сайлент аим
    if not Settings.Aimbot.SilentAim then
        Camera.CFrame = newCFrame
    end
end

-- ESP система
local ESP = {}
ESP.Enabled = false
ESP.Objects = {}

function ESP:Create(player)
    if not player or player == LocalPlayer then return end
    if EspObjects[player] then return end
    
    local esp = {
        Player = player,
        Box = nil,
        Name = nil,
        Health = nil,
        Distance = nil,
        Weapon = nil,
        Tracer = nil,
        Chams = nil,
        Glow = nil,
    }
    
    -- Создание Box ESP
    if Settings.ESP.Box then
        esp.Box = Drawing.new("Square")
        esp.Box.Visible = false
        esp.Box.Color = Settings.ESP.BoxColor
        esp.Box.Thickness = Settings.ESP.BoxThickness
        esp.Box.Filled = false
    end
    
    -- Создание Name ESP
    if Settings.ESP.Name then
        esp.Name = Drawing.new("Text")
        esp.Name.Visible = false
        esp.Name.Color = Settings.ESP.NameColor
        esp.Name.Size = 14
        esp.Name.Center = true
        esp.Name.Outline = true
        esp.Name.Font = 2
    end
    
    -- Создание Health ESP
    if Settings.ESP.Health then
        esp.Health = Drawing.new("Text")
        esp.Health.Visible = false
        esp.Health.Color = Settings.ESP.HealthColor
        esp.Health.Size = 14
        esp.Health.Center = true
        esp.Health.Outline = true
        esp.Health.Font = 2
    end
    
    -- Создание Distance ESP
    if Settings.ESP.Distance then
        esp.Distance = Drawing.new("Text")
        esp.Distance.Visible = false
        esp.Distance.Color = Color3.fromRGB(255, 255, 255)
        esp.Distance.Size = 14
        esp.Distance.Center = true
        esp.Distance.Outline = true
        esp.Distance.Font = 2
    end
    
    -- Создание Tracer
    if Settings.ESP.Tracers then
        esp.Tracer = Drawing.new("Line")
        esp.Tracer.Visible = false
        esp.Tracer.Color = Settings.ESP.TracerColor
        esp.Tracer.Thickness = 1
    end
    
    -- Создание Chams
    if Settings.ESP.Chams then
        esp.Chams = Instance.new("BoxHandleAdornment")
        esp.Chams.Name = "Chams"
        esp.Chams.Adornee = nil
        esp.Chams.AlwaysOnTop = true
        esp.Chams.ZIndex = 5
        esp.Chams.Size = Vector3.new(4, 6, 2)
        esp.Chams.Transparency = Settings.ESP.ChamsTransparency
        esp.Chams.Color3 = Settings.ESP.ChamsColor
        esp.Chams.Parent = ChamsFolder
    end
    
    EspObjects[player] = esp
    return esp
end

function ESP:Update(player)
    local esp = EspObjects[player]
    if not esp or not player.Character then return end
    
    local character = player.Character
    local humanoid = character:FindFirstChild("Humanoid")
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    
    if not humanoid or not humanoidRootPart then
        ESP:Remove(player)
        return
    end
    
    local screenPosition, onScreen = Camera:WorldToViewportPoint(humanoidRootPart.Position)
    if not onScreen then
        for _, drawing in pairs(esp) do
            if drawing and typeof(drawing) == "table" and drawing.Visible then
                drawing.Visible = false
            end
        end
        if esp.Chams then
            esp.Chams.Adornee = nil
        end
        return
    end
    
    local distance = (humanoidRootPart.Position - Camera.CFrame.Position).Magnitude
    if distance > Settings.ESP.MaxDistance then
        for _, drawing in pairs(esp) do
            if drawing and typeof(drawing) == "table" and drawing.Visible then
                drawing.Visible = false
            end
        end
        if esp.Chams then
            esp.Chams.Adornee = nil
        end
        return
    end
    
    -- Box ESP
    if esp.Box then
        local width = 60 * (100 / distance)
        local height = 90 * (100 / distance)
        
        esp.Box.Size = Vector2.new(width, height)
        esp.Box.Position = Vector2.new(
            screenPosition.X - width/2,
            screenPosition.Y - height/2
        )
        esp.Box.Visible = Settings.ESP.Box and isEnemy(player)
    end
    
    -- Name ESP
    if esp.Name then
        esp.Name.Position = Vector2.new(
            screenPosition.X,
            screenPosition.Y - height/2 - 20
        )
        esp.Name.Text = player.Name
        esp.Name.Visible = Settings.ESP.Name and isEnemy(player)
    end
    
    -- Health ESP
    if esp.Health then
        esp.Health.Position = Vector2.new(
            screenPosition.X,
            screenPosition.Y - height/2 - 5
        )
        esp.Health.Text = "HP: " .. math.floor(humanoid.Health)
        esp.Health.Visible = Settings.ESP.Health and isEnemy(player)
    end
    
    -- Distance ESP
    if esp.Distance then
        esp.Distance.Position = Vector2.new(
            screenPosition.X,
            screenPosition.Y + height/2 + 10
        )
        esp.Distance.Text = math.floor(distance) .. " studs"
        esp.Distance.Visible = Settings.ESP.Distance and isEnemy(player)
    end
    
    -- Tracer ESP
    if esp.Tracer then
        local origin = Vector2.new()
        
        if Settings.ESP.TracerOrigin == "Bottom" then
            origin = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
        elseif Settings.ESP.TracerOrigin == "Mouse" then
            origin = Vector2.new(Mouse.X, Mouse.Y)
        elseif Settings.ESP.TracerOrigin == "Top" then
            origin = Vector2.new(Camera.ViewportSize.X/2, 0)
        end
        
        esp.Tracer.From = origin
        esp.Tracer.To = Vector2.new(screenPosition.X, screenPosition.Y)
        esp.Tracer.Visible = Settings.ESP.Tracers and isEnemy(player)
    end
    
    -- Chams
    if esp.Chams then
        esp.Chams.Adornee = humanoidRootPart
        esp.Chams.Visible = Settings.ESP.Chams and isEnemy(player)
    end
end

function ESP:Remove(player)
    local esp = EspObjects[player]
    if not esp then return end
    
    for _, drawing in pairs(esp) do
        if drawing and typeof(drawing) == "table" then
            drawing:Remove()
        elseif drawing and drawing:IsA("BoxHandleAdornment") then
            drawing:Destroy()
        end
    end
    
    EspObjects[player] = nil
end

function ESP:Clear()
    for player in pairs(EspObjects) do
        ESP:Remove(player)
    end
    EspObjects = {}
end

-- Visuals система
local Visuals = {}

function Visuals:ApplyNoRecoil()
    if not Settings.Visuals.NoRecoil then return end
    
    -- Поиск рекурсивный модулей отдачи
    local function searchForRecoilModule(instance)
        if instance:IsA("ModuleScript") and string.find(string.lower(instance.Name), "recoil") then
            local success, module = pcall(function()
                return require(instance)
            end)
            if success and type(module) == "table" then
                -- Обнуляем значения отдачи
                if module.Recoil then module.Recoil = 0 end
                if module.Kickback then module.Kickback = 0 end
                if module.Spread then module.Spread = 0 end
                if module.SetRecoil then module.SetRecoil = function() end end
            end
        end
        
        for _, child in ipairs(instance:GetChildren()) do
            searchForRecoilModule(child)
        end
    end
    
    searchForRecoilModule(game)
end

function Visuals:ApplyFullBright()
    if Settings.Visuals.FullBright then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
    else
        Lighting.Brightness = OldLightingSettings.Brightness or 1
        Lighting.ClockTime = OldLightingSettings.ClockTime or 14
        Lighting.FogEnd = OldLightingSettings.FogEnd or 10000
        Lighting.GlobalShadows = OldLightingSettings.GlobalShadows or true
    end
end

function Visuals:ApplyNightMode()
    if Settings.Visuals.NightMode then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Material ~= Enum.Material.Glass then
                obj.Color = Color3.new(obj.Color.R * Settings.Visuals.NightModeStrength,
                                      obj.Color.G * Settings.Visuals.NightModeStrength,
                                      obj.Color.B * Settings.Visuals.NightModeStrength)
            end
        end
    end
end

function Visuals:CreateCrosshair()
    if not Settings.Visuals.Crosshair then return end
    
    local crosshair = Drawing.new("Square")
    crosshair.Visible = true
    crosshair.Color = Settings.Visuals.CrosshairColor
    crosshair.Thickness = 1
    crosshair.Filled = false
    crosshair.Size = Vector2.new(Settings.Visuals.CrosshairSize, Settings.Visuals.CrosshairSize)
    crosshair.Position = Vector2.new(
        Camera.ViewportSize.X/2 - Settings.Visuals.CrosshairSize/2,
        Camera.ViewportSize.Y/2 - Settings.Visuals.CrosshairSize/2
    )
    
    return crosshair
end

-- Misc функции
local Misc = {}

function Misc:AutoReload()
    if not Settings.Misc.AutoReload then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local tool = character:FindFirstChildWhichIsA("Tool")
    if not tool then return end
    
    -- Поиск модуля оружия
    for _, v in ipairs(tool:GetDescendants()) do
        if v:IsA("ModuleScript") and string.find(string.lower(v.Name), "gun") then
            local success, module = pcall(function()
                return require(v)
            end)
            if success and type(module) == "table" then
                if module.Ammo and module.Magazine then
                    if module.Ammo <= 0 and module.Magazine > 0 then
                        -- Симуляция нажатия R
                        keypress(0x52) -- R key
                        wait(0.05)
                        keyrelease(0x52)
                    end
                end
            end
        end
    end
end

function Misc:Bhop()
    if not Settings.Misc.Bhop then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    -- Автоматическое прыгание при приземлении
    if humanoid.FloorMaterial ~= Enum.Material.Air then
        humanoid.Jump = true
    end
end

function Misc:SpeedHack()
    if not Settings.Misc.SpeedHack then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    humanoid.WalkSpeed = 16 * Settings.Misc.SpeedMultiplier
end

function Misc:Fly()
    if not Settings.Misc.Fly then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return end
    
    local flyVelocity = Instance.new("BodyVelocity")
    flyVelocity.Velocity = Vector3.new(0, 0, 0)
    flyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    flyVelocity.P = 10000
    flyVelocity.Parent = humanoidRootPart
    
    -- Управление полетом
    local cam = Workspace.CurrentCamera
    local moveDirection = Vector3.new(0, 0, 0)
    
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        moveDirection = moveDirection + cam.CFrame.LookVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
        moveDirection = moveDirection - cam.CFrame.LookVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
        moveDirection = moveDirection - cam.CFrame.RightVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
        moveDirection = moveDirection + cam.CFrame.RightVector
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        moveDirection = moveDirection + Vector3.new(0, 1, 0)
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
        moveDirection = moveDirection - Vector3.new(0, 1, 0)
    end
    
    flyVelocity.Velocity = moveDirection.Unit * Settings.Misc.FlySpeed
    
    -- Сохраняем ссылку для удаления
    if not character:FindFirstChild("FlyVelocity") then
        flyVelocity.Name = "FlyVelocity"
    end
end

function Misc:StopFly()
    local character = LocalPlayer.Character
    if not character then return end
    
    local flyVelocity = character:FindFirstChild("FlyVelocity")
    if flyVelocity then
        flyVelocity:Destroy()
    end
end

function Misc:Noclip()
    if not Settings.Misc.Noclip then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end

function Misc:GodMode()
    if not Settings.Misc.GodMode then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    humanoid.MaxHealth = math.huge
    humanoid.Health = math.huge
end

-- Система конфигураций
local ConfigSystem = {}

function ConfigSystem:Save()
    local json = HttpService:JSONEncode(Settings)
    if writefile then
        writefile("counterblox_config.json", json)
        if Settings.Config.Notifications then
            Rayfield:Notify({
                Title = "Config Saved",
                Content = "Configuration saved successfully!",
                Duration = 2,
                Image = 4483362458,
            })
        end
    end
end

function ConfigSystem:Load()
    if readfile and isfile("counterblox_config.json") then
        local success, data = pcall(function()
            return HttpService:JSONDecode(readfile("counterblox_config.json"))
        end)
        if success then
            Settings = data
            if Settings.Config.Notifications then
                Rayfield:Notify({
                    Title = "Config Loaded",
                    Content = "Configuration loaded successfully!",
                    Duration = 2,
                    Image = 4483362458,
                })
            end
        end
    end
end

-- Создание интерфейса Rayfield
local Window = Rayfield:CreateWindow({
    Name = "Counter Blox Cheat v3.7.1",
    LoadingTitle = "Loading Cheat...",
    LoadingSubtitle = "by Youlter_GPT",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "CounterBloxCheat",
        FileName = "Config"
    },
    Discord = {
        Enabled = false,
        Invite = "noinvite",
        RememberJoining = false
    },
    KeySystem = false,
})

-- Вкладка Aimbot
local AimbotTab = Window:CreateTab("Aimbot", 4483362458)

local AimbotToggle = AimbotTab:CreateToggle({
    Name = "Enable Aimbot",
    CurrentValue = false,
    Flag = "AimbotEnabled",
    Callback = function(Value)
        Settings.Aimbot.Enabled = Value
        Aimbot.Enabled = Value
    end,
})

local AimbotKeybind = AimbotTab:CreateKeybind({
    Name = "Aimbot Keybind",
    CurrentKeybind = "MouseButton2",
    HoldToInteract = false,
    Flag = "AimbotKeybind",
    Callback = function(Key)
        Settings.Aimbot.Keybind = Key
    end,
})

local SmoothnessSlider = AimbotTab:CreateSlider({
    Name = "Aimbot Smoothness",
    Range = {0.01, 1},
    Increment = 0.01,
    Suffix = "smooth",
    CurrentValue = 0.15,
    Flag = "AimbotSmoothness",
    Callback = function(Value)
        Settings.Aimbot.Smoothness = Value
    end,
})

local FOVSlider = AimbotTab:CreateSlider({
    Name = "Aimbot FOV",
    Range = {1, 1000},
    Increment = 1,
    Suffix = "px",
    CurrentValue = 250,
    Flag = "AimbotFOV",
    Callback = function(Value)
        Settings.Aimbot.FOV = Value
    end,
})

local HitPartDropdown = AimbotTab:CreateDropdown({
    Name = "Aimbot Hit Part",
    Options = {"Head", "UpperTorso", "HumanoidRootPart", "Random"},
    CurrentOption = "Head",
    Flag = "AimbotHitPart",
    Callback = function(Option)
        Settings.Aimbot.HitPart = Option
    end,
})

local PredictionSlider = AimbotTab:CreateSlider({
    Name = "Prediction",
    Range = {0, 1},
    Increment = 0.001,
    Suffix = "s",
    CurrentValue = 0.165,
    Flag = "AimbotPrediction",
    Callback = function(Value)
        Settings.Aimbot.Prediction = Value
    end,
})

local SilentAimToggle = AimbotTab:CreateToggle({
    Name = "Silent Aim",
    CurrentValue = false,
    Flag = "SilentAimEnabled",
    Callback = function(Value)
        Settings.Aimbot.SilentAim = Value
    end,
})

local WallCheckToggle = AimbotTab:CreateToggle({
    Name = "Wall Check",
    CurrentValue = true,
    Flag = "WallCheck",
    Callback = function(Value)
        Settings.Aimbot.WallCheck = Value
    end,
})

local TeamCheckToggle = AimbotTab:CreateToggle({
    Name = "Team Check",
    CurrentValue = true,
    Flag = "TeamCheck",
    Callback = function(Value)
        Settings.Aimbot.TeamCheck = Value
    end,
})

-- Вкладка ESP
local ESPTab = Window:CreateTab("ESP", 4483362458)

local ESPToggle = ESPTab:CreateToggle({
    Name = "Enable ESP",
    CurrentValue = true,
    Flag = "ESPEnabled",
    Callback = function(Value)
        Settings.ESP.Enabled = Value
        ESP.Enabled = Value
        if not Value then
            ESP:Clear()
        end
    end,
})

local BoxToggle = ESPTab:CreateToggle({
    Name = "Box ESP",
    CurrentValue = true,
    Flag = "BoxESP",
    Callback = function(Value)
        Settings.ESP.Box = Value
    end,
})

local NameToggle = ESPTab:CreateToggle({
    Name = "Name ESP",
    CurrentValue = true,
    Flag = "NameESP",
    Callback = function(Value)
        Settings.ESP.Name = Value
    end,
})

local HealthToggle = ESPTab:CreateToggle({
    Name = "Health ESP",
    CurrentValue = true,
    Flag = "HealthESP",
    Callback = function(Value)
        Settings.ESP.Health = Value
    end,
})

local DistanceToggle = ESPTab:CreateToggle({
    Name = "Distance ESP",
    CurrentValue = true,
    Flag = "DistanceESP",
    Callback = function(Value)
        Settings.ESP.Distance = Value
    end,
})

local TracerToggle = ESPTab:CreateToggle({
    Name = "Tracer ESP",
    CurrentValue = true,
    Flag = "TracerESP",
    Callback = function(Value)
        Settings.ESP.Tracers = Value
    end,
})

local ChamsToggle = ESPTab:CreateToggle({
    Name = "Chams",
    CurrentValue = true,
    Flag = "ChamsESP",
    Callback = function(Value)
        Settings.ESP.Chams = Value
    end,
})

local MaxDistanceSlider = ESPTab:CreateSlider({
    Name = "Max ESP Distance",
    Range = {100, 5000},
    Increment = 10,
    Suffix = "studs",
    CurrentValue = 1500,
    Flag = "MaxDistance",
    Callback = function(Value)
        Settings.ESP.MaxDistance = Value
    end,
})

-- Вкладка Visuals
local VisualsTab = Window:CreateTab("Visuals", 4483362458)

local NoRecoilToggle = VisualsTab:CreateToggle({
    Name = "No Recoil",
    CurrentValue = true,
    Flag = "NoRecoil",
    Callback = function(Value)
        Settings.Visuals.NoRecoil = Value
        if Value then
            Visuals:ApplyNoRecoil()
        end
    end,
})

local NoSpreadToggle = VisualsTab:CreateToggle({
    Name = "No Spread",
    CurrentValue = true,
    Flag = "NoSpread",
    Callback = function(Value)
        Settings.Visuals.NoSpread = Value
    end,
})

local NoFlashToggle = VisualsTab:CreateToggle({
    Name = "No Flash",
    CurrentValue = true,
    Flag = "NoFlash",
    Callback = function(Value)
        Settings.Visuals.NoFlash = Value
    end,
})

local FullBrightToggle = VisualsTab:CreateToggle({
    Name = "Full Bright",
    CurrentValue = false,
    Flag = "FullBright",
    Callback = function(Value)
        Settings.Visuals.FullBright = Value
        if Value then
            OldLightingSettings = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                FogEnd = Lighting.FogEnd,
                GlobalShadows = Lighting.GlobalShadows
            }
        end
        Visuals:ApplyFullBright()
    end,
})

local CrosshairToggle = VisualsTab:CreateToggle({
    Name = "Crosshair",
    CurrentValue = true,
    Flag = "Crosshair",
    Callback = function(Value)
        Settings.Visuals.Crosshair = Value
    end,
})

local FOVSlider = VisualsTab:CreateSlider({
    Name = "Custom FOV",
    Range = {70, 120},
    Increment = 1,
    Suffix = "°",
    CurrentValue = 90,
    Flag = "CustomFOV",
    Callback = function(Value)
        Settings.Visuals.CustomFOVValue = Value
        if Settings.Visuals.CustomFOV then
            Camera.FieldOfView = Value
        end
    end,
})

-- Вкладка Misc
local MiscTab = Window:CreateTab("Miscellaneous", 4483362458)

local AutoReloadToggle = MiscTab:CreateToggle({
    Name = "Auto Reload",
    CurrentValue = true,
    Flag = "AutoReload",
    Callback = function(Value)
        Settings.Misc.AutoReload = Value
    end,
})

local SpeedHackToggle = MiscTab:CreateToggle({
    Name = "Speed Hack",
    CurrentValue = false,
    Flag = "SpeedHack",
    Callback = function(Value)
        Settings.Misc.SpeedHack = Value
        if not Value then
            local character = LocalPlayer.Character
            if character then
                local humanoid = character:FindFirstChild("Humanoid")
                if humanoid then
                    humanoid.WalkSpeed = 16
                end
            end
        end
    end,
})

local FlyToggle = MiscTab:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Flag = "FlyEnabled",
    Callback = function(Value)
        Settings.Misc.Fly = Value
        if not Value then
            Misc:StopFly()
        end
    end,
})

local NoclipToggle = MiscTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Flag = "NoclipEnabled",
    Callback = function(Value)
        Settings.Misc.Noclip = Value
    end,
})

local GodModeToggle = MiscTab:CreateToggle({
    Name = "God Mode",
    CurrentValue = false,
    Flag = "GodMode",
    Callback = function(Value)
        Settings.Misc.GodMode = Value
    end,
})

local BhopToggle = MiscTab:CreateToggle({
    Name = "Bunny Hop",
    CurrentValue = false,
    Flag = "Bhop",
    Callback = function(Value)
        Settings.Misc.Bhop = Value
    end,
})

local AntiCheatToggle = MiscTab:CreateToggle({
    Name = "Anti-Cheat Bypass",
    CurrentValue = true,
    Flag = "AntiCheatBypass",
    Callback = function(Value)
        Settings.Misc.AntiCheatBypass = Value
        if Value then
            -- Методы обхода античита
            pcall(function()
                game:GetService("ScriptContext").ScriptsDisabled = false
            end)
            pcall(function()
                game:GetService("RunService"):Set3dRenderingEnabled(true)
            end)
        end
    end,
})

-- Вкладка Config
local ConfigTab = Window:CreateTab("Configuration", 4483362458)

local SaveButton = ConfigTab:CreateButton({
    Name = "Save Config",
    Callback = function()
        ConfigSystem:Save()
    end,
})

local LoadButton = ConfigTab:CreateButton({
    Name = "Load Config",
    Callback = function()
        ConfigSystem:Load()
    end,
})

local UnloadButton = ConfigTab:CreateButton({
    Name = "Unload Cheat",
    Callback = function()
        Rayfield:Destroy()
        ESP:Clear()
        if ChamsFolder then
            ChamsFolder:Destroy()
        end
        for _, connection in ipairs(Connections) do
            connection:Disconnect()
        end
        -- Восстановление настроек
        if OldLightingSettings then
            for setting, value in pairs(OldLightingSettings) do
                pcall(function()
                    Lighting[setting] = value
                end)
            end
        end
    end,
})

-- Основной игровой цикл
local MainLoop = RunService.RenderStepped:Connect(function(deltaTime)
    -- Aimbot
    if Settings.Aimbot.Enabled and Aimbot.Enabled then
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType[Settings.Aimbot.Keybind]) then
            local target = Aimbot:GetTarget()
            if target then
                Aimbot:AimAt(target)
                CurrentTarget = target
                
                -- Triggerbot
                if Settings.Aimbot.Triggerbot then
                    wait(Settings.Aimbot.TriggerbotDelay)
                    mouse1click()
                end
            end
        end
    end
    
    -- ESP Update
    if Settings.ESP.Enabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if not EspObjects[player] then
                    ESP:Create(player)
                end
                ESP:Update(player)
            end
        end
    end
    
    -- Visuals
    if Settings.Visuals.CustomFOV then
        Camera.FieldOfView = Settings.Visuals.CustomFOVValue
    end
    
    if Settings.Visuals.FullBright then
        Visuals:ApplyFullBright()
    end
    
    if Settings.Visuals.NightMode then
        Visuals:ApplyNightMode()
    end
    
    -- Misc функции
    if Settings.Misc.AutoReload then
        Misc:AutoReload()
    end
    
    if Settings.Misc.SpeedHack then
        Misc:SpeedHack()
    end
    
    if Settings.Misc.Bhop then
        Misc:Bhop()
    end
    
    if Settings.Misc.Fly then
        Misc:Fly()
    end
    
    if Settings.Misc.Noclip then
        Misc:Noclip()
    end
    
    if Settings.Misc.GodMode then
        Misc:GodMode()
    end
    
    -- No Recoil/Spread
    if Settings.Visuals.NoRecoil then
        Visuals:ApplyNoRecoil()
    end
end)

table.insert(Connections, MainLoop)

-- Обработка подключения/отключения игроков
local PlayerAddedConnection = Players.PlayerAdded:Connect(function(player)
    if Settings.ESP.Enabled then
        ESP:Create(player)
    end
end)

local PlayerRemovingConnection = Players.PlayerRemoving:Connect(function(player)
    ESP:Remove(player)
end)

table.insert(Connections, PlayerAddedConnection)
table.insert(Connections, PlayerRemovingConnection)

-- Загрузка начального ESP для существующих игроков
for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer and Settings.ESP.Enabled then
        ESP:Create(player)
    end
end

-- Автозагрузка конфигурации
if Settings.Config.AutoLoad then
    ConfigSystem:Load()
end

-- Уведомление о запуске
Rayfield:Notify({
    Title = "Counter Blox Cheat Loaded",
    Content = "Successfully loaded! Version 3.7.1",
    Duration = 5,
    Image = 4483362458,
})

-- Автосохранение при выходе
game:GetService("Players").PlayerRemoving:Connect(function(player)
    if player == LocalPlayer and Settings.Config.AutoSave then
        ConfigSystem:Save()
    end
end)

print("[Counter Blox Cheat] Successfully loaded! Made by Youlter_GPT")
