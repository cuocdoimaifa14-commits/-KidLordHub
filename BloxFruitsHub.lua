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
--[[ Module 1: MAIN — Progression, Auto Farm, Auto Quest/Level ]]
local Hub = getgenv().BFHub
local Settings = Hub.Settings
local UI = Hub.UI
local Workspace = Hub.Services.Workspace

local tab = UI:addTab("Main")

-- ===================== LIVE STATUS =====================
local statusBox = UI:addParagraph(tab, "Player", "Loading...")
local questBox = UI:addParagraph(tab, "Current Quest Target", "Loading...")
local seaBox = UI:addParagraph(tab, "Sea Progression", "Loading...")

local function getQuestForLevel(level)
    local target = nil
    for _, entry in ipairs(Hub.Data.Progression) do
        if level >= entry.Level then target = entry else break end
    end
    return target
end

local function getQuestTitle()
    local gui = Hub.Player and Hub.Player.PlayerGui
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

local npcCache = {}
local function findNPC(questName)
    local npcName = Hub.Data.QuestNPCs[questName]
    if not npcName then return nil end
    local cached = npcCache[questName]
    if cached and cached.Parent and cached:FindFirstChild("HumanoidRootPart") then return cached end
    local npcs = Workspace:FindFirstChild("NPCs")
    if npcs then
        for _, npc in pairs(npcs:GetChildren()) do
            if npc.Name == npcName and npc:FindFirstChild("HumanoidRootPart") then
                npcCache[questName] = npc
                return npc
            end
        end
    end
    for _, npc in pairs(Workspace:GetDescendants()) do
        if npc.Name == npcName and npc:FindFirstChild("HumanoidRootPart") then
            npcCache[questName] = npc
            return npc
        end
    end
    return nil
end

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local lvl = Hub.getLevel()
            local beli = Hub.getBeli()
            local frag = Hub.getFragments()
            local pts = Hub.getPoints()
            local race = Hub.getRaceName() .. " V" .. tostring(Hub.getRaceVersion())
            statusBox.Set({ Content = string.format("Lv.%d | Beli: %s | Frag: %s | Points: %d | Race: %s", lvl, tostring(beli), tostring(frag), pts, race) })

            local target = getQuestForLevel(lvl)
            if target then
                questBox.Set({ Content = string.format("%s (Tier %d) — %s x%d  [Lv.%d]", target.Quest, target.Tier, target.Monster, target.Count, target.Level) })
            else
                questBox.Set({ Content = "Max level reached" })
            end

            if lvl < 700 then
                seaBox.Set({ Content = string.format("Sea 1  →  Sea 2 at Lv.700 (%d/700)", lvl) })
            elseif lvl < 1500 then
                seaBox.Set({ Content = string.format("Sea 2  →  Sea 3 at Lv.1500 (%d/1500)", lvl) })
            else
                seaBox.Set({ Content = "Sea 3 — all seas unlocked" })
            end
        end)
    end
end)

-- ===================== AUTO FARM =====================
UI:addLabel(tab, "AUTO FARM / LEVEL")
UI:addToggle(tab, "Auto Farm (nearest enemy)", false, function(v) Settings.AutoFarm = v end)
UI:addToggle(tab, "Auto Quest / Auto Level", false, function(v) Settings.AutoQuest = v end)
UI:addToggle(tab, "AoE Farm (gom quái đánh 1 lần)", false, function(v) Settings.AoEFarm = v end)
UI:addToggle(tab, "AoE Quest (gom đúng quái nhiệm vụ)", false, function(v) Settings.AoEQuest = v end)
UI:addToggle(tab, "Fast Attack", false, function(v) Settings.FastAttack = v end)
UI:addToggle(tab, "Bring Mob (magnet)", false, function(v) Settings.BringMob = v end)
UI:addToggle(tab, "Auto Equip Weapon", false, function(v) Settings.AutoEquip = v end)
UI:addDropdown(tab, "Weapon Type", { "Melee", "Sword" }, "Melee", function(v) Settings.WeaponType = v end)

UI:addLabel(tab, "AUTO SKILL")
UI:addToggle(tab, "Auto Skill", false, function(v) Settings.AutoSkill = v end)
UI:addToggle(tab, "Use Z", false, function(v) Settings.SkillZ = v end)
UI:addToggle(tab, "Use X", false, function(v) Settings.SkillX = v end)
UI:addToggle(tab, "Use C", false, function(v) Settings.SkillC = v end)
UI:addToggle(tab, "Use V", false, function(v) Settings.SkillV = v end)

UI:addLabel(tab, "HAKI")
UI:addToggle(tab, "Auto Buso Haki", false, function(v) Settings.AutoBuso = v end)
UI:addToggle(tab, "Auto Ken Haki", false, function(v) Settings.AutoKen = v end)

UI:addLabel(tab, "FRUIT")
UI:addToggle(tab, "Auto Fruit Grab", false, function(v) Settings.AutoFruit = v end)

-- ===================== SEA TRAVEL =====================
UI:addLabel(tab, "SEA TRAVEL")
UI:addButton(tab, "Travel to Sea 1", function() Hub.Invoke("TravelMain") end)
UI:addButton(tab, "Travel to Sea 2 (Dressrosa)", function() Hub.Invoke("TravelDressrosa") end)
UI:addButton(tab, "Travel to Sea 3 (Zou)", function() Hub.Invoke("TravelZou") end)

-- ===================== LOOPS =====================

-- Equip best weapon (used by farm + auto-equip)
local function equipBest()
    local char = Hub.getCharacter()
    local bp = Hub.Player and Hub.Player.Backpack
    if not char or not bp or not char:FindFirstChild("Humanoid") then return end
    if char:FindFirstChildOfClass("Tool") then return end
    local wt = Settings.WeaponType or "Melee"
    for _, v in pairs(bp:GetChildren()) do
        if v:IsA("Tool") and v.ToolTip == wt then
            char.Humanoid:EquipTool(v)
            return
        end
    end
end

-- AoE: gather all matching mobs onto player and hit them at once
local function matches(enemy, monsterName)
    if not monsterName then return true end
    return Hub.normalizeMonsterName(enemy.Name) == Hub.normalizeMonsterName(monsterName)
end

local function farmAoE(monsterName)
    local hrp = Hub.getHRP()
    if not hrp then return end
    local anchor = nil
    for _, enemy in pairs(Hub.getAllEnemies()) do
        local hum = enemy:FindFirstChild("Humanoid")
        local ehrp = enemy:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and ehrp and matches(enemy, monsterName) then
            anchor = ehrp
            break
        end
    end
    if not anchor then return end
    -- move to the area once
    if (hrp.Position - anchor.Position).Magnitude > 60 then
        Hub.TP(anchor.CFrame * CFrame.new(0, 6, 0))
        task.wait(0.15)
    end
    hrp = Hub.getHRP()
    if not hrp then return end
    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    -- pull every matching mob next to the player (slight offset + big hitbox so attacks connect)
    for _, enemy in pairs(Hub.getAllEnemies()) do
        local hum = enemy:FindFirstChild("Humanoid")
        local ehrp = enemy:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and ehrp and matches(enemy, monsterName) then
            pcall(function()
                ehrp.CanCollide = false
                if ehrp.Size.X < 20 then
                    ehrp.Size = Vector3.new(25, 25, 25)
                end
                ehrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                ehrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                ehrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -3)
            end)
        end
    end
    Hub.Click()
    Hub.Click()
end

