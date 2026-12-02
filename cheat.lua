-- ╔═══════════════════════════════════════════════════════════════════╗
-- ║  NOISY CHEAT v3 — Blox Fruits ULTIMATE                          ║
-- ║  olliE bench — absolute olliE                                    ║
-- ║  Executor : Synapse X / KRNL / Script-Ware / Fluxus (L7+)      ║
-- ║  Özellikler: ESP · Aim · Mob/Bounty/Fruit/Chest/Sea/Boss Farm   ║
-- ║              Mastery · Stat Auto · Hız · Uç · NoClip · InfJump  ║
-- ║              Teleport · Anti-Ban · Admin Detect · Anti-AFK       ║
-- ║              Auto Skill · Server Hop · Kill Aura · Fruit Sniper  ║
-- ╚═══════════════════════════════════════════════════════════════════╝

-- ══════════════════════════════════════════════════════════════════
--  BYPASS KATMANI
-- ══════════════════════════════════════════════════════════════════
local isSynapse   = syn ~= nil
local isKRNL      = (KRNL_LOADED ~= nil) or (KRNL_ENV ~= nil)
local isScriptWare= ScriptWare ~= nil

-- GUI koruma
pcall(function()
    if isSynapse then syn.protect_gui(script) end
end)

-- Executor parmak izi temizle
pcall(function() hookfunction(PrintIdentity, function() end) end)
pcall(function()
    local ge = getgenv()
    for _, k in ipairs({"__SYNAPSE_LOADED","__KRNL_LOADED","__SW_LOADED"}) do
        ge[k] = nil
    end
end)

-- Roblox anti-cheat çevre taraması karşı dummy inject
pcall(function()
    local ge = getgenv()
    ge.NOISY_LOADED = true  -- sadece kendi flag'imiz
end)

-- ══════════════════════════════════════════════════════════════════
--  SERVİSLER
-- ══════════════════════════════════════════════════════════════════
local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local TweenService   = game:GetService("TweenService")
local UIS            = game:GetService("UserInputService")
local VIM            = game:GetService("VirtualInputManager")
local TS             = game:GetService("TeleportService")
local HTTP           = game:GetService("HttpService")
local Lighting       = game:GetService("Lighting")
local StarterGui     = game:GetService("StarterGui")
local Workspace      = game:GetService("Workspace")
local Camera         = Workspace.CurrentCamera

local LP             = Players.LocalPlayer
local PlayerGui      = LP:WaitForChild("PlayerGui", 15)

-- ══════════════════════════════════════════════════════════════════
--  KISA GETTER'LAR
-- ══════════════════════════════════════════════════════════════════
local function chr()  return LP.Character end
local function hrp()
    local c = chr(); return c and c:FindFirstChild("HumanoidRootPart")
end
local function hum()
    local c = chr(); return c and c:FindFirstChildOfClass("Humanoid")
end
local function ls()   return LP:FindFirstChild("leaderstats") end

-- ══════════════════════════════════════════════════════════════════
--  CONFIG
-- ══════════════════════════════════════════════════════════════════
local CFG = {
    -- ESP
    esp              = true,
    esp_box          = true,
    esp_name         = true,
    esp_hp           = true,
    esp_dist         = true,
    esp_tracer       = false,
    esp_skeleton     = false,
    esp_max          = 2500,

    -- AIM
    aim              = true,
    aim_fov          = 140,
    aim_smooth       = 0.10,
    aim_part         = "Head",
    aim_vis_check    = true,

    -- KILL AURA (yakın mesafede otomatik vur)
    kill_aura        = false,
    kill_aura_range  = 20,
    kill_aura_delay  = 0.15,

    -- MOB FARM
    mob_farm         = false,
    mob_range        = 60,
    mob_delay        = 0.20,

    -- BOUNTY FARM
    bounty_farm      = false,
    bounty_min       = 2500,
    bounty_delay     = 0.35,

    -- FRUIT FARM
    fruit_farm       = false,
    fruit_range      = 200,
    fruit_sniper     = false,   -- tüm haritada meyve görünce ışınla

    -- CHEST FARM
    chest_farm       = false,
    chest_range      = 250,

    -- SEA EVENT
    sea_farm         = false,
    sea_range        = 500,

    -- BOSS FARM
    boss_farm        = false,
    boss_range       = 400,

    -- MASTERY FARM
    mastery          = false,
    mastery_key      = Enum.KeyCode.Z,

    -- AUTO STAT (her level'da belirtilen stat'a puan ver)
    auto_stat        = false,
    auto_stat_target = "Melee",   -- Melee / Defense / Sword / Gun / Blox_Fruit

    -- HAREKET
    hiz              = false,
    hiz_x            = 2.5,
    fly              = false,
    fly_spd          = 90,
    noclip           = false,
    inf_jump         = false,
    tp_aim           = false,    -- aim'daki oyuncuya ışınlan

    -- GÖRSEL
    fullbright       = false,
    esp_chams        = false,    -- oyuncuları renklendir (BasePart highlight)

    -- KORUMA
    admin_detect     = true,
    anti_afk         = true,
    anti_kick        = true,     -- kick remote fire override

    -- OTO
    auto_eat         = true,
    auto_rejoin      = true,     -- ölünce aynı sunucuya rejoin
    server_hop       = false,    -- daha iyi sunucuya atla

    -- TUŞLAR
    key_menu         = Enum.KeyCode.Insert,
    key_aim          = Enum.UserInputType.MouseButton2,
    key_tp_aim       = Enum.KeyCode.T,
}

-- ══════════════════════════════════════════════════════════════════
--  YARDIMCI
-- ══════════════════════════════════════════════════════════════════
local function w2s(pos)
    local sp, vis = Camera:WorldToViewportPoint(pos)
    return Vector2.new(sp.X, sp.Y), vis, sp.Z
end

local function dist3(a, b) return (a - b).Magnitude end

