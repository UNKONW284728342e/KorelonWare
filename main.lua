-- Luau / Roblox executor / KorelonWare (WindUI, red theme)

local Players            = game:GetService("Players")
local RunService         = game:GetService("RunService")
local UserInputService   = game:GetService("UserInputService")
local Workspace          = game:GetService("Workspace")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local HttpService        = game:GetService("HttpService")
local Camera             = Workspace.CurrentCamera
local LP                 = Players.LocalPlayer

local CONFIG_FILE   = "KorelonWare_config.json"
local DEFAULT_COLOR = Color3.fromRGB(255, 200, 0)

local DEFAULTS = {
    Trigger_Enabled=false, Trigger_Delay=0.2,
    Hitbox_Enabled=false, Hitbox_Size=21, Hitbox_Transparency=6, Hitbox_NoCollision=false,
    Fly_Enabled=false, Fly_Speed=50,
    WalkSpeed_Enabled=false, WalkSpeed_Value=16,
    JumpPower_Enabled=false, JumpPower_Value=100,
    InfJump_Enabled=false,
    AntiAim_Enabled=false, AntiAim_Speed=10,
    InstantReload_Enabled=false, FastFire_Enabled=false, ForceAuto_Enabled=false,
    NoSpread_Enabled=false, NoRecoil_Enabled=false,
    InfAmmoV1_Enabled=false, InfAmmoV2_Enabled=false,
    SpoofLevel_Enabled=false, SpoofName_Enabled=false, SpoofName_Value="Korelon",
    FOV_Value=70, TimeScale_Value=1,
    ESP_Enabled=false, ESP_Names=false, ESP_Skeleton=false, ESP_Tracers=false, ESP_HeadDot=false,
    ESP_TeamCheck=true, ESP_MaxDist=3000,
    ESP_Chams=false, ESP_HealthBar=false,
    Aim_Enabled=false, Aim_Key="LeftAlt", Aim_FOV=150, Aim_Part="Head",
    Aim_Strength=0.55, Aim_Smooth=0.15, Aim_LockStrength=0.85,
    Aim_StickyRadius=30, Aim_Humanize=0.2, Aim_SwitchDelay=0.6,
    Aim_MaxDist=1500, Aim_VisibleOnly=false, Aim_ShowTarget=true,
    Aim_TeamCheck=true, Aim_Mode="Auto",
}

local CFG = {}
for k, v in pairs(DEFAULTS) do CFG[k] = v end
CFG.ESP_Color = DEFAULT_COLOR
CFG.Aim_Color = Color3.fromRGB(255, 80, 80)

local function validateColor(c, fallback)
    fallback = fallback or DEFAULT_COLOR
    if typeof(c) == "Color3" then return c end
    if type(c) == "table" and #c >= 3 then
        local ok, col = pcall(Color3.fromRGB, c[1], c[2], c[3])
        if ok and col then return col end
    end
    return fallback
end

local function loadConfig()
    if not (readfile and isfile) then return false end
    local isf = false; pcall(function() isf = isfile(CONFIG_FILE) end)
    if not isf then return false end
    local rok, data = pcall(readfile, CONFIG_FILE)
    if not rok or not data or data == "" then return false end
    local dok, decoded = pcall(function() return HttpService:JSONDecode(data) end)
    if not dok or type(decoded) ~= "table" then return false end
    for k, v in pairs(decoded) do
        if k == "ESP_Color" then CFG.ESP_Color = validateColor(v, DEFAULT_COLOR)
        elseif k == "Aim_Color" then CFG.Aim_Color = validateColor(v, Color3.fromRGB(255,80,80))
        elseif DEFAULTS[k] ~= nil and type(v) == type(DEFAULTS[k]) then CFG[k] = v end
    end
    return true
end

local function saveConfig()
    if not (writefile and isfile) then return end
    local snapshot = {}
    for k, v in pairs(CFG) do
        if k == "ESP_Color" or k == "Aim_Color" then
            local c = validateColor(v, DEFAULT_COLOR)
            snapshot[k] = { math.floor(c.R*255+0.5), math.floor(c.G*255+0.5), math.floor(c.B*255+0.5) }
        elseif typeof(v) == "EnumItem" then snapshot[k] = v.Name
        else snapshot[k] = v end
    end
    local ok, encoded = pcall(function() return HttpService:JSONEncode(snapshot) end)
    if ok and encoded then pcall(writefile, CONFIG_FILE, encoded) end
end

local function applyKeyCode()
    if type(CFG.Aim_Key) == "string" then
        local ok, kc = pcall(function() return Enum.KeyCode[CFG.Aim_Key] end)
        if ok and kc then CFG.Aim_Key = kc end
    end
end

loadConfig()
CFG.ESP_Color = validateColor(CFG.ESP_Color, DEFAULT_COLOR)
CFG.Aim_Color = validateColor(CFG.Aim_Color, Color3.fromRGB(255,80,80))
applyKeyCode()

-- =====================================================================
--  WINDUI (red theme)
-- =====================================================================
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

WindUI:AddTheme({
    Name = "KorelonRed",
    Accent = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#FF1A1A"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#8B0000"), Transparency = 0 },
    }, { Rotation = 45 }),
    Background        = Color3.fromHex("#0D0D0D"),
    Outline           = Color3.fromHex("#FF3333"),
    Text              = Color3.fromHex("#FFFFFF"),
    Placeholder       = Color3.fromHex("#8A8A8A"),
    Button            = Color3.fromHex("#2A0000"),
    Icon              = Color3.fromHex("#FF4D4D"),
    WindowBackground  = Color3.fromHex("#0A0A0A"),
    WindowShadow      = Color3.fromHex("#000000"),
    TabBackground     = Color3.fromHex("#1A0000"),
    TabTitle          = Color3.fromHex("#FFFFFF"),
    TabIcon           = Color3.fromHex("#FF4D4D"),
    ElementBackground = Color3.fromHex("#140000"),
    ElementTitle      = Color3.fromHex("#FFFFFF"),
    ElementIcon       = Color3.fromHex("#FF4D4D"),
    Toggle            = Color3.fromHex("#FF1A1A"),
    ToggleBar         = Color3.fromHex("#FFFFFF"),
    Slider            = Color3.fromHex("#FF1A1A"),
    SliderThumb       = Color3.fromHex("#FFFFFF"),
})

local Window = WindUI:CreateWindow({
    Title = "KorelonWare",
    Icon = "crosshair",
    Author = "Korelon",
    Folder = "KorelonWare",
    Size = UDim2.fromOffset(720, 520),
    Theme = "KorelonRed",
    Transparent = true,
    Resizable = true,
    SideBarWidth = 190,
    ToggleKey = Enum.KeyCode.Insert,
    BackgroundImageTransparency = 0.85,
    HideSearchBar = false,
    ScrollBarEnabled = true,
})

Window:Tag({
    Title = "v1.1",
    Icon = "zap",
    Color = Color3.fromHex("#FF1A1A"),
    Radius = 12,
})

WindUI:Notify({
    Title = "KorelonWare",
    Content = "Loaded. Insert toggles UI.",
    Duration = 3,
    Icon = "crosshair",
})

Window:EditOpenButton({
    Title = "Open KorelonWare",
    Icon = "crosshair",
    CornerRadius = UDim.new(0, 12),
    StrokeThickness = 2,
    Color = ColorSequence.new(Color3.fromHex("#FF1A1A"), Color3.fromHex("#8B0000")),
    Draggable = true,
    Enabled = true,
})

