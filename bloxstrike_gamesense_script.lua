--[[
    BloxStrike Full Script - Gamesense UI Inspired
    Features: Aimbot (Configurable), Smooth FOV, Silent Aim (Configurable FOV), 
              ESP Box, ESP Skeleton, ESP Health, Unlock All Skins (Skin Changer)
    Compatibility: Xeno Executor
    UI: Gamesense (Skeet) Inspired - Dark theme, side tabs
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Gamesense UI Library
local TeamSkeetLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/L1ZOT/Team-Skeet/main/lib/Source%20V2.lua"))()
local reg = TeamSkeetLib:RichText(Color3.fromRGB(94, 151, 42)) -- Green color for accents

local Window = TeamSkeetLib:Window({
    Name = "BloxStrike | <font color=\""..reg.."\">Gamesense</font>",
    Folder = "BloxStrikeGamesense",
})

-- Configuration Table
local Config = {
    Aimbot = {
        Enabled = false,
        Smoothness = 0.1,
        FOV = 100,
        TargetPart = "Head",
        ActivationKey = Enum.KeyCode.MouseButton2 -- Default: Right Mouse Button
    },
    SilentAim = {
        Enabled = false,
        FOV = 100,
        HitChance = 100
    },
    ESP = {
        Enabled = false,
        Box = false,
        Skeleton = false,
        Health = false,
        TeamCheck = true,
        Color = Color3.fromRGB(255, 0, 0) -- Red for enemies
    },
    Skins = {
        Enabled = false,
        SelectedKnife = "Butterfly Knife",
        SelectedGlove = "T Glove"
    }
}

-- UI Tabs
local CombatTab = Window:Tab("Combat")
local VisualsTab = Window:Tab("Visuals")
local SkinsTab = Window:Tab("Skins")

-- Combat Tab UI
local AimbotSection = CombatTab:Section("Aimbot")
AimbotSection:Toggle("Enable Aimbot", false, function(value) Config.Aimbot.Enabled = value end)
AimbotSection:Slider("Smoothness", 0.1, 1, Config.Aimbot.Smoothness, function(value) Config.Aimbot.Smoothness = value end)
AimbotSection:Slider("FOV", 10, 500, Config.Aimbot.FOV, function(value) Config.Aimbot.FOV = value end)
AimbotSection:Dropdown("Target Part", {"Head", "Torso", "HumanoidRootPart"}, function(value) Config.Aimbot.TargetPart = value end)
AimbotSection:Bind("Activation Key", Config.Aimbot.ActivationKey, function(key) Config.Aimbot.ActivationKey = key end)

local SilentAimSection = CombatTab:Section("Silent Aim")
SilentAimSection:Toggle("Enable Silent Aim", false, function(value) Config.SilentAim.Enabled = value end)
SilentAimSection:Slider("FOV", 10, 500, Config.SilentAim.FOV, function(value) Config.SilentAim.FOV = value end)
SilentAimSection:Slider("Hit Chance", 0, 100, Config.SilentAim.HitChance, function(value) Config.SilentAim.HitChance = value end)

-- Visuals Tab UI
local ESPSecion = VisualsTab:Section("ESP")
ESPSecion:Toggle("Enable ESP", false, function(value) Config.ESP.Enabled = value end)
ESPSecion:Toggle("Box ESP", false, function(value) Config.ESP.Box = value end)
ESPSecion:Toggle("Skeleton ESP", false, function(value) Config.ESP.Skeleton = value end)
ESPSecion:Toggle("Health ESP", false, function(value) Config.ESP.Health = value end)
ESPSecion:Toggle("Team Check", true, function(value) Config.ESP.TeamCheck = value end)
ESPSecion:Colorpicker("ESP Color", Config.ESP.Color, function(color) Config.ESP.Color = color end)

-- Skins Tab UI
local SkinsSection = SkinsTab:Section("Skin Changer")
SkinsSection:Toggle("Enable Skin Changer", false, function(value) Config.Skins.Enabled = value end)
local Knives = {"Butterfly Knife", "Karambit", "M9 Bayonet", "Flip Knife", "Gut Knife"} -- Example knives
SkinsSection:Dropdown("Select Knife", Knives, function(value) Config.Skins.SelectedKnife = value end)
SkinsSection:Button("Apply Skin", function()
    if not Config.Skins.Enabled then return end
    local camera = workspace.CurrentCamera
    local RS = game:GetService("ReplicatedStorage")
    
    local function getKnife()
        return camera:FindFirstChild("T Knife") or camera:FindFirstChild("CT Knife")
    end

    local currentKnife = getKnife()
    if currentKnife then
        local template = RS.Assets.Weapons:FindFirstChild(Config.Skins.SelectedKnife)
        if template then
            local weaponModel = currentKnife:FindFirstChildOfClass("Model") or currentKnife:FindFirstChildOfClass("Part")
            if weaponModel then
                local currentKnifeMesh = weaponModel:FindFirstChildOfClass("MeshPart") or weaponModel:FindFirstChildOfClass("Part")
                local newKnifeMesh = template:FindFirstChildOfClass("MeshPart") or template:FindFirstChildOfClass("Part")

                if currentKnifeMesh and newKnifeMesh then
                    currentKnifeMesh.MeshId = newKnifeMesh.MeshId
                    currentKnifeMesh.TextureID = newKnifeMesh.TextureID
                    TeamSkeetLib:Prompt({Title = "Skin Changer", Message = "Skin applied client-side! Re-equip to refresh.", Yes = function() end})
                else
                    TeamSkeetLib:Prompt({Title = "Skin Changer", Message = "Could not find mesh parts to apply skin.", Yes = function() end})
                end
            else
                TeamSkeetLib:Prompt({Title = "Skin Changer", Message = "Could not find weapon model to apply skin.", Yes = function() end})
            end
        else
            TeamSkeetLib:Prompt({Title = "Skin Changer", Message = "Selected knife template not found.", Yes = function() end})
        end
    else
        TeamSkeetLib:Prompt({Title = "Skin Changer", Message = "Current knife not found.", Yes = function() end})
    end
end)

-- Helper Functions
local function GetClosestPlayer(fov)
    local closest = nil
    local shortestDistance = fov

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            if Config.ESP.TeamCheck and player.Team == LocalPlayer.Team then continue end
            
            local pos, onScreen = Camera:WorldToViewportPoint(player.Character.HumanoidRootPart.Position)
            if onScreen then
                local distance = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)).Magnitude
                if distance < shortestDistance then
                    closest = player
                    shortestDistance = distance
                end
            end
        end
    end
    return closest