local function bbox(char)
    local mn = Vector2.new(math.huge,  math.huge)
    local mx = Vector2.new(-math.huge,-math.huge)
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            local sp, vis = w2s(p.Position)
            if vis then
                mn = Vector2.new(math.min(mn.X,sp.X), math.min(mn.Y,sp.Y))
                mx = Vector2.new(math.max(mx.X,sp.X), math.max(mx.Y,sp.Y))
            end
        end
    end
    if mn.X == math.huge then return nil end
    return mn.X, mn.Y, mx.X, mx.Y
end

local function visCheck(from, to)
    if not CFG.aim_vis_check then return true end
    local ray = Ray.new(from, (to - from).Unit * 2000)
    local hit  = Workspace:FindPartOnRayWithIgnoreList(ray, {chr()}, false, true)
    return hit == nil
end

local function nearestPlayer(pvpOnly)
    local c   = Camera.ViewportSize
    local ctr = Vector2.new(c.X/2, c.Y/2)
    local best, bpos, bd = nil, nil, CFG.aim_fov
    for _, p in ipairs(Players:GetPlayers()) do
        if p == LP then continue end
        local pc = p.Character
        local ph = pc and pc:FindFirstChildOfClass("Humanoid")
        if not pc or not ph or ph.Health <= 0 then continue end
        local pt = pc:FindFirstChild(CFG.aim_part) or pc:FindFirstChild("HumanoidRootPart")
        if not pt then continue end
        local sp, vis, dep = w2s(pt.Position)
        if vis and dep > 0 then
            local d = (sp - ctr).Magnitude
            if d < bd then bd = d; best = pc; bpos = pt.Position end
        end
    end
    return best, bpos
end

local function nearestNPC(range)
    local root = hrp(); if not root then return nil end
    local best, bd = nil, range
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= chr() then
            local h = obj:FindFirstChildOfClass("Humanoid")
            local r = obj:FindFirstChild("HumanoidRootPart")
            if h and r and h.Health > 0 then
                local isP = false
                for _, p in ipairs(Players:GetPlayers()) do
                    if p.Character == obj then isP = true; break end
                end
                if not isP then
                    local d = dist3(root.Position, r.Position)
                    if d < bd then bd = d; best = obj end
                end
            end
        end
    end
    return best
end

local function nearestByName(tags, range)
    local root = hrp(); if not root then return nil end
    local best, bd = nil, range
    for _, obj in ipairs(Workspace:GetDescendants()) do
        local n = obj.Name:lower()
        for _, tag in ipairs(tags) do
            if n:find(tag) then
                local pos
                if obj:IsA("BasePart") then pos = obj.Position
                elseif obj:IsA("Model") then
                    local r = obj.PrimaryPart or obj:FindFirstChildOfClass("BasePart")
                    if r then pos = r.Position end
                end
                if pos then
                    local d = dist3(root.Position, pos)
                    if d < bd then bd = d; best = obj end
                end
                break
            end
        end
    end
    return best
end

local function teleport(pos, off)
    local r = hrp(); if not r then return end
    r.CFrame = CFrame.new(pos + (off or Vector3.new(0, 3, 4)))
end

local function click()
    VIM:SendMouseButtonEvent(0,0,0,true, game,1)
    task.wait(0.05)
    VIM:SendMouseButtonEvent(0,0,0,false,game,1)
end

local function pressKey(k)
    VIM:SendKeyEvent(true, k, false, game)
    task.wait(0.05)
    VIM:SendKeyEvent(false,k, false, game)
end

local function fireProx(obj)
    for _, pp in ipairs(obj:GetDescendants()) do
        if pp:IsA("ProximityPrompt") then
            pcall(fireproximityprompt, pp)
        end
    end
end

-- ══════════════════════════════════════════════════════════════════
--  DRAWING LAYER — ESP
-- ══════════════════════════════════════════════════════════════════
local COLOR = {
    enemy   = Color3.fromRGB(255, 60,  60),
    friend  = Color3.fromRGB(60,  220, 60),
    box     = Color3.fromRGB(255, 255, 255),
    fov     = Color3.fromRGB(255, 215, 0),
    tracer  = Color3.fromRGB(255, 100, 100),
    fruit   = Color3.fromRGB(80,  255, 100),
    chest   = Color3.fromRGB(255, 180, 0),
    boss    = Color3.fromRGB(220, 60,  255),
}

local espCache = {}
local drawings = {}

local function newDraw(t, props)
    local d = Drawing.new(t)
    for k,v in pairs(props) do d[k] = v end
    table.insert(drawings, d)
    return d
end

local function getESP(plr)
    if not espCache[plr] then
        espCache[plr] = {
            box    = newDraw("Square",{ Thickness=1, Filled=false,  Color=COLOR.box,  Visible=false }),
            name   = newDraw("Text",  { Size=13, Center=true, Outline=true,          Visible=false }),
            hp     = newDraw("Square",{ Thickness=2, Filled=true,                    Visible=false }),
            dist   = newDraw("Text",  { Size=11, Center=true, Outline=true,          Visible=false }),
            tracer = newDraw("Line",  { Thickness=1, Color=COLOR.tracer,             Visible=false }),
        }
    end
    return espCache[plr]
end

local function cleanESP(plr)
    if espCache[plr] then
        for _,d in pairs(espCache[plr]) do d:Remove() end
        espCache[plr] = nil
    end
end

Players.PlayerRemoving:Connect(cleanESP)

local fovCircle = newDraw("Circle",{
    Radius=CFG.aim_fov, Thickness=1, Color=COLOR.fov,
    Filled=false, NumSides=80, Visible=false,
})

-- ── Chams (highlight) ──────────────────────────────
local chamCache = {}

