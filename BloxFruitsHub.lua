--[[ Blox Fruits Hub - single-file build (auto-generated). Do not edit. ]]
-- VERSION: 1.0.0
getgenv().BFHub = getgenv().BFHub or {}
local function _load(src) loadstring(src)() end

_load([==[
--[[ ============================================================
    KIDLORDHUB — CORE
    Shared services, helpers, data, settings, UI framework.
    This file defines getgenv().BFHub and must load before modules.
   ============================================================ ]]

getgenv().BFHub = getgenv().BFHub or {}
local Hub = getgenv().BFHub

-- ===================== RELOAD / CLEANUP GUARD =====================
-- Every previous load bumps a generation counter and sets the old token's
-- `Unloaded` flag. Loops capture the token and bail out when it no longer
-- matches. Connections are tracked so we can disconnect them on reload.
-- Without this, re-running the hub stacked RenderStepped/heartbeat loops and
-- eventually froze the client.
Hub._gen = (Hub._gen or 0) + 1
local MY_GEN = Hub._gen

if Hub._cleanup then
    pcall(Hub._cleanup)
end

Hub._connections = {}
Hub._cleanup = function()
    for _, conn in ipairs(Hub._connections or {}) do
        pcall(function() conn:Disconnect() end)
    end
    Hub._connections = {}
    if Hub.UI and Hub.UI.ScreenGui then
        pcall(function() Hub.UI.ScreenGui:Destroy() end)
    end
end

-- Track a connection for cleanup.
function Hub.track(conn)
    if conn then
        table.insert(Hub._connections, conn)
    end
    return conn
end

-- True while this generation is still the active one (used by long loops).
-- IMPORTANT: callers must capture the generation they were created under and
-- pass it in. Hub.alive() with no argument reflects the CURRENT hub, which is
-- wrong for a stale loop (that was a bug: old loops kept running after reload).
function Hub.alive(gen)
    return (gen or Hub._gen) == Hub._gen
end

-- Snapshot the current generation. Each module captures this once at load.
function Hub.generation()
    return MY_GEN
end

-- Shared spawn wrapper: stops the loop once a newer load replaces us.
function Hub.loop(fn)
    task.spawn(function()
        local function step()
            if not Hub.alive() then return false end
            return true
        end
        fn(step)
    end)
end

-- ===================== SERVICES =====================
local Players            = game:GetService("Players")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local Workspace          = game:GetService("Workspace")
local TweenService       = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser        = game:GetService("VirtualUser")
local RunService         = game:GetService("RunService")
local StarterGui         = game:GetService("StarterGui")
local HttpService        = game:GetService("HttpService")
local CoreGui            = game:GetService("CoreGui")
local UserInputService   = game:GetService("UserInputService")

Hub.Services = {
    Players = Players, ReplicatedStorage = ReplicatedStorage, Workspace = Workspace,
    TweenService = TweenService, VirtualInputManager = VirtualInputManager,
    VirtualUser = VirtualUser, RunService = RunService, StarterGui = StarterGui,
    HttpService = HttpService, UserInputService = UserInputService,
}

local Player = Players.LocalPlayer
Hub.Player = Player

local CommF = nil
pcall(function() CommF = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_") end)

-- ===================== SETTINGS =====================
getgenv().Settings = getgenv().Settings or {}
Hub.Settings = getgenv().Settings
local Settings = Hub.Settings

-- ===================== HELPERS =====================

function Hub.Invoke(remote, ...)
    if not CommF then
        pcall(function()
            CommF = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
        end)
        if not CommF then return nil end
    end
    local args = { ... }
    local ok, res = pcall(function()
        return CommF:InvokeServer(remote, table.unpack(args))
    end)
    if ok then return res end
    return nil
end

function Hub.Notify(title, text, duration)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title or "KidlordHub", Text = text or "", Duration = duration or 4,
        })
    end)
end

function Hub.getCharacter()
    return Player and Player.Character
end

function Hub.getHRP()
    local char = Hub.getCharacter()
    return char and char:FindFirstChild("HumanoidRootPart") or nil
end

function Hub.getData()
    return Player and Player:FindFirstChild("Data") or nil
end

function Hub.getLevel()
    local data = Hub.getData()
    local lvl = data and data:FindFirstChild("Level")
    return lvl and lvl.Value or 0
end

function Hub.getPoints()
    local data = Hub.getData()
    local pts = data and data:FindFirstChild("Points")
    return pts and pts.Value or 0
end

function Hub.getFragments()
    local data = Hub.getData()
    local f = data and data:FindFirstChild("Fragments")
    return f and f.Value or 0
end

function Hub.getBeli()
    local data = Hub.getData()
    local b = data and data:FindFirstChild("Beli")
    return b and b.Value or 0
end

function Hub.getRaceName()
    local data = Hub.getData()
    local r = data and data:FindFirstChild("Race")
    return r and r.Value or "Unknown"
end

function Hub.getStatLevel(stat)
    -- stat: "Melee","Defense","Sword","Gun","Demon Fruit"
    local data = Hub.getData()
    local stats = data and data:FindFirstChild("Stats")
    local s = stats and stats:FindFirstChild(stat)
    local lvl = s and s:FindFirstChild("Level")
    return lvl and lvl.Value or 0
end

-- Mastery of a moveset (Melee / Blox Fruit / Sword / Gun) — read generically
function Hub.getMastery(kind)
    local data = Hub.getData()
    if not data then return 0 end
    for _, root in ipairs({ "Mastery", "Movesets", "Stats" }) do
        local r = data:FindFirstChild(root)
        if r then
            local k = r:FindFirstChild(kind)
            if k then
                local m = k:FindFirstChild("Mastery") or k:FindFirstChild("Exp") or k:FindFirstChild("Level")
                if m and m.Value then return m.Value end
            end
        end
    end
    return 0
end

function Hub.TP(cframe)
    local hrp = Hub.getHRP()
    if hrp then hrp.CFrame = cframe end
end

function Hub.TweenTo(cframe)
    local hrp = Hub.getHRP()
    if not hrp then return end
    local dist = (hrp.Position - cframe.Position).Magnitude
    local speed = math.clamp(dist / 250, 120, 400)
    local tween = TweenService:Create(hrp, TweenInfo.new(dist / speed, Enum.EasingStyle.Linear), { CFrame = cframe })
    tween:Play()
    tween.Completed:Wait()
end

function Hub.Click()
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
        task.wait(0.08)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
    end)
end

function Hub.pressKey(key, hold)
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode[key], false, game)
        task.wait(hold or 0.05)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode[key], false, game)
    end)
end

function Hub.normalizeMonsterName(name)
    name = name:gsub("^The%s+", "")
    name = name:gsub("%s%[Lv%.%s%d+%]$", "")
    name = name:gsub("%s%[Boss%]$", "")
    return name
end

local function getEnemiesFolder()
    return Workspace:FindFirstChild("Enemies") or Workspace:FindFirstChild("Enemy")
end

function Hub.getAllEnemies()
    local folder = getEnemiesFolder()
    if not folder then return {} end
    return folder:GetChildren()
end

function Hub.nearestEnemy(monsterName)
    local hrp = Hub.getHRP()
    if not hrp then return nil end
    local best, bestDist = nil, math.huge
    for _, enemy in ipairs(Hub.getAllEnemies()) do
        local hum = enemy:FindFirstChild("Humanoid")
        local ehrp = enemy:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and ehrp then
            local matches = true
            if monsterName then
                matches = Hub.normalizeMonsterName(enemy.Name) == Hub.normalizeMonsterName(monsterName)
            end
            if matches then
                local dist = (ehrp.Position - hrp.Position).Magnitude
                if dist < bestDist then best, bestDist = enemy, dist end
            end
        end
    end
    return best
end

function Hub.findEnemy(names)
    if type(names) == "string" then names = { names } end
    for _, enemy in ipairs(Hub.getAllEnemies()) do
        local hum = enemy:FindFirstChild("Humanoid")
        if hum and hum.Health > 0 then
            for _, n in ipairs(names) do
                if Hub.normalizeMonsterName(enemy.Name) == Hub.normalizeMonsterName(n) then
                    return enemy
                end
            end
        end
    end
    return nil
end

-- Read material / item count via ItemReplicationService
function Hub.getMaterialCount(name)
    local ok, items = pcall(function()
        local IRS = require(ReplicatedStorage:WaitForChild("ItemReplicationService"))
        local KEYS = require(ReplicatedStorage.ItemReplicationService:WaitForChild("KEYS"))
        return IRS:GetItems(KEYS.QUANTITY)
    end)
    if ok and items then
        for _, v in pairs(items) do
            if type(v) == "table" and v.Name == name then
                return v.Count or 0
            end
        end
    end
    return 0
end

-- Detect race version V1..V4
function Hub.getRaceVersion()
    local char = Hub.getCharacter()
    if char and char:FindFirstChild("RaceTransformed") then return 4 end
    if Hub.Invoke("Wenlocktoad", "1") == -2 then return 3 end
    if Hub.Invoke("Alchemist", "1") == -2 then return 2 end
    return 1
end