local TabTrigger = Window:Tab({ Title = "Trigger", Icon = "zap" })
local TabCombat  = Window:Tab({ Title = "Combat",  Icon = "swords" })
local TabVisuals = Window:Tab({ Title = "Visuals", Icon = "eye" })
local TabAimbot  = Window:Tab({ Title = "Aimbot",  Icon = "crosshair" })
local TabPlayer  = Window:Tab({ Title = "Player",  Icon = "user" })
local TabSpoof   = Window:Tab({ Title = "Spoof",   Icon = "masks-theater" })
local TabInfo    = Window:Tab({ Title = "Info",    Icon = "info" })

TabTrigger:Section({ Title = "Triggerbot" })
TabTrigger:Toggle({ Title = "Enable Triggerbot", Flag = "Trigger_Enabled", Value = CFG.Trigger_Enabled,
    Callback = function(v) CFG.Trigger_Enabled = v; saveConfig() end })
TabTrigger:Slider({ Title = "Shot Delay", Flag = "Trigger_Delay",
    Value = { Min = 0.01, Max = 0.5, Default = CFG.Trigger_Delay }, Step = 0.01,
    Callback = function(v) CFG.Trigger_Delay = v; saveConfig() end })

TabCombat:Section({ Title = "Hitbox Expander" })
TabCombat:Toggle({ Title = "Enable Hitbox", Flag = "Hitbox_Enabled", Value = CFG.Hitbox_Enabled,
    Callback = function(v) CFG.Hitbox_Enabled = v; saveConfig() end })
TabCombat:Slider({ Title = "Hitbox Size", Flag = "Hitbox_Size",
    Value = { Min = 1, Max = 30, Default = CFG.Hitbox_Size }, Step = 1,
    Callback = function(v) CFG.Hitbox_Size = v; saveConfig() end })
TabCombat:Slider({ Title = "Hitbox Transparency", Flag = "Hitbox_Transparency",
    Value = { Min = 0, Max = 10, Default = CFG.Hitbox_Transparency }, Step = 0.1,
    Callback = function(v) CFG.Hitbox_Transparency = v; saveConfig() end })
TabCombat:Toggle({ Title = "No Collision", Flag = "Hitbox_NoCollision", Value = CFG.Hitbox_NoCollision,
    Callback = function(v) CFG.Hitbox_NoCollision = v; saveConfig() end })

TabCombat:Section({ Title = "Ammo" })
TabCombat:Toggle({ Title = "Infinite Ammo v1", Flag = "InfAmmoV1_Enabled", Value = CFG.InfAmmoV1_Enabled,
    Callback = function(v) CFG.InfAmmoV1_Enabled = v; saveConfig() end })
TabCombat:Toggle({ Title = "Infinite Ammo v2", Flag = "InfAmmoV2_Enabled", Value = CFG.InfAmmoV2_Enabled,
    Callback = function(v) CFG.InfAmmoV2_Enabled = v; saveConfig() end })

TabCombat:Section({ Title = "Weapon" })
TabCombat:Toggle({ Title = "Instant Reload", Flag = "InstantReload_Enabled", Value = CFG.InstantReload_Enabled,
    Callback = function(v) CFG.InstantReload_Enabled = v; saveConfig() end })
TabCombat:Toggle({ Title = "Fast Fire Rate", Flag = "FastFire_Enabled", Value = CFG.FastFire_Enabled,
    Callback = function(v) CFG.FastFire_Enabled = v; saveConfig() end })
TabCombat:Toggle({ Title = "Always Auto", Flag = "ForceAuto_Enabled", Value = CFG.ForceAuto_Enabled,
    Callback = function(v) CFG.ForceAuto_Enabled = v; saveConfig() end })
TabCombat:Toggle({ Title = "No Spread", Flag = "NoSpread_Enabled", Value = CFG.NoSpread_Enabled,
    Callback = function(v) CFG.NoSpread_Enabled = v; saveConfig() end })
TabCombat:Toggle({ Title = "No Recoil", Flag = "NoRecoil_Enabled", Value = CFG.NoRecoil_Enabled,
    Callback = function(v) CFG.NoRecoil_Enabled = v; saveConfig() end })

TabCombat:Section({ Title = "Anti-Aim" })
TabCombat:Toggle({ Title = "Enable Anti-Aim", Flag = "AntiAim_Enabled", Value = CFG.AntiAim_Enabled,
    Callback = function(v) CFG.AntiAim_Enabled = v; saveConfig() end })
TabCombat:Slider({ Title = "Spin Speed", Flag = "AntiAim_Speed",
    Value = { Min = 10, Max = 100, Default = CFG.AntiAim_Speed }, Step = 1,
    Callback = function(v) CFG.AntiAim_Speed = v; saveConfig() end })

TabVisuals:Section({ Title = "Master" })
TabVisuals:Toggle({ Title = "Enable ESP", Flag = "ESP_Enabled", Value = CFG.ESP_Enabled,
    Callback = function(v) CFG.ESP_Enabled = v; saveConfig() end })
TabVisuals:Toggle({ Title = "Team Check", Flag = "ESP_TeamCheck", Value = CFG.ESP_TeamCheck,
    Callback = function(v) CFG.ESP_TeamCheck = v; saveConfig() end })
TabVisuals:Slider({ Title = "Max Distance", Flag = "ESP_MaxDist",
    Value = { Min = 100, Max = 5000, Default = CFG.ESP_MaxDist }, Step = 10,
    Callback = function(v) CFG.ESP_MaxDist = v; saveConfig() end })
TabVisuals:Colorpicker({ Title = "ESP Color", Flag = "ESP_Color", Default = CFG.ESP_Color,
    Callback = function(c) CFG.ESP_Color = c; saveConfig() end })

TabVisuals:Section({ Title = "Elements" })
TabVisuals:Toggle({ Title = "Skeleton", Flag = "ESP_Skeleton", Value = CFG.ESP_Skeleton,
    Callback = function(v) CFG.ESP_Skeleton = v; saveConfig() end })
TabVisuals:Toggle({ Title = "Names / Info", Flag = "ESP_Names", Value = CFG.ESP_Names,
    Callback = function(v) CFG.ESP_Names = v; saveConfig() end })
TabVisuals:Toggle({ Title = "Tracers", Flag = "ESP_Tracers", Value = CFG.ESP_Tracers,
    Callback = function(v) CFG.ESP_Tracers = v; saveConfig() end })
TabVisuals:Toggle({ Title = "Head Dot", Flag = "ESP_HeadDot", Value = CFG.ESP_HeadDot,
    Callback = function(v) CFG.ESP_HeadDot = v; saveConfig() end })
TabVisuals:Toggle({ Title = "Chams", Flag = "ESP_Chams", Value = CFG.ESP_Chams,
    Callback = function(v) CFG.ESP_Chams = v; saveConfig() end })
TabVisuals:Toggle({ Title = "Health Bar", Flag = "ESP_HealthBar", Value = CFG.ESP_HealthBar,
    Callback = function(v) CFG.ESP_HealthBar = v; saveConfig() end })

TabAimbot:Section({ Title = "Aimbot" })
TabAimbot:Toggle({ Title = "Enable Aimbot", Flag = "Aim_Enabled", Value = CFG.Aim_Enabled,
    Callback = function(v) CFG.Aim_Enabled = v; saveConfig() end })
TabAimbot:Toggle({ Title = "Team Check", Flag = "Aim_TeamCheck", Value = CFG.Aim_TeamCheck,
    Callback = function(v) CFG.Aim_TeamCheck = v; saveConfig() end })
