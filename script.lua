-- Join Discord For More Open Sources, Coming Soon https://discord.gg/axonic

repeat task.wait() until game:IsLoaded()

local players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local workspace = game:GetService("Workspace")
local tweens = game:GetService("TweenService")
local runService = game:GetService("RunService")
local player = players.LocalPlayer or players.PlayerAdded:Wait()
local enemies = workspace:WaitForChild("Enemies")
local env = (getgenv and getgenv()) or _G

if type(env.AxonicRawBloxFruitsStop) == "function" then
    env.AxonicRawBloxFruitsStop()
end

local sea = ({
    [2753915549] = "sea1", [85211729168715] = "sea1",
    [4442272183] = "sea2", [79091703265657] = "sea2",
    [7449423635] = "sea3", [100117331123089] = "sea3",
})[game.PlaceId]
if not sea then return end

local comm = storage:WaitForChild("Remotes"):WaitForChild("CommF_")
local net = storage:WaitForChild("Modules"):WaitForChild("Net")
local registerAttack = net:FindFirstChild("RE/RegisterAttack") or net:FindFirstChild("RegisterAttack")
local registerHit = net:FindFirstChild("RE/RegisterHit") or net:FindFirstChild("RegisterHit")

pcall(function() comm:InvokeServer("SetTeam", "Pirates") end)

local running = true
local speed = 75
local range = 65
local offset = Vector3.new(20, 25, 0)

local styles = {
    ["combat"] = true, ["dark step"] = true, ["black leg"] = true,
    ["electric"] = true, ["water kung fu"] = true, ["dragon breath"] = true,
    ["superhuman"] = true, ["death step"] = true, ["sharkman karate"] = true,
    ["electric claw"] = true, ["dragon talon"] = true, ["godhuman"] = true,
    ["sanguine art"] = true,
}

local function melee(tool)
    if not tool or not tool:IsA("Tool") then return false end
    if styles[tool.Name:lower()] then return true end
    local category = tostring(tool:GetAttribute("WeaponType") or tool.ToolTip or ""):lower()
    return category == "melee" or category == "fighting style"
end

local function equipMelee()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 or melee(character:FindFirstChildOfClass("Tool")) then return end

    local bag = player:FindFirstChildOfClass("Backpack")
    if not bag then return end
    local choice
    for _, tool in ipairs(bag:GetChildren()) do
        if melee(tool) then
            choice = tool
            if tool.Name:lower() == "combat" then break end
        end
    end
    if choice then humanoid:EquipTool(choice) end
end

local function characterRoot()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if humanoid and humanoid.Health > 0 then return root end
end