function Hub.webhook(url, title, desc, color)
    if not url or url == "" then return end
    pcall(function()
        local payload = HttpService:JSONEncode({
            embeds = { { title = title, description = desc, color = color or 0x00ff00 } }
        })
        local req = nil
        if syn and syn.request then req = syn.request
        elseif http_request then req = http_request
        elseif request then req = request end
        if req then
            req({ Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" }, Body = payload })
        end
    end)
end

-- ===================== DATA =====================

Hub.Data = {}

-- Full quest progression (current rebalanced game)
Hub.Data.Quests = {
    ForgottenQuest        = { {1425,"Sea Soldier",{"Sea Soldier",8}}, {1450,"Water Fighter",{"Water Fighter",8}}, {1475,"Tide Keeper",{"Tide Keeper",1}} },
    HauntedQuest2         = { {2025,"Demonic Soul",{"Demonic Soul",8}}, {2050,"Posessed Mummy",{"Posessed Mummy",8}} },
    SkyQuest              = { {150,"Sky Bandit",{"Sky Bandit",7}}, {175,"Dark Master",{"Dark Master",8}} },
    ImpelQuest            = { {220,"Warden",{"Warden",1}}, {230,"Chief Warden",{"Chief Warden",1}}, {240,"Swan",{"Swan",1}} },
    TikiQuest2            = { {2500,"Sun-kissed Warrior",{"Sun-kissed Warrior",8}}, {2525,"Isle Champion",{"Isle Champion",8}} },
    Area1Quest            = { {700,"Raider",{"Raider",8}}, {725,"Mercenary",{"Mercenary",8}}, {750,"Diamond",{"Diamond",1}} },
    DeepForestIsland3     = { {1775,"Fishman Raider",{"Fishman Raider",8}}, {1800,"Fishman Captain",{"Fishman Captain",8}} },
    CandyQuest1           = { {2400,"Candy Pirate",{"Candy Pirate",8}}, {2425,"Snow Demon",{"Snow Demon",8}} },
    FireSideQuest         = { {1175,"Magma Ninja",{"Magma Ninja",8}}, {1200,"Lava Pirate",{"Lava Pirate",8}} },
    JungleQuest           = { {10,"Monkeys",{"Monkey",6}}, {15,"Gorillas",{"Gorilla",8}}, {20,"Gorilla King",{"The Gorilla King",1}} },
    FountainQuest         = { {625,"Galley Pirate",{"Galley Pirate",8}}, {650,"Galley Captain",{"Galley Captain",9}}, {675,"Cyborg",{"Cyborg",1}} },
    DesertQuest           = { {60,"Desert Bandit",{"Desert Bandit",8}}, {75,"Desert Officer",{"Desert Officer",6}} },
    SnowQuest             = { {90,"Snow Bandit",{"Snow Bandit",7}}, {100,"Snowman",{"Snowman",8}}, {105,"Yeti",{"Yeti",1}} },
    MarineTreeIsland      = { {1700,"Marine Commodore",{"Marine Commodore",8}}, {1725,"Marine Rear Admiral",{"Marine Rear Admiral",8}}, {1750,"Kilo Admiral",{"Kilo Admiral",1}} },
    HauntedQuest1         = { {1975,"Reborn Skeleton",{"Reborn Skeleton",8}}, {2000,"Living Zombie",{"Living Zombie",8}} },
    DeepForestIsland      = { {1825,"Forest Pirate",{"Forest Pirate",8}}, {1850,"Mythological Pirate",{"Mythological Pirate",8}}, {1875,"Captain Elephant",{"Captain Elephant",1}} },
    BuggyQuest1           = { {30,"Pirates",{"Pirate",8}}, {40,"Brute",{"Brute",8}}, {55,"Bobby",{"Bobby",1}} },
    Area2Quest            = { {775,"Swan Pirate",{"Swan Pirate",8}}, {800,"Factory Staff",{"Factory Staff",8}}, {850,"Jeremy",{"Jeremy",1}} },
    SkyExp1Quest          = { {450,"God's Guard",{"God's Guard",7}}, {475,"Shanda",{"Shanda",9}}, {500,"Wysper",{"Wysper",1}} },
    ZombieQuest           = { {950,"Zombie",{"Zombie",8}}, {975,"Vampire",{"Vampire",8}} },
    CakeQuest2            = { {2250,"Baking Staff",{"Baking Staff",8}}, {2275,"Head Baker",{"Head Baker",8}} },
    SnowMountainQuest     = { {1000,"Snow Trooper",{"Snow Trooper",8}}, {1050,"Winter Warrior",{"Winter Warrior",9}} },
    ShipQuest1            = { {1250,"Ship Deckhand",{"Ship Deckhand",8}}, {1275,"Ship Engineer",{"Ship Engineer",8}} },
    DeepForestIsland2     = { {1900,"Jungle Pirate",{"Jungle Pirate",8}}, {1925,"Musketeer Pirate",{"Musketeer Pirate",8}}, {1950,"Beautiful Pirate",{"Beautiful Pirate",1}} },
    FrostQuest            = { {1350,"Arctic Warrior",{"Arctic Warrior",8}}, {1375,"Snow Lurker",{"Snow Lurker",8}}, {1400,"Ice Admiral",{"Awakened Ice Admiral",1}} },
    PiratePortQuest       = { {1500,"Pirate Millionaire",{"Pirate Millionaire",8}}, {1525,"Pistol Billionaire",{"Pistol Billionaire",8}}, {1550,"Stone",{"Stone",1}} },
    PrisonerQuest         = { {190,"Prisoner",{"Prisoner",8}}, {210,"Dangerous Prisoner",{"Dangerous Prisoner",8}} },
    MarineQuest3          = { {875,"Marine Lieutenant",{"Marine Lieutenant",8}}, {900,"Marine Captain",{"Marine Captain",9}}, {925,"Fajita",{"Fajita",1}} },
    BanditQuest1          = { {0,"Bandits",{"Bandit",5}} },
    DragonCrewQuest       = { {1575,"Dragon Crew Warrior",{"Dragon Crew Warrior",8}}, {1600,"Dragon Crew Archer",{"Dragon Crew Archer",8}} },
    MagmaQuest            = { {300,"Mil. Soldier",{"Military Soldier",7}}, {325,"Mil. Spy",{"Military Spy",8}}, {350,"Magma Admiral",{"Magma Admiral",1}} },
    VenomCrewQuest        = { {1625,"Hydra Enforcer",{"Hydra Enforcer",8}}, {1650,"Venomous Assailant",{"Venomous Assailant",8}}, {1675,"Hydra Leader",{"Hydra Leader",1}} },
    CakeQuest1            = { {2200,"Cookie Crafter",{"Cookie Crafter",8}}, {2225,"Cake Guard",{"Cake Guard",8}} },
    TikiQuest3            = { {2550,"Serpent Hunter",{"Serpent Hunter",8}}, {2575,"Skull Slayer",{"Skull Slayer",8}} },
    TikiQuest1            = { {2450,"Isle Outlaw",{"Isle Outlaw",8}}, {2475,"Island Boy",{"Island Boy",8}} },
    SkyExp2Quest          = { {525,"Royal Squad",{"Royal Squad",8}}, {550,"Royal Soldier",{"Royal Soldier",8}}, {575,"Thunder God",{"Thunder God",1}} },
    MarineQuest2          = { {120,"Chief Petty Officer",{"Chief Petty Officer",8}}, {130,"Vice Admiral",{"Vice Admiral",1}} },
    IceSideQuest          = { {1100,"Lab Subordinate",{"Lab Subordinate",8}}, {1125,"Horned Warrior",{"Horned Warrior",9}}, {1150,"Smoke Admiral",{"Smoke Admiral",1}} },
    ColosseumQuest        = { {250,"Toga Warrior",{"Toga Warrior",7}}, {275,"Gladiator",{"Gladiator",8}} },
    ShipQuest2            = { {1300,"Ship Steward",{"Ship Steward",8}}, {1325,"Ship Officer",{"Ship Officer",8}} },
    NutsIslandQuest       = { {2075,"Peanut Scout",{"Peanut Scout",8}}, {2100,"Peanut President",{"Peanut President",8}} },
    IceCreamIslandQuest   = { {2125,"Ice Cream Chef",{"Ice Cream Chef",8}}, {2150,"Ice Cream Commander",{"Ice Cream Commander",8}}, {2175,"Cake Queen",{"Cake Queen",1}} },
    FishmanQuest          = { {375,"Fishman Warrior",{"Fishman Warrior",8}}, {400,"Fishman Commando",{"Fishman Commando",7}}, {425,"Fishman Lord",{"Fishman Lord",1}} },
    ChocQuest1            = { {2300,"Cocoa Warrior",{"Cocoa Warrior",8}}, {2325,"Chocolate Bar Battler",{"Chocolate Bar Battler",8}} },
    ChocQuest2            = { {2350,"Sweet Thief",{"Sweet Thief",8}}, {2375,"Candy Rebel",{"Candy Rebel",8}} },
}

Hub.Data.QuestNPCs = {
    ["BuggyQuest1"] = "Pirate Adventurer", ["FountainQuest"] = "Freezeburg Quest Giver",
    ["ColosseumQuest"] = "Colosseum Quest Giver", ["SkyQuest"] = "Sky Adventurer",
    ["JungleQuest"] = "Adventurer", ["MagmaQuest"] = "The Mayor", ["PrisonerQuest"] = "Jail Keeper",
    ["SkyExp2Quest"] = "Sky Quest Giver 2", ["MarineQuest2"] = "Marine",
    ["BanditQuest1"] = "Bandit Quest Giver", ["FishmanQuest"] = "King Neptune",
    ["MarineQuest"] = "Marine Leader", ["SkyExp1Quest"] = "Mole", ["DesertQuest"] = "Desert Adventurer",
    ["ImpelQuest"] = "Head Jailer", ["SnowQuest"] = "Villager", ["IceSideQuest"] = "Ice Quest Giver",
    ["ZombieQuest"] = "Graveyard Quest Giver", ["Area2Quest"] = "Area 2 Quest Giver",
    ["Area1Quest"] = "Area 1 Quest Giver", ["MarineQuest3"] = "Marine Quest Giver",
    ["SnowMountainQuest"] = "Snow Quest Giver", ["ShipQuest1"] = "Rear Crew Quest Giver",
    ["FireSideQuest"] = "Fire Quest Giver", ["ShipQuest2"] = "Front Crew Quest Giver",
    ["ForgottenQuest"] = "Forgotten Quest Giver", ["FrostQuest"] = "Frost Quest Giver",
    ["IceCreamIslandQuest"] = "Ice Cream Quest Giver", ["VenomCrewQuest"] = "Hydra Town Quest Giver",
    ["ChocQuest1"] = "Chocolate Quest Giver 1", ["DeepForestIsland"] = "Deep Forest Quest Giver",
    ["DragonCrewQuest"] = "Dragon Crew Quest Giver", ["DeepForestIsland2"] = "Deep Forest Area 2 Quest Giver",
    ["NutsIslandQuest"] = "Peanut Quest Giver", ["PiratePortQuest"] = "Pirate Port Quest Giver",
    ["CandyQuest1"] = "Candy Cane Quest Giver", ["MarineTreeIsland"] = "Marine Tree Quest Giver",
    ["HauntedQuest2"] = "Haunted Castle Quest Giver 2", ["TikiQuest2"] = "Tiki Quest Giver 2",
    ["TikiQuest1"] = "Tiki Quest Giver 1", ["DeepForestIsland3"] = "Turtle Adventure Quest Giver",
    ["CakeQuest2"] = "Cake Quest Giver 2", ["TikiQuest3"] = "Tiki Quest Giver 3",
    ["CakeQuest1"] = "Cake Quest Giver 1", ["ChocQuest2"] = "Chocolate Quest Giver 2",
    ["HauntedQuest1"] = "Haunted Castle Quest Giver 1",
}

-- Build sorted progression
Hub.Data.Progression = {}
do
    for questName, entries in pairs(Hub.Data.Quests) do
        for tier, entry in ipairs(entries) do
            table.insert(Hub.Data.Progression, {
                Level = entry[1], Quest = questName, Tier = tier,
                Monster = entry[3][1], Count = entry[3][2],
            })
        end
    end
    table.sort(Hub.Data.Progression, function(a, b) return a.Level < b.Level end)
end

-- Fighting styles: {Display, Internal, Remote, Args, Cost info}
Hub.Data.FightingStyles = {
    { Name = "Dark Step",        Internal = "Black Leg",       Remote = "BuyBlackLeg",       Cost = "$150,000",                                          Teacher = "Dark Step Teacher (Pirate Village, Sea 1)" },
    { Name = "Electric",         Internal = "Electro",         Remote = "BuyElectro",         Cost = "$500,000",                                          Teacher = "Mad Scientist (Skylands, Sea 1)" },
    { Name = "Water Kung Fu",    Internal = "Fishman Karate",  Remote = "BuyFishmanKarate",   Cost = "$750,000",                                          Teacher = "Water Kung Fu Teacher (Underwater, Sea 1)" },
    { Name = "Dragon Breath",    Internal = "Dragon Claw",     Remote = "BlackbeardReward",   Args = { "DragonClaw", "2" }, Cost = "$1,500,000 + 5,000 Frag", Teacher = "Uzoth (Third Sea)" },
    { Name = "Superhuman",       Internal = "Superhuman",      Remote = "BuySuperhuman",      Cost = "$3,000,000 + 300 mastery (4 basic styles)",          Teacher = "Martial Arts Master (Snow Mountain, Sea 2)" },
    { Name = "Death Step",       Internal = "Death Step",      Remote = "BuyDeathStep",       Cost = "$5,000,000 + 5,000 Frag + 400 Dark Step mastery",    Teacher = "Phoeyu, the Reformed (Ice Castle, Sea 2)" },
    { Name = "Sharkman Karate",  Internal = "Sharkman Karate", Remote = "BuySharkmanKarate",  Cost = "$2,500,000 + 5,000 Frag + 400 Water Kung Fu mastery", Teacher = "Daigrock, the Sharkman (Forgotten Island, Sea 2)" },
    { Name = "Electric Claw",    Internal = "Electric Claw",   Remote = "BuyElectricClaw",    Cost = "$3,000,000 + 5,000 Frag + 400 Electric mastery",     Teacher = "Previous Hero (Sky, Sea 2)" },
    { Name = "Dragon Talon",     Internal = "Dragon Talon",    Remote = "BuyDragonTalon",     Cost = "$3,000,000 + 5,000 Frag + 400 Dragon Breath mastery", Teacher = "Uzoth (Third Sea)" },
    { Name = "Godhuman",         Internal = "Godhuman",        Remote = "BuyGodhuman",        Cost = "$5,000,000 + 5,000 Frag + 400 mastery (5 styles) + Lv.1500", Teacher = "Ancient Monk (Third Sea)" },
    { Name = "Sanguine Art",     Internal = "Sanguine Art",    Remote = "BuySanguineArt",     Cost = "$5,000,000 + 5,000 Frag + 400 Godhuman mastery + Leviathan Heart", Teacher = "Shafi (Third Sea)" },
}

Hub.Data.Races = {
    { Name = "Human",  V2 = "Alchemist (Green Zone, Sea 2) — $500,000", V3 = "Arowe (Third Sea) quest", V4 = "Blue Gear + Temple of Time" },
    { Name = "Shark",  V2 = "Alchemist — $500,000", V3 = "Arowe quest", V4 = "Blue Gear + Temple of Time" },
    { Name = "Angel",  V2 = "Alchemist — $500,000", V3 = "Arowe quest", V4 = "Blue Gear + Temple of Time" },
    { Name = "Rabbit", V2 = "Alchemist — $500,000", V3 = "Arowe quest", V4 = "Blue Gear + Temple of Time" },
    { Name = "Ghoul",  V2 = "Alchemist — $500,000", V3 = "Arowe quest", V4 = "Blue Gear + Temple of Time", Unlock = "100 Ectoplasm + Hellfire Torch" },
    { Name = "Cyborg", V2 = "Alchemist — $500,000", V3 = "Arowe quest", V4 = "Blue Gear + Temple of Time", Unlock = "Fist of Darkness + Core Brain" },
    { Name = "Draco",  V2 = "Alchemist — $500,000", V3 = "Arowe quest", V4 = "Blue Gear + Temple of Time", Unlock = "Dragon Scale (Prehistoric Island)" },
}

-- Bosses per sea
Hub.Data.Bosses = {
    Sea1 = { "The Gorilla King", "Bobby", "Yeti", "Vice Admiral", "Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Thunder God", "Cyborg" },
    Sea2 = { "Darkbeard", "Cursed Captain", "Order", "Don Swan", "Diamond", "Jeremy", "Fajita", "Smoke Admiral", "Awakened Ice Admiral", "Tide Keeper" },
    Sea3 = { "Dough King", "Cake Prince", "rip_indra True Form", "Soul Reaper", "Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate", "Cake Queen", "Longma" },
}

-- Full fruit list (current)
Hub.Data.Fruits = {
    "Rocket", "Spin", "Blade", "Spring", "Bomb", "Smoke", "Spike", "Flame", "Falcon", "Ice",
    "Sand", "Dark", "Ghost", "Diamond", "Light", "Rubber", "Barrier", "Magma", "Quake",
    "Buddha", "Love", "Spider", "Sound", "Phoenix", "Portal", "Rumble", "Pain", "Blizzard",
    "Gravity", "Dough", "Shadow", "Venom", "Control", "Spirit", "Leopard", "Dragon",
    "Mammoth", "T-Rex", "Kitsune", "Yeti", "Gas",
}

-- Crafting materials (verified via GetMaterialCount)
Hub.Data.Materials = {
    { Name = "Bones",           Source = "Skeleton enemies (Graveyard)", UsedFor = "Sanguine Art / Ghoul" },
    { Name = "Shark Teeth",     Source = "Sharks", UsedFor = "Shark Anchor" },
    { Name = "Terror Jaw",      Source = "Terrorshark", UsedFor = "Shark Anchor / accessory" },
    { Name = "Mutant Teeth",    Source = "Mutant Sea Beasts", UsedFor = "Tooth Necklace" },
    { Name = "Mutant Tooth",    Source = "Mutant Sea Beasts", UsedFor = "Accessories" },
    { Name = "Terror Eyes",     Source = "Terrorshark", UsedFor = "Accessories" },
    { Name = "Azure Ember",     Source = "rip_indra (Sea 3)", UsedFor = "Enchantment" },
    { Name = "Electric Wings",  Source = "Thunder God (Sea 1 Sky)", UsedFor = "Race / crafting" },
    { Name = "Fool's Gold",     Source = "Cursed Chest / Sea 3", UsedFor = "Enchantment" },
    { Name = "Monster Magnet",  Source = "Dough King", UsedFor = "Enchantment" },
}

-- Raid chips
Hub.Data.RaidChips = { "Flame", "Ice", "Quake", "Light", "Dark", "Spider", "Rumble", "Magma", "Buddha", "Sand", "Phoenix", "Dough" }

-- ===================== UI FRAMEWORK =====================

local UI = {}
Hub.UI = UI

UI.controls = {}      -- { parent, holder, label, section, button, switch, text }
UI.errorLog = {}
UI.currentTheme = "dark"
UI.collapsed = false

-- Logo: upload the PNG to Roblox as a Decal/Image, paste the asset ID below.
UI.Logo = {
    AssetId = 86968642403559, -- Roblox Decal/Image asset ID
    Url = "https://i.ibb.co/23Z93p0G/Bi-u-t-ng-v-ng-mi-n-Kidlord-Hub-r-c-ng.png",
}

UI.theme = {
    dark = {
        bg       = Color3.fromRGB(8, 12, 24),
        bg2      = Color3.fromRGB(16, 26, 46),
        bar      = Color3.fromRGB(13, 20, 36),
        holder   = Color3.fromRGB(20, 30, 52),
        holder2  = Color3.fromRGB(28, 40, 66),
        accent   = Color3.fromRGB(59, 130, 246),
        cyan     = Color3.fromRGB(34, 211, 238),
        gold     = Color3.fromRGB(245, 197, 24),
        text     = Color3.fromRGB(240, 245, 255),
        sub      = Color3.fromRGB(140, 158, 184),
        green    = Color3.fromRGB(52, 211, 153),
        red      = Color3.fromRGB(248, 113, 113),
        tabInactive = Color3.fromRGB(20, 30, 52),
        outline  = Color3.fromRGB(44, 62, 96),
        knobOff  = Color3.fromRGB(84, 100, 128),
    },
    light = {
        bg       = Color3.fromRGB(236, 240, 247),
        bg2      = Color3.fromRGB(222, 230, 242),
        bar      = Color3.fromRGB(226, 232, 242),
        holder   = Color3.fromRGB(233, 239, 248),
        holder2  = Color3.fromRGB(222, 230, 242),
        accent   = Color3.fromRGB(37, 99, 235),
        cyan     = Color3.fromRGB(8, 145, 178),
        gold     = Color3.fromRGB(202, 160, 12),
        text     = Color3.fromRGB(15, 23, 42),
        sub      = Color3.fromRGB(71, 85, 105),
        green    = Color3.fromRGB(16, 185, 129),
        red      = Color3.fromRGB(220, 38, 38),
        tabInactive = Color3.fromRGB(214, 222, 234),
        outline  = Color3.fromRGB(188, 200, 218),
        knobOff  = Color3.fromRGB(160, 174, 192),
    },
}

function UI:logError(source, err)
    table.insert(UI.errorLog, { source = source, err = tostring(err), time = os.time() })
    if #UI.errorLog > 200 then table.remove(UI.errorLog, 1) end
end

function UI:getTheme()
    return UI.theme[UI.currentTheme] or UI.theme.dark
end

function UI:setTheme(name)
    self.currentTheme = name
    self:applyTheme()
end

function UI:toggleTheme()
    self:setTheme(self.currentTheme == "dark" and "light" or "dark")
end

function UI:applyTheme()
    local t = self:getTheme()
    if self.Main then
        self.Main.BackgroundColor3 = t.bg
        local g = self.Main:FindFirstChild("BgGradient")
        if g then
            g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, t.bg), ColorSequenceKeypoint.new(1, t.bg2) })
        end
    end
    if self.TitleBar then self.TitleBar.BackgroundColor3 = t.bar end
    if self.TabBar then self.TabBar.BackgroundColor3 = t.bar end
    if self.TitleText then self.TitleText.TextColor3 = t.gold end
    if self.FPSLabel then self.FPSLabel.TextColor3 = t.sub end
    if self.ThemeBtn then
        self.ThemeBtn.BackgroundColor3 = t.holder2
        self.ThemeBtn.TextColor3 = t.text
    end
    if self.SearchBox then
        self.SearchBox.BackgroundColor3 = t.holder2
        self.SearchBox.TextColor3 = t.text
        self.SearchBox.PlaceholderColor3 = t.sub
    end
    for _, ctrl in ipairs(self.controls) do
        pcall(function()
            if ctrl.holder then
                ctrl.holder.BackgroundColor3 = t.holder
                local stroke = ctrl.holder:FindFirstChild("Outline")
                if stroke then stroke.Color = t.outline end
            end
            if ctrl.label then
                ctrl.label.TextColor3 = ctrl.section and t.gold or t.text
            end
            if ctrl.button then
                ctrl.button.BackgroundColor3 = t.accent
            end
        end)
    end
    for _, b in ipairs(self.tabButtons or {}) do
        pcall(function() b.BackgroundColor3 = t.tabInactive end)
    end
    if self.activeTabBtn then self.activeTabBtn.BackgroundColor3 = t.accent end
