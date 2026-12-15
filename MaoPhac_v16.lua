--[[
   =========================================================================
    MAOPHAC HUB v16 — BẢN HỢP NHẤT THUẦN VIỆT & LIQUID GLASS 2.0 (UPDATE 30)
    Đã sửa triệt để lỗi không hiện UI trên Arceus X NEO / Delta / Mobile
    - Khởi tạo an toàn: SafeService + Kiểm thử ghi CoreGui + Fallback PlayerGui
    - Giao diện: Liquid Glass 2.0 (10 Tab Thuần Việt + Thanh Nhảy Nhanh Ngang)
    - Chiến đấu: Fast Attack SessionID chuẩn U30 + M1 Trái + Xả chiêu chạm Mobile
    - Di chuyển: Bộ điều phối ưu tiên 1 luồng + Stepped NoClip + Tween mượt
    - Nhiệm vụ: Đủ 90 mốc Cấp 1 -> 2800 (gồm Đảo Chìm) + 40 Bí Mật Đảo Sea 1
   =========================================================================
]]

if not game:IsLoaded() then
   game.Loaded:Wait()
end

local getgenv = getgenv or function() return _G end

pcall(function()
   if getgenv().MaoPhacV16_Cleanup then getgenv().MaoPhacV16_Cleanup() end
   if getgenv().MaoPhacV15_Cleanup then getgenv().MaoPhacV15_Cleanup() end
   if getgenv().MaoPhacV14_Cleanup then getgenv().MaoPhacV14_Cleanup() end
   if getgenv().MaoPhac and getgenv().MaoPhac.Unload then getgenv().MaoPhac.Unload() end
end)

getgenv().MaoPhacV16_Loaded = true

local function SafeService(name)
   local ok, svc = pcall(function() return game:GetService(name) end)
   if not ok or not svc then return nil end
   if type(cloneref) == "function" then
       local cOk, cSvc = pcall(cloneref, svc)
       if cOk and cSvc then return cSvc end
   end
   return svc
end

local Svc = {
   Players = SafeService("Players"),
   RunService = SafeService("RunService"),
   TweenService = SafeService("TweenService"),
   ReplicatedStorage = SafeService("ReplicatedStorage"),
   UserInputService = SafeService("UserInputService"),
   VirtualUser = SafeService("VirtualUser"),
   HttpService = SafeService("HttpService"),
   Lighting = SafeService("Lighting"),
   Stats = SafeService("Stats"),
   TeleportService = SafeService("TeleportService"),
   CollectionService = SafeService("CollectionService"),
   Workspace = SafeService("Workspace"),
   CoreGui = SafeService("CoreGui"),
}

local Players = Svc.Players
repeat task.wait(0.1) until Players and Players.LocalPlayer
local LocalPlayer = Players.LocalPlayer

local function GetSafeGuiParent()
   if type(gethui) == "function" then
       local ok, hui = pcall(gethui)
       if ok and typeof(hui) == "Instance" then
           return hui
       end
   end
   if Svc.CoreGui then
       local ok = pcall(function()
           local probe = Instance.new("Folder")
           probe.Name = "__MP_GuiProbe"
           probe.Parent = Svc.CoreGui
           probe:Destroy()
       end)
       if ok then
           return Svc.CoreGui
       end
   end
   return LocalPlayer:WaitForChild("PlayerGui", 15)
end

-- // ====================================================================
-- // 1. CẤU HÌNH TRUNG TÂM & LƯU HỒ SƠ JSON THEO TÀI KHOẢN
-- // ====================================================================
local ConfigFolder = "MaoPhacHub"
local ConfigFile = ConfigFolder .. "/HoSo_" .. tostring(LocalPlayer.UserId or "MacDinh") .. ".json"

local DefaultConfig = {
   -- Tab 1: Cày Cấp Chính
   AutoFarmLevel = false,
   AutoFarmNearest = false,
   AutoFarmSelectedMob = false,
   SelectedMob = "",
   AutoMastery = false,
   MasteryWeapon = "Blox Fruit",
   MasteryHPPercent = 25,
   BringMob = true,
   BringRadius = 280,
   OrbitMode = true,
   OrbitRadius = 11,
   OrbitSpeed = 5.0,
   HoverHeight = 14,
   CircularEvasion = false,
   EvasionHPThreshold = 35,
   TweenSpeed = 300,
   AutoSetSpawn = true,

   -- Tab 2: Nguyên Liệu & Nhiệm Vụ VIP
   SelectedMaterial = "Sắt Vụn (Scrap Metal)",
   AutoFarmMaterials = false,
   Auto40Secrets = false,
   AutoUnlockWorldMap = true,
   AutoDojoBelt = false,
   AutoDracoRace = false,
   AutoSaberQuest = false,
   AutoBartilo = false,

   -- Tab 3: Boss & Sự Kiện
   SelectedBoss = "",
   AutoFarmBoss = false,
   AutoFarmAllBosses = false,
   AutoEliteHunter = false,
   AutoCakePrince = false,
   AutoDoughKing = false,
   AutoRipIndra = false,
   AutoFarmBones = false,
   AutoRollBones = false,
   AutoHourlyMagnetEvent = false,
   AutoMagnetGacha = false,

   -- Tab 4: Biển & Leviathan
   AutoLeviathan = false,
   AutoBribeSpy = true,
   AutoSpawnBeastHunter = true,
   RaycastBoatPilot = true,
   AutoReSeatBoat = true,
   BoatSpeed = 280,
   AutoPrehistoricIsland = false,
   AutoMirageIsland = false,
   AutoLookMoon = false,
   AutoKitsuneIsland = false,
   AutoSeaBeast = false,
   AutoTerrorshark = false,
   AutoFishing = false,

   -- Tab 5: Trái & Cửa Hàng
   TargetSniperFruit = "Kitsune-Kitsune",
   AutoFruitSniper = false,
   AutoCollectFruit = false,
   AutoStoreFruit = true,
   AutoRandomFruit = false,
   AutoChestFarm = false,
   ChestHopServer = false,

   -- Tab 6: Chiến Đấu & PvP
   FastAttack = true,
   FastAttackRange = 75,
   KillAura = false,
   KillAuraRange = 110,
   AutoFruitM1 = true,
   AutoMagnetScrap = false,
   WeaponType = "Melee",
   AutoBusoHaki = true,
   AutoKenHaki = false,
   SkillZ = true,
   SkillX = true,
   SkillC = true,
   SkillV = false,
   SkillF = false,
   AutoBountyHunt = false,
   AutoBountyHop = false,
   ComboUseMelee = true,
   ComboUseFruit = true,
   ComboUseSword = true,
   ComboUseGun = false,
   SilentAimPredict = true,
   CamLock = false,
   CamLockSmoothness = 0.28,
   CamLockWallCheck = true,
   HitboxExpander = false,
   HitboxSize = 18,
   AutoSafeEscape = false,
   SafeEscapeHP = 30,

   -- Tab 7: Raid & Tộc V4
   SelectedChip = "Flame",
   AutoBuyChip = false,
   AutoStartRaid = false,
   AutoRaid = false,
   RaidKillAura = false,
   AutoAwaken = false,
   AutoRaceV3 = false,
   AutoTrialV4 = false,
   AutoAwakenV4 = false,
   AutoRaceV3V4LowHP = false,
   RaceHPThreshold = 45,

   -- Tab 8: Dịch Chuyển
   SavedWaypoint = nil,

   -- Tab 9: Nhân Vật & Chỉ Số
   AutoStats = false,
   StatTarget = "Melee",
   StatPointsPerTick = 3,
   FlyEnabled = false,
   FlySpeed = 85,
   WalkOnWater = false,
   NoClipManual = false,
   InfiniteEnergy = false,
   AntiRagdoll = true,
   AntiFling = true,
   AntiVoid = true,
   CustomWalkSpeed = 65,
   CustomJumpPower = 110,
   CustomDashLength = 90,
   ApplyMovement = false,

   -- Tab 10: Hiển Thị & Hệ Thống
   ESP_Players = false,
   ESP_Fruits = false,
   ESP_Chests = false,
   ESP_Bosses = false,
   ESP_SeaEvents = false,
   Fullbright = false,
   NoFog = false,
   AFKBlackScreen = false,
   QuickHUD = false,
   LiteUIMode = false,
   TouchRipple = true,
   AutoRejoin = true,
   AutoSave = true,
   Theme = "Hắc Diện Đỏ Huyết",
}

local Cfg = {}
for k, v in pairs(DefaultConfig) do Cfg[k] = v end

local function SaveConfig()
   if not Cfg.AutoSave then return end
   pcall(function()
       if makefolder and isfolder and not isfolder(ConfigFolder) then
           makefolder(ConfigFolder)
       end
       if writefile and Svc.HttpService then
           writefile(ConfigFile, Svc.HttpService:JSONEncode(Cfg))
       end
   end)
end

local function LoadConfig()
   pcall(function()
       if readfile and isfile and isfile(ConfigFile) and Svc.HttpService then
           local decoded = Svc.HttpService:JSONDecode(readfile(ConfigFile))
           if type(decoded) == "table" then
               for k, v in pairs(decoded) do
                   if DefaultConfig[k] ~= nil then
                       Cfg[k] = v
                   end
               end
           end
       end
   end)
end
LoadConfig()

-- // ====================================================================
-- // 2. TRẠNG THÁI VẬN HÀNH, NHẬN DIỆN VÙNG BIỂN & HÀM HỖ TRỢ
-- // ====================================================================
local Connections = {}
local function AddConn(c)
   if c then table.insert(Connections, c) end
   return c
end

local Cache = {
   Enemies = {},
   Bosses = {},
   SeaEntities = {},
   Fruits = {},
   Chests = {},
   SecretPrompts = {},
   LastHeavyScan = 0,
}

local State = {
   Status = "Sẵn sàng",
   LeviStage = "Chờ kích hoạt",
   Ping = 0,
   ManualFlyCF = nil,
   ManualFlyLabel = "",
   NoClipActive = false,
   CurrentTween = nil,
   LastTweenGoal = nil,
   LastServerHop = 0,
   VisitedServers = {},
   WaterPlatform = nil,
   BoatStuckTimer = 0,
   LastBoatPos = nil,
}
if game.JobId and game.JobId ~= "" then State.VisitedServers[game.JobId] = true end

local PlaceId = game.PlaceId
local CurrentSea = 1
if PlaceId == 2753915549 or PlaceId == 85211729168715 then
   CurrentSea = 1
elseif PlaceId == 4442272183 or PlaceId == 79091703265657 then
   CurrentSea = 2
elseif PlaceId == 7449423635 or PlaceId == 100117331123089 then
   CurrentSea = 3
else
   pcall(function()
       local d = LocalPlayer:FindFirstChild("Data")
       local lv = d and d:FindFirstChild("Level") and d.Level.Value or 1
       if lv >= 1500 then CurrentSea = 3 elseif lv >= 700 then CurrentSea = 2 end
   end)
end

local function InvokeCommF(...)
   local args = {...}
   local rem = Svc.ReplicatedStorage:FindFirstChild("Remotes")
   local comm = rem and rem:FindFirstChild("CommF_")
   if comm then
       local ok, res = pcall(function() return comm:InvokeServer(unpack(args)) end)
       if ok then return res end
   end
   return nil
end

local function FireCommE(...)
   local args = {...}
   local rem = Svc.ReplicatedStorage:FindFirstChild("Remotes")
   local commE = rem and rem:FindFirstChild("CommE")
   if commE then
       pcall(function() commE:FireServer(unpack(args)) end)
   end
end

local function GetChar()
   local c = LocalPlayer.Character
   if not c then return nil, nil, nil end
   return c, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

-- Tự chọn phe Hải Tặc nếu đang ở màn hình chọn phe
task.spawn(function()
   pcall(function()
       if not LocalPlayer.Team then
           InvokeCommF("SetTeam", "Pirates")
       end
   end)
end)

-- Chống văng AFK & Tự kết nối lại
AddConn(LocalPlayer.Idled:Connect(function()
   pcall(function()
       if Svc.VirtualUser then
           Svc.VirtualUser:CaptureController()
           Svc.VirtualUser:ClickButton2(Vector2.new())
       end
   end)
end))

if Svc.CoreGui then
   AddConn(Svc.CoreGui.ChildAdded:Connect(function(child)
       if Cfg.AutoRejoin and child.Name == "RobloxPromptGui" then
           task.delay(2.5, function()
               pcall(function() Svc.TeleportService:Teleport(PlaceId, LocalPlayer) end)
           end)
       end
   end))
end

-- // ====================================================================
-- // 3. CƠ SỞ DỮ LIỆU ĐẦY ĐỦ (90 MỐC 1->2800 + ĐẢO CHÌM + 13 NGUYÊN LIỆU)
-- // ====================================================================
local DB = {}