TabAimbot:Toggle({ Title = "Visible Only", Flag = "Aim_VisibleOnly", Value = CFG.Aim_VisibleOnly,
    Callback = function(v) CFG.Aim_VisibleOnly = v; saveConfig() end })
TabAimbot:Toggle({ Title = "Show Lock Indicator", Flag = "Aim_ShowTarget", Value = CFG.Aim_ShowTarget,
    Callback = function(v) CFG.Aim_ShowTarget = v; saveConfig() end })
TabAimbot:Colorpicker({ Title = "Lock Color", Flag = "Aim_Color", Default = CFG.Aim_Color,
    Callback = function(c) CFG.Aim_Color = c; saveConfig() end })

TabAimbot:Section({ Title = "Target" })
TabAimbot:Input({ Title = "Key", Flag = "Aim_Key",
    Value = typeof(CFG.Aim_Key) == "EnumItem" and CFG.Aim_Key.Name or tostring(CFG.Aim_Key),
    Callback = function(v) CFG.Aim_Key = v; applyKeyCode(); saveConfig() end })
TabAimbot:Dropdown({ Title = "Part", Flag = "Aim_Part",
    Values = { "Head", "Torso", "HumanoidRootPart" }, Value = CFG.Aim_Part,
    Callback = function(v) CFG.Aim_Part = v; saveConfig() end })
TabAimbot:Dropdown({ Title = "Mode", Flag = "Aim_Mode",
    Values = { "Auto", "Mouse", "Camera", "Hybrid" }, Value = CFG.Aim_Mode,
    Callback = function(v) CFG.Aim_Mode = v; saveConfig() end })
TabAimbot:Slider({ Title = "FOV", Flag = "Aim_FOV",
    Value = { Min = 10, Max = 800, Default = CFG.Aim_FOV }, Step = 1,
    Callback = function(v) CFG.Aim_FOV = v; saveConfig() end })
TabAimbot:Slider({ Title = "Max Distance", Flag = "Aim_MaxDist",
    Value = { Min = 100, Max = 5000, Default = CFG.Aim_MaxDist }, Step = 10,
    Callback = function(v) CFG.Aim_MaxDist = v; saveConfig() end })
TabAimbot:Slider({ Title = "Sticky Radius", Flag = "Aim_StickyRadius",
    Value = { Min = 5, Max = 120, Default = CFG.Aim_StickyRadius }, Step = 1,
    Callback = function(v) CFG.Aim_StickyRadius = v; saveConfig() end })
TabAimbot:Slider({ Title = "Switch Delay", Flag = "Aim_SwitchDelay",
    Value = { Min = 0.05, Max = 2, Default = CFG.Aim_SwitchDelay }, Step = 0.01,
    Callback = function(v) CFG.Aim_SwitchDelay = v; saveConfig() end })

TabAimbot:Section({ Title = "Feel" })
TabAimbot:Slider({ Title = "Strength", Flag = "Aim_Strength",
    Value = { Min = 0.05, Max = 1.0, Default = CFG.Aim_Strength }, Step = 0.01,
    Callback = function(v) CFG.Aim_Strength = v; saveConfig() end })
TabAimbot:Slider({ Title = "Smooth", Flag = "Aim_Smooth",
    Value = { Min = 0.05, Max = 1.0, Default = CFG.Aim_Smooth }, Step = 0.01,
    Callback = function(v) CFG.Aim_Smooth = v; saveConfig() end })
TabAimbot:Slider({ Title = "Lock Strength", Flag = "Aim_LockStrength",
    Value = { Min = 0.1, Max = 1.0, Default = CFG.Aim_LockStrength }, Step = 0.01,
    Callback = function(v) CFG.Aim_LockStrength = v; saveConfig() end })
TabAimbot:Slider({ Title = "Humanize", Flag = "Aim_Humanize",
    Value = { Min = 0, Max = 1, Default = CFG.Aim_Humanize }, Step = 0.01,
    Callback = function(v) CFG.Aim_Humanize = v; saveConfig() end })

TabPlayer:Section({ Title = "Fly" })
TabPlayer:Toggle({ Title = "Fly", Flag = "Fly_Enabled", Value = CFG.Fly_Enabled,
    Callback = function(v) CFG.Fly_Enabled = v; saveConfig() end })
TabPlayer:Slider({ Title = "Fly Speed", Flag = "Fly_Speed",
    Value = { Min = 1, Max = 500, Default = CFG.Fly_Speed }, Step = 1,
    Callback = function(v) CFG.Fly_Speed = v; saveConfig() end })

TabPlayer:Section({ Title = "Speed" })
TabPlayer:Toggle({ Title = "Custom WalkSpeed", Flag = "WalkSpeed_Enabled", Value = CFG.WalkSpeed_Enabled,
    Callback = function(v) CFG.WalkSpeed_Enabled = v; saveConfig() end })
TabPlayer:Slider({ Title = "Walk Speed", Flag = "WalkSpeed_Value",
    Value = { Min = 16, Max = 500, Default = CFG.WalkSpeed_Value }, Step = 1,
    Callback = function(v) CFG.WalkSpeed_Value = v; saveConfig() end })

TabPlayer:Section({ Title = "Jump" })
TabPlayer:Toggle({ Title = "Custom JumpPower", Flag = "JumpPower_Enabled", Value = CFG.JumpPower_Enabled,
    Callback = function(v) CFG.JumpPower_Enabled = v; saveConfig() end })
TabPlayer:Slider({ Title = "Jump Power", Flag = "JumpPower_Value",
    Value = { Min = 50, Max = 500, Default = CFG.JumpPower_Value }, Step = 1,
    Callback = function(v) CFG.JumpPower_Value = v; saveConfig() end })
TabPlayer:Toggle({ Title = "Infinite Jump", Flag = "InfJump_Enabled", Value = CFG.InfJump_Enabled,
    Callback = function(v) CFG.InfJump_Enabled = v; saveConfig() end })

TabPlayer:Section({ Title = "Misc" })
TabPlayer:Slider({ Title = "FOV", Flag = "FOV_Value",
    Value = { Min = 0, Max = 120, Default = CFG.FOV_Value }, Step = 1,
    Callback = function(v) CFG.FOV_Value = v; saveConfig() end })
TabPlayer:Input({ Title = "TimeScale", Flag = "TimeScale_Value", Value = tostring(CFG.TimeScale_Value),
    Callback = function(v) CFG.TimeScale_Value = tonumber(v) or 1; saveConfig() end })

TabSpoof:Section({ Title = "Profile" })
TabSpoof:Toggle({ Title = "Spoof Level", Flag = "SpoofLevel_Enabled", Value = CFG.SpoofLevel_Enabled,
    Callback = function(v) CFG.SpoofLevel_Enabled = v; saveConfig() end })
TabSpoof:Toggle({ Title = "Spoof Name", Flag = "SpoofName_Enabled", Value = CFG.SpoofName_Enabled,
    Callback = function(v) CFG.SpoofName_Enabled = v; saveConfig() end })
TabSpoof:Input({ Title = "Name", Flag = "SpoofName_Value", Value = tostring(CFG.SpoofName_Value),
    Callback = function(v) CFG.SpoofName_Value = v; saveConfig() end })