local function setCham(plr, on)
    local char = plr.Character
    if not char then return end
    if on then
        if not chamCache[plr] then
            local hi = Instance.new("SelectionBox")
            hi.Color3        = COLOR.enemy
            hi.LineThickness = 0.04
            hi.Adornee       = char
            hi.Parent        = char
            chamCache[plr]   = hi
        end
    else
        if chamCache[plr] then
            chamCache[plr]:Destroy()
            chamCache[plr] = nil
        end
    end
end

-- ══════════════════════════════════════════════════════════════════
--  ANTİ-BAN + ADMİN DETECT
-- ══════════════════════════════════════════════════════════════════
local ADMINS = {
    "Gamer_Robot","Mrchicken","asimo3089","badcc","KreekCraft",
    "Bloxfruits_MOD","BloxFruits_Dev","Roblox","PlatinumFalls",
    "Litobird","Seranok","Lefty","AxisAngle",
}

local function isAdmin(p)
    local n = p.Name:lower()
    for _, a in ipairs(ADMINS) do
        if n == a:lower() then return true end
    end
    return false
end

local function leaveServer()
    CFG.esp = false; CFG.aim = false
    if CFG.auto_rejoin then
        pcall(function()
            TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
        end)
    end
    task.wait(2)
    pcall(function() game:Shutdown() end)
end

local function serverHop()
    local ok, servers = pcall(function()
        local url = "https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?limit=100"
        local res  = HTTP:JSONDecode(game:HttpGet(url))
        return res.data
    end)
    if not ok or not servers then return end
    table.sort(servers, function(a,b) return a.playing < b.playing end)
    for _, s in ipairs(servers) do
        if s.id ~= game.JobId and s.playing < s.maxPlayers then
            pcall(function() TS:TeleportToPlaceInstance(game.PlaceId, s.id, LP) end)
            return
        end
    end
end

if CFG.admin_detect then
    Players.PlayerAdded:Connect(function(p)
        task.wait(0.8)
        if isAdmin(p) then task.spawn(leaveServer) end
    end)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and isAdmin(p) then task.spawn(leaveServer) end
    end
end

-- Anti-kick remote override
if CFG.anti_kick then
    pcall(function()
        local meta = getrawmetatable(game)
        local old  = meta.__namecall
        setreadonly(meta, false)
        meta.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if method == "Kick" and self == LP then return end
            return old(self, ...)
        end)
        setreadonly(meta, true)
    end)
end

