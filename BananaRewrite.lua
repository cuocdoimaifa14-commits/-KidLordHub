--[[
    Banana Cat Hub V2 — UI Rewrite v4
    Sidebar nav layout khớp với original screenshot.
    Farm: sizepart → BringMob → UsedualFlock → ClickM1
]]

-- ══════════════════════════════════════════════════
--  SERVICES
-- ══════════════════════════════════════════════════
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")
local VirtualUser       = game:GetService("VirtualUser")
local VirtualInput      = game:GetService("VirtualInputManager")
local CoreGui           = game:GetService("CoreGui")
local Workspace         = game:GetService("Workspace")
local TeleportService   = game:GetService("TeleportService")

local Player  = Players.LocalPlayer
local Camera  = Workspace.CurrentCamera

-- ══════════════════════════════════════════════════
--  REMOTE
-- ══════════════════════════════════════════════════
local CommF_
local function getRemote()
    if CommF_ and CommF_.Parent then return CommF_ end
    local ok, r = pcall(function()
        return ReplicatedStorage:WaitForChild("Remotes",5):WaitForChild("CommF_",5)
    end)
    CommF_ = ok and r or nil; return CommF_
end
local function Invoke(...)
    local r = getRemote(); if not r then return nil end
    local ok, res = pcall(function(...) return r:InvokeServer(...) end, ...)
    return ok and res or nil
end

-- ══════════════════════════════════════════════════
--  SETTINGS
-- ══════════════════════════════════════════════════
getgenv().Settings = getgenv().Settings or {}
local S = getgenv().Settings
local function def(k,v) if S[k]==nil then S[k]=v end end

def("Select Weapon",                    "Sword")
def("Select Mob",                       {})
def("Kill Mob",                         false)
def("Kill Boss",                        false)
def("Kill All Boss",                    false)
def("Start Farm",                       false)
def("Time Delay Kill",                  0.1)
def("FastTween (risk)",                 false)
def("Bring Mob",                        false)
def("Teleport Y",                       0)
def("Distance Teleport Y",              0)
def("% Health Player",                  0)
def("Use Home Teleport",                false)
def("Use Method Teleport",              false)
def("Tween Safe if have Items",         false)
def("Auto Get Ghoul",                   false)
def("Hop Server Get Ghoul",             false)
def("Auto Get Rainbow Haki",            false)
def("Auto Turn On V4",                  false)
def("Auto Choose Gears",                false)
def("Auto Get Cyborg",                  false)
def("Auto Get Fully Cyborg",            false)
def("Auto Get Cyborg Hop Collect Chest",false)
def("Auto UP Observation V2",           false)
def("Farm Observation",                 false)
def("Auto Touch Pad Haki",              false)
def("Auto Upgrade Race V2-V3",          false)
def("Auto Upgrade Race V2-V3 Draco",   false)
def("Auto Turn On V3 Near Door",        false)
def("Auto Reset Character",             false)
def("Auto CDK",                         false)
def("Auto Tushita",                     false)
def("Auto Yama",                        false)
def("Auto Saber",                       false)
def("Auto TTK",                         false)
def("Auto Soul Guitar",                 false)
def("Auto Yoru Mini",                   false)
def("Auto Yoru Mini (Hop Server)",      false)
def("Auto Sharkman Master",             false)
def("Auto Celestial Soldier",           false)
def("Auto Upgrade Sword Inventory",     false)
def("Auto Upgrade Gun Inventory",       false)
def("Auto Quest Dojo Trainer",          false)
def("Auto Quest Dragon Hunter",         false)
def("Auto New World",                   false)
def("Auto Third World",                 false)
def("Auto Finish Train Quest",          false)
def("Auto Finish Train Draco Quest",    false)
def("Auto Trial",                       false)
def("Auto Trial Draco",                 false)
def("Fully Trial Draco",                false)
def("Stack Train With Trial Race",      false)
def("Multi Trial",                      false)
def("Auto Attack All Mob and Boss",     false)
def("Auto Attack Dungeon",              false)
def("Auto Find Prehistoric Island",     false)
def("Auto Tween To Prehistoric Island", false)
def("Auto Event Prehistoric Island",    false)
def("Fully Event Prehistoric Island",   false)
def("Reset Character Buy Boat",         false)
def("Will Back When over 10km",         false)
def("Webhook Find Prehistoric Island",  false)
def("Auto Find Leviathan",              false)
def("Multi Find Leviathan",             false)
def("Auto Attack Leviathan",            false)
def("Auto Fire Shoot Heart Leviathan",  false)
def("Webhook Find Leviathan",           false)
def("Auto Sea Event",                   false)
def("Select Boat",                      "Ship Deckhand")
def("Use Click M1 Fruit For Sea Event", false)
def("Use Dragonstorm For Sea Event",    false)
def("Use Click M1 Skull Guitar For Sea Event", false)
def("Auto Change Dragonstorm When Kill Boat", false)
def("Auto Buy Boat Beast Hunter",       false)
def("Auto Raid",                        false)
def("Auto Multi Raid",                  false)
def("Auto Pirate Raid",                 false)
def("Kill Aura Only Raid And Volcano",  false)
def("Select Raid",                      "Phoenix")
def("Account Pick Slot Raid",           false)
def("Auto Kill Golem",                  false)
def("Select Method Kill Golem",         "Normal")
def("Select Weapon Kill Golem",         "Melee")
def("Auto Fix Volcano",                 false)
def("Auto Crafting Volcanic Magnet",    false)
def("Ignore Craft Volcanic Magnet",     false)
def("Ignore Craft Volcanic Magnet Draco", false)
def("Auto Krampus",                     false)
def("Auto Christmas Present",           false)
def("Auto Deliver Gifts",               false)
def("Auto Gift Box",                    false)
def("Auto Present Event",               false)
def("Auto Summon Rip Indra",            false)
def("Attack Rip Indra",                 false)
def("Auto Rip Commander",               false)
def("Attack Soul Reaper",               false)
def("Attack Dough King",                false)
def("Auto Collect Soul Ember",          false)
def("Auto Summon Soul Ember",           false)
def("Values Azure Ember",               false)
def("Auto Spawn Kitsune Island",        false)
def("Teleport To Kitsune Island",       false)
def("Hop Server Kitsune Island",        false)
def("Auto Find Mirage",                 false)
def("Auto Destroy IDK",                 false)
def("Webhook Destroy IDK",              false)
def("Teleport Frozen Dimension",        false)
def("Auto Factory",                     false)
def("Auto Chest",                       false)
def("Auto Chest Hop",                   false)
def("Value Collect Chest to Hop",       3)
def("Collect Chest When Server Spawn God's Chalice or Fist of Darkness", false)
def("Auto Collect Bone",                false)
def("Ignore Collect Bone",              false)
def("Auto Collect Berry",               false)
def("Auto Collect Egg",                 false)
def("Auto Fishing",                     false)
def("Auto Relic",                       false)
def("Teleport Acient Clock",            false)
def("Select Boss",                      "")
def("Hop Server Find Boss",             false)
def("Attack Darkbeard",                 false)
def("Summon Darkbeard",                 false)
def("Auto Elite Hunter",                false)
def("Select Player PVP",                "")
def("Teleport Player",                  false)
def("Follow Player Select",             false)
def("Select Method Aimbot",             "Target lowest HP Player")
def("Aimbot Low HP Range",              50)
def("Auto Pull Lever",                  false)
def("Hop Server [Trial Or Pull Lever]", false)
def("Account Buy Chip",                 false)
def("Auto Buy Chip and Attack Law",     false)
def("ESP Player",                       false)
def("ESP Fruit",                        false)
def("ESP Berry",                        false)
def("ESP Island",                       false)
def("Teleport To Fruit",                false)
def("WalkSpeed",                        16)
def("JumpPower",                        50)

