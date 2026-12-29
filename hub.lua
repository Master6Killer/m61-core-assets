--[[
    M61 Self-Updating Hub
]]

local CONFIG_URL = "https://raw.githubusercontent.com/Master6Killer/m61-core-assets/main/cfg.lua"

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local C = {
    Bg      = Color3.fromRGB(8, 10, 18),
    Panel   = Color3.fromRGB(14, 18, 32),
    Card    = Color3.fromRGB(22, 28, 48),
    Accent  = Color3.fromRGB(0, 230, 255),
    Violet  = Color3.fromRGB(140, 90, 255),
    Text    = Color3.fromRGB(235, 245, 255),
    Muted   = Color3.fromRGB(140, 160, 185),
    Green   = Color3.fromRGB(0, 255, 170),
    Red     = Color3.fromRGB(255, 70, 110),
}

local old = LP.PlayerGui:FindFirstChild("M61_Hub")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "M61_Hub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999999
gui.Parent = LP.PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(280, 360)
frame.Position = UDim2.new(0, 16, 0.5, -180)
frame.BackgroundColor3 = C.Bg
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = C.Accent
stroke.Thickness = 1.3
stroke.Transparency = 0.3

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 38)
header.BackgroundColor3 = C.Panel
header.BorderSizePixel = 0
header.Parent = frame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local headerFix = Instance.new("Frame")
headerFix.Size = UDim2.new(1, 0, 0, 14)
headerFix.Position = UDim2.new(0, 0, 1, -14)
headerFix.BackgroundColor3 = C.Panel
headerFix.BorderSizePixel = 0
headerFix.Parent = header

local title = Instance.new("TextLabel")
title.Text = "M61  HUB"
title.Font = Enum.Font.GothamBlack
title.TextSize = 14
title.TextColor3 = C.Accent
title.BackgroundTransparency = 1
title.Position = UDim2.new(0, 12, 0, 0)
title.Size = UDim2.new(1, -70, 1, 0)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local refreshBtn = Instance.new("TextButton")
refreshBtn.Text = "\u21bb"
refreshBtn.Font = Enum.Font.GothamBold
refreshBtn.TextSize = 16
refreshBtn.TextColor3 = C.Text
refreshBtn.BackgroundColor3 = C.Card
refreshBtn.Size = UDim2.fromOffset(26, 26)
refreshBtn.Position = UDim2.new(1, -62, 0, 6)
refreshBtn.Parent = header
Instance.new("UICorner", refreshBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Text = "\u00d7"
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextSize = 16
closeBtn.TextColor3 = C.Text
closeBtn.BackgroundColor3 = C.Violet
closeBtn.Size = UDim2.fromOffset(26, 26)
closeBtn.Position = UDim2.new(1, -30, 0, 6)
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -16, 1, -50)
scroll.Position = UDim2.new(0, 8, 0, 44)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = C.Accent
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.Parent = frame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scroll

local status = Instance.new("TextLabel")
status.Text = "Loading..."
status.Font = Enum.Font.GothamMedium
status.TextSize = 11
status.TextColor3 = C.Muted
status.BackgroundTransparency = 1
status.Size = UDim2.new(1, -16, 0, 18)
status.Position = UDim2.new(0, 8, 1, -22)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

local function setStatus(t, col)
    status.Text = t
    status.TextColor3 = col or C.Muted
end

local function clearList()
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
end

local function createCard(data, index)
    local card = Instance.new("TextButton")
    card.Size = UDim2.new(1, 0, 0, 52)
    card.BackgroundColor3 = C.Card
    card.BorderSizePixel = 0
    card.AutoButtonColor = true
    card.Text = ""
    card.LayoutOrder = index
    card.Parent = scroll
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

    local s = Instance.new("UIStroke", card)
    s.Color = C.Accent
    s.Thickness = 1
    s.Transparency = 0.7

    local name = Instance.new("TextLabel")
    name.Text = data.Name or "Unnamed"
    name.Font = Enum.Font.GothamBold
    name.TextSize = 13
    name.TextColor3 = C.Text
    name.BackgroundTransparency = 1
    name.Position = UDim2.new(0, 10, 0, 6)
    name.Size = UDim2.new(1, -20, 0, 18)
    name.TextXAlignment = Enum.TextXAlignment.Left
    name.Parent = card

    local desc = Instance.new("TextLabel")
    desc.Text = data.Description or ""
    desc.Font = Enum.Font.Gotham
    desc.TextSize = 11
    desc.TextColor3 = C.Muted
    desc.BackgroundTransparency = 1
    desc.Position = UDim2.new(0, 10, 0, 26)
    desc.Size = UDim2.new(1, -20, 0, 16)
    desc.TextXAlignment = Enum.TextXAlignment.Left
    desc.Parent = card

    card.MouseButton1Click:Connect(function()
        setStatus("Loading " .. (data.Name or "") .. "...", C.Accent)
        task.spawn(function()
            local ok, err = pcall(function()
                local src = game:HttpGet(data.URL)
                loadstring(src)()
            end)
            if ok then
                setStatus("Loaded: " .. (data.Name or ""), C.Green)
            else
                setStatus("Gagal: " .. tostring(err), C.Red)
            end
        end)
    end)
end

local function loadConfig()
    clearList()
    setStatus("Fetching config...", C.Accent)

    local ok, result = pcall(function()
        local src = game:HttpGet(CONFIG_URL)
        return loadstring(src)()
    end)

    if not ok or type(result) ~= "table" then
        setStatus("Gagal ambil config", C.Red)
        return
    end

    for i, data in ipairs(result) do
        createCard(data, i)
    end

    task.wait()
    scroll.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 8)
    setStatus(#result .. " script tersedia", C.Green)
end

refreshBtn.MouseButton1Click:Connect(loadConfig)
closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

loadConfig()