end

-- Aimbot Loop
RunService.RenderStepped:Connect(function()
    local isPressed = false
    if Config.Aimbot.ActivationKey.Name:find("MouseButton") then
        isPressed = UserInputService:IsMouseButtonPressed(Config.Aimbot.ActivationKey)
    else
        isPressed = UserInputService:IsKeyDown(Config.Aimbot.ActivationKey)
    end

    if Config.Aimbot.Enabled and isPressed then
        local target = GetClosestPlayer(Config.Aimbot.FOV)
        if target and target.Character and target.Character:FindFirstChild(Config.Aimbot.TargetPart) then
            local targetPart = target.Character[Config.Aimbot.TargetPart]
            local targetPos = targetPart.Position
            local camPos = Camera.CFrame.Position
            local targetCFrame = CFrame.new(camPos, targetPos)
            Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, Config.Aimbot.Smoothness)
        end
    end
end)

-- Silent Aim Logic (Hooking Metatable)
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    local args = {...}

    if Config.SilentAim.Enabled and method == "FireServer" and (self.Name == "ShootEvent" or self.Name == "Fire") then -- Common shoot event names
        local target = GetClosestPlayer(Config.SilentAim.FOV)
        if target and target.Character and target.Character:FindFirstChild("Head") then
            -- Redirect bullet to head with a hit chance
            if math.random(1, 100) <= Config.SilentAim.HitChance then
                args[1] = target.Character.Head.Position
            end
            return oldNamecall(self, unpack(args))
        end
    end

    return oldNamecall(self, ...)
end)

setreadonly(mt, true)

-- ESP Logic (Using Drawing for Box/Skeleton and TextLabel for Health)
local playerESPTable = {}

