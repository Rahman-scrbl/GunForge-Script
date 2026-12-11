--[[
+1 GUN FORGE - V1.0 UI PROTOTYPE
Delta/Roblox Lua UI scaffold.

IMPORTANT:
- This is a UI/configuration prototype only.
- It does NOT automate farming, collect loot, forge, train, or change damage/power.
- It does not call RemoteEvents/RemoteFunctions or bypass game systems.
- Feature callbacks are intentionally placeholders until legitimate in-game
  controls/mechanics are identified and permission to automate them is confirmed.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove an older copy if the script is re-run.
local old = playerGui:FindFirstChild("GunForgeV1")
if old then
    old:Destroy()
end

local COLORS = {
    background = Color3.fromRGB(22, 24, 30),
    panel = Color3.fromRGB(31, 34, 42),
    row = Color3.fromRGB(40, 44, 54),
    text = Color3.fromRGB(240, 242, 247),
    muted = Color3.fromRGB(160, 168, 182),
    accent = Color3.fromRGB(90, 160, 255),
    on = Color3.fromRGB(55, 185, 120),
    off = Color3.fromRGB(95, 101, 114),
    border = Color3.fromRGB(62, 68, 81),
}

local state = {
    autoFarm = false,
    autoLoot = false,
    autoForge = false,
    fastTrain = false,
    bestStation = true,
    doubleDamage = false,
    doublePower = false,
    rarity = {
        Common = false,
        Uncommon = false,
        Rare = true,
        Epic = true,
        Legendary = true,
        Mythical = true,
        Secret = true,
        Exotic = true,
    }
}

local gui = Instance.new("ScreenGui")
gui.Name = "GunForgeV1"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(310, 450)
main.Position = UDim2.new(0, 18, 0.5, -225)
main.BackgroundColor3 = COLORS.background
main.BorderSizePixel = 0
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = COLORS.border
mainStroke.Thickness = 1
mainStroke.Parent = main

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local header = make("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, header)

local title = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(14, 0),
    Size = UDim2.new(1, -70, 1, 0),
    Font = Enum.Font.GothamBold,
    Text = "+1 GUN FORGE  |  V1.0",
    TextColor3 = COLORS.text,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local hideButton = make("TextButton", {
    Name = "Hide",
    Position = UDim2.new(1, -42, 0, 8),
    Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = COLORS.row,
    Text = "–",
    TextColor3 = COLORS.text,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    AutoButtonColor = true,
}, header)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, hideButton)

local body = make("ScrollingFrame", {
    Name = "Body",
    Position = UDim2.fromOffset(10, 58),
    Size = UDim2.new(1, -20, 1, -68),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = COLORS.off,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, main)

local layout = make("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, body)

local function section(text)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -4, 0, 22),
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = COLORS.accent,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, body)
end

local function addToggle(label, key, initial, callback)
    state[key] = initial
    local row = make("Frame", {
        Size = UDim2.new(1, -4, 0, 36),
        BackgroundColor3 = COLORS.row,
        BorderSizePixel = 0,
    }, body)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)

    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -90, 1, 0),
        Font = Enum.Font.Gotham,
        Text = label,
        TextColor3 = COLORS.text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local button = make("TextButton", {
        Position = UDim2.new(1, -70, 0, 6),
        Size = UDim2.fromOffset(60, 24),
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Color3.new(1, 1, 1),
        AutoButtonColor = true,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, button)

    local function refresh()
        button.Text = state[key] and "ON" or "OFF"
        button.BackgroundColor3 = state[key] and COLORS.on or COLORS.off
    end
    refresh()

    button.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        refresh()
        if callback then callback(state[key]) end
    end)
    return row
end

local function addRarity(label)
    local row = make("Frame", {
        Size = UDim2.new(1, -4, 0, 31),
        BackgroundColor3 = COLORS.row,
        BorderSizePixel = 0,
    }, body)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, row)

    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 0),
        Size = UDim2.new(1, -80, 1, 0),
        Font = Enum.Font.Gotham,
        Text = label,
        TextColor3 = COLORS.text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local button = make("TextButton", {
        Position = UDim2.new(1, -66, 0, 4),
        Size = UDim2.fromOffset(56, 23),
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Color3.new(1, 1, 1),
    }, row)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, button)

    local function refresh()
        local enabled = state.rarity[label]
        button.Text = enabled and "ON" or "OFF"
        button.BackgroundColor3 = enabled and COLORS.on or COLORS.off
    end
    refresh()

    button.MouseButton1Click:Connect(function()
        state.rarity[label] = not state.rarity[label]
        refresh()
    end)
end

section("MAIN FEATURES")
addToggle("Auto Farm (UI only)", "autoFarm", false)
addToggle("Auto Loot (UI only)", "autoLoot", false)
addToggle("Auto Forge (UI only)", "autoForge", false)
addToggle("Fast Train (UI only)", "fastTrain", false)

section("TRAINING")
addToggle("Prefer best accessible station", "bestStation", true)

section("AUTO LOOT - STRICT RARITY FILTER")
for _, rarity in ipairs({
    "Common", "Uncommon", "Rare", "Epic",
    "Legendary", "Mythical", "Secret", "Exotic"
}) do
    addRarity(rarity)
end

section("BONUSES (OFFICIAL GAME SUPPORT ONLY)")
addToggle("Double Damage setting", "doubleDamage", false)
addToggle("Double Power setting", "doublePower", false)

local note = make("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -4, 0, 42),
    Font = Enum.Font.Gotham,
    Text = "Prototype only: switches save UI preferences. No game actions are connected.",
    TextColor3 = COLORS.muted,
    TextSize = 10,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
}, body)

-- Make the panel draggable.
local dragging, dragInput, dragStart, startPos
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

local visible = true
hideButton.MouseButton1Click:Connect(function()
    visible = not visible
    body.Visible = visible
    main.Size = visible and UDim2.fromOffset(310, 450) or UDim2.fromOffset(310, 48)
    hideButton.Text = visible and "–" or "+"
end)

print("[+1 Gun Forge V1.0] UI prototype loaded.")
