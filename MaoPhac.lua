--[[=====================================================================================
  MAO PHAC HUB  v3.2   |   Blox Fruits (Update 30)   |   keyless   |   client side
  -------------------------------------------------------------------------------------
  Cach dung / Cách dùng:
      loadstring(game:HttpGet("<LINK>"))()

  Sau khi chay:
      getgenv().MaoPhac.status()      -> xem remote + trang thai
      getgenv().MaoPhac.unload()      -> go sach, xoa GUI
      getgenv().MaoPhac.save(cfg)     -> luu cai dat
      getgenv().MaoPhac.load()        -> doc lai cai dat

  Phim tat:
      RightShift  -> an / hien menu
      Z           -> mo / dong menu
=====================================================================================]]

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players           = game:GetService("Players")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local ReplicatedFirst    = game:GetService("ReplicatedFirst")
local Workspace          = game:GetService("Workspace")
local RunService         = game:GetService("RunService")
local Lighting           = game:GetService("Lighting")
local UserInputService   = game:GetService("UserInputService")
local HttpService        = game:GetService("HttpService")
local StarterGui         = game:GetService("StarterGui")
local TweenService       = game:GetService("TweenService")
local GuiService         = game:GetService("GuiService")
local VirtualUser        = nil
pcall(function() VirtualUser = game:GetService("VirtualUser") end)

local LP = Players.LocalPlayer
if not LP then return end

--=====================================================================================
-- [00] UTIL
--=====================================================================================
local function safe(fn, ...)
    local ok, res = pcall(fn, ...)
    if ok then return res end
    return nil
end

local function lower(s)
    return string.lower(tostring(s or ""))
end

local function round(n, step)
    n = tonumber(n) or 0
    step = step or 1
    return math.floor(n / step + 0.5) * step
end

local function char()
    local c = LP.Character
    if c and c.Parent then return c end
    return nil
end

local function hum()
    local c = char()
    if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end

local function root()
    local c = char()
    if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart")
end

local function myPos()
    local r = root()
    return r and r.Position or Vector3.new(0, 0, 0)
end

local function myLevel()
    local h = hum()
    return h and h.Health or 0
end

local function posOf(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj.Position end
    if obj:IsA("Model") then
        local p = obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart")
        return p and p.Position or nil
    end
    return nil
end

local function distTo(obj)
    local p = posOf(obj)
    if not p then return 1e9 end
    return (p - myPos()).Magnitude
end

--=====================================================================================
-- [01] THONG BAO (custom toast, khong phu thuoc asset)
--=====================================================================================
local ToastHolder
local function notify(text, color)
    text = tostring(text or "")
    print("[MaoPhac] " .. text)
    safe(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Mao Phac Hub",
            Text = text,
            Duration = 3,
        })
    end)
    safe(function()
        if not ToastHolder or not ToastHolder.Parent then return end
        local box = Instance.new("Frame")
        box.Size = UDim2.new(0, 260, 0, 34)
        box.BackgroundColor3 = Color3.fromRGB(16, 14, 16)
        box.BackgroundTransparency = 0.05
        box.BorderSizePixel = 0
        box.Parent = ToastHolder
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 6)
        c.Parent = box
        local s = Instance.new("UIStroke")
        s.Color = color or Color3.fromRGB(220, 40, 40)
        s.Thickness = 1
        s.Transparency = 0.2
        s.Parent = box
        local l = Instance.new("TextLabel")
        l.BackgroundTransparency = 1
        l.Size = UDim2.new(1, -16, 1, 0)
        l.Position = UDim2.new(0, 8, 0, 0)
        l.Font = Enum.Font.GothamMedium
        l.TextSize = 13
        l.TextXAlignment = Enum.TextXAlignment.Left
        l.TextColor3 = Color3.fromRGB(245, 235, 235)
        l.Text = text
        l.Parent = box
        task.delay(3.2, function()
            safe(function()
                TweenService:Create(box, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
                TweenService:Create(l, TweenInfo.new(0.35), { TextTransparency = 1 }):Play()
                task.wait(0.4)
                box:Destroy()
            end)
        end)
    end)
end

--=====================================================================================
-- [02] CONFIG
--=====================================================================================
local CFG = {
    -- farm
    AutoFarm        = false,
    AutoQuest       = false,
    AutoAttack      = false,
    KillAura        = false,
    BringMobs       = false,
    AutoChest       = false,
    AutoFruit       = false,
    AutoStoreFruit  = false,
    AutoBuso        = false,
    AutoKen         = false,
    AutoSkill       = false,
    SkillDelay      = 0.35,
    FarmRange       = 45,
    UseRemote       = false,
    AutoTrial       = false,
    AutoFish        = false,
    EquipKind       = "Sword",
    AttackDelay     = 0.1,
    MobFilter       = "",
    FarmMode        = "Quest",

    -- fruit sniper
    FruitSniper      = false,
    FruitAutoBuy     = false,
    FruitWant        = {},
    FruitNotifyOnly  = true,

    -- raid
    AutoRaid         = false,
    AutoFactory      = false,
    RaidKillDelay    = 0.4,

    -- boss
    AutoBoss         = false,
    BossFilter       = "",
    BossDelay        = 0.3,

    -- mobility
    AutoGeppo        = false,
    GeppoDelay       = 0.6,

    -- stats
    StatName         = "Melee",
    AutoStat         = false,

    -- esp
    ESPPlayers       = false,
    ESPEnemies       = false,
    ESPFruit         = false,
    ESPChest         = false,
    ESPBoss          = false,
    ESPTracer        = false,
    ESPMaxDist       = 1200,
    ESPShowHP        = true,

    -- visual
    FullBright       = false,
    NoFog            = false,
    FPSBoost         = false,
    NoParticle       = false,
    MaxZoom          = false,

    -- player
    Speed            = 16,
    Jump             = 50,
    SpeedOn          = false,
    JumpOn           = false,
    InfiniteJump     = false,
    Noclip           = false,
    Fly              = false,
    FlySpeed         = 55,
    AntiAFK          = true,
    AntiFling        = false,
    AntiRagdoll      = false,
    AntiVoid         = false,

    -- misc
    AutoRejoin       = false,
    ServerHopRegion  = "",
    ShowHUD          = true,
    HideUI           = false,
}

local RUN = true
local conns = {}
local function hook(c)
    if c then conns[#conns + 1] = c end
    return c
end

--=====================================================================================
-- [03] REMOTES (Blox Fruits)
--=====================================================================================
local function remotesFolder()
    local r = ReplicatedStorage:FindFirstChild("Remotes")
    return r
end

local function commF()
    local r = remotesFolder()
    return r and r:FindFirstChild("CommF_") or nil
end

local function commE()
    local r = remotesFolder()
    return r and r:FindFirstChild("CommE_") or nil
end

local function invF(...)
    local f = commF()
    if not f then return nil end
    local ok, res = pcall(f.InvokeServer, f, ...)
    if ok then return res end
    return nil
end

local function fireE(...)
    local e = commE()
    if not e then return false end
    local ok = pcall(e.FireServer, e, ...)
    return ok
end

--=====================================================================================
-- [04] PROXIMITY PROMPT (tuong tac NPC that trong game)
--=====================================================================================
local function firePrompt(p)
    if not p then return false end
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, p)
        if ok then return true end
    end
    local ok = pcall(function()
        p:InputHoldBegin()
        task.wait(math.max(0.1, tonumber(p.HoldDuration) or 0.1))
        p:InputHoldEnd()
    end)
    return ok
end