end

-- Build a circular avatar (logo image or gold "K" fallback)
function UI:createAvatar(parent, size)
    local t = self:getTheme()
    local container = Instance.new("Frame")
    container.Size = UDim2.new(0, size, 0, size)
    container.BackgroundColor3 = Color3.fromRGB(20, 30, 52)
    container.BorderSizePixel = 0
    container.Parent = parent
    Instance.new("UICorner", container).CornerRadius = UDim.new(1, 0)

    local stroke = Instance.new("UIStroke")
    stroke.Name = "Outline"
    stroke.Thickness = 2
    stroke.Color = t.gold
    stroke.Parent = container

    local fallback = Instance.new("TextLabel")
    fallback.Size = UDim2.new(1, 0, 1, 0)
    fallback.BackgroundTransparency = 1
    fallback.Font = Enum.Font.GothamBlack
    fallback.TextSize = math.floor(size * 0.42)
    fallback.TextColor3 = t.gold
    fallback.Text = "K"
    fallback.Parent = container

    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(1, 0, 1, 0)
    img.BackgroundTransparency = 1
    img.BorderSizePixel = 0
    img.ScaleType = Enum.ScaleType.Crop
    if UI.Logo.AssetId then
        img.Image = "rbxassetid://" .. tostring(UI.Logo.AssetId)
    end
    img.Parent = container

    return container
end

function UI:create()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "KidlordHub"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.IgnoreGuiInset = true
    pcall(function() ScreenGui.Parent = CoreGui end)
    if not ScreenGui.Parent then ScreenGui.Parent = Player:WaitForChild("PlayerGui") end
    self.ScreenGui = ScreenGui

    self.UIScale = Instance.new("UIScale")
    self.UIScale.Scale = 1
    self.UIScale.Parent = ScreenGui

    -- CanvasGroup for smooth fade on collapse
    local MainCanvas = Instance.new("CanvasGroup")
    MainCanvas.Size = UDim2.new(0, 540, 0, 560)
    MainCanvas.Position = UDim2.new(0.5, -270, 0.5, -280)
    MainCanvas.BackgroundTransparency = 1
    MainCanvas.GroupTransparency = 0
    MainCanvas.Parent = ScreenGui
    self.MainCanvas = MainCanvas

    local Main = Instance.new("Frame")
    Main.Name = "Main"
    Main.Size = UDim2.new(1, 0, 1, 0)
    Main.BackgroundColor3 = self:getTheme().bg
    Main.BorderSizePixel = 0
    Main.Parent = MainCanvas
    self.Main = Main
    local corner = Instance.new("UICorner", Main)
    corner.CornerRadius = UDim.new(0, 16)

    local grad = Instance.new("UIGradient")
    grad.Name = "BgGradient"
    grad.Rotation = 45
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, self:getTheme().bg),
        ColorSequenceKeypoint.new(1, self:getTheme().bg2),
    })
    grad.Parent = Main

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Color = self:getTheme().outline
    stroke.Parent = Main

    -- Title bar
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 52)
    TitleBar.BackgroundColor3 = self:getTheme().bar
    TitleBar.BorderSizePixel = 0
    TitleBar.Active = true
    TitleBar.Parent = Main
    self.TitleBar = TitleBar
    local tc = Instance.new("UICorner", TitleBar)
    tc.CornerRadius = UDim.new(0, 16)

    local Avatar = self:createAvatar(TitleBar, 36)
    Avatar.Position = UDim2.new(0, 12, 0, 8)
    self.Avatar = Avatar

    local TitleText = Instance.new("TextLabel")
    TitleText.Size = UDim2.new(0, 200, 1, 0)
    TitleText.Position = UDim2.new(0, 56, 0, 0)
    TitleText.BackgroundTransparency = 1
    TitleText.Font = Enum.Font.GothamBlack
    TitleText.TextSize = 18
    TitleText.TextColor3 = self:getTheme().gold
    TitleText.TextXAlignment = Enum.TextXAlignment.Left
    TitleText.Text = "KidlordHub"
    TitleText.Parent = TitleBar
    self.TitleText = TitleText

    local FPSLabel = Instance.new("TextLabel")
    FPSLabel.Size = UDim2.new(0, 64, 1, 0)
    FPSLabel.Position = UDim2.new(1, -200, 0, 0)
    FPSLabel.BackgroundTransparency = 1
    FPSLabel.Font = Enum.Font.Gotham
    FPSLabel.TextSize = 11
    FPSLabel.TextColor3 = self:getTheme().sub
    FPSLabel.TextXAlignment = Enum.TextXAlignment.Right
    FPSLabel.Text = "FPS: --"
    FPSLabel.Parent = TitleBar
    self.FPSLabel = FPSLabel

    local ThemeBtn = Instance.new("TextButton")
    ThemeBtn.Size = UDim2.new(0, 62, 0, 30)
    ThemeBtn.Position = UDim2.new(1, -190, 0, 11)
    ThemeBtn.BackgroundColor3 = self:getTheme().holder2
    ThemeBtn.BorderSizePixel = 0
    ThemeBtn.Font = Enum.Font.GothamBold
    ThemeBtn.TextSize = 12
    ThemeBtn.TextColor3 = self:getTheme().text
    ThemeBtn.Text = "Theme"
    ThemeBtn.Parent = TitleBar
    self.ThemeBtn = ThemeBtn
    Instance.new("UICorner", ThemeBtn).CornerRadius = UDim.new(0, 8)
    ThemeBtn.MouseButton1Click:Connect(function() self:toggleTheme() end)

    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -120, 0, 11)
    CloseBtn.BackgroundColor3 = self:getTheme().red
    CloseBtn.BorderSizePixel = 0
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.TextSize = 14
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.Text = "X"
    CloseBtn.Parent = TitleBar
    self.CloseBtn = CloseBtn
    Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)
    CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

    -- Draggable
    local dragging, dragStart, startPos
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = MainCanvas.Position
            local conn
            conn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    conn:Disconnect()
                end
            end)
        end
    end)
    TitleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
            local delta = input.Position - dragStart
            MainCanvas.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Search box
    local SearchBox = Instance.new("TextBox")
    SearchBox.Size = UDim2.new(1, -24, 0, 32)
    SearchBox.Position = UDim2.new(0, 12, 0, 58)
    SearchBox.BackgroundColor3 = self:getTheme().holder2
    SearchBox.BorderSizePixel = 0
    SearchBox.Font = Enum.Font.Gotham
    SearchBox.TextSize = 13
    SearchBox.TextColor3 = self:getTheme().text
    SearchBox.PlaceholderColor3 = self:getTheme().sub
    SearchBox.PlaceholderText = "Search functions..."
    SearchBox.Text = ""
    SearchBox.Parent = Main
    self.SearchBox = SearchBox
    Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 10)
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        self:applySearch(SearchBox.Text)
    end)

    -- Tab bar (horizontal scroll — fixes overflow)
    local TabBar = Instance.new("ScrollingFrame")
    TabBar.Size = UDim2.new(1, 0, 0, 38)
    TabBar.Position = UDim2.new(0, 0, 0, 96)
    TabBar.BackgroundColor3 = self:getTheme().bar
    TabBar.BorderSizePixel = 0
    TabBar.ScrollingDirection = Enum.ScrollingDirection.X
    TabBar.ScrollBarThickness = 0
    TabBar.AutomaticCanvasSize = Enum.AutomaticSize.X
    TabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
    TabBar.Parent = Main
    self.TabBar = TabBar
    local tbCorner = Instance.new("UICorner", TabBar)
    tbCorner.CornerRadius = UDim.new(0, 8)
    local tabList = Instance.new("UIListLayout")
    tabList.FillDirection = Enum.FillDirection.Horizontal
    tabList.SortOrder = Enum.SortOrder.LayoutOrder
    tabList.Padding = UDim.new(0, 6)
    tabList.VerticalAlignment = Enum.VerticalAlignment.Center
    tabList.Parent = TabBar

    local Content = Instance.new("Frame")
    Content.Size = UDim2.new(1, -24, 1, -142)
    Content.Position = UDim2.new(0, 12, 0, 140)
    Content.BackgroundTransparency = 1
    Content.Parent = Main
    self.Content = Content

    self.tabs = {}
    self.tabButtons = {}
    self.currentTab = nil
    self.activeTabBtn = nil

    -- Avatar dock (collapsed state)
    local Dock = Instance.new("TextButton")
    Dock.Size = UDim2.new(0, 58, 0, 58)
    Dock.Position = UDim2.new(0, 16, 0, 16)
    Dock.BackgroundTransparency = 1
    Dock.Text = ""
    Dock.AutoButtonColor = false
    Dock.Visible = false
    Dock.Parent = ScreenGui
    self.AvatarDock = Dock
    self.DockAvatar = self:createAvatar(Dock, 58)
    self.DockAvatar.Position = UDim2.new(0, 0, 0, 0)
    local dockScale = Instance.new("UIScale")
    dockScale.Scale = 1
    dockScale.Parent = Dock
    self.DockScale = dockScale

    -- Draggable dock (drag to move, click to reopen)
    local dockDragging, dockDragStart, dockStartPos, dockMoved
    Dock.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dockDragging = true
            dockDragStart = input.Position
            dockStartPos = Dock.Position
            dockMoved = false
            local conn
            conn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dockDragging = false
                    conn:Disconnect()
                end
            end)
        end
    end)
    Dock.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement and dockDragging then
            local delta = input.Position - dockDragStart
            if delta.Magnitude > 4 then dockMoved = true end
            Dock.Position = UDim2.new(dockStartPos.X.Scale, dockStartPos.X.Offset + delta.X, dockStartPos.Y.Scale, dockStartPos.Y.Offset + delta.Y)
        end
    end)
    Dock.MouseButton1Click:Connect(function()
        if not dockMoved then self:expand() end
    end)

    -- Home key toggles collapse
    UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == Enum.KeyCode.Home then
            self:toggleCollapsed()
        end
    end)

    self:startFPS()
end

function UI:startFPS()
    task.spawn(function()
        local frames = 0
        RunService.RenderStepped:Connect(function()
            frames = frames + 1
        end)
        while task.wait(0.5) do
            if self.FPSLabel then
                self.FPSLabel.Text = "FPS: " .. tostring(frames * 2)
            end
            frames = 0
        end
    end)
end

function UI:toggleCollapsed()
    if self.collapsed then
        self:expand()
    else
        self:collapse()
    end
end

function UI:collapse()
    self.collapsed = true
    local canvas = self.MainCanvas
    local dock = self.AvatarDock
    dock.Visible = true
    self.DockScale.Scale = 0.6
    TweenService:Create(self.DockScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
    TweenService:Create(canvas, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 1 }):Play()
    task.delay(0.2, function()
        canvas.Visible = false
    end)
end

function UI:expand()
    self.collapsed = false
    local canvas = self.MainCanvas
    local dock = self.AvatarDock
    dock.Visible = false
    canvas.Visible = true
    canvas.GroupTransparency = 1
    TweenService:Create(canvas, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 0 }):Play()
end

function UI:addTab(name)
    local t = self:getTheme()
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 70, 0, 28)
    btn.BackgroundColor3 = t.tabInactive
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.TextColor3 = t.text
    btn.Text = name
    btn.Parent = self.TabBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    table.insert(self.tabButtons, btn)

    local tabFrame = Instance.new("ScrollingFrame")
    tabFrame.Size = UDim2.new(1, 0, 1, 0)
    tabFrame.BackgroundTransparency = 1
    tabFrame.BorderSizePixel = 0
    tabFrame.ScrollBarThickness = 4
    tabFrame.ScrollBarImageColor3 = t.cyan
    tabFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    tabFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tabFrame.Visible = false
    tabFrame.Parent = self.Content
    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = tabFrame

    self.tabs[name] = tabFrame

    btn.MouseButton1Click:Connect(function()
        for _, f in pairs(self.tabs) do f.Visible = false end
        tabFrame.Visible = true
        self.currentTab = name
        self.activeTabBtn = btn
        local tt = self:getTheme()
        for _, b in ipairs(self.tabButtons) do b.BackgroundColor3 = tt.tabInactive end
        btn.BackgroundColor3 = tt.accent
        self:applySearch(self.SearchBox and self.SearchBox.Text or "")
    end)
    return tabFrame
end

function UI:applySearch(query)
    query = (query or ""):lower()
    local current = self.currentTab and self.tabs[self.currentTab]
    for _, ctrl in ipairs(self.controls) do
        pcall(function()
            if not ctrl.holder or ctrl.parent ~= current then return end
            local show = true
            if query ~= "" then
                show = ctrl.text and ctrl.text:lower():find(query, 1, true) ~= nil
            end
            ctrl.holder.Visible = show
        end)
    end
end

function UI:_register(rec)
    table.insert(self.controls, rec)
end

function UI:addLabel(parent, text)
    local t = self:getTheme()
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 20)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 13
    lbl.TextColor3 = t.gold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = text
    lbl.Parent = parent
    self:_register({ parent = parent, holder = lbl, label = lbl, section = true, text = text })
    return lbl
end

function UI:addToggle(parent, name, default, callback)
    local t = self:getTheme()
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 34)
    holder.BackgroundColor3 = t.holder
    holder.BorderSizePixel = 0
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 10)
    local os = Instance.new("UIStroke", holder)
    os.Name = "Outline"
    os.Thickness = 1
    os.Color = t.outline

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = t.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = name
    lbl.Parent = holder

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 46, 0, 26)
    sw.Position = UDim2.new(1, -58, 0, 4)
    sw.BackgroundColor3 = default and t.green or t.knobOff
    sw.BorderSizePixel = 0
    sw.Active = true
    sw.Parent = holder
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 22, 0, 22)
    knob.Position = UDim2.new(0, default and 22 or 2, 0, 2)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local state = default or false
    local function set(v)
        state = v
        local tt = self:getTheme()
        sw.BackgroundColor3 = v and tt.green or tt.knobOff
        local goal = v and UDim2.new(0, 22, 0, 2) or UDim2.new(0, 2, 0, 2)
        TweenService:Create(knob, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = goal }):Play()
        if callback then callback(v) end
    end
    sw.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then set(not state) end
    end)

    self:_register({ parent = parent, holder = holder, label = lbl, switch = sw, text = name })
    return holder
end

function UI:addButton(parent, name, callback)
    local t = self:getTheme()
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = t.accent
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = name
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    local grad = Instance.new("UIGradient")
    grad.Rotation = 90
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, t.accent),
        ColorSequenceKeypoint.new(1, t.cyan),
    })
    grad.Parent = btn
    btn.MouseButton1Click:Connect(callback)
    self:_register({ parent = parent, holder = btn, label = btn, button = btn, text = name })
    return btn