-- Auto Farm (locks one target until it dies)
local lockedTarget = nil
task.spawn(function()
    while task.wait() do
        if Settings.AutoFarm and not Settings.AutoQuest then
            pcall(function()
                equipBest()
                if Settings.AoEFarm then
                    farmAoE(nil)
                else
                    local hum = lockedTarget and lockedTarget:FindFirstChild("Humanoid")
                    if not lockedTarget or not lockedTarget.Parent or not hum or hum.Health <= 0 then
                        lockedTarget = Hub.nearestEnemy(nil)
                    end
                    local enemy = lockedTarget
                    local ehrp = enemy and enemy:FindFirstChild("HumanoidRootPart")
                    if ehrp then
                        Hub.TP(ehrp.CFrame * CFrame.new(0, 8, 0))
                        task.wait(0.05)
                        Hub.Click()
                        Hub.Click()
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

-- Auto Quest
task.spawn(function()
    while task.wait() do
        if Settings.AutoQuest then
            pcall(function()
                local target = getQuestForLevel(Hub.getLevel())
                if target then
                    local title = getQuestTitle()
                    local onQuest = title and title:find(Hub.normalizeMonsterName(target.Monster), 1, true) ~= nil
                    if not onQuest then
                        local npc = findNPC(target.Quest)
                        if npc then
                            Hub.TP(npc.HumanoidRootPart.CFrame)
                            task.wait(0.3)
                            Hub.Invoke("AbandonQuest")
                            task.wait(0.2)
                            Hub.Invoke("StartQuest", target.Quest, target.Tier)
                            Hub.Invoke("SetSpawnPoint")
                            Hub.Notify("Quest", target.Quest .. " (Tier " .. target.Tier .. ")", 3)
                        else
                            local enemy = Hub.nearestEnemy(target.Monster)
                            if enemy and enemy:FindFirstChild("HumanoidRootPart") then
                                Hub.TP(enemy.HumanoidRootPart.CFrame * CFrame.new(0, 8, 0))
                            end
                        end
                    else
                        equipBest()
                        if Settings.AoEQuest then
                            farmAoE(target.Monster)
                        else
                            local enemy = Hub.nearestEnemy(target.Monster)
                            if enemy and enemy:FindFirstChild("HumanoidRootPart") then
                                Hub.TP(enemy.HumanoidRootPart.CFrame * CFrame.new(0, 8, 0))
                                task.wait(0.05)
                                Hub.Click()
                                Hub.Click()
                            end
                        end
                    end
                end
            end)
            task.wait(0.05)
        end
        task.wait(0.05)
    end
end)

-- Fast Attack
task.spawn(function()
    while task.wait() do
        if Settings.FastAttack then
            pcall(function()
                local char = Hub.getCharacter()
                local hum = char and char:FindFirstChild("Humanoid")
                if hum then
                    for _, track in pairs(hum:GetPlayingAnimationTracks()) do
                        if track.Animation and track.Animation.AnimationId then
                            local id = track.Animation.AnimationId:lower()
                            if id:find("attack") or id:find("punch") or id:find("kick") or id:find("slash") then
                                track:AdjustSpeed(20)
                            end
                        end
                    end
                end
            end)
        end
        task.wait(0.05)
    end
end)

-- Bring Mob (tight loop, keeps enemies pinned to player)
task.spawn(function()
    while task.wait() do
        if Settings.BringMob and not (Settings.AoEFarm or Settings.AoEQuest) then
            local hrp = Hub.getHRP()
            if hrp then
                for _, enemy in pairs(Hub.getAllEnemies()) do
                    local hum = enemy:FindFirstChild("Humanoid")
                    local ehrp = enemy:FindFirstChild("HumanoidRootPart")
                    if hum and hum.Health > 0 and ehrp then
                        pcall(function()
                            ehrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                            ehrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                            ehrp.CanCollide = false
                            ehrp.CFrame = hrp.CFrame * CFrame.new(0, 3, 0)
                        end)
                    end
                end
            end
            task.wait()
        else
            task.wait(0.2)
        end
    end
end)

-- Auto Equip
task.spawn(function()
    while task.wait(0.5) do
        if Settings.AutoEquip then pcall(equipBest) end
    end
end)

-- Auto Skill
task.spawn(function()
    while task.wait() do
        if Settings.AutoSkill then
            local keys = {}
            if Settings.SkillZ then table.insert(keys, "Z") end
            if Settings.SkillX then table.insert(keys, "X") end
            if Settings.SkillC then table.insert(keys, "C") end
            if Settings.SkillV then table.insert(keys, "V") end
            for _, k in ipairs(keys) do
                Hub.pressKey(k)
                task.wait(0.2)
            end
            task.wait(0.5)
        end
        task.wait(0.1)
    end
end)

-- Auto Buso
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoBuso then
            pcall(function()
                local char = Hub.getCharacter()
                if char and not char:FindFirstChild("HasBuso") then
                    Hub.Invoke("Buso")
                end
            end)
        end
    end
end)

-- Auto Ken
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoKen then
            pcall(function()
                local char = Hub.getCharacter()
                if char and not char:FindFirstChild("HasKen") then
                    Hub.pressKey("T")
                end
            end)
        end
    end
end)

-- Auto Fruit Grab
task.spawn(function()
    while task.wait(1) do
        if Settings.AutoFruit then
            pcall(function()
                for _, v in pairs(Workspace:GetChildren()) do
                    if v:IsA("Tool") and v.Parent ~= Hub.Player.Character and v:FindFirstChild("Handle") then
                        Hub.TP(v.Handle.CFrame)
                        task.wait(0.5)
                        Hub.webhook(Settings.WebhookUrl, "Fruit Found", "Grabbed: " .. v.Name, 0xffaa00)
                    end
                end
            end)
        end
    end
end)

]==])

_load([==[
--[[ Module 2: FIGHTING STYLE — buy all 11 styles (remotes verified) ]]
local Hub = getgenv().BFHub
local UI = Hub.UI
local Settings = Hub.Settings

local tab = UI:addTab("Fighting")

UI:addLabel(tab, "CURRENT")
local currentBox = UI:addParagraph(tab, "Fighting Style", "Loading...")

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            -- detect current fighting style from equipped melee tool or Data
            local name = "Unknown"
            local char = Hub.getCharacter()
            local bp = Hub.Player and Hub.Player.Backpack
            local all = {}
            if bp then for _, v in pairs(bp:GetChildren()) do table.insert(all, v) end end
            if char then for _, v in pairs(char:GetChildren()) do table.insert(all, v) end end
            for _, v in ipairs(all) do
                if v:IsA("Tool") and v.ToolTip == "Melee" then
                    name = v.Name
                    break
                end
            end
            currentBox.Set({ Content = name })
        end)
    end
end)

UI:addLabel(tab, "BUY FIGHTING STYLE (server validates prereqs)")
for _, style in ipairs(Hub.Data.FightingStyles) do
    local box = UI:addParagraph(tab, style.Name .. "  [" .. style.Cost .. "]", style.Teacher)
    UI:addButton(tab, "Buy " .. style.Name, function()
        local ok, res = pcall(function()
            if style.Args then
                return Hub.Invoke(style.Remote, table.unpack(style.Args))
            else
                return Hub.Invoke(style.Remote)
            end
        end)
        if ok and res == -2 then
            Hub.Notify(style.Name, "Missing prerequisite / currency.", 4)
        else
            Hub.Notify(style.Name, "Purchase request sent.", 3)
        end
    end)
end

-- Auto buy selected style when possible
UI:addLabel(tab, "AUTO BUY")
local stylesNames = {}
for _, s in ipairs(Hub.Data.FightingStyles) do table.insert(stylesNames, s.Name) end
UI:addDropdown(tab, "Target Style", stylesNames, "Superhuman", function(v) Settings.AutoFightingStyle = v end)
UI:addToggle(tab, "Auto Buy Style", false, function(v) Settings.AutoBuyStyle = v end)

task.spawn(function()
    while task.wait(5) do
        if Settings.AutoBuyStyle and Settings.AutoFightingStyle then
            pcall(function()
                for _, style in ipairs(Hub.Data.FightingStyles) do
                    if style.Name == Settings.AutoFightingStyle then
                        if style.Args then Hub.Invoke(style.Remote, table.unpack(style.Args))
                        else Hub.Invoke(style.Remote) end
                        break
                    end
                end
            end)
        end
    end
end)

]==])

_load([==[
--[[ Module 3: RACE — V1..V4, gears, trials ]]
local Hub = getgenv().BFHub
local UI = Hub.UI
local Settings = Hub.Settings

local tab = UI:addTab("Race")

UI:addLabel(tab, "CURRENT RACE")
local raceBox = UI:addParagraph(tab, "Race", "Loading...")

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            raceBox.Set({ Content = Hub.getRaceName() .. " V" .. tostring(Hub.getRaceVersion()) })
        end)
    end
end)

UI:addLabel(tab, "RACE LIST")
for _, r in ipairs(Hub.Data.Races) do
    local extra = r.Unlock and (" | Unlock: " .. r.Unlock) or ""
    UI:addParagraph(tab, r.Name, r.V2 .. extra)
end

UI:addLabel(tab, "RACE UPGRADE (server validates)")
UI:addButton(tab, "Buy Race V2 (Alchemist)", function()
    local r = Hub.Invoke("Alchemist", "2")
    if r == -2 then Hub.Notify("Race", "Prerequisite not met.") else Hub.Notify("Race", "V2 request sent.") end
end)
UI:addButton(tab, "Buy Race V3 (Wenlocktoad)", function()
    local r = Hub.Invoke("Wenlocktoad", "2")
    if r == -2 then Hub.Notify("Race", "Prerequisite not met.") else Hub.Notify("Race", "V3 request sent.") end
end)
UI:addButton(tab, "Race V4 (Mysterious Man)", function()
    Hub.Invoke("MysteriousMan", "1")
    Hub.Notify("Race", "V4 request sent (needs Trial of the Soul complete).")
end)
UI:addButton(tab, "Reroll Race (3,000 Frag)", function()
    Hub.Invoke("BlackbeardReward", "Reroll", "2")
end)
UI:addButton(tab, "Reset Stats (2,500 Frag)", function()
    Hub.Invoke("BlackbeardReward", "Refund", "2")
end)

UI:addLabel(tab, "SPECIAL RACES")
UI:addButton(tab, "Unlock Ghoul Race", function()
    Hub.Invoke("Ectoplasm", "Change", 4)
end)
UI:addButton(tab, "Unlock Cyborg Race", function()
    Hub.Invoke("CyborgTrainer", "Buy")
end)

UI:addLabel(tab, "V4 GEAR / TRIALS (tracker — manual gameplay)")
UI:addParagraph(tab, "Blue Gear", "Obtain from Mirage Island (Moon) — puzzle")
UI:addParagraph(tab, "Temple of Time", "Full Moon — enter after Blue Gear")
UI:addParagraph(tab, "Race Trial", "Defeat your race's Trial boss inside Temple of Time")
UI:addParagraph(tab, "Full Gear V4", "Complete Trial + collect gear pieces")

]==])