local function allPrompts()
    local list = {}
    local ok = pcall(function()
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("ProximityPrompt") and d.Enabled then
                list[#list + 1] = d
            end
        end
    end)
    return list
end

local function nearestPrompt(keyword, maxDist)
    local best, bestD = nil, maxDist or 1e9
    for _, p in ipairs(allPrompts()) do
        local obj = p.Parent
        local txt = lower(p.ObjectText) .. " " .. lower(p.ActionText) .. " " .. lower(obj and obj.Name or "")
        if keyword == nil or keyword == "" or txt:find(lower(keyword), 1, true) then
            local d = distTo(obj)
            if d < bestD then best, bestD = p, d end
        end
    end
    return best, bestD
end

--=====================================================================================
-- [05] TELEPORT
--=====================================================================================
local function tpTo(pos, keepY)
    local r = root()
    if not r or not pos then return false end
    local target = Vector3.new(pos.X, keepY and r.Position.Y or (pos.Y + 3), pos.Z)
    if pcall(function() r.CFrame = CFrame.new(target) end) then return true end
    if pcall(function() r.Position = target end) then return true end
    return false
end

local function tpToPart(part, offset)
    local p = posOf(part)
    if not p then return false end
    offset = offset or 4
    return tpTo(Vector3.new(p.X + offset, p.Y, p.Z + offset), false)
end

local function tpToName(name)
    local obj = Workspace:FindFirstChild(name, true)
    if obj then return tpToPart(obj) end
    return false
end

-- tim doi theo ten (khop chinh xac -> khop 1 phan -> khop khong dau cach)
local function normName(s)
    s = lower(s)
    s = s:gsub("[%s_%-%.]", "")
    return s
end

local function findIsland(name)
    local key = normName(name)
    local exact, part = nil, nil
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("Model") or d:IsA("BasePart") then
            local n = normName(d.Name)
            if n == key then
                exact = d
                break
            elseif not part and #n >= 4 and (n:find(key, 1, true) or key:find(n, 1, true)) then
                part = d
            end
        end
    end
    return exact or part
end

local function tpIsland(name)
    local obj = findIsland(name)
    if not obj then return false end
    local p = posOf(obj)
    if not p then return false end
    tpTo(Vector3.new(p.X, p.Y + 6, p.Z))
    return true
end

--=====================================================================================
-- [06] DOI TUONG: ENEMY / CHEST / FRUIT / NPC / BOSS
--=====================================================================================
local function enemyFolder()
    local a = Workspace:FindFirstChild("Enemies")
    if a then return a end
    local b = Workspace:FindFirstChild("Enemy")
    return b
end

local function isAlive(m)
    local h = m:FindFirstChildOfClass("Humanoid")
    if not h then return false end
    return h.Health > 0
end

local enemyCache, enemyCacheTime = nil, 0
local function getEnemies()
    if enemyCache and os.clock() - enemyCacheTime < 0.15 then return enemyCache end
    local list = {}
    local f = enemyFolder()
    local i
    if f then
        for _, m in ipairs(f:GetChildren()) do
            if m:IsA("Model") and isAlive(m) then
                list[#list + 1] = m
            end
        end
        enemyCache, enemyCacheTime = list, os.clock()
        return list
    end
    -- fallback: quet workspace
    for _, m in ipairs(Workspace:GetChildren()) do
        if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") and not m:FindFirstChildOfClass("Accessory") then
            local nm = lower(m.Name)
            if not Players:GetPlayerFromCharacter(m) and nm ~= "dummy" then
                if isAlive(m) then list[#list + 1] = m end
            end
        end
    end
    enemyCache, enemyCacheTime = list, os.clock()
    return list
end

local function isBoss(m)
    local nm = lower(m.Name)
    local words = { "boss", "lord", "king", "queen", "captain", "admiral", "darkbeard", "cursed", "hydra", "beast", "yeti", "pharaoh", "don " }
    for _, w in ipairs(words) do
        if nm:find(w, 1, true) then return true end
    end
    local h = m:FindFirstChildOfClass("Humanoid")
    if h and h.MaxHealth >= 3000 then return true end
    return false
end

local function nearestEnemy(filter, maxDist)
    local best, bestD = nil, maxDist or 1e9
    filter = lower(filter)
    for _, m in ipairs(getEnemies()) do
        local okName = true
        if filter ~= "" then
            okName = lower(m.Name):find(filter, 1, true) ~= nil
        end
        if okName then
            local d = distTo(m)
            if d < bestD then best, bestD = m, d end
        end
    end
    return best, bestD
end

local function nearestBoss(maxDist)
    local best, bestD = nil, maxDist or 1e9
    for _, m in ipairs(getEnemies()) do
        if isBoss(m) then
            local d = distTo(m)
            if d < bestD then best, bestD = m, d end
        end
    end
    return best, bestD
end

local FRUIT_NAMES = {
    "Rocket","Spin","Chop","Spring","Bomb","Smoke","Spike","Flame","Falcon","Ice",
    "Sand","Dark","Diamond","Light","Rubber","Barrier","Magma","Door","Quake","Buddha",
    "Love","Spider","Sound","Phoenix","Portal","Rumble","Paw","Gravity","Dough","Shadow",
    "Venom","Control","Spirit","Dragon","Leopard","Kitsune","Gas","Mammoth","T-Rex","Yeti",
    "Blizzard","Pain","Blade","Revive","Creation","Eagle","Lightning","Human",
}

local function isFruitObject(obj)
    if not obj then return false end
    if obj:IsA("Tool") then
        for _, n in ipairs(FRUIT_NAMES) do
            if lower(obj.Name):find(lower(n), 1, true) then return true end
        end
        return false
    end
    if obj:IsA("Model") then
        local n = lower(obj.Name)
        for _, fn in ipairs(FRUIT_NAMES) do
            if n == lower(fn) or n:find(lower(fn), 1, true) then
                if obj:FindFirstChildWhichIsA("BasePart") then return true end
            end
        end
    end
    return false
end

local function findFruits(maxDist)
    local list = {}
    local md = maxDist or 1e9
    local ok = pcall(function()
        for _, obj in ipairs(Workspace:GetChildren()) do
            if isFruitObject(obj) then
                local d = distTo(obj)
                if d <= md then
                    list[#list + 1] = { obj = obj, dist = d }
                end
            end
        end
        for _, obj in ipairs(LP:FindFirstChildOfClass("Backpack"):GetChildren()) do
            if obj:IsA("Tool") and isFruitObject(obj) then
                list[#list + 1] = { obj = obj, dist = -1 }
            end
        end
    end)
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end

local function findChests(maxDist)
    local list = {}
    local md = maxDist or 1e9
    local ok = pcall(function()
        for _, obj in ipairs(Workspace:GetChildren()) do
            local n = lower(obj.Name)
            if (n:find("chest", 1, true) or n:find("treasure", 1, true)) then
                local hasPart = obj:IsA("BasePart") or obj:FindFirstChildWhichIsA("BasePart") ~= nil
                if hasPart then
                    local d = distTo(obj)
                    if d <= md then list[#list + 1] = { obj = obj, dist = d } end
                end
            end
        end
    end)
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end

--=====================================================================================
-- [07] ATTACK
--=====================================================================================
local function backpackTools()
    local bp = LP:FindFirstChildOfClass("Backpack")
    local list = {}
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then list[#list + 1] = t end
        end
    end
    local c = char()
    if c then
        for _, t in ipairs(c:GetChildren()) do
            if t:IsA("Tool") then list[#list + 1] = t end
        end
    end
    return list
end

local function equipTool(nameFilter)
    local tools = backpackTools()
    if #tools == 0 then return nil end
    local pick
    if nameFilter and nameFilter ~= "" then
        for _, t in ipairs(tools) do
            if lower(t.Name):find(lower(nameFilter), 1, true) then pick = t break end
        end
    end
    if not pick then
        -- uu tien: melee / sword / gun / fruit
        for _, t in ipairs(tools) do
            local n = lower(t.Name)
            if n:find("sword") or n:find("katana") or n:find("blade") then pick = t break end
        end
    end
    if not pick then pick = tools[1] end
    if pick and pick.Parent ~= char() then
        pcall(function() hum():EquipTool(pick) end)
    end
    return pick
end

local function clickTool()
    local t
    local c = char()
    if c then
        t = c:FindFirstChildWhichIsA("Tool")
    end
    if not t then
        t = equipTool("")
    end
    if not t then return false end
    local ok = pcall(function() t:Activate() end)
    if not ok and type(VirtualUser) ~= "nil" then
        pcall(function()
            game:GetService("VirtualUser"):ClickButton1(Vector2.new(0, 0), Workspace.CurrentCamera.CFrame)
        end)
    end
    return ok
end

local function attack()
    if CFG.UseRemote then fireE("RegisterAttack") end
    clickTool()
end

local function attackAt(target)
    if not target then return end
    local r = root()
    local p = posOf(target)
    if r and p then
        pcall(function()
            r.CFrame = CFrame.new(p + Vector3.new(0, 2, 0), p)
        end)
    end
    attack()
end

--=====================================================================================
-- [08] LEVEL / QUEST
--=====================================================================================
local function statOf(name)
    local v = LP:GetAttribute(name)
    if type(v) == "number" then return v end
    return nil
end

local levelCache, levelTime = 0, 0
local function getLevel()
    if os.clock() - levelTime < 8 and levelCache > 0 then return levelCache end
    local a = statOf("Level") or statOf("level")
    if a then return a end
    local r = invF("GetLevel")
    if type(r) == "number" then return r end
    local pg = LP:FindFirstChild("PlayerGui")
    local main = pg and pg:FindFirstChild("Main")
    if main then
        local ok = pcall(function()
            for _, d in ipairs(main:GetDescendants()) do
                if d:IsA("TextLabel") and lower(d.Name):find("level", 1, true) then
                    local n = tonumber((d.Text or ""):match("%d+"))
                    if n then a = n return end
                end
            end
        end)
    end
    levelTime = os.clock()
    levelCache = a or levelCache or 0
    return levelCache
end

local function questGui()
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return nil end
    local main = pg:FindFirstChild("Main")
    if main then
        local q = main:FindFirstChild("Quest") or main:FindFirstChild("QuestFrame")
        if q then return q end
    end
    for _, d in ipairs(pg:GetDescendants()) do
        if lower(d.Name) == "quest" and (d:IsA("Frame") or d:IsA("ScreenGui")) then
            return d
        end
    end
    return nil
end

local function questVisible()
    local q = questGui()
    if not q then return false end
    if q:IsA("GuiObject") then return q.Visible end
    if q:IsA("ScreenGui") then return q.Enabled end
    return true
end

local function questText()
    local q = questGui()
    if not q then return nil end
    local first
    local ok = pcall(function()
        for _, d in ipairs(q:GetDescendants()) do
            if d:IsA("TextLabel") and d.Text and d.Text ~= "" then
                if lower(d.Text):find("defeat", 1, true) then
                    first = d.Text
                    return
                end
                first = first or d.Text
            end
        end
    end)
    if ok then return first end
    return nil
end

local function questMob()
    local t = questText()
    if not t then return nil end
    local name = t:match("[Dd]efeat%s+%d+%s+([%a%s%-']+)") or t:match("[Dd]efeat%s+([%a%s%-']+)")
    if not name then return nil end
    local words = {}
    for w in name:gmatch("[%a%-']+") do
        if lower(w) == "and" or lower(w) == "the" then
            break
        end
        words[#words + 1] = w
        if #words >= 3 then break end
    end
    if #words == 0 then return nil end
    return table.concat(words, " ")
end

-- so khop ten mob (xu ly so nhieu: Bandits ~ Bandit)
local function mobMatch(modelName, filter)
    if filter == nil or filter == "" then return true end
    local a = lower(modelName)
    local b = lower(filter)
    if a:find(b, 1, true) then return true end
    if #b > 2 and lower(b:sub(-1)) == "s" then
        local c = b:sub(1, #b - 1)
        if a:find(c, 1, true) then return true end
    end
    if #a > 2 and lower(a:sub(-1)) == "s" then
        if a:sub(1, #a - 1):find(b, 1, true) then return true end
    end
    return false
end

local function pickEnemy(filter, maxDist)
    local best, bestD = nil, maxDist or 1e9
    for _, m in ipairs(getEnemies()) do
        if mobMatch(m.Name, filter) then
            local d = distTo(m)
            if d < bestD then best, bestD = m, d end
        end
    end
    return best, bestD
end

-- quest giver: NPC co prompt Talk/Quest
local function findQuestGiver()
    local best, bestD = nil, 1e9
    local ok = pcall(function()
        for _, m in ipairs(Workspace:GetChildren()) do
            if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid") then
                local hasPrompt = false
                for _, d in ipairs(m:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then
                        local txt = lower(d.ActionText) .. " " .. lower(d.ObjectText)
                        if txt:find("talk", 1, true) or txt:find("quest", 1, true) or txt:find("mission", 1, true) then
                            hasPrompt = true
                        end
                    end
                end
                if hasPrompt then
                    local d2 = distTo(m)
                    if d2 < bestD then best, bestD = m, d2 end
                end
            end
        end
    end)
    return best, bestD
end

local function acceptQuest()
    local npc = findQuestGiver()
    if not npc then return false end
    tpToPart(npc, 3)
    task.wait(0.25)
    for _, d in ipairs(npc:GetDescendants()) do
        if d:IsA("ProximityPrompt") then
            firePrompt(d)
            task.wait(0.2)
        end
    end
    return true
end

local function abandonQuest()
    invF("AbandonQuest")
    task.wait(0.3)
end

local function completeQuest()
    invF("CompleteQuest")
    local npc = findQuestGiver()
    if npc then
        tpToPart(npc, 3)
        task.wait(0.25)
        for _, d in ipairs(npc:GetDescendants()) do
            if d:IsA("ProximityPrompt") then
                firePrompt(d)
                task.wait(0.2)
            end
        end
    end
end

--=====================================================================================
-- [09] FARM ENGINE
--=====================================================================================
local lastAttack = 0
local lastQuestTry = 0
local startLevel = 0
local kills = 0

local function farmStep()
    local target = nil
    local filter = CFG.MobFilter

    if CFG.FarmMode == "Quest" then
        local qm = questMob()
        if qm then
            filter = qm
            target = pickEnemy(qm, CFG.FarmRange * 6)
        end
    end
    if not target then
        target = pickEnemy(filter, CFG.FarmRange)
    end

    if not target then
        -- khong thay mob: thu accept quest neu chua co
        if CFG.AutoQuest and os.clock() - lastQuestTry > 4 then
            lastQuestTry = os.clock()
            if not questVisible() then
                acceptQuest()
            end
        end
        return false
    end

    local d = distTo(target)
    if d > 12 then
        tpToPart(target, 5)
    end
    if os.clock() - lastAttack >= (tonumber(CFG.AttackDelay) or 0.1) then
        lastAttack = os.clock()
        attack()
        kills = kills + 1
    end
    return true
end

local function bossStep()
    local target = nil
    local f = lower(CFG.BossFilter or "")
    if f ~= "" then
        target = nearestEnemy(f, 1e9)
    end
    if not target then
        target = nearestBoss(1e9)
    end
    if not target or not isAlive(target) then return false end

    if distTo(target) > 14 then
        tpToPart(target, 6)
    end
    if os.clock() - lastAttack >= (tonumber(CFG.BossDelay) or 0.3) then
        lastAttack = os.clock()
        attack()
        kills = kills + 1
    end
    return true
end

local function geppoStep()
    local h = hum()
    if not h then return false end
    local tool = equipTool("geppo")
    if not tool then tool = equipTool("soru") end
    if tool then
        if h:GetState() ~= Enum.HumanoidStateType.Freefall then
            pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
        end
        pcall(function() tool:Activate() end)
        return true
    end
    -- khong co tool: gia lap nhay lien tuc de bay cao
    pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
    return false
end

local function chestStep()
    local list = findChests(2000)
    if #list == 0 then return false end
    local t = list[1]
    local p = posOf(t.obj)
    if not p then return false end
    tpToPart(t.obj, 0)
    task.wait(0.12)
    -- thu touch / prompt
    local ok = pcall(function()
        for _, d in ipairs(t.obj:GetDescendants()) do
            if d:IsA("ProximityPrompt") then firePrompt(d) end
            if d:IsA("BasePart") and d.Name == "Hitbox" then
                local r = root()
                if r then r.CFrame = d.CFrame end
            end
        end
    end)
    return ok
end

local function fruitStep()
    local list = findFruits(3000)
    if #list == 0 then return false end
    local t = list[1]
    if t.dist < 0 then return false end
    tpToPart(t.obj, 0)
    task.wait(0.15)
    -- cham vao fruit de nhat
    pcall(function()
        local r = root()
        local p = posOf(t.obj)
        if r and p then r.CFrame = CFrame.new(p) end
    end)
    if CFG.AutoStoreFruit then
        task.wait(0.2)
        local nm = t.obj.Name
        invF("StoreFruit", nm)
    end
    return true
end

local function hakiStep()
    if CFG.AutoBuso then
        invF("Buso")
    end
    if CFG.AutoKen then
        invF("Ken")
    end
end

local lastSkill = 0
local function skillStep()
    if os.clock() - lastSkill < (tonumber(CFG.SkillDelay) or 0.35) then return end
    lastSkill = os.clock()
    local c = char()
    if not c then return end
    local t = c:FindFirstChildWhichIsA("Tool")
    if not t then t = equipTool("") end
    if not t then return end
    local keys = { Enum.KeyCode.Z, Enum.KeyCode.X, Enum.KeyCode.C, Enum.KeyCode.V, Enum.KeyCode.F }
    for _, k in ipairs(keys) do
        pcall(function()
            if type(VirtualUser) ~= "nil" then
                VirtualUser:CaptureController()
                VirtualUser:ButtonDown(k)
                task.wait(0.02)
                VirtualUser:ButtonUp(k)
            end
        end)
    end
end

local function autoFishStep()
    local p = nearestPrompt("fish", 200) or nearestPrompt("cast", 200) or nearestPrompt("fishing", 200)
    if p then
        firePrompt(p)
        return true
    end
    local t = equipTool("rod")
    if t then clickTool() return true end
    return false
end

local function buyByKeyword(keyword)
    local p = nearestPrompt(keyword, 1e9)
    if p then
        tpToPart(p.Parent, 4)
        task.wait(0.2)
        firePrompt(p)
        return true
    end
    return false
end

--=====================================================================================
-- [10] RAID
--=====================================================================================
local function raidBuyChip()
    local tries = {
        { "Raids", "Buy" },
        { "Raid", "Buy" },
        { "BuyChip" },
        { "Raids", "Buy", "Chip" },
    }
    for _, args in ipairs(tries) do
        pcall(function() invF(table.unpack(args)) end)
    end
    local p = nearestPrompt("chip", 1e9)
    if p then
        tpToPart(p.Parent, 4)
        task.wait(0.2)
        firePrompt(p)
        return true
    end
    return false
end

local function raidStart()
    local tries = {
        { "Raids", "Start" },
        { "Raid", "Start" },
        { "StartRaid" },
    }
    for _, args in ipairs(tries) do
        pcall(function() invF(table.unpack(args)) end)
    end
    local p = nearestPrompt("start", 1e9) or nearestPrompt("begin", 1e9) or nearestPrompt("raid", 1e9)
    if p then
        tpToPart(p.Parent, 4)
        task.wait(0.2)
        firePrompt(p)
        return true
    end
    return false
end

local function raidStep()
    local enemy = pickEnemy(CFG.MobFilter, 1e9)
    if not enemy then
        enemy = pickEnemy("", 1e9)
    end
    if enemy then
        tpToPart(enemy, 5)
        if os.clock() - lastAttack >= (tonumber(CFG.RaidKillDelay) or 0.4) then
            lastAttack = os.clock()
            attack()
        end
        return true
    end
    return false
end

--=====================================================================================
-- [11] RACE V4 (ho tro: tp NPC + tu bam trial)
--=====================================================================================
local function raceTrialStep()
    local p, d = nearestPrompt("trial", 1e9)
    if not p then p, d = nearestPrompt("race", 1e9) end
    if p then
        if d and d > 20 then tpToPart(p.Parent, 4) end
        task.wait(0.2)
        firePrompt(p)
        return true
    end
    -- bam het prompt gan do (trial co nhieu buoc)
    local n = 0
    for _, pr in ipairs(allPrompts()) do
        if distTo(pr.Parent) < 60 then
            firePrompt(pr)
            n = n + 1
        end
    end
    return n > 0
end

local function buyRace()
    local p = nearestPrompt("race", 1e9) or nearestPrompt("buy race", 1e9)
    if p then
        tpToPart(p.Parent, 4)
        task.wait(0.2)
        firePrompt(p)
        return true
    end
    return false
end

--=====================================================================================
-- [12] STATS
--=====================================================================================
local function addPoint(stat, amount)
    stat = stat or CFG.StatName
    amount = amount or 1
    invF("AddPoint", stat, amount)
    invF("CheckPoint")
end

local function autoStatStep()
    addPoint(CFG.StatName, 1)
end

--=====================================================================================
-- [13] FRUIT SNIPER
--=====================================================================================
local function dealerStock()
    local r = invF("GetFruits")
    if type(r) == "table" then return r end
    return nil
end

local function buyFruit(name, amount)
    invF("BuyFruit", name, amount or 1)
end

local function storeFruit(name)
    invF("StoreFruit", name)
end

local fruitSeen = {}
local function fruitSniperStep()
    local stock = dealerStock()
    if type(stock) ~= "table" then return end
    local nowStr = tostring(os.time())
    for _, item in pairs(stock) do
        local nm = nil
        if type(item) == "table" then
            nm = item.Name or item[1]
        elseif type(item) == "string" then
            nm = item
        end
        if nm and CFG.FruitWant[lower(nm)] then
            local keyName = lower(nm)
            if fruitSeen[keyName] ~= nowStr then
                fruitSeen[keyName] = nowStr
                notify("Fruit trong shop: " .. tostring(nm))
            end
            if CFG.FruitAutoBuy then
                buyFruit(nm, 1)
                notify("Da mua: " .. tostring(nm))
            end
        end
    end
end

--=====================================================================================
-- [14] MUA HAKI / ITEM
--=====================================================================================
local function buyHaki(kind)
    invF("BuyHaki", kind)
    local p = nearestPrompt(lower(kind), 1e9)
    if p then
        tpToPart(p.Parent, 4)
        task.wait(0.2)
        firePrompt(p)
    end
end

--=====================================================================================
-- [15] ESP  (Drawing neu co, khong thi BillboardGui)
--=====================================================================================
local DrawingAPI = nil
-- Arceus X / vai executor co Drawing nhung new() loi -> probe 1 lan, loi thi dung BillboardGui
pcall(function()
    local d = Drawing
    if d then
        local probe = d.new("Text")
        if probe then
            pcall(function() probe:Remove() end)
            DrawingAPI = d
        end
    end
end)

local ESP_STORE = {}
local ESP_HOLDER

local function espEnsureHolder()
    if ESP_HOLDER and ESP_HOLDER.Parent then return ESP_HOLDER end
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return nil end
    local sg = Instance.new("ScreenGui")
    sg.Name = "MaoPhacESP"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 500
    sg.Parent = pg
    ESP_HOLDER = sg
    return sg
end

local function espRemove(obj)
    local d = ESP_STORE[obj]
    if not d then return end
    for k, v in pairs(d) do
        if typeof and typeof(v) == "Instance" then
            pcall(function() v:Destroy() end)
        else
            pcall(function() v:Destroy() end)
        end
    end
    ESP_STORE[obj] = nil
end

local function espClear()
    for obj in pairs(ESP_STORE) do
        espRemove(obj)
    end
    ESP_STORE = {}
end

local function espProject(worldPos)
    local cam = Workspace.CurrentCamera
    if not cam then return nil, false end
    local sp, on = cam:WorldToViewportPoint(worldPos)
    return Vector2.new(sp.X, sp.Y), on
end

local function espDraw(obj, text, color, maxDist)
    if not obj or not obj.Parent then
        espRemove(obj)
        return
    end
    local pos = posOf(obj)
    if not pos then return end
    local d = (pos - myPos()).Magnitude
    if d > (maxDist or 1e9) then
        espRemove(obj)
        return
    end

    local sp, onScreen = espProject(pos)
    local rec = ESP_STORE[obj]
    if not rec then
        rec = {}
        ESP_STORE[obj] = rec
    end

    local label = text .. " [" .. tostring(math.floor(d)) .. "m]"
    if CFG.ESPShowHP and obj:FindFirstChildOfClass("Humanoid") then
        local h = obj:FindFirstChildOfClass("Humanoid")
        label = label .. " " .. tostring(math.floor(h.Health)) .. "/" .. tostring(math.floor(h.MaxHealth))
    end

    if DrawingAPI then
        local okDraw = pcall(function()
            if not rec.text then
                rec.text = DrawingAPI.new("Text")
                rec.text.Size = 14
                rec.text.Center = true
                rec.text.Outline = true
                rec.text.OutlineColor = Color3.fromRGB(0, 0, 0)
            end
            if not rec.line and CFG.ESPTracer then
                rec.line = DrawingAPI.new("Line")
                rec.line.Thickness = 1
                rec.line.Color = color
            end
            if rec.text then
                rec.text.Visible = onScreen and not CFG.HideUI
                rec.text.Color = color
                rec.text.Text = label
                rec.text.Position = Vector2.new(sp.X, sp.Y - 18)
            end
            if rec.line then
                local cam = Workspace.CurrentCamera
                if cam then
                    local vp = cam.ViewportSize
                    rec.line.Visible = onScreen and CFG.ESPTracer == true
                    rec.line.From = Vector2.new(vp.X / 2, vp.Y)
                    rec.line.To = Vector2.new(sp.X, sp.Y)
                end
            end
        end)
        if not okDraw then
            pcall(function()
                if rec.text then rec.text:Remove() end
                if rec.line then rec.line:Remove() end
            end)
            rec.text, rec.line = nil, nil
            DrawingAPI = nil   -- chuyen vinh vien sang BillboardGui
            espRemove(obj)
        end
    else
        if not rec.bb then
            local holder = espEnsureHolder()
            if not holder then return end
            local bb = Instance.new("BillboardGui")
            bb.Name = "MaoPhacESP_" .. tostring(obj.Name)
            bb.Size = UDim2.new(0, 180, 0, 22)
            bb.StudsOffset = Vector3.new(0, 3, 0)
            bb.AlwaysOnTop = true
            bb.Adornee = nil
            bb.Parent = holder
            local l = Instance.new("TextLabel")
            l.BackgroundTransparency = 1
            l.Size = UDim2.new(1, 0, 1, 0)
            l.Font = Enum.Font.GothamMedium
            l.TextSize = 12
            l.TextColor3 = color
            l.TextStrokeTransparency = 0
            l.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            l.Parent = bb
            rec.bb = bb
            rec.lbl = l
        end
        pcall(function()
            rec.bb.Adornee = obj:IsA("Model") and obj:FindFirstChild("HumanoidRootPart") or (obj:IsA("BasePart") and obj or nil)
            rec.bb.Enabled = not CFG.HideUI
        end)
        rec.lbl.Text = label
        rec.lbl.TextColor3 = color
    end
end

local function espLoop()
    local seen = {}
    local function mark(o) seen[o] = true end

    if CFG.ESPPlayers then
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= LP and pl.Character then
                local hrp = pl.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    mark(pl.Character)
                    espDraw(pl.Character, pl.Name, Color3.fromRGB(80, 200, 255), CFG.ESPMaxDist)
                end
            end
        end
    end

    if CFG.ESPEnemies or CFG.ESPBoss then
        for _, m in ipairs(getEnemies()) do
            local isB = isBoss(m)
            if (CFG.ESPEnemies and not isB) or (CFG.ESPBoss and isB) then
                mark(m)
                espDraw(m, m.Name, isB and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(255, 160, 60), CFG.ESPMaxDist)
            end
        end
    end

    if CFG.ESPFruit then
        for _, f in ipairs(findFruits(CFG.ESPMaxDist)) do
            mark(f.obj)
            espDraw(f.obj, "FRUIT: " .. f.obj.Name, Color3.fromRGB(120, 255, 120), CFG.ESPMaxDist)
        end
    end

    if CFG.ESPChest then
        for _, ch in ipairs(findChests(CFG.ESPMaxDist)) do
            mark(ch.obj)
            espDraw(ch.obj, "CHEST", Color3.fromRGB(255, 230, 90), CFG.ESPMaxDist)
        end
    end

    for obj in pairs(ESP_STORE) do
        if not seen[obj] then espRemove(obj) end
    end
end

--=====================================================================================
-- [16] VISUAL
--=====================================================================================
local oldLighting = { Brightness = Lighting.Brightness, Ambient = Lighting.Ambient, FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart, GlobalShadows = Lighting.GlobalShadows }

local function setFullBright(on)
    if on then
        pcall(function()
            Lighting.Brightness = 3
            Lighting.ClockTime = 12
            Lighting.FogEnd = 1000000
            Lighting.GlobalShadows = false
            Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
            Lighting.Ambient = Color3.fromRGB(160, 160, 160)
        end)
    else
        pcall(function()
            Lighting.Brightness = oldLighting.Brightness
            Lighting.Ambient = oldLighting.Ambient
            Lighting.FogEnd = oldLighting.FogEnd
            Lighting.GlobalShadows = oldLighting.GlobalShadows
        end)
    end
end

local function setNoFog(on)
    pcall(function()
        if on then
            Lighting.FogEnd = 1000000
            Lighting.FogStart = 1000000
        else
            Lighting.FogEnd = oldLighting.FogEnd
            Lighting.FogStart = oldLighting.FogStart
        end
    end)
end

local function setFPSBoost(on)
    pcall(function()
        if on then
            settings().Rendering.QualityLevel = 1
            for _, v in ipairs(Lighting:GetChildren()) do
                if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Sky") then
                    if v:IsA("Sky") then v.StarCount = 0 else v.Enabled = false end
                end
            end
        else
            settings().Rendering.QualityLevel = 10
        end
    end)
end

local function clearParticles()
    local n = 0
    pcall(function()
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
                d.Enabled = false
                n = n + 1
            end
        end
    end)
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl.Character then
            pcall(function()
                for _, d in ipairs(pl.Character:GetDescendants()) do
                    if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Highlight") then
                        d.Enabled = false
                    end
                end
            end)
        end
    end
    return n
end

local function setMaxZoom(on)
    pcall(function()
        LP.CameraMaxZoomDistance = on and 1000 or 400
        LP.CameraMinZoomDistance = on and 0.5 or 0.5
    end)
end

--=====================================================================================
-- [17] PLAYER
--=====================================================================================
local FLY = { bv = nil, bg = nil, on = false }

local function stopFly()
    FLY.on = false
    if FLY.bv then pcall(function() FLY.bv:Destroy() end) FLY.bv = nil end
    if FLY.bg then pcall(function() FLY.bg:Destroy() end) FLY.bg = nil end
end

local function startFly()
    local r = root()
    if not r then return end
    stopFly()
    local bv = Instance.new("BodyVelocity")
    bv.Name = "MaoPhacFly"
    bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.Parent = r
    local bg = Instance.new("BodyGyro")
    bg.Name = "MaoPhacFlyGyro"
    bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    bg.P = 9000
    bg.Parent = r
    FLY.bv, FLY.bg, FLY.on = bv, bg, true
end

local function flyStep()
    if not FLY.on then return end
    local r = root()
    local cam = Workspace.CurrentCamera
    if not r or not cam then return end
    if not FLY.bv or not FLY.bv.Parent then
        startFly()
        return
    end
    local dir = Vector3.new(0, 0, 0)
    pcall(function()
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
    end)
    if dir.Magnitude > 0 then dir = dir.Unit end
    FLY.bv.Velocity = dir * (tonumber(CFG.FlySpeed) or 55)
    pcall(function()
        FLY.bg.CFrame = cam.CFrame
    end)
end

local function applySpeed()
    if not CFG.SpeedOn then return end
    local h = hum()
    if h and math.abs(h.WalkSpeed - (tonumber(CFG.Speed) or 16)) > 0.5 then
        pcall(function() h.WalkSpeed = tonumber(CFG.Speed) or 16 end)
    end
end

local function applyJump()
    if not CFG.JumpOn then return end
    local h = hum()
    if h then
        pcall(function()
            h.UseJumpPower = true
            h.JumpPower = tonumber(CFG.Jump) or 50
        end)
    end
end

local function noclipStep()
    if not CFG.Noclip then return end
    local c = char()
    if not c then return end
    pcall(function()
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false end
        end
    end)
end

local function antiFlingStep()
    if not CFG.AntiFling then return end
    local r = root()
    if not r then return end
    pcall(function()
        if r.AssemblyAngularVelocity.Magnitude > 50 then
            r.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        end
        if r.AssemblyLinearVelocity.Magnitude > 400 then
            r.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        end
    end)
end

-- anti ragdoll (tu ban ZakaRival)
local ragBaseWalk = {}
local function patchHumanoid(h)
    if not h then return end
    if ragBaseWalk[h] == nil then ragBaseWalk[h] = h.WalkSpeed end
    pcall(function()
        h.PlatformStand = false
        h:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
        h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        h:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
    end)
    hook(h.StateChanged:Connect(function(_, new)
        if not CFG.AntiRagdoll then return end
        local s = tostring(new)
        if s:find("Physics") or s:find("FallingDown") or s:find("Ragdoll") or s:find("PlatformStand") then
            pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            pcall(function() h.PlatformStand = false end)
        end
    end))
end

local function fixMotors(c)
    if not c then return end
    pcall(function()
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("Motor6D") and not d.Enabled then
                local p = d.Parent
                if p and not p:IsA("Accessory") then
                    d.Enabled = true
                end
            end
        end
    end)
end

local function antiRagdollStep()
    if not CFG.AntiRagdoll then return end
    local c = char()
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if not c or not h then return end
    if h.PlatformStand then pcall(function() h.PlatformStand = false end) end
    local b = ragBaseWalk[h]
    if b and h.WalkSpeed >= 0 and h.WalkSpeed < 4 then
        pcall(function() h.WalkSpeed = b end)
    end
    fixMotors(c)
end

local lastSafePos = nil
local function antiVoidStep()
    if not CFG.AntiVoid then return end
    local r = root()
    if not r then return end
    if r.Position.Y > -100 then
        lastSafePos = r.Position
    elseif lastSafePos then
        pcall(function() r.CFrame = CFrame.new(lastSafePos + Vector3.new(0, 5, 0)) end)
    end
end

--=====================================================================================
-- [18] MISC: ANTI AFK / SERVER HOP / REJOIN
--=====================================================================================
local function setupAntiAFK()
    if LP:FindFirstChild("MaoPhacAFK") then return end
    local v = Instance.new("BoolValue")
    v.Name = "MaoPhacAFK"
    v.Parent = LP
    hook(UserInputService.Idled:Connect(function()
        if not CFG.AntiAFK then return end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end)
        notify("Anti-AFK: da day")
    end))
end

local function httpReq(opts)
    local fns = {}
    pcall(function() if syn and syn.request then fns[#fns + 1] = syn.request end end)
    pcall(function() if request then fns[#fns + 1] = request end end)
    pcall(function() if http_request then fns[#fns + 1] = http_request end end)
    pcall(function() if fluxus and fluxus.request then fns[#fns + 1] = fluxus.request end end)
    for _, fn in ipairs(fns) do
        local ok, res = pcall(fn, opts)
        if ok and res then return res end
    end
    return nil
end

local function serverHop(region)
    local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
    local res = httpReq({ Url = url, Method = "GET" })
    if not res or not res.Body then
        notify("Khong hop server duoc (executor khong cho HTTP)")
        return
    end
    local ok, data = pcall(function() return HttpService:JSONDecode(res.Body) end)
    if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
        notify("Khong doc duoc danh sach server")
        return
    end
    local pick
    for _, s in ipairs(data.data) do
        local okRegion = true
        if region and region ~= "" then
            okRegion = (lower(s.region or "") == lower(region))
        end
        if okRegion and s.id ~= game.JobId and (s.playing or 0) < (s.maxPlayers or 12) then
            pick = s
            break
        end
    end
    if pick then
        notify("Dang chuyen server...")
        pcall(function()
            game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, pick.id, LP)
        end)
    else
        notify("Khong tim thay server trong")
    end
end

local function rejoin()
    notify("Dang rejoin...")
    pcall(function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
    end)
end

local function setupAutoRejoin()
    hook(LP.AncestryChanged:Connect(function()
        if CFG.AutoRejoin then
            pcall(function()
                game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
            end)
        end
    end))
end

--=====================================================================================
-- [19] HUD (FPS / PING / TOM TAT)
--=====================================================================================
local HUD = {}

local function buildHUD()
    local pg = LP:FindFirstChild("PlayerGui")
    if not pg then return end
    local sg = Instance.new("ScreenGui")
    sg.Name = "MaoPhacHUD"
    sg.ResetOnSpawn = false
    sg.DisplayOrder = 900
    sg.Parent = pg
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0, 190, 0, 56)
    f.Position = UDim2.new(0, 12, 0, 12)
    f.BackgroundColor3 = Color3.fromRGB(10, 8, 10)
    f.BackgroundTransparency = 0.25
    f.BorderSizePixel = 0
    f.Parent = sg
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = f
    local s = Instance.new("UIStroke")
    s.Color = Color3.fromRGB(180, 20, 20)
    s.Transparency = 0.25
    s.Parent = f
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Size = UDim2.new(1, -12, 1, 0)
    t.Position = UDim2.new(0, 8, 0, 0)
    t.Font = Enum.Font.Code
    t.TextSize = 12
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.TextColor3 = Color3.fromRGB(255, 210, 210)
    t.Text = "Mao Phac"
    t.Parent = f
    HUD.gui = sg
    HUD.lbl = t
end

local fpsAcc, fpsCount, fpsVal, pingVal = 0, 0, 0, 0
local function hudStep(dt)
    fpsAcc = fpsAcc + dt
    fpsCount = fpsCount + 1
    if fpsAcc >= 0.5 then
        fpsVal = math.floor(fpsCount / fpsAcc)
        fpsAcc, fpsCount = 0, 0
        pcall(function() pingVal = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) end)
    end
    if HUD.lbl and HUD.lbl.Parent then
        HUD.lbl.Text = string.format("MAO PHAC  |  FPS %d  |  PING %d\nLv %d  |  mobs %d  |  chest %d",
            fpsVal, pingVal, getLevel(), #getEnemies(), #findChests(2000))
        HUD.gui.Enabled = CFG.ShowHUD and not CFG.HideUI
    end
end

--=====================================================================================
-- [20] SAVE / LOAD CONFIG
--=====================================================================================
local CONFIG_PATH = "MaoPhac_Config.json"

local function saveConfig()
    local ok = pcall(function()
        if type(writefile) ~= "function" then return end
        local copy = {}
        for k, v in pairs(CFG) do
            if type(v) ~= "table" then copy[k] = v end
        end
        writefile(CONFIG_PATH, HttpService:JSONEncode(copy))
    end)
    notify(ok and "Da luu cai dat" or "Executor khong ho tro luu file")
end

local function loadConfig()
    local ok = pcall(function()
        if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
        if not isfile(CONFIG_PATH) then return end
        local data = HttpService:JSONDecode(readfile(CONFIG_PATH))
        if type(data) ~= "table" then return end
        for k, v in pairs(data) do
            if CFG[k] ~= nil and type(CFG[k]) ~= "table" then CFG[k] = v end
        end
    end)
    notify(ok and "Da doc cai dat" or "Khong doc duoc file cai dat")
end

--=====================================================================================
-- [21] UI  |  MAO PHAC  (mat do ruc)
--=====================================================================================
local ParentGui = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 10)
if not ParentGui then return end

local UI = { toggles = {}, hidden = false }

local function mkCorner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 6)
    c.Parent = p
    return c
end

local function mkStroke(p, col, th, tr)
    local s = Instance.new("UIStroke")
    s.Color = col or Color3.fromRGB(200, 30, 30)
    s.Thickness = th or 1
    s.Transparency = tr or 0.2
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = p
    return s
end

-- hai mat do ruc, ve bang Frame (khong can upload asset)
local function makeEyes(parent, sizeX, sizeY, pulse)
    local holder = Instance.new("Frame")
    holder.Name = "Eyes"
    holder.BackgroundTransparency = 1
    holder.Size = UDim2.new(0, sizeX, 0, sizeY)
    holder.Parent = parent

    local glows = {}

    local function oneEye(posX, rot)
        local wrap = Instance.new("Frame")
        wrap.BackgroundTransparency = 1
        wrap.Size = UDim2.new(0, sizeX * 0.46, 1, 0)
        wrap.Position = UDim2.new(0, posX, 0, 0)
        wrap.Parent = holder

        -- halo ngoai
        local halo = Instance.new("Frame")
        halo.BackgroundColor3 = Color3.fromRGB(255, 20, 20)
        halo.BackgroundTransparency = 0.72
        halo.Size = UDim2.new(0, sizeY * 1.5, 0, sizeY * 1.5)
        halo.Position = UDim2.new(0.5, -sizeY * 0.75, 0.5, -sizeY * 0.75)
        halo.BorderSizePixel = 0
        halo.Parent = wrap
        mkCorner(halo, 999)
        glows[#glows + 1] = halo

        -- than mat (ellipse nghieng)
        local shape = Instance.new("Frame")
        shape.BackgroundColor3 = Color3.fromRGB(120, 6, 6)
        shape.BorderSizePixel = 0
        shape.Size = UDim2.new(1, 0, 0.62, 0)
        shape.Position = UDim2.new(0, 0, 0.5, -sizeY * 0.31)
        shape.Rotation = rot
        shape.Parent = wrap
        mkCorner(shape, 999)
        local shStroke = mkStroke(shape, Color3.fromRGB(255, 60, 60), 1.4, 0.1)
        glows[#glows + 1] = shStroke

        -- long den
        local inner = Instance.new("Frame")
        inner.BackgroundColor3 = Color3.fromRGB(15, 0, 0)
        inner.BorderSizePixel = 0
        inner.Size = UDim2.new(0.62, 0, 0.5, 0)
        inner.Position = UDim2.new(0.19, 0, 0.25, 0)
        inner.Parent = shape
        mkCorner(inner, 999)

        -- dong tu do
        local iris = Instance.new("Frame")
        iris.BackgroundColor3 = Color3.fromRGB(255, 40, 30)
        iris.BorderSizePixel = 0
        iris.Size = UDim2.new(0.34, 0, 0.72, 0)
        iris.Position = UDim2.new(0.33, 0, 0.14, 0)
        iris.Parent = shape
        mkCorner(iris, 999)
        local grad = Instance.new("UIGradient")
        grad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 230)),
            ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 60, 40)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 0, 0)),
        })
        grad.Parent = iris
        glows[#glows + 1] = iris
    end

    oneEye(sizeX * 0.06, 14)
    oneEye(sizeX * 0.48, -14)

    if pulse then
        task.spawn(function()
            local up = false
            while holder.Parent do
                up = not up
                for _, g in ipairs(glows) do
                    pcall(function()
                        local tween = TweenService:Create(g, TweenInfo.new(1.1, Enum.EasingStyle.Sine), {
                            Transparency = up and 0.15 or 0.55,
                        })
                        tween:Play()
                    end)
                end
                task.wait(1.15)
            end
        end)
    end
    return holder
end

local screen = Instance.new("ScreenGui")
screen.Name = "MaoPhacUI"
screen.ResetOnSpawn = false
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.DisplayOrder = 999
screen.Parent = ParentGui
UI.screen = screen

local win = Instance.new("Frame")
win.Size = UDim2.new(0, 610, 0, 430)
win.Position = UDim2.new(0.5, -305, 0.5, -215)
win.BackgroundColor3 = Color3.fromRGB(11, 8, 10)
win.BorderSizePixel = 0
win.Active = true
win.Parent = screen
mkCorner(win, 10)
local winStroke = mkStroke(win, Color3.fromRGB(170, 20, 20), 1.5, 0.15)

-- [mobile / Arceus] tu dong thu nho theo man hinh (điện thoại 610x430 khong lot)
local WIN_W, WIN_H = 610, 430
local winScale = Instance.new("UIScale")
winScale.Parent = win

local function fitWindow()
    local cam = Workspace.CurrentCamera
    local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
    if vp.X < 50 or vp.Y < 50 then return end
    local s = math.min(1, (vp.X - 18) / WIN_W, (vp.Y - 18) / WIN_H)
    if s < 0.5 then s = 0.5 end
    winScale.Scale = s
    win.Position = UDim2.new(0.5, math.floor(-(WIN_W * s) / 2), 0.5, math.floor(-(WIN_H * s) / 2))
end
fitWindow()

if Workspace.CurrentCamera then
    pcall(function()
        Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitWindow)
    end)
end
pcall(function()
    Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        local cam = Workspace.CurrentCamera
        if cam then
            fitWindow()
            pcall(function()
                cam:GetPropertyChangedSignal("ViewportSize"):Connect(fitWindow)
            end)
        end
    end)
end)

-- nen mo (gradient do)
local bgGrad = Instance.new("UIGradient")
bgGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 10, 12)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 6, 8)),
})
bgGrad.Rotation = 90
bgGrad.Parent = win

-- title bar
local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, 0, 0, 52)
bar.BackgroundColor3 = Color3.fromRGB(17, 10, 11)
bar.BorderSizePixel = 0
bar.Parent = win
mkCorner(bar, 10)

local eyes = makeEyes(bar, 74, 30, true)
eyes.Position = UDim2.new(0, 12, 0, 11)

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Size = UDim2.new(0, 260, 0, 22)
title.Position = UDim2.new(0, 96, 0, 8)
title.Font = Enum.Font.GothamBlack
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 70, 60)
title.Text = "MAO PHAC"
title.Parent = bar
local tg = Instance.new("UIGradient")
tg.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 120, 90)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(230, 20, 20)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 0, 0)),
})
tg.Parent = title