DB.Quests = {
   -- Biển 1 (1 - 699)
   {Min=1, Max=9, Sea=1, Mon="Bandit", Quest="BanditQuest1", Id=1, NPC=CFrame.new(1059.37,15.44,1550.42), Spawn=CFrame.new(1145,17,1634)},
   {Min=10, Max=14, Sea=1, Mon="Monkey", Quest="JungleQuest", Id=1, NPC=CFrame.new(-1598.08,35.55,153.37), Spawn=CFrame.new(-1448.51,67.85,11.46)},
   {Min=15, Max=29, Sea=1, Mon="Gorilla", Quest="JungleQuest", Id=2, NPC=CFrame.new(-1598.08,35.55,153.37), Spawn=CFrame.new(-1129.88,40.46,-525.42)},
   {Min=30, Max=39, Sea=1, Mon="Pirate", Quest="BuggyQuest1", Id=1, NPC=CFrame.new(-1141.07,4.10,3831.54), Spawn=CFrame.new(-1103.51,13.75,3896.09)},
   {Min=40, Max=59, Sea=1, Mon="Brute", Quest="BuggyQuest1", Id=2, NPC=CFrame.new(-1141.07,4.10,3831.54), Spawn=CFrame.new(-1140.08,14.80,4322.92)},
   {Min=60, Max=74, Sea=1, Mon="Desert Bandit", Quest="DesertQuest", Id=1, NPC=CFrame.new(894.48,5.14,4392.43), Spawn=CFrame.new(924.79,6.44,4481.58)},
   {Min=75, Max=89, Sea=1, Mon="Desert Officer", Quest="DesertQuest", Id=2, NPC=CFrame.new(894.48,5.14,4392.43), Spawn=CFrame.new(1608.28,8.61,4371.00)},
   {Min=90, Max=99, Sea=1, Mon="Snow Bandit", Quest="SnowQuest", Id=1, NPC=CFrame.new(1389.74,88.15,-1298.90), Spawn=CFrame.new(1354.34,87.27,-1393.94)},
   {Min=100, Max=119, Sea=1, Mon="Snowman", Quest="SnowQuest", Id=2, NPC=CFrame.new(1389.74,88.15,-1298.90), Spawn=CFrame.new(1201.64,144.57,-1550.06)},
   {Min=120, Max=149, Sea=1, Mon="Chief Petty Officer", Quest="MarineQuest2", Id=1, NPC=CFrame.new(-5039.58,27.35,4324.68), Spawn=CFrame.new(-4881.23,22.65,4273.75)},
   {Min=150, Max=174, Sea=1, Mon="Sky Bandit", Quest="SkyQuest", Id=1, NPC=CFrame.new(-4839.53,716.36,-2619.44), Spawn=CFrame.new(-4953.20,295.74,-2899.22)},
   {Min=175, Max=189, Sea=1, Mon="Dark Master", Quest="SkyQuest", Id=2, NPC=CFrame.new(-4839.53,716.36,-2619.44), Spawn=CFrame.new(-5259.84,391.39,-2229.03)},
   {Min=190, Max=209, Sea=1, Mon="Prisoner", Quest="PrisonerQuest", Id=1, NPC=CFrame.new(5308.93,1.65,475.12), Spawn=CFrame.new(5098.97,-0.32,474.23)},
   {Min=210, Max=249, Sea=1, Mon="Dangerous Prisoner", Quest="PrisonerQuest", Id=2, NPC=CFrame.new(5308.93,1.65,475.12), Spawn=CFrame.new(5654.56,15.63,866.29)},
   {Min=250, Max=274, Sea=1, Mon="Toga Warrior", Quest="ColosseumQuest", Id=1, NPC=CFrame.new(-1580.04,6.35,-2986.47), Spawn=CFrame.new(-1820.21,51.68,-2740.66)},
   {Min=275, Max=299, Sea=1, Mon="Gladiator", Quest="ColosseumQuest", Id=2, NPC=CFrame.new(-1580.04,6.35,-2986.47), Spawn=CFrame.new(-1292.83,56.38,-3339.03)},
   {Min=300, Max=324, Sea=1, Mon="Military Soldier", Quest="MagmaQuest", Id=1, NPC=CFrame.new(-5313.37,10.95,8515.29), Spawn=CFrame.new(-5411.16,11.08,8454.29)},
   {Min=325, Max=374, Sea=1, Mon="Military Spy", Quest="MagmaQuest", Id=2, NPC=CFrame.new(-5313.37,10.95,8515.29), Spawn=CFrame.new(-5802.86,86.26,8828.85)},
   {Min=375, Max=399, Sea=1, Mon="Fishman Warrior", Quest="FishmanQuest", Id=1, NPC=CFrame.new(61122.65,18.49,1569.39), Spawn=CFrame.new(60878.30,18.48,1543.75)},
   {Min=400, Max=449, Sea=1, Mon="Fishman Commando", Quest="FishmanQuest", Id=2, NPC=CFrame.new(61122.65,18.49,1569.39), Spawn=CFrame.new(61922.63,18.48,1493.93)},
   {Min=450, Max=474, Sea=1, Mon="God's Guard", Quest="SkyExp1Quest", Id=1, NPC=CFrame.new(-4721.88,843.87,-1949.96), Spawn=CFrame.new(-4710.04,845.27,-1927.30)},
   {Min=475, Max=524, Sea=1, Mon="Shanda", Quest="SkyExp1Quest", Id=2, NPC=CFrame.new(-7859.09,5544.19,-381.47), Spawn=CFrame.new(-7678.48,5566.40,-497.21)},
   {Min=525, Max=549, Sea=1, Mon="Royal Squad", Quest="SkyExp2Quest", Id=1, NPC=CFrame.new(-7906.81,5634.66,-1411.99), Spawn=CFrame.new(-7624.25,5658.13,-1467.35)},
   {Min=550, Max=624, Sea=1, Mon="Royal Soldier", Quest="SkyExp2Quest", Id=2, NPC=CFrame.new(-7906.81,5634.66,-1411.99), Spawn=CFrame.new(-7836.75,5645.66,-1790.62)},
   {Min=625, Max=649, Sea=1, Mon="Galley Pirate", Quest="FountainQuest", Id=1, NPC=CFrame.new(5259.81,37.35,4050.02), Spawn=CFrame.new(5551.02,78.90,3930.41)},
   {Min=650, Max=699, Sea=1, Mon="Galley Captain", Quest="FountainQuest", Id=2, NPC=CFrame.new(5259.81,37.35,4050.02), Spawn=CFrame.new(5441.95,42.50,4950.09)},
   -- Biển 2 (700 - 1499)
   {Min=700, Max=724, Sea=2, Mon="Raider", Quest="Area1Quest", Id=1, NPC=CFrame.new(-429.54,71.76,1836.18), Spawn=CFrame.new(-728.32,52.77,2345.77)},
   {Min=725, Max=774, Sea=2, Mon="Mercenary", Quest="Area1Quest", Id=2, NPC=CFrame.new(-429.54,71.76,1836.18), Spawn=CFrame.new(-1004.32,80.15,1424.61)},
   {Min=775, Max=799, Sea=2, Mon="Swan Pirate", Quest="Area2Quest", Id=1, NPC=CFrame.new(638.43,71.76,918.28), Spawn=CFrame.new(1068.66,137.61,1322.10)},
   {Min=800, Max=874, Sea=2, Mon="Factory Staff", Quest="Area2Quest", Id=2, NPC=CFrame.new(632.69,73.10,918.66), Spawn=CFrame.new(73.07,81.86,-27.47)},
   {Min=875, Max=899, Sea=2, Mon="Marine Lieutenant", Quest="MarineQuest3", Id=1, NPC=CFrame.new(-2440.79,71.71,-3216.06), Spawn=CFrame.new(-2821.37,75.89,-3070.08)},
   {Min=900, Max=949, Sea=2, Mon="Marine Captain", Quest="MarineQuest3", Id=2, NPC=CFrame.new(-2440.79,71.71,-3216.06), Spawn=CFrame.new(-1861.23,80.17,-3254.69)},
   {Min=950, Max=974, Sea=2, Mon="Zombie", Quest="ZombieQuest", Id=1, NPC=CFrame.new(-5497.06,47.59,-795.23), Spawn=CFrame.new(-5657.77,78.96,-928.68)},
   {Min=975, Max=999, Sea=2, Mon="Vampire", Quest="ZombieQuest", Id=2, NPC=CFrame.new(-5497.06,47.59,-795.23), Spawn=CFrame.new(-6037.66,32.18,-1340.65)},
   {Min=1000, Max=1049, Sea=2, Mon="Snow Trooper", Quest="SnowMountainQuest", Id=1, NPC=CFrame.new(609.85,400.11,-5372.25), Spawn=CFrame.new(549.14,427.38,-5563.69)},
   {Min=1050, Max=1099, Sea=2, Mon="Winter Warrior", Quest="SnowMountainQuest", Id=2, NPC=CFrame.new(609.85,400.11,-5372.25), Spawn=CFrame.new(1142.74,475.63,-5199.41)},
   {Min=1100, Max=1124, Sea=2, Mon="Lab Subordinate", Quest="IceSideQuest", Id=1, NPC=CFrame.new(-6064.06,15.24,-4902.97), Spawn=CFrame.new(-5707.47,15.95,-4513.39)},
   {Min=1125, Max=1174, Sea=2, Mon="Horned Warrior", Quest="IceSideQuest", Id=2, NPC=CFrame.new(-6064.06,15.24,-4902.97), Spawn=CFrame.new(-6341.36,15.95,-5723.16)},
   {Min=1175, Max=1199, Sea=2, Mon="Magma Ninja", Quest="FireSideQuest", Id=1, NPC=CFrame.new(-5428.03,15.06,-5299.43), Spawn=CFrame.new(-5449.67,76.65,-5808.20)},
   {Min=1200, Max=1249, Sea=2, Mon="Lava Pirate", Quest="FireSideQuest", Id=2, NPC=CFrame.new(-5428.03,15.06,-5299.43), Spawn=CFrame.new(-5213.33,49.73,-4701.45)},
   {Min=1250, Max=1274, Sea=2, Mon="Ship Deckhand", Quest="ShipQuest1", Id=1, NPC=CFrame.new(1037.80,125.09,32911.60), Spawn=CFrame.new(1212.01,150.79,33059.24)},
   {Min=1275, Max=1299, Sea=2, Mon="Ship Engineer", Quest="ShipQuest1", Id=2, NPC=CFrame.new(1037.80,125.09,32911.60), Spawn=CFrame.new(919.47,43.54,32779.96)},
   {Min=1300, Max=1324, Sea=2, Mon="Ship Steward", Quest="ShipQuest2", Id=1, NPC=CFrame.new(968.80,125.09,33244.12), Spawn=CFrame.new(919.43,129.55,33436.03)},
   {Min=1325, Max=1349, Sea=2, Mon="Ship Officer", Quest="ShipQuest2", Id=2, NPC=CFrame.new(968.80,125.09,33244.12), Spawn=CFrame.new(1036.01,181.43,33315.72)},
   {Min=1350, Max=1374, Sea=2, Mon="Arctic Warrior", Quest="FrostQuest", Id=1, NPC=CFrame.new(5667.65,26.79,-6486.08), Spawn=CFrame.new(5966.24,62.97,-6179.38)},
   {Min=1375, Max=1424, Sea=2, Mon="Snow Lurker", Quest="FrostQuest", Id=2, NPC=CFrame.new(5667.65,26.79,-6486.08), Spawn=CFrame.new(5407.07,69.19,-6880.88)},
   {Min=1425, Max=1449, Sea=2, Mon="Sea Soldier", Quest="ForgottenQuest", Id=1, NPC=CFrame.new(-3054.44,235.54,-10142.81), Spawn=CFrame.new(-3028.22,64.67,-9775.42)},
   {Min=1450, Max=1499, Sea=2, Mon="Water Fighter", Quest="ForgottenQuest", Id=2, NPC=CFrame.new(-3054.44,235.54,-10142.81), Spawn=CFrame.new(-3352.90,285.01,-10534.84)},
   -- Biển 3 (1500 - 2800+, gồm đủ Tiki Outpost & Đảo Chìm)
   {Min=1500, Max=1524, Sea=3, Mon="Pirate Millionaire", Quest="PiratePortQuest", Id=1, NPC=CFrame.new(-290.07,42.90,5581.58), Spawn=CFrame.new(-245.99,47.30,5584.10)},
   {Min=1525, Max=1574, Sea=3, Mon="Pistol Billionaire", Quest="PiratePortQuest", Id=2, NPC=CFrame.new(-290.07,42.90,5581.58), Spawn=CFrame.new(-187.33,86.23,6013.51)},
   {Min=1575, Max=1599, Sea=3, Mon="Dragon Crew Warrior", Quest="AmazonQuest", Id=1, NPC=CFrame.new(5832.83,51.68,-1101.51), Spawn=CFrame.new(6141.14,51.35,-1340.73)},
   {Min=1600, Max=1624, Sea=3, Mon="Dragon Crew Archer", Quest="AmazonQuest", Id=2, NPC=CFrame.new(5833.11,51.60,-1103.06), Spawn=CFrame.new(6616.41,441.76,446.04)},
   {Min=1625, Max=1649, Sea=3, Mon="Female Islander", Quest="AmazonQuest2", Id=1, NPC=CFrame.new(5446.87,601.62,749.45), Spawn=CFrame.new(4685.25,735.80,815.34)},
   {Min=1650, Max=1699, Sea=3, Mon="Giant Islander", Quest="AmazonQuest2", Id=2, NPC=CFrame.new(5446.87,601.62,749.45), Spawn=CFrame.new(4729.09,590.43,-36.97)},
   {Min=1700, Max=1724, Sea=3, Mon="Marine Commodore", Quest="MarineTreeIsland", Id=1, NPC=CFrame.new(2180.54,27.81,-6741.54), Spawn=CFrame.new(2286.00,73.13,-7159.80)},
   {Min=1725, Max=1774, Sea=3, Mon="Marine Rear Admiral", Quest="MarineTreeIsland", Id=2, NPC=CFrame.new(2179.98,28.73,-6740.05), Spawn=CFrame.new(3656.77,160.52,-7001.59)},
   {Min=1775, Max=1799, Sea=3, Mon="Fishman Raider", Quest="DeepForestIsland3", Id=1, NPC=CFrame.new(-10581.65,330.87,-8761.18), Spawn=CFrame.new(-10407.52,331.76,-8368.51)},
   {Min=1800, Max=1824, Sea=3, Mon="Fishman Captain", Quest="DeepForestIsland3", Id=2, NPC=CFrame.new(-10581.65,330.87,-8761.18), Spawn=CFrame.new(-10994.70,352.38,-9002.11)},
   {Min=1825, Max=1849, Sea=3, Mon="Forest Pirate", Quest="DeepForestIsland", Id=1, NPC=CFrame.new(-13234.04,331.48,-7625.40), Spawn=CFrame.new(-13274.47,332.37,-7769.58)},
   {Min=1850, Max=1899, Sea=3, Mon="Mythological Pirate", Quest="DeepForestIsland", Id=2, NPC=CFrame.new(-13234.04,331.48,-7625.40), Spawn=CFrame.new(-13680.60,501.08,-6991.18)},
   {Min=1900, Max=1924, Sea=3, Mon="Jungle Pirate", Quest="DeepForestIsland2", Id=1, NPC=CFrame.new(-12680.38,389.97,-9902.01), Spawn=CFrame.new(-12256.16,331.73,-10485.83)},
   {Min=1925, Max=1974, Sea=3, Mon="Musketeer Pirate", Quest="DeepForestIsland2", Id=2, NPC=CFrame.new(-12680.38,389.97,-9902.01), Spawn=CFrame.new(-13457.90,391.54,-9859.17)},
   {Min=1975, Max=1999, Sea=3, Mon="Reborn Skeleton", Quest="HauntedQuest1", Id=1, NPC=CFrame.new(-9479.21,141.21,5566.09), Spawn=CFrame.new(-8763.72,165.72,6159.86)},
   {Min=2000, Max=2024, Sea=3, Mon="Living Zombie", Quest="HauntedQuest1", Id=2, NPC=CFrame.new(-9479.21,141.21,5566.09), Spawn=CFrame.new(-10144.13,138.62,5838.08)},
   {Min=2025, Max=2049, Sea=3, Mon="Demonic Soul", Quest="HauntedQuest2", Id=1, NPC=CFrame.new(-9516.99,172.01,6078.46), Spawn=CFrame.new(-9505.87,172.10,6158.99)},
   {Min=2050, Max=2074, Sea=3, Mon="Posessed Mummy", Quest="HauntedQuest2", Id=2, NPC=CFrame.new(-9516.99,172.01,6078.46), Spawn=CFrame.new(-9582.02,6.25,6205.47)},
   {Min=2075, Max=2099, Sea=3, Mon="Peanut Scout", Quest="NutsIslandQuest", Id=1, NPC=CFrame.new(-2104.39,38.10,-10194.21), Spawn=CFrame.new(-2143.24,47.72,-10029.99)},
   {Min=2100, Max=2124, Sea=3, Mon="Peanut President", Quest="NutsIslandQuest", Id=2, NPC=CFrame.new(-2104.39,38.10,-10194.21), Spawn=CFrame.new(-1859.35,38.10,-10422.42)},
   {Min=2125, Max=2149, Sea=3, Mon="Ice Cream Chef", Quest="IceCreamIslandQuest", Id=1, NPC=CFrame.new(-820.64,65.81,-10965.79), Spawn=CFrame.new(-872.24,65.81,-10919.95)},
   {Min=2150, Max=2199, Sea=3, Mon="Ice Cream Commander", Quest="IceCreamIslandQuest", Id=2, NPC=CFrame.new(-820.64,65.81,-10965.79), Spawn=CFrame.new(-558.06,112.04,-11290.77)},
   {Min=2200, Max=2224, Sea=3, Mon="Cookie Crafter", Quest="CakeQuest1", Id=1, NPC=CFrame.new(-2021.32,37.79,-12028.72), Spawn=CFrame.new(-2374.13,37.79,-12125.30)},
   {Min=2225, Max=2249, Sea=3, Mon="Cake Guard", Quest="CakeQuest1", Id=2, NPC=CFrame.new(-2021.32,37.79,-12028.72), Spawn=CFrame.new(-1598.30,43.77,-12244.58)},
   {Min=2250, Max=2274, Sea=3, Mon="Baking Staff", Quest="CakeQuest2", Id=1, NPC=CFrame.new(-1927.91,37.79,-12842.53), Spawn=CFrame.new(-1887.80,77.61,-12998.35)},
   {Min=2275, Max=2299, Sea=3, Mon="Head Baker", Quest="CakeQuest2", Id=2, NPC=CFrame.new(-1927.91,37.79,-12842.53), Spawn=CFrame.new(-2216.18,82.88,-12869.29)},
   {Min=2300, Max=2324, Sea=3, Mon="Cocoa Warrior", Quest="ChocQuest1", Id=1, NPC=CFrame.new(233.22,29.87,-12201.23), Spawn=CFrame.new(-21.55,80.57,-12352.38)},
   {Min=2325, Max=2349, Sea=3, Mon="Chocolate Bar Battler", Quest="ChocQuest1", Id=2, NPC=CFrame.new(233.22,29.87,-12201.23), Spawn=CFrame.new(582.59,77.18,-12463.16)},
   {Min=2350, Max=2374, Sea=3, Mon="Sweet Thief", Quest="ChocQuest2", Id=1, NPC=CFrame.new(150.50,30.69,-12774.50), Spawn=CFrame.new(165.18,76.05,-12600.83)},
   {Min=2375, Max=2399, Sea=3, Mon="Candy Rebel", Quest="ChocQuest2", Id=2, NPC=CFrame.new(150.50,30.69,-12774.50), Spawn=CFrame.new(134.86,77.24,-12876.54)},
   {Min=2400, Max=2424, Sea=3, Mon="Candy Pirate", Quest="CandyQuest1", Id=1, NPC=CFrame.new(-1150.04,20.37,-14446.33), Spawn=CFrame.new(-1310.50,26.01,-14562.40)},
   {Min=2425, Max=2449, Sea=3, Mon="Snow Demon", Quest="CandyQuest1", Id=2, NPC=CFrame.new(-1150.04,20.37,-14446.33), Spawn=CFrame.new(-880.20,71.24,-14538.60)},
   {Min=2450, Max=2474, Sea=3, Mon="Isle Outlaw", Quest="TikiQuest1", Id=1, NPC=CFrame.new(-16547.74,61.13,-173.41), Spawn=CFrame.new(-16442.81,116.13,-264.46)},
   {Min=2475, Max=2524, Sea=3, Mon="Island Boy", Quest="TikiQuest1", Id=2, NPC=CFrame.new(-16547.74,61.13,-173.41), Spawn=CFrame.new(-16901.26,84.06,-192.88)},
   {Min=2525, Max=2549, Sea=3, Mon="Sun-kissed Warrior", Quest="TikiQuest2", Id=1, NPC=CFrame.new(-16539.07,55.68,1051.57), Spawn=CFrame.new(-16399.0,53.0,1023.0)},
   {Min=2550, Max=2574, Sea=3, Mon="Isle Champion", Quest="TikiQuest2", Id=2, NPC=CFrame.new(-16539.07,55.68,1051.57), Spawn=CFrame.new(-16641.67,235.78,1031.28)},
   {Min=2575, Max=2599, Sea=3, Mon="Serpent Hunter", Quest="TikiQuest3", Id=1, NPC=CFrame.new(-16665.19,104.59,1579.69), Spawn=CFrame.new(-16521.06,106.09,1488.78)},
   -- Đảo Chìm (Submerged Island: 2600 - 2800+)
   {Min=2600, Max=2624, Sea=3, Mon="Reef Bandit", Quest="SubmergedQuest1", Id=1, NPC=CFrame.new(10785,-2088,9260), Spawn=CFrame.new(11106,-2058,9154), Submerged=true},
   {Min=2625, Max=2649, Sea=3, Mon="Coral Pirate", Quest="SubmergedQuest1", Id=2, NPC=CFrame.new(10785,-2088,9260), Spawn=CFrame.new(10655,-2018,9254), Submerged=true},
   {Min=2650, Max=2674, Sea=3, Mon="Sea Chanter", Quest="SubmergedQuest2", Id=1, NPC=CFrame.new(10885,-2020,10035), Spawn=CFrame.new(10699,-1988,9995), Submerged=true},
   {Min=2675, Max=2699, Sea=3, Mon="High Disciple", Quest="SubmergedQuest3", Id=1, NPC=CFrame.new(9780,-1965,9760), Spawn=CFrame.new(9750.41,-1966.93,9753.36), Submerged=true},
   {Min=2700, Max=9999, Sea=3, Mon="Grand Devotee", Quest="SubmergedQuest3", Id=2, NPC=CFrame.new(9780,-1965,9760), Spawn=CFrame.new(9577,-1928,9936), Submerged=true},
}

DB.Materials = {
   ["Sắt Vụn (Scrap Metal)"] = {Mob="Brute", Pos=CFrame.new(-1140,14,4322)},
   ["Da Thú (Leather)"] = {Mob="Pirate", Pos=CFrame.new(-1103,13,3896)},
   ["Cánh Thiên Thần (Angel Wings)"] = {Mob="God's Guard", Pos=CFrame.new(-4710,845,-1927)},
   ["Quặng Dung Nham (Magma Ore)"] = {Mob="Military Spy", Pos=CFrame.new(-5802,86,8828)},
   ["Đuôi Cá (Fish Tail)"] = {Mob="Fishman Commando", Pos=CFrame.new(61922,18,1493)},
   ["Ngoại Chất (Ectoplasm)"] = {Mob="Ship Deckhand", Pos=CFrame.new(1212,150,33059)},
   ["Chất Phóng Xạ (Radioactive)"] = {Mob="Factory Staff", Pos=CFrame.new(73,81,-27)},
   ["Nanh Ma Cà Rồng (Vampire Fang)"] = {Mob="Vampire", Pos=CFrame.new(-6037,32,-1340)},
   ["Giọt Sương Huyền Bí (Mystic Droplet)"] = {Mob="Water Fighter", Pos=CFrame.new(-3352,285,-10534)},
   ["Vảy Rồng (Dragon Scale)"] = {Mob="Dragon Crew Warrior", Pos=CFrame.new(6732,127,-711)},
   ["Ca Cao Ma Thuật (Conjured Cocoa)"] = {Mob="Cocoa Warrior", Pos=CFrame.new(21,80,-12252)},
   ["Linh Hồn Quỷ (Demonic Wisp)"] = {Mob="Demonic Soul", Pos=CFrame.new(-9505,172,6158)},
   ["Xương (Bones)"] = {Mob="Reborn Skeleton", Pos=CFrame.new(-8763,165,6159)},
}

DB.Bosses = {
   [1] = {"The Gorilla King","Bobby","The Saw","Yeti","Mob Leader","Vice Admiral","Warden","Chief Warden","Swan","Magma Admiral","Fishman Lord","Wysper","Thunder God","Cyborg","Saber Expert"},
   [2] = {"Diamond","Jeremy","Fajita","Don Swan","Smoke Admiral","Cursed Captain","Darkbeard","Order","Awakened Ice Admiral","Tide Keeper"},
   [3] = {"Stone","Island Empress","Kilo Admiral","Captain Elephant","Beautiful Pirate","Cake Queen","Dough King","Rip Indra","Soul Reaper","Tyrant of the Skies"},
}

DB.Locations = {
   [1] = {
       ["Đảo Khởi Đầu Hải Tặc"] = CFrame.new(1041.88,16.27,1424.93),
       ["Đảo Hải Quân"] = CFrame.new(-2573.33,6.88,2046.99),
       ["Rừng Khỉ"] = CFrame.new(-1612.79,36.85,149.12),
       ["Làng Hải Tặc (Buggy)"] = CFrame.new(-1141.07,4.10,3831.54),
       ["Thị Trấn Trung Tâm"] = CFrame.new(-655.0,15.0,1436.0),
       ["Sa Mạc"] = CFrame.new(944.15,20.91,4373.30),
       ["Đảo Tuyết"] = CFrame.new(1347.80,104.66,-1319.73),
       ["Pháo Đài Hải Quân"] = CFrame.new(-5039.58,27.35,4324.68),
       ["Đảo Trên Mây (Tầng Dưới)"] = CFrame.new(-4839.53,716.36,-2619.44),
       ["Đảo Trên Mây (Tầng Cao)"] = CFrame.new(-7894.61,5547.14,-380.29),
       ["Nhà Tù"] = CFrame.new(4875.33,5.65,734.85),
       ["Đấu Trường Cổ"] = CFrame.new(-1427.62,7.28,-2792.77),
       ["Làng Dung Nham"] = CFrame.new(-5247.71,12.88,8504.96),
       ["Thành Phố Dưới Nước"] = CFrame.new(61163.85,11.67,1819.78),
       ["Thành Phố Đài Phun Nước"] = CFrame.new(5259.81,37.35,4050.02),
   },
   [2] = {
       ["Quán Cà Phê (Hoa Hồng)"] = CFrame.new(-380.47,77.22,255.82),
       ["Bến Cảng Hoa Hồng"] = CFrame.new(-11.31,29.27,2771.52),
       ["Dinh Thự Thiên Nga"] = CFrame.new(-390.09,331.88,673.46),
       ["Vùng Xanh"] = CFrame.new(-2448.53,73.01,-3210.63),
       ["Nghĩa Địa"] = CFrame.new(-5411.47,48.82,-721.27),
       ["Núi Tuyết"] = CFrame.new(549.14,427.38,-5563.69),
       ["Đảo Nóng Lạnh"] = CFrame.new(-5924.83,15.97,-5013.48),
       ["Con Tàu Ma"] = CFrame.new(923.21,125.05,32885.87),
       ["Lâu Đài Băng"] = CFrame.new(5432.24,28.20,-6165.67),
       ["Đảo Lãng Quên"] = CFrame.new(-3032.76,317.89,-10075.37),
       ["Đấu Trường Bóng Tối"] = CFrame.new(3780.03,22.65,-3498.58),
   },
   [3] = {
       ["Thị Trấn Cảng"] = CFrame.new(-290.07,42.90,5581.58),
       ["Đảo Hydra"] = CFrame.new(5229.99,603.91,345.15),
       ["Võ Đường Rồng (Dojo)"] = CFrame.new(5832.0,1205.0,860.0),
       ["Cây Đại Thụ"] = CFrame.new(2174.94,28.73,-6728.83),
       ["Đảo Rùa Nổi"] = CFrame.new(-13274.52,531.82,-7579.22),
       ["Dinh Thự Đảo Rùa"] = CFrame.new(-12551.03,337.19,-7425.31),
       ["Lâu Đài Trên Biển"] = CFrame.new(-5074.45,314.51,-2991.05),
       ["Lâu Đài Ma Ám"] = CFrame.new(-9515.37,164.00,5786.06),
       ["Đảo Đậu Phộng"] = CFrame.new(-2062.74,50.47,-10232.56),
       ["Đảo Kem"] = CFrame.new(-902.56,79.93,-10988.84),
       ["Đảo Bánh Ngọt"] = CFrame.new(-1884.77,19.32,-11666.89),
       ["Đảo Sô Cô La"] = CFrame.new(233.22,29.87,-12201.23),
       ["Đảo Kẹo Ngọt"] = CFrame.new(-1150.04,20.37,-14446.33),
       ["Tiền Đồn Tiki (Leviathan)"] = CFrame.new(-16224.21,15.0,439.25),
       ["Đền Thời Gian (Tộc V4)"] = CFrame.new(28286.35,14895.30,102.62),
   }
}

DB.SpecialFruits = {
   ["Bird: Falcon Fruit"] = "Bird-Falcon",
   ["Bird: Phoenix Fruit"] = "Bird-Phoenix",
   ["Human: Buddha Fruit"] = "Human-Buddha",
   ["Dragon (West) Fruit"] = "Dragon-Dragon",
   ["Dragon (East) Fruit"] = "Dragon-Dragon",
}

-- // ====================================================================
-- // 4. LÕI DI CHUYỂN, CHỐNG KẸT, CHIẾN ĐẤU, ĐÁNH NHANH & CÁC HÀM CỐT LÕI
-- // ====================================================================
local Core = {}

function Core.SetNoClip(active)
   State.NoClipActive = active
   if not active then
       local _, hrp = GetChar()
       if hrp then
           local bv = hrp:FindFirstChild("MP_BodyVel")
           if bv then bv:Destroy() end
       end
   end
end

function Core.CancelTween()
   if State.CurrentTween then
       pcall(function() State.CurrentTween:Cancel() end)
       State.CurrentTween = nil
   end
   State.LastTweenGoal = nil
end

function Core.SmartTween(targetCFrame)
   local char, hrp, hum = GetChar()
   if not char or not hrp or not hum or hum.Health <= 0 then return false end
   if hum.Sit then hum.Sit = false end

   Core.SetNoClip(true)

   local dist = (hrp.Position - targetCFrame.Position).Magnitude
   if dist <= 15 then
       Core.CancelTween()
       hrp.CFrame = targetCFrame
       return true
   end

   if CurrentSea == 1 and dist > 4000 then
       if (targetCFrame.Position - Vector3.new(61163, 11, 1819)).Magnitude < 2500 then
           Core.CancelTween()
           InvokeCommF("requestEntrance", Vector3.new(61163.8515625, 11.6796875, 1819.7841796875))
           task.wait(0.25)
           return false
       elseif (targetCFrame.Position - Vector3.new(-7894, 5547, -380)).Magnitude < 2500 then
           Core.CancelTween()
           InvokeCommF("requestEntrance", Vector3.new(-7894.6176757813, 5547.1416015625, -380.29119873047))
           task.wait(0.25)
           return false
       end
   end

   if State.CurrentTween and State.LastTweenGoal and (State.LastTweenGoal.Position - targetCFrame.Position).Magnitude < 10 then
       return false
   end

   local speed = math.clamp(Cfg.TweenSpeed, 150, 420)
   local dur = math.max(dist / speed, 0.05)
   Core.CancelTween()
   State.LastTweenGoal = targetCFrame
   State.CurrentTween = Svc.TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), {CFrame = targetCFrame})
   State.CurrentTween:Play()
   return false
end