_load([==[
--[[ Module 4: SWORD & GUN — shop, legendary, special, crafting ]]
local Hub = getgenv().BFHub
local UI = Hub.UI
local Settings = Hub.Settings

local tab = UI:addTab("Sword/Gun")

local shopSwords = { "Katana", "Cutlass", "Dual Katana", "Iron Mace", "Triple Katana", "Pipe", "Dual-Headed Blade", "Soul Cane", "Bisento" }
local shopGuns = { "Musket", "Slingshot", "Flintlock", "Refined Slingshot", "Refined Flintlock", "Cannon" }
local accessories = { "Black Cape", "Swordsman Hat", "Tomoe Ring" }

UI:addLabel(tab, "SHOP SWORDS")
for _, name in ipairs(shopSwords) do
    UI:addButton(tab, "Buy " .. name, function() Hub.Invoke("BuyItem", name) end)
end

UI:addLabel(tab, "SHOP GUNS")
for _, name in ipairs(shopGuns) do
    UI:addButton(tab, "Buy " .. name, function() Hub.Invoke("BuyItem", name) end)
end
UI:addButton(tab, "Buy Kabucha (1,500 Frag)", function() Hub.Invoke("BlackbeardReward", "Slingshot", "2") end)

UI:addLabel(tab, "ACCESSORIES")
for _, name in ipairs(accessories) do
    UI:addButton(tab, "Buy " .. name, function() Hub.Invoke("BuyItem", name) end)
end

UI:addLabel(tab, "LEGENDARY SWORDS (Dealer)")
UI:addButton(tab, "Legendary Sword 1", function() Hub.Invoke("LegendarySwordDealer", "1") end)
UI:addButton(tab, "Legendary Sword 2", function() Hub.Invoke("LegendarySwordDealer", "2") end)
UI:addButton(tab, "Legendary Sword 3", function() Hub.Invoke("LegendarySwordDealer", "3") end)

UI:addLabel(tab, "SPECIAL SWORDS / GUNS (obtain method)")
local specials = {
    { "Cursed Dual Katana", "TTK + CDK puzzle (Sea 3 — collect Yama & Tushita)" },
    { "True Triple Katana", "Collect Saddi, Shisui, Wando (Legendary Sword Dealer)" },
    { "Soul Guitar", "Darkbeard boss drop (Sea 2)" },
    { "Shark Anchor", "Craft: Shark Teeth + Terror Jaw" },
    { "Dark Blade", "Gamepass only — not obtainable via script" },
    { "Dragonheart", "Dragon-related quest (Sea 3)" },
    { "Dragonstorm", "Dragon-related quest (Sea 3)" },
    { "Yama", "Elite Hunter progress 30 → unseal Waterfall Katana" },
    { "Tushita", "Complete Temple of Time challenge" },
    { "Hallow Scythe", "Soul Reaper boss drop" },
    { "Spikey Trident", "Dough King boss drop" },
    { "Buddy Sword", "Boss drop (Sea 3)" },
}
for _, s in ipairs(specials) do
    UI:addParagraph(tab, s[1], s[2])
end

UI:addLabel(tab, "SPECIAL SWORD ACTIONS")
UI:addButton(tab, "Craft Shark Anchor", function()
    local r = Hub.Invoke("CraftItem", "Craft", "SharkAnchor")
    if r == -2 then Hub.Notify("Craft", "Missing materials.") else Hub.Notify("Craft", "Shark Anchor crafted.") end
end)
UI:addButton(tab, "Elite Hunter Progress", function()
    local p = Hub.Invoke("EliteHunter", "Progress")
    Hub.Notify("Elite Hunter", "Progress: " .. tostring(p) .. "/30", 5)
end)
UI:addButton(tab, "Summon Elite Hunter", function() Hub.Invoke("EliteHunter") end)

UI:addLabel(tab, "ENCHANTMENT / UPGRADE")
UI:addParagraph(tab, "Status", "Enchantment & upgrade remote chưa xác minh (Blacksmith NPC). Chưa triển khai để tránh nút giả.")

-- Auto farm a specific sword boss
UI:addLabel(tab, "AUTO FARM SWORD BOSS")
local bossTargets = { "Soul Reaper", "Dough King", "Island Empress", "Longma" }
UI:addDropdown(tab, "Target Boss", bossTargets, "Soul Reaper", function(v) Settings.SwordBossTarget = v end)
UI:addToggle(tab, "Auto Farm Sword Boss", false, function(v) Settings.AutoSwordBoss = v end)

task.spawn(function()
    while task.wait() do
        if Settings.AutoSwordBoss and Settings.SwordBossTarget then
            pcall(function()
                local enemy = Hub.findEnemy(Settings.SwordBossTarget)
                if enemy and enemy:FindFirstChild("HumanoidRootPart") then
                    Hub.TP(enemy.HumanoidRootPart.CFrame * CFrame.new(0, 12, 0))
                    Hub.Click()
                end
            end)
            task.wait(0.05)
        end
        task.wait(0.05)
    end
end)

]==])

_load([==[
--[[ Module 5: BOSS & SPECIAL QUEST ]]
local Hub = getgenv().BFHub
local UI = Hub.UI
local Settings = Hub.Settings
local Workspace = Hub.Services.Workspace
local ReplicatedStorage = Hub.Services.ReplicatedStorage

local tab = UI:addTab("Boss")

-- Bosses may spawn in Workspace.Enemies or ReplicatedStorage
local function findBossAnywhere(name)
    local norm = Hub.normalizeMonsterName(name)
    local pools = {}
    local wEnemies = Workspace:FindFirstChild("Enemies")
    if wEnemies then for _, v in pairs(wEnemies:GetChildren()) do table.insert(pools, v) end end
    for _, v in pairs(ReplicatedStorage:GetChildren()) do table.insert(pools, v) end
    for _, v in ipairs(pools) do
        local hum = v:FindFirstChild("Humanoid")
        if hum and hum.Health > 0 and Hub.normalizeMonsterName(v.Name) == norm then
            return v
        end
    end
    return nil
end

local function farmBoss(name)
    local boss = findBossAnywhere(name)
    if boss and boss:FindFirstChild("HumanoidRootPart") then
        Hub.TP(boss.HumanoidRootPart.CFrame * CFrame.new(0, 12, 0))
        Hub.Click()
    end
end

UI:addLabel(tab, "BOSS STATUS")
local statusBox = UI:addParagraph(tab, "Selected boss", "Select a boss below")

UI:addLabel(tab, "SEA 1 BOSSES")
for _, name in ipairs(Hub.Data.Bosses.Sea1) do
    UI:addButton(tab, name, function()
        statusBox.Set({ Content = name .. (findBossAnywhere(name) and " — SPAWNED" or " — not spawned") })
        farmBoss(name)
    end)
end

UI:addLabel(tab, "SEA 2 BOSSES")
for _, name in ipairs(Hub.Data.Bosses.Sea2) do
    UI:addButton(tab, name, function()
        statusBox.Set({ Content = name .. (findBossAnywhere(name) and " — SPAWNED" or " — not spawned") })
        farmBoss(name)
    end)
end

UI:addLabel(tab, "SEA 3 BOSSES")
for _, name in ipairs(Hub.Data.Bosses.Sea3) do
    UI:addButton(tab, name, function()
        statusBox.Set({ Content = name .. (findBossAnywhere(name) and " — SPAWNED" or " — not spawned") })
        farmBoss(name)
    end)
end

UI:addLabel(tab, "AUTO BOSS")
local allBosses = {}
for _, s in ipairs({ "Sea1", "Sea2", "Sea3" }) do
    for _, n in ipairs(Hub.Data.Bosses[s]) do table.insert(allBosses, n) end
end
UI:addDropdown(tab, "Target Boss", allBosses, "Soul Reaper", function(v) Settings.BossTarget = v end)
UI:addToggle(tab, "Auto Farm Boss", false, function(v) Settings.AutoBoss = v end)

task.spawn(function()
    while task.wait() do
        if Settings.AutoBoss and Settings.BossTarget then
            pcall(function() farmBoss(Settings.BossTarget) end)
            task.wait(0.05)
        end
        task.wait(0.05)
    end
end)

UI:addLabel(tab, "SPECIAL QUEST")
UI:addButton(tab, "Elite Hunter (summon + progress)", function()
    local p = Hub.Invoke("EliteHunter", "Progress")
    Hub.Invoke("EliteHunter")
    Hub.Notify("Elite Hunter", "Progress: " .. tostring(p) .. "/30", 5)
end)
UI:addButton(tab, "Check Order/Law (Sea 2)", function()
    local v = findBossAnywhere("Order")
    Hub.Notify("Order", v and "Order spawned" or "Order not spawned", 4)
end)
UI:addButton(tab, "Check rip_indra (Sea 3)", function()
    local v = findBossAnywhere("rip_indra True Form")
    Hub.Notify("rip_indra", v and "Spawned" or "Not spawned", 4)
end)

]==])

