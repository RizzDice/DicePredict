
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
if not player then return end

local playerGui = player:WaitForChild("PlayerGui")

for _, guiName in ipairs({"RizzDice", "RizzDiceToggle"}) do
    local oldGui = playerGui:FindFirstChild(guiName)
    if oldGui then oldGui:Destroy() end
end

local Theme = {
    Background = Color3.fromRGB(19, 16, 34),
    Panel = Color3.fromRGB(32, 25, 52),
    PanelDark = Color3.fromRGB(24, 20, 40),
    Cyan = Color3.fromRGB(55, 225, 245),
    Purple = Color3.fromRGB(150, 95, 235),
    White = Color3.fromRGB(255, 255, 255),
    Muted = Color3.fromRGB(175, 170, 195),
    Green = Color3.fromRGB(65, 220, 125),
    Yellow = Color3.fromRGB(245, 205, 70),
    Red = Color3.fromRGB(245, 75, 85)
}

local colorData = {
    {Name = "Yellow", Code = "Y", Color = Color3.fromRGB(245, 204, 66)},
    {Name = "Red", Code = "R", Color = Color3.fromRGB(230, 75, 85)},
    {Name = "Blue", Code = "B", Color = Color3.fromRGB(70, 145, 245)},
    {Name = "Purple", Code = "P", Color = Color3.fromRGB(155, 90, 235)},
    {Name = "Orange", Code = "O", Color = Color3.fromRGB(245, 145, 55)},
    {Name = "Green", Code = "G", Color = Color3.fromRGB(65, 190, 115)}
}

local rng = Random.new()

local mainGui = Instance.new("ScreenGui")
mainGui.Name = "RizzDice"
mainGui.ResetOnSpawn = false
mainGui.IgnoreGuiInset = true
mainGui.DisplayOrder = 50
mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
mainGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.fromOffset(420, 360)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.BackgroundColor3 = Theme.Background
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = mainGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 13)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Theme.Cyan
mainStroke.Thickness = 2
mainStroke.Transparency = 0.12
mainStroke.Parent = mainFrame

local uiScale = Instance.new("UIScale")
uiScale.Parent = mainFrame

local function addCorner(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 8)
    corner.Parent = object
    return corner
end

