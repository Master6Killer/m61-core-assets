--[[
    M61 - Wonder Chase Instant UGC & Coins
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")

local LP = Players.LocalPlayer
local COINS_STEP = 100
local COINS_INTERVAL = 0.35
local COINS_CAP = 100000000
local CLAIM_INTERVAL = 2.6

local C = {
    Bg       = Color3.fromRGB(6, 8, 16),
    Panel    = Color3.fromRGB(12, 16, 30),
    Card     = Color3.fromRGB(18, 24, 42),
    Accent   = Color3.fromRGB(0, 230, 255),
    Accent2  = Color3.fromRGB(130, 80, 255),
    Text     = Color3.fromRGB(235, 245, 255),
    Muted    = Color3.fromRGB(130, 150, 180),
    Green    = Color3.fromRGB(0, 255, 180),
    Red      = Color3.fromRGB(255, 70, 110),
    Yellow   = Color3.fromRGB(255, 220, 60),
    DarkText = Color3.fromRGB(8, 12, 22),
}

local function getServices()
    local ok, rs = pcall(function()
        return ReplicatedStorage:WaitForChild("Packages", 5)
            :WaitForChild("Knit", 5)
            :WaitForChild("Services", 5)
            :WaitForChild("DataManagementService", 5)
            :WaitForChild("RF", 5)
    end)
    if not ok or not rs then return nil, nil end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local limited = modules and modules:FindFirstChild("LimitedUGC")
    local toolsMod = limited and limited:FindFirstChild("LimitedUGCTools")
    return rs, toolsMod
end

local RF, ToolsModule = getServices()
if not RF then
    warn("[M61] DataManagementService not found. Join Wonder Chase first.")
    return
end

local function deepcopy(v)
    if type(v) ~= "table" then return v end
    local out = {}
    for k, val in pairs(v) do out[k] = deepcopy(val) end
    return out
end

local function getActiveUGCs()
    if not ToolsModule then
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local limited = modules and modules:FindFirstChild("LimitedUGC")
        ToolsModule = limited and limited:FindFirstChild("LimitedUGCTools")
    end
    if not ToolsModule then return {} end
    local ok, data = pcall(function()
        local tools = require(ToolsModule)
        if tools.GetUGCPanelData then
            return tools:GetUGCPanelData()
        end
        return {}
    end)
    if ok and type(data) == "table" then return data end
    return {}
end

local productNames = {}
local function getAssetName(assetId)
    if productNames[assetId] then return productNames[assetId] end
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(assetId, Enum.InfoType.Asset)
    end)
    local name = (ok and type(info) == "table" and info.Name) or ("Asset " .. tostring(assetId))
    productNames[assetId] = name
    return name
end

local state = {
    ugcs = {},
    targetIndex = 1,
    autoClaim = false,
    autoCoins = false,
    coins = 0,
    alive = true,
}

local function refreshUGCs()
    state.ugcs = getActiveUGCs()
    if #state.ugcs == 0 then
        state.targetIndex = 1
    elseif state.targetIndex > #state.ugcs then
        state.targetIndex = 1
    end
end

local function currentTarget()
    return state.ugcs[state.targetIndex]
end

refreshUGCs()

local okCoins, startCoins = pcall(function() return RF.GetCoins:InvokeServer() end)
if okCoins and type(startCoins) == "number" then state.coins = startCoins end

local oldGui = LP.PlayerGui:FindFirstChild("M61_WonderChase")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "M61_WonderChase"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999999
gui.Parent = LP.PlayerGui

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(292, 328)
frame.Position = UDim2.new(0, 14, 0.5, -164)
frame.BackgroundColor3 = C.Bg
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = C.Accent
mainStroke.Thickness = 1.4
mainStroke.Transparency = 0.25
mainStroke.Parent = frame

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = frame

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 36)
top.BackgroundColor3 = C.Panel
top.BorderSizePixel = 0
top.Parent = frame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent = top

local topFix = Instance.new("Frame")
topFix.Size = UDim2.new(1, 0, 0, 14)
topFix.Position = UDim2.new(0, 0, 1, -14)
topFix.BackgroundColor3 = C.Panel
topFix.BorderSizePixel = 0
topFix.Parent = top

local title = Instance.new("TextLabel")
title.Text = "M61  \u00b7  WONDER"
title.Font = Enum.Font.GothamBlack
title.TextSize = 13
title.TextColor3 = C.Accent
title.BackgroundTransparency = 1
title.TextXAlignment = Enum.TextXAlignment.Left
title.Position = UDim2.new(0, 12, 0, 0)
title.Size = UDim2.new(1, -78, 1, 0)
title.Parent = top