_load([==[
--[[ Module 6: SEA EVENT — Sea Beast, Terrorshark, Leviathan, islands ]]
local Hub = getgenv().BFHub
local UI = Hub.UI
local Settings = Hub.Settings
local Workspace = Hub.Services.Workspace
local ReplicatedStorage = Hub.Services.ReplicatedStorage

local tab = UI:addTab("SeaEvent")

-- Find a sea entity by name across workspace + replicated storage
local function findEntity(name)
    local candidates = {}
    for _, v in pairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then
            table.insert(candidates, v)
        end
    end
    for _, v in pairs(ReplicatedStorage:GetChildren()) do
        if v:IsA("Model") and v:FindFirstChild("Humanoid") then table.insert(candidates, v) end
    end
    for _, v in ipairs(candidates) do
        if v.Name:find(name, 1, true) and v:FindFirstChild("Humanoid") then
            local hum = v.Humanoid
            if hum.Health > 0 then return v end
        end
    end
    return nil
end

local function tpTo(entity)
    local hrp = entity:FindFirstChild("HumanoidRootPart") or entity:FindFirstChild("Head") or entity.PrimaryPart
    if hrp then Hub.TP(hrp.CFrame * CFrame.new(0, 15, 0)) end
end

local function farmEntity(name)
    local e = findEntity(name)
    if e then
        tpTo(e)
        Hub.Click()
    end
end

UI:addLabel(tab, "SEA BEAST")
UI:addButton(tab, "Find & Teleport Sea Beast", function() farmEntity("Sea Beast") end)
UI:addToggle(tab, "Auto Farm Sea Beast", false, function(v) Settings.AutoSeaBeast = v end)

UI:addLabel(tab, "TERRORSHARK")
UI:addButton(tab, "Find & Teleport Terrorshark", function() farmEntity("Terrorshark") end)
UI:addToggle(tab, "Auto Farm Terrorshark", false, function(v) Settings.AutoTerrorshark = v end)

UI:addLabel(tab, "LEVIATHAN")
UI:addButton(tab, "Find & Teleport Leviathan", function() farmEntity("Leviathan") end)
UI:addButton(tab, "Attack Leviathan Segment", function() farmEntity("Leviathan Segment") end)
UI:addButton(tab, "Attack Leviathan Tail", function() farmEntity("Leviathan Tail") end)
UI:addToggle(tab, "Auto Attack Leviathan", false, function(v) Settings.AutoLeviathan = v end)

UI:addLabel(tab, "EVENT ISLANDS (detection)")
local function detectIsland(name)
    local map = Workspace:FindFirstChild("Map")
    return map and map:FindFirstChild(name) ~= nil
end
UI:addButton(tab, "Check Kitsune Island", function()
    Hub.Notify("Kitsune Island", detectIsland("KitsuneIsland") and "Spawned" or "Not spawned", 4)
end)
UI:addButton(tab, "Summon Kitsune Island (pray)", function()
    local net = ReplicatedStorage:FindFirstChild("Net")
    local rf = net and net:FindFirstChild("RF/KitsuneStatuePray")
    if rf then rf:InvokeServer() else Hub.Invoke("KitsuneStatuePray") end
    Hub.Notify("Kitsune Island", "Pray sent.", 3)
end)
UI:addButton(tab, "Check Mirage Island", function()
    Hub.Notify("Mirage Island", detectIsland("MirageIsland") and "Spawned" or "Not spawned", 4)
end)
UI:addButton(tab, "Check Prehistoric Island", function()
    Hub.Notify("Prehistoric Island", detectIsland("PrehistoricIsland") and "Spawned" or "Not spawned", 4)
end)
UI:addButton(tab, "Check Frozen Dimension", function()
    Hub.Notify("Frozen Dimension", detectIsland("FrozenDimension") and "Spawned" or "Not spawned", 4)
end)
UI:addButton(tab, "Check Ghost Ship", function()
    Hub.Notify("Ghost Ship", findEntity("Ghost Ship") and "Spawned" or "Not spawned", 4)
end)

-- auto loops
task.spawn(function()
    while task.wait() do
        if Settings.AutoSeaBeast then pcall(function() farmEntity("Sea Beast") end) end
        if Settings.AutoTerrorshark then pcall(function() farmEntity("Terrorshark") end) end
        if Settings.AutoLeviathan then
            pcall(function()
                farmEntity("Leviathan")
                farmEntity("Leviathan Segment")
                farmEntity("Leviathan Tail")
            end)
        end
        task.wait(0.1)
    end
end)

]==])

_load([==[
--[[ Module 7: RAID — Normal/Advanced/Dough/Phoenix/Law, chips, awakening ]]
local Hub = getgenv().BFHub
local UI = Hub.UI
local Settings = Hub.Settings
local Workspace = Hub.Services.Workspace

local tab = UI:addTab("Raid")

UI:addLabel(tab, "RAID CHIP")
UI:addDropdown(tab, "Raid Type", Hub.Data.RaidChips, "Flame", function(v) Settings.RaidChip = v end)

UI:addButton(tab, "Buy Selected Chip", function()
    local chip = Settings.RaidChip or "Flame"
    if chip == "Rumble" then
        Hub.Invoke("ThunderGodTalk", true)
        Hub.Invoke("ThunderGodTalk")
    else
        Hub.Invoke("RaidsNpc", "Select", chip)
    end
    Hub.Notify("Raid", "Chip request: " .. chip, 3)
end)
UI:addToggle(tab, "Auto Buy Chip", false, function(v) Settings.AutoBuyChip = v end)

UI:addLabel(tab, "AUTO RAID")
UI:addToggle(tab, "Auto Raid (summon + farm)", false, function(v) Settings.AutoRaid = v end)
UI:addToggle(tab, "Auto Awaken Fruit", false, function(v) Settings.AutoAwaken = v end)

UI:addLabel(tab, "RAID INFO")
UI:addParagraph(tab, "How it works", "Buy chip -> teleport to raid summon -> fire click -> farm raid islands -> awaken (fragments reward).")
UI:addParagraph(tab, "Chip item", "\"Special Microchip\" required in inventory.")
UI:addParagraph(tab, "Awakening", "Awakener NPC: Check then Awaken (requires fragments + awakened moves).")

-- Helper: find the raid summon button and fire it
local function fireRaidSummon()
    local map = Workspace:FindFirstChild("Map")
    if not map then return false end
    local island = map:FindFirstChild("CircleIsland") or map:FindFirstChild("Boat Castle")
    if not island then return false end
    local summon = island:FindFirstChild("RaidSummon2") or island:FindFirstChild("RaidSummon")
    if not summon then return false end
    local button = summon:FindFirstChild("Button") or summon
    local main = button and button:FindFirstChild("Main")
    if main and main:FindFirstChild("ClickDetector") then
        if fireclickdetector then
            fireclickdetector(main.ClickDetector)
            return true
        end
    end
    -- fallback: teleport to it
    local pivot = summon:GetPivot()
    Hub.TweenTo(pivot)
    return true
end

task.spawn(function()
    while task.wait() do
        if Settings.AutoBuyChip then
            pcall(function()
                local chip = Settings.RaidChip or "Flame"
                if chip == "Rumble" then
                    Hub.Invoke("ThunderGodTalk", true)
                    Hub.Invoke("ThunderGodTalk")
                else
                    Hub.Invoke("RaidsNpc", "Select", chip)
                end
            end)
        end
        if Settings.AutoAwaken then
            pcall(function()
                Hub.Invoke("Awakener", "Check")
                Hub.Invoke("Awakener", "Awaken")
            end)
        end
        task.wait(3)
    end
end)

-- Auto raid loop
task.spawn(function()
    while task.wait() do
        if Settings.AutoRaid then
            pcall(function()
                -- if raid not active, try summon
                local gui = Hub.Player and Hub.Player.PlayerGui
                local topHud = gui and gui:FindFirstChild("Main") and gui.Main:FindFirstChild("TopHUDList")
                local raidTimer = topHud and topHud:FindFirstChild("RaidTimer")
                if not (raidTimer and raidTimer.Visible) then
                    fireRaidSummon()
                    task.wait(2)
                end
                -- farm nearest raid enemy
                local enemy = Hub.nearestEnemy(nil)
                if enemy and enemy:FindFirstChild("HumanoidRootPart") then
                    Hub.TP(enemy.HumanoidRootPart.CFrame * CFrame.new(0, 12, 0))
                    Hub.Click()
                end
                -- attempt awaken at end
                Hub.Invoke("Awakener", "Check")
                Hub.Invoke("Awakener", "Awaken")
            end)
            task.wait(0.1)
        end
        task.wait(0.1)
    end
end)

]==])