local function addStroke(object, color, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or Theme.Cyan
    stroke.Thickness = thickness or 1
    stroke.Parent = object
    return stroke
end

local function makeLabel(parent, text, size, position, textSize)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Text = text
    label.Size = size
    label.Position = position
    label.Font = Enum.Font.GothamBold
    label.TextSize = textSize or 14
    label.TextColor3 = Theme.White
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Parent = parent
    return label
end

local function makeButton(parent, text, size, position, background)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.BackgroundColor3 = background or Theme.Panel
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Text = text
    button.TextColor3 = Theme.White
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Parent = parent
    addCorner(button, 8)
    return button
end

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = Theme.Panel
header.BorderSizePixel = 0
header.Parent = mainFrame
addCorner(header, 12)

local title = makeLabel(
    header,
    "⚡ RIZZ DICE",
    UDim2.fromOffset(200, 32),
    UDim2.fromOffset(14, 6),
    18
)
title.TextColor3 = Theme.Cyan

local fpsLabel = makeLabel(
    header,
    "FPS: --",
    UDim2.fromOffset(95, 25),
    UDim2.new(1, -108, 0, 9),
    12
)
fpsLabel.TextXAlignment = Enum.TextXAlignment.Right
fpsLabel.TextColor3 = Theme.Green

local activePair = nil
local diceButtons = {}
local diceStrokes = {}

local positions = {
    UDim2.fromOffset(14, 60),
    UDim2.fromOffset(149, 60),
    UDim2.fromOffset(284, 60),
    UDim2.fromOffset(14, 106),
    UDim2.fromOffset(149, 106),
    UDim2.fromOffset(284, 106)
}

local function refreshColorButtons()
    for i, button in ipairs(diceButtons) do
        local inPair = activePair
            and (activePair[1] == i or activePair[2] == i)

        if inPair then
            button.TextColor3 = Color3.fromRGB(65, 255, 125)
            button.Font = Enum.Font.GothamBlack
        else
            button.TextColor3 = Theme.White
            button.Font = Enum.Font.GothamBold
        end
    end
end

local selectLabel = makeLabel(
    mainFrame,
    "PRESS PREDICT",
    UDim2.new(1, -28, 0, 25),
    UDim2.fromOffset(14, 151),
    12
)
selectLabel.TextColor3 = Theme.Muted
selectLabel.RichText = true

for i, data in ipairs(colorData) do
    local button = makeButton(
        mainFrame,
        data.Name,
        UDim2.fromOffset(122, 38),
        positions[i],
        data.Color
    )

    button.TextColor3 = Theme.White
    button.TextSize = 14
    button.Active = false
    button.Selectable = false

    local stroke = addStroke(button, Theme.Panel, 1)
    diceButtons[i] = button
    diceStrokes[i] = stroke
end

local predictButton = makeButton(
    mainFrame,
    "PREDICT",
    UDim2.new(1, -28, 0, 40),
    UDim2.fromOffset(14, 190),
    Theme.Purple
)

predictButton.TextSize = 15
addStroke(predictButton, Theme.Cyan, 1)

local lastPairKey = nil
local predicting = false

local function makePairKey(a, b)
    local low = math.min(a, b)
    local high = math.max(a, b)
    return tostring(low) .. "-" .. tostring(high)
end

local function getRandomPair()
    local first
    local second

    for attempt = 1, 20 do
        first = rng:NextInteger(1, #colorData)
        second = rng:NextInteger(1, #colorData - 1)

        if second >= first then
            second += 1
        end

        local key = makePairKey(first, second)

        if key ~= lastPairKey or attempt == 20 then
            lastPairKey = key
            return first, second
        end
    end

    return 1, 2
end

local function showPair(firstName, secondName)
    selectLabel.Text =
        'PREDICT: <b><font color="#41FF7D">'
        .. firstName .. " + " .. secondName
        .. "</font></b>"

    selectLabel.TextColor3 = Theme.Cyan
end

predictButton.MouseButton1Click:Connect(function()
    if predicting then return end

    predicting = true
    predictButton.Text = "PREDICTING..."
    predictButton.BackgroundColor3 = Theme.PanelDark

    local first, second = getRandomPair()
    activePair = {first, second}

    showPair(
        colorData[first].Name,
        colorData[second].Name
    )

    refreshColorButtons()

    task.delay(0.45, function()
        if not predictButton.Parent then return end

        predictButton.Text = "PREDICT"
        predictButton.BackgroundColor3 = Theme.Purple
        predicting = false
    end)
end)

local resetButton = makeButton(
    mainFrame,
    "RESET",
    UDim2.fromOffset(188, 36),
    UDim2.fromOffset(14, 239),
    Theme.Panel
)

addStroke(resetButton, Theme.Purple, 1)

resetButton.MouseButton1Click:Connect(function()
    activePair = nil
    lastPairKey = nil
    predicting = false

    predictButton.Text = "PREDICT"
    predictButton.BackgroundColor3 = Theme.Purple

    selectLabel.Text = "PRESS PREDICT"
    selectLabel.TextColor3 = Theme.Muted

    refreshColorButtons()
end)

local fpsBoostButton = makeButton(
    mainFrame,
    "FPS BOOST: OFF",
    UDim2.fromOffset(188, 36),
    UDim2.fromOffset(218, 239),
    Theme.Panel
)

addStroke(fpsBoostButton, Theme.Cyan, 1)

local fpsBoostEnabled = false
local boostGeneration = 0

local savedLighting = {}
local savedTerrain = {}
local savedEffects = {}
local descendantConnections = {}

local terrain = workspace:FindFirstChildOfClass("Terrain")

local function isVisualEffect(object)
    return object:IsA("ParticleEmitter")
        or object:IsA("Trail")
        or object:IsA("Beam")
        or object:IsA("Smoke")
        or object:IsA("Fire")
        or object:IsA("Sparkles")
        or object:IsA("PostEffect")
end

local function disableEffect(object)
    if not isVisualEffect(object) then return end
    if savedEffects[object] ~= nil then return end

    local success, enabled = pcall(function()
        return object.Enabled
    end)

    if success then
        savedEffects[object] = enabled

        pcall(function()
            object.Enabled = false
        end)
    end
end

local function scanEffects(container, token)
    local objects = container:GetDescendants()

    for i, object in ipairs(objects) do
        if not fpsBoostEnabled or token ~= boostGeneration then
            break
        end

        disableEffect(object)

        if i % 100 == 0 then
            task.wait()
        end
    end
end

local function enableFPSBoost()
    if fpsBoostEnabled then return end

    fpsBoostEnabled = true
    boostGeneration += 1

    local token = boostGeneration

    savedLighting = {
        GlobalShadows = Lighting.GlobalShadows,
        FogEnd = Lighting.FogEnd,
        EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
        EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
        ShadowSoftness = Lighting.ShadowSoftness
    }

    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        Lighting.ShadowSoftness = 0
    end)

    if terrain then
        savedTerrain = {
            WaterWaveSize = terrain.WaterWaveSize,
            WaterWaveSpeed = terrain.WaterWaveSpeed,
            WaterReflectance = terrain.WaterReflectance,
            WaterTransparency = terrain.WaterTransparency
        }

        pcall(function()
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 1
        end)
    end

    table.clear(savedEffects)

    task.spawn(function()
        scanEffects(workspace, token)

        if fpsBoostEnabled and token == boostGeneration then
            scanEffects(Lighting, token)
        end
    end)

    for _, container in ipairs({workspace, Lighting}) do
        local connection = container.DescendantAdded:Connect(function(object)
            if fpsBoostEnabled and token == boostGeneration then
                disableEffect(object)
            end
        end)

        table.insert(descendantConnections, connection)
    end

    fpsBoostButton.Text = "FPS BOOST: ON"
    fpsBoostButton.BackgroundColor3 = Theme.Green
end

local function disableFPSBoost()
    if not fpsBoostEnabled then return end

    fpsBoostEnabled = false
    boostGeneration += 1

    for _, connection in ipairs(descendantConnections) do
        connection:Disconnect()
    end
    table.clear(descendantConnections)

    for property, value in pairs(savedLighting) do
        pcall(function()
            Lighting[property] = value
        end)
    end
    table.clear(savedLighting)

    if terrain then
        for property, value in pairs(savedTerrain) do
            pcall(function()
                terrain[property] = value
            end)
        end
    end
    table.clear(savedTerrain)

    for object, oldEnabled in pairs(savedEffects) do
        if object and object.Parent then
            pcall(function()
                object.Enabled = oldEnabled
            end)
        end
    end
    table.clear(savedEffects)

    fpsBoostButton.Text = "FPS BOOST: OFF"
    fpsBoostButton.BackgroundColor3 = Theme.Panel
end

fpsBoostButton.MouseButton1Click:Connect(function()
    if fpsBoostEnabled then
        disableFPSBoost()
    else
        enableFPSBoost()
    end
end)

local toggleGui = Instance.new("ScreenGui")
toggleGui.Name = "RizzDiceToggle"
toggleGui.ResetOnSpawn = false
toggleGui.IgnoreGuiInset = true
toggleGui.DisplayOrder = 100
toggleGui.Parent = playerGui

local toggleButton = makeButton(
    toggleGui,
    "RZ",
    UDim2.fromOffset(58, 32),
    UDim2.fromOffset(8, 8),
    Theme.PanelDark
)

toggleButton.TextSize = 13
addStroke(toggleButton, Theme.Cyan, 2)

local guiVisible = true

toggleButton.MouseButton1Click:Connect(function()
    guiVisible = not guiVisible
    mainFrame.Visible = guiVisible
    toggleButton.Text = guiVisible and "RZ" or "RZ +"
end)

local function updateUIScale()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize
    local widthScale = (viewport.X - 24) / 420
    local heightScale = (viewport.Y - 24) / 360

    uiScale.Scale = math.clamp(
        math.min(1, widthScale, heightScale),
        0.55,
        1
    )
end

local function updateTogglePosition()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local viewport = camera.ViewportSize
    local absolute = mainFrame.AbsolutePosition
    local frameSize = mainFrame.AbsoluteSize
    local buttonSize = toggleButton.AbsoluteSize

    local maxX = math.max(8, viewport.X - buttonSize.X - 8)
    local maxY = math.max(8, viewport.Y - buttonSize.Y - 8)

    local x = math.clamp(
        absolute.X + frameSize.X + 8,
        8,
        maxX
    )

    local y = math.clamp(
        absolute.Y + (frameSize.Y - buttonSize.Y) / 2,
        8,
        maxY
    )

    toggleButton.Position = UDim2.fromOffset(x, y)
end

local frameCount = 0
local elapsedTime = 0

RunService.RenderStepped:Connect(function(deltaTime)
    frameCount += 1
    elapsedTime += deltaTime

    if elapsedTime >= 0.5 then
        local fps = math.floor(frameCount / elapsedTime)
        fpsLabel.Text = "FPS: " .. tostring(fps)

        if fps >= 50 then
            fpsLabel.TextColor3 = Theme.Green
        elseif fps >= 30 then
            fpsLabel.TextColor3 = Theme.Yellow
        else
            fpsLabel.TextColor3 = Theme.Red
        end

        frameCount = 0
        elapsedTime = 0
    end

    updateUIScale()
    updateTogglePosition()
end)

refreshColorButtons()
updateUIScale()
updateTogglePosition()

print("RIZZ DICE LOADED")