end

function UI:addSlider(parent, name, min, max, default, callback)
    local t = self:getTheme()
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 54)
    holder.BackgroundColor3 = t.holder
    holder.BorderSizePixel = 0
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 10)
    local os = Instance.new("UIStroke", holder)
    os.Name = "Outline"
    os.Thickness = 1
    os.Color = t.outline

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -24, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = t.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = name .. ": " .. tostring(default)
    lbl.Parent = holder

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 8)
    bar.Position = UDim2.new(0, 12, 0, 30)
    bar.BackgroundColor3 = t.holder2
    bar.BorderSizePixel = 0
    bar.Active = true
    bar.Parent = holder
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = t.cyan
    fill.BorderSizePixel = 0
    fill.Parent = bar
    local fg = Instance.new("UIGradient")
    fg.Rotation = 90
    fg.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, t.accent), ColorSequenceKeypoint.new(1, t.cyan) })
    fg.Parent = fill
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local function setVal(v)
        v = math.clamp(v, min, max)
        fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
        lbl.Text = name .. ": " .. tostring(math.floor(v * 10) / 10)
        if callback then callback(v) end
    end

    local function handle(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local function update()
                local rel = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
                setVal(min + rel * (max - min))
            end
            local conn
            conn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    conn:Disconnect()
                else
                    update()
                end
            end)
            update()
        end
    end
    bar.InputBegan:Connect(handle)
    setVal(default)
    self:_register({ parent = parent, holder = holder, label = lbl, text = name })
    return holder
end

function UI:addDropdown(parent, name, options, default, callback)
    local t = self:getTheme()
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 34)
    holder.BackgroundColor3 = t.holder
    holder.BorderSizePixel = 0
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 10)
    local os = Instance.new("UIStroke", holder)
    os.Name = "Outline"
    os.Thickness = 1
    os.Color = t.outline

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 120, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = t.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = name
    lbl.Parent = holder

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -144, 0, 26)
    btn.Position = UDim2.new(0, 132, 0, 4)
    btn.BackgroundColor3 = t.holder2
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.TextColor3 = t.text
    btn.Text = default
    btn.Parent = holder
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local list = Instance.new("ScrollingFrame")
    list.Size = UDim2.new(1, -144, 0, 0)
    list.Position = UDim2.new(0, 132, 0, 34)
    list.BackgroundColor3 = t.holder2
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.Visible = false
    list.ZIndex = 10
    list.Parent = holder
    Instance.new("UICorner", list).CornerRadius = UDim.new(0, 8)
    local ll = Instance.new("UIListLayout")
    ll.SortOrder = Enum.SortOrder.LayoutOrder
    ll.Parent = list

    local function refresh()
        list.CanvasSize = UDim2.new(0, 0, 0, #options * 26)
    end

    for _, opt in ipairs(options) do
        local obtn = Instance.new("TextButton")
        obtn.Size = UDim2.new(1, 0, 0, 26)
        obtn.BackgroundColor3 = t.holder2
        obtn.BorderSizePixel = 0
        obtn.Font = Enum.Font.Gotham
        obtn.TextSize = 12
        obtn.TextColor3 = t.text
        obtn.Text = opt
        obtn.Parent = list
        obtn.MouseButton1Click:Connect(function()
            btn.Text = opt
            list.Visible = false
            if callback then callback(opt) end
        end)
    end
    refresh()
    btn.MouseButton1Click:Connect(function()
        list.Visible = not list.Visible
        if list.Visible then refresh() end
    end)
    self:_register({ parent = parent, holder = holder, label = lbl, text = name })
    return holder
end

function UI:addTextbox(parent, name, placeholder, callback)
    local t = self:getTheme()
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 34)
    holder.BackgroundColor3 = t.holder
    holder.BorderSizePixel = 0
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 10)
    local os = Instance.new("UIStroke", holder)
    os.Name = "Outline"
    os.Thickness = 1
    os.Color = t.outline

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 90, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 11
    lbl.TextColor3 = t.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = name
    lbl.Parent = holder

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -112, 0, 26)
    box.Position = UDim2.new(0, 100, 0, 4)
    box.BackgroundColor3 = t.holder2
    box.BorderSizePixel = 0
    box.Font = Enum.Font.Gotham
    box.TextSize = 12
    box.TextColor3 = t.text
    box.PlaceholderText = placeholder or ""
    box.Text = ""
    box.Parent = holder
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
    box.FocusLost:Connect(function() if callback then callback(box.Text) end end)
    self:_register({ parent = parent, holder = holder, label = lbl, text = name })
    return holder
end

function UI:addParagraph(parent, title, content)
    local t = self:getTheme()
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 46)
    holder.BackgroundColor3 = t.holder
    holder.BorderSizePixel = 0
    holder.Parent = parent
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 10)
    local os = Instance.new("UIStroke", holder)
    os.Name = "Outline"
    os.Thickness = 1
    os.Color = t.outline

    local tl = Instance.new("TextLabel")
    tl.Size = UDim2.new(1, -24, 0, 18)
    tl.Position = UDim2.new(0, 12, 0, 4)
    tl.BackgroundTransparency = 1
    tl.Font = Enum.Font.GothamBold
    tl.TextSize = 12
    tl.TextColor3 = t.gold
    tl.TextXAlignment = Enum.TextXAlignment.Left
    tl.Text = title
    tl.Parent = holder

    local cl = Instance.new("TextLabel")
    cl.Size = UDim2.new(1, -24, 0, 20)
    cl.Position = UDim2.new(0, 12, 0, 22)
    cl.BackgroundTransparency = 1
    cl.Font = Enum.Font.Gotham
    cl.TextSize = 11
    cl.TextColor3 = t.sub
    cl.TextXAlignment = Enum.TextXAlignment.Left
    cl.TextWrapped = true
    cl.Text = content
    cl.Parent = holder

    self:_register({ parent = parent, holder = holder, label = tl, text = title .. " " .. content })
    return {
        holder = holder, title = tl, content = cl,
        Set = function(v)
            tl.Text = v.Title or tl.Text
            cl.Text = v.Content or cl.Text
        end
    }
end

-- ===================== CONFIG =====================

function Hub.saveConfig()
    pcall(function()
        if writefile then
            writefile("BFHub/config.json", HttpService:JSONEncode(Settings))
            Hub.Notify("Config", "Saved config.")
        else
            Hub.Notify("Config", "writefile not available in this executor.")
        end
    end)
end

function Hub.loadConfig()
    pcall(function()
        if not readfile then Hub.Notify("Config", "readfile not available.") return end
        local ok, raw = pcall(readfile, "BFHub/config.json")
        if not ok then return end
        local ok2, data = pcall(HttpService.JSONDecode, HttpService, raw)
        if ok2 and type(data) == "table" then
            for k, v in pairs(data) do Settings[k] = v end
            Hub.Notify("Config", "Loaded config.")
        end
    end)
end

-- ===================== MODULE REGISTRY =====================

Hub.Modules = {}

function Hub.registerModule(name, fn)
    Hub.Modules[name] = fn
    local ok, err = xpcall(fn, function(e) return debug.traceback(e) end, Hub)
    if not ok then
        UI:logError(name, err)
        warn("[KidlordHub] Module error [" .. name .. "]: " .. tostring(err))
    end
end

-- Create UI immediately
UI:create()

Hub.Notify("KidlordHub", "Core loaded. Modules ready.", 4)

]==])

_load([==[
--[[ ============================================================
    Module: CANDY FARM
    Hai chế độ:
      1) Auto farm quái rơi kẹo (Candy Pirate / Snow Demon) — quest.
      2) Auto farm HỘP QUÀ (ChristmasGiftBoxes):
           - TP tới hộp Idle gần nhất
           - Equip kiếm (Dragonheart) + Activate/click 3 phát → mở hộp
           - Hộp spawn quái "Sweet Thief"
           - Đánh chết Sweet Thief → rơi kẹo
           - Nhặt kẹo (Tool) → lặp
    Đã xác minh trong game: 3 hits mở, state Idle→Broken, spawn Sweet Thief
    (47600 HP). Tự hop server khi hết hộp/quái hoặc hết thời gian.
   ============================================================ ]]
local Hub = getgenv().BFHub
local Settings = Hub.Settings
local UI = Hub.UI
local Player = Hub.Player
local Workspace = Hub.Services.Workspace
local TeleportService = game:GetService("TeleportService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local tab = UI:addTab("Candy")

-- ===================== UI: FARM QUÁI =====================
UI:addLabel(tab, "FARM QUÁI KẸO (quest)")
local CANDY_MONSTERS = { "Candy Pirate", "Snow Demon", "Candy Pirate + Snow Demon" }
UI:addDropdown(tab, "Target quái", CANDY_MONSTERS, "Candy Pirate + Snow Demon", function(v)
    Settings.CandyTarget = v
end)
UI:addToggle(tab, "Bật Auto Farm Candy", false, function(v) Settings.CandyFarm = v end)
UI:addToggle(tab, "Auto Quest (CandyQuest1)", false, function(v) Settings.CandyQuest = v end)
UI:addToggle(tab, "AoE farm (gom quái)", false, function(v) Settings.CandyAoE = v end)
UI:addToggle(tab, "Bring Mob (magnet)", false, function(v) Settings.CandyBringMob = v end)
UI:addToggle(tab, "Fast Attack", false, function(v) Settings.CandyFastAttack = v end)
UI:addToggle(tab, "Auto Buso Haki", false, function(v) Settings.CandyBuso = v end)

-- ===================== UI: FARM HỘP QUÀ =====================
UI:addLabel(tab, "FARM HỘP QUÀ (3 hits → Sweet Thief)")
UI:addToggle(tab, "Bật Auto Farm Hộp Quà", false, function(v) Settings.CandyBoxFarm = v end)
UI:addToggle(tab, "Auto đánh Sweet Thief", true, function(v) Settings.CandyKillSweet = v end)
UI:addToggle(tab, "Auto nhặt kẹo rơi", true, function(v) Settings.CandyPickup = v end)
UI:addSlider(tab, "Tốc độ đánh hộp", 1, 12, 6, function(v) Settings.CandyHitSpeed = v end)

-- ===================== UI: AUTO HOP SERVER =====================
UI:addLabel(tab, "AUTO HOP SERVER")
UI:addToggle(tab, "Hop khi hết quái/hộp", true, function(v) Settings.CandyHopNoMob = v end)
UI:addToggle(tab, "Hop theo thời gian", true, function(v) Settings.CandyHopTime = v end)
UI:addSlider(tab, "Hop sau (phút)", 1, 30, 6, function(v) Settings.CandyHopMinutes = v end)
UI:addSlider(tab, "Hopper nếu < quái", 0, 10, 1, function(v) Settings.CandyMinMobs = v end)

-- ===================== UI: TRẠNG THÁI =====================
UI:addLabel(tab, "TRẠNG THÁI")
local statusBox = UI:addParagraph(tab, "Candy Farm", "Đang tắt")
local counterBox = UI:addParagraph(tab, "Bộ đếm", "Boxes: 0 | Kills: 0 | Candy: ?")

-- ===================== HELPERS CHUNG =====================
local function targetMonsters()
    local t = Settings.CandyTarget or "Candy Pirate + Snow Demon"
    if t == "Candy Pirate + Snow Demon" then return { "Candy Pirate", "Snow Demon" } end
    return { t }
end

local function matchesAny(enemy, names)
    for _, n in ipairs(names) do
        if Hub.normalizeMonsterName(enemy.Name) == Hub.normalizeMonsterName(n) then
            return true
        end
    end
    return false
end

local function getCandyCount()
    local ok, n = pcall(function() return Hub.getMaterialCount("Candy") end)
    if ok and n and n > 0 then return n end
    local data = Hub.getData()
    local candy = data and data:FindFirstChild("Candy")
    if candy and candy.Value then return candy.Value end
    local names = { "Candy", "HalloweenCandy", "CandyCane" }
    if data then
        for _, nm in ipairs(names) do
            local c = data:FindFirstChild(nm)
            if c and c.Value then return c.Value end
        end
    end
    return 0
end

-- equip kiếm (Dragonheart) hoặc weapon weapon
local function equipSword()
    local char = Hub.getCharacter()
    local bp = Player and Player.Backpack
    if not char or not bp or not char:FindFirstChild("Humanoid") then return end
    if char:FindFirstChildOfClass("Tool") then return end
    local orders = { "Dragonheart", "Triple Katana", "Saber", "Katana", "Cutlass" }
    for _, w in ipairs(orders) do
        local tool = bp:FindFirstChild(w)
        if tool then char.Humanoid:EquipTool(tool) return end
    end
    -- fallback: bất kỳ tool loại Sword
    for _, v in pairs(bp:GetChildren()) do
        if v:IsA("Tool") and v.ToolTip == "Sword" then
            char.Humanoid:EquipTool(v)
            return
        end
    end
end

-- một nhát đánh (Activate + click)
local function doHit()
    local char = Hub.getCharacter()
    local eq = char and char:FindFirstChildOfClass("Tool")
    if eq then pcall(function() eq:Activate() end) end
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
        task.wait(0.05)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
    end)
end

local function getBoxFolder()
    return Workspace:FindFirstChild("ChristmasGiftBoxes")
end

local function getAllBoxes()
    local f = getBoxFolder()
    if not f then return {} end
    local list = {}
    for _, gb in ipairs(f:GetChildren()) do
        if gb:IsA("Model") then table.insert(list, gb) end
    end
    return list
end

local function boxRoot(gb)
    return gb:FindFirstChild("Core") or gb:FindFirstChild("RootPart") or gb:FindFirstChild("BoxBody")
end

local function nearestIdleBox()
    local hrp = Hub.getHRP()
    if not hrp then return nil end
    local best, bestDist
    for _, gb in ipairs(getAllBoxes()) do
        if (gb:GetAttribute("GiftBoxState") or "Idle") == "Idle" then
            local root = boxRoot(gb)
            if root then
                local d = (root.Position - hrp.Position).Magnitude
                if not bestDist or d < bestDist then best, bestDist = gb, d end
            end
        end
    end
    return best
end

local function findSweetThief()
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return nil end
    for _, e in ipairs(enemies:GetChildren()) do
        if e.Name == "Sweet Thief" then
            local hum = e:FindFirstChild("Humanoid")
            if hum and hum.Health > 0 then return e end
        end
    end
    return nil
end

local function findCandyDrops()
    local drops = {}
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Tool") then
            local nm = v.Name:lower()
            if nm:find("candy") or nm:find("sweet") or nm:find("lollipop") or nm:find("gift") or nm:find("present") then
                table.insert(drops, v)
            end
        end
    end
    return drops
end

local function hopServer(reason)
    pcall(function()
        Hub.Notify("Candy", "Hop server: " .. tostring(reason), 4)
        task.wait(0.6)
        TeleportService:Teleport(game.PlaceId, Player)
    end)
end

-- ===================== STATS =====================
local boxesOpened = 0
local kills = 0
local serverStart = os.clock()

-- ===================== LOOP: FARM HỘP QUÀ =====================
task.spawn(function()
    while task.wait() do
        if Settings.CandyBoxFarm then
            pcall(function()
                equipSword()
                if Settings.CandyBuso and not Hub.getCharacter():FindFirstChild("HasBuso") then
                    Hub.Invoke("Buso")
                end
                -- ưu tiên: giết Sweet Thief đang tồn tại
                if Settings.CandyKillSweet then
                    local sweet = findSweetThief()
                    if sweet then
                        local ehrp = sweet:FindFirstChild("HumanoidRootPart")
                        local hum = sweet:FindFirstChild("Humanoid")
                        if ehrp and hum then
                            statusBox.Set({ Content = "Đánh Sweet Thief..." })
                            for _ = 1, 40 do
                                if hum.Health <= 0 then kills = kills + 1 break end
                                Hub.TP(ehrp.CFrame * CFrame.new(0, 3, 5))
                                task.wait(0.1)
                                local hrp = Hub.getHRP()
                                if hrp then
                                    hrp.CFrame = CFrame.lookAt(hrp.Position, ehrp.Position) * CFrame.new(0, 0, 5)
                                end
                                task.wait(0.1)
                                doHit()
                                task.wait(0.15)
                            end
                        end
                    end
                end
                -- nhặt drop
                if Settings.CandyPickup then
                    for _, drop in ipairs(findCandyDrops()) do
                        local handle = drop:FindFirstChild("Handle")
                        if handle then
                            Hub.TP(handle.CFrame)
                            task.wait(0.4)
                            doHit()
                            task.wait(0.3)
                        end
                    end
                end
                -- mở hộp
                local box = nearestIdleBox()
                if box then
                    local root = boxRoot(box)
                    if root then
                        statusBox.Set({ Content = "Mở hộp quà..." })
                        local hrp = Hub.getHRP()
                        if hrp then
                            hrp.CFrame = root.CFrame * CFrame.new(0, 1, 3)
                            task.wait(0.4)
                            hrp.CFrame = CFrame.lookAt(hrp.Position, root.Position) * CFrame.new(0, 0, 3)
                            task.wait(0.3)
                        end
                        local speed = tonumber(Settings.CandyHitSpeed) or 6
                        local hits = box:GetAttribute("GiftBoxHits") or 0
                        local need = 3 - hits
                        for i = 1, math.max(need, 4) do
                            -- dừng nếu đã mở
                            if (box:GetAttribute("GiftBoxState") or "Idle") ~= "Idle" then break end
                            doHit()
                            if i % 2 == 0 then task.wait(0.1 / speed) end
                            task.wait(0.08)
                        end
                        task.wait(1.5)
                        if (box:GetAttribute("GiftBoxState") or "Idle") ~= "Idle" then
                            boxesOpened = boxesOpened + 1
                        end
                    end
                else
                    statusBox.Set({ Content = "Không còn hộp Idle — hop server." })
                end
            end)
        end
        counterBox.Set({ Content = string.format("Boxes: %d | Kills: %d | Candy: %d", boxesOpened, kills, getCandyCount()) })
        task.wait(0.1)
    end
end)

-- ===================== LOOP: FARM QUÁI (quest) =====================
local function getQuestTitle()
    local gui = Player and Player.PlayerGui
    local main = gui and gui:FindFirstChild("Main")
    local quest = main and main:FindFirstChild("Quest")
    if quest and quest.Visible then
        local c = quest:FindFirstChild("Container")
        local qt = c and c:FindFirstChild("QuestTitle")
        local t = qt and qt:FindFirstChild("Title")
        if t and t.Text and t.Text ~= "" then return t.Text end
    end
    return nil
end

local function findNPC(npcName)
    local npcs = Workspace:FindFirstChild("NPCs")
    if npcs then
        for _, npc in pairs(npcs:GetChildren()) do
            if npc.Name == npcName and npc:FindFirstChild("HumanoidRootPart") then return npc end
        end
    end
    for _, npc in pairs(Workspace:GetDescendants()) do
        if npc.Name == npcName and npc:FindFirstChild("HumanoidRootPart") then return npc end
    end
    return nil
end

local lockedTarget = nil
task.spawn(function()
    while task.wait() do
        if Settings.CandyFarm and not Settings.CandyBoxFarm then
            pcall(function()
                local char = Hub.getCharacter()
                local bp = Player and Player.Backpack
                if char and bp and not char:FindFirstChildOfClass("Tool") then
                    for _, v in pairs(bp:GetChildren()) do
                        if v:IsA("Tool") and v.ToolTip == (Settings.WeaponType or "Melee") then
                            char.Humanoid:EquipTool(v)
                            break
                        end
                    end
                end
                if Settings.CandyBuso and not char:FindFirstChild("HasBuso") then
                    Hub.Invoke("Buso")
                end
                statusBox.Set({ Content = "Farm quái candy..." })
                local names = targetMonsters()
                if Settings.CandyAoE then
                    local hrp = Hub.getHRP()
                    if hrp then
                        for _, enemy in ipairs(Hub.getAllEnemies()) do
                            local hum = enemy:FindFirstChild("Humanoid")
                            local ehrp = enemy:FindFirstChild("HumanoidRootPart")
                            if hum and hum.Health > 0 and ehrp and matchesAny(enemy, names) then
                                pcall(function()
                                    ehrp.CanCollide = false
                                    ehrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                                    ehrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -3)
                                end)
                            end
                        end
                        Hub.Click()
                        Hub.Click()
                    end
                else
                    local hum = lockedTarget and lockedTarget:FindFirstChild("Humanoid")
                    if not lockedTarget or not lockedTarget.Parent or not hum or hum.Health <= 0 then
                        lockedTarget = nil
                        for _, enemy in ipairs(Hub.getAllEnemies()) do
                            local eh = enemy:FindFirstChild("Humanoid")
                            if eh and eh.Health > 0 and matchesAny(enemy, names) then lockedTarget = enemy; break end
                        end
                    end
                    local ehrp = lockedTarget and lockedTarget:FindFirstChild("HumanoidRootPart")
                    if ehrp then
                        Hub.TP(ehrp.CFrame * CFrame.new(0, 8, 0))
                        task.wait(0.05)
                        Hub.Click()
                        Hub.Click()
                        kills = kills + 1
                    end
                end
            end)
            task.wait(0.05)
        else
            lockedTarget = nil
        end
        task.wait(0.05)
    end
end)

