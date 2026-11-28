-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Remove old GUI if it exists
if PlayerGui:FindFirstChild("GoodlyAutoFarmGui") then
    PlayerGui.GoodlyAutoFarmGui:Destroy()
end

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GoodlyAutoFarmGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = PlayerGui

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 240, 0, 560)
Frame.Position = UDim2.new(0.05, 0, 0.25, 0)
Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = Frame

-- Title Bar
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Text = " don't splash the toilet😂💩 (poopy hub)"
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 10
Title.Parent = Frame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = Title

-- Spinning Design Icon inside Hub
local DesignIcon = Instance.new("ImageButton")
DesignIcon.Size = UDim2.new(0, 28, 0, 28)
DesignIcon.Position = UDim2.new(1, -95, 0, 3.5)
DesignIcon.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
DesignIcon.BorderSizePixel = 0
DesignIcon.Active = false
DesignIcon.Parent = Frame

local IconCorner = Instance.new("UICorner")
IconCorner.CornerRadius = UDim.new(1, 0)
IconCorner.Parent = DesignIcon

local BaconImg = Instance.new("ImageLabel")
BaconImg.Size = UDim2.new(1, 0, 1, 0)
BaconImg.BackgroundTransparency = 1
BaconImg.Parent = DesignIcon

local ImgCorner = Instance.new("UICorner")
ImgCorner.CornerRadius = UDim.new(1, 0)
ImgCorner.Parent = BaconImg

pcall(function()
    local successId, userId = pcall(function() return Players:GetUserIdFromNameAsync("zaki567816") end)
    if successId and userId then
        local thumbSuccess, content = pcall(function()
            return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
        end)
        if thumbSuccess and content then
            BaconImg.Image = content
        end
    end
end)

task.spawn(function()
    while DesignIcon and DesignIcon.Parent do
        local tween = TweenService:Create(DesignIcon, TweenInfo.new(2, Enum.EasingStyle.Linear), {Rotation = DesignIcon.Rotation + 360})
        tween:Play()
        tween.Completed:Wait()
    end
end)

-- Minimize Button (-)
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 35)
MinBtn.Position = UDim2.new(1, -60, 0, 0)
MinBtn.BackgroundTransparency = 1
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Text = "-"
MinBtn.Font = Enum.Font.SourceSansBold
MinBtn.TextSize = 16
MinBtn.Parent = Frame

-- Scrolling Frame for Buttons & Inputs
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -10, 1, -45)
Scroll.Position = UDim2.new(0, 5, 0, 40)
Scroll.BackgroundTransparency = 1
Scroll.CanvasSize = UDim2.new(0, 0, 0, 720)
Scroll.ScrollBarThickness = 4
Scroll.Parent = Frame

-- Variables
local autoPlatformActive = false
local autoMoveActive = false
local antiCheatActive = false
local dpadActive = false
local waterYBlockActive = false
local autoTPRespawnActive = false
local antiTPActive = false
local infJumpActive = false
local autoRescueActive = false
local upsideDownTpActive = false
local emergencyJumpActive = false

local spawnedPlatform = nil
local waterYBlock = nil
local deathPos = nil
local lastValidCF = nil
local dpadGui = nil
local floatingIcon = nil
local upsideDownBtn = nil
local emergencyJumpBtn = nil
local customCoordInput = ""
local moveDirection = Vector3.new(0, 0, 0)
local activeTeleportThread = nil
local cancelTpBtn = nil

local updatePlatformRef = nil
local updateAutoTPRespawnRef = nil
local updateAntiTPRef = nil

local function showWarningPrompt()
    local warnPrompt = Instance.new("Frame")
    warnPrompt.Size = UDim2.new(0, 260, 0, 110)
    warnPrompt.Position = UDim2.new(0.5, -130, 0.4, -55)
    warnPrompt.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    warnPrompt.Active = true
    warnPrompt.Draggable = true
    warnPrompt.Parent = ScreenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = warnPrompt

    local textLbl = Instance.new("TextLabel")
    textLbl.Size = UDim2.new(1, 0, 0, 45)
    textLbl.BackgroundTransparency = 1
    textLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLbl.Text = "disable any teleports first"
    textLbl.Font = Enum.Font.SourceSansBold
    textLbl.TextSize = 13
    textLbl.Parent = warnPrompt

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0.8, 0, 0, 35)
    closeBtn.Position = UDim2.new(0.1, 0, 0, 55)
    closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.Text = "Close"
    closeBtn.Font = Enum.Font.SourceSansBold
    closeBtn.TextSize = 14
    closeBtn.Parent = warnPrompt

    closeBtn.MouseButton1Click:Connect(function()
        warnPrompt:Destroy()
    end)