function Core.ApplyMobility()
   local char, _, hum = GetChar()
   if not char or not hum then return end
   if Cfg.ApplyMovement then
       hum.WalkSpeed = Cfg.CustomWalkSpeed
       hum.UseJumpPower = true
       hum.JumpPower = Cfg.CustomJumpPower
       pcall(function() char:SetAttribute("DashLength", Cfg.CustomDashLength) end)
   else
       hum.WalkSpeed = 16
       hum.JumpPower = 50
       pcall(function() char:SetAttribute("DashLength", 25) end)
   end
end

AddConn(LocalPlayer.CharacterAdded:Connect(function()
   Core.CancelTween()
   Core.SetNoClip(false)
   State.ManualFlyCF = nil
   task.wait(0.8)
   Core.ApplyMobility()
end))

-- Vòng lặp vật lý Stepped (NoClip + Bay tự do + Bước trên nước + Chống ngã/văng/vực)
AddConn(Svc.RunService.Stepped:Connect(function()
   local char, hrp, hum = GetChar()
   if not char or not hrp or not hum then return end

   if State.NoClipActive or Cfg.NoClipManual or Cfg.FlyEnabled then
       for _, p in ipairs(char:GetDescendants()) do
           if p:IsA("BasePart") and p.CanCollide then
               p.CanCollide = false
           end
       end
   end

   if State.NoClipActive and not Cfg.FlyEnabled then
       local bv = hrp:FindFirstChild("MP_BodyVel")
       if not bv then
           bv = Instance.new("BodyVelocity")
           bv.Name = "MP_BodyVel"
           bv.MaxForce = Vector3.new(9e4, 9e4, 9e4)
           bv.Velocity = Vector3.zero
           bv.Parent = hrp
       end
       hrp.AssemblyLinearVelocity = Vector3.zero
       hrp.AssemblyAngularVelocity = Vector3.zero
   end

   if Cfg.FlyEnabled then
       local bv = hrp:FindFirstChild("MP_FlyBV") or Instance.new("BodyVelocity")
       bv.Name = "MP_FlyBV"
       bv.MaxForce = Vector3.new(9e5, 9e5, 9e5)
       bv.Parent = hrp

       local bg = hrp:FindFirstChild("MP_FlyBG") or Instance.new("BodyGyro")
       bg.Name = "MP_FlyBG"
       bg.MaxTorque = Vector3.new(9e5, 9e5, 9e5)
       bg.P = 9e4
       bg.Parent = hrp

       local cam = Svc.Workspace.CurrentCamera
       local md = hum.MoveDirection
       if cam then
           bg.CFrame = cam.CFrame
           if md.Magnitude > 0 then
               local look = cam.CFrame.LookVector
               local right = cam.CFrame.RightVector
               local fFlat = Vector3.new(look.X, 0, look.Z)
               local rFlat = Vector3.new(right.X, 0, right.Z)
               local fW = fFlat.Magnitude > 0.01 and md:Dot(fFlat.Unit) or 0
               local rW = rFlat.Magnitude > 0.01 and md:Dot(rFlat.Unit) or 0
               bv.Velocity = (look * fW + right * rW) * Cfg.FlySpeed
           else
               bv.Velocity = Vector3.zero
           end
       end
   else
       local fbv = hrp:FindFirstChild("MP_FlyBV")
       if fbv then fbv:Destroy() end
       local fbg = hrp:FindFirstChild("MP_FlyBG")
       if fbg then fbg:Destroy() end
   end

   -- Bước trên mặt nước (tự tạm ẩn khi đang bay NoClip hoặc lặn Đảo Chìm)
   if Cfg.WalkOnWater and not State.NoClipActive and hrp.Position.Y > -30 then
       if not State.WaterPlatform or not State.WaterPlatform.Parent then
           local wp = Instance.new("Part")
           wp.Name = "MP_WaterFloor"
           wp.Size = Vector3.new(60, 1, 60)
           wp.Anchored = true
           wp.Transparency = 1
           wp.CanCollide = true
           wp.Parent = Svc.Workspace
           State.WaterPlatform = wp
       end
       State.WaterPlatform.Position = Vector3.new(hrp.Position.X, -2.5, hrp.Position.Z)
   elseif State.WaterPlatform then
       State.WaterPlatform:Destroy()
       State.WaterPlatform = nil
   end

   if Cfg.InfiniteEnergy then
       local en = char:FindFirstChild("Energy")
       if en and en:IsA("NumberValue") then en.Value = en.MaxValue end
   end

   if Cfg.AntiRagdoll then
       if hum.PlatformStand then hum.PlatformStand = false end
       local st = hum:GetState()
       if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then
           hum:ChangeState(Enum.HumanoidStateType.Running)
       end
   end

   if Cfg.AntiFling and not State.NoClipActive and not Cfg.FlyEnabled then
       if hrp.AssemblyLinearVelocity.Magnitude > 350 then hrp.AssemblyLinearVelocity = Vector3.zero end
       if hrp.AssemblyAngularVelocity.Magnitude > 60 then hrp.AssemblyAngularVelocity = Vector3.zero end
   end

   if Cfg.AntiVoid and hrp.Position.Y < -2800 then
       hrp.CFrame = CFrame.new(hrp.Position.X, 180, hrp.Position.Z)
       hrp.AssemblyLinearVelocity = Vector3.zero
   end
end))

-- Vòng RenderStepped: Khóa Góc Nhìn (CamLock) & Phóng To Vùng Đánh (Hitbox)
AddConn(Svc.RunService.RenderStepped:Connect(function()
   if Cfg.CamLock then
       local cam = Svc.Workspace.CurrentCamera
       local _, hrp = GetChar()
       if cam and hrp then
           local best, bestD = nil, 450
           for _, plr in ipairs(Players:GetPlayers()) do
               if plr ~= LocalPlayer and plr.Character then
                   local pRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                   local pHum = plr.Character:FindFirstChildOfClass("Humanoid")
                   if pRoot and pHum and pHum.Health > 0 and not plr.Character:FindFirstChildOfClass("ForceField") then
                       local d = (pRoot.Position - hrp.Position).Magnitude
                       if d < bestD then
                           local vis = true
                           if Cfg.CamLockWallCheck then
                               local params = RaycastParams.new()
                               params.FilterDescendantsInstances = {LocalPlayer.Character, plr.Character}
                               params.FilterType = Enum.RaycastFilterType.Exclude
                               local hit = Svc.Workspace:Raycast(cam.CFrame.Position, (pRoot.Position - cam.CFrame.Position), params)
                               if hit then vis = false end
                           end
                           if vis then bestD = d best = pRoot end
                       end
                   end
               end
           end
           if best then
               local goal = CFrame.new(cam.CFrame.Position, best.Position)
               cam.CFrame = cam.CFrame:Lerp(goal, math.clamp(Cfg.CamLockSmoothness, 0.05, 0.9))
           end
       end
   end

   if Cfg.ApplyMovement then
       local _, _, hum = GetChar()
       if hum then hum.WalkSpeed = Cfg.CustomWalkSpeed end
   end

   for _, plr in ipairs(Players:GetPlayers()) do
       if plr ~= LocalPlayer and plr.Character then
           local pRoot = plr.Character:FindFirstChild("HumanoidRootPart")
           if pRoot then
               if Cfg.HitboxExpander then
                   pRoot.Size = Vector3.new(Cfg.HitboxSize, Cfg.HitboxSize, Cfg.HitboxSize)
                   pRoot.Transparency = 0.7
                   pRoot.CanCollide = false
               elseif pRoot.Size.X > 4 then
                   pRoot.Size = Vector3.new(2, 2, 1)
                   pRoot.Transparency = 1
               end
           end
       end
   end
end))

-- Bộ Đệm Thực Thể Chu Kỳ
task.spawn(function()
   while getgenv().MaoPhacV16_Loaded do
       pcall(function()
           local eList, bList, sList = {}, {}, {}
           local eFolder = Svc.Workspace:FindFirstChild("Enemies")
           if eFolder then
               for _, m in ipairs(eFolder:GetChildren()) do
                   local h = m:FindFirstChildOfClass("Humanoid")
                   local r = m:FindFirstChild("HumanoidRootPart")
                   if h and r and h.Health > 0 then
                       table.insert(eList, m)
                       if h.MaxHealth >= 25000 or string.find(m.Name, "Boss") then
                           table.insert(bList, m)
                       end
                       if string.find(m.Name, "Leviathan") or string.find(m.Name, "Terrorshark") or string.find(m.Name, "Shark") or string.find(m.Name, "Piranha") then
                           table.insert(sList, m)
                       end
                   end
               end
           end
           local sbFolder = Svc.Workspace:FindFirstChild("SeaBeasts")
           if sbFolder then
               for _, sb in ipairs(sbFolder:GetChildren()) do
                   local h = sb:FindFirstChildOfClass("Humanoid")
                   local r = sb:FindFirstChild("HumanoidRootPart") or sb:FindFirstChild("RootPart") or sb.PrimaryPart
                   if r and (not h or h.Health > 0) then table.insert(sList, sb) end
               end
           end
           Cache.Enemies = eList
           Cache.Bosses = bList
           Cache.SeaEntities = sList

           if tick() - Cache.LastHeavyScan >= 1.5 then
               Cache.LastHeavyScan = tick()
               local fList, cList, pList = {}, {}, {}
               for _, obj in ipairs(Svc.Workspace:GetChildren()) do
                   if (obj:IsA("Tool") or obj:IsA("Model")) and string.find(obj.Name, "Fruit") then
                       local hdl = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                       if hdl then table.insert(fList, obj) end
                   end
               end
               for _, ch in ipairs(Svc.CollectionService:GetTagged("_ChestTagged")) do
                   if ch and ch.Parent and not ch:GetAttribute("IsDisabled") then
                       table.insert(cList, ch)
                   end
               end
               if Cfg.Auto40Secrets and CurrentSea == 1 then
                   for _, obj in ipairs(Svc.Workspace:GetDescendants()) do
                       if obj:IsA("ProximityPrompt") and obj.Enabled then
                           local txt = (obj.ActionText or "") .. " " .. (obj.ObjectText or "") .. " " .. (obj.Parent and obj.Parent.Name or "")
                           if txt:find("Secret") or txt:find("Crane") or txt:find("Crock") or txt:find("Hook") or txt:find("Rumor") then
                               table.insert(pList, obj)
                           end
                       end
                   end
               end
               Cache.Fruits = fList
               Cache.Chests = cList
               Cache.SecretPrompts = pList
           end

           local net = Svc.Stats and Svc.Stats:FindFirstChild("Network")
           local items = net and net:FindFirstChild("ServerStatsItem")
           local ping = items and items:FindFirstChild("Data Ping")
           if ping then State.Ping = math.floor(ping:GetValue()) end
       end)
       task.wait(0.22)
   end
end)

-- Trang bị vũ khí, Haki & Đánh Nhanh Đa Tầng SessionID
function Core.EquipWeapon(prefType)
   local char, _, hum = GetChar()
   if not char or not hum then return nil end
   local target = prefType or Cfg.WeaponType
   local cur = char:FindFirstChildOfClass("Tool")
   if cur and (cur.ToolTip == target or (target == "Blox Fruit" and string.find(cur.Name, "Fruit"))) then
       return cur
   end
   local bp = LocalPlayer:FindFirstChild("Backpack")
   if bp then
       for _, t in ipairs(bp:GetChildren()) do
           if t:IsA("Tool") and t.ToolTip == target then
               pcall(function() hum:EquipTool(t) end)
               return t
           end
       end
       if target == "Blox Fruit" then
           for _, t in ipairs(bp:GetChildren()) do
               if t:IsA("Tool") and (t.Name:find("Fruit") or t.Name:find("Magnet") or t.Name:find("Dragon") or t.Name:find("Gas") or t.Name:find("Yeti") or t.Name:find("Kitsune") or t.Name:find("Buddha")) then
                   pcall(function() hum:EquipTool(t) end)
                   return t
               end
           end
       end
       for _, t in ipairs(bp:GetChildren()) do
           if t:IsA("Tool") and (t.ToolTip == "Melee" or t.ToolTip == "Sword" or t.ToolTip == "Blox Fruit") then
               pcall(function() hum:EquipTool(t) end)
               return t
           end
       end
   end
   return cur
end

function Core.EnsureHaki()
   local char = LocalPlayer.Character
   if not char then return end
   if Cfg.AutoBusoHaki and not char:FindFirstChild("HasBuso") then
       InvokeCommF("Buso")
   end
   if Cfg.AutoKenHaki then FireCommE("Ken", true) end
   if Cfg.AutoRaceV3 then FireCommE("ActivateAbility") end
end

local UserSlice = tostring(LocalPlayer.UserId or 1000):sub(2, 4)
local CachedThreadSlice = nil

local function GetSessionID()
   if not CachedThreadSlice and type(getrenv) == "function" and type(getupvalues) == "function" then
       pcall(function()
           local env = getrenv()
           if env and env._G and env._G.SendHitsToServer then
               local up = getupvalues(env._G.SendHitsToServer)
               if up and up[1] then
                   CachedThreadSlice = tostring(up[1]):sub(11, 15)
               end
           end
       end)
   end
   return UserSlice .. (CachedThreadSlice or tostring(coroutine.running()):sub(11, 15))
end

function Core.FastAttack(customRange, includePlayers)
   local char, hrp, hum = GetChar()
   if not char or not hrp or not hum or hum.Health <= 0 then return end
   local range = customRange or Cfg.FastAttackRange
   local primary, others = nil, {}

   for _, mob in ipairs(Cache.Enemies) do
       local mRoot = mob:FindFirstChild("HumanoidRootPart")
       local mHum = mob:FindFirstChildOfClass("Humanoid")
       if mRoot and mHum and mHum.Health > 0 and (mRoot.Position - hrp.Position).Magnitude <= range then
           local part = mob:FindFirstChild("Head") or mRoot
           if not primary then primary = part else table.insert(others, {mob, part}) end
           if #others >= 9 then break end
       end
   end

   if includePlayers and #others < 9 then
       for _, plr in ipairs(Players:GetPlayers()) do
           if plr ~= LocalPlayer and plr.Character then
               local pRoot = plr.Character:FindFirstChild("HumanoidRootPart")
               local pHum = plr.Character:FindFirstChildOfClass("Humanoid")
               if pRoot and pHum and pHum.Health > 0 and not plr.Character:FindFirstChildOfClass("ForceField") then
                   if (pRoot.Position - hrp.Position).Magnitude <= range then
                       local part = plr.Character:FindFirstChild("Head") or pRoot
                       if not primary then primary = part else table.insert(others, {plr.Character, part}) end
                       if #others >= 9 then break end
                   end
               end
           end
       end
   end

   if not primary then return end

   local tool = char:FindFirstChildOfClass("Tool")
   if tool then
       pcall(function()
           tool:Activate()
           if Cfg.AutoFruitM1 or tool.ToolTip == "Blox Fruit" then
               local rem = tool:FindFirstChildWhichIsA("RemoteEvent", true)
               if rem then rem:FireServer("LeftClick") end
           end
       end)
   end

   local mods = Svc.ReplicatedStorage:FindFirstChild("Modules")
   local net = mods and mods:FindFirstChild("Net")
   local regAtk = net and net:FindFirstChild("RE/RegisterAttack")
   local regHit = net and net:FindFirstChild("RE/RegisterHit")
   if regAtk and regHit then
       local sid = GetSessionID()
       pcall(function()
           regAtk:FireServer(0)
           regHit:FireServer(primary, others, sid)
       end)
   end
end

-- Luồng Đánh Nhanh độc lập thích ứng Ping
task.spawn(function()
   while getgenv().MaoPhacV16_Loaded do
       if Cfg.FastAttack or Cfg.KillAura or Cfg.RaidKillAura then
           pcall(function()
               local rng = Cfg.RaidKillAura and 140 or (Cfg.KillAura and Cfg.KillAuraRange or Cfg.FastAttackRange)
               Core.FastAttack(rng, Cfg.AutoBountyHunt)
           end)
       end
       local d = (State.Ping > 180) and 0.07 or ((State.Ping > 100) and 0.05 or 0.035)
       task.wait(d)
   end
end)

-- Gom Quái & Xả Chiêu Kép Di Động
function Core.BringEnemies(targetName, anchorCF)
   if not Cfg.BringMob or not anchorCF then return end
   pcall(function()
       if type(sethiddenproperty) == "function" then
           sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
       end
   end)
   for _, mob in ipairs(Cache.Enemies) do
       if not targetName or mob.Name == targetName or string.find(mob.Name, targetName, 1, true) then
           local mRoot = mob:FindFirstChild("HumanoidRootPart")
           local mHum = mob:FindFirstChildOfClass("Humanoid")
           if mRoot and mHum and mHum.Health > 0 and mHum.MaxHealth < 50000 then
               if (mRoot.Position - anchorCF.Position).Magnitude <= Cfg.BringRadius then
                   pcall(function()
                       if not isnetworkowner or isnetworkowner(mRoot) then
                           mRoot.CFrame = anchorCF
                           mRoot.CanCollide = false
                           mRoot.AssemblyLinearVelocity = Vector3.zero
                           mHum.WalkSpeed = 0
                           mHum.JumpPower = 0
                       end
                   end)
               end
           end
       end
   end
end

function Core.CastSkills(targetPos, customKeys)
   local keys = customKeys or {}
   if not customKeys then
       if Cfg.SkillZ then table.insert(keys, "Z") end
       if Cfg.SkillX then table.insert(keys, "X") end
       if Cfg.SkillC then table.insert(keys, "C") end
       if Cfg.SkillV then table.insert(keys, "V") end
       if Cfg.SkillF then table.insert(keys, "F") end
   end

   -- Lớp 1: Chạm trực tiếp nút kỹ năng giao diện Mobile
   pcall(function()
       local pg = LocalPlayer:FindFirstChild("PlayerGui")
       local main = pg and pg:FindFirstChild("Main")
       local skills = main and main:FindFirstChild("Skills")
       if skills and type(firesignal) == "function" then
           for _, k in ipairs(keys) do
               for _, btn in ipairs(skills:GetDescendants()) do
                   if (btn:IsA("TextButton") or btn:IsA("ImageButton")) and (btn.Name == k or btn.Name:find(k)) then
                       pcall(function() firesignal(btn.MouseButton1Click) end)
                       pcall(function() firesignal(btn.Activated) end)
                   end
               end
           end
       end
   end)

   -- Lớp 2: Gửi Remote của vũ khí + phím dự phòng
   local char = LocalPlayer.Character
   local tool = char and char:FindFirstChildOfClass("Tool")
   if tool and targetPos then
       local rem = tool:FindFirstChildWhichIsA("RemoteEvent")
       if rem then
           for _, k in ipairs(keys) do
               pcall(function() rem:FireServer(k, targetPos) end)
           end
       end
   end
end

local OrbitAngle = 0
function Core.HoverCF(mobRoot)
   local _, _, hum = GetChar()
   local hpPct = (hum and hum.MaxHealth > 0) and ((hum.Health / hum.MaxHealth) * 100) or 100
   local useOrbit = Cfg.OrbitMode or (Cfg.CircularEvasion and hpPct <= Cfg.EvasionHPThreshold)
   if useOrbit then
       OrbitAngle = (OrbitAngle + Cfg.OrbitSpeed * 0.045) % (math.pi * 2)
       local r = (Cfg.CircularEvasion and hpPct <= Cfg.EvasionHPThreshold) and 18 or Cfg.OrbitRadius
       local h = (Cfg.CircularEvasion and hpPct <= Cfg.EvasionHPThreshold) and (Cfg.HoverHeight + 5) or Cfg.HoverHeight
       return CFrame.new(mobRoot.Position + Vector3.new(math.cos(OrbitAngle) * r, h, math.sin(OrbitAngle) * r), mobRoot.Position)
   end
   return CFrame.new(mobRoot.Position + Vector3.new(0, math.clamp(Cfg.HoverHeight, 5, 35), 2), mobRoot.Position)
end

-- // ====================================================================
-- // 5. BỘ ĐIỀU PHỐI ƯU TIÊN ĐỘC QUYỀN 1 LUỒNG (KHÔNG XUNG ĐỘT TWEEN)
-- // ====================================================================
function Core.FindQuestForLevel()
   local d = LocalPlayer:FindFirstChild("Data")
   local lv = d and d:FindFirstChild("Level") and d.Level.Value or 1
   local best = nil
   for _, q in ipairs(DB.Quests) do
       if q.Sea == CurrentSea then
           if lv >= q.Min and lv <= q.Max then return q end
           if lv >= q.Min then best = q end
       end
   end
   return best
end

function Core.ResolveQuestNPC(fallbackCF)
   local npcs = Svc.Workspace:FindFirstChild("NPCs")
   if npcs then
       for _, npc in ipairs(npcs:GetChildren()) do
           local r = npc:FindFirstChild("HumanoidRootPart")
           if r and (r.Position - fallbackCF.Position).Magnitude < 450 then
               local nl = string.lower(npc.Name)
               if nl:find("quest") or nl:find("giver") then
                   return r.CFrame
               end
           end
       end
   end
   return fallbackCF
end

function Core.FindEnemy(name)
   local _, hrp = GetChar()
   if not hrp then return nil end
   local best, bestD = nil, math.huge
   for _, mob in ipairs(Cache.Enemies) do
       if not name or mob.Name == name or string.find(mob.Name, name, 1, true) then
           local mr = mob:FindFirstChild("HumanoidRootPart")
           local mh = mob:FindFirstChildOfClass("Humanoid")
           if mr and mh and mh.Health > 0 then
               local d = (mr.Position - hrp.Position).Magnitude
               if d < bestD then bestD = d best = mob end
           end
       end
   end
   return best
end

local function QuestTitleMatches(titleText, monName)
   local tl, ml = string.lower(titleText), string.lower(monName)
   if string.find(tl, ml, 1, true) then return true end
   if #ml >= 5 and string.find(tl, string.sub(ml, 1, #ml - 2), 1, true) then return true end
   return false
end