local bones = {
    {"Head", "Neck"},
    {"Neck", "UpperTorso"},
    {"UpperTorso", "RightShoulder"},
    {"RightShoulder", "RightUpperArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},
    {"UpperTorso", "LeftShoulder"},
    {"LeftShoulder", "LeftUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "LowerTorso"},
    {"LowerTorso", "RightHip"},
    {"RightHip", "RightUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"},
    {"LowerTorso", "LeftHip"},
    {"LeftHip", "LeftUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
}

local function SetupPlayerESP(player)
    if playerESPTable[player.UserId] then return end
    local espData = {Box = Drawing.new("Square"), Skeleton = {}, HealthText = Instance.new("TextLabel")}

    -- Box ESP
    espData.Box.Visible = false
    espData.Box.Color = Config.ESP.Color
    espData.Box.Thickness = 1
    espData.Box.Transparency = 1
    espData.Box.Filled = false

    -- Skeleton ESP
    for i = 1, #bones do
        espData.Skeleton[i] = Drawing.new("Line")
        espData.Skeleton[i].Visible = false
        espData.Skeleton[i].Color = Config.ESP.Color
        espData.Skeleton[i].Thickness = 1
        espData.Skeleton[i].Transparency = 1
    end

    -- Health ESP
    espData.HealthText.Parent = game.CoreGui
    espData.HealthText.BackgroundTransparency = 1
    espData.HealthText.Size = UDim2.new(0, 100, 0, 20)
    espData.HealthText.Font = Enum.Font.SourceSansBold
    espData.HealthText.TextSize = 14
    espData.HealthText.TextColor3 = Color3.fromRGB(0, 255, 0)
    espData.HealthText.TextStrokeTransparency = 0
    espData.HealthText.ZIndex = 10
    espData.HealthText.Visible = false

    playerESPTable[player.UserId] = espData

    RunService.RenderStepped:Connect(function()
        if not Config.ESP.Enabled then
            espData.Box.Visible = false
            for _, line in pairs(espData.Skeleton) do line.Visible = false end
            espData.HealthText.Visible = false
            return
        end

        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player ~= LocalPlayer then
            local rootPart = player.Character.HumanoidRootPart
            local pos, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
            
            local isTeamMate = Config.ESP.TeamCheck and player.Team == LocalPlayer.Team

            -- Box ESP
            if onScreen and Config.ESP.Box and not isTeamMate then
                local headPos, headOnScreen = Camera:WorldToViewportPoint(player.Character.Head.Position)
                local footPos, footOnScreen = Camera:WorldToViewportPoint(rootPart.Position - Vector3.new(0, rootPart.Size.Y/2, 0))

                if headOnScreen and footOnScreen then
                    local height = math.abs(headPos.Y - footPos.Y)
                    local width = height * 0.6 -- Approximate width
                    espData.Box.Size = Vector2.new(width, height)
                    espData.Box.Position = Vector2.new(pos.X - width / 2, headPos.Y)
                    espData.Box.Visible = true
                    espData.Box.Color = Config.ESP.Color
                else
                    espData.Box.Visible = false
                end
            else
                espData.Box.Visible = false
            end

            -- Skeleton ESP
            if Config.ESP.Skeleton and not isTeamMate then
                local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    local boneIndex = 1
                    for _, bonePair in pairs(bones) do
                        local part1 = player.Character:FindFirstChild(bonePair[1], true)
                        local part2 = player.Character:FindFirstChild(bonePair[2], true)

                        if part1 and part2 then
                            local pos1, onScreen1 = Camera:WorldToViewportPoint(part1.Position)
                            local pos2, onScreen2 = Camera:WorldToViewportPoint(part2.Position)

                            if onScreen1 and onScreen2 then
                                espData.Skeleton[boneIndex].From = Vector2.new(pos1.X, pos1.Y)
                                espData.Skeleton[boneIndex].To = Vector2.new(pos2.X, pos2.Y)
                                espData.Skeleton[boneIndex].Visible = true
                                espData.Skeleton[boneIndex].Color = Config.ESP.Color
                            else
                                espData.Skeleton[boneIndex].Visible = false
                            end
                        else
                            espData.Skeleton[boneIndex].Visible = false
                        end
                        boneIndex = boneIndex + 1
                    end
                else
                    for _, line in pairs(espData.Skeleton) do line.Visible = false end
                end
            else
                for _, line in pairs(espData.Skeleton) do line.Visible = false end
            end

            -- Health ESP
            if onScreen and Config.ESP.Health and not isTeamMate then
                local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    espData.HealthText.Text = tostring(math.floor(humanoid.Health)) .. " HP"
                    espData.HealthText.Position = UDim2.new(0, pos.X - espData.HealthText.Size.X.Offset / 2, 0, pos.Y + height / 2 + 5)
                    espData.HealthText.Visible = true
                    if humanoid.Health < 30 then
                        espData.HealthText.TextColor3 = Color3.fromRGB(255, 0, 0)
                    elseif humanoid.Health < 60 then
                        espData.HealthText.TextColor3 = Color3.fromRGB(255, 255, 0)
                    else
                        espData.HealthText.TextColor3 = Color3.fromRGB(0, 255, 0)
                    end
                else
                    espData.HealthText.Visible = false
                end
            else
                espData.HealthText.Visible = false
            end
        else
            espData.Box.Visible = false
            for _, line in pairs(espData.Skeleton) do line.Visible = false end
            espData.HealthText.Visible = false
        end
    end)
end

for _, player in pairs(Players:GetPlayers()) do
    SetupPlayerESP(player)
end
Players.PlayerAdded:Connect(SetupPlayerESP)
Players.PlayerRemoving:Connect(function(player)
    local espData = playerESPTable[player.UserId]
    if espData then
        espData.Box:Remove()
        for _, line in pairs(espData.Skeleton) do
            line:Remove()
        end
        espData.HealthText:Destroy()
        playerESPTable[player.UserId] = nil
    end
end)

-- Notification on script load
TeamSkeetLib:Prompt({Title = "BloxStrike Gamesense", Message = "Script Loaded! Press INSERT to open/close UI.", Yes = function() end})