TabInfo:Section({ Title = "About" })
TabInfo:Paragraph({
    Title = "KorelonWare",
    Desc = "Arsenal base + Visuals + Aimbot + Chams. WindUI 1.6.66.",
})
TabInfo:Divider()
TabInfo:Button({
    Title = "Copy Discord",
    Icon = "copy",
    Callback = function()
        setclipboard("https://discord.gg/example")
        WindUI:Notify({ Title = "Copied", Content = "Discord link copied.", Duration = 2 })
    end,
})
TabInfo:Button({
    Title = "Destroy UI",
    Icon = "trash-2",
    Callback = function() Window:Destroy() end,
})

-- =====================================================================
--  SHARED HELPERS
-- =====================================================================
local function isOnScreen(sp, margin)
    margin = margin or 0
    local vp = Camera.ViewportSize
    return sp.X >= -margin and sp.X <= vp.X + margin
        and sp.Y >= -margin and sp.Y <= vp.Y + margin
end

local function worldToScreen(worldPos)
    local sp, vis = Camera:WorldToViewportPoint(worldPos)
    return Vector2.new(sp.X, sp.Y), vis
end

local function getMousePos() return UserInputService:GetMouseLocation() end

local function getChar(player)
    if player.Character then return player.Character end
    local m = Workspace:FindFirstChild(player.Name)
    if m and m:IsA("Model") then return m end
    return nil
end

local HEAD_NAMES = { "Head", "head", "HEAD", "HeadMesh", "HumanoidRootPart", "UpperTorso", "Torso", "RootPart" }

local function resolveHead(char)
    if not char then return nil end
    for _, n in ipairs(HEAD_NAMES) do
        local p = char:FindFirstChild(n)
        if p and p:IsA("BasePart") then return p end
    end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") and d.Name:lower():find("head") then return d end
    end
    local best, bestY = nil, -math.huge
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") and d.Position.Y > bestY then
            bestY = d.Position.Y; best = d
        end
    end
    return best
end

local function resolveHRP(char)
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("RootPart")
        or char:FindFirstChild("Torso")
        or char:FindFirstChild("UpperTorso")
    if hrp and hrp:IsA("BasePart") then return hrp end
    return char.PrimaryPart or resolveHead(char)
end

local function isVisible(part, ignoreChar)
    if not part then return false end
    local origin = Camera.CFrame.Position
    local dir = part.Position - origin
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ignore = { LP.Character, part.Parent }
    if ignoreChar then table.insert(ignore, ignoreChar) end
    params.FilterDescendantsInstances = ignore
    local hit = Workspace:Raycast(origin, dir, params)
    return hit == nil
end

local function getTargetPart(player, partName, visibleOnly, maxDist)
    local char = getChar(player)
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return nil end
    local part = resolveHead(char)
    if partName == "Head" or partName == "Torso" or partName == "HumanoidRootPart" then
        local exact = char:FindFirstChild(partName)
        if exact and exact:IsA("BasePart") then part = exact end
    end
    if not part then return nil end
    if maxDist and (Camera.CFrame.Position - part.Position).Magnitude > maxDist then return nil end
    if visibleOnly and not isVisible(part) then return nil end
    return part
end

local function GetClosestTarget(fov, partName, teamCheck, visibleOnly, maxWorldDist, requireOnScreen)
    local mousePos = getMousePos()
    local closestDist, closestPart = math.huge, nil
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and not (teamCheck and LP.Team and p.Team == LP.Team) then
            local part = getTargetPart(p, partName, visibleOnly, maxWorldDist)
            if part then
                local pos, vis = worldToScreen(part.Position)
                if vis and (not requireOnScreen or isOnScreen(pos, 50)) then
                    local dist = (pos - mousePos).Magnitude
                    if dist < fov and dist < closestDist then
                        closestDist, closestPart = dist, part
                    end
                end
            end
        end
    end
    return closestPart
end

-- =====================================================================
--  TRIGGERBOT
-- =====================================================================
getgenv().triggerb = false
local triggerDelay = 0.2
local triggerAlive = true

local function triggerCheckHealth()
    local character = LP.Character or LP.CharacterAdded:Wait()
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        triggerAlive = humanoid.Health > 0
        humanoid.HealthChanged:Connect(function(health) triggerAlive = health > 0 end)
    end
end

LP.CharacterAdded:Connect(triggerCheckHealth)
triggerCheckHealth()

RunService.RenderStepped:Connect(function()
    getgenv().triggerb = CFG.Trigger_Enabled
    triggerDelay = CFG.Trigger_Delay
    if getgenv().triggerb and triggerAlive then
        local mouse = LP:GetMouse()
        local target = mouse.Target
        if target and target.Parent and target.Parent:FindFirstChild("Humanoid") and target.Parent.Name ~= LP.Name then
            local targetPlayer = Players:FindFirstChild(target.Parent.Name)
            if targetPlayer and (not LP.Team or targetPlayer.Team ~= LP.Team) then
                if mouse1press then pcall(mouse1press) end
                task.wait(triggerDelay)
                if mouse1release then pcall(mouse1release) end
            end
        end
    end
end)

-- =====================================================================
--  HITBOX EXPANDER
-- =====================================================================
local hitbox_original = {}
local hitboxSize = 21
local hitboxTransparency = 6
local HITBOX_PARTS = { "Head", "Torso", "UpperTorso", "LowerTorso" }

local function saveAndExpandChar(char)
    local store = hitbox_original[char]
    if not store then store = {}; hitbox_original[char] = store end
    for _, name in ipairs(HITBOX_PARTS) do
        local part = char:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            if not store[name] then
                store[name] = {
                    Size = part.Size,
                    Transparency = part.Transparency,
                    CanCollide = part.CanCollide,
                    Massless = part.Massless,
                }
            end
            part.CanCollide = false
            part.Massless = true
            part.Transparency = math.clamp(hitboxTransparency / 10, 0, 0.85)
            part.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
        end
    end
end

local function restoreChar(char)
    local store = hitbox_original[char]
    if not store then return end
    for name, props in pairs(store) do
        local part = char:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            part.Size = props.Size
            part.Transparency = props.Transparency
            part.CanCollide = props.CanCollide
            part.Massless = props.Massless
        end
    end
end

local function bindHitboxPlayer(plr)
    plr.CharacterRemoving:Connect(function(char)
        local c = char or plr.Character
        if c then restoreChar(c); hitbox_original[c] = nil end
    end)
end

for _, plr in ipairs(Players:GetPlayers()) do bindHitboxPlayer(plr) end
Players.PlayerAdded:Connect(bindHitboxPlayer)

RunService.Heartbeat:Connect(function()
    local enabled = CFG.Hitbox_Enabled
    hitboxSize = CFG.Hitbox_Size
    hitboxTransparency = CFG.Hitbox_Transparency

    if enabled then
        for _, v in ipairs(Players:GetPlayers()) do
            if v ~= LP and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
                local skipTeam = LP.Team and v.Team == LP.Team
                if skipTeam then
                    restoreChar(v.Character); hitbox_original[v.Character] = nil
                else
                    saveAndExpandChar(v.Character)
                end
            end
        end
        for char in pairs(hitbox_original) do
            if not char.Parent then hitbox_original[char] = nil end
        end
    else
        for char in pairs(hitbox_original) do restoreChar(char) end
        table.clear(hitbox_original)
    end
end)

-- =====================================================================
--  ESP
-- =====================================================================
local ESP_Drawings = {}

local bodyConnections = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
}