end

-- Close Button (X) with Delete UI Prompt
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 35)
CloseBtn.Position = UDim2.new(1, -30, 0, 0)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.TextSize = 14
CloseBtn.Parent = Frame

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseBtn

CloseBtn.MouseButton1Click:Connect(function()
    local delPrompt = Instance.new("Frame")
    delPrompt.Size = UDim2.new(0, 260, 0, 110)
    delPrompt.Position = UDim2.new(0.5, -130, 0.4, -55)
    delPrompt.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    delPrompt.Active = true
    delPrompt.Draggable = true
    delPrompt.Parent = ScreenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = delPrompt

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 45)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.Text = "Do you want to delete this UI?"
    lbl.Font = Enum.Font.SourceSansBold
    lbl.TextSize = 13
    lbl.Parent = delPrompt

    local yesBtn = Instance.new("TextButton")
    yesBtn.Size = UDim2.new(0.42, 0, 0, 35)
    yesBtn.Position = UDim2.new(0.06, 0, 0, 65)
    yesBtn.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
    yesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    yesBtn.Text = "Yes"
    yesBtn.Font = Enum.Font.SourceSansBold
    yesBtn.TextSize = 14
    yesBtn.Parent = delPrompt

    local noBtn = Instance.new("TextButton")
    noBtn.Size = UDim2.new(0.42, 0, 0, 35)
    noBtn.Position = UDim2.new(0.52, 0, 0, 65)
    noBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    noBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    noBtn.Text = "No"
    noBtn.Font = Enum.Font.SourceSansBold
    noBtn.TextSize = 14
    noBtn.Parent = delPrompt

    yesBtn.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
        if floatingIcon then floatingIcon:Destroy() end
        if upsideDownBtn then upsideDownBtn:Destroy() end
        if emergencyJumpBtn then emergencyJumpBtn:Destroy() end
    end)

    noBtn.MouseButton1Click:Connect(function()
        delPrompt:Destroy()
    end)
end)

