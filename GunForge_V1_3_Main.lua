-- GunForge V1.3 Test Build - Minimize + Read-only Forge Result Monitor
-- Hanya membaca teks dari PlayerGui.ForgeResultUI.
-- Tidak menekan tombol, memilih ore, memakai RemoteEvent, atau mengubah state game.

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local function makeGui()
    local gui = Instance.new("ScreenGui")
    gui.Name = "GunForgeV13_TestBuild"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local parent
    if typeof(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then parent = result end
    end
    gui.Parent = parent or CoreGui

    local frame = Instance.new("Frame")
    frame.Name = "Main"
    frame.Size = UDim2.fromOffset(260, 178)
    frame.Position = UDim2.new(0, 18, 0.45, 0)
    frame.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
    frame.BorderSizePixel = 0
    frame.Parent = gui
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 9)

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(75, 85, 105)
    stroke.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -42, 0, 30)
    title.Position = UDim2.fromOffset(10, 4)
    title.BackgroundTransparency = 1
    title.Text = "GUN FORGE  |  V1.3 TEST"
    title.TextColor3 = Color3.fromRGB(235, 240, 250)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = frame

    local minimize = Instance.new("TextButton")
    minimize.Size = UDim2.fromOffset(25, 25)
    minimize.Position = UDim2.new(1, -64, 0, 5)
    minimize.BackgroundColor3 = Color3.fromRGB(65, 85, 115)
    minimize.Text = "-"
    minimize.TextColor3 = Color3.new(1, 1, 1)
    minimize.Font = Enum.Font.GothamBold
    minimize.TextSize = 16
    minimize.Parent = frame
    Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 6)

    local close = Instance.new("TextButton")
    close.Size = UDim2.fromOffset(28, 25)
    close.Position = UDim2.new(1, -34, 0, 5)
    close.BackgroundColor3 = Color3.fromRGB(145, 55, 55)
    close.Text = "X"
    close.TextColor3 = Color3.new(1, 1, 1)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 12
    close.Parent = frame
    Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
    close.MouseButton1Click:Connect(function() gui:Destroy() end)

    local function line(y, caption)
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -20, 0, 23)
        label.Position = UDim2.fromOffset(10, y)
        label.BackgroundTransparency = 1
        label.Text = caption .. ": -"
        label.TextColor3 = Color3.fromRGB(205, 215, 230)
        label.Font = Enum.Font.Gotham
        label.TextSize = 12
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame
        return label
    end

    local nameLabel = line(39, "Weapon")
    local rarityLabel = line(64, "Rarity")
    local trainingLabel = line(89, "Training")
    local valueLabel = line(114, "Value")

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -20, 0, 22)
    status.Position = UDim2.fromOffset(10, 146)
    status.BackgroundTransparency = 1
    status.Text = "Menunggu popup Forge..."
    status.TextColor3 = Color3.fromRGB(145, 190, 160)
    status.Font = Enum.Font.Gotham
    status.TextSize = 10
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.Parent = frame

    local minimized = false
    minimize.MouseButton1Click:Connect(function()
        minimized = not minimized
        nameLabel.Visible = not minimized
        rarityLabel.Visible = not minimized
        trainingLabel.Visible = not minimized
        valueLabel.Visible = not minimized
        status.Visible = not minimized
        frame.Size = minimized and UDim2.fromOffset(260, 36) or UDim2.fromOffset(260, 178)
        minimize.Text = minimized and "+" or "-"
    end)

    -- Drag panel dengan mouse/touch.
    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    title.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    return gui, nameLabel, rarityLabel, trainingLabel, valueLabel, status
end

local panel, weaponOut, rarityOut, trainingOut, valueOut, statusOut = makeGui()
local fields = {Name = true, Rarity = true, Training = true, Value = true}
local lastSignature = ""

local function readField(ui, wanted)
    local descendants = ui:GetDescendants()
    for i, obj in ipairs(descendants) do
        if obj:IsA("TextLabel") and obj.Name == "Label" and obj.Text == wanted then
            for j = i + 1, #descendants do
                local candidate = descendants[j]
                if candidate:IsA("TextLabel") and candidate.Name == "Label" and fields[candidate.Text] then
                    break
                end
                if candidate:IsA("TextLabel") and candidate.Name == "Value" and candidate.Text ~= "" then
                    return candidate.Text
                end
            end
        end
    end
    return "-"
end

task.spawn(function()
    while panel.Parent do
        local ui = playerGui:FindFirstChild("ForgeResultUI")
        if ui and ui:IsA("ScreenGui") and ui.Enabled then
            local weapon = readField(ui, "Name")
            local rarity = readField(ui, "Rarity")
            local training = readField(ui, "Training")
            local value = readField(ui, "Value")
            local signature = table.concat({weapon, rarity, training, value}, "|")

            if signature ~= "-|-|-|-" and signature ~= lastSignature then
                lastSignature = signature
                weaponOut.Text = "Weapon: " .. weapon
                rarityOut.Text = "Rarity: " .. rarity
                trainingOut.Text = "Training: " .. training
                valueOut.Text = "Value: " .. value
                statusOut.Text = "Hasil Forge terbaca"
                print("GUNFORGE LAST:", weapon, "|", rarity, "|", training, "|", value)
            end
        else
            statusOut.Text = "Menunggu popup Forge..."
        end
        task.wait(0.5)
    end
end)

print("GunForge V1.3 Test Build aktif. Minimize/restore tersedia; pembacaan hasil Forge bersifat read-only.")