local minBtn = Instance.new("TextButton")
minBtn.Text = "\u2212"
minBtn.Font = Enum.Font.GothamBlack
minBtn.TextSize = 15
minBtn.TextColor3 = C.Text
minBtn.BackgroundColor3 = C.Card
minBtn.BorderSizePixel = 0
minBtn.Position = UDim2.new(1, -58, 0, 6)
minBtn.Size = UDim2.fromOffset(22, 22)
minBtn.Parent = top
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Text = "\u00d7"
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextSize = 15
closeBtn.TextColor3 = C.Text
closeBtn.BackgroundColor3 = C.Accent2
closeBtn.BorderSizePixel = 0
closeBtn.Position = UDim2.new(1, -30, 0, 6)
closeBtn.Size = UDim2.fromOffset(22, 22)
closeBtn.Parent = top
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -36)
body.Position = UDim2.new(0, 0, 0, 36)
body.BackgroundTransparency = 1
body.Parent = frame

local function label(txt, y, h, col, size)
    local l = Instance.new("TextLabel")
    l.Text = txt
    l.Font = Enum.Font.GothamMedium
    l.TextSize = size or 11
    l.TextColor3 = col or C.Text
    l.BackgroundTransparency = 1
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextWrapped = true
    l.Position = UDim2.new(0, 12, 0, y)
    l.Size = UDim2.new(1, -24, 0, h or 16)
    l.Parent = body
    return l
end

local function btn(txt, x, y, w, h, bg)
    local b = Instance.new("TextButton")
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.TextColor3 = C.Text
    b.BackgroundColor3 = bg or C.Card
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Position = UDim2.fromOffset(x, y)
    b.Size = UDim2.fromOffset(w, h)
    b.Parent = body
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    local s = Instance.new("UIStroke")
    s.Color = C.Accent
    s.Thickness = 1
    s.Transparency = 0.65
    s.Parent = b
    return b
end

local coinsLabel  = label("Coins  \u00b7  loading...", 8, 15, C.Accent, 12)
local eventLabel  = label("Event  \u00b7  -", 25, 15, C.Text, 11)
local targetLabel = label("Target \u00b7  -", 42, 26, C.Muted, 11)

local line1 = Instance.new("Frame")
line1.Size = UDim2.new(1, -24, 0, 1)
line1.Position = UDim2.new(0, 12, 0, 72)
line1.BackgroundColor3 = C.Accent
line1.BackgroundTransparency = 0.75
line1.BorderSizePixel = 0
line1.Parent = body

local targetBtn  = btn("TARGET  1", 12, 82, 108, 28, C.Card)
local refreshBtn = btn("REFRESH", 128, 82, 152, 28, C.Card)

local claimNowBtn = btn("CLAIM NOW", 12, 118, 268, 34, C.Accent)
claimNowBtn.TextColor3 = C.DarkText
claimNowBtn.TextSize = 12

local buyBtn = btn("BUY  0 R$", 12, 158, 130, 30, C.Card)
local claimBtn = btn("AUTO CLAIM  OFF", 150, 158, 130, 30, C.Accent2)

local coinsBtn = btn("AUTO COINS  OFF", 12, 196, 268, 30, C.Accent2)

local line2 = Instance.new("Frame")
line2.Size = UDim2.new(1, -24, 0, 1)
line2.Position = UDim2.new(0, 12, 0, 236)
line2.BackgroundColor3 = C.Accent
line2.BackgroundTransparency = 0.75
line2.BorderSizePixel = 0
line2.Parent = body

local statusLabel = label("STATUS  \u00b7  Ready", 246, 28, C.Green, 11)
local hintLabel   = label("Claim Now = 1x  \u00b7  Auto Claim retry  \u00b7  Auto Coins +100 / detik", 276, 28, C.Muted, 10)

local function setStatus(text, color)
    if statusLabel and statusLabel.Parent then
        statusLabel.Text = "STATUS  \u00b7  " .. text
        statusLabel.TextColor3 = color or C.Text
    end
end

local function updateUI()
    if not gui.Parent then return end
    coinsLabel.Text = "Coins  \u00b7  " .. tostring(state.coins)

    local ev = state.ugcs[1]
    eventLabel.Text = ev and ("Event  \u00b7  " .. tostring(ev.UGCName)) or "Event  \u00b7  not found"

    local tgt = currentTarget()
    if tgt then
        targetLabel.Text = "Target \u00b7  " .. getAssetName(tgt.AssetID)
        targetBtn.Text = "TARGET  " .. tostring(state.targetIndex)
    else
        targetLabel.Text = "Target \u00b7  -"
        targetBtn.Text = "TARGET  -"
    end

    claimBtn.Text = state.autoClaim and "AUTO CLAIM  ON" or "AUTO CLAIM  OFF"
    claimBtn.BackgroundColor3 = state.autoClaim and C.Green or C.Accent2
    claimBtn.TextColor3 = state.autoClaim and C.DarkText or C.Text

    coinsBtn.Text = state.autoCoins and "AUTO COINS  ON" or "AUTO COINS  OFF"
    coinsBtn.BackgroundColor3 = state.autoCoins and C.Green or C.Accent2
    coinsBtn.TextColor3 = state.autoCoins and C.DarkText or C.Text
end

local function buildClaimPayload()
    local tgt = currentTarget()
    if not tgt then return nil, nil end
    local payload = deepcopy(tgt)
    payload.canClaimUgc = true
    payload.wasInTop200 = true
    payload.isInTodayTopUgcLeaderboard = true
    payload.isCurrentUGC = true
    payload.hasClaimedUgc = false
    payload.totalDrops = 1
    payload.playerScore = "999999"
    payload.claimTimeRemaining = 0
    return payload, tgt.AssetID