local function createToggle(name, yPos, getVal, setVal)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.95, 0, 0, 35)
    btn.Position = UDim2.new(0.025, 0, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = name .. ": OFF"
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 12
    btn.Parent = Scroll
    
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn

    local function updateVisual(val)
        if val then
            btn.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
            btn.Text = name .. ": ON"
        else
            btn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
            btn.Text = name .. ": OFF"
        end
    end
    
    btn.MouseButton1Click:Connect(function()
        local current = getVal()
        
        if name == "Auto TP Respawn" and not current and antiTPActive then
            showWarningPrompt()
            return
        end
        if name == "Anti-TP" and not current and autoTPRespawnActive then
            showWarningPrompt()
            return
        end

        local newVal = not current
        setVal(newVal)
        updateVisual(newVal)
    end)
    
    return btn, updateVisual
end

local function createButton(name, yPos, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.95, 0, 0, 35)
    btn.Position = UDim2.new(0.025, 0, 0, yPos)
    btn.BackgroundColor3 = color
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = name
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 12
    btn.Parent = Scroll
    
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn
    
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- Create Toggles
_, updatePlatformRef = createToggle("Platform Spawner", 5, function() return autoPlatformActive end, function(v) autoPlatformActive = v end)
createToggle("Auto Move", 45, function() return autoMoveActive end, function(v) autoMoveActive = v end)
createToggle("Anti-Cheat Bypass", 85, function() return antiCheatActive end, function(v)
    antiCheatActive = v
    if v then
        pcall(function() loadstring(game:HttpGet("https://raw.githubusercontent.com/hm5650/ACR/refs/heads/main/Acr", true))() end)
    end
end)
createToggle("D-Pad Movement", 125, function() return dpadActive end, function(v)
    dpadActive = v
    if dpadActive then
        if not dpadGui then
            dpadGui = Instance.new("Frame")
            dpadGui.Size = UDim2.new(0, 140, 0, 140)
            dpadGui.Position = UDim2.new(0.75, 0, 0.6, 0)
            dpadGui.BackgroundTransparency = 1
            dpadGui.Active = true
            dpadGui.Draggable = true
            dpadGui.Parent = ScreenGui
            
            local function createArrow(text, size, pos)
                local b = Instance.new("TextButton")
                b.Size = size
                b.Position = pos
                b.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
                b.TextColor3 = Color3.fromRGB(255, 255, 255)
                b.Text = text
                b.Font = Enum.Font.SourceSansBold
                b.TextSize = 22
                b.Parent = dpadGui
                return b
            end
            local up = createArrow("↑", UDim2.new(0, 45, 0, 45), UDim2.new(0.35, 0, 0, 0))
            local left = createArrow("←", UDim2.new(0, 45, 0, 45), UDim2.new(0, 0, 0.35, 0))
            local right = createArrow("→", UDim2.new(0, 45, 0, 45), UDim2.new(0.7, 0, 0.35, 0))
            local down = createArrow("↓", UDim2.new(0, 45, 0, 45), UDim2.new(0.35, 0, 0.7, 0))
            
            up.MouseButton1Down:Connect(function() moveDirection = Vector3.new(moveDirection.X, 0, 1) end)
            up.MouseButton1Up:Connect(function() moveDirection = Vector3.new(moveDirection.X, 0, 0) end)
            down.MouseButton1Down:Connect(function() moveDirection = Vector3.new(moveDirection.X, 0, -1) end)
            down.MouseButton1Up:Connect(function() moveDirection = Vector3.new(moveDirection.X, 0, 0) end)
            left.MouseButton1Down:Connect(function() moveDirection = Vector3.new(-1, 0, moveDirection.Z) end)
            left.MouseButton1Up:Connect(function() moveDirection = Vector3.new(0, 0, moveDirection.Z) end)
            right.MouseButton1Down:Connect(function() moveDirection = Vector3.new(1, 0, moveDirection.Z) end)
            right.MouseButton1Up:Connect(function() moveDirection = Vector3.new(0, 0, moveDirection.Z) end)
        end
    else
        moveDirection = Vector3.new(0, 0, 0)
        if dpadGui then dpadGui:Destroy() dpadGui = nil end
    end
end)
createToggle("Water Y-Lock Block (Y: 103.91)", 165, function() return waterYBlockActive end, function(v) waterYBlockActive = v end)

_, updateAutoTPRespawnRef = createToggle("Auto TP Respawn", 205, function() return autoTPRespawnActive end, function(v) autoTPRespawnActive = v if not v then deathPos = nil end end)
_, updateAntiTPRef = createToggle("Anti-TP", 245, function() return antiTPActive end, function(v) antiTPActive = v end)

createToggle("Infinite Jump", 285, function() return infJumpActive end, function(v) infJumpActive = v end)
createToggle("Auto Rescue Downed Player", 325, function() return autoRescueActive end, function(v) autoRescueActive = v end)

-- Upside Down TP Button Toggle
createToggle("Upside Down TP Button", 365, function() return upsideDownTpActive end, function(v)
    upsideDownTpActive = v
    if v then
        if not upsideDownBtn then
            upsideDownBtn = Instance.new("ImageButton")
            upsideDownBtn.Name = "UpsideDownJumpBtn"
            upsideDownBtn.Size = UDim2.new(0, 70, 0, 70)
            upsideDownBtn.AnchorPoint = Vector2.new(1, 1)
            upsideDownBtn.Position = UDim2.new(1, -25, 1, -125)
            upsideDownBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
            upsideDownBtn.BackgroundTransparency = 0.3
            upsideDownBtn.BorderSizePixel = 0
            upsideDownBtn.Active = true
            upsideDownBtn.Draggable = false
            upsideDownBtn.Parent = ScreenGui

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = upsideDownBtn

            local arrowLbl = Instance.new("TextLabel")
            arrowLbl.Size = UDim2.new(1, 0, 1, 0)
            arrowLbl.BackgroundTransparency = 1
            arrowLbl.Text = "⬆"
            arrowLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            arrowLbl.TextSize = 32
            arrowLbl.Font = Enum.Font.SourceSansBold
            arrowLbl.Rotation = 180
            arrowLbl.Parent = upsideDownBtn

            upsideDownBtn.MouseButton1Click:Connect(function()
                local character = LocalPlayer.Character
                local hrp = character and character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local rayOrigin = hrp.Position + Vector3.new(0, 5, 0)
                    local rayDirection = Vector3.new(0, -300, 0)
                    local raycastParams = RaycastParams.new()
                    raycastParams.FilterType = Enum.RaycastFilterType.Exclude
                    raycastParams.FilterDescendantsInstances = {character}
                    
                    local raycastResult = Workspace:Raycast(rayOrigin, rayDirection, raycastParams)
                    local targetY = raycastResult and (raycastResult.Position.Y + 3.5) or 104.0
                    
                    local currentCF = hrp.CFrame
                    hrp.CFrame = CFrame.new(currentCF.Position.X, targetY, currentCF.Position.Z) * currentCF.Rotation
                    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                end
            end)
        end
    else
        if upsideDownBtn then
            upsideDownBtn:Destroy()
            upsideDownBtn = nil
        end
    end
end)

-- Emergency Jump Button Toggle (Spawns at top, holds to spam, +3 forward & +3 high only)
createToggle("Emergency Jump Button", 405, function() return emergencyJumpActive end, function(v)
    emergencyJumpActive = v
    if v then
        if not emergencyJumpBtn then
            emergencyJumpBtn = Instance.new("ImageButton")
            emergencyJumpBtn.Name = "EmergencyJumpBtn"
            emergencyJumpBtn.Size = UDim2.new(0, 70, 0, 70)
            emergencyJumpBtn.AnchorPoint = Vector2.new(0.5, 0)
            emergencyJumpBtn.Position = UDim2.new(0.5, 0, 0, 15)
            emergencyJumpBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
            emergencyJumpBtn.BackgroundTransparency = 0.3
            emergencyJumpBtn.BorderSizePixel = 0
            emergencyJumpBtn.Active = true
            emergencyJumpBtn.Draggable = false
            emergencyJumpBtn.Parent = ScreenGui

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = emergencyJumpBtn

            local arrowLbl = Instance.new("TextLabel")
            arrowLbl.Size = UDim2.new(1, 0, 1, 0)
            arrowLbl.BackgroundTransparency = 1
            arrowLbl.Text = "🚨"
            arrowLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            arrowLbl.TextSize = 28
            arrowLbl.Font = Enum.Font.SourceSansBold
            arrowLbl.Parent = emergencyJumpBtn

            local isHolding = false
            emergencyJumpBtn.MouseButton1Down:Connect(function()
                isHolding = true
                task.spawn(function()
                    while isHolding and emergencyJumpActive do
                        local character = LocalPlayer.Character
                        local hrp = character and character:FindFirstChild("HumanoidRootPart")
                        
                        if hrp then
                            local currentCF = hrp.CFrame
                            -- Teleport 3 studs forward and 3 studs high simultaneously (no landing TP)
                            hrp.CFrame = (currentCF + (currentCF.LookVector * 3)) + Vector3.new(0, 3, 0)
                            hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                        end
                        task.wait(0.2) -- Spam delay when holding down button
                    end
                end)
            end)

            emergencyJumpBtn.MouseButton1Up:Connect(function()
                isHolding = false
            end)

            emergencyJumpBtn.MouseLeave:Connect(function()
                isHolding = false
            end)
        end
    else
        if emergencyJumpBtn then
            emergencyJumpBtn:Destroy()
            emergencyJumpBtn = nil
        end
    end
end)

-- Copy Coordinate Prompt GUI
local function showCopyCoordPrompt()
    local character = LocalPlayer.Character
    local hrp = character and character:FindFirstChild("HumanoidRootPart")
    local posText = "X: 0, Y: 0, Z: 0"
    local rawCoord = "0 0 0"
    if hrp then
        local p = hrp.Position
        posText = string.format("X: %.2f, Y: %.2f, Z: %.2f", p.X, p.Y, p.Z)
        rawCoord = string.format("%.2f %.2f %.2f", p.X, p.Y, p.Z)
    end

    local prompt = Instance.new("Frame")
    prompt.Size = UDim2.new(0, 280, 0, 120)
    prompt.Position = UDim2.new(0.5, -140, 0.4, -60)
    prompt.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    prompt.Active = true
    prompt.Draggable = true
    prompt.Parent = ScreenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = prompt

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 30)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.Text = "Do you want to copy this"
    lbl.Font = Enum.Font.SourceSansBold
    lbl.TextSize = 13
    lbl.Parent = prompt

    local coordLbl = Instance.new("TextLabel")
    coordLbl.Size = UDim2.new(1, 0, 0, 25)
    coordLbl.Position = UDim2.new(0, 0, 0, 30)
    coordLbl.BackgroundTransparency = 1
    coordLbl.TextColor3 = Color3.fromRGB(100, 220, 100)
    coordLbl.Text = posText
    coordLbl.Font = Enum.Font.SourceSansBold
    coordLbl.TextSize = 12
    coordLbl.Parent = prompt

    local yesBtn = Instance.new("TextButton")
    yesBtn.Size = UDim2.new(0.42, 0, 0, 35)
    yesBtn.Position = UDim2.new(0.06, 0, 0, 65)
    yesBtn.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
    yesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    yesBtn.Text = "Yes"
    yesBtn.Font = Enum.Font.SourceSansBold
    yesBtn.TextSize = 14
    yesBtn.Parent = prompt

    local noBtn = Instance.new("TextButton")
    noBtn.Size = UDim2.new(0.42, 0, 0, 35)
    noBtn.Position = UDim2.new(0.52, 0, 0, 65)
    noBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    noBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    noBtn.Text = "No"
    noBtn.Font = Enum.Font.SourceSansBold
    noBtn.TextSize = 14
    noBtn.Parent = prompt

    yesBtn.MouseButton1Click:Connect(function()
        pcall(function()
            if setclipboard then
                setclipboard(rawCoord)
            end
        end)
        prompt:Destroy()
    end)

    noBtn.MouseButton1Click:Connect(function()
        prompt:Destroy()
    end)