local sub = Instance.new("TextLabel")
sub.BackgroundTransparency = 1
sub.Size = UDim2.new(0, 320, 0, 14)
sub.Position = UDim2.new(0, 97, 0, 29)
sub.Font = Enum.Font.Code
sub.TextSize = 10
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.TextColor3 = Color3.fromRGB(190, 120, 120)
sub.Text = "BLOX FRUITS  |  UPDATE 30  |  KEYLESS"
sub.Parent = bar

local fpsLbl = Instance.new("TextLabel")
fpsLbl.BackgroundTransparency = 1
fpsLbl.Size = UDim2.new(0, 90, 0, 52)
fpsLbl.Position = UDim2.new(1, -148, 0, 0)
fpsLbl.Font = Enum.Font.Code
fpsLbl.TextSize = 11
fpsLbl.TextColor3 = Color3.fromRGB(255, 150, 150)
fpsLbl.TextXAlignment = Enum.TextXAlignment.Right
fpsLbl.Text = "FPS --"
fpsLbl.Parent = bar
UI.fpsLbl = fpsLbl

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -36, 0, 13)
closeBtn.BackgroundColor3 = Color3.fromRGB(60, 12, 12)
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.fromRGB(255, 120, 110)
closeBtn.Text = "X"
closeBtn.Parent = bar
mkCorner(closeBtn, 6)
mkStroke(closeBtn, Color3.fromRGB(200, 40, 40), 1, 0.4)
closeBtn.MouseButton1Click:Connect(function()
    screen.Enabled = false
end)