local r6Connections = {
    {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
    {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}

local function makeESPObjects()
    local objects = {}
    for i = 1, 14 do
        local line = Drawing.new("Line")
        line.Thickness = 1.5; line.Transparency = 0.8; line.Visible = false
        table.insert(objects, line)
    end
    local headCircle = Drawing.new("Circle")
    headCircle.Thickness = 2; headCircle.NumSides = 12; headCircle.Radius = 4
    headCircle.Filled = true; headCircle.Visible = false
    table.insert(objects, headCircle)
    local tracer = Drawing.new("Line")
    tracer.Thickness = 1; tracer.Transparency = 0.5; tracer.Visible = false
    table.insert(objects, tracer)
    local infoText = Drawing.new("Text")
    infoText.Size = 13; infoText.Center = true; infoText.Outline = true
    infoText.OutlineColor = Color3.fromRGB(0,0,0); infoText.Visible = false
    table.insert(objects, infoText)
    return objects
end

local function hideESP(objects)
    for _, obj in pairs(objects) do pcall(function() obj.Visible = false end) end
end

local function destroyESP(objects)
    for _, obj in pairs(objects) do
        pcall(function() obj.Visible = false end)
        pcall(function() obj:Remove() end)
    end
end

local function createESP(player)
    if player == LP then return end
    if ESP_Drawings[player] then return end
    ESP_Drawings[player] = makeESPObjects()
end

local function clearESP(player)
    if ESP_Drawings[player] then
        destroyESP(ESP_Drawings[player]); ESP_Drawings[player] = nil
    end
end

for _, player in ipairs(Players:GetPlayers()) do createESP(player) end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(clearESP)

RunService.RenderStepped:Connect(function()
    if not CFG.ESP_Enabled then
        for _, objects in pairs(ESP_Drawings) do hideESP(objects) end
        return
    end

    local camPos = Camera.CFrame.Position
    local maxDist = CFG.ESP_MaxDist
    local color = validateColor(CFG.ESP_Color, DEFAULT_COLOR)

    for player, objects in pairs(ESP_Drawings) do
        local char = getChar(player)
        if not player.Parent then
            clearESP(player)
        elseif char and player ~= LP then
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            local hrp      = resolveHRP(char)
            local head     = resolveHead(char)
            local teamSkip = CFG.ESP_TeamCheck and LP.Team and player.Team == LP.Team

            if humanoid and hrp and head and humanoid.Health > 0 and not teamSkip then
                local distance = (hrp.Position - camPos).Magnitude
                if distance <= maxDist then
                    local headPos, headOnScreen = Camera:WorldToViewportPoint(head.Position)
                    local rootPos, rootOnScreen = Camera:WorldToViewportPoint(hrp.Position)

                    if headOnScreen or rootOnScreen then
                        if CFG.ESP_Skeleton then
                            local connections = char:FindFirstChild("UpperTorso") and bodyConnections or r6Connections
                            for i = 1, 14 do
                                local line = objects[i]
                                if not line then break end
                                local connection = connections[i]
                                if connection then
                                    local part1 = char:FindFirstChild(connection[1])
                                    local part2 = char:FindFirstChild(connection[2])
                                    if part1 and part2 then
                                        local pos1, on1 = Camera:WorldToViewportPoint(part1.Position)
                                        local pos2, on2 = Camera:WorldToViewportPoint(part2.Position)
                                        if on1 and on2 then
                                            line.From = Vector2.new(pos1.X, pos1.Y)
                                            line.To = Vector2.new(pos2.X, pos2.Y)
                                            line.Color = color
                                            line.Visible = true
                                        else line.Visible = false end
                                    else line.Visible = false end
                                else line.Visible = false end
                            end
                        else
                            for i = 1, 14 do
                                if objects[i] then objects[i].Visible = false end
                            end
                        end

                        local headCircle = objects[15]
                        if CFG.ESP_HeadDot and headCircle and headOnScreen then
                            headCircle.Position = Vector2.new(headPos.X, headPos.Y)
                            headCircle.Color = color
                            headCircle.Radius = math.clamp(800 / distance, 3, 8)
                            headCircle.Visible = true
                        elseif headCircle then headCircle.Visible = false end

                        local tracer = objects[16]
                        if CFG.ESP_Tracers and tracer and rootOnScreen then
                            tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                            tracer.To = Vector2.new(rootPos.X, rootPos.Y)
                            tracer.Color = color
                            tracer.Visible = true
                        elseif tracer then tracer.Visible = false end

                        local infoText = objects[17]
                        if CFG.ESP_Names and infoText and headOnScreen then
                            infoText.Position = Vector2.new(headPos.X, headPos.Y - 40)
                            infoText.Text = string.format("%s\n[%dHP] [%dm]", player.Name, math.floor(humanoid.Health), math.floor(distance))
                            infoText.Color = color
                            infoText.Visible = true
                        elseif infoText then infoText.Visible = false end
                    else
                        hideESP(objects)
                    end
                else
                    hideESP(objects)
                end
            else
                hideESP(objects)
            end
        end
    end
end)

-- =====================================================================
--  CHAMS (Highlight) + HEALTH BAR
-- =====================================================================
local HighlightByPlayer = {}
local HealthBarByPlayer = {}

local function clearHighlight(player)
    local h = HighlightByPlayer[player]
    if h then pcall(function() h:Destroy() end) end
    HighlightByPlayer[player] = nil
end

local function ensureHighlight(player, char, color)
    local h = HighlightByPlayer[player]
    if h and h.Parent == char then
        h.FillColor = color
        h.OutlineColor = Color3.new(1, 1, 1)
        return h
    end
    if h then pcall(function() h:Destroy() end) end
    h = Instance.new("Highlight")
    h.Name = "KorelonCham_" .. player.Name
    h.Adornee = char
    h.FillTransparency = 0.5
    h.FillColor = color
    h.OutlineTransparency = 0
    h.OutlineColor = Color3.new(1, 1, 1)
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = char
    HighlightByPlayer[player] = h
    return h
end

local function makeHealthBarObjects()
    local bg = Drawing.new("Square")
    bg.Color = Color3.fromRGB(0, 0, 0); bg.Thickness = 1; bg.Filled = true; bg.Visible = false
    local fg = Drawing.new("Square")
    fg.Color = Color3.fromRGB(80, 220, 130); fg.Thickness = 0; fg.Filled = true; fg.Visible = false
    return { bg = bg, fg = fg }
end

local function clearHealthBar(player)
    local b = HealthBarByPlayer[player]
    if b then
        pcall(function() b.bg:Remove() end)
        pcall(function() b.fg:Remove() end)
    end
    HealthBarByPlayer[player] = nil
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LP then HealthBarByPlayer[p] = makeHealthBarObjects() end
end
Players.PlayerAdded:Connect(function(p)
    if p ~= LP then HealthBarByPlayer[p] = makeHealthBarObjects() end
end)
Players.PlayerRemoving:Connect(function(p)
    clearHighlight(p); clearHealthBar(p)
end)

RunService.RenderStepped:Connect(function()
    local espOn = CFG.ESP_Enabled
    local chamsOn = espOn and CFG.ESP_Chams
    local barsOn = espOn and CFG.ESP_HealthBar
    local color = validateColor(CFG.ESP_Color, DEFAULT_COLOR)

    for player, bar in pairs(HealthBarByPlayer) do
        local char = getChar(player)
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and resolveHRP(char)
        local head = char and resolveHead(char)
        local teamSkip = CFG.ESP_TeamCheck and LP.Team and player.Team == LP.Team
        local visible = espOn and char and humanoid and humanoid.Health > 0
            and hrp and head and not teamSkip
            and (hrp.Position - Camera.CFrame.Position).Magnitude <= CFG.ESP_MaxDist

        if visible and chamsOn then
            ensureHighlight(player, char, color)
        else
            clearHighlight(player)
        end

        if visible and barsOn then
            local headPos, headOn = Camera:WorldToViewportPoint(head.Position)
            local hrpPos, hrpOn = Camera:WorldToViewportPoint(hrp.Position)
            if headOn and hrpOn then
                local height = math.abs(hrpPos.Y - headPos.Y)
                if height < 4 then height = 40 end
                local maxHealth = humanoid.MaxHealth
                local pct = math.clamp(humanoid.Health / math.max(maxHealth, 1), 0, 1)
                local width = 4
                local x = headPos.X - (height * 0.35) - 8
                local yTop = headPos.Y - 4
                bar.bg.Size = Vector2.new(width, height + 8)
                bar.bg.Position = Vector2.new(x, yTop)
                bar.bg.Color = Color3.fromRGB(0, 0, 0)
                bar.bg.Visible = true

                bar.fg.Size = Vector2.new(width, (height + 8) * pct)
                bar.fg.Position = Vector2.new(x, yTop + (height + 8) * (1 - pct))
                bar.fg.Color = Color3.fromRGB(80, 220, 130)
                bar.fg.Visible = true
            else
                bar.bg.Visible = false; bar.fg.Visible = false
            end
        else
            bar.bg.Visible = false; bar.fg.Visible = false
        end
    end
end)

-- =====================================================================
--  AIMBOT (sticky)
-- =====================================================================
local AimFOVCircle = Drawing.new("Circle")
AimFOVCircle.Color = Color3.fromRGB(255,200,0); AimFOVCircle.Thickness = 1
AimFOVCircle.Transparency = 0.5; AimFOVCircle.NumSides = 60; AimFOVCircle.Filled = false

local LockIndicator = Drawing.new("Circle")
LockIndicator.Thickness = 2
LockIndicator.Transparency = 0.4; LockIndicator.NumSides = 24; LockIndicator.Filled = false
LockIndicator.Visible = false

RunService.RenderStepped:Connect(function()
    local mousePos = getMousePos()
    AimFOVCircle.Visible = CFG.Aim_Enabled
    if CFG.Aim_Enabled then
        AimFOVCircle.Position = mousePos
        AimFOVCircle.Radius = CFG.Aim_FOV
        AimFOVCircle.Color = validateColor(CFG.Aim_Color, Color3.fromRGB(255,80,80))
    end
end)

local aimKeyCache = { RMB = false, KEY = false }
local aimKeyHeld = false
local AimCache = { target = nil, lastSeen = 0, mode = "Mouse" }

local function aimKeyCode()
    local k = CFG.Aim_Key
    if typeof(k) == "EnumItem" then return k end
    local ok, kc = pcall(function() return Enum.KeyCode[tostring(k)] end)
    if ok and kc then CFG.Aim_Key = kc; return kc end
    return nil
end

local function computeAimMode()
    if CFG.Aim_Mode ~= "Auto" then return CFG.Aim_Mode end
    local hasMouse = (typeof(mousemoverel) == "function")
    local fpsLocked = false
    pcall(function()
        fpsLocked = (Camera.CameraType == Enum.CameraType.Scriptable)
            or (Camera.CameraType == Enum.CameraType.Fixed)
            or (LP.CameraMode == Enum.CameraMode.LockFirstPerson)
    end)
    if fpsLocked then
        if hasMouse then return "Hybrid" else return "Camera" end
    end
    if hasMouse then return "Mouse" end
    return "Camera"
end

AimCache.mode = computeAimMode()
local lastAimModeCheck = tick()

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        aimKeyCache.RMB = true; aimKeyHeld = true
    elseif input.KeyCode == aimKeyCode() then
        aimKeyCache.KEY = true; aimKeyHeld = true
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then aimKeyCache.RMB = false
    elseif input.KeyCode == aimKeyCode() then aimKeyCache.KEY = false end
    if not aimKeyCache.RMB and not aimKeyCache.KEY then
        aimKeyHeld = false
        AimCache.target = nil
        LockIndicator.Visible = false
    end
end)

local humanizePhase = 0
local function humanizeOffset(intensity, dt)
    if intensity <= 0 then return Vector2.zero end
    humanizePhase = humanizePhase + dt * 7.5
    local amp = intensity * 1.6
    return Vector2.new(
        math.sin(humanizePhase * 1.13) * amp + math.sin(humanizePhase * 2.71) * amp * 0.3,
        math.cos(humanizePhase * 1.37) * amp + math.cos(humanizePhase * 3.11) * amp * 0.3
    )
end

RunService.RenderStepped:Connect(function(dt)
    if not CFG.Aim_Enabled or not aimKeyHeld then
        AimCache.target = nil
        LockIndicator.Visible = false
        return
    end

    local now = tick()
    if now - lastAimModeCheck > 0.5 then
        AimCache.mode = computeAimMode()
        lastAimModeCheck = now
    end

    local mousePos = getMousePos()
    local target = AimCache.target
    local lockColor = validateColor(CFG.Aim_Color, Color3.fromRGB(255,80,80))

    local stillAlive = target and target.Parent
        and (target.Parent:FindFirstChildOfClass("Humanoid") == nil
             or target.Parent:FindFirstChildOfClass("Humanoid").Health > 0)

    local targetScreen, targetVisible, targetOnScreen
    if stillAlive then
        targetScreen, targetVisible = worldToScreen(target.Position)
        targetOnScreen = targetVisible and isOnScreen(targetScreen, 60)
    end

    local withinSticky = false
    if stillAlive and targetOnScreen then
        withinSticky = (targetScreen - mousePos).Magnitude <= CFG.Aim_StickyRadius
    end

    local visibleNow = stillAlive and (not CFG.Aim_VisibleOnly or isVisible(target))
    if visibleNow then AimCache.lastSeen = now end

    local keepTarget = stillAlive
        and targetOnScreen
        and (withinSticky
             or (not CFG.Aim_VisibleOnly)
             or visibleNow
             or (now - AimCache.lastSeen) < CFG.Aim_SwitchDelay)

    if not keepTarget then
        AimCache.target = GetClosestTarget(
            CFG.Aim_FOV, CFG.Aim_Part, CFG.Aim_TeamCheck,
            CFG.Aim_VisibleOnly, CFG.Aim_MaxDist, true
        )
        AimCache.lastSeen = now
        target = AimCache.target
        if target then targetScreen, targetVisible = worldToScreen(target.Position) end
    end

    if not target or not targetScreen or not targetVisible then
        LockIndicator.Visible = false
        return
    end

    if CFG.Aim_ShowTarget then
        LockIndicator.Position = targetScreen
        LockIndicator.Radius = 14 + math.sin(now * 6) * 1.5
        LockIndicator.Color = lockColor
        LockIndicator.Visible = true
    else
        LockIndicator.Visible = false
    end

    local dx = targetScreen.X - mousePos.X
    local dy = targetScreen.Y - mousePos.Y
    local dist = math.sqrt(dx*dx + dy*dy)
    if dist < 0.3 then return end

    local smooth = math.clamp(CFG.Aim_Smooth, 0.05, 1)
    local lock   = math.clamp(CFG.Aim_LockStrength, 0.1, 1)
    local strength
    if dist <= CFG.Aim_StickyRadius then
        strength = lock
    else
        strength = math.clamp(CFG.Aim_Strength * (1 - smooth * 0.5), 0.05, 1)
    end

    local moveX = dx * strength
    local moveY = dy * strength

    if CFG.Aim_Humanize > 0 and dist > CFG.Aim_StickyRadius then
        local j = humanizeOffset(CFG.Aim_Humanize, dt)
        moveX = moveX + j.X
        moveY = moveY + j.Y
    end

    if AimCache.mode == "Mouse" then
        if mousemoverel then mousemoverel(moveX, moveY) end
    elseif AimCache.mode == "Camera" then
        local camPos = Camera.CFrame.Position
        local targetCFrame = CFrame.new(camPos, target.Position)
        local alpha = strength * 0.35
        pcall(function() Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, alpha) end)
    else
        if mousemoverel then mousemoverel(moveX, moveY) end
        local camPos = Camera.CFrame.Position
        local targetCFrame = CFrame.new(camPos, target.Position)
        local alpha = strength * 0.15
        pcall(function() Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, alpha) end)
    end