_load([==[
--[[ Module 8: HAKI — Aura, Full Body, Color, Instinct V1/V2 ]]
local Hub = getgenv().BFHub
local UI = Hub.UI
local Settings = Hub.Settings

local tab = UI:addTab("Haki")

UI:addLabel(tab, "LEARN / BUY HAKI")
UI:addButton(tab, "Buy Buso (Aura)", function() Hub.Invoke("BuyHaki", "Buso") end)
UI:addButton(tab, "Buy Ken (Instinct)", function() Hub.Invoke("KenTalk", "Buy") end)
UI:addButton(tab, "Buy Geppo (Skyjump)", function() Hub.Invoke("BuyHaki", "Geppo") end)
UI:addButton(tab, "Buy Soru (Dash)", function() Hub.Invoke("BuyHaki", "Soru") end)

UI:addLabel(tab, "ACTIVATE")
UI:addButton(tab, "Toggle Buso (Aura)", function()
    local char = Hub.getCharacter()
    if char and char:FindFirstChild("HasBuso") then
        Hub.Notify("Aura", "Already active.")
    else
        Hub.Invoke("Buso")
    end
end)
UI:addButton(tab, "Toggle Ken (Instinct)", function() Hub.pressKey("T") end)

UI:addLabel(tab, "AURA COLOR")
UI:addButton(tab, "Aura Color Option 1", function() Hub.Invoke("ColorsDealer", "1") end)
UI:addButton(tab, "Aura Color Option 2", function() Hub.Invoke("ColorsDealer", "2") end)

UI:addLabel(tab, "MASTERY / FULL BODY")
local auraBox = UI:addParagraph(tab, "Aura Mastery", "Loading...")
task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local m = Hub.getMastery("Aura") or Hub.getMastery("Haki") or 0
            local full = m >= 2500 and "FULL BODY UNLOCKED" or ("need " .. tostring(2500 - m) .. " more for full body")
            auraBox.Set({ Content = tostring(m) .. " / 2500 — " .. full })
        end)
    end
end)

UI:addLabel(tab, "AUTO HAKI")
UI:addToggle(tab, "Auto Buso Haki", false, function(v) Settings.AutoBuso = v end)
UI:addToggle(tab, "Auto Ken Haki", false, function(v) Settings.AutoKen = v end)

task.spawn(function()
    while task.wait(1) do
        if Settings.AutoBuso then
            pcall(function()
                local char = Hub.getCharacter()
                if char and not char:FindFirstChild("HasBuso") then Hub.Invoke("Buso") end
            end)
        end
        if Settings.AutoKen then
            pcall(function()
                local char = Hub.getCharacter()
                if char and not char:FindFirstChild("HasKen") then Hub.pressKey("T") end
            end)
        end
    end
end)

]==])

_load([==[
--[[ Module 9: MATERIAL & CRAFTING ]]
local Hub = getgenv().BFHub
local UI = Hub.UI

local tab = UI:addTab("Material")

UI:addLabel(tab, "MATERIAL INVENTORY (live)")
local matBoxes = {}
for _, m in ipairs(Hub.Data.Materials) do
    local box = UI:addParagraph(tab, m.Name, m.Source .. " | " .. m.UsedFor)
    matBoxes[m.Name] = box
end

task.spawn(function()
    while task.wait(2) do
        pcall(function()
            for _, m in ipairs(Hub.Data.Materials) do
                local count = Hub.getMaterialCount(m.Name)
                local box = matBoxes[m.Name]
                if box then
                    box.Set({ Content = string.format("x%d  —  %s | %s", count, m.Source, m.UsedFor) })
                end
            end
        end)
    end
end)

UI:addLabel(tab, "CRAFTING")
UI:addButton(tab, "Craft Shark Anchor", function()
    local r = Hub.Invoke("CraftItem", "Craft", "SharkAnchor")
    if r == -2 then Hub.Notify("Craft", "Missing materials (Shark Teeth + Terror Jaw).") else Hub.Notify("Craft", "Crafted.") end
end)
UI:addButton(tab, "Craft Tooth Necklace", function()
    local r = Hub.Invoke("CraftItem", "Craft", "ToothNecklace")
    if r == -2 then Hub.Notify("Craft", "Missing materials.") else Hub.Notify("Craft", "Crafted.") end
end)
UI:addButton(tab, "Craft Terror Jaw", function()
    local r = Hub.Invoke("CraftItem", "Craft", "TerrorJaw")
    if r == -2 then Hub.Notify("Craft", "Missing materials.") else Hub.Notify("Craft", "Crafted.") end
end)

UI:addLabel(tab, "UPGRADE / ENCHANTMENT")
UI:addParagraph(tab, "Status", "Upgrade sword/gun & enchantment remote chưa xác minh (Blacksmith NPC). Chưa triển khai để tránh nút giả.")
UI:addParagraph(tab, "Materials map", "Azure Ember (rip_indra) / Electric Wings (Thunder God) / Fool's Gold & Monster Magnet (Dough King) dùng cho enchantment.")

]==])

_load([==[
--[[ Module 10: FRUIT & SHOP — inventory, stock, mastery, awakening, collection ]]
local Hub = getgenv().BFHub
local UI = Hub.UI
local Settings = Hub.Settings
local ReplicatedStorage = Hub.Services.ReplicatedStorage

local tab = UI:addTab("Fruit")

UI:addLabel(tab, "EQUIPPED FRUIT")
local equippedBox = UI:addParagraph(tab, "Equipped", "Loading...")

local function getEquippedFruit()
    local char = Hub.getCharacter()
    local bp = Hub.Player and Hub.Player.Backpack
    local all = {}
    if bp then for _, v in pairs(bp:GetChildren()) do table.insert(all, v) end end
    if char then for _, v in pairs(char:GetChildren()) do table.insert(all, v) end end
    for _, v in ipairs(all) do
        if v:IsA("Tool") and v.ToolTip == "Blox Fruit" then return v.Name end
    end
    return "None"
end

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            equippedBox.Set({ Content = getEquippedFruit() })
        end)
    end
end)

UI:addLabel(tab, "FRUIT STOCK (Cousin)")
UI:addButton(tab, "Refresh Fruit Stock", function()
    pcall(function()
        local stock = Hub.Invoke("GetFruits")
        if type(stock) == "table" then
            local names = {}
            for _, v in ipairs(stock) do
                if v.Name then table.insert(names, v.Name) end
            end
            local list = #names > 0 and table.concat(names, ", ") or "Empty"
            Hub.Notify("Fruit Stock", list, 10)
        else
            Hub.Notify("Fruit Stock", "Could not read stock.", 4)
        end
    end)
end)

UI:addLabel(tab, "BUY / STORE FRUIT")
local fruitNames = Hub.Data.Fruits
UI:addDropdown(tab, "Fruit", fruitNames, "Dough", function(v) Settings.FruitToBuy = v end)
UI:addButton(tab, "Buy Fruit (Raw)", function()
    Hub.Invoke("PurchaseRawFruit", Settings.FruitToBuy or "Dough", false)
end)
UI:addButton(tab, "Buy & Store Fruit", function()
    Hub.Invoke("PurchaseRawFruit", Settings.FruitToBuy or "Dough", true)
end)
UI:addButton(tab, "Store Current Fruit", function()
    local f = getEquippedFruit()
    if f ~= "None" then Hub.Invoke("StoreFruit", f, 1) end
end)

UI:addLabel(tab, "AWAKENING")
UI:addButton(tab, "Awaken Check", function() Hub.Invoke("Awakener", "Check") end)
UI:addButton(tab, "Awaken Fruit", function() Hub.Invoke("Awakener", "Awaken") end)
UI:addParagraph(tab, "Awakening info", "Requires raid completion + fragments. Awaken each move individually at the Awakener NPC.")

UI:addLabel(tab, "FRUIT COLLECTION (all fruits)")
local collection = {}
for _, f in ipairs(Hub.Data.Fruits) do table.insert(collection, f) end
UI:addParagraph(tab, "Total fruits", #collection .. " fruits tracked (list in code).")

UI:addLabel(tab, "PERMANENT FRUIT / TRADING")
UI:addParagraph(tab, "Permanent Fruit", "Gamepass / Permanent Fruit Shop — not scriptable via remotes.")
UI:addParagraph(tab, "Trading", "Trade system is UI-driven (Trade button). Not automatable via verified remote.")

]==])