-- Lái Thuyền Kép Raycast 3 Tia + Chống Mắc Cạn
local function SteerBeastHunter(boat, targetPos)
   local seat = boat:FindFirstChildOfClass("VehicleSeat")
   if not seat then return end
   local _, hrp, hum = GetChar()
   if not hrp or not hum then return end

   if Cfg.AutoReSeatBoat and hum.SeatPart ~= seat then
       hrp.CFrame = seat.CFrame + Vector3.new(0, 3, 0)
       task.wait(0.08)
       pcall(function() seat:Sit(hum) end)
   end

   local cur = seat.Position
   local flat = Vector3.new(targetPos.X - cur.X, 0, targetPos.Z - cur.Z)
   if flat.Magnitude < 28 then return end
   local dir = flat.Unit

   if State.LastBoatPos and (cur - State.LastBoatPos).Magnitude < 3.5 then
       State.BoatStuckTimer = State.BoatStuckTimer + 0.1
   else
       State.BoatStuckTimer = 0
   end
   State.LastBoatPos = cur

   if State.BoatStuckTimer >= 2.0 then
       pcall(function()
           boat:PivotTo(CFrame.lookAt(Vector3.new(cur.X, 14, cur.Z) + dir * 24, Vector3.new(cur.X, 14, cur.Z) + dir * 55))
       end)
       State.BoatStuckTimer = 0
       return
   end

   if Cfg.RaycastBoatPilot then
       local rp = RaycastParams.new()
       rp.FilterDescendantsInstances = {boat, LocalPlayer.Character}
       rp.FilterType = Enum.RaycastFilterType.Exclude
       if Svc.Workspace:Raycast(cur + Vector3.new(0, 6, 0), dir * 165, rp) then
           local lDir = (CFrame.Angles(0, math.rad(45), 0) * dir).Unit
           local rDir = (CFrame.Angles(0, math.rad(-45), 0) * dir).Unit
           if not Svc.Workspace:Raycast(cur + Vector3.new(0, 6, 0), lDir * 165, rp) then
               dir = lDir
           elseif not Svc.Workspace:Raycast(cur + Vector3.new(0, 6, 0), rDir * 165, rp) then
               dir = rDir
           else
               dir = (CFrame.Angles(0, math.rad(90), 0) * dir).Unit
           end
       end
   end

   local bv = seat:FindFirstChild("MP_BoatBV") or Instance.new("BodyVelocity")
   bv.Name = "MP_BoatBV"
   bv.MaxForce = Vector3.new(9e8, 0, 9e8)
   bv.Velocity = dir * Cfg.BoatSpeed
   bv.Parent = seat

   local bg = seat:FindFirstChild("MP_BoatBG") or Instance.new("BodyGyro")
   bg.Name = "MP_BoatBG"
   bg.MaxTorque = Vector3.new(0, 9e8, 0)
   bg.P = 5e4
   bg.CFrame = CFrame.new(cur, cur + dir)
   bg.Parent = seat
end