end)

-- =====================================================================
--  FLY
-- =====================================================================
local flySettings = { flyspeed = 50 }
local fly_c, fly_h, fly_bv, fly_bav, fly_cam, flying
local fly_buttons = { W=false, S=false, A=false, D=false, Moving=false }

local function startFly()
    if not LP.Character or not LP.Character.Head or flying then return end
    fly_c = LP.Character
    fly_h = fly_c.Humanoid
    fly_h.PlatformStand = true
    fly_cam = Workspace:WaitForChild('Camera')
    fly_bv = Instance.new("BodyVelocity")
    fly_bav = Instance.new("BodyAngularVelocity")
    fly_bv.Velocity = Vector3.new(0,0,0)
    fly_bv.MaxForce = Vector3.new(10000,10000,10000); fly_bv.P = 1000
    fly_bav.AngularVelocity = Vector3.new(0,0,0)
    fly_bav.MaxTorque = Vector3.new(10000,10000,10000); fly_bav.P = 1000
    fly_bv.Parent = fly_c.Head; fly_bav.Parent = fly_c.Head
    flying = true
    fly_h.Died:Connect(function() flying = false end)
end

local function endFly()
    if not LP.Character or not flying then return end
    fly_h.PlatformStand = false
    if fly_bv then fly_bv:Destroy() end
    if fly_bav then fly_bav:Destroy() end
    flying = false