-- ══════════════════════════════════════════════════
--  HELPERS
-- ══════════════════════════════════════════════════
local function getChar()  return Player.Character end
local function getRoot()  local c=getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum()   local c=getChar(); return c and c:FindFirstChildOfClass("Humanoid") end
local function isAlive()  local h=getHum(); return h and h.Health>0 end
local function waitChar(t)
    t=t or 10; local e=0
    while not isAlive() and e<t do task.wait(0.5); e=e+0.5 end
    return isAlive()
end

-- ══════════════════════════════════════════════════
--  CORE ATTACK (từ dump_3)
-- ══════════════════════════════════════════════════
getgenv().FarmSpot  = getgenv().FarmSpot  or CFrame.new(0,0,3)
getgenv().YPosFruit = getgenv().YPosFruit or 20

local function toTarget(cf)
    local r=getRoot(); if r then r.CFrame=cf end
end
getgenv().toTarget = toTarget

local function equiptool(name)
    if not name then return false end
    local hum=getHum(); if not hum then return false end
    for _,src in ipairs({Player.Backpack, getChar()}) do
        if src then
            local t=src:FindFirstChild(name)
            if not t then
                for _,v in ipairs(src:GetChildren()) do
                    if v:IsA("Tool") and v.Name:lower():find(name:lower()) then t=v;break end
                end
            end
            if t and t:IsA("Tool") then hum:EquipTool(t); task.wait(0.05); return true end
        end
    end
    return false
end
getgenv().equiptool = equiptool

local function NameWeapon()
    local c=getChar()
    if c then for _,v in ipairs(c:GetChildren()) do if v:IsA("Tool") then return v.Name end end end
    for _,v in ipairs(Player.Backpack:GetChildren()) do if v:IsA("Tool") then return v.Name end end
    return nil
end
getgenv().NameWeapon = NameWeapon

local function IsMobAlive(mob)
    if not mob or not mob.Parent then return false end
    local h=mob:FindFirstChildOfClass("Humanoid")
    return h and h.Health>0
end
getgenv().IsMobAlive = IsMobAlive

local function BringMob(mob, dest)
    if not mob then return end
    local hrp=mob:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local root=getRoot(); if not root then return end
    pcall(function() hrp.CFrame=dest or root.CFrame*CFrame.new(0,0,-3) end)
end
getgenv().BringMob = BringMob

local function sizepart(mob)
    if not mob then return end
    local hrp=mob:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local root=getRoot(); if not root then return end
    pcall(function() hrp.CFrame=root.CFrame*CFrame.new(0,0,-3) end)
end
getgenv().sizepart = sizepart

local function UsedualFlock()
    pcall(function()
        VirtualInput:SendKeyEvent(true,"Space",false,game)
        task.wait(0.05)
        VirtualInput:SendKeyEvent(false,"Space",false,game)
    end)
end
getgenv().UsedualFlock = UsedualFlock

local function ClickM1(mob)
    if not mob then return end
    local hrp=mob:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local wp=S["Select Weapon"]
    if wp=="Blox Fruit" then
        toTarget(CFrame.new(hrp.Position)*CFrame.new(-7,getgenv().YPosFruit,0))
    else
        toTarget(CFrame.new(hrp.Position)*getgenv().FarmSpot)
    end
    local wname=NameWeapon()
    if wname then equiptool(wname) end
    pcall(function()
        VirtualUser:Button1Down(Vector2.new(Camera.ViewportSize.X/2,Camera.ViewportSize.Y/2))
        task.wait(0.05)
        VirtualUser:Button1Up(Vector2.new(Camera.ViewportSize.X/2,Camera.ViewportSize.Y/2))
    end)
    pcall(function()
        if typeof(firetouchinterest)=="function" then
            local r2=getRoot()
            if r2 then firetouchinterest(r2,hrp,0); firetouchinterest(r2,hrp,1) end
        end
    end)
end
getgenv().ClickM1 = ClickM1

local function DetectMob(nameFilter, range)
    range=range or 3000
    local root=getRoot(); if not root then return nil end
    local best,bestD=nil,math.huge
    for _,v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("Model") and v~=getChar() then
            local hum=v:FindFirstChildOfClass("Humanoid")
            local hrp=v:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health>0 and hrp then
                local pass=true
                if nameFilter then
                    if type(nameFilter)=="string" and nameFilter~="" then
                        pass=v.Name:lower():find(nameFilter:lower())~=nil
                    elseif type(nameFilter)=="table" then
                        pass=false
                        for _,n in ipairs(nameFilter) do
                            if v.Name:lower():find(n:lower()) then pass=true;break end
                        end
                    end
                end
                if pass then
                    local d=(root.Position-hrp.Position).Magnitude
                    if d<bestD and d<range then best=v; bestD=d end
                end
            end
        end
    end
    return best
end
getgenv().DetectMob = DetectMob