function Core.HopServer(preferLow)
   if tick() - State.LastServerHop < 5 then return end
   State.LastServerHop = tick()
   pcall(function()
       local url = "https://games.roblox.com/v1/games/" .. tostring(PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
       local raw = game:HttpGet(url)
       local data = Svc.HttpService:JSONDecode(raw)
       if data and type(data.data) == "table" then
           local pick = nil
           local minP = math.huge
           for _, srv in ipairs(data.data) do
               local id = tostring(srv.id)
               local p = tonumber(srv.playing) or 99
               local mp = tonumber(srv.maxPlayers) or 12
               if id ~= game.JobId and not State.VisitedServers[id] and p >= 1 and p < (mp - 1) then
                   if preferLow then
                       if p < minP then minP = p pick = id end
                   else
                       pick = id break
                   end
               end
           end
           if pick then
               State.VisitedServers[pick] = true
               Svc.TeleportService:TeleportToPlaceInstance(PlaceId, pick, LocalPlayer)
               return
           end
       end
       Svc.TeleportService:Teleport(PlaceId, LocalPlayer)
   end)
end

-- Vòng lặp nền không xung đột di chuyển (Cất trái, Chỉ số, Tộc V4, Đồ họa, Random)
task.spawn(function()
   while getgenv().MaoPhacV16_Loaded do
       pcall(function()
           local char, _, hum = GetChar()
           if Cfg.AutoStoreFruit and char then
               for _, cont in ipairs({LocalPlayer:FindFirstChild("Backpack"), char}) do
                   if cont then
                       for _, item in ipairs(cont:GetChildren()) do
                           if item:IsA("Tool") and string.find(item.Name, "Fruit") then
                               local code = DB.SpecialFruits[item.Name] or item:GetAttribute("OriginalName") or (item.Name:gsub(" Fruit", "") .. "-" .. item.Name:gsub(" Fruit", ""))
                               InvokeCommF("StoreFruit", code, item)
                           end
                       end
                   end
               end
           end
           if Cfg.AutoRandomFruit then InvokeCommF("Cousin", "Buy") end
           if Cfg.AutoMagnetGacha then InvokeCommF("MagnetGacha", "Roll") end
           if Cfg.AutoRollBones then InvokeCommF("Bones", "Buy", 1, 1) end
           if Cfg.AutoBuyChip then InvokeCommF("RaidsNpc", "Select", Cfg.SelectedChip) end
           if Cfg.AutoAwaken then InvokeCommF("Awakener", "Awaken") end
           if Cfg.AutoFruitSniper and Cfg.TargetSniperFruit ~= "" then
               local stock = InvokeCommF("GetFruits")
               if type(stock) == "table" then
                   for _, entry in ipairs(stock) do
                       local fn = type(entry) == "table" and (entry.Name or entry[1]) or tostring(entry)
                       if (type(entry) ~= "table" or entry.OnSale ~= false) and string.find(fn, Cfg.TargetSniperFruit, 1, true) then
                           InvokeCommF("PurchaseRawFruit", fn, false)
                           break
                       end
                   end
               end
           end
           if Cfg.AutoStats then
               local d = LocalPlayer:FindFirstChild("Data")
               local pts = d and d:FindFirstChild("Points") and d.Points.Value or 0
               if pts > 0 then InvokeCommF("AddPoint", Cfg.StatTarget, math.min(pts, Cfg.StatPointsPerTick)) end
           end
           if Cfg.AutoRaceV3V4LowHP and hum and hum.Health > 0 then
               if (hum.Health / math.max(1, hum.MaxHealth)) * 100 <= Cfg.RaceHPThreshold then
                   FireCommE("ActivateAbility")
                   FireCommE("ActivateAwakening")
               end
           elseif Cfg.AutoAwakenV4 and char then
               local re = char:FindFirstChild("RaceEnergy")
               if re and re.Value >= 1 then FireCommE("ActivateAwakening") end
           end
           if Cfg.Fullbright and Svc.Lighting then
               Svc.Lighting.Brightness = 2
               Svc.Lighting.ClockTime = 14
               Svc.Lighting.Ambient = Color3.fromRGB(190, 190, 190)
               Svc.Lighting.OutdoorAmbient = Color3.fromRGB(190, 190, 190)
           end
           if Cfg.NoFog and Svc.Lighting then
               Svc.Lighting.FogEnd = 9e9
               Svc.Lighting.FogStart = 9e9
           end
       end)
       task.wait(0.75)
   end
end)

-- Bộ Điều Phối Ưu Tiên Độc Quyền (Master Arbiter)
local function RunMasterArbiter()
   local char, hrp, hum = GetChar()
   if not char or not hrp or not hum or hum.Health <= 0 then
       Core.CancelTween()
       Core.SetNoClip(false)
       return
   end

   -- 0. Thoát hiểm khi máu thấp
   if Cfg.AutoSafeEscape and ((hum.Health / math.max(1, hum.MaxHealth)) * 100) <= Cfg.SafeEscapeHP then
       State.Status = "Đang bay lên cao thoát hiểm"
       Core.SmartTween(CFrame.new(hrp.Position.X, hrp.Position.Y + 420, hrp.Position.Z))
       return
   end

   -- 1. Bay thủ công tới Đảo / Waypoint / Đền Thời Gian
   if State.ManualFlyCF then
       State.Status = "Đang bay tới: " .. State.ManualFlyLabel
       if Core.SmartTween(State.ManualFlyCF) then
           State.ManualFlyCF = nil
           State.Status = "Đã tới: " .. State.ManualFlyLabel
           Core.SetNoClip(false)
       end
       return
   end

   -- 2. Săn Leviathan 4 giai đoạn (Biển 3)
   if Cfg.AutoLeviathan and CurrentSea == 3 then
       if Cfg.AutoBribeSpy then InvokeCommF("InfoLeviathan", "2") end
       local boats = Svc.Workspace:FindFirstChild("Boats")
       local myBoat = nil
       if boats then
           for _, b in ipairs(boats:GetChildren()) do
               local ow = b:FindFirstChild("Owner")
               if ow and tostring(ow.Value) == LocalPlayer.Name then myBoat = b break end
           end
           myBoat = myBoat or boats:FindFirstChild("Beast Hunter")
       end

       local heart = Svc.Workspace:FindFirstChild("LeviathanHeart")
       if heart and myBoat then
           State.LeviStage = "GĐ 4: Kéo Tim về Tiền Đồn Tiki"
           State.Status = State.LeviStage
           SteerBeastHunter(myBoat, Vector3.new(-16546, 20, -172))
           return
       end

       local levi = nil
       for _, e in ipairs(Cache.SeaEntities) do
           if e.Name:find("Leviathan Segment") then levi = e break end
       end
       if not levi then
           for _, e in ipairs(Cache.SeaEntities) do
               if e.Name:find("Leviathan") then levi = e break end
           end
       end
       if levi then
           local lr = levi:FindFirstChild("HumanoidRootPart") or levi.PrimaryPart
           if lr then
               State.LeviStage = "GĐ 3: Đánh " .. levi.Name
               State.Status = State.LeviStage
               Core.EnsureHaki()
               Core.EquipWeapon()
               Core.SmartTween(CFrame.new(lr.Position + Vector3.new(0, 32, 0), lr.Position))
               Core.CastSkills(lr.Position)
               return
           end
       end

       local locs = Svc.Workspace:FindFirstChild("_WorldOrigin") and Svc.Workspace._WorldOrigin:FindFirstChild("Locations")
       local frozen = locs and locs:FindFirstChild("Frozen Dimension")
       if frozen then
           State.LeviStage = "GĐ 2B: Vào Vùng Băng Giá"
           State.Status = State.LeviStage
           Core.SmartTween(frozen.CFrame * CFrame.new(0, 20, 0))
           return
       end

       if not myBoat and Cfg.AutoSpawnBeastHunter then
           InvokeCommF("BuyBoat", "Beast Hunter")
           task.wait(0.3)
       elseif myBoat then
           State.LeviStage = "GĐ 2A: Lái thuyền ra Biển Cấp 6"
           State.Status = State.LeviStage
           SteerBeastHunter(myBoat, Vector3.new(-26500, 15, 26500))
           return
       end
   end

   -- 3. Đảo Tiền Sử, Mirage (Khóa Trăng), Đảo Kitsune
   if Cfg.AutoPrehistoricIsland and CurrentSea == 3 then
       local map = Svc.Workspace:FindFirstChild("Map")
       local pre = map and map:FindFirstChild("PrehistoricIsland")
       if pre then
           State.Status = "Đảo Tiền Sử: Bảo vệ Thánh Tích"
           local golem = Core.FindEnemy("Lava Golem") or Core.FindEnemy("Prehistoric")
           if golem and golem:FindFirstChild("HumanoidRootPart") then
               Core.EnsureHaki()
               Core.EquipWeapon()
               Core.SmartTween(Core.HoverCF(golem.HumanoidRootPart))
               return
           end
           for _, pr in ipairs(pre:GetDescendants()) do
               if pr:IsA("ProximityPrompt") and pr.Enabled then
                   Core.SmartTween(pr.Parent:GetPivot())
                   if type(fireproximityprompt) == "function" then pcall(fireproximityprompt, pr) end
                   return
               end
           end
       end
   end

   if Cfg.AutoMirageIsland and CurrentSea == 3 then
       local locs = Svc.Workspace:FindFirstChild("_WorldOrigin") and Svc.Workspace._WorldOrigin:FindFirstChild("Locations")
       local mir = locs and locs:FindFirstChild("Mirage Island")
       if mir then
           State.Status = "Đang ở Đảo Bí Ẩn (Mirage)"
           Core.SmartTween(mir.CFrame * CFrame.new(0, 110, 0))
           if Cfg.AutoLookMoon and Svc.Workspace.CurrentCamera and Svc.Lighting then
               local mDir = Svc.Lighting:GetMoonDirection()
               local cPos = Svc.Workspace.CurrentCamera.CFrame.Position
               Svc.Workspace.CurrentCamera.CFrame = CFrame.new(cPos, cPos + mDir)
               FireCommE("ActivateAbility")
           end
           return
       end
   end

   if Cfg.AutoKitsuneIsland and CurrentSea == 3 then
       local locs = Svc.Workspace:FindFirstChild("_WorldOrigin") and Svc.Workspace._WorldOrigin:FindFirstChild("Locations")
       local kit = locs and locs:FindFirstChild("Kitsune Island")
       if kit then
           State.Status = "Đang ở Đảo Kitsune"
           for _, obj in ipairs(Svc.Workspace:GetDescendants()) do
               if obj:IsA("BasePart") and (obj.Name == "AzureEmber" or obj.Name:find("Ember")) then
                   Core.SmartTween(obj.CFrame)
                   return
               end
           end
           Core.SmartTween(kit.CFrame * CFrame.new(0, 45, 0))
           return
       end
   end

   -- 4. Sea Beast & Terrorshark
   if Cfg.AutoSeaBeast or Cfg.AutoTerrorshark then
       for _, ent in ipairs(Cache.SeaEntities) do
           local isSB = ent.Name:find("SeaBeast") or (ent.Parent and ent.Parent.Name == "SeaBeasts")
           local isTS = ent.Name:find("Terrorshark")
           if (Cfg.AutoSeaBeast and isSB) or (Cfg.AutoTerrorshark and isTS) then
               local r = ent:FindFirstChild("HumanoidRootPart") or ent:FindFirstChild("RootPart") or ent.PrimaryPart
               if r then
                   State.Status = "Săn Thủy Quái: " .. ent.Name
                   Core.EnsureHaki()
                   Core.EquipWeapon()
                   Core.SmartTween(CFrame.new(r.Position + Vector3.new(0, 34, 0), r.Position))
                   Core.CastSkills(r.Position)
                   return
               end
           end
       end
   end

   -- 5. Nhặt Trái Ác Quỷ & Rương Kho Báu
   if Cfg.AutoCollectFruit and #Cache.Fruits > 0 then
       local f = Cache.Fruits[1]
       local hdl = f:FindFirstChild("Handle") or f:FindFirstChildWhichIsA("BasePart")
       if hdl then
           State.Status = "Bay nhặt trái: " .. f.Name
           Core.SmartTween(hdl.CFrame)
           return
       end
   end

   if Cfg.AutoChestFarm then
       if #Cache.Chests > 0 then
           local near, minD = nil, math.huge
           for _, c in ipairs(Cache.Chests) do
               local p = c:IsA("BasePart") and c or c:FindFirstChildWhichIsA("BasePart")
               if p then
                   local d = (p.Position - hrp.Position).Magnitude
                   if d < minD then minD = d near = p end
               end
           end
           if near then
               State.Status = "Nhặt rương (" .. math.floor(minD) .. "m)"
               Core.SmartTween(near.CFrame)
               return
           end
       elseif Cfg.ChestHopServer then
           State.Status = "Hết rương — Đang đổi máy chủ..."
           Core.HopServer(true)
           return
       end
   end

   -- 6. Raid & Thử Thách Tộc V4
   if Cfg.AutoStartRaid then
       pcall(function()
           local map = Svc.Workspace:FindFirstChild("Map")
           if not (map and map:FindFirstChild("RaidMap")) then
               local bc = map and map:FindFirstChild("Boat Castle")
               local cd = bc and bc:FindFirstChild("RaidSummon2") and bc.RaidSummon2.Button.Main:FindFirstChildOfClass("ClickDetector")
               if cd and type(fireclickdetector) == "function" then fireclickdetector(cd) end
           end
       end)
   end

   if Cfg.AutoRaid then
       local mob = Core.FindEnemy(nil)
       if mob and mob:FindFirstChild("HumanoidRootPart") then
           State.Status = "Dọn quái Raid: " .. mob.Name
           Core.EnsureHaki()
           Core.EquipWeapon()
           Core.SmartTween(Core.HoverCF(mob.HumanoidRootPart))
           Core.BringEnemies(nil, mob.HumanoidRootPart.CFrame)
           return
       else
           local locs = Svc.Workspace:FindFirstChild("_WorldOrigin") and Svc.Workspace._WorldOrigin:FindFirstChild("Locations")
           if locs then
               for i = 5, 1, -1 do
                   local isl = locs:FindFirstChild("Island " .. tostring(i))
                   if isl then
                       State.Status = "Đi Raid — Đảo " .. tostring(i)
                       Core.SmartTween(isl.CFrame * CFrame.new(0, 55, 0))
                       return
                   end
               end
           end
       end
   end

   if Cfg.AutoTrialV4 then
       local mob = Core.FindEnemy(nil)
       if mob and mob:FindFirstChild("HumanoidRootPart") and (mob.HumanoidRootPart.Position - hrp.Position).Magnitude <= 600 then
           State.Status = "Vượt Thử Thách V4: " .. mob.Name
           Core.EnsureHaki()
           Core.EquipWeapon()
           Core.SmartTween(Core.HoverCF(mob.HumanoidRootPart))
           return
       end
       for _, obj in ipairs(Svc.Workspace:GetDescendants()) do
           if obj:IsA("BasePart") and (obj.Name == "Finish" or obj.Name == "TrialFinish" or obj.Name == "Altar") and (obj.Position - hrp.Position).Magnitude <= 1200 then
               State.Status = "Tiến tới Đích Thử Thách V4"
               Core.SmartTween(obj.CFrame * CFrame.new(0, 4, 0))
               return
           end
       end
   end

   -- 7. Săn Tiền Thưởng (Auto Bounty)
   if Cfg.AutoBountyHunt then
       local tgt, bestD = nil, math.huge
       for _, plr in ipairs(Players:GetPlayers()) do
           if plr ~= LocalPlayer and plr.Character then
               local pr = plr.Character:FindFirstChild("HumanoidRootPart")
               local ph = plr.Character:FindFirstChildOfClass("Humanoid")
               if pr and ph and ph.Health > 0 and not plr.Character:FindFirstChildOfClass("ForceField") then
                   local d = (pr.Position - hrp.Position).Magnitude
                   if d < bestD then bestD = d tgt = plr end
               end
           end
       end
       if tgt then
           State.Status = "Săn Tiền Thưởng: " .. tgt.Name
           local tr = tgt.Character.HumanoidRootPart
           local pred = tr.Position + (Cfg.SilentAimPredict and (tr.AssemblyLinearVelocity * 0.16) or Vector3.zero)
           Core.EnsureHaki()
           Core.SmartTween(CFrame.new(pred + Vector3.new(0, 6, 4), pred))
           if Cfg.ComboUseMelee then Core.EquipWeapon("Melee") Core.CastSkills(pred, {"Z","X","C"}) end
           if Cfg.ComboUseFruit then Core.EquipWeapon("Blox Fruit") Core.CastSkills(pred, {"Z","X","C","V"}) end
           if Cfg.ComboUseSword then Core.EquipWeapon("Sword") Core.CastSkills(pred, {"Z","X"}) end
           if Cfg.ComboUseGun then Core.EquipWeapon("Gun") Core.CastSkills(pred, {"Z","X"}) end
           return
       elseif Cfg.AutoBountyHop then
           State.Status = "Hết mục tiêu — Đang đổi máy chủ..."
           Core.HopServer(false)
           return
       end
   end

   -- 8. Sự kiện Nam Châm XX:00, Hút Phế Liệu & 40 Bí Mật Đảo Sea 1
   if Cfg.AutoMagnetScrap then
       for _, obj in ipairs(Svc.Workspace:GetChildren()) do
           if obj:IsA("BasePart") and (obj.Name:find("Scrap") or obj.Name:find("Magnetic")) and (obj.Position - hrp.Position).Magnitude < 160 then
               State.Status = "Đang hút Phế Liệu Từ Trường"
               Core.SmartTween(obj.CFrame)
               return
           end
       end
   end

   if Cfg.AutoHourlyMagnetEvent then
       local mMob = Core.FindEnemy("Magnetic")
       if mMob and mMob:FindFirstChild("HumanoidRootPart") then
           State.Status = "Săn Quái Nam Châm XX:00"
           Core.EnsureHaki()
           Core.EquipWeapon()
           Core.SmartTween(Core.HoverCF(mMob.HumanoidRootPart))
           Core.BringEnemies(mMob.Name, mMob.HumanoidRootPart.CFrame)
           return
       end
   end

   if Cfg.Auto40Secrets and CurrentSea == 1 then
       State.Status = "Giải Bí Mật Đảo Biển 1"
       if Cfg.AutoUnlockWorldMap then InvokeCommF("SecretsMaster", "UnlockMap") end
       for _, pr in ipairs(Cache.SecretPrompts) do
           if pr and pr.Parent and pr.Enabled then
               Core.SmartTween(pr.Parent:GetPivot())
               if type(fireproximityprompt) == "function" then pcall(fireproximityprompt, pr) end
               return
           end
       end
       local sMob = Core.FindEnemy("Awakened") or Core.FindEnemy("Secret") or Core.FindEnemy("Evil Slime")
       if sMob and sMob:FindFirstChild("HumanoidRootPart") then
           Core.EnsureHaki()
           Core.EquipWeapon()
           Core.SmartTween(Core.HoverCF(sMob.HumanoidRootPart))
           return
       end
   end

   -- 9. Săn Boss, Tinh Anh, Vua Bánh & Farm Xương
   if Cfg.AutoEliteHunter then
       local el = Core.FindEnemy("Diablo") or Core.FindEnemy("Deandre") or Core.FindEnemy("Urban")
       if el and el:FindFirstChild("HumanoidRootPart") then
           State.Status = "Săn Tinh Anh: " .. el.Name
           Core.EnsureHaki()
           Core.EquipWeapon()
           Core.SmartTween(Core.HoverCF(el.HumanoidRootPart))
           return
       else
           State.Status = "Đang nhận nhiệm vụ Tinh Anh..."
           InvokeCommF("EliteHunter")
       end
   end

   if Cfg.AutoFarmBoss or Cfg.AutoFarmAllBosses or Cfg.AutoDoughKing or Cfg.AutoRipIndra then
       local boss = nil
       if Cfg.AutoRipIndra then boss = Core.FindEnemy("rip_indra") end
       if not boss and Cfg.AutoDoughKing then boss = Core.FindEnemy("Dough King") end
       if not boss and Cfg.AutoFarmBoss and Cfg.SelectedBoss ~= "" then boss = Core.FindEnemy(Cfg.SelectedBoss) end
       if not boss and Cfg.AutoFarmAllBosses and #Cache.Bosses > 0 then boss = Cache.Bosses[1] end
       if boss and boss:FindFirstChild("HumanoidRootPart") then
           State.Status = "Hạ Boss: " .. boss.Name
           Core.EnsureHaki()
           Core.EquipWeapon()
           Core.SmartTween(Core.HoverCF(boss.HumanoidRootPart))
           return
       end
   end

   if Cfg.AutoCakePrince then
       local prince = Core.FindEnemy("Cake Prince") or Core.FindEnemy("Dough King")
       if prince and prince:FindFirstChild("HumanoidRootPart") then
           State.Status = "Đánh: " .. prince.Name
           Core.EnsureHaki()
           Core.EquipWeapon()
           Core.SmartTween(Core.HoverCF(prince.HumanoidRootPart))
           return
       end
       local cMob = Core.FindEnemy("Cookie Crafter") or Core.FindEnemy("Cake Guard") or Core.FindEnemy("Baking Staff") or Core.FindEnemy("Head Baker")
       if cMob and cMob:FindFirstChild("HumanoidRootPart") then
           State.Status = "Tích quái Vua Bánh: " .. cMob.Name
           Core.EnsureHaki()
           Core.EquipWeapon()
           Core.SmartTween(Core.HoverCF(cMob.HumanoidRootPart))
           Core.BringEnemies(cMob.Name, cMob.HumanoidRootPart.CFrame)
           return
       end
       Core.SmartTween(CFrame.new(-2021, 60, -12028))
       return
   end

   if Cfg.AutoFarmBones then
       local bMob = Core.FindEnemy("Reborn Skeleton") or Core.FindEnemy("Living Zombie") or Core.FindEnemy("Demonic Soul") or Core.FindEnemy("Posessed Mummy")
       if bMob and bMob:FindFirstChild("HumanoidRootPart") then
           State.Status = "Cày Xương: " .. bMob.Name
           Core.EnsureHaki()
           Core.EquipWeapon()
           Core.SmartTween(Core.HoverCF(bMob.HumanoidRootPart))
           Core.BringEnemies(bMob.Name, bMob.HumanoidRootPart.CFrame)
           return
       end
       Core.SmartTween(CFrame.new(-9505, 195, 6158))
       return
   end

   -- 10. Farm 13 Nguyên Liệu & Đai Võ Đường / Tộc Rồng
   if Cfg.AutoFarmMaterials then
       local mat = DB.Materials[Cfg.SelectedMaterial]
       if mat then
           State.Status = "Farm: " .. Cfg.SelectedMaterial
           local mob = Core.FindEnemy(mat.Mob)
           if mob and mob:FindFirstChild("HumanoidRootPart") then
               Core.EnsureHaki()
               Core.EquipWeapon()
               Core.SmartTween(Core.HoverCF(mob.HumanoidRootPart))
               Core.BringEnemies(mat.Mob, mob.HumanoidRootPart.CFrame)
               return
           end
           Core.SmartTween(mat.Pos)
           return
       end
   end

   if (Cfg.AutoDojoBelt or Cfg.AutoDracoRace) and CurrentSea == 3 then
       State.Status = Cfg.AutoDojoBelt and "Làm Đai Võ Đường (Dojo)" or "Nâng Cấp Tộc Rồng"
       InvokeCommF("DojoQuest", "Claim")
       InvokeCommF("DojoQuest", "Start")
       local dMob = Core.FindEnemy("Dragon Crew") or Core.FindEnemy("Hydra")
       if dMob and dMob:FindFirstChild("HumanoidRootPart") then
           Core.EnsureHaki()
           Core.EquipWeapon()
           Core.SmartTween(Core.HoverCF(dMob.HumanoidRootPart))
           Core.BringEnemies(dMob.Name, dMob.HumanoidRootPart.CFrame)
           return
       end
       Core.SmartTween(CFrame.new(5832, 1205, 860))
       return
   end

   -- 11. Cày Cấp 1 -> 2800 (gồm Đảo Chìm) & Thông Thạo & Quái Chỉ Định / Gần Nhất
   if Cfg.AutoFarmLevel then
       local qData = Core.FindQuestForLevel()
       if qData then
           if qData.Submerged and hrp.Position.Y > -500 then
               State.Status = "Đang lặn xuống Đảo Chìm..."
               pcall(function()
                   local sub = Svc.ReplicatedStorage:FindFirstChild("Modules")
                   local net = sub and sub:FindFirstChild("Net")
                   local speak = net and net:FindFirstChild("RF/SubmarineWorkerSpeak")
                   if speak then speak:InvokeServer("TravelToSubmergedIsland") end
               end)
               Core.SmartTween(CFrame.new(-16224, 15, 439))
               return
           end

           local pg = LocalPlayer:FindFirstChild("PlayerGui")
           local qFrame = pg and pg:FindFirstChild("Main") and pg.Main:FindFirstChild("Quest")
           local hasQ = false
           if qFrame and qFrame.Visible then
               local title = qFrame:FindFirstChild("Container") and qFrame.Container:FindFirstChild("QuestTitle") and qFrame.Container.QuestTitle:FindFirstChild("Title")
               if title and QuestTitleMatches(title.Text, qData.Mon) then
                   hasQ = true
               else
                   InvokeCommF("AbandonQuest")
                   task.wait(0.15)
               end
           end

           if not hasQ then
               local npcCF = (qData.Sea == 1) and Core.ResolveQuestNPC(qData.NPC) or qData.NPC
               State.Status = "Nhận nhiệm vụ: " .. qData.Mon
               local atNPC = Core.SmartTween(npcCF)
               if atNPC or (hrp.Position - npcCF.Position).Magnitude <= 20 then
                   InvokeCommF("StartQuest", qData.Quest, qData.Id)
                   if Cfg.AutoSetSpawn then InvokeCommF("SetSpawnPoint") end
                   task.wait(0.2)
               end
               return
           end

           local mob = Core.FindEnemy(qData.Mon)
           if mob and mob:FindFirstChild("HumanoidRootPart") then
               local mh = mob:FindFirstChildOfClass("Humanoid")
               local mr = mob.HumanoidRootPart
               Core.EnsureHaki()
               if Cfg.AutoMastery and mh and mh.MaxHealth > 0 and ((mh.Health / mh.MaxHealth) * 100) <= Cfg.MasteryHPPercent then
                   State.Status = "Dứt điểm Thông Thạo (" .. Cfg.MasteryWeapon .. ")"
                   Core.EquipWeapon(Cfg.MasteryWeapon)
                   Core.CastSkills(mr.Position)
               else
                   State.Status = "Cày cấp: " .. qData.Mon
                   Core.EquipWeapon()
               end
               Core.SmartTween(Core.HoverCF(mr))
               Core.BringEnemies(qData.Mon, mr.CFrame)
               return
           else
               State.Status = "Bay tới bãi: " .. qData.Mon
               Core.SmartTween(qData.Spawn * CFrame.new(0, 18, 0))
               return
           end
       end
   end

   if Cfg.AutoFarmSelectedMob and Cfg.SelectedMob ~= "" then
       local mob = Core.FindEnemy(Cfg.SelectedMob)
       if mob and mob:FindFirstChild("HumanoidRootPart") then
           State.Status = "Đánh quái: " .. Cfg.SelectedMob
           Core.EnsureHaki()
           Core.EquipWeapon()
           Core.SmartTween(Core.HoverCF(mob.HumanoidRootPart))
           Core.BringEnemies(Cfg.SelectedMob, mob.HumanoidRootPart.CFrame)
           return
       end
   end

   if Cfg.AutoFarmNearest or Cfg.AutoMastery then
       local mob = Core.FindEnemy(nil)
       if mob and mob:FindFirstChild("HumanoidRootPart") then
           local mh = mob:FindFirstChildOfClass("Humanoid")
           local mr = mob.HumanoidRootPart
           Core.EnsureHaki()
           if Cfg.AutoMastery and mh and mh.MaxHealth > 0 and ((mh.Health / mh.MaxHealth) * 100) <= Cfg.MasteryHPPercent then
               State.Status = "Kết liễu Thông Thạo: " .. Cfg.MasteryWeapon
               Core.EquipWeapon(Cfg.MasteryWeapon)
               Core.CastSkills(mr.Position)
           else
               State.Status = "Đánh quái gần nhất: " .. mob.Name
               Core.EquipWeapon()
           end
           Core.SmartTween(Core.HoverCF(mr))
           Core.BringEnemies(mob.Name, mr.CFrame)
           return
       end
   end

   -- 12. Câu Cá Tự Động (FishReplicated + ProximityPrompt dự phòng)
   if Cfg.AutoFishing then
       State.Status = "Đang câu cá tự động..."
       local fishRep = Svc.ReplicatedStorage:FindFirstChild("FishReplicated")
       local fishReq = fishRep and fishRep:FindFirstChild("FishingRequest")
       local rod = char:FindFirstChildOfClass("Tool")
       if not rod or not string.find(string.lower(rod.Name), "rod") then
           local bp = LocalPlayer:FindFirstChild("Backpack")
           if bp then
               for _, item in ipairs(bp:GetChildren()) do
                   if item:IsA("Tool") and string.find(string.lower(item.Name), "rod") then
                       pcall(function() hum:EquipTool(item) end)
                       rod = item
                       break
                   end
               end
           end
       end
       if fishReq then
           pcall(function()
               fishReq:InvokeServer("CastLineAtLocation", hrp.Position + hrp.CFrame.LookVector * 18, 100, true)
               task.wait(0.2)
               fishReq:InvokeServer("Catch", 1)
           end)
       elseif rod then
           pcall(function() rod:Activate() end)
       end
       return
   end

   -- Không còn tác vụ bay nào đang chạy -> Dừng sạch Tween & NoClip
   State.Status = "Sẵn sàng"
   if State.NoClipActive then
       Core.CancelTween()
       Core.SetNoClip(false)
   end
end

task.spawn(function()
   while getgenv().MaoPhacV16_Loaded do
       pcall(RunMasterArbiter)
       task.wait(0.08)
   end
end)

-- // ====================================================================
-- // 6. ĐỊNH VỊ ESP 5 LỚP TÁI SỬ DỤNG BỘ NHỚ (OBJECT POOLING ZERO-LAG)
-- // ====================================================================
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "MP16_ESPPool"
local ESPPool = {}

local function SetESPTag(key, part, txt, color)
   if not part or not part.Parent then return end
   local entry = ESPPool[key]
   if not entry or not entry.Gui or not entry.Gui.Parent then
       local bb = Instance.new("BillboardGui")
       bb.Size = UDim2.new(0, 175, 0, 28)
       bb.StudsOffset = Vector3.new(0, 3, 0)
       bb.AlwaysOnTop = true
       bb.Parent = ESPFolder

       local lbl = Instance.new("TextLabel")
       lbl.Size = UDim2.new(1, 0, 1, 0)
       lbl.BackgroundTransparency = 1
       lbl.Font = Enum.Font.GothamBold
       lbl.TextSize = 11
       lbl.TextStrokeTransparency = 0.25
       lbl.Parent = bb

       entry = {Gui = bb, Label = lbl}
       ESPPool[key] = entry
   end
   entry.Gui.Adornee = part
   entry.Gui.Enabled = true
   entry.Label.Text = txt
   entry.Label.TextColor3 = color
end

local function RefreshESP()
   local activeKeys = {}
   local _, hrp = GetChar()
   if hrp then
       if Cfg.ESP_Players then
           for _, plr in ipairs(Players:GetPlayers()) do
               if plr ~= LocalPlayer and plr.Character then
                   local hd = plr.Character:FindFirstChild("Head")
                   local hm = plr.Character:FindFirstChildOfClass("Humanoid")
                   if hd and hm and hm.Health > 0 then
                       local d = math.floor((hd.Position - hrp.Position).Magnitude)
                       SetESPTag(hd, hd, string.format("%s [%d máu • %dm]", plr.Name, math.floor(hm.Health), d), Color3.fromRGB(255, 95, 115))
                       activeKeys[hd] = true
                   end
               end
           end
       end
       if Cfg.ESP_Fruits then
           for _, f in ipairs(Cache.Fruits) do
               local p = f:FindFirstChild("Handle") or f:FindFirstChildWhichIsA("BasePart")
               if p then
                   local d = math.floor((p.Position - hrp.Position).Magnitude)
                   SetESPTag(p, p, "Trái: " .. f.Name .. " [" .. d .. "m]", Color3.fromRGB(255, 215, 70))
                   activeKeys[p] = true
               end
           end
       end
       if Cfg.ESP_Chests then
           for _, c in ipairs(Cache.Chests) do
               local p = c:IsA("BasePart") and c or c:FindFirstChildWhichIsA("BasePart")
               if p then
                   local d = math.floor((p.Position - hrp.Position).Magnitude)
                   if d <= 2800 then
                       SetESPTag(p, p, "Rương [" .. d .. "m]", Color3.fromRGB(95, 235, 255))
                       activeKeys[p] = true
                   end
               end
           end
       end
       if Cfg.ESP_Bosses then
           for _, b in ipairs(Cache.Bosses) do
               local hd = b:FindFirstChild("Head") or b:FindFirstChild("HumanoidRootPart")
               if hd then
                   local d = math.floor((hd.Position - hrp.Position).Magnitude)
                   SetESPTag(hd, hd, "BOSS: " .. b.Name .. " [" .. d .. "m]", Color3.fromRGB(255, 55, 80))
                   activeKeys[hd] = true
               end
           end
       end
       if Cfg.ESP_SeaEvents then
           local locs = Svc.Workspace:FindFirstChild("_WorldOrigin") and Svc.Workspace._WorldOrigin:FindFirstChild("Locations")
           if locs then
               local mapNames = {
                   ["Mirage Island"] = "Đảo Bí Ẩn",
                   ["Frozen Dimension"] = "Vùng Băng Giá",
                   ["Kitsune Island"] = "Đảo Kitsune",
                   ["Prehistoric Island"] = "Đảo Tiền Sử",
               }
               for rawN, vnN in pairs(mapNames) do
                   local loc = locs:FindFirstChild(rawN)
                   if loc and loc:IsA("BasePart") then
                       local d = math.floor((loc.Position - hrp.Position).Magnitude)
                       SetESPTag(loc, loc, vnN .. " [" .. d .. "m]", Color3.fromRGB(190, 120, 255))
                       activeKeys[loc] = true
                   end
               end
           end
       end
   end
   for k, entry in pairs(ESPPool) do
       if not activeKeys[k] then
           if not k or not k.Parent then
               if entry.Gui then entry.Gui:Destroy() end
               ESPPool[k] = nil
           else
               entry.Gui.Enabled = false
           end
       end
   end
end

task.spawn(function()
   while getgenv().MaoPhacV16_Loaded do
       if Cfg.ESP_Players or Cfg.ESP_Fruits or Cfg.ESP_Chests or Cfg.ESP_Bosses or Cfg.ESP_SeaEvents or next(ESPPool) ~= nil then
           pcall(RefreshESP)
       end
       task.wait(1.0)
   end
end)

-- // ====================================================================
-- // 7. GIAO DIỆN LIQUID GLASS 2.0 THUẦN VIỆT (ZERO-BUG MOBILE ENGINE)
-- // ====================================================================
local UI = {
   Themes = {
       ["Hắc Diện Đỏ Huyết"] = {
           Obsidian = Color3.fromRGB(11, 10, 15),
           Card = Color3.fromRGB(22, 17, 25),
           Primary = Color3.fromRGB(235, 38, 72),
           Bright = Color3.fromRGB(255, 82, 112),
           Dark = Color3.fromRGB(120, 16, 38),
           Rim = Color3.fromRGB(255, 225, 232),
           Text = Color3.fromRGB(248, 245, 248),
           SubText = Color3.fromRGB(185, 175, 188),
           TrackOff = Color3.fromRGB(48, 38, 52),
       },
       ["Hồng Lam Bão Tố"] = {
           Obsidian = Color3.fromRGB(12, 11, 20),
           Card = Color3.fromRGB(22, 20, 34),
           Primary = Color3.fromRGB(0, 200, 245),
           Bright = Color3.fromRGB(255, 70, 175),
           Dark = Color3.fromRGB(45, 35, 115),
           Rim = Color3.fromRGB(225, 248, 255),
           Text = Color3.fromRGB(245, 248, 255),
           SubText = Color3.fromRGB(175, 185, 210),
           TrackOff = Color3.fromRGB(42, 42, 65),
       },
       ["Lam Ngọc Pha Lê"] = {
           Obsidian = Color3.fromRGB(10, 16, 26),
           Card = Color3.fromRGB(18, 28, 42),
           Primary = Color3.fromRGB(56, 189, 248),
           Bright = Color3.fromRGB(125, 225, 255),
           Dark = Color3.fromRGB(22, 78, 120),
           Rim = Color3.fromRGB(225, 248, 255),
           Text = Color3.fromRGB(244, 249, 255),
           SubText = Color3.fromRGB(170, 195, 215),
           TrackOff = Color3.fromRGB(40, 56, 78),
       },
       ["Lục Bảo Huyền Ảo"] = {
           Obsidian = Color3.fromRGB(10, 20, 16),
           Card = Color3.fromRGB(16, 30, 25),
           Primary = Color3.fromRGB(16, 195, 130),
           Bright = Color3.fromRGB(90, 240, 175),
           Dark = Color3.fromRGB(14, 82, 58),
           Rim = Color3.fromRGB(225, 255, 242),
           Text = Color3.fromRGB(244, 255, 250),
           SubText = Color3.fromRGB(170, 205, 190),
           TrackOff = Color3.fromRGB(38, 60, 52),
       },
   },
   GlassStrokes = {},
   RefreshCallbacks = {},
   ThemeUpdaters = {},
}

local ActiveTheme = UI.Themes[Cfg.Theme] or UI.Themes["Hắc Diện Đỏ Huyết"]

local GuiParent = GetSafeGuiParent()
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MaoPhacV16_LiquidGlass"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local pOk = pcall(function() ScreenGui.Parent = GuiParent end)
if not pOk or not ScreenGui.Parent then
   ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui", 10)
end
ESPFolder.Parent = ScreenGui

local function Tween(obj, dur, props, style, dir)
   local tw = Svc.TweenService:Create(obj, TweenInfo.new(dur or 0.24, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
   tw:Play()
   return tw
end

local function ApplyGlass(obj, radius, bgTrans, strokeThick, isCard)
   obj.BackgroundColor3 = isCard and ActiveTheme.Card or ActiveTheme.Obsidian
   obj.BackgroundTransparency = bgTrans or 0.18
   obj.BorderSizePixel = 0

   local c = Instance.new("UICorner")
   c.CornerRadius = UDim.new(0, radius or 14)
   c.Parent = obj

   local sheen = Instance.new("UIGradient")
   sheen.Rotation = 128
   sheen.Color = ColorSequence.new({
       ColorSequenceKeypoint.new(0.0, ActiveTheme.Rim),
       ColorSequenceKeypoint.new(0.38, isCard and ActiveTheme.Card or ActiveTheme.Obsidian),
       ColorSequenceKeypoint.new(1.0, ActiveTheme.Obsidian),
   })
   sheen.Transparency = NumberSequence.new({
       NumberSequenceKeypoint.new(0.0, 0.72),
       NumberSequenceKeypoint.new(0.45, 0.90),
       NumberSequenceKeypoint.new(1.0, 0.82),
   })
   sheen.Parent = obj

   local st = Instance.new("UIStroke")
   st.Thickness = strokeThick or 1.25
   st.Color = Color3.new(1, 1, 1)
   st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
   st.Parent = obj

   local rimGrad = Instance.new("UIGradient")
   rimGrad.Rotation = 38
   rimGrad.Color = ColorSequence.new({
       ColorSequenceKeypoint.new(0.0, ActiveTheme.Bright),
       ColorSequenceKeypoint.new(0.35, ActiveTheme.Rim),
       ColorSequenceKeypoint.new(0.70, ActiveTheme.Dark),
       ColorSequenceKeypoint.new(1.0, ActiveTheme.Primary),
   })
   rimGrad.Parent = st

   table.insert(UI.GlassStrokes, {Obj = obj, Sheen = sheen, RimGrad = rimGrad, IsCard = isCard})
   return st
end

local function AttachTouchRipple(btn)
   btn.ClipsDescendants = true
   btn.InputBegan:Connect(function(input)
       if not Cfg.TouchRipple or Cfg.LiteUIMode then return end
       if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
           local rip = Instance.new("Frame")
           rip.AnchorPoint = Vector2.new(0.5, 0.5)
           rip.Size = UDim2.new(0, 10, 0, 10)
           local relX = input.Position.X - btn.AbsolutePosition.X
           local relY = input.Position.Y - btn.AbsolutePosition.Y
           rip.Position = UDim2.new(0, relX, 0, relY)
           rip.BackgroundColor3 = ActiveTheme.Rim
           rip.BackgroundTransparency = 0.45
           rip.ZIndex = btn.ZIndex + 3
           rip.Parent = btn
           Instance.new("UICorner", rip).CornerRadius = UDim.new(1, 0)
           Tween(rip, 0.38, {Size = UDim2.new(0, 180, 0, 180), BackgroundTransparency = 1}, Enum.EasingStyle.Quad)
           task.delay(0.4, function() if rip and rip.Parent then rip:Destroy() end end)
       end
   end)
end

-- Hàm kéo thả tương thích chạm Mobile (phân biệt chạm mở vs kéo di chuyển)
local function MakeDraggable(targetFrame, handle, onTap, clampViewport)
   local dragging, dragInput, dragStart, startPos, moved = false, nil, nil, nil, false
   handle.InputBegan:Connect(function(input)
       if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
           dragging = true
           dragInput = input
           dragStart = input.Position
           startPos = targetFrame.Position
           moved = false
       end
   end)
   AddConn(Svc.UserInputService.InputChanged:Connect(function(input)
       if not dragging then return end
       if input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement then
           local delta = input.Position - dragStart
           if delta.Magnitude > 8 then moved = true end
           if moved then
               local nx = startPos.X.Offset + delta.X
               local ny = startPos.Y.Offset + delta.Y
               if clampViewport and Svc.Workspace.CurrentCamera then
                   local vp = Svc.Workspace.CurrentCamera.ViewportSize
                   if vp.X > 100 and vp.Y > 100 then
                       nx = math.clamp(nx, 4, vp.X - targetFrame.AbsoluteSize.X - 4)
                       ny = math.clamp(ny, 4, vp.Y - targetFrame.AbsoluteSize.Y - 4)
                   end
               end
               targetFrame.Position = UDim2.new(startPos.X.Scale, nx, startPos.Y.Scale, ny)
           end
       end
   end))
   AddConn(Svc.UserInputService.InputEnded:Connect(function(input)
       if not dragging then return end
       if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
           dragging = false
           dragInput = nil
           if not moved and onTap then
               onTap()
           end
       end
   end))
end

-- Thông báo nổi Đảo Động (Dynamic Island Toast)
local ToastHolder = Instance.new("Frame")
ToastHolder.Size = UDim2.new(0, 320, 0, 110)
ToastHolder.Position = UDim2.new(0.5, -160, 0, 12)
ToastHolder.BackgroundTransparency = 1
ToastHolder.ZIndex = 60
ToastHolder.Parent = ScreenGui
local ToastLay = Instance.new("UIListLayout", ToastHolder)
ToastLay.Padding = UDim.new(0, 6)
ToastLay.HorizontalAlignment = Enum.HorizontalAlignment.Center

local function Notify(title, text)
   pcall(function()
       local toast = Instance.new("Frame")
       toast.Size = UDim2.new(0, 40, 0, 36)
       toast.ClipsDescendants = true
       toast.ZIndex = 61
       toast.Parent = ToastHolder
       ApplyGlass(toast, 18, 0.12, 1.4, false)

       local dot = Instance.new("Frame")
       dot.Size = UDim2.new(0, 10, 0, 10)
       dot.Position = UDim2.new(0, 12, 0.5, -5)
       dot.BackgroundColor3 = ActiveTheme.Bright
       dot.ZIndex = 62
       dot.Parent = toast
       Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

       local lbl = Instance.new("TextLabel")
       lbl.Size = UDim2.new(1, -36, 1, 0)
       lbl.Position = UDim2.new(0, 28, 0, 0)
       lbl.BackgroundTransparency = 1
       lbl.Font = Enum.Font.GothamSemibold
       lbl.TextSize = 11
       lbl.TextColor3 = ActiveTheme.Text
       lbl.TextXAlignment = Enum.TextXAlignment.Left
       lbl.TextTruncate = Enum.TextTruncate.AtEnd
       lbl.Text = title .. " • " .. text
       lbl.ZIndex = 62
       lbl.Parent = toast

       Tween(toast, 0.36, {Size = UDim2.new(0, 310, 0, 36)}, Enum.EasingStyle.Back)
       task.delay(2.4, function()
           if toast and toast.Parent then
               Tween(toast, 0.25, {Size = UDim2.new(0, 20, 0, 0), BackgroundTransparency = 1})
               task.delay(0.28, function() if toast then toast:Destroy() end end)
           end
       end)
   end)
end

-- Biểu tượng Đôi Mắt Đỏ Rực Phát Sáng
local function BuildCrimsonEyes(parent, sz, pos)
   local h = Instance.new("Frame")
   h.Size = sz
   h.Position = pos
   h.BackgroundColor3 = Color3.fromRGB(10, 6, 10)
   h.ZIndex = parent.ZIndex + 1
   h.Parent = parent
   Instance.new("UICorner", h).CornerRadius = UDim.new(1, 0)

   local st = Instance.new("UIStroke", h)
   st.Color = Color3.fromRGB(255, 35, 65)
   st.Thickness = 1.6

   local function Eye(xScale, rot)
       local e = Instance.new("Frame")
       e.Size = UDim2.new(0.32, 0, 0.16, 0)
       e.Position = UDim2.new(xScale, 0, 0.42, 0)
       e.Rotation = rot
       e.BackgroundColor3 = Color3.fromRGB(255, 35, 65)
       e.BorderSizePixel = 0
       e.ZIndex = h.ZIndex + 1
       e.Parent = h
       Instance.new("UICorner", e).CornerRadius = UDim.new(1, 0)
       return e
   end
   local lE = Eye(0.13, 14)
   local rE = Eye(0.55, -14)

   task.spawn(function()
       while getgenv().MaoPhacV16_Loaded and h and h.Parent do
           if not Cfg.LiteUIMode then
               Tween(st, 1.0, {Transparency = 0.55}, Enum.EasingStyle.Sine)
               Tween(lE, 1.0, {BackgroundColor3 = Color3.fromRGB(255, 95, 120)}, Enum.EasingStyle.Sine)
               Tween(rE, 1.0, {BackgroundColor3 = Color3.fromRGB(255, 95, 120)}, Enum.EasingStyle.Sine)
           end
           task.wait(1.0)
           if not Cfg.LiteUIMode then
               Tween(st, 1.0, {Transparency = 0.05}, Enum.EasingStyle.Sine)
               Tween(lE, 1.0, {BackgroundColor3 = Color3.fromRGB(220, 20, 45)}, Enum.EasingStyle.Sine)
               Tween(rE, 1.0, {BackgroundColor3 = Color3.fromRGB(220, 20, 45)}, Enum.EasingStyle.Sine)
           end
           task.wait(1.0)
       end
   end)
   return h
end

-- Khung Chính Liquid Glass (Có UIScale riêng, KHÔNG đặt UIScale trên ScreenGui)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MaoPhacMain"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Size = UDim2.new(0, 560, 0, 355)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.ClipsDescendants = true
MainFrame.Visible = true
MainFrame.ZIndex = 10
MainFrame.Parent = ScreenGui
ApplyGlass(MainFrame, 20, 0.14, 1.6, false)

local MainUIScale = Instance.new("UIScale", MainFrame)
local function UpdateMainScale()
   local cam = Svc.Workspace.CurrentCamera
   if not cam then MainUIScale.Scale = 0.9 return end
   local vp = cam.ViewportSize
   if vp.X > 100 and vp.Y > 100 then
       local sx = (vp.X - 20) / 570
       local sy = (vp.Y - 20) / 365
       MainUIScale.Scale = math.clamp(math.min(sx, sy), 0.62, 1.0)
   else
       MainUIScale.Scale = 0.85
   end
end
UpdateMainScale()
if Svc.Workspace.CurrentCamera then
   AddConn(Svc.Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateMainScale))
end

local TopRim = Instance.new("Frame")
TopRim.Size = UDim2.new(0.84, 0, 0, 1)
TopRim.Position = UDim2.new(0.08, 0, 0, 1)
TopRim.BackgroundColor3 = ActiveTheme.Rim
TopRim.BackgroundTransparency = 0.5
TopRim.BorderSizePixel = 0
TopRim.ZIndex = 15
TopRim.Parent = MainFrame

-- Nút Nổi Bật/Tắt Kéo Thả (Tách chạm vs kéo chính xác trên Mobile)
local TogglePill = Instance.new("TextButton")
TogglePill.Name = "MaoPhacToggle"
TogglePill.Size = UDim2.new(0, 138, 0, 38)
TogglePill.Position = UDim2.new(0, 14, 0, 68)
TogglePill.Text = ""
TogglePill.AutoButtonColor = false
TogglePill.ZIndex = 30
TogglePill.Parent = ScreenGui
ApplyGlass(TogglePill, 19, 0.12, 1.5, false)
BuildCrimsonEyes(TogglePill, UDim2.new(0, 26, 0, 26), UDim2.new(0, 6, 0.5, -13))

local PillLbl = Instance.new("TextLabel")
PillLbl.Size = UDim2.new(1, -38, 1, 0)
PillLbl.Position = UDim2.new(0, 36, 0, 0)
PillLbl.BackgroundTransparency = 1
PillLbl.Font = Enum.Font.GothamBold
PillLbl.TextSize = 12
PillLbl.TextColor3 = ActiveTheme.Text
PillLbl.TextXAlignment = Enum.TextXAlignment.Left
PillLbl.Text = "MaoPhac v16"
PillLbl.ZIndex = 31
PillLbl.Parent = TogglePill

local IsOpen = true
local function ToggleMenu(forceState)
   if forceState ~= nil then IsOpen = forceState else IsOpen = not IsOpen end
   MainFrame.Visible = IsOpen
end

MakeDraggable(TogglePill, TogglePill, function()
   ToggleMenu()
end, true)

AddConn(Svc.UserInputService.InputBegan:Connect(function(input, gp)
   if not gp and input.KeyCode == Enum.KeyCode.RightShift then
       ToggleMenu()
   end
end))

-- Màn hình Đen AFK (Tắt đồ họa 3D)
local AFKOverlay = Instance.new("Frame")
AFKOverlay.Size = UDim2.new(1, 0, 1, 0)
AFKOverlay.BackgroundColor3 = Color3.fromRGB(5, 5, 8)
AFKOverlay.Visible = false
AFKOverlay.ZIndex = 80
AFKOverlay.Parent = ScreenGui

local AFKCard = Instance.new("Frame")
AFKCard.Size = UDim2.new(0, 320, 0, 150)
AFKCard.Position = UDim2.new(0.5, -160, 0.5, -75)
AFKCard.ZIndex = 81
AFKCard.Parent = AFKOverlay
ApplyGlass(AFKCard, 18, 0.14, 1.5, true)

local AFKStatsLbl = Instance.new("TextLabel")
AFKStatsLbl.Size = UDim2.new(1, -20, 0, 90)
AFKStatsLbl.Position = UDim2.new(0, 10, 0, 8)
AFKStatsLbl.BackgroundTransparency = 1
AFKStatsLbl.Font = Enum.Font.GothamBold
AFKStatsLbl.TextSize = 12
AFKStatsLbl.TextColor3 = ActiveTheme.Text
AFKStatsLbl.Text = "CHẾ ĐỘ TREO MÁY TIẾT KIỆM PIN\nĐang tải thông số..."
AFKStatsLbl.ZIndex = 82
AFKStatsLbl.Parent = AFKCard

local AFKWakeBtn = Instance.new("TextButton")
AFKWakeBtn.Size = UDim2.new(0, 180, 0, 34)
AFKWakeBtn.Position = UDim2.new(0.5, -90, 1, -44)
AFKWakeBtn.BackgroundColor3 = ActiveTheme.Primary
AFKWakeBtn.Font = Enum.Font.GothamBold
AFKWakeBtn.TextSize = 12
AFKWakeBtn.TextColor3 = Color3.new(1, 1, 1)
AFKWakeBtn.Text = "Bật Lại Màn Hình 3D"
AFKWakeBtn.ZIndex = 82
AFKWakeBtn.Parent = AFKCard
Instance.new("UICorner", AFKWakeBtn).CornerRadius = UDim.new(0, 10)

local function SetAFK3D(enabled)
   Cfg.AFKBlackScreen = enabled
   AFKOverlay.Visible = enabled
   pcall(function() Svc.RunService:Set3dRenderingEnabled(not enabled) end)
   SaveConfig()
end
AFKWakeBtn.MouseButton1Click:Connect(function() SetAFK3D(false) end)

-- Bảng Phím Tắt Nổi Nhanh (Quick HUD)
local QuickHUD = Instance.new("Frame")
QuickHUD.Size = UDim2.new(0, 148, 0, 120)
QuickHUD.Position = UDim2.new(1, -162, 0.3, 0)
QuickHUD.Visible = Cfg.QuickHUD
QuickHUD.ZIndex = 35
QuickHUD.Parent = ScreenGui
ApplyGlass(QuickHUD, 16, 0.16, 1.4, false)
local QHLayout = Instance.new("UIListLayout", QuickHUD)
QHLayout.Padding = UDim.new(0, 5)
QHLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
QHLayout.VerticalAlignment = Enum.VerticalAlignment.Center
MakeDraggable(QuickHUD, QuickHUD, nil, true)

local function AddQuickPill(lblTxt, key)
   local b = Instance.new("TextButton")
   b.Size = UDim2.new(0, 132, 0, 30)
   b.BackgroundColor3 = Cfg[key] and ActiveTheme.Primary or ActiveTheme.Card
   b.BackgroundTransparency = 0.18
   b.Font = Enum.Font.GothamBold
   b.TextSize = 11
   b.TextColor3 = ActiveTheme.Text
   b.Text = lblTxt .. ": " .. (Cfg[key] and "BẬT" or "TẮT")
   b.AutoButtonColor = false
   b.ZIndex = 36
   b.Parent = QuickHUD
   Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
   b.MouseButton1Click:Connect(function()
       Cfg[key] = not Cfg[key]
       b.BackgroundColor3 = Cfg[key] and ActiveTheme.Primary or ActiveTheme.Card
       b.Text = lblTxt .. ": " .. (Cfg[key] and "BẬT" or "TẮT")
       SaveConfig()
       for _, rf in ipairs(UI.RefreshCallbacks) do pcall(rf) end
   end)
end

-- Thanh Tiêu Đề Cửa Sổ Chính
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundColor3 = ActiveTheme.Card
Header.BackgroundTransparency = 0.25
Header.ZIndex = 11
Header.Parent = MainFrame
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 20)
MakeDraggable(MainFrame, Header, nil, false)
BuildCrimsonEyes(Header, UDim2.new(0, 30, 0, 30), UDim2.new(0, 10, 0.5, -15))

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0, 320, 0, 20)
TitleLbl.Position = UDim2.new(0, 48, 0, 5)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBlack
TitleLbl.TextSize = 14
TitleLbl.TextColor3 = ActiveTheme.Text
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Text = "MAOPHAC v16  •  KÍNH LỎNG THUẦN VIỆT"
TitleLbl.ZIndex = 12
TitleLbl.Parent = Header

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(0, 445, 0, 16)
StatusLbl.Position = UDim2.new(0, 48, 0, 25)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Font = Enum.Font.GothamMedium
StatusLbl.TextSize = 11
StatusLbl.TextColor3 = ActiveTheme.Bright
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.TextTruncate = Enum.TextTruncate.AtEnd
StatusLbl.Text = "Vùng Biển " .. tostring(CurrentSea) .. " | Sẵn sàng"
StatusLbl.ZIndex = 12
StatusLbl.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.Position = UDim2.new(1, -38, 0.5, -14)
MinBtn.BackgroundColor3 = ActiveTheme.Primary
MinBtn.BackgroundTransparency = 0.2
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.TextColor3 = Color3.new(1, 1, 1)
MinBtn.Text = "—"
MinBtn.ZIndex = 13
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 9)
MinBtn.MouseButton1Click:Connect(function() ToggleMenu(false) end)