end

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    for i, _ in pairs(fly_buttons) do
        if i ~= "Moving" and input.KeyCode == Enum.KeyCode[i] then
            fly_buttons[i] = true; fly_buttons.Moving = true
        end
    end
end)
UserInputService.InputEnded:Connect(function(input, gpe)
    if gpe then return end
    local any = false
    for i, _ in pairs(fly_buttons) do
        if i ~= "Moving" then
            if input.KeyCode == Enum.KeyCode[i] then fly_buttons[i] = false end
            if fly_buttons[i] then any = true end
        end
    end
    fly_buttons.Moving = any
end)

local function flySetVec(vec)
    if vec.Magnitude == 0 then return Vector3.zero end
    return vec * (flySettings.flyspeed / vec.Magnitude)
end

RunService.Heartbeat:Connect(function(step)
    flySettings.flyspeed = CFG.Fly_Speed
    if CFG.Fly_Enabled and not flying then startFly()
    elseif not CFG.Fly_Enabled and flying then endFly() end

    if flying and fly_c and fly_c.PrimaryPart then
        local p = fly_c.PrimaryPart.Position
        local cf = fly_cam.CFrame
        local ax, ay, az = cf:toEulerAnglesXYZ()
        fly_c:SetPrimaryPartCFrame(CFrame.new(p.x, p.y, p.z) * CFrame.Angles(ax, ay, az))
        if fly_buttons.Moving then
            local t = Vector3.new()
            if fly_buttons.W then t = t + flySetVec(cf.lookVector) end
            if fly_buttons.S then t = t - flySetVec(cf.lookVector) end
            if fly_buttons.A then t = t - flySetVec(cf.rightVector) end
            if fly_buttons.D then t = t + flySetVec(cf.rightVector) end
            fly_c:TranslateBy(t * step)
        end
    end
end)

-- =====================================================================
--  SPEED
-- =====================================================================
local settings = { WalkSpeed = 16 }
RunService.Stepped:Connect(function(dt)
    settings.WalkSpeed = CFG.WalkSpeed_Value
    if CFG.WalkSpeed_Enabled then
        local character = LP.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        if humanoid and rootPart then
            local VS = humanoid.MoveDirection * settings.WalkSpeed
            rootPart.Velocity = Vector3.new(VS.X, rootPart.Velocity.Y, VS.Z)
        end
    end
end)

-- =====================================================================
--  JUMP + INF JUMP  (jump bug fixed)
-- =====================================================================
local function applyJump(character)
    local humanoid = character:WaitForChild("Humanoid")
    humanoid.UseJumpPower = true
end

LP.CharacterAdded:Connect(applyJump)
if LP.Character then task.spawn(function() applyJump(LP.Character) end) end

RunService.Heartbeat:Connect(function()
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and CFG.JumpPower_Enabled then
        hum.JumpPower = CFG.JumpPower_Value
    end
end)

local IJ = false
RunService.Heartbeat:Connect(function() IJ = CFG.InfJump_Enabled end)
UserInputService.JumpRequest:Connect(function()
    if IJ then
        local char = LP.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
        end
    end
end)

-- =====================================================================
--  ANTI-AIM
-- =====================================================================
local gyro = nil
RunService.Heartbeat:Connect(function()
    local character = LP.Character
    local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

    if CFG.AntiAim_Enabled then
        if humanoidRootPart then
            local spin = humanoidRootPart:FindFirstChild("AntiAimSpin")
            if not spin then
                spin = Instance.new("BodyAngularVelocity")
                spin.Name = "AntiAimSpin"
                spin.AngularVelocity = Vector3.new(0, CFG.AntiAim_Speed, 0)
                spin.MaxTorque = Vector3.new(0, math.huge, 0)
                spin.P = 500000
                spin.Parent = humanoidRootPart
            else
                spin.AngularVelocity = Vector3.new(0, CFG.AntiAim_Speed, 0)
            end
            if not gyro or not gyro.Parent then
                gyro = Instance.new("BodyGyro")
                gyro.Name = "AntiAimGyro"
                gyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                gyro.CFrame = humanoidRootPart.CFrame
                gyro.P = 3000
                gyro.Parent = humanoidRootPart
            end
        end
    else
        if humanoidRootPart then
            local spin = humanoidRootPart:FindFirstChild("AntiAimSpin")
            if spin then spin:Destroy() end
            if gyro then gyro:Destroy(); gyro = nil end
        end
    end
end)

-- =====================================================================
--  INF AMMO
-- =====================================================================
RunService.Heartbeat:Connect(function()
    if CFG.InfAmmoV1_Enabled then
        pcall(function() ReplicatedStorage.wkspc.CurrentCurse.Value = "Infinite Ammo" end)
    else
        pcall(function()
            if ReplicatedStorage:FindFirstChild("wkspc") then
                ReplicatedStorage.wkspc.CurrentCurse.Value = ""
            end
        end)
    end
end)

RunService.Stepped:Connect(function()
    if CFG.InfAmmoV2_Enabled then
        pcall(function()
            LP.PlayerGui.GUI.Client.Variables.ammocount.Value = 99
            LP.PlayerGui.GUI.Client.Variables.ammocount2.Value = 99
        end)
    end
end)