-- nut mo (mat do)
local btnGui = Instance.new("ScreenGui")
btnGui.Name = "MaoPhacBtn"
btnGui.ResetOnSpawn = false
btnGui.DisplayOrder = 998
btnGui.Parent = ParentGui

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 58, 0, 58)
openBtn.Position = UDim2.new(0, 14, 0, 140)
openBtn.BackgroundColor3 = Color3.fromRGB(20, 6, 8)
openBtn.BorderSizePixel = 0
openBtn.Text = ""
openBtn.Parent = btnGui
mkCorner(openBtn, 29)
mkStroke(openBtn, Color3.fromRGB(220, 30, 30), 1.6, 0.1)
local obEyes = makeEyes(openBtn, 40, 18, true)
obEyes.Position = UDim2.new(0.5, -20, 0.5, -9)
openBtn.MouseButton1Click:Connect(function()
    screen.Enabled = not screen.Enabled
end)

-- drag
local dragging, dragStart, startPos = false, nil, nil
bar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = win.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        local cam = Workspace.CurrentCamera
        local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
        local s = winScale.Scale or 1
        local w, h = WIN_W * s, WIN_H * s
        local x = startPos.X.Scale * vp.X + startPos.X.Offset + d.X
        local y = startPos.Y.Scale * vp.Y + startPos.Y.Offset + d.Y
        -- giu it nhat 1 phan cua so trong man hinh (mobile de bi keo ra ngoai)
        x = math.max(-w + 70, math.min(x, vp.X - 70))
        y = math.max(0, math.min(y, vp.Y - 34))
        win.Position = UDim2.new(0, math.floor(x), 0, math.floor(y))
    end