-- Cột Danh Mục Bên Trái (Sidebar + Viên Thuốc Trượt)
local Sidebar = Instance.new("ScrollingFrame")
Sidebar.Size = UDim2.new(0, 142, 1, -54)
Sidebar.Position = UDim2.new(0, 8, 0, 49)
Sidebar.BackgroundTransparency = 0.28
Sidebar.ScrollBarThickness = 2
Sidebar.ScrollBarImageColor3 = ActiveTheme.Primary
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.ZIndex = 11
Sidebar.Parent = MainFrame
ApplyGlass(Sidebar, 14, 0.28, 1.0, true)

local SideLay = Instance.new("UIListLayout", Sidebar)
SideLay.Padding = UDim.new(0, 5)
SideLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
local SidePad = Instance.new("UIPadding", Sidebar)
SidePad.PaddingTop = UDim.new(0, 6)
SidePad.PaddingBottom = UDim.new(0, 8)
SideLay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
   Sidebar.CanvasSize = UDim2.new(0, 0, 0, SideLay.AbsoluteContentSize.Y + 16)
end)

local ContentHolder = Instance.new("Frame")
ContentHolder.Size = UDim2.new(1, -164, 1, -54)
ContentHolder.Position = UDim2.new(0, 156, 0, 49)
ContentHolder.ZIndex = 11
ContentHolder.Parent = MainFrame
ApplyGlass(ContentHolder, 14, 0.28, 1.0, true)

-- Quét sáng khúc xạ nhẹ (Tắt khi bật LiteUIMode)
local sweepAng = 38
AddConn(Svc.RunService.RenderStepped:Connect(function(dt)
   if Cfg.LiteUIMode then return end
   sweepAng = (sweepAng + dt * 30) % 360
   for i = 1, #UI.GlassStrokes do
       local item = UI.GlassStrokes[i]
       if item.RimGrad and item.RimGrad.Parent then
           item.RimGrad.Rotation = sweepAng
       end
   end
end))

-- Bộ Dựng Tab + Thanh Nhảy Nhanh Ngang
local Tabs, TabBtns, TabMeta = {}, {}, {}

function UI.CreateTab(tabName)
   local btn = Instance.new("TextButton")
   btn.Size = UDim2.new(0.91, 0, 0, 32)
   btn.BackgroundColor3 = ActiveTheme.Card
   btn.BackgroundTransparency = 0.22
   btn.Font = Enum.Font.GothamBold
   btn.TextSize = 11
   btn.TextColor3 = ActiveTheme.SubText
   btn.Text = tabName
   btn.AutoButtonColor = false
   btn.ZIndex = 12
   btn.Parent = Sidebar
   Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)

   local st = Instance.new("UIStroke", btn)
   st.Color = ActiveTheme.Primary
   st.Thickness = 1
   st.Transparency = 0.85

   local wrap = Instance.new("Frame")
   wrap.Size = UDim2.new(1, -8, 1, -8)
   wrap.Position = UDim2.new(0, 4, 0, 4)
   wrap.BackgroundTransparency = 1
   wrap.Visible = false
   wrap.ZIndex = 12
   wrap.Parent = ContentHolder

   local nav = Instance.new("ScrollingFrame")
   nav.Size = UDim2.new(1, -4, 0, 30)
   nav.Position = UDim2.new(0, 2, 0, 2)
   nav.BackgroundColor3 = ActiveTheme.Obsidian
   nav.BackgroundTransparency = 0.2
   nav.ScrollingDirection = Enum.ScrollingDirection.X
   nav.CanvasSize = UDim2.new(0, 0, 0, 0)
   nav.ScrollBarThickness = 2
   nav.ScrollBarImageColor3 = ActiveTheme.Primary
   nav.ZIndex = 13
   nav.Parent = wrap
   Instance.new("UICorner", nav).CornerRadius = UDim.new(0, 9)

   local navLay = Instance.new("UIListLayout", nav)
   navLay.FillDirection = Enum.FillDirection.Horizontal
   navLay.VerticalAlignment = Enum.VerticalAlignment.Center
   navLay.Padding = UDim.new(0, 5)
   local navPad = Instance.new("UIPadding", nav)
   navPad.PaddingLeft = UDim.new(0, 6)
   navPad.PaddingRight = UDim.new(0, 6)
   navLay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
       nav.CanvasSize = UDim2.new(0, navLay.AbsoluteContentSize.X + 14, 0, 0)
   end)

   local page = Instance.new("ScrollingFrame")
   page.Size = UDim2.new(1, -2, 1, -36)
   page.Position = UDim2.new(0, 1, 0, 36)
   page.BackgroundTransparency = 1
   page.ScrollBarThickness = 3
   page.ScrollBarImageColor3 = ActiveTheme.Primary
   page.CanvasSize = UDim2.new(0, 0, 0, 0)
   page.ZIndex = 12
   page.Parent = wrap

   local pLay = Instance.new("UIListLayout", page)
   pLay.Padding = UDim.new(0, 6)
   local pPad = Instance.new("UIPadding", page)
   pPad.PaddingLeft = UDim.new(0, 4)
   pPad.PaddingRight = UDim.new(0, 6)
   pPad.PaddingTop = UDim.new(0, 4)
   pPad.PaddingBottom = UDim.new(0, 14)
   pLay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
       page.CanvasSize = UDim2.new(0, 0, 0, pLay.AbsoluteContentSize.Y + 20)
   end)

   local meta = {wrap = wrap, page = page, nav = nav, secs = {}}
   TabMeta[page] = meta

   page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
       local curY = page.CanvasPosition.Y + 26
       local act = 1
       for i, s in ipairs(meta.secs) do
           local rY = s.lbl.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y
           if curY >= rY - 12 then act = i end
       end
       for i, s in ipairs(meta.secs) do
           local isA = (i == act)
           s.pill.BackgroundColor3 = isA and ActiveTheme.Primary or ActiveTheme.Card
           s.pill.TextColor3 = isA and Color3.new(1, 1, 1) or ActiveTheme.SubText
       end
   end)

   btn.MouseButton1Click:Connect(function()
       for _, w in pairs(Tabs) do w.Visible = false end
       for _, b in pairs(TabBtns) do
           Tween(b.btn, 0.18, {BackgroundColor3 = ActiveTheme.Card, TextColor3 = ActiveTheme.SubText})
           b.st.Transparency = 0.85
       end
       wrap.Visible = true
       Tween(btn, 0.18, {BackgroundColor3 = ActiveTheme.Primary, TextColor3 = Color3.new(1, 1, 1)})
       st.Transparency = 0.1
   end)

   Tabs[tabName] = wrap
   TabBtns[tabName] = {btn = btn, st = st}
   return page
end