-- ══════════════════════════════════════════════════════════════════
--  ANTİ-AFK
-- ══════════════════════════════════════════════════════════════════
local afkT = 0
RunService.Heartbeat:Connect(function(dt)
    if not CFG.anti_afk then return end
    afkT = afkT + dt
    if afkT >= 55 then
        afkT = 0
        VIM:SendMouseMoveEvent(1,0,game)
        VIM:SendMouseMoveEvent(-1,0,game)
        pcall(function()
            StarterGui:SetCore("SendNotification",{
                Title="Noisy Cheat"; Text="Anti-AFK aktif ✅"; Duration=2;
            })
        end)
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  RENDER — ESP + FOV + CHAMS
-- ══════════════════════════════════════════════════════════════════
RunService.RenderStepped:Connect(function()
    local vp = Camera.ViewportSize
    fovCircle.Position = Vector2.new(vp.X/2, vp.Y/2)
    fovCircle.Radius   = CFG.aim_fov
    fovCircle.Visible  = CFG.aim

    local myHRP = hrp()

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LP then continue end

        -- Chams
        if CFG.esp_chams then setCham(plr, true)
        else setCham(plr, false) end

        local obj  = getESP(plr)
        local pc   = plr.Character
        local ph   = pc and pc:FindFirstChildOfClass("Humanoid")

        if not CFG.esp or not pc or not ph or ph.Health <= 0 or not myHRP then
            for _,d in pairs(obj) do d.Visible = false end
            continue
        end

        local root = pc:FindFirstChild("HumanoidRootPart")
        if not root then
            for _,d in pairs(obj) do d.Visible = false end
            continue
        end

        local d3 = dist3(myHRP.Position, root.Position)
        if d3 > CFG.esp_max then
            for _,d in pairs(obj) do d.Visible = false end
            continue
        end

        local x1,y1,x2,y2 = bbox(pc)
        if not x1 then
            for _,d in pairs(obj) do d.Visible = false end
            continue
        end
        local w, h = x2-x1, y2-y1

        -- Kutu
        obj.box.Position = Vector2.new(x1,y1)
        obj.box.Size     = Vector2.new(w,h)
        obj.box.Color    = COLOR.enemy
        obj.box.Visible  = CFG.esp_box

        -- İsim
        obj.name.Text     = plr.DisplayName
        obj.name.Position = Vector2.new(x1+w/2, y1-18)
        obj.name.Color    = COLOR.enemy
        obj.name.Visible  = CFG.esp_name

        -- Can barı
        local ratio = math.clamp(ph.Health/ph.MaxHealth, 0, 1)
        local bh    = h * ratio
        obj.hp.Position = Vector2.new(x1-6, y1+h-bh)
        obj.hp.Size     = Vector2.new(4, bh)
        obj.hp.Color    = Color3.fromRGB(math.floor((1-ratio)*255), math.floor(ratio*255), 0)
        obj.hp.Visible  = CFG.esp_hp

        -- Mesafe
        obj.dist.Text     = string.format("%.0f st", d3)
        obj.dist.Position = Vector2.new(x1+w/2, y2+3)
        obj.dist.Color    = Color3.fromRGB(180,180,180)
        obj.dist.Visible  = CFG.esp_dist

        -- Tracer
        if CFG.esp_tracer then
            obj.tracer.From    = Vector2.new(vp.X/2, vp.Y)
            local sp2, _       = w2s(root.Position)
            obj.tracer.To      = sp2
            obj.tracer.Visible = true
        else
            obj.tracer.Visible = false
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  AİMBOT
-- ══════════════════════════════════════════════════════════════════
RunService.Heartbeat:Connect(function()
    if not CFG.aim then return end
    if not UIS:IsMouseButtonPressed(CFG.key_aim) then return end
    local _, pos = nearestPlayer(false)
    if not pos then return end
    local sp, vis = w2s(pos)
    if not vis then return end
    local ctr   = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local delta = (sp - ctr) * CFG.aim_smooth
    mousemoverel(delta.X, delta.Y)
end)

-- Aim TP (T tuşu)
UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == CFG.key_tp_aim and CFG.tp_aim then
        local ch, pos = nearestPlayer(false)
        if ch then
            local root = ch:FindFirstChild("HumanoidRootPart")
            if root then teleport(root.Position, Vector3.new(0,2,3)) end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  KILL AURA
-- ══════════════════════════════════════════════════════════════════
task.spawn(function()
    while true do
        task.wait(CFG.kill_aura_delay)
        if not CFG.kill_aura then continue end
        local myR = hrp(); if not myR then continue end
        for _, p in ipairs(Players:GetPlayers()) do
            if p == LP then continue end
            local pc = p.Character
            local pr = pc and pc:FindFirstChild("HumanoidRootPart")
            local ph = pc and pc:FindFirstChildOfClass("Humanoid")
            if not pr or not ph or ph.Health <= 0 then continue end
            if dist3(myR.Position, pr.Position) <= CFG.kill_aura_range then
                click()
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  MOB FARM
-- ══════════════════════════════════════════════════════════════════
task.spawn(function()
    while true do
        task.wait(CFG.mob_delay)
        if not CFG.mob_farm then continue end
        local h = hum(); if not h or h.Health <= 0 then task.wait(1); continue end
        local mob = nearestNPC(CFG.mob_range)
        if mob then
            local r = mob:FindFirstChild("HumanoidRootPart")
            if r then
                teleport(r.Position)
                task.wait(0.08)
                click()
                if CFG.mastery then
                    task.wait(0.05)
                    pressKey(CFG.mastery_key)
                end
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  BOSS FARM
-- ══════════════════════════════════════════════════════════════════
local BOSS_TAGS = {
    "magma admiral","order","rip_indra","darkbeard","don swan","wysper",
    "golden buddha","stone","tide keeper","cursed captain","greybeard",
    "snow god","mob lord","military detective","pirate millionaire",
    "diamond","instinct master","mythological pirate","light god",
    "floating turtle boss","leviathan","sea beast",
}

task.spawn(function()
    while true do
        task.wait(0.8)
        if not CFG.boss_farm then continue end
        local h = hum(); if not h or h.Health <= 0 then task.wait(1); continue end
        local boss = nearestByName(BOSS_TAGS, CFG.boss_range)
        if boss then
            local r = boss:FindFirstChild("HumanoidRootPart")
                   or boss:FindFirstChildOfClass("BasePart")
            if r then
                teleport(r:IsA("BasePart") and r.Position or r.Position)
                task.wait(0.08)
                click()
                if CFG.mastery then task.wait(0.05); pressKey(CFG.mastery_key) end
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  BOUNTY FARM
-- ══════════════════════════════════════════════════════════════════
task.spawn(function()
    while true do
        task.wait(CFG.bounty_delay)
        if not CFG.bounty_farm then continue end
        local h = hum(); if not h or h.Health <= 0 then task.wait(1); continue end
        local myR = hrp(); if not myR then continue end

        local best, bestD = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p == LP then continue end
            local pls = p:FindFirstChild("leaderstats")
            local bv  = pls and (pls:FindFirstChild("Bounty") or pls:FindFirstChild("Ödül"))
            if not bv or bv.Value < CFG.bounty_min then continue end
            local pc = p.Character
            local pr = pc and pc:FindFirstChild("HumanoidRootPart")
            local ph = pc and pc:FindFirstChildOfClass("Humanoid")
            if not pr or not ph or ph.Health <= 0 then continue end
            local d = dist3(myR.Position, pr.Position)
            if d < bestD then bestD = d; best = p end
        end

        if best and best.Character then
            local r = best.Character:FindFirstChild("HumanoidRootPart")
            if r then
                teleport(r.Position, Vector3.new(0,2,2))
                task.wait(0.08)
                click()
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  FRUIT FARM + SNIPER
-- ══════════════════════════════════════════════════════════════════
task.spawn(function()
    while true do
        task.wait(0.4)
        if not CFG.fruit_farm then continue end
        local myR = hrp(); if not myR then continue end
        local maxR = CFG.fruit_sniper and 999999 or CFG.fruit_range

        for _, obj in ipairs(Workspace:GetDescendants()) do
            local n = obj.Name:lower()
            if (n:find("fruit") or n:find("devil") or n:find("meyve"))
               and obj:IsA("BasePart") then
                local d = dist3(myR.Position, obj.Position)
                if d < maxR then
                    teleport(obj.Position, Vector3.new(0,2,0))
                    task.wait(0.1)
                    fireProx(obj.Parent)
                    task.wait(0.4)
                end
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  CHEST FARM
-- ══════════════════════════════════════════════════════════════════
task.spawn(function()
    while true do
        task.wait(0.5)
        if not CFG.chest_farm then continue end
        local myR = hrp(); if not myR then continue end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            local n = obj.Name:lower()
            if n:find("chest") or n:find("sandik") or n:find("treasure") or n:find("crate") then
                local base = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildOfClass("BasePart"))
                           or (obj:IsA("BasePart") and obj)
                if base then
                    local d = dist3(myR.Position, base.Position)
                    if d < CFG.chest_range then
                        teleport(base.Position, Vector3.new(0,2,0))
                        task.wait(0.1)
                        fireProx(obj:IsA("Model") and obj or obj.Parent)
                        task.wait(0.4)
                    end
                end
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  SEA EVENT FARM
-- ══════════════════════════════════════════════════════════════════
local SEA_TAGS = {"ship","shark","leviathan","rumble","tide","sea beast","raid","pirate fleet"}

task.spawn(function()
    while true do
        task.wait(1)
        if not CFG.sea_farm then continue end
        local h = hum(); if not h or h.Health <= 0 then task.wait(1); continue end
        local obj = nearestByName(SEA_TAGS, CFG.sea_range)
        if obj then
            local r = obj:FindFirstChild("HumanoidRootPart")
                   or obj:FindFirstChildOfClass("BasePart")
            if r then
                teleport(r.Position, Vector3.new(0,4,5))
                task.wait(0.1)
                click()
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  AUTO STAT
-- ══════════════════════════════════════════════════════════════════
-- Blox Fruits stat sistemi Remote'a göre çalışır.
-- Remote adı güncellemelerle değişebilir; aşağıdaki yol yaygın olanı.
task.spawn(function()
    while true do
        task.wait(5)
        if not CFG.auto_stat then continue end
        local statPoints = ls() and ls():FindFirstChild("StatPoints")
        if not statPoints or statPoints.Value <= 0 then continue end

        -- Remote Finder
        local function findRemote(name)
            for _, v in ipairs(game:GetDescendants()) do
                if (v:IsA("RemoteEvent") or v:IsA("RemoteFunction")) and v.Name:lower():find(name:lower()) then
                    return v
                end
            end
        end

        local remote = findRemote("Stat") or findRemote("Upgrade") or findRemote("AddStat")
        if remote then
            pcall(function()
                if remote:IsA("RemoteEvent") then
                    remote:FireServer(CFG.auto_stat_target, statPoints.Value)
                else
                    remote:InvokeServer(CFG.auto_stat_target, statPoints.Value)
                end
            end)
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  HAREKET SİSTEMLERİ
-- ══════════════════════════════════════════════════════════════════
-- Hızlanma
RunService.Heartbeat:Connect(function()
    if not CFG.hiz then return end
    local h = hum(); if h then h.WalkSpeed = 16 * CFG.hiz_x end
end)

-- Uçma
RunService.Heartbeat:Connect(function()
    if not CFG.fly then return end
    local r = hrp(); if not r then return end
    local cf = Camera.CFrame
    local mv = Vector3.new(0,0,0)
    local spd = CFG.fly_spd
    if UIS:IsKeyDown(Enum.KeyCode.W) then mv = mv + (-cf.LookVector)  * spd end
    if UIS:IsKeyDown(Enum.KeyCode.S) then mv = mv + cf.LookVector    * spd end
    if UIS:IsKeyDown(Enum.KeyCode.A) then mv = mv + (-cf.RightVector) * spd end
    if UIS:IsKeyDown(Enum.KeyCode.D) then mv = mv + cf.RightVector   * spd end
    local vy = UIS:IsKeyDown(Enum.KeyCode.Space)       and  spd or
               UIS:IsKeyDown(Enum.KeyCode.LeftControl) and -spd or 0
    r.Velocity = Vector3.new(mv.X, vy, mv.Z)
end)

-- NoClip
RunService.Stepped:Connect(function()
    if not CFG.noclip then return end
    local c = chr(); if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end)

-- Infinite Jump
UIS.JumpRequest:Connect(function()
    if not CFG.inf_jump then return end
    local h = hum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

-- ══════════════════════════════════════════════════════════════════
--  FULLBRIGHT
-- ══════════════════════════════════════════════════════════════════
local origAmb  = Lighting.Ambient
local origBrg  = Lighting.Brightness
local function setFullbright(on)
    if on then
        Lighting.Ambient   = Color3.new(1,1,1)
        Lighting.Brightness= 2
    else
        Lighting.Ambient   = origAmb
        Lighting.Brightness= origBrg
    end
end

-- ══════════════════════════════════════════════════════════════════
--  AUTO EAT
-- ══════════════════════════════════════════════════════════════════
local eatTimer = 0
RunService.Heartbeat:Connect(function(dt)
    if not CFG.auto_eat then return end
    eatTimer = eatTimer + dt
    if eatTimer < 3 then return end
    eatTimer = 0
    local h = hum(); if not h or h.Health > h.MaxHealth * 0.65 then return end
    local bp = LP:FindFirstChild("Backpack")
    if not bp then return end
    for _, item in ipairs(bp:GetChildren()) do
        if item:IsA("Tool") then
            local n = item.Name:lower()
            if n:find("food") or n:find("yemek") or n:find("eat") or n:find("heal") then
                item.Parent = chr()
                task.wait(0.1)
                click()
                task.wait(0.2)
                local c = chr()
                local t = c and c:FindFirstChild(item.Name)
                if t then t.Parent = bp end
                break
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
--  SERVER HOP (düşünce veya manuel)
-- ══════════════════════════════════════════════════════════════════
LP.CharacterAdded:Connect(function(char)
    if not CFG.auto_rejoin then return end
    char:WaitForChild("Humanoid").Died:Connect(function()
        task.wait(3)
        pcall(function()
            TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
        end)
    end)
end)

-- ══════════════════════════════════════════════════════════════════
--  GUI — NOISY CHEAT v3 MENÜSÜ
-- ══════════════════════════════════════════════════════════════════
local SG = Instance.new("ScreenGui")
SG.Name           = "NoisyCheatV3"
SG.ResetOnSpawn   = false
SG.IgnoreGuiInset = true
SG.DisplayOrder   = 999

pcall(function()
    if isSynapse then syn.protect_gui(SG) end
    SG.Parent = game:GetService("CoreGui")
end)
if not SG.Parent or SG.Parent ~= game:GetService("CoreGui") then
    SG.Parent = PlayerGui
end

-- ── TEMA ──────────────────────────────────────────
local T = {
    bg       = Color3.fromRGB(10,  10,  16),
    panel    = Color3.fromRGB(16,  16,  26),
    accent   = Color3.fromRGB(0,   160, 255),
    accent2  = Color3.fromRGB(120, 0,   255),
    on       = Color3.fromRGB(0,   200, 100),
    off      = Color3.fromRGB(200, 40,  40),
    text     = Color3.fromRGB(220, 220, 230),
    textDim  = Color3.fromRGB(120, 120, 140),
    border   = Color3.fromRGB(0,   130, 220),
    tabOn    = Color3.fromRGB(0,   130, 255),
    tabOff   = Color3.fromRGB(22,  22,  36),
    notif    = Color3.fromRGB(0,   200, 100),
}

-- ── PENCERE ───────────────────────────────────────
local Win = Instance.new("Frame", SG)
Win.Name              = "Win"
Win.Size              = UDim2.new(0, 360, 0, 540)
Win.Position          = UDim2.new(0, 24, 0.5, -270)
Win.BackgroundColor3  = T.bg
Win.BorderSizePixel   = 0
Win.Active            = true
Win.Draggable         = true
Win.ClipsDescendants  = true

local WinCorner = Instance.new("UICorner", Win)
WinCorner.CornerRadius = UDim.new(0, 12)

-- Gradient kenarı
local stroke = Instance.new("UIStroke", Win)
stroke.Color     = T.accent
stroke.Thickness = 1.5

-- ── BAŞLIK ────────────────────────────────────────
local Header = Instance.new("Frame", Win)
Header.Size            = UDim2.new(1,0,0,46)
Header.BackgroundColor3= T.panel
Header.BorderSizePixel = 0

local HCorner = Instance.new("UICorner", Header)
HCorner.CornerRadius = UDim.new(0,12)

local HGrad = Instance.new("UIGradient", Header)
HGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, T.accent),
    ColorSequenceKeypoint.new(1, T.accent2),
}
HGrad.Rotation = 90

local HTitle = Instance.new("TextLabel", Header)
HTitle.Size              = UDim2.new(1,-52,1,0)
HTitle.Position          = UDim2.new(0,14,0,0)
HTitle.BackgroundTransparency = 1
HTitle.Text              = "🔊 NOISY CHEAT  v3  |  Blox Fruits"
HTitle.TextColor3        = Color3.new(1,1,1)
HTitle.Font              = Enum.Font.GothamBold
HTitle.TextSize          = 14
HTitle.TextXAlignment    = Enum.TextXAlignment.Left

local CloseBtn = Instance.new("TextButton", Header)
CloseBtn.Size            = UDim2.new(0,30,0,30)
CloseBtn.Position        = UDim2.new(1,-38,0.5,-15)
CloseBtn.Text            = "✕"
CloseBtn.Font            = Enum.Font.GothamBold
CloseBtn.TextSize        = 13
CloseBtn.TextColor3      = Color3.new(1,1,1)
CloseBtn.BackgroundColor3= Color3.fromRGB(180,30,30)
CloseBtn.BorderSizePixel = 0
local cc = Instance.new("UICorner",CloseBtn); cc.CornerRadius=UDim.new(0,6)
CloseBtn.MouseButton1Click:Connect(function() Win.Visible = false end)

-- ── BİLDİRİM ŞERIDI ───────────────────────────────
local Notif = Instance.new("TextLabel", Win)
Notif.Size              = UDim2.new(1,-20,0,20)
Notif.Position          = UDim2.new(0,10,0,50)
Notif.BackgroundTransparency = 1
Notif.Text              = "✅ Noisy Cheat v3 — Her şey hazır"
Notif.TextColor3        = T.notif
Notif.Font              = Enum.Font.Gotham
Notif.TextSize          = 11
Notif.TextXAlignment    = Enum.TextXAlignment.Left

local function notify(msg, col)
    Notif.Text       = "⚡ " .. msg
    Notif.TextColor3 = col or T.notif
    task.delay(4, function() Notif.Text = "✅ Hazır" end)
end

-- ── SEKME ÇUBUĞU ──────────────────────────────────
local TABS   = {"ESP","Combat","Farm","Hareket","Misc"}
local curTab = "ESP"

local TabBar = Instance.new("Frame", Win)
TabBar.Size              = UDim2.new(1,-20,0,32)
TabBar.Position          = UDim2.new(0,10,0,74)
TabBar.BackgroundTransparency = 1

local TabLayout = Instance.new("UIListLayout", TabBar)
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding       = UDim.new(0,4)

local tabBtns   = {}
local tabPanels = {}

-- ── SCROLL ALANI ──────────────────────────────────
local Scroll = Instance.new("ScrollingFrame", Win)
Scroll.Size              = UDim2.new(1,-20,1,-120)
Scroll.Position          = UDim2.new(0,10,0,112)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel   = 0
Scroll.ScrollBarThickness= 3
Scroll.ScrollBarImageColor3 = T.border
Scroll.CanvasSize        = UDim2.new(0,0,0,0)

local ScrollLayout = Instance.new("UIListLayout", Scroll)
ScrollLayout.Padding   = UDim.new(0,0)
ScrollLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Paneller Scroll içine gömülü (tab başına bir Frame)
for _, tabName in ipairs(TABS) do
    -- Sekme butonu
    local btn = Instance.new("TextButton", TabBar)
    btn.Size            = UDim2.new(0, 60, 1, 0)
    btn.Text            = tabName
    btn.Font            = Enum.Font.GothamSemibold
    btn.TextSize        = 11
    btn.TextColor3      = T.text
    btn.BackgroundColor3= T.tabOff
    btn.BorderSizePixel = 0
    local bc = Instance.new("UICorner",btn); bc.CornerRadius=UDim.new(0,6)
    tabBtns[tabName] = btn

    -- İçerik paneli
    local panel = Instance.new("Frame", Scroll)
    panel.Name              = tabName
    panel.Size              = UDim2.new(1,0,0,0)
    panel.BackgroundTransparency = 1
    panel.AutomaticSize     = Enum.AutomaticSize.Y
    panel.Visible           = tabName == curTab
    panel.LayoutOrder       = 0
    local pl = Instance.new("UIListLayout", panel)
    pl.Padding   = UDim.new(0,5)
    pl.SortOrder = Enum.SortOrder.LayoutOrder
    tabPanels[tabName] = panel

    btn.MouseButton1Click:Connect(function()
        curTab = tabName
        for _, t in ipairs(TABS) do
            tabPanels[t].Visible          = t == tabName
            tabBtns[t].BackgroundColor3   = t == tabName and T.tabOn or T.tabOff
            tabBtns[t].TextColor3         = t == tabName and Color3.new(1,1,1) or T.text
        end
    end)
end

-- İlk sekme aktif
tabBtns[curTab].BackgroundColor3 = T.tabOn
tabBtns[curTab].TextColor3       = Color3.new(1,1,1)

ScrollLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Scroll.CanvasSize = UDim2.new(0,0,0, ScrollLayout.AbsoluteContentSize.Y + 10)
end)

-- ── ELEMENT BUILDER'LAR ───────────────────────────
local function catLabel(parent, text, order)
    local f = Instance.new("Frame", parent)
    f.Size              = UDim2.new(1,0,0,26)
    f.BackgroundColor3  = Color3.fromRGB(0,100,180)
    f.BorderSizePixel   = 0
    f.LayoutOrder       = order or 0
    local c2 = Instance.new("UICorner",f); c2.CornerRadius=UDim.new(0,5)
    local lb = Instance.new("TextLabel",f)
    lb.Size              = UDim2.new(1,0,1,0)
    lb.BackgroundTransparency = 1
    lb.Text              = "  " .. text
    lb.TextColor3        = Color3.new(1,1,1)
    lb.Font              = Enum.Font.GothamBold
    lb.TextSize          = 12
    lb.TextXAlignment    = Enum.TextXAlignment.Left
    return f
end

local function toggle(parent, label, desc, default, onChange, order)
    local row = Instance.new("Frame", parent)
    row.Size              = UDim2.new(1,0,0,46)
    row.BackgroundColor3  = T.panel
    row.BorderSizePixel   = 0
    row.LayoutOrder       = order or 0
    local rc = Instance.new("UICorner",row); rc.CornerRadius=UDim.new(0,8)

    local lbl = Instance.new("TextLabel",row)
    lbl.Size              = UDim2.new(1,-68,0,20)
    lbl.Position          = UDim2.new(0,10,0,4)
    lbl.BackgroundTransparency = 1
    lbl.Text              = label
    lbl.TextColor3        = T.text
    lbl.Font              = Enum.Font.GothamSemibold
    lbl.TextSize          = 13
    lbl.TextXAlignment    = Enum.TextXAlignment.Left

    local sub = Instance.new("TextLabel",row)
    sub.Size              = UDim2.new(1,-68,0,16)
    sub.Position          = UDim2.new(0,10,0,24)
    sub.BackgroundTransparency = 1
    sub.Text              = desc
    sub.TextColor3        = T.textDim
    sub.Font              = Enum.Font.Gotham
    sub.TextSize          = 10
    sub.TextXAlignment    = Enum.TextXAlignment.Left

    local btn = Instance.new("TextButton",row)
    btn.Size              = UDim2.new(0,52,0,24)
    btn.Position          = UDim2.new(1,-60,0.5,-12)
    btn.Text              = default and "AÇIK" or "KAPALI"
    btn.Font              = Enum.Font.GothamBold
    btn.TextSize          = 11
    btn.TextColor3        = Color3.new(1,1,1)
    btn.BackgroundColor3  = default and T.on or T.off
    btn.BorderSizePixel   = 0
    local bc = Instance.new("UICorner",btn); bc.CornerRadius=UDim.new(0,5)

    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text            = state and "AÇIK" or "KAPALI"
        btn.BackgroundColor3= state and T.on or T.off
        onChange(state)
        notify(label .. ": " .. (state and "Açıldı ✅" or "Kapatıldı ❌"),
               state and T.on or T.off)
    end)
    return row
end

-- ══════════════════════════════════════════════════════════════════
--  TAB İÇERİKLERİ
-- ══════════════════════════════════════════════════════════════════

-- ── ESP SEKMESİ ───────────────────────────────────
do local p = tabPanels["ESP"]
    catLabel(p, "OYUNCU TESPİTİ", 1)
    toggle(p,"ESP Aktif",         "Tüm ESP sistemleri",         CFG.esp,        function(v) CFG.esp=v end,         2)
    toggle(p,"Kutu",              "Oyuncu etrafı kutu",         CFG.esp_box,    function(v) CFG.esp_box=v end,     3)
    toggle(p,"İsim",              "Kullanıcı adı",              CFG.esp_name,   function(v) CFG.esp_name=v end,    4)
    toggle(p,"Can Barı",          "HP göstergesi",              CFG.esp_hp,     function(v) CFG.esp_hp=v end,      5)
    toggle(p,"Mesafe",            "Stud cinsinden uzaklık",     CFG.esp_dist,   function(v) CFG.esp_dist=v end,    6)
    toggle(p,"Tracer",            "Ekran ortasından çizgi",     CFG.esp_tracer, function(v) CFG.esp_tracer=v end,  7)
    toggle(p,"Chams",             "Oyuncuları renklendir",      CFG.esp_chams,  function(v) CFG.esp_chams=v end,   8)
end

-- ── COMBAT SEKMESİ ────────────────────────────────
do local p = tabPanels["Combat"]
    catLabel(p, "AIMBOT", 1)
    toggle(p,"Aimbot",            "Sağ tık = hedefe kilitle",   CFG.aim,        function(v) CFG.aim=v end,         2)
    toggle(p,"Görüş Kontrolü",    "Duvar arkasını hedefleme",   CFG.aim_vis_check,function(v)CFG.aim_vis_check=v end,3)
    toggle(p,"Aim TP (T)",        "T ile hedefe ışınlan",       CFG.tp_aim,     function(v) CFG.tp_aim=v end,      4)
    catLabel(p, "SALDIRI", 5)
    toggle(p,"Kill Aura",         "Yakındaki herkese vur",      CFG.kill_aura,  function(v) CFG.kill_aura=v end,   6)
end

-- ── FARM SEKMESİ ──────────────────────────────────
do local p = tabPanels["Farm"]
    catLabel(p, "DÜŞMAN", 1)
    toggle(p,"Mob Farm",          "NPC otomatik öldür",         CFG.mob_farm,   function(v) CFG.mob_farm=v end,    2)
    toggle(p,"Boss Farm",         "Boss otomatik öldür",        CFG.boss_farm,  function(v) CFG.boss_farm=v end,   3)
    toggle(p,"Bounty Kasma",      "Bounty'li oyuncuya saldır",  CFG.bounty_farm,function(v)CFG.bounty_farm=v end,  4)
    toggle(p,"Mastery Farm",      "Kill+Z ability = mastery",   CFG.mastery,    function(v) CFG.mastery=v end,     5)
    catLabel(p, "TOPLAMA", 6)
    toggle(p,"Fruit Farm",        "Yerdeki meyve topla",        CFG.fruit_farm, function(v) CFG.fruit_farm=v end,  7)
    toggle(p,"Fruit Sniper",      "Tüm haritada meyve topla",   CFG.fruit_sniper,function(v)CFG.fruit_sniper=v end,8)
    toggle(p,"Sandık Farm",       "Chest/Crate otomatik aç",    CFG.chest_farm, function(v) CFG.chest_farm=v end,  9)
    toggle(p,"Sea Event Farm",    "Deniz etkinliği boss kill",  CFG.sea_farm,   function(v) CFG.sea_farm=v end,    10)
    catLabel(p, "OTO", 11)
    toggle(p,"Auto Stat",         "Stat puanı otomatik ver",    CFG.auto_stat,  function(v) CFG.auto_stat=v end,   12)
end

-- ── HAREKET SEKMESİ ───────────────────────────────
do local p = tabPanels["Hareket"]
    catLabel(p, "FİZİK", 1)
    toggle(p,"Hızlanma ×2.5",    "Yürüme hızı arttır",         CFG.hiz,        function(v) CFG.hiz=v end,         2)
    toggle(p,"Uçma",              "WASD+Space/Ctrl ile uç",     CFG.fly,        function(v) CFG.fly=v end,         3)
    toggle(p,"NoClip",            "Duvarlardan geç",             CFG.noclip,     function(v) CFG.noclip=v end,      4)
    toggle(p,"Sonsuz Zıplama",    "Her zıplamada tekrar zıpla", CFG.inf_jump,   function(v) CFG.inf_jump=v end,    5)
end

-- ── MİSC SEKMESİ ──────────────────────────────────
do local p = tabPanels["Misc"]
    catLabel(p, "KORUMA", 1)
    toggle(p,"Admin Detect",      "Admin gelince çık",          CFG.admin_detect,function(v)CFG.admin_detect=v end, 2)
    toggle(p,"Anti-AFK",          "AFK kick'i engelle",         CFG.anti_afk,   function(v) CFG.anti_afk=v end,    3)
    toggle(p,"Anti-Kick",         "Kick komutu engelle",        CFG.anti_kick,  function(v) CFG.anti_kick=v end,   4)
    catLabel(p, "OTO", 5)
    toggle(p,"Oto Ye",            "Can az → yemek ye",          CFG.auto_eat,   function(v) CFG.auto_eat=v end,    6)
    toggle(p,"Auto Rejoin",       "Ölünce aynı sunucuya dön",   CFG.auto_rejoin,function(v) CFG.auto_rejoin=v end, 7)
    catLabel(p, "GÖRSEL", 8)
    toggle(p,"Fullbright",        "Karanlığı kaldır",           CFG.fullbright, function(v)
        CFG.fullbright = v; setFullbright(v)
    end, 9)
    catLabel(p, "SUNUCU", 10)

    -- Server Hop butonu (toggle değil tek atış)
    local shRow = Instance.new("Frame", p)
    shRow.Size              = UDim2.new(1,0,0,40)
    shRow.BackgroundColor3  = T.panel
    shRow.BorderSizePixel   = 0
    shRow.LayoutOrder       = 11
    local shc = Instance.new("UICorner",shRow); shc.CornerRadius=UDim.new(0,8)
    local shBtn = Instance.new("TextButton", shRow)
    shBtn.Size              = UDim2.new(0.9,0,0,28)
    shBtn.Position          = UDim2.new(0.05,0,0.5,-14)
    shBtn.Text              = "🔁  Server Hop — Daha iyi sunucuya atla"
    shBtn.Font              = Enum.Font.GothamSemibold
    shBtn.TextSize          = 12
    shBtn.TextColor3        = Color3.new(1,1,1)
    shBtn.BackgroundColor3  = Color3.fromRGB(80,0,200)
    shBtn.BorderSizePixel   = 0
    local shc2 = Instance.new("UICorner",shBtn); shc2.CornerRadius=UDim.new(0,6)
    shBtn.MouseButton1Click:Connect(function()
        notify("Server hop başlatıldı...", T.accent)
        task.spawn(serverHop)
    end)
end

-- ── MENU AÇMA/KAPAMA ──────────────────────────────
UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == CFG.key_menu then
        Win.Visible = not Win.Visible
    end
end)

-- ── AÇILIŞ BİLDİRİMİ ─────────────────────────────
task.delay(1, function()
    pcall(function()
        StarterGui:SetCore("SendNotification",{
            Title   = "Noisy Cheat v3";
            Text    = "Yüklendi ✅ — Insert tuşu ile menüyü aç";
            Duration= 5;
        })
    end)
end)

notify("Noisy Cheat v3 — absolute olliE, gng 🔥", T.accent)
print("[Noisy Cheat v3] Yüklendi — Insert = menü")