end)

-- tabs
local TAB_NAMES = { "FARM", "COMBAT", "RAID", "FRUIT", "TELEPORT", "ESP", "VISUAL", "PLAYER", "MISC" }
local pages, tabBtns = {}, {}

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(0, 118, 1, -62)
tabBar.Position = UDim2.new(0, 8, 0, 56)
tabBar.BackgroundTransparency = 1
tabBar.Parent = win
local tl = Instance.new("UIListLayout")
tl.Padding = UDim.new(0, 4)
tl.SortOrder = Enum.SortOrder.LayoutOrder
tl.Parent = tabBar

for i, name in ipairs(TAB_NAMES) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 28)
    b.BackgroundColor3 = Color3.fromRGB(24, 12, 14)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = Color3.fromRGB(200, 150, 150)
    b.Text = name
    b.LayoutOrder = i
    b.Parent = tabBar
    mkCorner(b, 5)
    tabBtns[name] = b

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -142, 1, -64)
    page.Position = UDim2.new(0, 132, 0, 56)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Color3.fromRGB(150, 30, 30)
    page.CanvasSize = UDim2.new(1, 0, 0, 0)
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    page.ElasticBehavior = Enum.ElasticBehavior.Always
    pcall(function() page.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
    page.Visible = (i == 1)
    page.Parent = win
    local pl = Instance.new("UIListLayout")
    pl.Padding = UDim.new(0, 4)
    pl.SortOrder = Enum.SortOrder.LayoutOrder
    pl.Parent = page
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingRight = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 10)
    pad.Parent = page
    pages[name] = page

    b.MouseButton1Click:Connect(function()
        for n2, p2 in pairs(pages) do
            p2.Visible = (n2 == name)
            local on = (n2 == name)
            tabBtns[n2].BackgroundColor3 = on and Color3.fromRGB(120, 16, 18) or Color3.fromRGB(24, 12, 14)
            tabBtns[n2].TextColor3 = on and Color3.fromRGB(255, 200, 190) or Color3.fromRGB(200, 150, 150)
        end
    end)