function UI.AddSection(page, title, shortTitle)
   local sec = Instance.new("TextLabel")
   sec.Size = UDim2.new(1, 0, 0, 22)
   sec.BackgroundTransparency = 1
   sec.Font = Enum.Font.GothamBlack
   sec.TextSize = 12
   sec.TextColor3 = ActiveTheme.Bright
   sec.TextXAlignment = Enum.TextXAlignment.Left
   sec.Text = "▸ " .. title
   sec.ZIndex = 13
   sec.Parent = page

   local meta = TabMeta[page]
   if meta then
       local pt = shortTitle or title
       local pill = Instance.new("TextButton")
       pill.Size = UDim2.new(0, math.max(#pt * 7 + 16, 62), 0, 21)
       pill.BackgroundColor3 = (#meta.secs == 0) and ActiveTheme.Primary or ActiveTheme.Card
       pill.Font = Enum.Font.GothamBold
       pill.TextSize = 10
       pill.TextColor3 = (#meta.secs == 0) and Color3.new(1, 1, 1) or ActiveTheme.SubText
       pill.Text = pt
       pill.ZIndex = 14
       pill.Parent = meta.nav
       Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
       table.insert(meta.secs, {lbl = sec, pill = pill})

       pill.MouseButton1Click:Connect(function()
           local ty = math.max(0, sec.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y - 4)
           Tween(page, 0.25, {CanvasPosition = Vector2.new(0, ty)})
           for _, s in ipairs(meta.secs) do
               local a = (s.pill == pill)
               s.pill.BackgroundColor3 = a and ActiveTheme.Primary or ActiveTheme.Card
               s.pill.TextColor3 = a and Color3.new(1, 1, 1) or ActiveTheme.SubText
           end
       end)
   end
end

function UI.AddToggle(page, labelText, key, cb)
   local row = Instance.new("TextButton")
   row.Size = UDim2.new(1, 0, 0, 36)
   row.Text = ""
   row.AutoButtonColor = false
   row.ZIndex = 13
   row.Parent = page
   local st = ApplyGlass(row, 10, 0.22, 1.0, true)
   AttachTouchRipple(row)

   local lbl = Instance.new("TextLabel")
   lbl.Size = UDim2.new(1, -66, 1, 0)
   lbl.Position = UDim2.new(0, 10, 0, 0)
   lbl.BackgroundTransparency = 1
   lbl.Font = Enum.Font.GothamSemibold
   lbl.TextSize = 11
   lbl.TextColor3 = ActiveTheme.Text
   lbl.TextXAlignment = Enum.TextXAlignment.Left
   lbl.TextTruncate = Enum.TextTruncate.AtEnd
   lbl.Text = labelText
   lbl.ZIndex = 14
   lbl.Parent = row

   local track = Instance.new("Frame")
   track.Size = UDim2.new(0, 44, 0, 22)
   track.Position = UDim2.new(1, -52, 0.5, -11)
   track.BackgroundColor3 = Cfg[key] and ActiveTheme.Primary or ActiveTheme.TrackOff
   track.ZIndex = 14
   track.Parent = row
   Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

   local knob = Instance.new("Frame")
   knob.Size = UDim2.new(0, 16, 0, 16)
   knob.Position = Cfg[key] and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
   knob.BackgroundColor3 = Color3.new(1, 1, 1)
   knob.ZIndex = 15
   knob.Parent = track
   Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

   local function Refresh(anim)
       local on = Cfg[key]
       if anim then
           Tween(knob, 0.1, {Size = UDim2.new(0, 23, 0, 14), Position = UDim2.new(0, 10, 0.5, -7)}, Enum.EasingStyle.Quad)
           task.delay(0.09, function()
               Tween(knob, 0.24, {Size = UDim2.new(0, 16, 0, 16), Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)}, Enum.EasingStyle.Back)
           end)
           Tween(track, 0.22, {BackgroundColor3 = on and ActiveTheme.Primary or ActiveTheme.TrackOff})
       else
           knob.Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
           track.BackgroundColor3 = on and ActiveTheme.Primary or ActiveTheme.TrackOff
       end
       st.Transparency = on and 0.15 or 0.55
   end
   Refresh(false)
   table.insert(UI.RefreshCallbacks, function() Refresh(false) end)

   row.MouseButton1Click:Connect(function()
       Cfg[key] = not Cfg[key]
       Refresh(true)
       SaveConfig()
       if cb then pcall(cb, Cfg[key]) end
   end)
end

function UI.AddButton(page, labelText, cb)
   local btn = Instance.new("TextButton")
   btn.Size = UDim2.new(1, 0, 0, 34)
   btn.BackgroundColor3 = ActiveTheme.Primary
   btn.BackgroundTransparency = 0.24
   btn.Font = Enum.Font.GothamBold
   btn.TextSize = 11
   btn.TextColor3 = Color3.new(1, 1, 1)
   btn.Text = labelText
   btn.AutoButtonColor = false
   btn.ZIndex = 13
   btn.Parent = page
   Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
   local st = Instance.new("UIStroke", btn)
   st.Color = ActiveTheme.Bright
   st.Thickness = 1
   st.Transparency = 0.35
   AttachTouchRipple(btn)

   btn.MouseButton1Click:Connect(function()
       if cb then task.spawn(function() pcall(cb) end) end
   end)
end

function UI.AddSelector(page, labelText, options, key, cb)
   local row = Instance.new("TextButton")
   row.Size = UDim2.new(1, 0, 0, 35)
   row.Text = ""
   row.AutoButtonColor = false
   row.ZIndex = 13
   row.Parent = page
   ApplyGlass(row, 10, 0.22, 1.0, true)
   AttachTouchRipple(row)

   local lbl = Instance.new("TextLabel")
   lbl.Size = UDim2.new(1, -16, 1, 0)
   lbl.Position = UDim2.new(0, 10, 0, 0)
   lbl.BackgroundTransparency = 1
   lbl.Font = Enum.Font.GothamSemibold
   lbl.TextSize = 11
   lbl.TextColor3 = ActiveTheme.Text
   lbl.TextXAlignment = Enum.TextXAlignment.Left
   lbl.TextTruncate = Enum.TextTruncate.AtEnd
   lbl.Text = labelText .. ": [" .. tostring(Cfg[key]) .. "]"
   lbl.ZIndex = 14
   lbl.Parent = row

   local idx = 1
   for i, opt in ipairs(options) do
       if opt == Cfg[key] then idx = i break end
   end

   table.insert(UI.RefreshCallbacks, function()
       lbl.Text = labelText .. ": [" .. tostring(Cfg[key]) .. "]"
   end)

   row.MouseButton1Click:Connect(function()
       if #options == 0 then return end
       idx = (idx % #options) + 1
       Cfg[key] = options[idx]
       lbl.Text = labelText .. ": [" .. tostring(Cfg[key]) .. "]"
       SaveConfig()
       if cb then pcall(cb, Cfg[key]) end
   end)
end

function UI.AddSlider(page, labelText, minV, maxV, stepV, key, onApply)
   local box = Instance.new("Frame")
   box.Size = UDim2.new(1, 0, 0, 56)
   box.ZIndex = 13
   box.Parent = page
   ApplyGlass(box, 10, 0.22, 1.0, true)

   local vLbl = Instance.new("TextLabel")
   vLbl.Size = UDim2.new(1, -92, 0, 22)
   vLbl.Position = UDim2.new(0, 10, 0, 4)
   vLbl.BackgroundTransparency = 1
   vLbl.Font = Enum.Font.GothamSemibold
   vLbl.TextSize = 11
   vLbl.TextColor3 = ActiveTheme.Text
   vLbl.TextXAlignment = Enum.TextXAlignment.Left
   vLbl.Text = labelText .. ": " .. tostring(Cfg[key])
   vLbl.ZIndex = 14
   vLbl.Parent = box

   local apply = Instance.new("TextButton")
   apply.Size = UDim2.new(0, 72, 0, 22)
   apply.Position = UDim2.new(1, -80, 0, 4)
   apply.BackgroundColor3 = ActiveTheme.Primary
   apply.Font = Enum.Font.GothamBold
   apply.TextSize = 10
   apply.TextColor3 = Color3.new(1, 1, 1)
   apply.Text = "Áp dụng"
   apply.ZIndex = 14
   apply.Parent = box
   Instance.new("UICorner", apply).CornerRadius = UDim.new(0, 7)

   local minus = Instance.new("TextButton")
   minus.Size = UDim2.new(0, 24, 0, 22)
   minus.Position = UDim2.new(0, 10, 0, 28)
   minus.BackgroundColor3 = ActiveTheme.TrackOff
   minus.Font = Enum.Font.GothamBold
   minus.TextSize = 13
   minus.TextColor3 = Color3.new(1, 1, 1)
   minus.Text = "-"
   minus.ZIndex = 14
   minus.Parent = box
   Instance.new("UICorner", minus).CornerRadius = UDim.new(0, 6)

   local plus = Instance.new("TextButton")
   plus.Size = UDim2.new(0, 24, 0, 22)
   plus.Position = UDim2.new(1, -34, 0, 28)
   plus.BackgroundColor3 = ActiveTheme.TrackOff
   plus.Font = Enum.Font.GothamBold
   plus.TextSize = 13
   plus.TextColor3 = Color3.new(1, 1, 1)
   plus.Text = "+"
   plus.ZIndex = 14
   plus.Parent = box
   Instance.new("UICorner", plus).CornerRadius = UDim.new(0, 6)

   local track = Instance.new("TextButton")
   track.Size = UDim2.new(1, -84, 0, 18)
   track.Position = UDim2.new(0, 42, 0, 30)
   track.BackgroundTransparency = 1
   track.Text = ""
   track.ZIndex = 15
   track.Parent = box

   local bar = Instance.new("Frame")
   bar.Size = UDim2.new(1, 0, 0, 7)
   bar.Position = UDim2.new(0, 0, 0.5, -3.5)
   bar.BackgroundColor3 = ActiveTheme.TrackOff
   bar.ZIndex = 14
   bar.Parent = track
   Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

   local pct0 = math.clamp((Cfg[key] - minV) / math.max(0.001, maxV - minV), 0, 1)
   local fill = Instance.new("Frame")
   fill.Size = UDim2.new(pct0, 0, 1, 0)
   fill.BackgroundColor3 = ActiveTheme.Primary
   fill.ZIndex = 15
   fill.Parent = bar
   Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

   local thumb = Instance.new("Frame")
   thumb.Size = UDim2.new(0, 14, 0, 14)
   thumb.AnchorPoint = Vector2.new(0.5, 0.5)
   thumb.Position = UDim2.new(pct0, 0, 0.5, 0)
   thumb.BackgroundColor3 = Color3.new(1, 1, 1)
   thumb.ZIndex = 16
   thumb.Parent = bar
   Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)
   local thumbScale = Instance.new("UIScale", thumb)

   local function SetVal(nv)
       nv = math.clamp(math.floor((nv / stepV) + 0.5) * stepV, minV, maxV)
       if stepV < 1 then nv = math.floor(nv * 100 + 0.5) / 100 end
       Cfg[key] = nv
       local p = math.clamp((nv - minV) / math.max(0.001, maxV - minV), 0, 1)
       vLbl.Text = labelText .. ": " .. tostring(nv)
       fill.Size = UDim2.new(p, 0, 1, 0)
       thumb.Position = UDim2.new(p, 0, 0.5, 0)
   end
   table.insert(UI.RefreshCallbacks, function() SetVal(Cfg[key]) end)

   minus.MouseButton1Click:Connect(function() SetVal(Cfg[key] - stepV) end)
   plus.MouseButton1Click:Connect(function() SetVal(Cfg[key] + stepV) end)

   local sliding = false
   track.InputBegan:Connect(function(inp)
       if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
           sliding = true
           page.ScrollingEnabled = false
           Tween(thumbScale, 0.16, {Scale = 1.32}, Enum.EasingStyle.Back)
           local r = math.clamp((inp.Position.X - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
           SetVal(minV + r * (maxV - minV))
       end
   end)
   AddConn(Svc.UserInputService.InputChanged:Connect(function(inp)
       if sliding and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
           local r = math.clamp((inp.Position.X - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
           SetVal(minV + r * (maxV - minV))
       end
   end))
   AddConn(Svc.UserInputService.InputEnded:Connect(function(inp)
       if sliding and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
           sliding = false
           page.ScrollingEnabled = true
           Tween(thumbScale, 0.2, {Scale = 1}, Enum.EasingStyle.Back)
           SaveConfig()
       end
   end))

   apply.MouseButton1Click:Connect(function()
       SaveConfig()
       if onApply then pcall(onApply, Cfg[key]) end
       Notify("Cài đặt", "Đã áp dụng " .. labelText .. ": " .. tostring(Cfg[key]))
   end)
end

-- // ====================================================================
-- // 8. NẠP ĐẦY ĐỦ 10 TAB THUẦN VIỆT (ĐÓNG KHỐI CHỐNG TRÀN BIẾN LUAU)
-- // ====================================================================
local T1 = UI.CreateTab("Cày Cấp Chính")
local T2 = UI.CreateTab("Nguyên Liệu & VIP")
local T3 = UI.CreateTab("Boss & Sự Kiện")
local T4 = UI.CreateTab("Biển & Leviathan")
local T5 = UI.CreateTab("Trái & Cửa Hàng")
local T6 = UI.CreateTab("Chiến Đấu & PvP")
local T7 = UI.CreateTab("Raid & Tộc V4")
local T8 = UI.CreateTab("Dịch Chuyển")
local T9 = UI.CreateTab("Nhân Vật & Chỉ Số")
local T10 = UI.CreateTab("Hiển Thị & Hệ Thống")

do -- Tab 1: Cày Cấp Chính
   local mobList = {}
   for _, q in ipairs(DB.Quests) do
       if q.Sea == CurrentSea then table.insert(mobList, q.Mon) end
   end
   if Cfg.SelectedMob == "" and #mobList > 0 then Cfg.SelectedMob = mobList[1] end

   UI.AddSection(T1, "Tự Động Cày Cấp (Cấp 1 – 2800 • Đảo Chìm)", "Cày Cấp")
   UI.AddToggle(T1, "Tự Động Cày Cấp Theo Nhiệm Vụ", "AutoFarmLevel", function(v)
       if not v then Core.CancelTween() Core.SetNoClip(false) end
   end)
   UI.AddToggle(T1, "Tự Động Đánh Quái Gần Nhất", "AutoFarmNearest", function(v)
       if not v then Core.CancelTween() Core.SetNoClip(false) end
   end)
   UI.AddSelector(T1, "Chọn Quái Chỉ Định", mobList, "SelectedMob")
   UI.AddToggle(T1, "Tự Động Đánh Quái Đã Chọn", "AutoFarmSelectedMob")

   UI.AddSection(T1, "Cày Thông Thạo (Mastery)", "Thông Thạo")
   UI.AddToggle(T1, "Tự Đổi Vũ Khí Kết Liễu Cày Thông Thạo", "AutoMastery")
   UI.AddSelector(T1, "Vũ Khí Cày Thông Thạo", {"Blox Fruit", "Gun", "Sword", "Melee"}, "MasteryWeapon")
   UI.AddSlider(T1, "Ngưỡng Máu Đổi Vũ Khí (%)", 10, 60, 5, "MasteryHPPercent")

   UI.AddSection(T1, "Bay Quỹ Đạo, Gom Quái & Chống Kẹt", "Bay & Gom")
   UI.AddToggle(T1, "Gom Quái Về Một Điểm", "BringMob")
   UI.AddToggle(T1, "Bay Quỹ Đạo Vòng Tròn Né Đòn", "OrbitMode")
   UI.AddToggle(T1, "Né Vòng Tròn Khi Máu Thấp", "CircularEvasion")
   UI.AddToggle(T1, "Tự Lưu Điểm Hồi Sinh (Set Spawn)", "AutoSetSpawn")
   UI.AddSlider(T1, "Độ Cao Bay Trên Đầu Quái", 5, 35, 1, "HoverHeight")
   UI.AddSlider(T1, "Tốc Độ Bay (Studs/Giây)", 150, 420, 10, "TweenSpeed")
   UI.AddSlider(T1, "Bán Kính Gom Quái", 100, 400, 20, "BringRadius")
   UI.AddButton(T1, "Dừng Bay & Dừng Farm Khẩn Cấp", function()
       Cfg.AutoFarmLevel = false
       Cfg.AutoFarmNearest = false
       Cfg.AutoFarmSelectedMob = false
       State.ManualFlyCF = nil
       Core.CancelTween()
       Core.SetNoClip(false)
       for _, rf in ipairs(UI.RefreshCallbacks) do pcall(rf) end
       Notify("Khẩn cấp", "Đã dừng toàn bộ chuyển động!")
   end)
end

do -- Tab 2: Nguyên Liệu & Nhiệm Vụ VIP
   local matList = {}
   for k in pairs(DB.Materials) do table.insert(matList, k) end
   table.sort(matList)

   UI.AddSection(T2, "Cày 13 Loại Nguyên Liệu Nâng Cấp", "13 Nguyên Liệu")
   UI.AddSelector(T2, "Chọn Nguyên Liệu", matList, "SelectedMaterial")
   UI.AddToggle(T2, "Tự Động Farm Nguyên Liệu Đã Chọn", "AutoFarmMaterials")

   UI.AddSection(T2, "40 Bí Mật Đảo Biển 1 (Cấp 2800 -> 3000)", "40 Bí Mật")
   UI.AddToggle(T2, "Tự Giải 40 Bí Mật Đảo Biển 1", "Auto40Secrets")
   UI.AddToggle(T2, "Tự Mở Khóa Bản Đồ Thế Giới", "AutoUnlockWorldMap")

   UI.AddSection(T2, "Võ Đường & Tộc Rồng (Đảo Hydra)", "Võ Đường")
   UI.AddToggle(T2, "Tự Làm Nhiệm Vụ Đai Võ Đường (Dojo)", "AutoDojoBelt")
   UI.AddToggle(T2, "Tự Nâng Cấp Tộc Rồng (Draco)", "AutoDracoRace")

   UI.AddSection(T2, "Nhiệm Vụ Kiếm & Súng Đặc Biệt", "Kiếm & Súng")
   UI.AddButton(T2, "Nhận Tiến Trình Kiếm Saber (Biển 1)", function()
       InvokeCommF("ProQuestProgress", "GetPlate")
       InvokeCommF("ProQuestProgress", "RichSon")
       Notify("Nhiệm vụ", "Đã kích hoạt kiểm tra tiến trình Saber")
   end)
   UI.AddButton(T2, "Nhận Nhiệm Vụ Bartilo (Biển 2)", function()
       InvokeCommF("BartiloQuestProgress", "Bartilo")
       Notify("Nhiệm vụ", "Đã kích hoạt kiểm tra Bartilo")
   end)
   UI.AddButton(T2, "Thử Rút Kiếm Yama (Biển 3)", function()
       InvokeCommF("VRogue", "Pull")
   end)
   UI.AddButton(T2, "Cầu Nguyện Bia Đá Soul Guitar", function()
       InvokeCommF("gravestoneEvent", 2)
   end)
end

do -- Tab 3: Boss & Sự Kiện
   local bList = DB.Bosses[CurrentSea] or DB.Bosses[1]
   if Cfg.SelectedBoss == "" and #bList > 0 then Cfg.SelectedBoss = bList[1] end

   UI.AddSection(T3, "Săn Boss Mục Tiêu & Toàn Máy Chủ", "Săn Boss")
   UI.AddSelector(T3, "Chọn Boss Mục Tiêu", bList, "SelectedBoss")
   UI.AddToggle(T3, "Tự Động Săn Boss Đã Chọn", "AutoFarmBoss")
   UI.AddToggle(T3, "Tự Động Săn Toàn Bộ Boss Đang Có", "AutoFarmAllBosses")

   UI.AddSection(T3, "Tinh Anh, Vua Bánh & Cày Xương", "Tinh Anh & Bánh")
   UI.AddToggle(T3, "Tự Săn Thợ Săn Tinh Anh (Yama/Tushita)", "AutoEliteHunter")
   UI.AddToggle(T3, "Tự Đánh Quái & Hạ Vua Bánh (Cake Prince)", "AutoCakePrince")
   UI.AddToggle(T3, "Tự Săn Vua Bột (Dough King)", "AutoDoughKing")
   UI.AddToggle(T3, "Tự Săn Rip Indra", "AutoRipIndra")
   UI.AddToggle(T3, "Tự Cày Xương (Lâu Đài Ma Ám)", "AutoFarmBones")
   UI.AddToggle(T3, "Tự Đổi Xương Ngẫu Nhiên", "AutoRollBones")

   UI.AddSection(T3, "Sự Kiện Nam Châm Hàng Giờ (XX:00)", "Nam Châm")
   UI.AddToggle(T3, "Tự Săn Quái Nam Châm Giờ Tròn (XX:00)", "AutoHourlyMagnetEvent")
   UI.AddToggle(T3, "Tự Quay Vòng Quay Nam Châm", "AutoMagnetGacha")
end

do -- Tab 4: Biển & Leviathan
   UI.AddSection(T4, "Săn Leviathan 4 Giai Đoạn (Biển 3)", "Leviathan")
   UI.AddToggle(T4, "Bật Săn Leviathan Tự Động Toàn Phần", "AutoLeviathan")
   UI.AddToggle(T4, "Tự Hối Lộ Spy Tìm Vùng Băng Giá", "AutoBribeSpy")
   UI.AddToggle(T4, "Tự Gọi Thuyền Thợ Săn Quái Thú", "AutoSpawnBeastHunter")

   UI.AddSection(T4, "Lái Thuyền Kép Né Đảo (Raycast 3 Tia)", "Lái Thuyền")
   UI.AddToggle(T4, "Bật Cảm Biến Raycast Né Đảo Tự Động", "RaycastBoatPilot")
   UI.AddToggle(T4, "Tự Kéo Ngồi Lại Ghế Lái Nếu Bị Văng", "AutoReSeatBoat")
   UI.AddSlider(T4, "Tốc Độ Thuyền", 120, 450, 10, "BoatSpeed")

   UI.AddSection(T4, "Đảo Hiếm, Thủy Quái & Câu Cá", "Đảo & Câu Cá")
   UI.AddToggle(T4, "Tự Xử Lý Đảo Tiền Sử (Vá Áp Suất & Golem)", "AutoPrehistoricIsland")
   UI.AddToggle(T4, "Tự Tìm Đảo Bí Ẩn (Mirage Island)", "AutoMirageIsland")
   UI.AddToggle(T4, "Tự Nhìn Trăng & Bật Tộc V3 Tìm Bánh Răng", "AutoLookMoon")
   UI.AddToggle(T4, "Tự Tìm Đảo Kitsune & Nhặt Lửa Xanh", "AutoKitsuneIsland")
   UI.AddToggle(T4, "Tự Động Săn Hải Vương (Sea Beast)", "AutoSeaBeast")
   UI.AddToggle(T4, "Tự Động Săn Cá Mập Khủng Bố (Terrorshark)", "AutoTerrorshark")
   UI.AddToggle(T4, "Câu Cá Tự Động", "AutoFishing")
end

do -- Tab 5: Trái & Cửa Hàng
   UI.AddSection(T5, "Săn Trái Cửa Hàng & Nhặt Trái", "Săn Trái")
   UI.AddSelector(T5, "Trái Mục Tiêu Trong Kho Hàng", {
       "Kitsune-Kitsune","Dragon-Dragon","Magnet-Magnet","Leopard-Leopard","Yeti-Yeti",
       "Gas-Gas","Dough-Dough","T-Rex-T-Rex","Buddha-Buddha","Portal-Portal"
   }, "TargetSniperFruit")
   UI.AddToggle(T5, "Tự Săn Mua Trái Tại Cửa Hàng Dealer", "AutoFruitSniper")
   UI.AddToggle(T5, "Tự Bay Nhặt Trái Ác Quỷ Rơi Trên Bản Đồ", "AutoCollectFruit")
   UI.AddToggle(T5, "Tự Cất Trái Ác Quỷ Vào Kho", "AutoStoreFruit")
   UI.AddToggle(T5, "Tự Quay Trái Ngẫu Nhiên (Cousin)", "AutoRandomFruit")

   UI.AddSection(T5, "Săn Rương Kho Báu", "Săn Rương")
   UI.AddToggle(T5, "Tự Động Nhặt Rương Xuyên Bản Đồ", "AutoChestFarm")
   UI.AddToggle(T5, "Tự Chuyển Máy Chủ Khi Hết Rương", "ChestHopServer")

   UI.AddSection(T5, "Cửa Hàng Võ Thuật, Tộc & Điểm", "Cửa Hàng")
   UI.AddButton(T5, "Mua Thần Nhân Quyền (Godhuman)", function() InvokeCommF("BuyGodhuman") end)
   UI.AddButton(T5, "Mua Huyết Nghệ (Sanguine Art)", function() InvokeCommF("BuySanguineArt") end)
   UI.AddButton(T5, "Mua Long Trảo (Dragon Talon)", function() InvokeCommF("BuyDragonTalon") end)
   UI.AddButton(T5, "Mua Lôi Trảo (Electric Claw)", function() InvokeCommF("BuyElectricClaw") end)
   UI.AddButton(T5, "Mua Cá Mập Karate (Sharkman)", function() InvokeCommF("BuySharkmanKarate") end)
   UI.AddButton(T5, "Mua Tử Cước (Death Step)", function() InvokeCommF("BuyDeathStep") end)
   UI.AddButton(T5, "Mua Siêu Nhân (Superhuman)", function() InvokeCommF("BuySuperhuman") end)
   UI.AddButton(T5, "Tẩy Điểm Chỉ Số (2.500 Mảnh Vỡ)", function() InvokeCommF("BlackbeardReward", "Refund", "2") end)
   UI.AddButton(T5, "Đổi Tộc Ngẫu Nhiên (3.000 Mảnh Vỡ)", function() InvokeCommF("BlackbeardReward", "Reroll", "2") end)
end

do -- Tab 6: Chiến Đấu & PvP
   UI.AddSection(T6, "Đánh Siêu Nhanh & M1 Trái Ác Quỷ", "Đánh Nhanh")
   UI.AddToggle(T6, "Đánh Siêu Nhanh Đa Mục Tiêu (SessionID)", "FastAttack")
   UI.AddToggle(T6, "Vòng Sát Thương Quanh Người (Kill Aura)", "KillAura")
   UI.AddToggle(T6, "Hỗ Trợ Đánh Thường M1 Trái Ác Quỷ", "AutoFruitM1")
   UI.AddToggle(T6, "Tự Hút Phế Liệu Trái Nam Châm", "AutoMagnetScrap")
   UI.AddSlider(T6, "Tầm Đánh Siêu Nhanh", 30, 130, 5, "FastAttackRange")
   UI.AddSlider(T6, "Tầm Vòng Sát Thương", 40, 160, 5, "KillAuraRange")

   UI.AddSection(T6, "Vũ Khí, Haki & Tự Tung 5 Chiêu", "Vũ Khí & Chiêu")
   UI.AddSelector(T6, "Vũ Khí Chính", {"Melee", "Sword", "Blox Fruit", "Gun"}, "WeaponType")
   UI.AddToggle(T6, "Tự Bật Haki Vũ Trang (Buso)", "AutoBusoHaki")
   UI.AddToggle(T6, "Tự Bật Haki Quan Sát (Ken)", "AutoKenHaki")
   UI.AddToggle(T6, "Tự Dùng Chiêu Z", "SkillZ")
   UI.AddToggle(T6, "Tự Dùng Chiêu X", "SkillX")
   UI.AddToggle(T6, "Tự Dùng Chiêu C", "SkillC")
   UI.AddToggle(T6, "Tự Dùng Chiêu V", "SkillV")
   UI.AddToggle(T6, "Tự Dùng Chiêu F", "SkillF")

   UI.AddSection(T6, "Săn Tiền Thưởng & Khóa Mục Tiêu PvP", "Săn Tiền Thưởng")
   UI.AddToggle(T6, "Bật Tự Động Săn Tiền Thưởng (Bounty)", "AutoBountyHunt")
   UI.AddToggle(T6, "Tự Chuyển Máy Chủ Khi Hết Mục Tiêu", "AutoBountyHop")
   UI.AddToggle(T6, "Dự Đoán Hướng Chạy Mục Tiêu", "SilentAimPredict")
   UI.AddToggle(T6, "Khóa Góc Nhìn Mượt (Cam Lock)", "CamLock")
   UI.AddToggle(T6, "Chặn Khóa Xuyên Tường", "CamLockWallCheck")
   UI.AddSlider(T6, "Độ Mượt Khóa Góc Nhìn", 0.08, 0.85, 0.02, "CamLockSmoothness")
   UI.AddToggle(T6, "Phóng To Vùng Trúng Đòn (Hitbox)", "HitboxExpander")
   UI.AddSlider(T6, "Kích Thước Vùng Trúng Đòn", 6, 42, 2, "HitboxSize")
   UI.AddToggle(T6, "Bay Lên Trời Thoát Hiểm Khi Máu Thấp", "AutoSafeEscape")
   UI.AddSlider(T6, "Ngưỡng Máu Thoát Hiểm (%)", 10, 65, 5, "SafeEscapeHP")
end

do -- Tab 7: Raid & Tộc V4
   UI.AddSection(T7, "Mua Chip & Vượt Ải Raid", "Đi Raid")
   UI.AddSelector(T7, "Chọn Chip Raid", {"Flame","Ice","Quake","Light","Dark","Spider","Rumble","Magma","Buddha","Sand","Phoenix","Dough"}, "SelectedChip")
   UI.AddToggle(T7, "Tự Động Mua Chip Raid", "AutoBuyChip")
   UI.AddToggle(T7, "Tự Bấm Khởi Động Phòng Raid", "AutoStartRaid")
   UI.AddToggle(T7, "Tự Vượt Đảo Raid (Đảo 1 -> 5)", "AutoRaid")
   UI.AddToggle(T7, "Vòng Đánh Tầm Xa Trong Raid (140m)", "RaidKillAura")
   UI.AddToggle(T7, "Tự Động Thức Tỉnh Chiêu Sau Raid", "AutoAwaken")

   UI.AddSection(T7, "Kỹ Năng Tộc V3 & Thức Tỉnh V4", "Tộc V3 & V4")
   UI.AddToggle(T7, "Tự Bật Kỹ Năng Tộc V3 Liên Tục", "AutoRaceV3")
   UI.AddToggle(T7, "Tự Vượt Ải Thử Thách Tộc V4", "AutoTrialV4")
   UI.AddToggle(T7, "Tự Hóa Thức Tỉnh Tộc V4 Khi Đầy Nộ", "AutoAwakenV4")
   UI.AddToggle(T7, "Chỉ Bật Tộc V3/V4 Khi Máu Thấp", "AutoRaceV3V4LowHP")
   UI.AddSlider(T7, "Ngưỡng Máu Kích Hoạt Tộc (%)", 20, 75, 5, "RaceHPThreshold")
   UI.AddButton(T7, "Bay Tới Đền Thời Gian (Biển 3)", function()
       State.ManualFlyLabel = "Đền Thời Gian"
       State.ManualFlyCF = CFrame.new(28286.35, 14895.30, 102.62)
   end)
end

do -- Tab 8: Dịch Chuyển
   UI.AddSection(T8, "Chuyển Vùng Biển & Dừng Bay", "Chuyển Biển")
   UI.AddButton(T8, "Dừng Bay Ngay Lập Tức", function()
       State.ManualFlyCF = nil
       Core.CancelTween()
       Core.SetNoClip(false)
   end)
   UI.AddButton(T8, "Chuyển Sang Biển 1", function() InvokeCommF("TravelMain") end)
   UI.AddButton(T8, "Chuyển Sang Biển 2", function() InvokeCommF("TravelDressrosa") end)
   UI.AddButton(T8, "Chuyển Sang Biển 3", function() InvokeCommF("TravelZou") end)
   UI.AddButton(T8, "Lặn Xuống Đảo Chìm (Cần Biển 3)", function()
       local sub = Svc.ReplicatedStorage:FindFirstChild("Modules")
       local net = sub and sub:FindFirstChild("Net")
       local speak = net and net:FindFirstChild("RF/SubmarineWorkerSpeak")
       if speak then speak:InvokeServer("TravelToSubmergedIsland") end
   end)

   UI.AddSection(T8, "Điểm Đánh Dấu Tọa Độ Cá Nhân", "Đánh Dấu")
   UI.AddButton(T8, "Lưu Tọa Độ Đang Đứng", function()
       local _, hrp = GetChar()
       if hrp then
           Cfg.SavedWaypoint = {hrp.Position.X, hrp.Position.Y, hrp.Position.Z}
           SaveConfig()
           Notify("Đánh dấu", "Đã lưu tọa độ hiện tại!")
       end
   end)
   UI.AddButton(T8, "Bay Về Tọa Độ Đã Lưu", function()
       if type(Cfg.SavedWaypoint) == "table" and #Cfg.SavedWaypoint == 3 then
           State.ManualFlyLabel = "Điểm Đánh Dấu"
           State.ManualFlyCF = CFrame.new(Cfg.SavedWaypoint[1], Cfg.SavedWaypoint[2], Cfg.SavedWaypoint[3])
       else
           Notify("Đánh dấu", "Bạn chưa lưu tọa độ nào!")
       end
   end)

   UI.AddSection(T8, "Danh Sách Đảo (Biển " .. tostring(CurrentSea) .. ")", "Đảo Biển " .. tostring(CurrentSea))
   local names = {}
   local seaMap = DB.Locations[CurrentSea] or DB.Locations[1]
   for k in pairs(seaMap) do table.insert(names, k) end
   table.sort(names)
   for _, n in ipairs(names) do
       local cf = seaMap[n]
       UI.AddButton(T8, "Bay tới: " .. n, function()
           State.ManualFlyLabel = n
           State.ManualFlyCF = cf
       end)
   end
end

do -- Tab 9: Nhân Vật & Chỉ Số
   UI.AddSection(T9, "Tự Động Cộng Điểm Chỉ Số", "Chỉ Số")
   UI.AddToggle(T9, "Bật Tự Cộng Điểm Chỉ Số", "AutoStats")
   UI.AddSelector(T9, "Nhánh Chỉ Số Ưu Tiên", {"Melee", "Defense", "Sword", "Gun", "Demon Fruit"}, "StatTarget")
   UI.AddSlider(T9, "Số Điểm Cộng Mỗi Nhịp", 1, 10, 1, "StatPointsPerTick")

   UI.AddSection(T9, "Tốc Độ, Nhảy, Lướt (Khóa Nút ACP)", "Thông Số ACP")
   UI.AddSlider(T9, "Tốc Độ Chạy", 16, 320, 4, "CustomWalkSpeed")
   UI.AddSlider(T9, "Độ Cao Nhảy", 50, 350, 10, "CustomJumpPower")
   UI.AddSlider(T9, "Độ Dài Lướt", 25, 250, 10, "CustomDashLength")
   UI.AddButton(T9, "ÁP DỤNG & GIỮ SAU HỒI SINH (ACP)", function()
       Cfg.ApplyMovement = true
       SaveConfig()
       Core.ApplyMobility()
       Notify("Thông số ACP", "Đã áp dụng và khóa giữ sau hồi sinh!")
   end)
   UI.AddButton(T9, "Khôi Phục Tốc Độ & Nhảy Mặc Định", function()
       Cfg.ApplyMovement = false
       Cfg.CustomWalkSpeed = 16
       Cfg.CustomJumpPower = 50
       Cfg.CustomDashLength = 25
       SaveConfig()
       Core.ApplyMobility()
       for _, rf in ipairs(UI.RefreshCallbacks) do pcall(rf) end
       Notify("Thông số ACP", "Đã đặt lại mặc định!")
   end)

   UI.AddSection(T9, "Bay Tự Do, Đi Trên Nước & Bảo Vệ", "Bay & Bảo Vệ")
   UI.AddToggle(T9, "Bật Bay Tự Do Theo Góc Nhìn", "FlyEnabled")
   UI.AddSlider(T9, "Tốc Độ Bay Tự Do", 30, 250, 5, "FlySpeed")
   UI.AddToggle(T9, "Bước Đi Trên Mặt Nước", "WalkOnWater")
   UI.AddToggle(T9, "Đi Xuyên Tường Thủ Công", "NoClipManual")
   UI.AddToggle(T9, "Thể Lực Vô Hạn", "InfiniteEnergy")
   UI.AddToggle(T9, "Chống Choáng Ngã (Anti-Ragdoll)", "AntiRagdoll")
   UI.AddToggle(T9, "Chống Đẩy Văng (Anti-Fling)", "AntiFling")
   UI.AddToggle(T9, "Tự Cứu Khi Rơi Vực (Anti-Void)", "AntiVoid")
end

do -- Tab 10: Hiển Thị & Hệ Thống
   UI.AddSection(T10, "Định Vị Xuyên Tường 5 Lớp (Zero-Lag)", "Định Vị ESP")
   UI.AddToggle(T10, "Hiển Thị Người Chơi (Kèm Máu)", "ESP_Players")
   UI.AddToggle(T10, "Hiển Thị Trái Ác Quỷ", "ESP_Fruits")
   UI.AddToggle(T10, "Hiển Thị Rương Kho Báu", "ESP_Chests")
   UI.AddToggle(T10, "Hiển Thị Boss", "ESP_Bosses")
   UI.AddToggle(T10, "Hiển Thị Đảo Hiếm (Bí Ẩn / Băng / Kitsune / Tiền Sử)", "ESP_SeaEvents")

   UI.AddSection(T10, "Đồ Họa, Giảm Lag & Treo Máy 3D", "Đồ Họa")
   UI.AddToggle(T10, "Sáng Toàn Bản Đồ (Fullbright)", "Fullbright")
   UI.AddToggle(T10, "Xóa Sương Mù", "NoFog")
   UI.AddButton(T10, "Siêu Giảm Giật Lag (Giữ Màu Gốc)", function()
       pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
       if Svc.Lighting then
           Svc.Lighting.GlobalShadows = false
           Svc.Lighting.FogEnd = 9e9
           for _, ef in ipairs(Svc.Lighting:GetChildren()) do
               if ef:IsA("BlurEffect") or ef:IsA("SunRaysEffect") or ef:IsA("DepthOfFieldEffect") or ef:IsA("BloomEffect") then
                   ef.Enabled = false
               end
           end
       end
       for _, v in ipairs(Svc.Workspace:GetDescendants()) do
           if v:IsA("BasePart") then
               v.Material = Enum.Material.SmoothPlastic
               v.CastShadow = false
               v.Reflectance = 0
           elseif v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
               v.Enabled = false
           elseif v:IsA("Decal") or v:IsA("Texture") then
               v.Transparency = 1
           end
       end
       Notify("Tối ưu FPS", "Đã bật giảm lag giữ nguyên màu sắc!")
   end)
   UI.AddButton(T10, "Tắt Đồ Họa 3D Treo Máy Tiết Kiệm Pin", function()
       SetAFK3D(true)
   end)

   UI.AddSection(T10, "Giao Diện Kính Lỏng & Tiện Ích", "Giao Diện & Hồ Sơ")
   UI.AddSelector(T10, "Sắc Kính Liquid Glass", {"Hắc Diện Đỏ Huyết","Hồng Lam Bão Tố","Lam Ngọc Pha Lê","Lục Bảo Huyền Ảo"}, "Theme", function(v)
       local th = UI.Themes[v]
       if th then
           ActiveTheme = th
           for _, g in ipairs(UI.GlassStrokes) do
               if g.Obj and g.Obj.Parent then
                   g.Obj.BackgroundColor3 = g.IsCard and th.Card or th.Obsidian
               end
               if g.Sheen and g.Sheen.Parent then
                   g.Sheen.Color = ColorSequence.new({
                       ColorSequenceKeypoint.new(0.0, th.Rim),
                       ColorSequenceKeypoint.new(0.38, g.IsCard and th.Card or th.Obsidian),
                       ColorSequenceKeypoint.new(1.0, th.Obsidian),
                   })
               end
               if g.RimGrad and g.RimGrad.Parent then
                   g.RimGrad.Color = ColorSequence.new({
                       ColorSequenceKeypoint.new(0.0, th.Bright),
                       ColorSequenceKeypoint.new(0.35, th.Rim),
                       ColorSequenceKeypoint.new(0.70, th.Dark),
                       ColorSequenceKeypoint.new(1.0, th.Primary),
                   })
               end
           end
           StatusLbl.TextColor3 = th.Bright
           Notify("Giao diện", "Đã chuyển sắc kính: " .. v)
       end
   end)
   UI.AddToggle(T10, "Hiện Bảng Phím Tắt Nổi Góc Màn Hình", "QuickHUD", function(v) QuickHUD.Visible = v end)
   UI.AddToggle(T10, "Chế Độ Giao Diện Nhẹ (Tối Đa FPS)", "LiteUIMode")
   UI.AddToggle(T10, "Hiệu Ứng Gợn Sóng Khi Chạm", "TouchRipple")
   UI.AddToggle(T10, "Tự Động Kết Nối Lại Khi Mất Mạng", "AutoRejoin")
   UI.AddToggle(T10, "Tự Lưu Hồ Sơ JSON", "AutoSave")
   UI.AddButton(T10, "Nhập Toàn Bộ Mã Quà Mới Nhất", function()
       local rem = Svc.ReplicatedStorage:FindFirstChild("Remotes")
       local red = rem and rem:FindFirstChild("Redeem")
       if not red then Notify("Mã quà", "Không tìm thấy lệnh nhập mã!") return end
       local codes = {
           "ADMINFIGHT","GIFTING_HOURS","NOMOREHACK","BANEXPLOIT","WildDares","BossBuild",
           "GetPranked","EARN_FRUITS","FIGHT4FRUIT","NOEXPLOITER","NOOB2ADMIN","CODESLIDE",
           "ADMINHACKED","ADMINDARES","fruitconcepts","krazydares","TRIPLEABUSE","SEATROLLING",
           "24NOADMIN","REWARDFUN","NEWTROLL","SECRET_ADMIN","KITT_RESET","SUB2CAPTAINMAUI",
           "DEVSCOOKING","kittgaming","Sub2Fer999","Enyu_is_Pro","Magicbus","JCWK",
           "Starcodeheo","Bluxxy","fudd10_v2","SUB2GAMERROBOT_EXP1","Sub2NoobMaster123",
           "Sub2UncleKizaru","Sub2Daigrock","Axiore","TantaiGaming","StrawHatMaine","Sub2OfficialNoobie"
       }
       task.spawn(function()
           for _, c in ipairs(codes) do
               pcall(function() red:InvokeServer(c) end)
               task.wait(0.2)
           end
           Notify("Mã quà", "Đã thử nhập toàn bộ danh sách mã!")
       end)
   end)
   UI.AddButton(T10, "Chuyển Máy Chủ Ít Người (1–3 Người)", function() Core.HopServer(true) end)
   UI.AddButton(T10, "Chuyển Máy Chủ Ngẫu Nhiên", function() Core.HopServer(false) end)
   UI.AddButton(T10, "Vào Lại Máy Chủ Hiện Tại", function()
       pcall(function() Svc.TeleportService:TeleportToPlaceInstance(PlaceId, game.JobId, LocalPlayer) end)
   end)
   UI.AddButton(T10, "Sao Chép Hồ Sơ JSON Ra Bộ Nhớ Tạm", function()
       if type(setclipboard) == "function" and Svc.HttpService then
           setclipboard(Svc.HttpService:JSONEncode(Cfg))
           Notify("Hồ sơ", "Đã sao chép cấu hình JSON!")
       else
           Notify("Hồ sơ", "Trình chạy không hỗ trợ setclipboard")
       end
   end)
   UI.AddButton(T10, "Dán Nhập Hồ Sơ JSON Từ Bộ Nhớ Tạm", function()
       if type(getclipboard) == "function" and Svc.HttpService then
           local ok, tbl = pcall(function() return Svc.HttpService:JSONDecode(getclipboard()) end)
           if ok and type(tbl) == "table" then
               for k, v in pairs(tbl) do
                   if DefaultConfig[k] ~= nil then Cfg[k] = v end
               end
               SaveConfig()
               for _, rf in ipairs(UI.RefreshCallbacks) do pcall(rf) end
               Notify("Hồ sơ", "Đã nhập hồ sơ thành công!")
               return
           end
       end
       Notify("Hồ sơ", "Bộ nhớ tạm không chứa JSON hợp lệ")
   end)
   UI.AddButton(T10, "Khôi Phục Toàn Bộ Cài Đặt Mặc Định", function()
       for k, v in pairs(DefaultConfig) do Cfg[k] = v end
       SaveConfig()
       Core.ApplyMobility()
       for _, rf in ipairs(UI.RefreshCallbacks) do pcall(rf) end
       Notify("Hồ sơ", "Đã khôi phục toàn bộ về mặc định!")
   end)
end

-- Khởi tạo các nút HUD nổi nhanh & mở Tab mặc định
AddQuickPill("Cày Cấp", "AutoFarmLevel")
AddQuickPill("Đánh Nhanh", "FastAttack")
AddQuickPill("Khóa Góc", "CamLock")

TabBtns["Cày Cấp Chính"].btn.BackgroundColor3 = ActiveTheme.Primary
TabBtns["Cày Cấp Chính"].btn.TextColor3 = Color3.new(1, 1, 1)
TabBtns["Cày Cấp Chính"].st.Transparency = 0.1
Tabs["Cày Cấp Chính"].Visible = true

-- Cập nhật thanh trạng thái & thống kê màn hình treo máy
task.spawn(function()
   while getgenv().MaoPhacV16_Loaded do
       pcall(function()
           local d = LocalPlayer:FindFirstChild("Data")
           local lv = d and d:FindFirstChild("Level") and d.Level.Value or 0
           local bl = d and d:FindFirstChild("Beli") and d.Beli.Value or 0
           local fr = d and d:FindFirstChild("Fragments") and d.Fragments.Value or 0
           StatusLbl.Text = string.format("Biển %d | Cấp %d | Ping: %dms | %s", CurrentSea, lv, State.Ping, State.Status)
           if AFKOverlay.Visible then
               AFKStatsLbl.Text = string.format(
                   "MAOPHAC v16 — TREO MÁY TIẾT KIỆM PIN\nCấp độ: %d  •  Beli: %d  •  Mảnh vỡ: %d\nTrạng thái: %s\nLeviathan: %s",
                   lv, bl, fr, State.Status, State.LeviStage
               )
           end
       end)
       task.wait(0.5)
   end
end)

-- Dọn dẹp toàn diện khi chạy đè hoặc tắt script
getgenv().MaoPhacV16_Cleanup = function()
   getgenv().MaoPhacV16_Loaded = false
   Core.CancelTween()
   Core.SetNoClip(false)
   if State.WaterPlatform then pcall(function() State.WaterPlatform:Destroy() end) end
   pcall(function()
       if Svc.RunService then Svc.RunService:Set3dRenderingEnabled(true) end
   end)
   for _, plr in ipairs(Players:GetPlayers()) do
       if plr ~= LocalPlayer and plr.Character then
           local pr = plr.Character:FindFirstChild("HumanoidRootPart")
           if pr and pr.Size.X > 4 then
               pr.Size = Vector3.new(2, 2, 1)
               pr.Transparency = 1
           end
       end
   end
   for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
   if ScreenGui then pcall(function() ScreenGui:Destroy() end) end
end

Notify("MaoPhac v16", "Giao diện Liquid Glass đã sẵn sàng!")