-- ══════════════════════════════════════════════════
--  FARM LOOP
-- ══════════════════════════════════════════════════
task.spawn(function()
    while true do
        task.wait(S["Time Delay Kill"] or 0.1)
        if not S["Start Farm"] and not S["Kill Mob"] then task.wait(0.5); continue end
        if not isAlive() then waitChar(); continue end
        local nameFilter=nil
        if type(S["Select Mob"])=="table" then
            for k,v in pairs(S["Select Mob"]) do if v then nameFilter=k;break end end
        end
        local mob=DetectMob(nameFilter)
        if not mob then task.wait(1); continue end
        while IsMobAlive(mob) and (S["Start Farm"] or S["Kill Mob"]) do
            task.wait(S["Time Delay Kill"] or 0.1)
            if not isAlive() then break end
            sizepart(mob)
            BringMob(mob)
            UsedualFlock()
            ClickM1(mob)
        end
    end
end)

-- ══════════════════════════════════════════════════
--  WALKSPEED / JUMPPOWER
-- ══════════════════════════════════════════════════
RunService.Heartbeat:Connect(function()
    local h=getHum()
    if h then
        if S["WalkSpeed"] and S["WalkSpeed"]~=16 then h.WalkSpeed=S["WalkSpeed"] end
        if S["JumpPower"] and S["JumpPower"]~=50 then h.JumpPower=S["JumpPower"] end
    end
end)

-- ══════════════════════════════════════════════════
--  AUTO QUEST
-- ══════════════════════════════════════════════════
task.spawn(function()
    while true do task.wait(3)
        if not S["Auto Quest Dojo Trainer"] then continue end
        if not isAlive() then waitChar(); continue end
        Invoke("AbandonQuest"); task.wait(0.5)
    end
end)

-- ══════════════════════════════════════════════════
--  AUTO CHEST
-- ══════════════════════════════════════════════════
task.spawn(function()
    while true do task.wait(0.5)
        if not S["Auto Chest"] and not S["Auto Chest Hop"] then continue end
        if not isAlive() then waitChar(); continue end
        for _,v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("Model") and v.Name:lower():find("chest") then
                local hrp=v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
                if hrp then
                    local root=getRoot()
                    if root and (root.Position-hrp.Position).Magnitude<5000 then
                        toTarget(CFrame.new(hrp.Position)*CFrame.new(0,3,0)); task.wait(0.2)
                        pcall(function()
                            if typeof(firetouchinterest)=="function" then
                                local r2=getRoot()
                                if r2 then firetouchinterest(r2,hrp,0); firetouchinterest(r2,hrp,1) end
                            end
                        end)
                    end
                end
            end
        end
    end
end)

-- ══════════════════════════════════════════════════
--  AUTO COLLECT BONE
-- ══════════════════════════════════════════════════
task.spawn(function()
    while true do task.wait(0.3)
        if not S["Auto Collect Bone"] then continue end
        if not isAlive() then waitChar(); continue end
        for _,v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and v.Name:lower():find("bone") then
                local root=getRoot()
                if root and (root.Position-v.Position).Magnitude<5000 then
                    toTarget(CFrame.new(v.Position)*CFrame.new(0,3,0)); task.wait(0.1)
                    pcall(function()
                        if typeof(firetouchinterest)=="function" then
                            local r2=getRoot(); if r2 then firetouchinterest(r2,v,0); firetouchinterest(r2,v,1) end
                        end
                    end)
                end
            end
        end
    end
end)

-- ══════════════════════════════════════════════════
--  AUTO LEVIATHAN
-- ══════════════════════════════════════════════════
task.spawn(function()
    while true do task.wait(1)
        if not S["Auto Attack Leviathan"] then continue end
        if not isAlive() then waitChar(); continue end
        for _,v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("Model") and v.Name:lower():find("leviathan") and IsMobAlive(v) then
                sizepart(v); BringMob(v); ClickM1(v)
            end
        end
    end
end)

-- ══════════════════════════════════════════════════
--  AUTO KRAMPUS
-- ══════════════════════════════════════════════════
task.spawn(function()
    while true do task.wait(1)
        if not S["Auto Krampus"] then continue end
        if not isAlive() then waitChar(); continue end
        local m=DetectMob("Krampus")
        if m and IsMobAlive(m) then sizepart(m); BringMob(m); ClickM1(m) end
    end
end)