end

--=====================================================================================
-- [22] WIDGETS
--=====================================================================================
local ORDER = {}
local function nextOrd(page)
    ORDER[page] = (ORDER[page] or 0) + 1
    return ORDER[page]
end

local function bindToggleButton(btn, knob, state)
    btn.BackgroundColor3 = state and Color3.fromRGB(130, 18, 20) or Color3.fromRGB(40, 26, 28)
    knob.Position = state and UDim2.new(1, -20, 0, 3) or UDim2.new(0, 3, 0, 3)
end

local function addSection(page, text)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size = UDim2.new(1, -8, 0, 20)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 10
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextColor3 = Color3.fromRGB(255, 90, 80)
    l.Text = "  " .. string.upper(text)
    l.LayoutOrder = nextOrd(page)
    l.Parent = page
    return l
end

local function addToggle(page, text, key, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 28)
    row.BackgroundColor3 = Color3.fromRGB(18, 12, 14)
    row.BorderSizePixel = 0
    row.LayoutOrder = nextOrd(page)
    row.Parent = page
    mkCorner(row, 5)

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 9, 0, 0)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(235, 225, 225)
    lbl.Text = text
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 38, 0, 18)
    btn.Position = UDim2.new(1, -46, 0.5, -9)
    btn.BackgroundColor3 = Color3.fromRGB(40, 26, 28)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.Parent = row
    mkCorner(btn, 9)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 12, 0, 12)
    knob.Position = UDim2.new(0, 3, 0, 3)
    knob.BackgroundColor3 = Color3.fromRGB(220, 210, 210)
    knob.BorderSizePixel = 0
    knob.Parent = btn
    mkCorner(knob, 6)

    bindToggleButton(btn, knob, CFG[key] == true)

    btn.MouseButton1Click:Connect(function()
        CFG[key] = not CFG[key]
        bindToggleButton(btn, knob, CFG[key])
        if cb then safe(cb, CFG[key]) end
    end)

    UI.toggles[key] = function(v)
        CFG[key] = v
        bindToggleButton(btn, knob, v)
    end
    return row
end

local function addButton(page, text, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, 27)
    b.BackgroundColor3 = Color3.fromRGB(30, 16, 18)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 12
    b.TextColor3 = Color3.fromRGB(255, 175, 165)
    b.Text = text
    b.LayoutOrder = nextOrd(page)
    b.Parent = page
    mkCorner(b, 5)
    mkStroke(b, Color3.fromRGB(120, 30, 30), 1, 0.55)
    b.MouseButton1Click:Connect(function()
        if cb then safe(cb) end
    end)
    return b
end

local function addSlider(page, text, minv, maxv, step, key, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 40)
    row.BackgroundColor3 = Color3.fromRGB(18, 12, 14)
    row.BorderSizePixel = 0
    row.LayoutOrder = nextOrd(page)
    row.Parent = page
    mkCorner(row, 5)

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -70, 0, 18)
    lbl.Position = UDim2.new(0, 9, 0, 2)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(235, 225, 225)
    lbl.Text = text
    lbl.Parent = row

    local val = Instance.new("TextLabel")
    val.BackgroundTransparency = 1
    val.Size = UDim2.new(0, 60, 0, 18)
    val.Position = UDim2.new(1, -68, 0, 2)
    val.Font = Enum.Font.Code
    val.TextSize = 12
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.TextColor3 = Color3.fromRGB(255, 120, 110)
    val.Text = tostring(CFG[key])
    val.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -18, 0, 5)
    track.Position = UDim2.new(0, 9, 0, 26)
    track.BackgroundColor3 = Color3.fromRGB(50, 26, 28)
    track.BorderSizePixel = 0
    track.Parent = row
    mkCorner(track, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(200, 30, 30)
    fill.BorderSizePixel = 0
    fill.Parent = track
    mkCorner(fill, 3)

    local function paint(v)
        local pct = (v - minv) / math.max(0.0001, (maxv - minv))
        fill.Size = UDim2.new(math.clamp(pct, 0, 1), 0, 1, 0)
        val.Text = tostring(v)
    end
    paint(tonumber(CFG[key]) or minv)

    local function setFromX(x)
        local abs = track.AbsolutePosition.X
        local w = track.AbsoluteSize.X
        local pct = math.clamp((x - abs) / math.max(1, w), 0, 1)
        local v = round(minv + (maxv - minv) * pct, step)
        CFG[key] = v
        paint(v)
        if cb then safe(cb, v) end
    end

    local dragging2 = false
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging2 = true
            setFromX(input.Position.X)
        end
    end)
    hook(UserInputService.InputChanged:Connect(function(input)
        if dragging2 and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end))
    hook(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging2 = false
        end
    end))
    return row
end

local function addTextbox(page, text, default, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 30)
    row.BackgroundColor3 = Color3.fromRGB(18, 12, 14)
    row.BorderSizePixel = 0
    row.LayoutOrder = nextOrd(page)
    row.Parent = page
    mkCorner(row, 5)

    local tb = Instance.new("TextBox")
    tb.Size = UDim2.new(1, -12, 0, 22)
    tb.Position = UDim2.new(0, 6, 0, 4)
    tb.BackgroundTransparency = 1
    tb.Font = Enum.Font.Gotham
    tb.TextSize = 12
    tb.TextXAlignment = Enum.TextXAlignment.Left
    tb.PlaceholderText = text
    tb.Text = default or ""
    tb.TextColor3 = Color3.fromRGB(240, 230, 230)
    tb.PlaceholderColor3 = Color3.fromRGB(150, 120, 120)
    tb.ClearTextOnFocus = false
    tb.Parent = row
    tb.FocusLost:Connect(function()
        if cb then safe(cb, tb.Text) end
    end)
    return tb
end

local function addSelect(page, text, options, key, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -8, 0, 30)
    row.BackgroundColor3 = Color3.fromRGB(18, 12, 14)
    row.BorderSizePixel = 0
    row.LayoutOrder = nextOrd(page)
    row.Parent = page
    mkCorner(row, 5)

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0.5, -10, 1, 0)
    lbl.Position = UDim2.new(0, 9, 0, 0)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = Color3.fromRGB(235, 225, 225)
    lbl.Text = text
    lbl.Parent = row

    local val = Instance.new("TextButton")
    val.Size = UDim2.new(0.5, -12, 0, 20)
    val.Position = UDim2.new(0.5, 4, 0, 5)
    val.BackgroundColor3 = Color3.fromRGB(44, 20, 22)
    val.BorderSizePixel = 0
    val.Font = Enum.Font.GothamMedium
    val.TextSize = 11
    val.TextColor3 = Color3.fromRGB(255, 160, 150)
    val.Text = tostring(CFG[key])
    val.Parent = row
    mkCorner(val, 4)

    local idx = 1
    for i, o in ipairs(options) do
        if tostring(o) == tostring(CFG[key]) then idx = i end
    end

    val.MouseButton1Click:Connect(function()
        idx = idx + 1
        if idx > #options then idx = 1 end
        CFG[key] = options[idx]
        val.Text = tostring(options[idx])
        if cb then safe(cb, options[idx]) end
    end)
    return row
end

local function addLabel(page, text, color)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size = UDim2.new(1, -8, 0, 18)
    l.Font = Enum.Font.Code
    l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextWrapped = true
    l.TextColor3 = color or Color3.fromRGB(170, 140, 140)
    l.Text = "  " .. text
    l.LayoutOrder = nextOrd(page)
    l.Parent = page
    return l
end