_load([==[
--[[ Module 11: PLAYER INFO — full dashboard + endgame checklist ]]
local Hub = getgenv().BFHub
local UI = Hub.UI
local Workspace = Hub.Services.Workspace

local tab = UI:addTab("Info")

UI:addLabel(tab, "PLAYER")
local infoBox = UI:addParagraph(tab, "Profile", "Loading...")

local function getEquipped(tip)
    local char = Hub.getCharacter()
    local bp = Hub.Player and Hub.Player.Backpack
    local all = {}
    if bp then for _, v in pairs(bp:GetChildren()) do table.insert(all, v) end end
    if char then for _, v in pairs(char:GetChildren()) do table.insert(all, v) end end
    for _, v in ipairs(all) do
        if v:IsA("Tool") and v.ToolTip == tip then return v.Name end
    end
    return "None"
end

local function hasSword(name)
    local char = Hub.getCharacter()
    local bp = Hub.Player and Hub.Player.Backpack
    local all = {}
    if bp then for _, v in pairs(bp:GetChildren()) do table.insert(all, v) end end
    if char then for _, v in pairs(char:GetChildren()) do table.insert(all, v) end end
    for _, v in ipairs(all) do
        if v:IsA("Tool") and v.ToolTip == "Sword" and v.Name:find(name, 1, true) then return true end
    end
    return false
end

task.spawn(function()
    while task.wait(1) do
        pcall(function()
            local melee = getEquipped("Melee")
            local fruit = getEquipped("Blox Fruit")
            local sword = getEquipped("Sword")
            local gun = getEquipped("Gun")
            local content = string.format(
                "User: %s | Lv.%d\nBeli: %s | Frag: %s | Points: %d\nRace: %s V%d | Melee: %s\nFruit: %s | Sword: %s | Gun: %s\nMastery — Melee:%d Fruit:%d Sword:%d Gun:%d",
                Hub.Player.Name, Hub.getLevel(), tostring(Hub.getBeli()), tostring(Hub.getFragments()), Hub.getPoints(),
                Hub.getRaceName(), Hub.getRaceVersion(), melee, fruit, sword, gun,
                Hub.getStatLevel("Melee"), Hub.getStatLevel("Demon Fruit"), Hub.getStatLevel("Sword"), Hub.getStatLevel("Gun")
            )
            infoBox.Set({ Content = content })
        end)
    end
end)

UI:addLabel(tab, "ENDGAME CHECKLIST")
local function check(name, done)
    return (done and "[DONE] " or "[MISSING] ") .. name
end

local checklist = {}
local function addCheck(name, test)
    local p = UI:addParagraph(tab, check(name, false), "")
    table.insert(checklist, { name = name, test = test, box = p })
end

addCheck("Level 2550 (max)", function() return Hub.getLevel() >= 2550 end)
addCheck("Race V4", function() return Hub.getRaceVersion() >= 4 end)
addCheck("Godhuman", function() return getEquipped("Melee") == "Godhuman" end)
addCheck("Sanguine Art", function() return getEquipped("Melee") == "Sanguine Art" end)
addCheck("Cursed Dual Katana", function() return hasSword("Cursed Dual Katana") end)
addCheck("True Triple Katana", function() return hasSword("True Triple Katana") end)
addCheck("Yama", function() return hasSword("Yama") end)
addCheck("Tushita", function() return hasSword("Tushita") end)
addCheck("Shark Anchor", function() return hasSword("Shark Anchor") end)
addCheck("Hallow Scythe", function() return hasSword("Hallow Scythe") end)
addCheck("Spikey Trident", function() return hasSword("Spikey Trident") end)
addCheck("Full Body Aura (2500)", function() return (Hub.getMastery("Aura") or 0) >= 2500 end)

task.spawn(function()
    while task.wait(2) do
        pcall(function()
            for _, c in ipairs(checklist) do
                local done = c.test()
                c.box.Set({ Title = check(c.name, done) })
            end
        end)
    end
end)

UI:addLabel(tab, "SERVER / SEA")
local seaBox = UI:addParagraph(tab, "Sea", "Loading...")
task.spawn(function()
    while task.wait(2) do
        pcall(function()
            local lvl = Hub.getLevel()
            local sea = lvl < 700 and 1 or (lvl < 1500 and 2 or 3)
            local map = Workspace:FindFirstChild("Map")
            local mapName = map and "Map loaded" or "Map not loaded"
            seaBox.Set({ Content = "Sea " .. tostring(sea) .. " (" .. tostring(lvl) .. " lvl) — " .. mapName })
        end)
    end
end)

]==])