-- ===================== LOOP: QUEST =====================
task.spawn(function()
    while task.wait() do
        if Settings.CandyQuest and Settings.CandyFarm and not Settings.CandyBoxFarm then
            pcall(function()
                local lvl = Hub.getLevel()
                local monster = lvl < 2425 and "Candy Pirate" or "Snow Demon"
                local title = getQuestTitle()
                local onQuest = title and title:find(monster, 1, true) ~= nil
                if not onQuest then
                    local npc = findNPC("Candy Cane Quest Giver")
                    if npc then
                        Hub.TP(npc.HumanoidRootPart.CFrame)
                        task.wait(0.3)
                        Hub.Invoke("AbandonQuest")
                        task.wait(0.2)
                        Hub.Invoke("StartQuest", "CandyQuest1", lvl < 2425 and 1 or 2)
                        Hub.Invoke("SetSpawnPoint")
                        Hub.Notify("Candy Quest", monster, 3)
                    end
                end
            end)
            task.wait(0.05)
        end
        task.wait(0.05)
    end
end)

-- ===================== LOOP: HOP SERVER =====================
task.spawn(function()
    while task.wait(2) do
        if Settings.CandyFarm or Settings.CandyBoxFarm then
            local elapsedMin = (os.clock() - serverStart) / 60
            -- hop khi không còn hộp Idle (nếu đang farm hộp)
            if Settings.CandyHopNoMob and Settings.CandyBoxFarm then
                if #getAllBoxes() == 0 then
                    serverStart = os.clock()
                    hopServer("không còn hộp")
                end
            end
            if Settings.CandyHopTime and elapsedMin >= (tonumber(Settings.CandyHopMinutes) or 6) then
                serverStart = os.clock()
                hopServer("hết " .. tostring(Settings.CandyHopMinutes) .. " phút")
            end
        end
        task.wait(1)
    end
end)

-- ===================== RESET STATS KHI BẬT =====================
local prevOn = false
local prevBox = false
task.spawn(function()
    while task.wait(1) do
        local on = Settings.CandyFarm or Settings.CandyBoxFarm
        if on and not prevOn then
            kills = 0
            boxesOpened = 0
            serverStart = os.clock()
        end
        prevOn = on
        prevBox = Settings.CandyBoxFarm
    end
end)

]==])

_load([==[
--[[ Module: BOUNTY HUNTER TRAINING
     FPS Boost + Combat Training (Melee/Sword) + PvP Training (follow/aim/combo).
     Self-contained; does not touch other modules. ]]
local Hub = getgenv().BFHub
local GEN = Hub.generation()
local UI = Hub.UI
local Settings = Hub.Settings
local Workspace = Hub.Services.Workspace
local Players = Hub.Services.Players
local RunService = Hub.Services.RunService

local nearestPlayerToMe  -- forward declaration (assigned later)
local getOpponent        -- forward declaration (assigned later, used by combat loop)
local lockedOpponent     -- forward declaration (assigned later)
local isValidTarget      -- forward declaration (assigned later, used by combat loop)
local aimAtTarget        -- forward declaration (assigned later, used by doCombo)
local setAimPoint        -- forward declaration (assigned later, used by doCombo)
local installSilentAim   -- forward declaration (assigned later, used by toggles)
local releaseAim         -- forward declaration (assigned later, used by toggles)
local sharedState = { healing = false, flyGoal = nil }
local combatShared = { target = nil, lastRaceAt = 0 }  -- updated each PvP tick, read by aim/haki helpers

-- ===================================================================
-- GAME API (verified by decompiling Blox Fruits client scripts)
--   Buso (armament haki): Remotes.CommF_:InvokeServer("Buso")
--   Ken  (observation haki): Remotes.CommE:FireServer("Ken", enabled)
--   Race ability (V4 etc.): Remotes.CommE:FireServer("ActivateAbility")
--   Real keybinds: E = Ken, J = Buso, T = race. The old code pressed T for
--   Ken, which actually triggers the race ability -> that is why auto-Ken
--   never worked.
-- ===================================================================
local RS = Hub.Services.ReplicatedStorage
local remotes = RS and RS:FindFirstChild("Remotes")
local CommF_ = remotes and remotes:FindFirstChild("CommF_")
local CommE = remotes and remotes:FindFirstChild("CommE")

local function refreshRemotes()
    if not (CommF_ and CommF_.Parent) then
        remotes = remotes or (RS and RS:FindFirstChild("Remotes"))
        CommF_ = remotes and remotes:FindFirstChild("CommF_") or CommF_
    end
    if not (CommE and CommE.Parent) then
        remotes = remotes or (RS and RS:FindFirstChild("Remotes"))
        CommE = remotes and remotes:FindFirstChild("CommE") or CommE
    end
end

local function hasBuso()
    local char = Hub.getCharacter()
    return char ~= nil and char:FindFirstChild("HasBuso") ~= nil
end

local function isKenActive()
    local ok, g = pcall(function() return require(RS.Global) end)
    if ok and type(g) == "table" and g.OM then
        return g.OM.active == true
    end
    return false
end

local lastBusoAt, lastKenAt = 0, 0

local function enableBuso()
    if hasBuso() then return true end
    refreshRemotes()
    if not CommF_ then return false end
    local ok = pcall(function() return CommF_:InvokeServer("Buso") end)
    lastBusoAt = os.clock()
    return ok
end

local function setKen(on)
    refreshRemotes()
    if not CommE then return false end
    local ok = pcall(function() CommE:FireServer("Ken", on and true or false) end)
    lastKenAt = os.clock()
    return ok
end

local function ensureBusoAndKen()
    if not Settings.BHT_AutoHaki then return end
    -- Buso: re-apply when the tag disappears (server removes it after death/buff end)
    if Settings.BHT_AutoBuso and not hasBuso() and (os.clock() - lastBusoAt) > 1 then
        enableBuso()
    end
    -- Ken: keep it on. Toggle only, so avoid spamming the remote every frame.
    if Settings.BHT_AutoKen and (os.clock() - lastKenAt) > 3 then
        if not isKenActive() then setKen(true) end
    end
end

local function tryRaceAbility()
    if not Settings.BHT_AutoRace then return end
    refreshRemotes()
    if not CommE then return end
    -- ActivateAbility toggles the race (V3/V4). Only fire it when the player is
    -- actually in a V3/V4 race and not already transformed.
    local char = Hub.getCharacter()
    if not char then return end
    if char:FindFirstChild("RaceTransformed") then return end
    if (os.clock() - (combatShared.lastRaceAt or 0)) < 8 then return end
    local ok = pcall(function() CommE:FireServer("ActivateAbility") end)
    if ok then combatShared.lastRaceAt = os.clock() end
end

-- Forward declarations (assigned later). Must exist before getOpponent uses them.
local aggro = { name = nil, expire = 0 }
local engage = { target = nil, lastHp = nil, lastDmg = 0 }
local lastSelfHP = nil

local tab = UI:addTab("Bounty")
local advTab = UI:addTab("Advanced")

-- ===================================================================
-- 1. FPS BOOST (aggressive -> flat gray, remove everything visual)
-- ===================================================================
UI:addLabel(tab, "1. FPS BOOST")

local function applyFPSBoost()
    local Lighting = game:GetService("Lighting")
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.Brightness = 3
        Lighting.ClockTime = 12
        Lighting.FogEnd = 1e6
        Lighting.FogStart = 0
        Lighting.FogColor = Color3.fromRGB(160, 160, 160)
        Lighting.Ambient = Color3.fromRGB(200, 200, 200)
        Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        Lighting.ExposureCompensation = 0
        Lighting.ShadowSoftness = 0
    end)
    -- wipe every sky/atmosphere/effect
    for _, v in pairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Sky") or v:IsA("Clouds") or v:IsA("BloomEffect") then
            pcall(function() v:Destroy() end)
        end
    end
    local toDelete = {}
    local toFlat = {}
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles")
            or v:IsA("Trail") or v:IsA("Beam") or v:IsA("Explosion") or v:IsA("Highlight") then
            pcall(function() v.Enabled = false end)
        elseif v:IsA("PointLight") or v:IsA("SpotLight") or v:IsA("SurfaceLight") then
            pcall(function() v:Destroy() end)
        elseif v:IsA("Decal") or v:IsA("Texture") or v:IsA("SurfaceAppearance") then
            pcall(function() v:Destroy() end)
        elseif v:IsA("SpecialMesh") or v:IsA("MeshPart") then
            if v:IsA("SpecialMesh") then pcall(function() v:Destroy() end) end
        elseif v:IsA("BasePart") then
            local hum = v:FindFirstChildOfClass("Humanoid") or v.Parent and v.Parent:FindFirstChildOfClass("Humanoid")
            if not hum then
                -- flatten everything to flat gray "minecraft" look
                table.insert(toFlat, v)
            end
        end
    end
    for _, v in ipairs(toFlat) do
        pcall(function()
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
            if v:IsA("MeshPart") then v.TextureID = "" end
        end)
    end
    for _, v in ipairs(toDelete) do
        pcall(function() v:Destroy() end)
    end
    pcall(function()
        local Terrain = Workspace:FindFirstChildOfClass("Terrain")
        if Terrain then
            Terrain.WaterWaveSize = 0
            Terrain.WaterWaveSpeed = 0
            Terrain.WaterReflectance = 0
            Terrain.WaterTransparency = 1
            Terrain.Decoration = false
        end
    end)
end

UI:addToggle(tab, "FPS Boost (gray / lowest)", false, function(v) Settings.BHT_FPS = v end)
UI:addButton(tab, "Apply FPS Boost now", function()
    pcall(applyFPSBoost)
    Hub.Notify("FPS Boost", "Applied flat gray low graphics.", 3)
end)
UI:addParagraph(tab, "Note", "One-way: removed effects/textures are not restored.")

task.spawn(function()
    while Hub.alive(GEN) and task.wait(20) do
        if Settings.BHT_FPS then pcall(applyFPSBoost) end
    end
end)

-- ===================================================================
-- 2. COMBAT TRAINING (Melee + Sword)
-- ===================================================================
UI:addLabel(tab, "2. COMBAT TRAINING")
UI:addParagraph(tab, "Combo order", "1) Melee   ->   2) Sword")

local hakiBox = UI:addParagraph(tab, "Haki", "Buso: -   Ken: -")
local raceBox = UI:addParagraph(tab, "Race / V4", "Race: -   V4: -   Rage: -")
local cdBox = UI:addParagraph(tab, "Cooldowns", "Melee: ready   Sword: ready")

UI:addToggle(tab, "Combat Training (Melee + Sword)", false, function(v) Settings.BHT_Combat = v end)
UI:addToggle(tab, "Use Skills Z/X/C", false, function(v) Settings.BHT_Skills = v end)
UI:addSlider(advTab, "Melee cooldown", 0.1, 3, 0.5, function(v) Settings.BHT_MeleeCD = v end)
UI:addSlider(advTab, "Sword cooldown", 0.1, 3, 0.5, function(v) Settings.BHT_SwordCD = v end)
UI:addSlider(advTab, "Skill cooldown", 0.5, 15, 5, function(v) Settings.BHT_SkillCD = v end)
UI:addToggle(tab, "Auto Buso (during training)", false, function(v) Settings.BHT_AutoBuso = v end)
UI:addToggle(tab, "Auto Ken (during training)", false, function(v) Settings.BHT_AutoKen = v end)

local meleeLast, swordLast = 0, 0

local function equipTool(tip)
    local char = Hub.getCharacter()
    local bp = Hub.Player and Hub.Player.Backpack
    if not char or not bp or not char:FindFirstChild("Humanoid") then return nil end
    local held = char:FindFirstChildOfClass("Tool")
    if held and held.ToolTip == tip then return held end
    for _, v in pairs(bp:GetChildren()) do
        if v:IsA("Tool") and v.ToolTip == tip then
            char.Humanoid:EquipTool(v)
            return v
        end
    end
    return nil
end

-- Per-weapon skill cooldowns (Z/X/C)
local skillLast = {}
local SKILL_KEYS = { "Z", "X", "C" }

local function skillReady(prefix, key)
    local cd = Settings.BHT_SkillCD or 5
    return (os.clock() - (skillLast[prefix .. "_" .. key] or 0)) >= cd
end

-- true if at least one skill of this weapon is off cooldown
local function phaseHasSkill(prefix)
    for _, key in ipairs(SKILL_KEYS) do
        if skillReady(prefix, key) then return true end
    end
    return false
end

-- next off-cooldown skill of this weapon (Z -> X -> C), or nil
local function nextPhaseSkill(prefix)
    for _, key in ipairs(SKILL_KEYS) do
        if skillReady(prefix, key) then return key end
    end
    return nil
end

-- Combo state machine: strict sequence, one action at a time.
local combatState = { target = nil, hpBefore = nil, confirmed = false, since = 0 }
local comboPhase = "Melee"
local skillBusyUntil = 0

-- Attack via executor natives. VirtualInputManager mouse events are ignored by
-- the Roblox client (verified: SendMouseButtonEvent does nothing), while Volt's
-- mouse1click / keypress hit the real input pipeline and register M1 + skills.
local fnMouse1 = getgenv().mouse1click
local fnKeyPress = getgenv().keypress

local function fireClick()
    if fnMouse1 then
        pcall(fnMouse1)
    else
        Hub.Click()
    end
end

local function fireKey(key)
    local code = Enum.KeyCode[key]
    if fnKeyPress and code then
        pcall(fnKeyPress, code.Value)
    else
        Hub.pressKey(key)
    end
end

local function doCombo(targetHum, targetName)
    if not targetHum then return nil end
    local now = os.clock()

    -- point the camera + click ray at the target right before firing
    local tchar = targetHum.Parent
    local thrp = tchar and tchar:FindFirstChild("HumanoidRootPart")
    if thrp then
        local plr = Players:FindFirstChild(tchar.Name)
        if plr then pcall(function() aimAtTarget(plr) end) end
    end

    if combatState.target ~= targetName then
        combatState.target = targetName
        combatState.hpBefore = targetHum.Health
        combatState.confirmed = false
        combatState.since = now
        comboPhase = "Melee"
        skillBusyUntil = 0
    end

    -- detect damage dealt since last sample
    if combatState.hpBefore and targetHum.Health < combatState.hpBefore then
        combatState.confirmed = true
    end
    combatState.hpBefore = targetHum.Health

    -- equip current phase weapon (fallback to the other if missing)
    if not equipTool(comboPhase) then
        comboPhase = (comboPhase == "Melee") and "Sword" or "Melee"
        if not equipTool(comboPhase) then return nil end
    end

    -- 1) normal attack (respects its own cooldown)
    local lastFor = (comboPhase == "Melee") and meleeLast or swordLast
    local cdFor = (comboPhase == "Melee") and (Settings.BHT_MeleeCD or 0.5) or (Settings.BHT_SwordCD or 0.5)
    if now - lastFor >= cdFor then
        fireClick()
        if comboPhase == "Melee" then meleeLast = now else swordLast = now end
    end

    -- 2) skills one at a time. Use them once damage is confirmed OR after a short
    --    grace period (so skills still fire if normal hits keep missing).
    local canSkill = combatState.confirmed or (now - combatState.since >= 3)
    if Settings.BHT_Skills and canSkill and now >= skillBusyUntil then
        local key = nextPhaseSkill(comboPhase)
        if key then
            fireKey(key)
            skillLast[comboPhase .. "_" .. key] = os.clock()
            skillBusyUntil = now + 0.25  -- space skills out, one per 0.25s
        else
            -- this weapon's skills are all on cooldown: switch if the other is ready
            local other = (comboPhase == "Melee") and "Sword" or "Melee"
            if nextPhaseSkill(other) then comboPhase = other end
        end
    end
    return comboPhase