--=====================================================================================
-- [23] NOI DUNG CAC TAB
--=====================================================================================
local P = pages

-- FARM
addSection(P.FARM, "Tự động farm")
addToggle(P.FARM, "Auto Farm Level", "AutoFarm", function(v)
    notify(v and "Auto Farm: BẬT" or "Auto Farm: TẮT")
end)
addToggle(P.FARM, "Auto Quest (nhận quest)", "AutoQuest")
addSelect(P.FARM, "Kiểu farm", { "Quest", "Mob" }, "FarmMode")
addTextbox(P.FARM, "Tên mob (trống = mọi mob)", "", function(t) CFG.MobFilter = t end)
addSlider(P.FARM, "Bán kính farm", 10, 500, 5, "FarmRange")
addSlider(P.FARM, "Độ trễ đánh (giây)", 0.02, 1, 0.02, "AttackDelay")
addToggle(P.FARM, "Auto Chest", "AutoChest")
addToggle(P.FARM, "Auto Fruit", "AutoFruit")
addToggle(P.FARM, "Nhặt xong cất vào kho", "AutoStoreFruit")
addToggle(P.FARM, "Auto Buso (Haki vũ trang)", "AutoBuso")
addToggle(P.FARM, "Auto Ken (Haki quan sát)", "AutoKen")
addSection(P.FARM, "Cộng điểm")
addSelect(P.FARM, "Cộng vào", { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, "StatName")
addToggle(P.FARM, "Tự cộng điểm", "AutoStat")
addSection(P.FARM, "Quest")
addButton(P.FARM, "Nhận quest ngay", function()
    if acceptQuest() then notify("Đã xử lý NPC quest") else notify("Không tìm thấy NPC quest") end
end)
addButton(P.FARM, "Huỷ quest", function()
    abandonQuest()
    notify("Đã huỷ quest")
end)
addButton(P.FARM, "Trả quest ngay", function()
    completeQuest()
    notify("Đã trả quest")
end)

-- COMBAT
addSection(P.COMBAT, "Đánh")
addToggle(P.COMBAT, "Kill Aura (toàn map)", "KillAura")
addToggle(P.COMBAT, "Auto Attack (mob gần)", "AutoAttack")
addToggle(P.COMBAT, "Auto Skill Z X C V F", "AutoSkill")
addSlider(P.COMBAT, "Độ trễ skill (giây)", 0.1, 2, 0.05, "SkillDelay")
addToggle(P.COMBAT, "Bring Mobs (kéo 6 con)", "BringMobs")
addSelect(P.COMBAT, "Ép vũ khí", { "Sword", "Gun", "Melee", "Fruit" }, "EquipKind", function(v)
    equipTool(v)
end)
addToggle(P.COMBAT, "Auto Fishing", "AutoFish")
addSection(P.COMBAT, "Boss")
addToggle(P.COMBAT, "Auto Boss (farm boss)", "AutoBoss")
addTextbox(P.COMBAT, "Tên boss muốn farm (vd rip_indra)", "", function(t) CFG.BossFilter = t end)
addSlider(P.COMBAT, "Độ trễ đánh boss", 0.05, 1, 0.05, "BossDelay")
addSection(P.COMBAT, "Hành động")
addButton(P.COMBAT, "Đánh 1 lần", function()
    attack()
    notify("Đã đánh")
end)
addButton(P.COMBAT, "Kéo mob gần nhất", function()
    local m = pickEnemy(CFG.MobFilter, 1e9)
    if m then
        tpToPart(m, 6)
        notify("Đã kéo: " .. m.Name)
    else
        notify("Không thấy mob")
    end
end)
addButton(P.COMBAT, "Kill Aura 1 lần (quét toàn map)", function()
    local n = 0
    for _, m in ipairs(getEnemies()) do
        if isAlive(m) then
            tpToPart(m, 5)
            attack()
            n = n + 1
            if n >= 8 then break end
        end
    end
    notify("Đã đánh " .. n .. " mob")
end)
addButton(P.COMBAT, "TP boss gần nhất", function()
    local b = nearestBoss(1e9)
    if b then
        tpToPart(b, 6)
        notify("TP boss: " .. b.Name)
    else
        notify("Không thấy boss")
    end
end)

-- RAID
addSection(P.RAID, "Raid")
addToggle(P.RAID, "Auto Raid (đánh trong raid)", "AutoRaid")
addSlider(P.RAID, "Độ trễ đánh raid", 0.1, 2, 0.1, "RaidKillDelay")
addButton(P.RAID, "Mua chip raid", function()
    raidBuyChip()
    notify("Đã thử mua chip raid")
end)
addButton(P.RAID, "Bắt đầu raid", function()
    raidStart()
    notify("Đã thử bắt đầu raid")
end)
addButton(P.RAID, "Vào Factory / Pirate raid", function()
    local p = nearestPrompt("factory", 1e9) or nearestPrompt("pirate", 1e9) or nearestPrompt("enter", 1e9)
    if p then
        tpToPart(p.Parent, 4)
        task.wait(0.2)
        firePrompt(p)
        notify("Đã vào: " .. tostring(p.ObjectText))
    else
        notify("Không thấy chỗ vào")
    end
end)
addSection(P.RAID, "Race V4")
addButton(P.RAID, "TP + bấm NPC race gần nhất", function()
    local p = nearestPrompt("race", 1e9) or nearestPrompt("trial", 1e9)
    if p then
        tpToPart(p.Parent, 4)
        task.wait(0.2)
        firePrompt(p)
        notify("Đã bấm NPC race")
    else
        notify("Không thấy NPC race")
    end
end)
addButton(P.RAID, "Bấm hết prompt gần đây (trial)", function()
    local n = 0
    for _, pr in ipairs(allPrompts()) do
        if distTo(pr.Parent) < 80 then
            firePrompt(pr)
            n = n + 1
        end
    end
    notify("Đã bấm " .. n .. " prompt")
end)
addToggle(P.RAID, "Auto Trial (bấm liên tục)", "AutoTrial")
addButton(P.RAID, "Mua race", function()
    buyRace()
    notify("Đã thử mua race")
end)

-- FRUIT
addSection(P.FRUIT, "Fruit dealer")
addButton(P.FRUIT, "Xem shop đang bán gì", function()
    local stock = dealerStock()
    if type(stock) ~= "table" then
        notify("Không đọc được shop (thử lại khi đứng gần dealer)")
        return
    end
    local names = {}
    for _, it in pairs(stock) do
        local nm = type(it) == "table" and (it.Name or it[1]) or tostring(it)
        if nm then names[#names + 1] = tostring(nm) end
    end
    notify("Shop: " .. (#names > 0 and table.concat(names, ", ") or "trống"))
end)
addTextbox(P.FRUIT, "Tên fruit muốn săn (vd Leopard)", "", function(t)
    local v = lower(t)
    if v ~= "" then
        CFG.FruitWant[v] = true
        notify("Đã thêm: " .. t)
    end
end)
addToggle(P.FRUIT, "Fruit Sniper (báo khi có)", "FruitSniper")
addToggle(P.FRUIT, "Tự mua khi có", "FruitAutoBuy")
addButton(P.FRUIT, "Xoá danh sách fruit chờ", function()
    CFG.FruitWant = {}
    notify("Đã xoá danh sách")
end)
addButton(P.FRUIT, "Cất hết fruit trong túi vào kho", function()
    local bp = LP:FindFirstChildOfClass("Backpack")
    local n = 0
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                storeFruit(t.Name)
                n = n + 1
            end
        end
    end
    notify("Đã cất " .. n .. " vật phẩm")
end)
addSection(P.FRUIT, "Mua Haki")
addButton(P.FRUIT, "Mua Buso", function() buyHaki("Buso") notify("Đã thử mua Buso") end)
addButton(P.FRUIT, "Mua Ken", function() buyHaki("Ken") notify("Đã thử mua Ken") end)
addButton(P.FRUIT, "Mua Geppo", function() buyHaki("Geppo") notify("Đã thử mua Geppo") end)
addButton(P.FRUIT, "Mua Soru", function() buyHaki("Soru") notify("Đã thử mua Soru") end)
addTextbox(P.FRUIT, "Mua đồ theo tên NPC (vd sword)", "", function(t)
    if t and t ~= "" then
        if buyByKeyword(t) then notify("Đã bấm NPC: " .. t) else notify("Không thấy NPC " .. t) end
    end
end)

-- TELEPORT
addSection(P.TELEPORT, "Waypoint")
local waypoint = nil
addButton(P.TELEPORT, "Lưu vị trí hiện tại", function()
    waypoint = myPos()
    notify("Đã lưu waypoint")
end)
addButton(P.TELEPORT, "Về waypoint", function()
    if waypoint then tpTo(waypoint) notify("Đã về waypoint") else notify("Chưa lưu waypoint") end
end)
addSection(P.TELEPORT, "TP nhanh")
addButton(P.TELEPORT, "TP mob gần nhất", function()
    local m = pickEnemy(CFG.MobFilter, 1e9)
    if m then tpToPart(m, 5) notify("TP: " .. m.Name) else notify("Không thấy mob") end
end)
addButton(P.TELEPORT, "TP NPC quest gần nhất", function()
    local npc = findQuestGiver()
    if npc then tpToPart(npc, 3) notify("TP quest NPC: " .. npc.Name) else notify("Không thấy NPC quest") end
end)
addButton(P.TELEPORT, "TP chest gần nhất", function()
    local l = findChests(1e9)
    if #l > 0 then tpToPart(l[1].obj, 0) notify("Đã TP chest") else notify("Không thấy chest") end
end)
addButton(P.TELEPORT, "TP fruit gần nhất", function()
    local l = findFruits(1e9)
    if #l > 0 then tpToPart(l[1].obj, 0) notify("Đã TP fruit: " .. l[1].obj.Name) else notify("Không thấy fruit") end
end)
addSection(P.TELEPORT, "TP player / vật thể")
addTextbox(P.TELEPORT, "Tên player", "", function(t)
    local pl = Players:FindFirstChild(t)
    if pl and pl.Character then
        tpToPart(pl.Character, 4)
        notify("Đã TP tới " .. pl.Name)
    else
        notify("Không thấy player đó")
    end
end)
addTextbox(P.TELEPORT, "Tên vật thể trong map", "", function(t)
    if t and t ~= "" then
        if tpToName(t) then notify("Đã TP tới " .. t) else notify("Không thấy " .. t) end
    end
end)
addSection(P.TELEPORT, "Đảo - Biển 1")
local SEA1 = { "Windmill", "Marine Ford", "Middle Town", "Jungle", "Pirate Village", "Desert",
    "Frozen Village", "Marine Fortress", "Skylands", "Prison", "Colosseum", "Magma Village",
    "Underwater City", "Fountain City" }
local SEA2 = { "Kingdom of Rose", "Cursed Ship", "Ice Castle", "Forgotten Island", "Factory",
    "Green Zone", "Graveyard", "Snow Mountain", "Hot and Cold", "Haunted Castle", "Dark Arena" }
local SEA3 = { "Port Town", "Hydra Island", "Great Tree", "Castle on the Sea", "Haunted Ship",
    "Pirate Port", "Floating Turtle" }

local function addIslandButtons(page, list)
    for _, isl in ipairs(list) do
        addButton(page, isl, function()
            if tpIsland(isl) then
                notify("Đã TP: " .. isl)
            else
                notify("Không thấy đảo " .. isl .. " (chưa mở hoặc tên khác)")
            end
        end)
    end
end
addIslandButtons(P.TELEPORT, SEA1)
addSection(P.TELEPORT, "Đảo - Biển 2")
addIslandButtons(P.TELEPORT, SEA2)
addSection(P.TELEPORT, "Đảo - Biển 3")
addIslandButtons(P.TELEPORT, SEA3)

-- ESP
addSection(P.ESP, "ESP")
addToggle(P.ESP, "ESP Player", "ESPPlayers")
addToggle(P.ESP, "ESP Enemy", "ESPEnemies")
addToggle(P.ESP, "ESP Boss", "ESPBoss")
addToggle(P.ESP, "ESP Fruit", "ESPFruit")
addToggle(P.ESP, "ESP Chest", "ESPChest")
addToggle(P.ESP, "Đường kẻ (tracer)", "ESPTracer")
addToggle(P.ESP, "Hiện máu", "ESPShowHP")
addSlider(P.ESP, "Khoảng cách ESP", 100, 3000, 50, "ESPMaxDist")
addButton(P.ESP, "Xoá ESP", function()
    espClear()
    notify("Đã xoá ESP")
end)

-- VISUAL
addSection(P.VISUAL, "Ánh sáng")
addToggle(P.VISUAL, "Fullbright", "FullBright", function(v) setFullBright(v) end)
addToggle(P.VISUAL, "No Fog", "NoFog", function(v) setNoFog(v) end)
addToggle(P.VISUAL, "FPS Boost (hạ đồ hoạ)", "FPSBoost", function(v) setFPSBoost(v) end)
local particleConn = nil
addToggle(P.VISUAL, "Xoá hiệu ứng / particle", "NoParticle", function(v)
    if v then
        local n = clearParticles()
        notify("Đã tắt " .. n .. " hiệu ứng")
        if not particleConn then
            particleConn = hook(Workspace.DescendantAdded:Connect(function(d)
                if not CFG.NoParticle then return end
                if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Highlight") then
                    pcall(function() d.Enabled = false end)
                end
            end))
        end
    end
end)
addToggle(P.VISUAL, "Zoom xa tối đa", "MaxZoom", function(v) setMaxZoom(v) end)
addButton(P.VISUAL, "Xoá particle ngay", function()
    local n = clearParticles()
    notify("Đã tắt " .. n .. " hiệu ứng")
end)

-- PLAYER
addSection(P.PLAYER, "Di chuyển")
addSlider(P.PLAYER, "Speed", 16, 500, 1, "Speed", function(v) applySpeed() end)
addToggle(P.PLAYER, "Bật Speed", "SpeedOn", function() applySpeed() end)
addSlider(P.PLAYER, "Jump", 50, 500, 1, "Jump", function() applyJump() end)
addToggle(P.PLAYER, "Bật Jump", "JumpOn", function() applyJump() end)
addToggle(P.PLAYER, "Infinite Jump", "InfiniteJump")
addToggle(P.PLAYER, "Noclip", "Noclip")
addToggle(P.PLAYER, "Fly (WASD + Space)", "Fly", function(v)
    if v then startFly() else stopFly() end
end)
addSlider(P.PLAYER, "Tốc độ Fly", 20, 400, 5, "FlySpeed")
addToggle(P.PLAYER, "Auto Geppo / Soru (bay bằng skill)", "AutoGeppo")
addSection(P.PLAYER, "Chống lỗi")
addToggle(P.PLAYER, "Anti AFK", "AntiAFK")
addToggle(P.PLAYER, "Anti Fling", "AntiFling")
addToggle(P.PLAYER, "Anti Ragdoll (không nằm)", "AntiRagdoll", function(v)
    local h = hum()
    if v and h then patchHumanoid(h) end
end)
addToggle(P.PLAYER, "Anti Void (rơi map)", "AntiVoid")

-- MISC
addSection(P.MISC, "Server")
addButton(P.MISC, "Server hop", function() serverHop(CFG.ServerHopRegion) end)
addButton(P.MISC, "Rejoin", function() rejoin() end)
addToggle(P.MISC, "Auto Rejoin khi bị kick", "AutoRejoin")
addTextbox(P.MISC, "Region (sg, us, eu...)", "", function(t) CFG.ServerHopRegion = t end)
addSection(P.MISC, "Giao diện")
addToggle(P.MISC, "Hiện HUD (FPS/Ping)", "ShowHUD")
addButton(P.MISC, "Ẩn / hiện menu (RightShift)", function()
    screen.Enabled = not screen.Enabled
end)
addSection(P.MISC, "Cài đặt")
addButton(P.MISC, "Lưu cài đặt", function() saveConfig() end)
addButton(P.MISC, "Đọc cài đặt", function() loadConfig() end)
addButton(P.MISC, "Status (in ra console)", function()
    notify("Mobs: " .. #getEnemies() .. " | Chest: " .. #findChests(2000) .. " | Level: " .. getLevel())
end)
addButton(P.MISC, "UNLOAD (tắt hết)", function()
    if getgenv().MaoPhac and getgenv().MaoPhac.unload then
        getgenv().MaoPhac.unload()
    end
end)
addLabel(P.MISC, "Mao Phac v3.2 | client side | keyless | mobile-ready")

--=====================================================================================
-- [24] KEYBIND
--=====================================================================================
hook(UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        screen.Enabled = not screen.Enabled
    elseif input.KeyCode == Enum.KeyCode.Z then
        if UserInputService:GetFocusedTextBox() == nil then
            screen.Enabled = not screen.Enabled
        end
    end
end))

hook(UserInputService.JumpRequest:Connect(function()
    if CFG.InfiniteJump then
        local h = hum()
        if h then
            pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end)
        end
    end
end))

--=====================================================================================
-- [25] VONG LAP CHINH
--=====================================================================================
local tLast = { chest = 0, fruit = 0, bring = 0, sniper = 0, stat = 0, trial = 0, haki = 0, factory = 0, fish = 0, esp = 0 }

local function mainStep(dt)
    if not RUN then return end
    local now = os.clock()

    if CFG.AutoFarm then farmStep() end
    if CFG.AutoQuest and not CFG.AutoFarm then
        if not questVisible() and now - lastQuestTry > 5 then
            lastQuestTry = now
            acceptQuest()
        end
    end

    if CFG.KillAura then
        local m = pickEnemy(CFG.MobFilter, 1e9)
        if m then
            if distTo(m) > 12 then tpToPart(m, 5) end
            if now - lastAttack >= (tonumber(CFG.AttackDelay) or 0.1) then
                lastAttack = now
                attack()
            end
        end
    elseif CFG.AutoAttack then
        local m = pickEnemy(CFG.MobFilter, CFG.FarmRange)
        if m then
            attack()
        end
    end

    if CFG.BringMobs and now - tLast.bring > 1.2 then
        tLast.bring = now
        local n = 0
        for _, m in ipairs(getEnemies()) do
            if n >= 6 then break end
            tpToPart(m, 4)
            n = n + 1
        end
    end

    if CFG.AutoChest and now - tLast.chest > 0.6 then
        tLast.chest = now
        chestStep()
    end

    if CFG.AutoFruit and now - tLast.fruit > 0.8 then
        tLast.fruit = now
        fruitStep()
    end

    if (CFG.AutoBuso or CFG.AutoKen) and now - tLast.haki > 0.5 then
        tLast.haki = now
        hakiStep()
    end

    if CFG.AutoSkill then skillStep() end

    if CFG.AutoFish and now - tLast.fish > 1 then
        tLast.fish = now
        autoFishStep()
    end

    if CFG.AutoRaid then raidStep() end
    if CFG.AutoBoss then bossStep() end
    if CFG.AutoGeppo and now - (tLast.geppo or 0) > (tonumber(CFG.GeppoDelay) or 0.6) then
        tLast.geppo = now
        geppoStep()
    end
    if CFG.AutoTrial and now - tLast.trial > 0.25 then
        tLast.trial = now
        raceTrialStep()
    end

    if CFG.AutoStat and now - tLast.stat > 1 then
        tLast.stat = now
        autoStatStep()
    end

    if CFG.FruitSniper and now - tLast.sniper > 5 then
        tLast.sniper = now
        fruitSniperStep()
    end



    -- player
    applySpeed()
    applyJump()
    noclipStep()
    if CFG.Fly then flyStep() else if FLY.on then stopFly() end end
    antiFlingStep()
    antiRagdollStep()
    antiVoidStep()

    if now - (tLast.esp or 0) > 0.18 then
        tLast.esp = now
        espLoop()
    end

    hudStep(dt)
    if UI.fpsLbl and UI.fpsLbl.Parent then
        UI.fpsLbl.Text = string.format("FPS %d\n%d ms", fpsVal, pingVal)
    end
end

hook(RunService.Heartbeat:Connect(function(dt)
    local ok, err = pcall(mainStep, dt)
    if not ok then
        -- khong spam log
    end
end))

hook(LP.CharacterAdded:Connect(function(c)
    task.wait(1)
    if CFG.AntiRagdoll then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then patchHumanoid(h) end
    end
    if CFG.Fly then startFly() end
end))

--=====================================================================================
-- [26] API
--=====================================================================================
getgenv().MaoPhac = getgenv().MaoPhac or {}
local API = getgenv().MaoPhac

API.cfg = CFG
API.version = "3.2"
API.toggle = function(name, v)
    if CFG[name] == nil then return end
    CFG[name] = v
    local f = UI.toggles[name]
    if f then safe(f, v) end
end
API.status = function()
    print("[MaoPhac] v3.2 | level=" .. tostring(getLevel())
        .. " mobs=" .. tostring(#getEnemies())
        .. " chest=" .. tostring(#findChests(2000))
        .. " fruit=" .. tostring(#findFruits(3000))
        .. " remotes=" .. tostring(commF() ~= nil))
end
API.tp = function(pos) return tpTo(pos) end
API.tpIsland = function(name) return tpIsland(name) end
API.tpName = function(name) return tpToName(name) end
API.notify = notify
API.save = saveConfig
API.load = loadConfig
API.unload = function()
    RUN = false
    stopFly()
    espClear()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    conns = {}
    pcall(function() screen:Destroy() end)
    pcall(function() btnGui:Destroy() end)
    pcall(function() if HUD.gui then HUD.gui:Destroy() end end)
    pcall(function() if ESP_HOLDER then ESP_HOLDER:Destroy() end end)
    notify("Da tat Mao Phac")
end

--=====================================================================================
-- [27] BOOT
--=====================================================================================
buildHUD()
setupAntiAFK()
setupAutoRejoin()
if CFG.AntiRagdoll then
    local h = hum()
    if h then patchHumanoid(h) end
end

notify("Mao Phac v3.2 đã chạy | bấm nút mắt đỏ hoặc RightShift để mở menu")
print("[MaoPhac] loaded. getgenv().MaoPhac.status() de xem trang thai.")