-- ══════════════════════════════════════════════════
--  UI — Sidebar Layout (khớp screenshot)
-- ══════════════════════════════════════════════════
local function buildUI()
    pcall(function()
        local o=CoreGui:FindFirstChild("BananaCatHub"); if o then o:Destroy() end
    end)

    local CL = {
        bg          = Color3.fromRGB(18,20,28),
        sidebar     = Color3.fromRGB(13,15,22),
        panel       = Color3.fromRGB(22,24,34),
        accent      = Color3.fromRGB(235,175,0),
        text        = Color3.fromRGB(220,220,230),
        textDim     = Color3.fromRGB(140,140,160),
        rowNorm     = Color3.fromRGB(22,24,34),
        btnOff      = Color3.fromRGB(55,57,70),
        btnOn       = Color3.fromRGB(38,185,65),
        divider     = Color3.fromRGB(35,37,52),
        subHdr      = Color3.fromRGB(28,30,42),
        btnClick    = Color3.fromRGB(180,130,0),
        sideActive  = Color3.fromRGB(28,30,44),
        sideNorm    = Color3.fromRGB(13,15,22),
        searchBg    = Color3.fromRGB(28,30,42),
        stroke      = Color3.fromRGB(40,42,60),
    }

    local sg=Instance.new("ScreenGui"); sg.Name="BananaCatHub"; sg.ResetOnSpawn=false; sg.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; sg.Parent=CoreGui

    local win=Instance.new("Frame",sg)
    win.Name="Window"; win.Size=UDim2.new(0,620,0,480); win.Position=UDim2.new(0.5,-310,0.5,-240)
    win.BackgroundColor3=CL.bg; win.BorderSizePixel=0; win.ClipsDescendants=true
    Instance.new("UICorner",win).CornerRadius=UDim.new(0,10)
    Instance.new("UIStroke",win).Color=CL.stroke

    -- Title bar
    local tbar=Instance.new("Frame",win); tbar.Size=UDim2.new(1,0,0,40); tbar.BackgroundColor3=CL.bg; tbar.BorderSizePixel=0

    local tIcon=Instance.new("ImageLabel",tbar); tIcon.Size=UDim2.new(0,28,0,28); tIcon.Position=UDim2.new(0,8,0,6); tIcon.BackgroundTransparency=1; tIcon.Image="rbxassetid://9709149431"
    Instance.new("UICorner",tIcon).CornerRadius=UDim.new(0,6)

    local tLbl=Instance.new("TextLabel",tbar); tLbl.Size=UDim2.new(1,-80,1,0); tLbl.Position=UDim2.new(0,42,0,0); tLbl.BackgroundTransparency=1; tLbl.Font=Enum.Font.GothamBold; tLbl.TextSize=15; tLbl.TextColor3=CL.accent; tLbl.TextXAlignment=Enum.TextXAlignment.Left; tLbl.Text="Banana Cat Hub  V2- Blox Fruit"

    local closeBtn=Instance.new("TextButton",tbar); closeBtn.Size=UDim2.new(0,28,0,28); closeBtn.Position=UDim2.new(1,-34,0,6); closeBtn.BackgroundColor3=Color3.fromRGB(180,50,50); closeBtn.Font=Enum.Font.GothamBold; closeBtn.TextSize=14; closeBtn.TextColor3=Color3.fromRGB(255,255,255); closeBtn.Text="✕"; closeBtn.BorderSizePixel=0; closeBtn.AutoButtonColor=false
    Instance.new("UICorner",closeBtn).CornerRadius=UDim.new(0,6)
    closeBtn.MouseButton1Click:Connect(function() win.Visible=false end)

    local topDiv=Instance.new("Frame",win); topDiv.Size=UDim2.new(1,0,0,1); topDiv.Position=UDim2.new(0,0,0,40); topDiv.BackgroundColor3=CL.stroke; topDiv.BorderSizePixel=0

    local content=Instance.new("Frame",win); content.Size=UDim2.new(1,0,1,-41); content.Position=UDim2.new(0,0,0,41); content.BackgroundTransparency=1; content.BorderSizePixel=0

    -- SIDEBAR
    local sidebar=Instance.new("Frame",content); sidebar.Size=UDim2.new(0,160,1,0); sidebar.BackgroundColor3=CL.sidebar; sidebar.BorderSizePixel=0

    local srchF=Instance.new("Frame",sidebar); srchF.Size=UDim2.new(1,0,0,38); srchF.BackgroundColor3=CL.sidebar; srchF.BorderSizePixel=0
    local srchI=Instance.new("Frame",srchF); srchI.Size=UDim2.new(1,-12,0,26); srchI.Position=UDim2.new(0,6,0,6); srchI.BackgroundColor3=CL.searchBg; srchI.BorderSizePixel=0
    Instance.new("UICorner",srchI).CornerRadius=UDim.new(0,5)
    local srchLbl=Instance.new("TextLabel",srchI); srchLbl.Size=UDim2.new(1,-8,1,0); srchLbl.Position=UDim2.new(0,4,0,0); srchLbl.BackgroundTransparency=1; srchLbl.Font=Enum.Font.Gotham; srchLbl.TextSize=10; srchLbl.TextColor3=CL.textDim; srchLbl.TextXAlignment=Enum.TextXAlignment.Left; srchLbl.Text="Search section or Fun"

    local sDiv=Instance.new("Frame",sidebar); sDiv.Size=UDim2.new(1,0,0,1); sDiv.Position=UDim2.new(0,0,0,38); sDiv.BackgroundColor3=CL.stroke; sDiv.BorderSizePixel=0

    local sideScroll=Instance.new("ScrollingFrame",sidebar); sideScroll.Size=UDim2.new(1,0,1,-40); sideScroll.Position=UDim2.new(0,0,0,40); sideScroll.BackgroundTransparency=1; sideScroll.ScrollBarThickness=0; sideScroll.BorderSizePixel=0; sideScroll.CanvasSize=UDim2.new(0,0,0,0)
    local sLayout=Instance.new("UIListLayout",sideScroll); sLayout.SortOrder=Enum.SortOrder.LayoutOrder
    sLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() sideScroll.CanvasSize=UDim2.new(0,0,0,sLayout.AbsoluteContentSize.Y) end)

    -- PANEL
    local vDiv=Instance.new("Frame",content); vDiv.Size=UDim2.new(0,1,1,0); vDiv.Position=UDim2.new(0,160,0,0); vDiv.BackgroundColor3=CL.stroke; vDiv.BorderSizePixel=0

    local panel=Instance.new("Frame",content); panel.Size=UDim2.new(1,-161,1,0); panel.Position=UDim2.new(0,161,0,0); panel.BackgroundColor3=CL.panel; panel.BorderSizePixel=0

    local pHeader=Instance.new("Frame",panel); pHeader.Size=UDim2.new(1,0,0,36); pHeader.BackgroundColor3=CL.panel; pHeader.BorderSizePixel=0
    local pTitle=Instance.new("TextLabel",pHeader); pTitle.Size=UDim2.new(1,-40,1,0); pTitle.Position=UDim2.new(0,14,0,0); pTitle.BackgroundTransparency=1; pTitle.Font=Enum.Font.GothamBold; pTitle.TextSize=13; pTitle.TextColor3=CL.text; pTitle.TextXAlignment=Enum.TextXAlignment.Left; pTitle.Text="Shop"
    local pDiv=Instance.new("Frame",panel); pDiv.Size=UDim2.new(1,0,0,1); pDiv.Position=UDim2.new(0,0,0,36); pDiv.BackgroundColor3=CL.stroke; pDiv.BorderSizePixel=0

    local pScroll=Instance.new("ScrollingFrame",panel); pScroll.Size=UDim2.new(1,0,1,-38); pScroll.Position=UDim2.new(0,0,0,38); pScroll.BackgroundTransparency=1; pScroll.ScrollBarThickness=3; pScroll.ScrollBarImageColor3=CL.accent; pScroll.BorderSizePixel=0; pScroll.CanvasSize=UDim2.new(0,0,0,0)
    local pLayout=Instance.new("UIListLayout",pScroll); pLayout.SortOrder=Enum.SortOrder.LayoutOrder
    local pPad=Instance.new("UIPadding",pScroll); pPad.PaddingTop=UDim.new(0,4)
    pLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() pScroll.CanvasSize=UDim2.new(0,0,0,pLayout.AbsoluteContentSize.Y+8) end)

    -- ── WIDGET BUILDERS ──
    local rowOrder=0
    local function nR() rowOrder=rowOrder+1; return rowOrder end
    local function clearPanel()
        pTitle.Text=""; rowOrder=0
        for _,v in ipairs(pScroll:GetChildren()) do
            if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then v:Destroy() end
        end
        pScroll.CanvasPosition=Vector2.new(0,0)
    end

    local function subH(txt)
        local f=Instance.new("Frame",pScroll); f.Size=UDim2.new(1,0,0,26); f.BackgroundColor3=CL.subHdr; f.BorderSizePixel=0; f.LayoutOrder=nR()
        local l=Instance.new("TextLabel",f); l.Size=UDim2.new(1,-12,1,0); l.Position=UDim2.new(0,12,0,0); l.BackgroundTransparency=1; l.Font=Enum.Font.GothamBold; l.TextSize=10; l.TextColor3=CL.textDim; l.TextXAlignment=Enum.TextXAlignment.Left; l.Text=txt
        local d=Instance.new("Frame",pScroll); d.Size=UDim2.new(1,0,0,1); d.BackgroundColor3=CL.divider; d.BorderSizePixel=0; d.LayoutOrder=nR()
    end

    local function addToggle(label, key)
        local row=Instance.new("Frame",pScroll); row.Size=UDim2.new(1,0,0,36); row.BackgroundColor3=CL.rowNorm; row.BorderSizePixel=0; row.LayoutOrder=nR()
        local lbl=Instance.new("TextLabel",row); lbl.Size=UDim2.new(0.72,0,1,0); lbl.Position=UDim2.new(0,14,0,0); lbl.BackgroundTransparency=1; lbl.Font=Enum.Font.Gotham; lbl.TextSize=12; lbl.TextColor3=CL.text; lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Text=label; lbl.TextTruncate=Enum.TextTruncate.AtEnd
        local isOn=S[key]==true
        local btn=Instance.new("TextButton",row); btn.Size=UDim2.new(0,56,0,24); btn.Position=UDim2.new(1,-62,0.5,-12); btn.BackgroundColor3=isOn and CL.btnOn or CL.btnOff; btn.Font=Enum.Font.GothamBold; btn.TextSize=11; btn.TextColor3=Color3.fromRGB(255,255,255); btn.Text=isOn and "ON" or "OFF"; btn.BorderSizePixel=0; btn.AutoButtonColor=false
        Instance.new("UICorner",btn).CornerRadius=UDim.new(0,5)
        local div=Instance.new("Frame",row); div.Size=UDim2.new(1,-24,0,1); div.Position=UDim2.new(0,12,1,-1); div.BackgroundColor3=CL.divider; div.BorderSizePixel=0
        btn.MouseButton1Click:Connect(function()
            S[key]=not S[key]; local on=S[key]
            btn.BackgroundColor3=on and CL.btnOn or CL.btnOff; btn.Text=on and "ON" or "OFF"
        end)
    end

    local function addClick(label, cb)
        local row=Instance.new("Frame",pScroll); row.Size=UDim2.new(1,0,0,36); row.BackgroundColor3=CL.rowNorm; row.BorderSizePixel=0; row.LayoutOrder=nR()
        local lbl=Instance.new("TextLabel",row); lbl.Size=UDim2.new(0.6,0,1,0); lbl.Position=UDim2.new(0,14,0,0); lbl.BackgroundTransparency=1; lbl.Font=Enum.Font.Gotham; lbl.TextSize=12; lbl.TextColor3=CL.text; lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Text=label
        local btn=Instance.new("TextButton",row); btn.Size=UDim2.new(0,60,0,24); btn.Position=UDim2.new(1,-66,0.5,-12); btn.BackgroundColor3=CL.btnClick; btn.Font=Enum.Font.GothamBold; btn.TextSize=11; btn.TextColor3=Color3.fromRGB(15,15,15); btn.Text="Click"; btn.BorderSizePixel=0; btn.AutoButtonColor=false
        Instance.new("UICorner",btn).CornerRadius=UDim.new(0,5)
        local div=Instance.new("Frame",row); div.Size=UDim2.new(1,-24,0,1); div.Position=UDim2.new(0,12,1,-1); div.BackgroundColor3=CL.divider; div.BorderSizePixel=0
        btn.MouseButton1Click:Connect(function() pcall(cb) end)
    end

    local function addDrop(label, key, opts)
        local row=Instance.new("Frame",pScroll); row.Size=UDim2.new(1,0,0,36); row.BackgroundColor3=CL.rowNorm; row.BorderSizePixel=0; row.LayoutOrder=nR()
        local lbl=Instance.new("TextLabel",row); lbl.Size=UDim2.new(0.48,0,1,0); lbl.Position=UDim2.new(0,14,0,0); lbl.BackgroundTransparency=1; lbl.Font=Enum.Font.Gotham; lbl.TextSize=12; lbl.TextColor3=CL.text; lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Text=label
        local val=Instance.new("TextButton",row); val.Size=UDim2.new(0.46,0,0,24); val.Position=UDim2.new(0.5,0,0.5,-12); val.BackgroundColor3=CL.searchBg; val.Font=Enum.Font.Gotham; val.TextSize=10; val.TextColor3=CL.accent; val.Text=tostring(S[key] or opts[1]); val.BorderSizePixel=0; val.AutoButtonColor=false; val.TextTruncate=Enum.TextTruncate.AtEnd
        Instance.new("UICorner",val).CornerRadius=UDim.new(0,5)
        local div=Instance.new("Frame",row); div.Size=UDim2.new(1,-24,0,1); div.Position=UDim2.new(0,12,1,-1); div.BackgroundColor3=CL.divider; div.BorderSizePixel=0
        val.MouseButton1Click:Connect(function()
            local cur=S[key]; local idx=1
            for i,v in ipairs(opts) do if v==cur then idx=i;break end end
            idx=idx%#opts+1; S[key]=opts[idx]; val.Text=opts[idx]
        end)
    end

    local function addSlider(label, key, min_, max_, step_)
        step_=step_ or 1
        local row=Instance.new("Frame",pScroll); row.Size=UDim2.new(1,0,0,36); row.BackgroundColor3=CL.rowNorm; row.BorderSizePixel=0; row.LayoutOrder=nR()
        local lbl=Instance.new("TextLabel",row); lbl.Size=UDim2.new(0.52,0,1,0); lbl.Position=UDim2.new(0,14,0,0); lbl.BackgroundTransparency=1; lbl.Font=Enum.Font.Gotham; lbl.TextSize=12; lbl.TextColor3=CL.text; lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Text=label
        local minus=Instance.new("TextButton",row); minus.Size=UDim2.new(0,22,0,22); minus.Position=UDim2.new(0.53,0,0.5,-11); minus.BackgroundColor3=CL.searchBg; minus.Font=Enum.Font.GothamBold; minus.TextSize=14; minus.TextColor3=CL.accent; minus.Text="-"; minus.BorderSizePixel=0
        Instance.new("UICorner",minus).CornerRadius=UDim.new(0,5)
        local valLbl=Instance.new("TextLabel",row); valLbl.Size=UDim2.new(0,52,0,22); valLbl.Position=UDim2.new(0.53,26,0.5,-11); valLbl.BackgroundColor3=CL.searchBg; valLbl.Font=Enum.Font.GothamBold; valLbl.TextSize=11; valLbl.TextColor3=CL.accent; valLbl.Text=tostring(S[key] or min_); valLbl.BorderSizePixel=0
        Instance.new("UICorner",valLbl).CornerRadius=UDim.new(0,5)
        local plus=Instance.new("TextButton",row); plus.Size=UDim2.new(0,22,0,22); plus.Position=UDim2.new(0.53,82,0.5,-11); plus.BackgroundColor3=CL.searchBg; plus.Font=Enum.Font.GothamBold; plus.TextSize=14; plus.TextColor3=CL.accent; plus.Text="+"; plus.BorderSizePixel=0
        Instance.new("UICorner",plus).CornerRadius=UDim.new(0,5)
        local div=Instance.new("Frame",row); div.Size=UDim2.new(1,-24,0,1); div.Position=UDim2.new(0,12,1,-1); div.BackgroundColor3=CL.divider; div.BorderSizePixel=0
        minus.MouseButton1Click:Connect(function() S[key]=math.max(min_,math.floor(((S[key] or min_)-step_)*1000+0.5)/1000); valLbl.Text=tostring(S[key]) end)
        plus.MouseButton1Click:Connect(function() S[key]=math.min(max_,math.floor(((S[key] or min_)+step_)*1000+0.5)/1000); valLbl.Text=tostring(S[key]) end)
    end

    -- ── SECTIONS DEFINITION ──
    local sections = {
        {name="Shop", build=function()
            pTitle.Text="Shop"
            subH("Misc Shop")
            addClick("Redeem Code",         function() Invoke("RedeemCode") end)
            addClick("Teleport Old World",  function() Invoke("TravelDressrosa") end)
            addClick("Teleport New World",  function() Invoke("TravelMarineford") end)
            addClick("Teleport Thid Sea",   function() Invoke("TravelThirdSea") end)
            addClick("Buy Dual Flintlock",  function() Invoke("BuyWeapon","Dual Flintlock") end)
            addClick("Buy Cannon",          function() Invoke("BuyWeapon","Cannon") end)
            addClick("Buy Slingshot",       function() Invoke("BuyWeapon","Slingshot") end)
            addClick("Buy Katana",          function() Invoke("BuyWeapon","Katana") end)
            addClick("Hop Server",          function() TeleportService:Teleport(game.PlaceId,Player) end)
        end},
        {name="Status And Server", build=function()
            pTitle.Text="Status And Server"
            subH("Server")
            addClick("Rejoin Server",       function() TeleportService:Teleport(game.PlaceId,Player) end)
            addClick("Hop Private Server",  function() TeleportService:Teleport(game.PlaceId,Player) end)
        end},
        {name="LocalPlayer", build=function()
            pTitle.Text="LocalPlayer"
            subH("Player Mods")
            addSlider("WalkSpeed","WalkSpeed",16,500,1)
            addSlider("JumpPower","JumpPower",50,500,5)
            subH("ESP")
            addToggle("ESP Player",         "ESP Player")
            addToggle("ESP Fruit",          "ESP Fruit")
            addToggle("ESP Berry",          "ESP Berry")
            addToggle("ESP Island",         "ESP Island")
            addToggle("Teleport To Fruit",  "Teleport To Fruit")
        end},
        {name="Setting Farm", build=function()
            pTitle.Text="Setting Farm"
            subH("Weapon & Method")
            addDrop("Select Weapon","Select Weapon",{"Sword","Blox Fruit","Melee","Gun"})
            addToggle("FastTween (risk)",   "FastTween (risk)")
            addToggle("Bring Mob",          "Bring Mob")
            addToggle("Use Home Teleport",  "Use Home Teleport")
            addToggle("Use Method Teleport","Use Method Teleport")
            addToggle("Tween Safe if have Items","Tween Safe if have Items")
            subH("Thresholds")
            addSlider("Time Delay Kill","Time Delay Kill",0,5,0.1)
            addSlider("% Health Player","% Health Player",0,100,5)
            addSlider("Distance Teleport Y","Distance Teleport Y",0,200,1)
        end},
        {name="Hold and Select Skill", build=function()
            pTitle.Text="Hold and Select Skill"
            subH("Race & V")
            addToggle("Auto Get Ghoul",             "Auto Get Ghoul")
            addToggle("Hop Server Get Ghoul",       "Hop Server Get Ghoul")
            addToggle("Auto Get Rainbow Haki",      "Auto Get Rainbow Haki")
            addToggle("Auto Touch Pad Haki",        "Auto Touch Pad Haki")
            addToggle("Auto UP Observation V2",     "Auto UP Observation V2")
            addToggle("Farm Observation",           "Farm Observation")
            addToggle("Auto Turn On V4",            "Auto Turn On V4")
            addToggle("Auto Choose Gears",          "Auto Choose Gears")
            addToggle("Auto Get Cyborg",            "Auto Get Cyborg")
            addToggle("Auto Get Fully Cyborg",      "Auto Get Fully Cyborg")
            addToggle("Auto Get Cyborg Hop Collect Chest","Auto Get Cyborg Hop Collect Chest")
            addToggle("Auto Upgrade Race V2-V3",    "Auto Upgrade Race V2-V3")
            addToggle("Auto Upgrade Race V2-V3 Draco","Auto Upgrade Race V2-V3 Draco")
            addToggle("Auto Turn On V3 Near Door",  "Auto Turn On V3 Near Door")
            addToggle("Auto Reset Character",       "Auto Reset Character")
            addToggle("Auto Sharkman Master",       "Auto Sharkman Master")
            addToggle("Auto Celestial Soldier",     "Auto Celestial Soldier")
            subH("Swords")
            addToggle("Auto CDK",           "Auto CDK")
            addToggle("Auto Tushita",       "Auto Tushita")
            addToggle("Auto Yama",          "Auto Yama")
            addToggle("Auto Saber",         "Auto Saber")
            addToggle("Auto TTK",           "Auto TTK")
            addToggle("Auto Soul Guitar",   "Auto Soul Guitar")
            addToggle("Auto Yoru Mini",     "Auto Yoru Mini")
            addToggle("Auto Yoru Mini (Hop Server)","Auto Yoru Mini (Hop Server)")
        end},
        {name="Farming", build=function()
            pTitle.Text="Farming"
            subH("Main Farm")
            addToggle("Start Farm",         "Start Farm")
            addToggle("Kill Mob",           "Kill Mob")
            addToggle("Kill Boss",          "Kill Boss")
            addToggle("Kill All Boss",      "Kill All Boss")
            addToggle("Kill Aura Only Raid And Volcano","Kill Aura Only Raid And Volcano")
            subH("Quest")
            addToggle("Auto Quest Dojo Trainer",    "Auto Quest Dojo Trainer")
            addToggle("Auto Quest Dragon Hunter",   "Auto Quest Dragon Hunter")
            addToggle("Auto New World",             "Auto New World")
            addToggle("Auto Third World",           "Auto Third World")
            addToggle("Auto Finish Train Quest",    "Auto Finish Train Quest")
            addToggle("Auto Finish Train Draco Quest","Auto Finish Train Draco Quest")
            addToggle("Auto Attack All Mob and Boss","Auto Attack All Mob and Boss")
            addToggle("Auto Attack Dungeon",        "Auto Attack Dungeon")
        end},
        {name="Stack Farming", build=function()
            pTitle.Text="Stack Farming"
            subH("Trial & Stack")
            addToggle("Auto Trial",                 "Auto Trial")
            addToggle("Auto Trial Draco",           "Auto Trial Draco")
            addToggle("Fully Trial Draco",          "Fully Trial Draco")
            addToggle("Stack Train With Trial Race","Stack Train With Trial Race")
            addToggle("Multi Trial",                "Multi Trial")
            addToggle("Auto Upgrade Race V2-V3",    "Auto Upgrade Race V2-V3")
            addToggle("Auto Upgrade Race V2-V3 Draco","Auto Upgrade Race V2-V3 Draco")
            subH("CDK")
            addToggle("Auto CDK",                   "Auto CDK")
            addToggle("Auto Pull Lever",            "Auto Pull Lever")
            addToggle("Hop Server [Trial Or Pull Lever]","Hop Server [Trial Or Pull Lever]")
            addToggle("Account Buy Chip",           "Account Buy Chip")
            addToggle("Auto Buy Chip and Attack Law","Auto Buy Chip and Attack Law")
            addToggle("Teleport Acient Clock",      "Teleport Acient Clock")
        end},
        {name="Farming Other", build=function()
            pTitle.Text="Farming Other"
            subH("Collect")
            addToggle("Auto Chest",         "Auto Chest")
            addToggle("Auto Chest Hop",     "Auto Chest Hop")
            addSlider("Value Collect Chest to Hop","Value Collect Chest to Hop",1,20,1)
            addToggle("Collect Chest God's Chalice/Fist","Collect Chest When Server Spawn God's Chalice or Fist of Darkness")
            addToggle("Auto Collect Bone",  "Auto Collect Bone")
            addToggle("Ignore Collect Bone","Ignore Collect Bone")
            addToggle("Auto Collect Berry", "Auto Collect Berry")
            addToggle("Auto Collect Egg",   "Auto Collect Egg")
            addToggle("Auto Fishing",       "Auto Fishing")
            addToggle("Auto Relic",         "Auto Relic")
            subH("Boss & PVP")
            addToggle("Hop Server Find Boss","Hop Server Find Boss")
            addToggle("Attack Darkbeard",   "Attack Darkbeard")
            addToggle("Summon Darkbeard",   "Summon Darkbeard")
            addToggle("Auto Elite Hunter",  "Auto Elite Hunter")
            addToggle("Teleport Player",    "Teleport Player")
            addToggle("Follow Player Select","Follow Player Select")
            addDrop("Select Method Aimbot","Select Method Aimbot",{"Target lowest HP Player","Target nearest Player"})
            addSlider("Aimbot Low HP Range","Aimbot Low HP Range",1,100,5)
            subH("Upgrade")
            addToggle("Auto Upgrade Sword Inventory","Auto Upgrade Sword Inventory")
            addToggle("Auto Upgrade Gun Inventory",  "Auto Upgrade Gun Inventory")
        end},
        {name="Event", build=function()
            pTitle.Text="Event"
            subH("Christmas")
            addToggle("Auto Krampus",               "Auto Krampus")
            addToggle("Auto Christmas Present",     "Auto Christmas Present")
            addToggle("Auto Deliver Gifts",         "Auto Deliver Gifts")
            addToggle("Auto Gift Box",              "Auto Gift Box")
            addToggle("Auto Present Event",         "Auto Present Event")
            subH("Rip Indra & Soul")
            addToggle("Auto Summon Rip Indra",      "Auto Summon Rip Indra")
            addToggle("Attack Rip Indra",           "Attack Rip Indra")
            addToggle("Auto Rip Commander",         "Auto Rip Commander")
            addToggle("Attack Soul Reaper",         "Attack Soul Reaper")
            addToggle("Attack Dough King",          "Attack Dough King")
            addToggle("Auto Collect Soul Ember",    "Auto Collect Soul Ember")
            addToggle("Auto Summon Soul Ember",     "Auto Summon Soul Ember")
            addToggle("Values Azure Ember",         "Values Azure Ember")
            subH("Islands")
            addToggle("Auto Spawn Kitsune Island",  "Auto Spawn Kitsune Island")
            addToggle("Teleport To Kitsune Island", "Teleport To Kitsune Island")
            addToggle("Hop Server Kitsune Island",  "Hop Server Kitsune Island")
            addToggle("Auto Find Mirage",           "Auto Find Mirage")
            addToggle("Auto Destroy IDK",           "Auto Destroy IDK")
            addToggle("Webhook Destroy IDK",        "Webhook Destroy IDK")
            addToggle("Teleport Frozen Dimension",  "Teleport Frozen Dimension")
            addToggle("Auto Factory",               "Auto Factory")
        end},
        {name="Fruit and Raid, Dunge", build=function()
            pTitle.Text="Fruit and Raid, Dungeon"
            subH("Raid")
            addToggle("Auto Raid",          "Auto Raid")
            addToggle("Auto Multi Raid",    "Auto Multi Raid")
            addToggle("Auto Pirate Raid",   "Auto Pirate Raid")
            addDrop("Select Raid","Select Raid",{"Phoenix","Rumble","Gravity","Spider","Soul","Venom","Control"})
            addToggle("Account Pick Slot Raid","Account Pick Slot Raid")
            addToggle("Auto Kill Golem",    "Auto Kill Golem")
            addDrop("Select Method Kill Golem","Select Method Kill Golem",{"Normal","Instant Kill [ Risk and can bug no die mob ]"})
            addDrop("Select Weapon Kill Golem","Select Weapon Kill Golem",{"Melee","Sword","Blox Fruit","Gun"})
            addToggle("Auto Fix Volcano",   "Auto Fix Volcano")
            addToggle("Auto Crafting Volcanic Magnet","Auto Crafting Volcanic Magnet")
            addToggle("Ignore Craft Volcanic Magnet","Ignore Craft Volcanic Magnet")
            addToggle("Ignore Craft Volcanic Magnet Draco","Ignore Craft Volcanic Magnet Draco")
            subH("Prehistoric & Leviathan")
            addToggle("Auto Find Prehistoric Island","Auto Find Prehistoric Island")
            addToggle("Auto Tween To Prehistoric Island","Auto Tween To Prehistoric Island")
            addToggle("Auto Event Prehistoric Island","Auto Event Prehistoric Island")
            addToggle("Fully Event Prehistoric Island","Fully Event Prehistoric Island")
            addToggle("Reset Character Buy Boat","Reset Character Buy Boat")
            addToggle("Will Back When over 10km","Will Back When over 10km")
            addToggle("Webhook Find Prehistoric Island","Webhook Find Prehistoric Island")
            addToggle("Auto Find Leviathan",    "Auto Find Leviathan")
            addToggle("Multi Find Leviathan",   "Multi Find Leviathan")
            addToggle("Auto Attack Leviathan",  "Auto Attack Leviathan")
            addToggle("Auto Fire Shoot Heart Leviathan","Auto Fire Shoot Heart Leviathan")
            addToggle("Webhook Find Leviathan", "Webhook Find Leviathan")
            subH("Sea Event")
            addToggle("Auto Sea Event",         "Auto Sea Event")
            addDrop("Select Boat","Select Boat",{"Ship Deckhand","Ship Steward","Ship Officer","Ship Engineer"})
            addToggle("Use Click M1 Fruit For Sea Event","Use Click M1 Fruit For Sea Event")
            addToggle("Use Dragonstorm For Sea Event","Use Dragonstorm For Sea Event")
            addToggle("Use Click M1 Skull Guitar For Sea Event","Use Click M1 Skull Guitar For Sea Event")
            addToggle("Auto Change Dragonstorm Kill Boat","Auto Change Dragonstorm When Kill Boat")
            addToggle("Auto Buy Boat Beast Hunter","Auto Buy Boat Beast Hunter")
        end},
    }

    -- ── SIDEBAR BUTTONS ──
    local sideBtns={}
    for i,sec in ipairs(sections) do
        local sbtn=Instance.new("TextButton",sideScroll); sbtn.Size=UDim2.new(1,0,0,32); sbtn.BackgroundColor3=CL.sideNorm; sbtn.BorderSizePixel=0; sbtn.Text=""; sbtn.AutoButtonColor=false; sbtn.LayoutOrder=i*2
        local ind=Instance.new("Frame",sbtn); ind.Name="Ind"; ind.Size=UDim2.new(0,3,1,0); ind.BackgroundColor3=CL.sideNorm; ind.BorderSizePixel=0
        local slbl=Instance.new("TextLabel",sbtn); slbl.Size=UDim2.new(1,-12,1,0); slbl.Position=UDim2.new(0,12,0,0); slbl.BackgroundTransparency=1; slbl.Font=Enum.Font.Gotham; slbl.TextSize=11; slbl.TextColor3=CL.textDim; slbl.TextXAlignment=Enum.TextXAlignment.Left; slbl.Text=sec.name; slbl.TextTruncate=Enum.TextTruncate.AtEnd
        local sdiv=Instance.new("Frame",sideScroll); sdiv.Size=UDim2.new(1,0,0,1); sdiv.BackgroundColor3=CL.stroke; sdiv.BorderSizePixel=0; sdiv.LayoutOrder=i*2+1
        sideBtns[i]={btn=sbtn,lbl=slbl,ind=ind}
        sbtn.MouseButton1Click:Connect(function()
            for j,ref in ipairs(sideBtns) do
                if j==i then
                    ref.btn.BackgroundColor3=CL.sideActive; ref.lbl.TextColor3=CL.accent; ref.ind.BackgroundColor3=CL.accent
                else
                    ref.btn.BackgroundColor3=CL.sideNorm; ref.lbl.TextColor3=CL.textDim; ref.ind.BackgroundColor3=CL.sideNorm
                end
            end
            clearPanel(); sections[i].build()
        end)
    end

    -- Default: Shop
    sideBtns[1].btn.BackgroundColor3=CL.sideActive
    sideBtns[1].lbl.TextColor3=CL.accent
    sideBtns[1].ind.BackgroundColor3=CL.accent
    sections[1].build()

    -- DRAG
    local drag,ds,sp2
    tbar.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=true;ds=i.Position;sp2=win.Position end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and i.UserInputType==Enum.UserInputType.MouseMovement then
            local d=i.Position-ds; win.Position=UDim2.new(sp2.X.Scale,sp2.X.Offset+d.X,sp2.Y.Scale,sp2.Y.Offset+d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 then drag=false end
    end)

    -- TOGGLE VISIBILITY
    UserInputService.InputBegan:Connect(function(i,gp)
        if not gp and i.KeyCode==Enum.KeyCode.RightShift then win.Visible=not win.Visible end
    end)
end

warn("[Banana Cat Hub] Loaded — RightShift để ẩn/hiện")
buildUI()