end

local RESPONSE_TEXT = {
    ["Already owned"] = "Already owned",
    ["Out of stock"] = "Sold out",
    ["Out of stock for current period"] = "Out of stock (period)",
    ["Prompt failed, 0 remaining items"] = "Sold out",
    ["Prompted"] = "Prompt muncul \u00b7 cek popup Roblox",
}

local function tryClaimOnce()
    local payload, keyAsset = buildClaimPayload()
    if not payload then
        setStatus("No UGC data", C.Red)
        return false
    end
    local ok, res = pcall(function()
        return RF.CheckUGCAward:InvokeServer(keyAsset, payload)
    end)
    if not ok then
        setStatus("Error: " .. tostring(res), C.Red)
        return false
    end
    if res == nil then
        setStatus("Cooldown \u00b7 retrying...", C.Yellow)
        return false
    end
    local label = RESPONSE_TEXT[res] or tostring(res)
    if res == "Prompted" or res == "Already owned" then
        setStatus(label, C.Green)
        return true
    elseif res == "Out of stock for current period" then
        setStatus(label .. " \u00b7 waiting", C.Yellow)
    elseif res == "Out of stock" or res == "Prompt failed, 0 remaining items" then
        setStatus(label, C.Yellow)
    else
        setStatus(label, C.Text)
    end
    return false
end

local function refreshCoins()
    local ok, c = pcall(function() return RF.GetCoins:InvokeServer() end)
    if ok and type(c) == "number" then
        state.coins = c
    end
end

targetBtn.MouseButton1Click:Connect(function()
    refreshUGCs()
    if #state.ugcs == 0 then
        setStatus("No active UGC", C.Red)
        return
    end
    state.targetIndex = (state.targetIndex % #state.ugcs) + 1
    updateUI()
    setStatus("Target \u2192 " .. state.targetIndex, C.Text)
end)

refreshBtn.MouseButton1Click:Connect(function()
    refreshUGCs()
    refreshCoins()
    updateUI()
    setStatus("Refreshed \u00b7 " .. #state.ugcs .. " UGC", C.Text)
end)

claimNowBtn.MouseButton1Click:Connect(function()
    refreshUGCs()
    updateUI()
    setStatus("Claiming...", C.Yellow)
    task.spawn(tryClaimOnce)
end)

buyBtn.MouseButton1Click:Connect(function()
    local tgt = currentTarget()
    if not tgt then
        setStatus("No UGC", C.Red)
        return
    end
    local ok, err = pcall(function()
        return MarketplaceService:PromptPurchase(LP, tgt.AssetID)
    end)
    if ok then
        setStatus("Prompt \u2192 " .. tostring(tgt.UGCName), C.Green)
    else
        setStatus("Blocked: " .. tostring(err), C.Red)
    end
end)

claimBtn.MouseButton1Click:Connect(function()
    state.autoClaim = not state.autoClaim
    updateUI()
    if state.autoClaim then
        setStatus("Auto Claim aktif", C.Yellow)
        task.spawn(function()
            while state.alive and state.autoClaim and gui.Parent do
                local done = tryClaimOnce()
                if done then
                    state.autoClaim = false
                    if gui.Parent then updateUI() end
                    break
                end
                task.wait(CLAIM_INTERVAL)
            end
        end)
    else
        setStatus("Auto Claim off", C.Text)
    end
end)

coinsBtn.MouseButton1Click:Connect(function()
    state.autoCoins = not state.autoCoins
    updateUI()
    if state.autoCoins then
        setStatus("Auto Coins +100 / detik", C.Yellow)
        task.spawn(function()
            local t = 0
            while state.alive and state.autoCoins and gui.Parent do
                if state.coins < COINS_CAP then
                    pcall(function() RF.AddCoins:InvokeServer(COINS_STEP) end)
                end
                t += 1
                if t % 8 == 0 then
                    refreshCoins()
                else
                    state.coins = math.min(COINS_CAP, state.coins + COINS_STEP)
                end
                if gui.Parent then updateUI() end
                task.wait(COINS_INTERVAL)
            end
        end)
    else
        refreshCoins()
        updateUI()
        setStatus("Auto Coins off", C.Text)
    end
end)

minBtn.MouseButton1Click:Connect(function()
    body.Visible = not body.Visible
    frame.Size = body.Visible and UDim2.fromOffset(292, 328) or UDim2.fromOffset(292, 36)
    minBtn.Text = body.Visible and "\u2212" or "+"
end)

closeBtn.MouseButton1Click:Connect(function()
    state.alive = false
    state.autoClaim = false
    state.autoCoins = false
    gui:Destroy()
end)

updateUI()
setStatus("Ready", C.Green)

task.spawn(function()
    while state.alive and gui.Parent do
        task.wait(5)
        if not state.autoCoins then refreshCoins() end
        if gui.Parent then updateUI() end
    end
end)