-- =====================================================================
--  WEAPON MODS
-- =====================================================================
local originalValues = { FireRate = {}, ReloadTime = {}, EReloadTime = {}, Auto = {}, Spread = {}, Recoil = {} }

local function setInstantReload(x)
    for _, v in pairs(ReplicatedStorage.Weapons:GetChildren()) do
        if v:FindFirstChild("ReloadTime") then
            if x then
                if not originalValues.ReloadTime[v] then originalValues.ReloadTime[v] = v.ReloadTime.Value end
                v.ReloadTime.Value = 0.01
            elseif originalValues.ReloadTime[v] then v.ReloadTime.Value = originalValues.ReloadTime[v] end
        end
        if v:FindFirstChild("EReloadTime") then
            if x then
                if not originalValues.EReloadTime[v] then originalValues.EReloadTime[v] = v.EReloadTime.Value end
                v.EReloadTime.Value = 0.01
            elseif originalValues.EReloadTime[v] then v.EReloadTime.Value = originalValues.EReloadTime[v] end
        end
    end
end

local function setFastFire(state)
    for _, v in pairs(ReplicatedStorage.Weapons:GetDescendants()) do
        if v.Name == "FireRate" or v.Name == "BFireRate" then
            if state then
                if not originalValues.FireRate[v] then originalValues.FireRate[v] = v.Value end
                v.Value = 0.02
            elseif originalValues.FireRate[v] then v.Value = originalValues.FireRate[v] end
        end
    end
end

local function setForceAuto(state)
    for _, v in pairs(ReplicatedStorage.Weapons:GetDescendants()) do
        if v.Name == "Auto" or v.Name == "AutoFire" or v.Name == "Automatic" or v.Name == "AutoShoot" or v.Name == "AutoGun" then
            if state then
                if not originalValues.Auto[v] then originalValues.Auto[v] = v.Value end
                v.Value = true
            elseif originalValues.Auto[v] then v.Value = originalValues.Auto[v] end
        end
    end
end

local function setNoSpread(state)
    for _, v in pairs(ReplicatedStorage.Weapons:GetDescendants()) do
        if v.Name == "MaxSpread" or v.Name == "Spread" or v.Name == "SpreadControl" then
            if state then
                if not originalValues.Spread[v] then originalValues.Spread[v] = v.Value end
                v.Value = 0
            elseif originalValues.Spread[v] then v.Value = originalValues.Spread[v] end
        end
    end
end

local function setNoRecoil(state)
    for _, v in pairs(ReplicatedStorage.Weapons:GetDescendants()) do
        if v.Name == "RecoilControl" or v.Name == "Recoil" then
            if state then
                if not originalValues.Recoil[v] then originalValues.Recoil[v] = v.Value end
                v.Value = 0
            elseif originalValues.Recoil[v] then v.Value = originalValues.Recoil[v] end
        end
    end
end

RunService.Heartbeat:Connect(function()
    if CFG.InstantReload_Enabled then setInstantReload(true) end
    if CFG.FastFire_Enabled then setFastFire(true) end
    if CFG.ForceAuto_Enabled then setForceAuto(true) end
    if CFG.NoSpread_Enabled then setNoSpread(true) end
    if CFG.NoRecoil_Enabled then setNoRecoil(true) end
end)

-- =====================================================================
--  SPOOF LEVEL
-- =====================================================================
local original_stats = { Score = nil, Kills = nil }
RunService.Heartbeat:Connect(function()
    if CFG.SpoofLevel_Enabled then
        pcall(function()
            local stats = LP.CareerStatsCache
            if not stats then return end
            if not original_stats.Score then original_stats.Score = stats.Score.Value end
            if not original_stats.Kills then original_stats.Kills = stats.Kills.Value end
            stats.Score.Value = 1e18
            stats.Kills.Value = 1e14
        end)
    end
end)

-- =====================================================================
--  SPOOF NAME
-- =====================================================================
local original_names = { GUIName = nil, GUIName2 = nil, KillFeed = {}, WinnerName = nil, ScorecardName = nil }
local runLoop = false
local _spoofLast = false

local function spoofNames()
    local edited_name = CFG.SpoofName_Value or "Korelon"
    local gui = LP.PlayerGui
    pcall(function() gui.GUI_Scorecard.Scorecard.Scrolling.Visible = false end)
    pcall(function() gui.Menew_Main.Container.PlrName.Text = edited_name end)
    pcall(function() gui.Menew_Main.Container.PlrName2.Text = edited_name end)
    for i = 1, 6 do
        pcall(function() Workspace.KillFeed[tostring(i)].Killer.Value = edited_name end)
    end
    pcall(function() gui.GUI.Winner.Visible = false end)
    pcall(function() gui.GUI_Scorecard.Scorecard.PlayerCard.Username.Text = edited_name end)
end

local function restoreNames()
    local gui = LP.PlayerGui
    if original_names.GUIName then pcall(function() gui.Menew_Main.Container.PlrName.Text = original_names.GUIName end) end
    if original_names.GUIName2 then pcall(function() gui.Menew_Main.Container.PlrName2.Text = original_names.GUIName2 end) end
    for i, v in pairs(original_names.KillFeed) do
        pcall(function() Workspace.KillFeed[tostring(i)].Killer.Value = v end)
    end
    if original_names.WinnerName ~= nil then
        pcall(function() gui.GUI.Winner.Visible = original_names.WinnerName end)
    end
    if original_names.ScorecardName then
        pcall(function() gui.GUI_Scorecard.Scorecard.PlayerCard.Username.Text = original_names.ScorecardName end)
    end
end

RunService.Heartbeat:Connect(function()
    local enabled = CFG.SpoofName_Enabled
    if enabled and not _spoofLast then
        runLoop = true
        local gui = LP.PlayerGui
        pcall(function() original_names.GUIName = gui.Menew_Main.Container.PlrName.Text end)
        pcall(function() original_names.GUIName2 = gui.Menew_Main.Container.PlrName2.Text end)
        pcall(function() original_names.WinnerName = gui.GUI.Winner.Visible end)
        pcall(function() original_names.ScorecardName = gui.GUI_Scorecard.Scorecard.PlayerCard.Username.Text end)
        for i = 1, 6 do
            pcall(function() original_names.KillFeed[i] = Workspace.KillFeed[tostring(i)].Killer.Value end)
        end
        task.spawn(function()
            while runLoop and CFG.SpoofName_Enabled do
                pcall(spoofNames)
                task.wait(0.2)
            end
        end)
    elseif not enabled and _spoofLast then
        runLoop = false
        pcall(restoreNames)
    end
    _spoofLast = enabled
end)

-- =====================================================================
--  FOV / TIMESCALE
-- =====================================================================
RunService.Heartbeat:Connect(function()
    pcall(function() LP.Settings.FOV.Value = CFG.FOV_Value end)
end)

RunService.Heartbeat:Connect(function()
    pcall(function() ReplicatedStorage.wkspc.TimeScale.Value = CFG.TimeScale_Value end)
end)

-- =====================================================================
--  SAVE / AUTO-REINJECT
-- =====================================================================
if LP and LP.OnTeleport then
    LP.OnTeleport:Connect(function(state)
        if state == Enum.TeleportState.Started then saveConfig() end
    end)
end
game:BindToClose(function() saveConfig() end)

print("[KorelonWare] WindUI (red) + chams + healthbar + fixed jump loaded.")