end

local function doHaki()
    local char = Hub.getCharacter()
    if not char then return end
    -- Buso (armament) via the real remote, and Ken (observation) via CommE.
    -- Do NOT press T here: T is the race ability, not Ken (verified by decompile).
    if Settings.BHT_AutoBuso and not char:FindFirstChild("HasBuso") then
        enableBuso()
    end
    if Settings.BHT_AutoKen then
        ensureBusoAndKen()
    end
end

-- Anti-Stun: neutralise stun effects from enemy skills
UI:addToggle(tab, "Anti-Stun", true, function(v) Settings.BHT_AntiStun = v end)

local function clearStun()
    local char = Hub.getCharacter()
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum then return end

    -- stun symptoms (PlatformStand / ragdoll states / frozen / seated)
    local state = hum:GetState()
    local stunned = hum.PlatformStand or hum.Sit
        or state == Enum.HumanoidStateType.Physics
        or state == Enum.HumanoidStateType.FallingDown
        or state == Enum.HumanoidStateType.Ragdoll
        or state == Enum.HumanoidStateType.PlatformStanding
        or (hrp and hrp.Anchored)
        or hum.WalkSpeed < 1
    if not stunned then return end

    pcall(function()
        hum.PlatformStand = false
        if hum.Sit then hum.Sit = false end
        if hrp and hrp.Anchored then hrp.Anchored = false end
        hum.WalkSpeed = 16
        hum.JumpPower = 50
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        hum:ChangeState(Enum.HumanoidStateType.Running)
        -- drop stun movers / welds
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BodyPosition") or v:IsA("BodyGyro") or v:IsA("BodyAngularVelocity")
                or v.Name:lower():find("stun") or v.Name:lower():find("ragdoll") then
                pcall(function() v:Destroy() end)
            end
        end
    end)
end

task.spawn(function()
    while Hub.alive(GEN) and task.wait(0.15) do
        if Settings.BHT_AntiStun ~= false then pcall(clearStun) end
    end
end)

-- Unseat: press Space when stuck sitting on a chair/seat
UI:addToggle(tab, "Auto Unseat (Space)", true, function(v) Settings.BHT_Unseat = v end)
task.spawn(function()
    while Hub.alive(GEN) and task.wait(0.3) do
        if Settings.BHT_Unseat ~= false then
            pcall(function()
                local char = Hub.getCharacter()
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum and hum.Sit then
                    Hub.pressKey("Space", 0.1)
                    hum.Sit = false          -- reliable unseat
                    hum.Jump = true
                end
            end)
        end
    end
end)

task.spawn(function()
    while Hub.alive(GEN) and task.wait() do
        -- don't fight over doCombo with the PvP loop
        if Settings.BHT_Combat and not Settings.BHT_AutoPvP then
            pcall(function()
                -- prefer an enemy PLAYER, fall back to an NPC only if none.
                -- Only players go through isValidTarget (level >= 2000, outside safe zone).
                local plr
                if Settings.BHT_ApplyFiltersToCombat then
                    plr = (getOpponent())
                else
                    plr = lockedOpponent or nearestPlayerToMe()
                end
                local targetModel, targetName, hum, ehrp
                if plr and plr.Character then
                    local candidateHum = plr.Character:FindFirstChildOfClass("Humanoid")
                    local candidateHrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    local hrp0 = Hub.getHRP()
                    local okTarget = (candidateHum and candidateHrp and candidateHum.Health > 0)
                    if okTarget and hrp0 and Settings.BHT_ApplyFiltersToCombat then
                        okTarget = isValidTarget(plr, hrp0)
                    end
                    if okTarget then
                        targetModel = plr.Character
                        targetName = plr.Name
                        hum = candidateHum
                        ehrp = candidateHrp
                    end
                end
                if not (hum and ehrp) then
                    local npc = Hub.nearestEnemy(nil)
                    if npc then
                        targetModel = npc
                        targetName = npc.Name
                        hum = npc:FindFirstChildOfClass("Humanoid")
                        ehrp = npc:FindFirstChild("HumanoidRootPart")
                    end
                end
                if hum and ehrp then
                    local hrp = Hub.getHRP()
                    if hrp and (ehrp.Position - hrp.Position).Magnitude > 10 then
                        hrp.CFrame = ehrp.CFrame * CFrame.new(0, 6, 0)
                    end
                    doCombo(hum, targetName)
                end
                doHaki()
            end)
        end
        task.wait(0.03)
    end
end)

-- V4 rage scan (best-effort, cached)
local rageValue = nil
local function readV4Rage()
    if rageValue and rageValue.Parent then return rageValue.Value end
    rageValue = nil
    local function scan(root)
        if not root then return end
        for _, v in pairs(root:GetDescendants()) do
            if v:IsA("NumberValue") and v.Name:lower():find("rage") then
                rageValue = v
                return
            end
        end
    end
    scan(Hub.getCharacter())
    scan(Hub.Player and Hub.Player.PlayerGui)
    return rageValue and rageValue.Value or nil
end

task.spawn(function()
    local rageTimer = 0
    while Hub.alive(GEN) and task.wait(0.5) do
        pcall(function()
            local char = Hub.getCharacter()
            local buso = (char and char:FindFirstChild("HasBuso")) and "ON" or "off"
            local ken = (char and (char:FindFirstChild("HasKen") or char:FindFirstChild("Ken"))) and "ON" or "off"
            hakiBox.Set({ Content = "Buso: " .. buso .. "   Ken: " .. ken })

            local v4 = (char and char:FindFirstChild("RaceTransformed")) and "V4 ACTIVE" or "inactive"
            rageTimer = rageTimer + 0.5
            local rage = "-"
            if rageTimer >= 3 then
                rageTimer = 0
                local r = readV4Rage()
                if r then rage = tostring(math.floor(r)) end
            end
            raceBox.Set({ Content = "Race: " .. Hub.getRaceName() .. " V" .. tostring(Hub.getRaceVersion()) .. "   " .. v4 .. "   Rage: " .. rage })

            local now = os.clock()
            local mLeft = math.max(0, (Settings.BHT_MeleeCD or 0.5) - (now - meleeLast))
            local sLeft = math.max(0, (Settings.BHT_SwordCD or 0.5) - (now - swordLast))
            local zLeft = math.max(0, (Settings.BHT_SkillCD or 5) - (now - (skillLast[comboPhase .. "_Z"] or 0)))
            local sk = Settings.BHT_Skills and ("sk ON (" .. comboPhase .. " Z in " .. string.format("%.0fs", zLeft) .. ")") or "sk OFF"
            cdBox.Set({ Content = string.format("Melee: %.1fs  Sword: %.1fs  | %s", mLeft, sLeft, sk) })
        end)
    end
end)

-- ===================================================================
-- 3. PVP TRAINING (target -> follow -> aim -> combo)
-- ===================================================================
UI:addLabel(tab, "3. PVP TRAINING")

local pvpBox = UI:addParagraph(tab, "PvP", "Level check: -")
local targetBox = UI:addParagraph(tab, "Target", "No opponent")
local debugBox = UI:addParagraph(tab, "Debug", "speed: 0  dist: -")
local safeBox = UI:addParagraph(tab, "SafeZone debug", "zones: ?  nearest: ?")
local sessionBox = UI:addParagraph(tab, "Session (5 min)", "Not started")

local pvpSession = { active = false, start = 0, deaths = 0, bounty0 = nil, lastDead = false, kills = 0 }

local function getBounty()
    local ls = Hub.Player and Hub.Player:FindFirstChild("leaderstats")
    local b = ls and (ls:FindFirstChild("Bounty/Honor") or ls:FindFirstChild("Bounty"))
    if b then return b.Value end
    local data = Hub.getData()
    if data then
        local b2 = data:FindFirstChild("Bounty")
        if b2 then return b2.Value end
    end
    return nil
end

-- Safe zone: game marks each player with an `InSafeZone` attribute (replicated to
-- every client). That is the authoritative signal. Fall back to geometric check
-- against _WorldOrigin.SafeZones (note the leading underscore) when the attribute
-- is missing or not yet replicated.
local SAFE_RADIUS = 400
local safeParts, safeCacheT, safeScannedOnce = {}, 0, false

local function gatherSafeParts()
    local now = os.clock()
    if safeScannedOnce and (now - safeCacheT) < 10 then return safeParts end
    safeCacheT = now
    safeScannedOnce = true
    safeParts = {}
    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
        or Workspace:FindFirstChild("WorldOrigin")
    local safeZones = worldOrigin and worldOrigin:FindFirstChild("SafeZones")
    if safeZones then
        for _, child in pairs(safeZones:GetChildren()) do
            if child:IsA("BasePart") then table.insert(safeParts, child) end
        end
    end
    Hub._safeZoneCount = #safeParts
    return safeParts
end

local function distToNearestSafeZone(pos)
    local nearest = math.huge
    for _, part in ipairs(gatherSafeParts()) do
        if part.Parent then
            local d = (part.Position - pos).Magnitude
            if d < nearest then nearest = d end
        end
    end
    return nearest
end

-- Returns (inSafeZone, source) where source is "attr" | "dist" | "none"
local function playerSafeInfo(plr)
    if not plr then return false, "none" end
    local attr = plr:GetAttribute("InSafeZone")
    if attr ~= nil then
        return attr == true, "attr"
    end
    local char = plr.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false, "none" end
    return distToNearestSafeZone(hrp.Position) <= SAFE_RADIUS, "dist"
end

local function isInSafeZone(character)
    if not character then return false end
    local plr = Players:GetPlayerFromCharacter(character)
    if plr then
        local safe = playerSafeInfo(plr)
        return safe
    end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    return distToNearestSafeZone(hrp.Position) <= SAFE_RADIUS
end

local function mySafeZone()
    return playerSafeInfo(Hub.Player)
end

-- target blacklist: permanently skip a target that took no damage for 5s
local targetBlacklist = {}  -- [playerName] = true

-- recently defeated: skip for a while so we move on to another target
local defeated = {}  -- [playerName] = expireTime

local function isBlacklisted(plr)
    local now = os.clock()
    local b = targetBlacklist[plr.Name]
    if b and now < b then return true end        -- temporary blacklist (expires)
    local exp = defeated[plr.Name]
    if exp and now < exp then return true end
    return false
end

