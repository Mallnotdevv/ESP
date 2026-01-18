local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local ESPTable = {}

local function hasTeamSystem()
    return pcall(function() return LocalPlayer.Team end)
end

local function clearESP(player)
    if ESPTable[player] then
        for _, obj in ipairs(ESPTable[player]) do
            if obj then
                obj:Destroy()
            end
        end
        ESPTable[player] = nil
    end
end

local function createESP(targetPlayer)
    clearESP(targetPlayer)
    
    local char = targetPlayer.Character
    if not char then return end
    
    local rootPart = char:WaitForChild("HumanoidRootPart")
    local humanoid = char:WaitForChild("Humanoid")

    local highlight = Instance.new("Highlight")
    highlight.Name = targetPlayer.Name .. "_HIGHLIGHT"
    highlight.Adornee = char
    highlight.FillTransparency = 0.6
    highlight.OutlineTransparency = 0
    highlight.FillColor = Color3.fromRGB(255, 50, 50)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)

    local billboard = Instance.new("BillboardGui")
    billboard.Name = targetPlayer.Name .. "_BILLBOARD"
    billboard.Size = UDim2.new(0, 200, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 4, 0)
    billboard.Adornee = rootPart
    billboard.AlwaysOnTop = true

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.SourceSansBold
    label.TextSize = 16
    label.TextColor3 = Color3.new(1, 1, 1)
    label.Parent = billboard
    billboard.Parent = rootPart

    ESPTable[targetPlayer] = {highlight, billboard}
    highlight.Parent = char

    local connection
    connection = RunService.Heartbeat:Connect(function()
        if not char or not rootPart or not humanoid or not char.Parent then
            clearESP(targetPlayer)
            connection:Disconnect()
            return
        end

        local hp = humanoid.Health
        label.Text = targetPlayer.Name .. " | HP: " .. math.floor(hp)

        if hasTeamSystem() then
            if targetPlayer.Team == LocalPlayer.Team then
                highlight.FillColor = Color3.fromRGB(50, 255, 50)
                highlight.OutlineColor = Color3.fromRGB(0, 200, 0)
                label.TextColor3 = Color3.fromRGB(50, 255, 50)
            else
                highlight.FillColor = Color3.fromRGB(255, 50, 50)
                highlight.OutlineColor = Color3.fromRGB(200, 0, 0)
                label.TextColor3 = Color3.fromRGB(255, 50, 50)
            end
        else
            highlight.FillColor = Color3.fromRGB(255, 120, 50)
            highlight.OutlineColor = Color3.fromRGB(255, 255, 50)
            label.TextColor3 = Color3.fromRGB(255, 120, 50)
        end
    end)

    local diedConnection
    diedConnection = humanoid.Died:Connect(function()
        clearESP(targetPlayer)
        diedConnection:Disconnect()
    end)

    targetPlayer.CharacterAdded:Connect(function(newChar)
        task.wait(1)
        createESP(targetPlayer)
    end)
end

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        createESP(player)
    end
end

Players.PlayerAdded:Connect(function(player)
    if player ~= LocalPlayer then
        player.CharacterAdded:Connect(function()
            task.wait(0.5)
            createESP(player)
        end)
    end
end)

Players.PlayerRemoving:Connect(function(player)
    clearESP(player)
end)
