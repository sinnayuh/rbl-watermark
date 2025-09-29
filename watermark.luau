local settings = {
    rainbow = true,
    position = "right",
    color = "#FFFFFF",
    delay = true,
    fps = true,
    executor = true,
    displayname = true,
    anonymize = false
}

local player: Player = game.Players.LocalPlayer
local stats: Stats = game:GetService('Stats')
local runService: RunService = game:GetService('RunService')
local tweenService: TweenService = game:GetService('TweenService')

local function hexToRgb(hex: string): Color3
    local success, result = xpcall(function()
        hex = hex:gsub("#", "")
        local r: number = tonumber(hex:sub(1, 2), 16) or 255
        local g: number = tonumber(hex:sub(3, 4), 16) or 255
        local b: number = tonumber(hex:sub(5, 6), 16) or 255
        return Color3.fromRGB(r, g, b)
    end, function(err: string)
        warn("err invalid hex: " .. tostring(err))
        return Color3.fromRGB(255, 255, 255)
    end)
    return result
end

local function getExecutorName(): string
    local success, result = xpcall(function()
        if identifyexecutor then
            return tostring(identifyexecutor())
        elseif getexecutorname then
            return tostring(getexecutorname())
        else
            return "n/a"
        end
    end, function(err: string)
        warn("err getting executor: " .. tostring(err))
        return "n/a"
    end)
    return result
end

local function getPing(): number
    local success, result = xpcall(function()
        return math.floor(stats.Network.ServerStatsItem['Data Ping']:GetValue())
    end, function(err: string)
        warn("err getting ping: " .. tostring(err))
        return 0
    end)
    return result
end

local function createWatermark(): (ScreenGui, Frame, TextLabel, UIGradient?)
    local screenGui: ScreenGui = Instance.new('ScreenGui')
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = player:WaitForChild('PlayerGui')

    local frame: Frame = Instance.new('Frame')
    frame.Size = UDim2.new(0, 315, 0, 21)
    frame.AnchorPoint = settings.position == "right" and Vector2.new(1, 0) or Vector2.new(0, 0)
    frame.Position = settings.position == "right" and UDim2.new(1, -10, 0, 10) or UDim2.new(0, 10, 0, 10)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel = 0
    frame.Parent = screenGui

    local topBar: Frame = Instance.new('Frame')
    topBar.Size = UDim2.new(1, 0, 0, 2)
    topBar.BorderSizePixel = 0
    topBar.Parent = frame

    local gradient: UIGradient? = nil
    if settings.rainbow then
        topBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        gradient = Instance.new('UIGradient')
        gradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 165, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(128, 0, 128))
        })
        gradient.Offset = Vector2.new(-1, 0)
        gradient.Parent = topBar
        
        local tweenInfo: TweenInfo = TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false)
        local gradientTween: Tween = tweenService:Create(gradient, tweenInfo, {Offset = Vector2.new(1, 0)})
        gradientTween:Play()
    else
        topBar.BackgroundColor3 = hexToRgb(settings.color)
    end

    local textLabel: TextLabel = Instance.new('TextLabel')
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.TextSize = 15
    textLabel.Font = Enum.Font.SourceSans
    textLabel.TextXAlignment = Enum.TextXAlignment.Center
    textLabel.Parent = frame

    return screenGui, frame, textLabel, gradient
end

local screenGui: ScreenGui, frame: Frame, textLabel: TextLabel, gradient: UIGradient? = createWatermark()
local lastTime: number = tick()
local frameCount: number = 0
local fps: number = 0

local function updateWatermark(): ()
    frameCount = frameCount + 1
    local currentTime: number = tick()
    if currentTime - lastTime >= 1 then
        fps = math.floor(frameCount / (currentTime - lastTime))
        frameCount = 0
        lastTime = currentTime
    end

    local textParts: {string} = {}
    
    if settings.displayname then
        local displayName: string = settings.anonymize and "Protected" or player.DisplayName
        table.insert(textParts, displayName)
    end
    
    if settings.executor then
        table.insert(textParts, getExecutorName())
    end
    
    if settings.delay then
        local ping: number = getPing()
        table.insert(textParts, "Delay: " .. ping .. "ms")
    end
    
    if settings.fps then
        table.insert(textParts, "FPS: " .. fps)
    end
    
    local success, timeStr = xpcall(function()
        local dt: DateTime = DateTime.now():ToLocalTime()
        return string.format('%02d:%02d:%02d', dt.Hour, dt.Minute, dt.Second)
    end, function(err: string)
        warn("Failed to get time: " .. tostring(err))
        return "00:00:00"
    end)
    table.insert(textParts, timeStr)

    textLabel.Text = table.concat(textParts, " | ")

    local textBounds: Vector2 = textLabel.TextBounds
    local paddingX: number = 8
    local paddingY: number = 2
    frame.Size = UDim2.new(0, textBounds.X + (paddingX * 2), 0, textBounds.Y + (paddingY * 2))
end

runService.RenderStepped:Connect(updateWatermark)
updateWatermark()