end

createButton("Copy Coordinates", 445, Color3.fromRGB(70, 70, 180), showCopyCoordPrompt)
createButton("TP to End", 485, Color3.fromRGB(50, 150, 150), function()
    local character = LocalPlayer.Character
    local hrp = character and character:FindFirstChild("HumanoidRootPart")
    if hrp then
        hrp.CFrame = CFrame.new(-0.99, 108.50, 7473.39)
    end
end)

local TextBox = Instance.new("TextBox")
TextBox.Size = UDim2.new(0.95, 0, 0, 35)
TextBox.Position = UDim2.new(0.025, 0, 0, 530)
TextBox.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
TextBox.PlaceholderText = "Enter Coords (e.g. 10 10 10)"
TextBox.Text = ""
TextBox.Font = Enum.Font.SourceSansBold
TextBox.TextSize = 12
TextBox.Parent = Scroll

local tbCorner = Instance.new("UICorner")
tbCorner.CornerRadius = UDim.new(0, 6)
tbCorner.Parent = TextBox

TextBox.FocusLost:Connect(function()
    customCoordInput = TextBox.Text
end)

createButton("Teleport to Coordinate (5s Delay)", 570, Color3.fromRGB(150, 100, 50), function()
    local parts = {}
    for num in customCoordInput:gmatch("[-%d%.]+") do
        table.insert(parts, tonumber(num))
    end

    if #parts >= 3 then
        local x, y, z = parts[1], parts[2], parts[3]
        
        if activeTeleportThread then
            task.cancel(activeTeleportThread)
            activeTeleportThread = nil
        end
        if cancelTpBtn then
            cancelTpBtn:Destroy()
            cancelTpBtn = nil
        end

        cancelTpBtn = Instance.new("TextButton")
        cancelTpBtn.Size = UDim2.new(0, 160, 0, 40)
        cancelTpBtn.Position = UDim2.new(0.5, -80, 0.15, 0)
        cancelTpBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
        cancelTpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        cancelTpBtn.Text = "Cancel TP (5s)"
        cancelTpBtn.Font = Enum.Font.SourceSansBold
        cancelTpBtn.TextSize = 14
        cancelTpBtn.Parent = ScreenGui

        local cBtnCorner = Instance.new("UICorner")
        cBtnCorner.CornerRadius = UDim.new(0, 8)
        cBtnCorner.Parent = cancelTpBtn

        local cancelled = false
        cancelTpBtn.MouseButton1Click:Connect(function()
            cancelled = true
            if activeTeleportThread then
                task.cancel(activeTeleportThread)
                activeTeleportThread = nil
            end
            if cancelTpBtn then
                cancelTpBtn:Destroy()
                cancelTpBtn = nil
            end
        end)

        activeTeleportThread = task.spawn(function()
            for i = 5, 1, -1 do
                if cancelled then return end
                if cancelTpBtn and cancelTpBtn.Parent then
                    cancelTpBtn.Text = "Cancel TP (" .. i .. "s)"
                end
                task.wait(1.0)
            end

            if not cancelled then
                local character = LocalPlayer.Character
                local hrp = character and character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.CFrame = CFrame.new(x, y, z)
                end
            end

            if cancelTpBtn then
                cancelTpBtn:Destroy()
                cancelTpBtn = nil
            end
            activeTeleportThread = nil
        end)
    else
        local errLbl = Instance.new("TextLabel")
        errLbl.Size = UDim2.new(0.95, 0, 0, 25)
        errLbl.Position = UDim2.new(0.025, 0, 0, 610)
        errLbl.BackgroundTransparency = 1
        errLbl.TextColor3 = Color3.fromRGB(255, 50, 50)
        errLbl.Text = "error wrong coordinate"
        errLbl.Font = Enum.Font.SourceSansBold
        errLbl.TextSize = 12
        errLbl.Parent = Scroll
        task.delay(3, function() if errLbl then errLbl:Destroy() end end)
    end
end)