local function attack(mob)
    local root = characterRoot()
    local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
    if not root or not mob or not tool or not melee(tool) then return end
    if not registerAttack or not registerHit then return end

    local hits, primary, closest = {}, nil, math.huge
    for _, enemy in ipairs(enemies:GetChildren()) do
        if enemy.Name == mob.Name and enemy:IsA("Model") then
            local humanoid = enemy:FindFirstChildOfClass("Humanoid")
            local targetRoot = enemy:FindFirstChild("HumanoidRootPart")
            if humanoid and humanoid.Health > 0 and targetRoot then
                local distance = (targetRoot.Position - root.Position).Magnitude
                if distance <= range then
                    if distance < closest then
                        closest = distance
                        primary = enemy:FindFirstChild("Head") or targetRoot
                    end
                    for _, part in ipairs(enemy:GetChildren()) do
                        if part:IsA("BasePart") then
                            hits[#hits + 1] = {enemy, part}
                        end
                    end
                end
            end
        end
    end
    if primary then
        pcall(function()
            registerAttack:FireServer(0.0001)
            registerHit:FireServer(primary, hits)
        end)
    end
end

local quests = {
    sea1 = {
        {min = 1, max = 9, mob = "Bandit", id = "BanditQuest1", index = 1, position = CFrame.new(1045.96, 27.00, 1560.82)},
        {min = 10, max = 14, mob = "Monkey", id = "JungleQuest", index = 1, position = CFrame.new(-1448.51, 67.85, 11.46)},
        {min = 15, max = 29, mob = "Gorilla", id = "JungleQuest", index = 2, position = CFrame.new(-1129.88, 40.46, -525.42)},
        {min = 30, max = 39, mob = "Pirate", id = "BuggyQuest1", index = 1, position = CFrame.new(-1103.51, 13.75, 3896.09)},
        {min = 40, max = 59, mob = "Brute", id = "BuggyQuest1", index = 2, position = CFrame.new(-1140.08, 14.80, 4322.92)},
        {min = 60, max = 74, mob = "Desert Bandit", id = "DesertQuest", index = 1, position = CFrame.new(924.79, 6.44, 4481.58)},
        {min = 75, max = 89, mob = "Desert Officer", id = "DesertQuest", index = 2, position = CFrame.new(1608.28, 8.61, 4371.00)},
        {min = 90, max = 99, mob = "Snow Bandit", id = "SnowQuest", index = 1, position = CFrame.new(1354.34, 87.27, -1393.94)},
        {min = 100, max = 119, mob = "Snowman", id = "SnowQuest", index = 2, position = CFrame.new(1201.64, 144.57, -1550.06)},
        {min = 120, max = 149, mob = "Chief Petty Officer", id = "MarineQuest2", index = 1, position = CFrame.new(-4881.23, 22.65, 4273.75)},
        {min = 150, max = 174, mob = "Sky Bandit", id = "SkyQuest", index = 1, position = CFrame.new(-4953.20, 295.74, -2899.22)},
        {min = 175, max = 189, mob = "Dark Master", id = "SkyQuest", index = 2, position = CFrame.new(-5259.84, 391.39, -2229.03)},
        {min = 190, max = 209, mob = "Prisoner", id = "PrisonerQuest", index = 1, position = CFrame.new(5098.97, -0.32, 474.23)},
        {min = 210, max = 249, mob = "Dangerous Prisoner", id = "PrisonerQuest", index = 2, position = CFrame.new(5654.56, 15.63, 866.29)},
        {min = 250, max = 274, mob = "Toga Warrior", id = "ColosseumQuest", index = 1, position = CFrame.new(-1820.21, 51.68, -2740.66)},
        {min = 275, max = 299, mob = "Gladiator", id = "ColosseumQuest", index = 2, position = CFrame.new(-1292.83, 56.38, -3339.03)},
        {min = 300, max = 324, mob = "Military Soldier", id = "MagmaQuest", index = 1, position = CFrame.new(-5411.16, 11.08, 8454.29)},
        {min = 325, max = 374, mob = "Military Spy", id = "MagmaQuest", index = 2, position = CFrame.new(-5802.86, 86.26, 8828.85)},
        {min = 375, max = 399, mob = "Fishman Warrior", id = "FishmanQuest", index = 1, position = CFrame.new(60878.30, 18.48, 1543.75)},
        {min = 400, max = 449, mob = "Fishman Commando", id = "FishmanQuest", index = 2, position = CFrame.new(61922.63, 18.48, 1493.93)},
        {min = 450, max = 474, mob = "God's Guard", id = "SkyExp1Quest", index = 1, position = CFrame.new(-4710.04, 845.27, -1927.30)},
        {min = 475, max = 524, mob = "Shanda", id = "SkyExp1Quest", index = 2, position = CFrame.new(-7678.48, 5566.40, -497.21)},
        {min = 525, max = 549, mob = "Royal Squad", id = "SkyExp2Quest", index = 1, position = CFrame.new(-7624.25, 5658.13, -1467.35)},
        {min = 550, max = 624, mob = "Royal Soldier", id = "SkyExp2Quest", index = 2, position = CFrame.new(-7836.75, 5645.66, -1790.62)},
        {min = 625, max = 649, mob = "Galley Pirate", id = "FountainQuest", index = 1, position = CFrame.new(5551.02, 78.90, 3930.41)},
        {min = 650, max = math.huge, mob = "Galley Captain", id = "FountainQuest", index = 2, position = CFrame.new(5441.95, 42.50, 4950.09)},
    },

    sea2 = {
        {min = 700, max = 724, mob = "Raider", id = "Area1Quest", index = 1, position = CFrame.new(-728.32, 52.77, 2345.77)},
        {min = 725, max = 774, mob = "Mercenary", id = "Area1Quest", index = 2, position = CFrame.new(-1004.32, 80.15, 1424.61)},
        {min = 775, max = 799, mob = "Swan Pirate", id = "Area2Quest", index = 1, position = CFrame.new(1068.66, 137.61, 1322.10)},
        {min = 800, max = 874, mob = "Factory Staff", id = "Area2Quest", index = 2, position = CFrame.new(73.07, 81.86, -27.47)},
        {min = 875, max = 899, mob = "Marine Lieutenant", id = "MarineQuest3", index = 1, position = CFrame.new(-2821.37, 75.89, -3070.08)},
        {min = 900, max = 949, mob = "Marine Captain", id = "MarineQuest3", index = 2, position = CFrame.new(-1861.23, 80.17, -3254.69)},
        {min = 950, max = 974, mob = "Zombie", id = "ZombieQuest", index = 1, position = CFrame.new(-5657.77, 78.96, -928.68)},
        {min = 975, max = 999, mob = "Vampire", id = "ZombieQuest", index = 2, position = CFrame.new(-6037.66, 32.18, -1340.65)},
        {min = 1000, max = 1049, mob = "Snow Trooper", id = "SnowMountainQuest", index = 1, position = CFrame.new(549.14, 427.38, -5563.69)},
        {min = 1050, max = 1099, mob = "Winter Warrior", id = "SnowMountainQuest", index = 2, position = CFrame.new(1142.74, 475.63, -5199.41)},
        {min = 1100, max = 1124, mob = "Lab Subordinate", id = "IceSideQuest", index = 1, position = CFrame.new(-5707.47, 15.95, -4513.39)},
        {min = 1125, max = 1174, mob = "Horned Warrior", id = "IceSideQuest", index = 2, position = CFrame.new(-6341.36, 15.95, -5723.16)},
        {min = 1175, max = 1199, mob = "Magma Ninja", id = "FireSideQuest", index = 1, position = CFrame.new(-5449.67, 76.65, -5808.20)},
        {min = 1200, max = 1249, mob = "Lava Pirate", id = "FireSideQuest", index = 2, position = CFrame.new(-5213.33, 49.73, -4701.45)},
        {min = 1250, max = 1274, mob = "Ship Deckhand", id = "ShipQuest1", index = 1, position = CFrame.new(1206.05859, 149.568085, 33092.4883)},
        {min = 1275, max = 1299, mob = "Ship Engineer", id = "ShipQuest1", index = 2, position = CFrame.new(1036.78174, 64.2843781, 33074.1406)},
        {min = 1300, max = 1324, mob = "Ship Steward", id = "ShipQuest2", index = 1, position = CFrame.new(1006.87549, 149.008331, 33366.9531)},
        {min = 1325, max = 1349, mob = "Ship Officer", id = "ShipQuest2", index = 2, position = CFrame.new(1182.53186, 204.897339, 33445.6094)},
        {min = 1350, max = 1374, mob = "Arctic Warrior", id = "FrostQuest", index = 1, position = CFrame.new(5966.24, 62.97, -6179.38)},
        {min = 1375, max = 1424, mob = "Snow Lurker", id = "FrostQuest", index = 2, position = CFrame.new(5407.07, 69.19, -6880.88)},
        {min = 1425, max = 1450, mob = "Sea Soldier", id = "ForgottenQuest", index = 1, position = CFrame.new(-2898.77637, 27.0079823, -9776.4082)},
        {min = 1450, max = math.huge, mob = "Water Fighter", id = "ForgottenQuest", index = 2, position = CFrame.new(-3309.07349, 325.16803, -10422.4375)}
    },

    sea3 = {
        {min = 1500, max = 1524, mob = "Pirate Millionaire", id = "PiratePortQuest", index = 1, position = CFrame.new(-246.00, 47.31, 5584.10)},
        {min = 1525, max = 1574, mob = "Pistol Billionaire", id = "PiratePortQuest", index = 2, position = CFrame.new(-187.33, 86.24, 6013.51)},
        {min = 1575, max = 1599, mob = "Dragon Crew Warrior", id = "DragonCrewQuest", index = 1, position = CFrame.new(7014.84, 196.36, -1024.29)},
        {min = 1600, max = 1624, mob = "Dragon Crew Archer", id = "DragonCrewQuest", index = 2, position = CFrame.new(6792.60, 535.42, 454.47)},
        {min = 1625, max = 1649, mob = "Hydra Enforcer", id = "VenomCrewQuest", index = 1, position = CFrame.new(4704.02, 1043.86, 679.61)},
        {min = 1650, max = 1699, mob = "Venomous Assailant", id = "VenomCrewQuest", index = 2, position = CFrame.new(4731.27, 1090.17, 1078.17)},
        {min = 1700, max = 1724, mob = "Marine Commodore", id = "MarineTreeIsland", index = 1, position = CFrame.new(2286.00, 73.13, -7159.80)},
        {min = 1725, max = 1774, mob = "Marine Rear Admiral", id = "MarineTreeIsland", index = 2, position = CFrame.new(3656.77, 160.52, -7001.59)},
        {min = 1775, max = 1824, mob = "Fishman Raider", id = "DeepForestIsland3", index = 1, position = CFrame.new(-10407.52, 331.76, -8368.51)},
        {min = 1825, max = 1849, mob = "Forest Pirate", id = "DeepForestIsland", index = 1, position = CFrame.new(-13274.47, 332.37, -7769.58)},
        {min = 1850, max = 1899, mob = "Mythological Pirate", id = "DeepForestIsland", index = 2, position = CFrame.new(-13680.60, 501.08, -6991.18)},
        {min = 1900, max = 1924, mob = "Jungle Pirate", id = "DeepForestIsland2", index = 1, position = CFrame.new(-12256.16, 331.73, -10485.83)},
        {min = 1925, max = 1974, mob = "Musketeer Pirate", id = "DeepForestIsland2", index = 2, position = CFrame.new(-13457.90, 391.54, -9859.17)},
        {min = 1975, max = 1999, mob = "Reborn Skeleton", id = "HauntedQuest1", index = 1, position = CFrame.new(-8763.72, 165.72, 6159.86)},
        {min = 2000, max = 2024, mob = "Living Zombie", id = "HauntedQuest1", index = 2, position = CFrame.new(-10144.13, 138.62, 5838.08)},
        {min = 2025, max = 2049, mob = "Demonic Soul", id = "HauntedQuest2", index = 1, position = CFrame.new(-9505.87, 172.10, 6158.99)},
        {min = 2050, max = 2074, mob = "Posessed Mummy", id = "HauntedQuest2", index = 2, position = CFrame.new(-9582.02, 6.25, 6205.47)},
        {min = 2075, max = 2099, mob = "Peanut Scout", id = "NutsIslandQuest", index = 1, position = CFrame.new(-2143.24, 47.72, -10029.99)},
        {min = 2100, max = 2124, mob = "Peanut President", id = "NutsIslandQuest", index = 2, position = CFrame.new(-1859.35, 38.10, -10422.42)},
        {min = 2125, max = 2149, mob = "Ice Cream Chef", id = "IceCreamIslandQuest", index = 1, position = CFrame.new(-872.24, 65.81, -10919.95)},
        {min = 2150, max = 2199, mob = "Ice Cream Commander", id = "IceCreamIslandQuest", index = 2, position = CFrame.new(-558.06, 112.04, -11290.77)},
        {min = 2200, max = 2224, mob = "Cookie Crafter", id = "CakeQuest1", index = 1, position = CFrame.new(-2374.13, 37.79, -12125.30)},
        {min = 2225, max = 2249, mob = "Cake Guard", id = "CakeQuest1", index = 2, position = CFrame.new(-1598.30, 43.77, -12244.58)},
        {min = 2250, max = 2274, mob = "Baking Staff", id = "CakeQuest2", index = 1, position = CFrame.new(-1887.80, 77.61, -12998.35)},
        {min = 2275, max = 2299, mob = "Head Baker", id = "CakeQuest2", index = 2, position = CFrame.new(-2216.18, 82.88, -12869.29)},
        {min = 2300, max = 2324, mob = "Cocoa Warrior", id = "ChocQuest1", index = 1, position = CFrame.new(-21.55, 80.57, -12352.38)},
        {min = 2325, max = 2349, mob = "Chocolate Bar Battler", id = "ChocQuest1", index = 2, position = CFrame.new(582.59, 77.18, -12463.16)},
        {min = 2350, max = 2374, mob = "Sweet Thief", id = "ChocQuest2", index = 1, position = CFrame.new(165.18, 76.05, -12600.83)},
        {min = 2375, max = 2399, mob = "Candy Rebel", id = "ChocQuest2", index = 2, position = CFrame.new(134.86, 77.24, -12876.54)},
        {min = 2400, max = 2449, mob = "Candy Pirate", id = "CandyQuest1", index = 1, position = CFrame.new(-1310.50, 26.01, -14562.40)},
        {min = 2450, max = 2474, mob = "Isle Outlaw", id = "TikiQuest1", index = 1, position = CFrame.new(-16303.14, 188.16, -268.92)},
        {min = 2475, max = 2524, mob = "Island Boy", id = "TikiQuest1", index = 2, position = CFrame.new(-16303.14, 188.16, -268.92)},
        {min = 2525, max = 2549, mob = "Isle Champion", id = "TikiQuest2", index = 2, position = CFrame.new(-16748.46, 94.38, 1129.71)},
        {min = 2550, max = 2599, mob = "Serpent Hunter", id = "TikiQuest3", index = 1, position = CFrame.new(-16959.27, 110.61, 1669.60)},
        {min = 2600, max = 2624, mob = "Reef Bandit", id = "SubmergedQuest1", index = 1, position = CFrame.new(11106, -2058, 9154)},
        {min = 2625, max = 2649, mob = "Coral Pirate", id = "SubmergedQuest1", index = 2, position = CFrame.new(10655, -2018, 9254)},
        {min = 2650, max = 2674, mob = "Sea Chanter", id = "SubmergedQuest2", index = 1, position = CFrame.new(10699, -1988, 9995)},
        {min = 2675, max = 2699, mob = "Ocean Prophet", id = "SubmergedQuest2", index = 2, position = CFrame.new(11110, -1950, 10128)},
        {min = 2700, max = math.huge, mob = "Grand Devotee", id = "SubmergedQuest3", index = 2, position = CFrame.new(9577, -1928, 9936)},
    }
}


local function level()
    local data = player:FindFirstChild("Data")
    local value = data and data:FindFirstChild("Level")
    return value and value.Value or 1
end

local function currentQuest()
    local currentLevel = level()
    for _, quest in ipairs(quests[sea]) do
        if currentLevel >= quest.min and currentLevel <= quest.max then
            return quest
        end
    end
end

local function questShown()
    local gui = player:FindFirstChildOfClass("PlayerGui")
    local main = gui and gui:FindFirstChild("Main")
    local frame = main and main:FindFirstChild("Quest")
    return frame and frame.Visible
end

local lastQuest
local function startQuest(quest)
    local key = quest.id .. ":" .. quest.index
    if lastQuest == key and questShown() then return end
    local ok = pcall(function()
        comm:InvokeServer("StartQuest", quest.id, quest.index)
    end)
    if ok then lastQuest = key end
end

local function findMob(name)
    local root = characterRoot()
    if not root then return end
    local closest, target, prefix = math.huge, nil, name .. " ["
    for _, mob in ipairs(enemies:GetChildren()) do
        if mob.Name == name or mob.Name:sub(1, #prefix) == prefix then
            local humanoid = mob:FindFirstChildOfClass("Humanoid")
            local part = mob:FindFirstChild("HumanoidRootPart")
            if humanoid and part and humanoid.Health > 0 then
                local distance = (part.Position - root.Position).Magnitude
                if distance < closest then
                    closest, target = distance, mob
                end
            end
        end
    end
    return target
end

local function moveTo(quest, mob)
    local root = characterRoot()
    if not root then return end

    while running and root.Parent and characterRoot() == root and currentQuest() == quest do
        local targetRoot = mob and mob:FindFirstChild("HumanoidRootPart")
        local targetHumanoid = mob and mob:FindFirstChildOfClass("Humanoid")
        if mob and (not targetRoot or not targetHumanoid or targetHumanoid.Health <= 0) then break end

        local goal = (targetRoot and targetRoot.Position or quest.position.Position) + offset
        local direction = goal - root.Position
        local distance = direction.Magnitude
        if distance <= 5 then
            if mob then attack(mob) end
            break
        end

        local length = math.min(distance, 50)
        local nextPosition = root.Position + direction.Unit * length
        local tween = tweens:Create(root, TweenInfo.new(length / speed, Enum.EasingStyle.Linear), {
            CFrame = CFrame.new(nextPosition)
        })
        local done = false
        local connection = tween.Completed:Connect(function() done = true end)
        tween:Play()

        repeat
            task.wait(0.12)
            if mob then attack(mob) end
        until done or not running or characterRoot() ~= root or currentQuest() ~= quest
            or (mob and (not mob.Parent or targetHumanoid.Health <= 0))

        if not done then tween:Cancel() end
        connection:Disconnect()
        if not running or characterRoot() ~= root then break end
    end
end

local noclip = runService.Stepped:Connect(function()
    if not running or not player.Character then return end
    for _, part in ipairs(player.Character:GetDescendants()) do
        if part:IsA("BasePart") then part.CanCollide = false end
    end
end)

local discordGui
local viewportConnection

local function makeDiscordCard()
    local gui = Instance.new("ScreenGui")
    gui.Name = "AxonicDiscordCard"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 100
    gui.Parent = player:WaitForChild("PlayerGui")
    discordGui = gui

    local scale = Instance.new("UIScale")
    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(340, 188)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.BackgroundColor3 = Color3.fromRGB(21, 24, 31)
    panel.BorderSizePixel = 0
    panel.Parent = gui
    scale.Parent = panel
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 6)

    print("Join Discord For More Open Sourced Scripts uhhhh https://discord.gg/axonic")

    local border = Instance.new("UIStroke")
    border.Color = Color3.fromRGB(52, 58, 70)
    border.Thickness = 1
    border.Parent = panel

    local function label(text, y, height, size, color, bold)
        local item = Instance.new("TextLabel")
        item.Size = UDim2.new(1, -32, 0, height)
        item.Position = UDim2.new(0, 16, 0, y)
        item.BackgroundTransparency = 1
        item.Text = text
        item.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
        item.TextSize = size
        item.TextColor3 = color
        item.TextXAlignment = Enum.TextXAlignment.Center
        item.Parent = panel
        return item
    end

    label("AXONIC", 13, 20, 12, Color3.fromRGB(165, 174, 190), true)
    label("Join Discord Axonic", 49, 28, 20, Color3.fromRGB(242, 244, 248), true)
    label("Join Discord for more open source scripts", 84, 22, 13, Color3.fromRGB(168, 176, 192), false)

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -36, 0, 40)
    button.Position = UDim2.new(0, 18, 1, -54)
    button.BackgroundColor3 = Color3.fromRGB(67, 77, 96)
    button.TextColor3 = Color3.fromRGB(248, 250, 252)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 14
    button.Text = "Copy Invite Link"
    button.AutoButtonColor = true
    button.BorderSizePixel = 0
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)
    button.MouseButton1Click:Connect(function()
        if type(setclipboard) == "function" then
            setclipboard("https://discord.gg/axonic")
            button.Text = "Copied!"
        else
            button.Text = "discord.gg/axonic"
        end
    end)

    local close = Instance.new("TextButton")
    close.Size = UDim2.fromOffset(26, 26)
    close.Position = UDim2.new(1, -32, 0, 8)
    close.BackgroundTransparency = 1
    close.Text = "×"
    close.TextSize = 19
    close.TextColor3 = Color3.fromRGB(165, 174, 190)
    close.Font = Enum.Font.Gotham
    close.Parent = panel
    close.MouseButton1Click:Connect(function()
        gui:Destroy()
        discordGui = nil
    end)

    local camera = workspace.CurrentCamera
    if camera then
        local function resize()
            local size = camera.ViewportSize
            scale.Scale = math.min(1, size.X / 395, size.Y / 250)
        end
        viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
        resize()
    end
end

makeDiscordCard()

task.spawn(function()
    while running do
        task.wait(0.15)
        local root = characterRoot()
        local quest = currentQuest()
        if root and quest then
            equipMelee()
            startQuest(quest)
            local mob = findMob(quest.mob)
            if mob then
                moveTo(quest, mob)
            else
                moveTo(quest)
            end
        end
    end
end)

env.AxonicRawBloxFruitsStop = function()
    running = false
    noclip:Disconnect()
    if viewportConnection then viewportConnection:Disconnect() end
    if discordGui then discordGui:Destroy() end
end