_load([==[
--[[ Module: BOUNTY HUNTER TRAINING
     FPS Boost + Combat Training (Melee/Sword) + PvP Training (follow/aim/combo).
     Self-contained; does not touch other modules. ]]
local Hub = getgenv().BFHub
local UI = Hub.UI
local Settings = Hub.Settings
local Workspace = Hub.Services.Workspace
local Players = Hub.Services.Players
local RunService = Hub.Services.RunService

local tab = UI:addTab("Bounty")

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
    while task.wait(20) do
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
UI:addSlider(tab, "Melee cooldown", 0.1, 3, 0.5, function(v) Settings.BHT_MeleeCD = v end)
UI:addSlider(tab, "Sword cooldown", 0.1, 3, 0.5, function(v) Settings.BHT_SwordCD = v end)
UI:addSlider(tab, "Skill cooldown", 0.5, 15, 5, function(v) Settings.BHT_SkillCD = v end)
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

-- fire every off-cooldown skill of this weapon
local function firePhaseSkills(prefix)
    for _, key in ipairs(SKILL_KEYS) do
        if skillReady(prefix, key) then
            Hub.pressKey(key)
            skillLast[prefix .. "_" .. key] = os.clock()
            task.wait(0.05)
        end
    end
end

-- Combo state machine: stay on one weapon until all its skills are used,
-- then switch. Never ping-pong.
local combatState = { target = nil, hpBefore = nil, confirmed = false }
local comboPhase = "Melee"

local function doCombo(targetHum, targetName)
    if not targetHum then return nil end
    local now = os.clock()

    if combatState.target ~= targetName then
        combatState.target = targetName
        combatState.hpBefore = targetHum.Health
        combatState.confirmed = false
        comboPhase = "Melee"
    end
    -- any drop since the last sample means we landed damage
    if combatState.hpBefore and targetHum.Health < combatState.hpBefore then
        combatState.confirmed = true
    end
    -- always re-sample AFTER checking, so the next tick can detect the drop
    combatState.hpBefore = targetHum.Health

    local mcd = Settings.BHT_MeleeCD or 0.5
    local scd = Settings.BHT_SwordCD or 0.5

    -- equip current phase weapon (fallback to the other if missing)
    if not equipTool(comboPhase) then
        comboPhase = (comboPhase == "Melee") and "Sword" or "Melee"
        if not equipTool(comboPhase) then return nil end
    end

    -- normal attack for the current weapon
    local lastFor = (comboPhase == "Melee") and meleeLast or swordLast
    local cdFor = (comboPhase == "Melee") and mcd or scd
    if now - lastFor >= cdFor then
        Hub.Click()
        if comboPhase == "Melee" then meleeLast = now else swordLast = now end
    end

    -- skills (only after normal hits confirmed damage)
    if Settings.BHT_Skills and combatState.confirmed then
        firePhaseSkills(comboPhase)
        -- switch only when current skills are spent AND the other has one ready
        if not phaseHasSkill(comboPhase) then
            local other = (comboPhase == "Melee") and "Sword" or "Melee"
            if phaseHasSkill(other) then comboPhase = other end
        end
    end
    return comboPhase
end

local function doHaki()
    local char = Hub.getCharacter()
    if not char then return end
    if Settings.BHT_AutoBuso and not char:FindFirstChild("HasBuso") then Hub.Invoke("Buso") end
    if Settings.BHT_AutoKen and not (char:FindFirstChild("HasKen") or char:FindFirstChild("Ken")) then Hub.pressKey("T") end
end

-- Anti-Stun: neutralise stun effects from enemy skills
UI:addToggle(tab, "Anti-Stun", true, function(v) Settings.BHT_AntiStun = v end)

local function clearStun()
    local char = Hub.getCharacter()
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum then return end

    -- only intervene when there is an actual stun symptom
    local stunned = hum.PlatformStand or hum.Sit
        or hum.WalkSpeed < 12
        or hum:GetState() == Enum.HumanoidStateType.Physics
        or (hrp and hrp.Anchored)
    if not stunned then return end

    pcall(function()
        hum.PlatformStand = false
        if hum.Sit then hum.Sit = false end
        if hum.WalkSpeed < 16 then hum.WalkSpeed = 16 end
        if hum.JumpPower < 50 then hum.JumpPower = 50 end
        if hrp and hrp.Anchored then hrp.Anchored = false end
        -- drop stun movers only
        for _, v in pairs(char:GetChildren()) do
            if v:IsA("BodyPosition") or v:IsA("BodyGyro") or v.Name:lower():find("stun") then
                v:Destroy()
            end
        end
    end)
end

task.spawn(function()
    while task.wait(0.15) do
        if Settings.BHT_AntiStun ~= false then pcall(clearStun) end
    end
end)

-- Unseat: press Space when stuck sitting on a chair/seat
UI:addToggle(tab, "Auto Unseat (Space)", true, function(v) Settings.BHT_Unseat = v end)
task.spawn(function()
    while task.wait(0.3) do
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
    while task.wait() do
        if Settings.BHT_Combat then
            pcall(function()
                local enemy = Hub.nearestEnemy(nil)
                local hum = enemy and enemy:FindFirstChildOfClass("Humanoid")
                if hum then
                    doCombo(hum, enemy.Name)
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
    while task.wait(0.5) do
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
            cdBox.Set({ Content = string.format("Melee: %.1fs   Sword: %.1fs", mLeft, sLeft) })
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

-- Safe zone: part under WorldOrigin.SafeZones, within 400 studs and target HP >= 90%
local function isInSafeZone(character)
    if not character then return false end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local hum = character:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return false end
    local worldOrigin = Workspace:FindFirstChild("WorldOrigin")
    local safeZones = worldOrigin and worldOrigin:FindFirstChild("SafeZones")
    if not safeZones then return false end
    for _, part in pairs(safeZones:GetChildren()) do
        if part:IsA("BasePart") then
            if (part.Position - hrp.Position).Magnitude <= 400 and hum.Health / hum.MaxHealth >= 0.9 then
                return true
            end
        end
    end
    return false
end

local function mySafeZone()
    return isInSafeZone(Hub.getCharacter())
end

-- target blacklist: permanently skip a target that took no damage for 5s
local targetBlacklist = {}  -- [playerName] = true

local function isBlacklisted(plr)
    return targetBlacklist[plr.Name] == true
end

local function getPlayerLevel(plr)
    local data = plr:FindFirstChild("Data")
    local lvl = data and data:FindFirstChild("Level")
    if lvl then return lvl.Value end
    local ls = plr:FindFirstChild("leaderstats")
    local l2 = ls and ls:FindFirstChild("Level")
    if l2 then return l2.Value end
    for _, v in pairs(plr:GetChildren()) do
        if v:IsA("NumberValue") and v.Name:lower() == "level" then return v.Value end
    end
    return 0
end

local lockedOpponent = nil

local function isValidTarget(plr, hrp)
    if not plr or plr == Hub.Player then return false end
    local char = plr.Character
    local phrp = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")
    if not (phrp and hum and hum.Health > 0) then return false end
    if getPlayerLevel(plr) < 2000 then return false end
    if isInSafeZone(char) then return false end
    if isBlacklisted(plr) then return false end
    return true, (phrp.Position - hrp.Position).Magnitude
end

-- nearest opponent OUTSIDE safe zone, level >= 2000, not blacklisted.
-- Keeps the current target locked until it dies / becomes invalid.
local function getOpponent()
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
local flyWatch = { pos = nil, t = 0 }

local function flyTo(goalPos, speedMult)
    local hrp = Hub.getHRP()
    if not hrp then return end
    pcall(function() hrp.Anchored = false end)

    if not noclipActive then
        pcall(function() setCharCollide(false) end)
        noclipActive = true
    end

    local delta = goalPos - hrp.Position
    local dist = delta.Magnitude
    if dist < 1 then return end
    local dir = delta.Unit
    local speed = math.clamp(dist * 8, 60, 300 * (speedMult or Settings.BHT_FlySpeed or 1))
    local step = math.min(dist, speed * 0.03)

    pcall(function()
        hrp.CFrame = hrp.CFrame + dir * step
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
    end)

    -- watchdog: if we are not actually progressing, force a jump toward the goal
    local now = os.clock()
    if not flyWatch.pos then flyWatch.pos = hrp.Position; flyWatch.t = now end
    if now - flyWatch.t > 0.5 then
        local moved = (hrp.Position - flyWatch.pos).Magnitude
        if moved < 5 and dist > 15 then
            pcall(function() hrp.CFrame = CFrame.new(goalPos) end)
        end
        flyWatch.pos = hrp.Position
        flyWatch.t = now
    end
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
    while task.wait(0.2) do
        if Settings.BHT_NoClip then
            pcall(function() setCharCollide(false) end)
        end
    end
end)

-- Flight target, consumed by the dedicated per-frame flight loop (not the combat loop)
local flyGoal = nil
local function followAim(target)
    local tchar = target and target.Character
    local thrp = tchar and tchar:FindFirstChild("HumanoidRootPart")
    if not thrp then
        flyGoal = nil
        return
    end
    flyGoal = thrp.Position + Vector3.new(0, 2, 0)

    local cam = Workspace.CurrentCamera
    if cam then
        local camGoal = CFrame.lookAt(cam.CFrame.Position, thrp.Position)
        cam.CFrame = cam.CFrame:Lerp(camGoal, 0.25)
    end
end

-- Dedicated flight loop: runs every frame, independent of slow combat waits
task.spawn(function()
    RunService.RenderStepped:Connect(function()
        if flyGoal and Settings.BHT_AutoPvP then
            pcall(function() flyTo(flyGoal) end)
        end
        pcall(updateDebug)
    end)
end)

local function stopFlight()
    if flightBV then
        pcall(function() flightBV:Destroy() end)
        flightBV = nil
    end
    flyWatch.pos = nil
    noclipActive = false
    pcall(function() setCharCollide(true) end)
end

local function refreshPvPInfo()
    pcall(function()
        local lvl = Hub.getLevel()
        local lvlOk = lvl >= 2000
        local safe = mySafeZone()
        pvpBox.Set({ Content = string.format("Level: %d (%s)   You in SafeZone: %s", lvl, lvlOk and "OK" or "need 2000+", safe and "YES" or "no") })
    end)
end
refreshPvPInfo()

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
UI:addToggle(tab, "Auto Heal (fly up when low HP)", false, function(v) Settings.BHT_AutoHeal = v end)
UI:addSlider(tab, "Flee below HP", 100, 20000, 2000, function(v) Settings.BHT_FleeHP = v end)
UI:addSlider(tab, "Re-engage above HP", 100, 20000, 7000, function(v) Settings.BHT_EngageHP = v end)
UI:addSlider(tab, "Fly speed", 0.5, 3, 1, function(v) Settings.BHT_FlySpeed = v end)

-- damage tracking: switch target if no damage dealt within 2.5s
local engage = { target = nil, lastHp = nil, lastDmg = 0 }

-- Aggro: when we take damage, lock onto the nearest player (likely attacker)
local aggro = { name = nil, expire = 0 }
local lastSelfHP = nil

local function nearestPlayerToMe()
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

local function checkDamageTimeout(plr, hum)
    if engage.target ~= plr then
        engage.target = plr
        engage.lastHp = hum.Health
        engage.lastDmg = os.clock()
        return false
    end
    if hum.Health < (engage.lastHp or hum.Health) then
        engage.lastHp = hum.Health
        engage.lastDmg = os.clock()
        return false
    end
    return (os.clock() - engage.lastDmg) >= 2.5
end

-- main PvP loop: follow + aim + combo (+ heal/flee)
local healing = false
task.spawn(function()
    while task.wait() do
        if Settings.BHT_AutoPvP then
            pcall(function()
                local char = Hub.getCharacter()
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local hp = hum and hum.Health or 0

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

                if healing then
                    local hrp = Hub.getHRP()
                    flyGoal = hrp and (hrp.Position + Vector3.new(0, 500, 0)) or nil  -- fast escape upward
                    engage.lastDmg = os.clock()  -- don't count heal time toward the timeout
                    targetBox.Set({ Content = string.format("HEALING... %d HP (waiting %d)", math.floor(hp), Settings.BHT_EngageHP or 7000) })
                    debugBox.Set({ Content = string.format("speed: %d studs/s", debugState.speed) })
                else
                    local target, dist = getOpponent()
                    if target then
                        local tchar = target.Character
                        local thum = tchar and tchar:FindFirstChild("Humanoid")
                        local inRange = dist and dist < 12
                        if not inRange then
                            -- still chasing: don't count toward the 5s no-damage timeout
                            engage.lastDmg = os.clock()
                        end
                        if thum and inRange and checkDamageTimeout(target, thum) then
                            -- couldn't damage this target: skip and grab the next nearest immediately
                            targetBlacklist[target.Name] = true
                            lockedOpponent = nil
                            engage.target = nil
                            aggro.name = nil
                            targetBox.Set({ Content = target.Name .. " - no damage, switching" })
                            local nextT = getOpponent()
                            if nextT then
                                local nhrp = nextT.Character and nextT.Character:FindFirstChild("HumanoidRootPart")
                                if nhrp then Hub.TP(nhrp.CFrame * CFrame.new(0, 5, 0)) end
                            else
                                stopFlight()
                            end
                        else
                            targetBox.Set({ Content = string.format("%s Lv.%d  [%d studs]", target.Name, getPlayerLevel(target), math.floor(dist or 0)) })
                            debugBox.Set({ Content = string.format("speed: %d studs/s  dist: %d", debugState.speed, math.floor(dist or 0)) })
                            followAim(target)
                            if inRange and thum then
                                doCombo(thum, target.Name)
                                doHaki()
                            end
                        end
                    else
                        targetBox.Set({ Content = "No valid opponent" })
                        engage.target = nil
                        flyGoal = nil
                        stopFlight()
                    end
                end
            end)
        else
            engage.target = nil
            healing = false
            flyGoal = nil
            stopFlight()
        end
        task.wait(0.03)
    end
end)

-- 5-minute session stats
task.spawn(function()
    while task.wait(1) do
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
                sessionBox.Set({ Content = string.format("%d:%02d  Deaths: %d  Bounty d: %+d", math.floor(elapsed / 60), math.floor(elapsed % 60), pvpSession.deaths, delta) })

                if elapsed >= 300 then
                    Hub.Notify("PvP 5-min report", string.format("Deaths: %d  Bounty d: %+d", pvpSession.deaths, delta), 8)
                    pvpSession.start = os.clock()
                    pvpSession.deaths = 0
                    pvpSession.bounty0 = bounty
                end
            end)
        end
    end
end)

]==])