local function createFloatingIcon()
    if floatingIcon then return end
    floatingIcon = Instance.new("ImageButton")
    floatingIcon.Size = UDim2.new(0, 50, 0, 50)
    floatingIcon.Position = UDim2.new(0.05, 0, 0.2, 0)
    floatingIcon.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    floatingIcon.BorderSizePixel = 0
    floatingIcon.Active = true
    floatingIcon.Draggable = true
    floatingIcon.Parent = ScreenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = floatingIcon

    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(1, 0, 1, 0)
    img.BackgroundTransparency = 1
    img.Image = BaconImg.Image
    img.Parent = floatingIcon

    local cImg = Instance.new("UICorner")
    cImg.CornerRadius = UDim.new(1, 0)
    cImg.Parent = img

    floatingIcon.MouseButton1Click:Connect(function()
        Frame.Visible = true
        floatingIcon:Destroy()
        floatingIcon = nil
    end)
end

MinBtn.MouseButton1Click:Connect(function()
    Frame.Visible = false
    createFloatingIcon()
end)

-- Character setup & Timed Auto TP Respawn / Anti-TP Safety Logic
local function setupCharacter(character)
    local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5)
    local humanoid = character:WaitForChild("Humanoid", 5)
    
    if autoTPRespawnActive and deathPos and humanoidRootPart then
        local targetCF = CFrame.new(deathPos.X, 110.50, deathPos.Z)
        deathPos = nil
        
        autoPlatformActive = true
        if updatePlatformRef then updatePlatformRef(true) end
        
        task.spawn(function()
            local startTime = tick()
            while humanoidRootPart and humanoidRootPart.Parent and (tick() - startTime < 2.0) do
                humanoidRootPart.CFrame = targetCF
                humanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                RunService.RenderStepped:Wait()
            end
            
            autoTPRespawnActive = false
            if updateAutoTPRespawnRef then updateAutoTPRespawnRef(false) end
            
            task.wait(4.0)
            
            antiTPActive = true
            if updateAntiTPRef then updateAntiTPRef(true) end
            
            task.wait(4.0)
            antiTPActive = false
            if updateAntiTPRef then updateAntiTPRef(false) end
        end)
    end
    
    if humanoid then
        humanoid.Died:Connect(function()
            if humanoidRootPart and humanoidRootPart.Parent then
                deathPos = humanoidRootPart.Position
            end
            
            if antiTPActive then
                antiTPActive = false
                if updateAntiTPRef then updateAntiTPRef(false) end
            end
            
            autoTPRespawnActive = true
            if updateAutoTPRespawnRef then updateAutoTPRespawnRef(true) end
        end)
    end