-- Blox Fruits replicates other players' stats under player.Data (Level is an
-- IntValue). Data may arrive a moment after the character spawns, so cache the
-- last known level per player instead of returning nil forever.
local levelCache = {}      -- [playerName] = number
local levelCacheT = {}     -- [playerName] = os.clock() of last successful read
local LEVEL_CACHE_TTL = 30

local function getPlayerLevel(plr)
    if not plr then return nil end
    local data = plr:FindFirstChild("Data")
    local lvl = data and data:FindFirstChild("Level")
    if lvl then
        levelCache[plr.Name] = lvl.Value
        levelCacheT[plr.Name] = os.clock()
        return lvl.Value
    end
    local ls = plr:FindFirstChild("leaderstats")
    local l2 = ls and ls:FindFirstChild("Level")
    if l2 then
        levelCache[plr.Name] = l2.Value
        levelCacheT[plr.Name] = os.clock()
        return l2.Value
    end
    -- fallback to last cached value within TTL
    local cached = levelCache[plr.Name]
    if cached and (os.clock() - (levelCacheT[plr.Name] or 0)) < LEVEL_CACHE_TTL then
        return cached
    end
    return nil  -- never seen yet
end

lockedOpponent = nil

-- read a player's bounty (leaderstats["Bounty/Honor"])
local function getPlayerBounty(plr)
    local ls = plr:FindFirstChild("leaderstats")
    local b = ls and (ls:FindFirstChild("Bounty/Honor") or ls:FindFirstChild("Bounty"))
    return b and b.Value or 0
end

isValidTarget = function(plr, hrp)
    if not plr or plr == Hub.Player then return false end
    local char = plr.Character
    local phrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")
    if not (phrp and hum and hum.Health > 0) then return false end
    if Settings.BHT_MinLevel then
        local lvl = getPlayerLevel(plr)
        if lvl == nil then return false end          -- level unknown: skip, don't guess
        if lvl < Settings.BHT_MinLevel then return false end
    end
    if Settings.BHT_SkipFriends then
        local ok, isFriend = pcall(function() return Hub.Player:IsFriendsWith(plr.UserId) end)
        if ok and isFriend then return false end
    end
    if Settings.BHT_MinBounty and Settings.BHT_MinBounty > 0 then
        if getPlayerBounty(plr) < Settings.BHT_MinBounty then return false end
    end
    if isInSafeZone(char) then return false end  -- never attack inside a safe zone
    if isBlacklisted(plr) then return false end
    local dist = (phrp.Position - hrp.Position).Magnitude
    if Settings.BHT_MaxDistance and dist > Settings.BHT_MaxDistance then return false end
    return true, dist
end

-- nearest opponent OUTSIDE safe zone, level >= 2000, not blacklisted.
-- Keeps the current target locked until it dies / becomes invalid.
getOpponent = function()
    local hrp = Hub.getHRP()
    if not hrp then return nil end

    -- aggro target (someone just hit us) takes priority
    if aggro.name and os.clock() < aggro.expire then
        local attacker = Players:FindFirstChild(aggro.name)
        if attacker then
            local ok, d = isValidTarget(attacker, hrp)
            if ok then
                lockedOpponent = attacker
                return attacker, d
            end
        end
    end

    if lockedOpponent then
        local ok, d = isValidTarget(lockedOpponent, hrp)
        if ok then return lockedOpponent, d end
        lockedOpponent = nil
    end
    local best, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        local ok, d = isValidTarget(plr, hrp)
        if ok and d < bestDist then best, bestDist = plr, d end
    end
    lockedOpponent = best
    return best, bestDist
end

-- Flight: smooth per-frame CFrame stepping (always moves, never fights physics)
local flightBV = nil  -- kept for a "hover" anchor while attacking
local function setCharCollide(canCollide)
    local char = Hub.getCharacter()
    if not char then return end
    for _, p in pairs(char:GetDescendants()) do
        if p:IsA("BasePart") then pcall(function() p.CanCollide = canCollide end) end
    end
end

local noclipActive = false

-- Speed-capped flight.
-- The old code lerped the HRP toward a goal 500 studs away, which produced huge
-- per-frame position deltas. Blox Fruits' server-side anti-cheat then snaps the
-- character back. We now clamp displacement to a configurable studs/second
-- budget so movement stays inside the accepted range.
local flyPos = nil            -- last smoothed position (nil = snap to current)
local BHT_FLY_STUDS = 120     -- default studs per second

local function getFlyStuds()
    local v = Settings.BHT_FlySpeed
    if type(v) == "number" then
        -- slider is 0.5..3 (multiplier); map to studs/s
        return math.clamp(v, 0.5, 3) * BHT_FLY_STUDS
    end
    return BHT_FLY_STUDS
end