_load([==[
--[[ Module 12: SETTINGS & UI — config, scale, theme, fps, error log, stats, player mods ]]
local Hub = getgenv().BFHub
local UI = Hub.UI
local Settings = Hub.Settings
local Workspace = Hub.Services.Workspace

local tab = UI:addTab("Settings")

-- ===================== CONFIG =====================
UI:addLabel(tab, "CONFIG")
UI:addButton(tab, "Save Config", function() Hub.saveConfig() end)
UI:addButton(tab, "Load Config", function() Hub.loadConfig() end)

-- ===================== UI =====================
UI:addLabel(tab, "UI")
UI:addSlider(tab, "UI Scale", 0.6, 1.5, 1, function(v)
    if UI.UIScale then UI.UIScale.Scale = v end
end)
UI:addButton(tab, "Toggle Theme (Dark/Light)", function() UI:toggleTheme() end)
UI:addToggle(tab, "Show FPS", true, function(v)
    if UI.FPSLabel then UI.FPSLabel.Visible = v end
end)

-- ===================== AUTO STATS =====================
UI:addLabel(tab, "AUTO STATS")
UI:addToggle(tab, "Auto Stats", false, function(v) Settings.AutoStats = v end)
UI:addDropdown(tab, "Stat", { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, "Melee", function(v) Settings.StatTarget = v end)
UI:addSlider(tab, "Points per alloc", 1, 100, 1, function(v) Settings.StatPoints = v end)

task.spawn(function()
    while task.wait(0.3) do
        if Settings.AutoStats then
            pcall(function()
                local points = Hub.getPoints()
                if points > 0 then
                    local add = math.min(points, tonumber(Settings.StatPoints) or 1)
                    Hub.Invoke("AddPoint", Settings.StatTarget or "Melee", add)
                end
            end)
        end
    end
end)

-- ===================== PLAYER MODS =====================
UI:addLabel(tab, "PLAYER MODS")
UI:addSlider(tab, "WalkSpeed", 16, 300, 16, function(v) Settings.WalkSpeed = v end)
UI:addSlider(tab, "JumpPower", 50, 500, 50, function(v) Settings.JumpPower = v end)
UI:addToggle(tab, "No Clip", false, function(v) Settings.NoClip = v end)
UI:addToggle(tab, "Infinite Jump", false, function(v) Settings.InfiniteJump = v end)
UI:addToggle(tab, "Anti AFK", false, function(v) Settings.AntiAFK = v end)

task.spawn(function()
    while task.wait(0.3) do
        pcall(function()
            local char = Hub.getCharacter()
            local hum = char and char:FindFirstChild("Humanoid")
            if hum then
                if Settings.WalkSpeed then hum.WalkSpeed = Settings.WalkSpeed end
                if Settings.JumpPower then hum.JumpPower = Settings.JumpPower end
                if Settings.InfiniteJump then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
            end
            if Settings.NoClip and char then
                for _, part in pairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    end
end)

task.spawn(function()
    while task.wait(5) do
        if Settings.AntiAFK then
            pcall(function()
                Hub.Services.VirtualUser:CaptureController()
                Hub.Services.VirtualUser:ClickButton2(Vector2.new())
            end)
        end
    end
end)

-- ===================== BOOST FPS =====================
UI:addLabel(tab, "BOOST FPS")
UI:addToggle(tab, "Boost FPS (optimize RAM/GPU)", false, function(v) Settings.BoostFPS = v end)
UI:addButton(tab, "Cleanup now", function() pcall(runBoost) end)

local function runBoost()
    local Lighting = game:GetService("Lighting")
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
        Lighting.Brightness = 2
    end)
    local ws = Hub.Services.Workspace
    local toDelete = {}
    for _, v in pairs(ws:GetDescendants()) do
        if v:IsA("ParticleEmitter") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
            v.Enabled = false
        elseif v:IsA("Decal") then
            v.Transparency = 1
        elseif v:IsA("BasePart") and v.Name:match("Grass|Leaf|Plant|Bush|Pebble|Grain|Petal|Pollen|Dust|Rock") then
            table.insert(toDelete, v)
        end
    end
    for _, v in ipairs(toDelete) do
        pcall(function() v:Destroy() end)
    end
    Hub.Notify("Boost FPS", "Cleaned " .. tostring(#toDelete) .. " objects.", 3)
end

task.spawn(function()
    while task.wait(20) do
        if Settings.BoostFPS then pcall(runBoost) end
    end
end)

-- ===================== WEBHOOK =====================
UI:addLabel(tab, "DISCORD WEBHOOK")
UI:addTextbox(tab, "Webhook URL", "https://discord.com/api/webhooks/...", function(v) Settings.WebhookUrl = v end)
UI:addToggle(tab, "Notify level up", false, function(v) Settings.WebhookEnabled = v end)

local lastLvl = Hub.getLevel()
task.spawn(function()
    while task.wait(3) do
        if Settings.WebhookEnabled then
            local lvl = Hub.getLevel()
            if lvl > lastLvl then
                Hub.webhook(Settings.WebhookUrl, "Level Up", "Reached level " .. lvl, 0x00ff00)
                lastLvl = lvl
            end
        end
    end
end)

-- ===================== MISC =====================
UI:addLabel(tab, "MISC")
UI:addButton(tab, "Rejoin Server", function()
    game:GetService("TeleportService"):Teleport(game.PlaceId, Hub.Player)
end)
UI:addButton(tab, "Reset Character", function()
    pcall(function()
        local char = Hub.getCharacter()
        if char and char:FindFirstChild("Humanoid") then char:BreakJoints() end
    end)
end)

-- ===================== ERROR LOG =====================
UI:addLabel(tab, "ERROR LOG")
local errBox = UI:addParagraph(tab, "Errors", "No errors")
task.spawn(function()
    while task.wait(2) do
        pcall(function()
            if #UI.errorLog == 0 then
                errBox.Set({ Content = "No errors" })
            else
                local lines = {}
                for i = #UI.errorLog, math.max(1, #UI.errorLog - 4), -1 do
                    local e = UI.errorLog[i]
                    table.insert(lines, "[" .. e.source .. "] " .. e.err)
                end
                errBox.Set({ Content = table.concat(lines, "\n") })
            end
        end)
    end
end)

]==])