end

if LocalPlayer.Character then setupCharacter(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(setupCharacter)

UserInputService.JumpRequest:Connect(function()
    if infJumpActive then
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- Auto Rescue Downed Player
task.spawn(function()
    while true do
        if autoRescueActive then
            local character = LocalPlayer.Character
            local hrp = character and character:FindFirstChild("HumanoidRootPart")
            if hrp then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LocalPlayer and p.Character then
                        local pChar = p.Character
                        local pHrp = pChar:FindFirstChild("HumanoidRootPart")
                        local pHum = pChar:FindFirstChildOfClass("Humanoid")
                        
                        if pHrp and pHum then
                            local isDowned = (pHrp.CFrame.UpVector.Y < 0.75) or pHum.Sit or (pHum.Health <= 0) or (pHum:GetState() == Enum.HumanoidStateType.Physics) or (pHum:GetState() == Enum.HumanoidStateType.FallingDown)
                            local distance = (hrp.Position - pHrp.Position).Magnitude
                            
                            if isDowned and distance < 15 then
                                local originalPos = hrp.CFrame
                                autoPlatformActive = true
                                
                                hrp.CFrame = CFrame.new(pHrp.Position.X, 110.50, pHrp.Position.Z)
                                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                                task.wait(0.08)
                                
                                pHrp.CFrame = CFrame.new(pHrp.Position.X, 103.91, pHrp.Position.Z)
                                pHrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                                task.wait(0.08)
                                
                                hrp.CFrame = originalPos
                                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                                
                                autoPlatformActive = false
                                if updatePlatformRef then updatePlatformRef(false) end
                                task.wait(1.0)
                                break
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.1)
    end
end)

-- Main RenderLoop
RunService.RenderStepped:Connect(function()
    local character = LocalPlayer.Character
    local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    
    if humanoidRootPart then
        if antiTPActive then
            if not lastValidCF or (humanoidRootPart.Position - lastValidCF.Position).Magnitude < 5 then
                lastValidCF = humanoidRootPart.CFrame
            elseif (humanoidRootPart.Position - lastValidCF.Position).Magnitude > 25 then
                humanoidRootPart.CFrame = lastValidCF
                humanoidRootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end
        else
            lastValidCF = humanoidRootPart.CFrame
        end

        if waterYBlockActive then
            if not waterYBlock or not waterYBlock.Parent then
                waterYBlock = Instance.new("Part")
                waterYBlock.Size = Vector3.new(15, 1, 15)
                waterYBlock.Anchored = true
                waterYBlock.CanCollide = true
                waterYBlock.Transparency = 1
                waterYBlock.Parent = Workspace
            end
            waterYBlock.Position = Vector3.new(humanoidRootPart.Position.X, 103.91, humanoidRootPart.Position.Z)
        else
            if waterYBlock then waterYBlock:Destroy() waterYBlock = nil end
        end
    end

    if autoPlatformActive and humanoidRootPart then
        if not spawnedPlatform or not spawnedPlatform.Parent then
            spawnedPlatform = Instance.new("Part")
            spawnedPlatform.Size = Vector3.new(4, 1, 4)
            spawnedPlatform.Anchored = true
            spawnedPlatform.CanCollide = true
            spawnedPlatform.Transparency = 0.2
            spawnedPlatform.Color = Color3.fromRGB(255, 255, 255)
            spawnedPlatform.Parent = Workspace
        end
        spawnedPlatform.Position = humanoidRootPart.Position - Vector3.new(0, 3.5, 0)
    else
        if not autoPlatformActive and spawnedPlatform then
            spawnedPlatform:Destroy()
            spawnedPlatform = nil
        end
    end

    if autoMoveActive and humanoid and humanoidRootPart then
        local cam = Workspace.CurrentCamera
        if cam then
            local forward = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z).Unit
            humanoid:Move(forward, false)
        end
    end

    if dpadActive and humanoid and humanoidRootPart then
        local cam = Workspace.CurrentCamera
        if cam and moveDirection.Magnitude > 0 then
            local camCF = cam.CFrame
            local forward = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z).Unit
            local right = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z).Unit
            humanoid:Move((forward * moveDirection.Z) + (right * moveDirection.X), false)
        end
    end
end)