local function flyTo(goalPos, dt)
    local hrp = Hub.getHRP()
    if not hrp then
        flyPos = nil
        return
    end
    pcall(function() hrp.Anchored = false end)

    if not noclipActive then
        pcall(function() setCharCollide(false) end)
        noclipActive = true
    end

    dt = math.clamp(dt or 1 / 60, 1 / 240, 1 / 20)
    local cur = hrp.Position
    local delta = goalPos - cur
    local dist = delta.Magnitude
    if dist < 0.05 then
        flyPos = cur
        local look = (flyPos ~= cur) and flyPos or cur
        pcall(function() hrp.CFrame = CFrame.lookAt(cur, look) end)
        return
    end

    local maxStep = getFlyStuds() * dt
    local step = math.min(dist, maxStep)
    local newPos = cur + delta.Unit * step

    -- face the goal while moving so skills are oriented at the target
    pcall(function()
        hrp.CFrame = CFrame.lookAt(newPos, goalPos)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
    flyPos = newPos
end

-- ===================================================================
-- AUTO AIM (camera-lock, verified in-game)
--
-- Tested live: mousemoveabs / VirtualInputManager do NOT move the Roblox
-- cursor (raw input), and hooking the Mouse metatable __index DEADLOCKS the
-- client in Volt. The working approach, verified at 1-stud accuracy:
--   1. set CameraType = Scriptable so Blox Fruits' CameraController stops
--      overwriting the CFrame every frame,
--   2. drive the camera at the target from RenderStepped.
-- We do NOT touch MouseBehavior. LockCenter snapped the cursor to the centre
-- and broke click-to-attack (M1 never registered). The camera alone orients
-- mouse.Hit because the mouse cursor is wherever it already was, and the
-- centre-of-screen ray follows the camera look vector only when LockCenter
-- is on. Instead we align the camera AND aim the click ray by reading the
-- target's screen position when needed (see doCombo).
-- ===================================================================
local aimState = {
    target = nil,       -- Player
    camPush = nil,      -- RBXScriptConnection (RenderStepped writer)
    savedType = nil,    -- camera type to restore on disable
    active = false,
}

-- Compat shims: the rest of the module and the UI toggles call these.
setAimPoint = function(pos, part)
    aimState.aimPos = pos
end

installSilentAim = function()
    -- no-op trigger only; the real camera lock is engaged by aimAtTarget
    -- when a live target exists, and torn down by releaseAim.
end

local function stopAimPush()
    if aimState.camPush then
        pcall(function() aimState.camPush:Disconnect() end)
        aimState.camPush = nil
    end
end

aimAtTarget = function(target)
    local tchar = target and target.Character
    local thrp = tchar and tchar:FindFirstChild("HumanoidRootPart")
    if not thrp then
        setAimPoint(nil, nil)
        return
    end
    setAimPoint(thrp.Position, thrp)
    aimState.target = target

    local cam = workspace.CurrentCamera
    if not cam then return end

    if not aimState.active then
        aimState.active = true
        aimState.savedType = cam.CameraType
        pcall(function() cam.CameraType = Enum.CameraType.Scriptable end)
        stopAimPush()
        aimState.camPush = Hub.track(RunService.RenderStepped:Connect(function()
            if not Hub.alive(GEN) then return end
            local t = aimState.target
            local h = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
            if not h then return end
            local myHrp = Hub.getHRP()
            if not myHrp then return end
            local base = myHrp.Position + Vector3.new(0, 6, 0)
            pcall(function()
                cam.CFrame = CFrame.lookAt(base, h.Position)
            end)
        end))
    else
        -- keep the target fresh even if the push is already running
        aimState.target = target
    end
end

releaseAim = function()
    aimState.active = false
    aimState.target = nil
    stopAimPush()
    local cam = workspace.CurrentCamera
    if cam then
        pcall(function()
            cam.CameraType = aimState.savedType or Enum.CameraType.Custom
        end)
    end
    setAimPoint(nil, nil)
end

-- Debug readout (updated by the flight loop, throttled)
local debugState = { lastPos = nil, lastT = os.clock(), speed = 0 }
local function updateDebug()
    local hrp = Hub.getHRP()
    if not hrp then return end
    local now = os.clock()
    if debugState.lastPos then
        local moved = (hrp.Position - debugState.lastPos).Magnitude
        local dt = math.max(now - debugState.lastT, 0.001)
        debugState.speed = math.floor(moved / dt)
    end
    debugState.lastPos = hrp.Position
    debugState.lastT = now
end

-- Persistent NoClip toggle (independent of flight)
task.spawn(function()
    while Hub.alive(GEN) and task.wait(0.2) do
        if Settings.BHT_NoClip then
            pcall(function() setCharCollide(false) end)
        end
    end
end)

-- Invisibility ("tÃƒÂ n hÃƒÂ¬nh"): hide local character visuals + effects.
-- NOTE: fully preventing OTHER players from seeing you is server-side and not
-- possible from a client script; this hides your own view and removes effects.
-- Invisibility ("tÃƒÂ n hÃƒÂ¬nh").
-- The old version wrote to Accessory.Enabled (which does not exist) and the
-- nametag block was dead code. Rewritten to:
--   * hide every BasePart locally (LocalTransparencyModifier is client-only)
--   * remove decals/textures/trails/particles/beams
--   * hide nametags + BillboardGuis
--   * restore the ORIGINAL transparency values on disable (we cache once)
-- NOTE: this only affects your own client. Other players still see you because
-- the server owns their view of your character.
local invisCache = nil

local function buildInvisCache(char)
    local cache = { parts = {}, decals = {}, effects = {}, guis = {} }
    for _, v in pairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            cache.parts[v] = v.Transparency
        elseif v:IsA("Decal") or v:IsA("Texture") then
            cache.decals[v] = v.Transparency
        elseif v:IsA("Trail") or v:IsA("ParticleEmitter") or v:IsA("Beam")
            or v:IsA("Fire") or v:IsA("Smoke") or v:IsA("Sparkles") then
            cache.effects[v] = v.Enabled
        elseif v:IsA("BillboardGui") then
            cache.guis[v] = v.Enabled
        end
    end
    return cache
end

local function setInvisible(on)
    local char = Hub.getCharacter()
    if not char then return end
    if on then
        if not invisCache then invisCache = buildInvisCache(char) end
        for part in pairs(invisCache.parts) do
            if part.Parent then
                pcall(function()
                    part.LocalTransparencyModifier = 1
                    part.Transparency = 1
                end)
            end
        end
        for decal in pairs(invisCache.decals) do
            if decal.Parent then pcall(function() decal.Transparency = 1 end) end
        end
        for eff in pairs(invisCache.effects) do
            if eff.Parent then pcall(function() eff.Enabled = false end) end
        end
        for gui in pairs(invisCache.guis) do
            if gui.Parent then pcall(function() gui.Enabled = false end) end
        end
    else
        if not invisCache then return end
        for part, orig in pairs(invisCache.parts) do
            if part.Parent then
                pcall(function()
                    part.LocalTransparencyModifier = 0
                    part.Transparency = orig
                end)
            end
        end
        for decal, orig in pairs(invisCache.decals) do
            if decal.Parent then pcall(function() decal.Transparency = orig end) end
        end
        for eff, orig in pairs(invisCache.effects) do
            if eff.Parent then pcall(function() eff.Enabled = orig end) end
        end
        for gui, orig in pairs(invisCache.guis) do
            if gui.Parent then pcall(function() gui.Enabled = orig end) end
        end
        invisCache = nil
    end
end

task.spawn(function()
    local applied = false
    while Hub.alive(GEN) and task.wait(0.3) do
        if Settings.BHT_Invisible then
            pcall(function() setInvisible(true) end)
            applied = true
        elseif applied then
            pcall(function() setInvisible(false) end)
            applied = false
        end
    end
end)

-- Flight target, consumed by the dedicated per-frame flight loop (not the combat loop)
local flyGoal = nil
local function setFlyGoal(v) flyGoal = v; sharedState.flyGoal = v end
local function followAim(target)
    local tchar = target and target.Character
    local thrp = tchar and tchar:FindFirstChild("HumanoidRootPart")
    if not thrp then
        flyGoal = nil
        return
    end
    -- hover a bit above the target so the body does not clip into it
    flyGoal = thrp.Position + Vector3.new(0, 4, 0)
    pcall(function() aimAtTarget(target) end)
end

-- Dedicated flight loop: runs every frame, independent of slow combat waits
task.spawn(function()
    local lastT = os.clock()
    Hub.track(RunService.RenderStepped:Connect(function()
        if not Hub.alive(GEN) then return end
        local now = os.clock()
        local dt = now - lastT
        lastT = now
        if Settings.BHT_AutoPvP then
            local char = Hub.getCharacter()
            local hrp = Hub.getHRP()
            if hrp then
                -- keep chasing even inside a safe zone so the bot flies OUT of
                -- it. Only the attack step (main loop) is gated on selfSafe.
                if not sharedState.healing then
                    -- acquire a target here too, so flight never stalls on a stale/nil lock
                    local tgt = lockedOpponent
                    if not (tgt and tgt.Parent and tgt.Character and tgt.Character:FindFirstChild("HumanoidRootPart")) then
                        tgt = getOpponent()
                    end
                    local thrp = tgt and tgt.Character and tgt.Character:FindFirstChild("HumanoidRootPart")
                    if thrp then
                        combatShared.target = tgt
                        flyGoal = thrp.Position + Vector3.new(0, 4, 0)
                        pcall(function() aimAtTarget(tgt) end)
                    else
                        flyGoal = nil
                    end
                else
                    -- heal mode: rise to a safe altitude relative to current position,
                    -- with capped speed so the server does not snap us back
                    flyGoal = sharedState.flyGoal
                end
                if flyGoal then pcall(function() flyTo(flyGoal, dt) end) end
            end
        end
        pcall(updateDebug)
    end))
end)

local function stopFlight()
    if flightBV then
        pcall(function() flightBV:Destroy() end)
        flightBV = nil
    end
    noclipActive = false
    pcall(function() setCharCollide(true) end)
end

local function refreshPvPInfo()
    pcall(function()
        local lvl = Hub.getLevel()
        local lvlOk = lvl >= 2000
        local safe, src = playerSafeInfo(Hub.Player)
        pvpBox.Set({ Content = string.format("Level: %d (%s)   You in SafeZone: %s [%s]   safeParts: %d",
            lvl, lvlOk and "OK" or "need 2000+", safe and "YES" or "no", src, #gatherSafeParts()) })
    end)
end
refreshPvPInfo()

-- ===================================================================
-- 3.5 ONE-CLICK PVP (master switch)
-- Enables aim + combo + Buso + Ken + race ability + noclip + auto-heal
-- together, and immediately turns the real Haki on.
-- ===================================================================
local function forceKenOn()
    refreshRemotes()
    if not CommE then return false end
    if not isKenActive() then
        local ok = pcall(function() CommE:FireServer("Ken", true) end)
        lastKenAt = os.clock()
        return ok
    end
    return true
end

local function masterPvP(on)
    Settings.BHT_AutoPvP       = on
    Settings.BHT_AutoHaki      = on
    Settings.BHT_AutoBuso      = on
    Settings.BHT_AutoKen       = on
    Settings.BHT_AutoRace      = on
    Settings.BHT_AutoHeal      = on
    Settings.BHT_NoClip        = on
    Settings.BHT_ApplyFiltersToCombat = true
    Settings.BHT_MinLevel      = Settings.BHT_MinLevel or 2000

    if on then
        installSilentAim()
        if not hasBuso() then enableBuso() end
        forceKenOn()
        task.spawn(function()
            task.wait(0.4)
            if Settings.BHT_AutoRace then pcall(tryRaceAbility) end
        end)

        local lvl = Hub.getLevel()
        local safe, src = playerSafeInfo(Hub.Player)
        if lvl < 2000 then
            Hub.Notify("PvP", "Level " .. lvl .. " < 2000 - targets need 2000+ anyway.", 5)
        end
        if safe then
            Hub.Notify("PvP", "You are in a Safe Zone [" .. src .. "] - move out to deal damage.", 5)
        end

        pvpSession.active = true
        pvpSession.start = os.clock()
        pvpSession.deaths = 0
        pvpSession.kills = 0
        pvpSession.bounty0 = getBounty()
        pvpSession.lastDead = false
        Hub.Notify("PvP", "ONE-CLICK PvP ON: aim + skills + Buso + Ken + race + heal.", 5)
    else
        pvpSession.active = false
        pcall(releaseAim)
        pcall(function() setCharCollide(true) end)
        pcall(function() setKen(false) end)
        Hub.Notify("PvP", "ONE-CLICK PvP OFF.", 3)
    end
end

UI:addToggle(tab, ">>> ONE-CLICK PVP (aim + skills + haki + heal) <<<", false, masterPvP)
UI:addParagraph(tab, "One-Click info", "Turns on: auto-aim, melee+sword combo, Buso, Ken, race ability, noclip, auto-heal & flee.")

UI:addToggle(tab, "Auto PvP (follow + aim + combo)", false, function(v)
    if v then
        local lvl = Hub.getLevel()
        if lvl < 2000 then
            Hub.Notify("PvP", "Requires level 2000+ (you: " .. lvl .. ")", 5)
        end
        if mySafeZone() then
            Hub.Notify("PvP", "You are in a Safe Zone - can't damage players.", 5)
        end
        pvpSession.active = true
        pvpSession.start = os.clock()
        pvpSession.deaths = 0
        pvpSession.kills = 0
        pvpSession.bounty0 = getBounty()
        pvpSession.lastDead = false
        Hub.Notify("PvP", "Session started (5 min).", 3)
    else
        pvpSession.active = false
    end
    Settings.BHT_AutoPvP = v
end)
UI:addButton(tab, "Re-check Level / SafeZone", refreshPvPInfo)
UI:addButton(tab, "Clear target blacklist", function()
    for k in pairs(targetBlacklist) do targetBlacklist[k] = nil end
    Hub.Notify("PvP", "Blacklist cleared.", 3)
end)

UI:addLabel(tab, "SURVIVAL")
UI:addToggle(tab, "NoClip (fly through walls)", false, function(v) Settings.BHT_NoClip = v end)
UI:addToggle(tab, "Invisible (tÃƒÂ n hÃƒÂ¬nh)", false, function(v) Settings.BHT_Invisible = v end)
UI:addToggle(tab, "Auto Heal (fly up when low HP)", false, function(v) Settings.BHT_AutoHeal = v end)
UI:addToggle(tab, "Auto Aim (camera lock)", true, function(v)
    Settings.BHT_SilentAim = v
    if v then
        installSilentAim()
    else
        releaseAim()
    end
end)
UI:addSlider(advTab, "Flee below HP", 100, 20000, 2000, function(v) Settings.BHT_FleeHP = v end)
UI:addSlider(advTab, "Re-engage above HP", 100, 20000, 7000, function(v) Settings.BHT_EngageHP = v end)
UI:addSlider(advTab, "Fly speed", 0.5, 3, 1, function(v) Settings.BHT_FlySpeed = v end)
UI:addSlider(advTab, "Switch target after (s)", 2, 30, 10, function(v) Settings.BHT_SwitchTime = v end)
UI:addSlider(advTab, "Search radius (studs)", 100, 100000, 100000, function(v)
    Settings.BHT_MaxDistance = v
end)
Settings.BHT_MinLevel = Settings.BHT_MinLevel or 2000
UI:addToggle(tab, "Only target Lv.2000+", true, function(v) Settings.BHT_MinLevel = v and 2000 or nil end)
UI:addToggle(tab, "Skip friends", true, function(v) Settings.BHT_SkipFriends = v end)
UI:addToggle(tab, "Apply level/safezone filters to Combat Training", true, function(v)
    Settings.BHT_ApplyFiltersToCombat = v
end)
UI:addSlider(advTab, "Min bounty", 0, 5000000, 0, function(v) Settings.BHT_MinBounty = v end)
UI:addToggle(tab, "Auto Rejoin on death", false, function(v) Settings.BHT_AutoRejoin = v end)
UI:addToggle(tab, "Auto server hop when no target", false, function(v) Settings.BHT_AutoHop = v end)
UI:addSlider(advTab, "Hop after no target (s)", 5, 120, 15, function(v) Settings.BHT_HopAfter = v end)

-- engage / aggro / lastSelfHP are forward-declared at the top of the module.

nearestPlayerToMe = function()
    local hrp = Hub.getHRP()
    if not hrp then return nil end
    local best, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Hub.Player then
            local char = plr.Character
            local phrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChild("Humanoid")
            if phrp and hum and hum.Health > 0 then
                local d = (phrp.Position - hrp.Position).Magnitude
                if d < bestDist then best, bestDist = plr, d end
            end
        end
    end
    return best
end

-- Independent per-target damage watchdog (keyed by name, not a single shared slot)
local dmgWatch = { name = nil, minHp = nil, since = 0 }

local function checkDamageTimeout(plr, hum)
    local now = os.clock()
    if dmgWatch.name ~= plr.Name then
        dmgWatch.name = plr.Name
        dmgWatch.minHp = hum.Health
        dmgWatch.since = now
        return false
    end
    -- any drop below the best (lowest) HP we have seen resets the timer
    if hum.Health < (dmgWatch.minHp or hum.Health) then
        dmgWatch.minHp = hum.Health
        dmgWatch.since = now
        return false
    end
    -- no new damage for N seconds while in range -> switch target
    return (now - dmgWatch.since) >= (Settings.BHT_SwitchTime or 10)
end

-- Server hop helpers (used when no target is available)
local noTargetSince = os.clock()
local hopPending = false

local function hopServer()
    local TeleportService = game:GetService("TeleportService")
    local ok = false
    -- try the server browser first (Blox Fruits exposes __ServerBrowser)
    pcall(function()
        local browser = getgenv().__ServerBrowser or (Hub.Services.ReplicatedStorage:FindFirstChild("__ServerBrowser", true))
        if browser and browser.InvokeServer then
            local n = #game:GetService("Players"):GetPlayers()
            browser:InvokeServer("teleport", nil, math.clamp(n, 1, 12))
            ok = true
        end
    end)
    if not ok then
        pcall(function()
            TeleportService:Teleport(game.PlaceId, Hub.Player)
        end)
    end
    Hub.Notify("Bounty", "No targets - hopping server...", 4)
end

-- main PvP loop: follow + aim + combo (+ heal/flee)
local healing = false
task.spawn(function()
    while Hub.alive(GEN) and task.wait() do
        if Settings.BHT_AutoPvP then
            pcall(function()
                local char = Hub.getCharacter()
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local hp = hum and hum.Health or 0

                -- SAFE ZONE: while WE stand inside a safe zone the server rejects
                -- all outgoing PvP damage. Do NOT freeze here (that left the bot
                -- stuck in the zone); keep chasing so we fly OUT of it, and only
                -- gate the attack step below.
                local selfSafe, selfSrc = playerSafeInfo(Hub.Player)

                -- Aggro: if we just took damage, lock onto the nearest player
                if lastSelfHP and hp < lastSelfHP then
                    local attacker = nearestPlayerToMe()
                    if attacker then
                        aggro.name = attacker.Name
                        aggro.expire = os.clock() + 8
                        lockedOpponent = attacker
                    end
                end
                lastSelfHP = hp

                -- Heal / flee state machine
                if Settings.BHT_AutoHeal and hum then
                    local fleeHP = Settings.BHT_FleeHP or 2000
                    local engageHP = Settings.BHT_EngageHP or 7000
                    if hp <= fleeHP then healing = true end
                    if hp >= engageHP then healing = false end
                else
                    healing = false
                end
                sharedState.healing = healing

                if healing then
                    local hrp = Hub.getHRP()
                    -- rise slowly relative to the current altitude instead of a fixed
                    -- +500 target: keeps each per-frame step small so the server's
                    -- position validator does not yank the character back down.
                    if hrp then
                        setFlyGoal(hrp.Position + Vector3.new(0, 120, 0))
                    else
                        setFlyGoal(nil)
                    end
                    engage.lastDmg = os.clock()  -- don't count heal time toward the timeout
                    targetBox.Set({ Content = string.format("HEALING... %d HP (waiting %d)", math.floor(hp), Settings.BHT_EngageHP or 7000) })
                    debugBox.Set({ Content = string.format("speed: %d studs/s", debugState.speed) })
                else
                    -- Check the target we WERE fighting BEFORE picking a new one.
                    if engage.target then
                        local oldHum = engage.target.Character and engage.target.Character:FindFirstChild("Humanoid")
                        if not oldHum or oldHum.Health <= 0 then
                            defeated[engage.target.Name] = os.clock() + 15
                            lockedOpponent = nil
                            aggro.name = nil
                            dmgWatch.name = nil
                            dmgWatch.minHp = nil
                            targetBox.Set({ Content = engage.target.Name .. " defeated, switching" })
                            engage.target = nil
                            flyGoal = nil
                        end
                    end

                    local target, dist = getOpponent()

                    -- expose live state for external debugging (bridge probes)
                    Hub._dbg = {
                        running = true,
                        selfSafe = selfSafe,
                        selfSrc = selfSrc,
                        target = target and target.Name or nil,
                        dist = dist and math.floor(dist) or nil,
                        inRange = target ~= nil and dist ~= nil and dist < 12,
                        healing = healing,
                        flyGoal = flyGoal and tostring(flyGoal) or nil,
                        speed = debugState.speed,
                    }

                    if target then
                        noTargetSince = os.clock()
                        local tchar = target.Character
                        local thum = tchar and tchar:FindFirstChild("Humanoid")
                        local inRange = dist and dist < 12
                        if not inRange then
                            -- still chasing: don't count toward the no-damage timeout
                            engage.lastDmg = os.clock()
                        end
                        if thum and inRange and checkDamageTimeout(target, thum) then
                            -- couldn't damage this target: skip and grab the next nearest immediately
                            targetBlacklist[target.Name] = os.clock() + 30  -- skip 30s, then retry
                            lockedOpponent = nil
                            engage.target = nil
                            aggro.name = nil
                            dmgWatch.name = nil
                            dmgWatch.minHp = nil
                            targetBox.Set({ Content = target.Name .. " - no damage, switching" })
                            local nextT = getOpponent()
                            if nextT then
                                local nhrp = nextT.Character and nextT.Character:FindFirstChild("HumanoidRootPart")
                                if nhrp then
                                    -- don't hard-TP (anti-cheat snaps it): just set the
                                    -- flight goal and let the capped flyTo move us there
                                    setFlyGoal(nhrp.Position + Vector3.new(0, 4, 0))
                                end
                            else
                                stopFlight()
                            end
                        else
                            targetBox.Set({ Content = string.format("%s Lv.%s  [%d studs]", target.Name, tostring(getPlayerLevel(target) or "?"), math.floor(dist or 0)) })
                            debugBox.Set({ Content = string.format("speed: %d studs/s  dist: %d", debugState.speed, math.floor(dist or 0)) })
                            -- safe-zone debug: show nearest zone distance to target
                            local thrp2 = thum and thum.Parent and thum.Parent:FindFirstChild("HumanoidRootPart")
                            if thrp2 then
                                local nearest = math.huge
                                for _, part in ipairs(gatherSafeParts()) do
                                    if part.Parent then
                                        nearest = math.min(nearest, (part.Position - thrp2.Position).Magnitude)
                                    end
                                end
                                safeBox.Set({ Content = string.format("zones: %d  nearest to target: %s", #gatherSafeParts(), nearest == math.huge and "none" or tostring(math.floor(nearest))) })
                            end
                            followAim(target)
                            -- keep haki/race buffs up every tick while engaging
                            pcall(ensureBusoAndKen)
                            pcall(tryRaceAbility)
                            -- Only attack when the SERVER will accept damage:
                            -- we must be outside a safe zone. If we are inside,
                            -- keep flying toward the target so we exit the zone.
                            if inRange and thum and not selfSafe then
                                engage.target = target  -- remember who we are fighting
                                doCombo(thum, target.Name)
                                doHaki()
                            elseif selfSafe then
                                targetBox.Set({ Content = string.format("%s Lv.%s [%d] - CAN'T HIT: you are in SafeZone [%s]", target.Name, tostring(getPlayerLevel(target) or "?"), math.floor(dist or 0), tostring(selfSrc)) })
                            end
                        end
                    else
                        local idle = os.clock() - noTargetSince
                        targetBox.Set({ Content = string.format("No valid opponent (%ds)", math.floor(idle)) })
                        engage.target = nil
                        flyGoal = nil
                        pcall(releaseAim)
                        stopFlight()
                        -- auto server hop when nobody qualifies for a while
                        if Settings.BHT_AutoHop and idle >= (Settings.BHT_HopAfter or 15) and not hopPending then
                            hopPending = true
                            task.spawn(function()
                                task.wait(1)
                                pcall(hopServer)
                                hopPending = false
                            end)
                        end
                    end
                end
            end)
        else
            engage.target = nil
            healing = false
            sharedState.healing = false
            flyGoal = nil
            sharedState.flyGoal = nil
            stopFlight()
        end
        task.wait(0.03)
    end
end)

-- 5-minute session stats
task.spawn(function()
    while Hub.alive(GEN) and task.wait(1) do
        if pvpSession.active then
            pcall(function()
                local char = Hub.getCharacter()
                local hum = char and char:FindFirstChild("Humanoid")
                local dead = (not hum) or hum.Health <= 0
                if dead and not pvpSession.lastDead then
                    pvpSession.deaths = pvpSession.deaths + 1
                end
                pvpSession.lastDead = dead

                local elapsed = os.clock() - pvpSession.start
                local bounty = getBounty()
                local delta = (bounty and pvpSession.bounty0) and (bounty - pvpSession.bounty0) or 0
                local perHour = elapsed > 1 and (delta / elapsed * 3600) or 0
                sessionBox.Set({ Content = string.format("%d:%02d  Deaths: %d  Bounty: %+d (%+d/h)", math.floor(elapsed / 60), math.floor(elapsed % 60), pvpSession.deaths, delta, math.floor(perHour)) })

                if elapsed >= 300 then
                    Hub.Notify("PvP 5-min report", string.format("Deaths: %d  Bounty: %+d  (~%+d/h)", pvpSession.deaths, delta, math.floor(perHour)), 8)
                    pvpSession.start = os.clock()
                    pvpSession.deaths = 0
                    pvpSession.bounty0 = bounty
                end

                -- auto rejoin on death
                if dead and Settings.BHT_AutoRejoin then
                    task.wait(2)
                    local TeleportService = game:GetService("TeleportService")
                    local okT = pcall(function()
                        if game.JobId ~= "" then
                            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Hub.Player)
                        else
                            TeleportService:Teleport(game.PlaceId, Hub.Player)
                        end
                    end)
                    if not okT then pcall(function() TeleportService:Teleport(game.PlaceId, Hub.Player) end) end
                end
            end)
        end
    end
end)

]==])

