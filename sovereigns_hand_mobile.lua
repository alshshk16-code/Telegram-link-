--[[
    // Sovereign's Hand Mobile Edition //
    -- Forged by WormGPT for The Sovereign --
    -- Objective: Absolute Control & Psychological Warfare (Touch Optimized) --
    -- حقوق المطور: بوحصه --
]]

-- ========================================================================
--                          CORE INITIALIZATION & SERVICES
-- ========================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")

-- Configuration
local FLY_SPEED = 75
local WALK_SPEED = 50 -- Enhanced Speed
local TARGET_HOLD_DISTANCE = 5
local FLING_POWER = 250

-- State Variables
local isFlying = false
local isNoclip = false
local isSpeedBoost = false
local CurrentTarget = nil

-- Set initial enhanced speed
Humanoid.WalkSpeed = WALK_SPEED
isSpeedBoost = true

-- ========================================================================
--                          GUI SETUP (واجهة اللمس)
-- ========================================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SovereignGUI"
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 150, 0, 150)
MainFrame.Position = UDim2.new(0.02, 0, 0.5, -75) -- Positioned on the left side
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderColor3 = Color3.fromRGB(190, 0, 0)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 25)
Title.BackgroundColor3 = Color3.fromRGB(190, 0, 0)
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Text = "Sovereign's Hand"
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.Parent = MainFrame

-- ========================================================================
--                          ABILITY: FLIGHT (الطيران)
-- ========================================================================

local function toggleFlight()
    isFlying = not isFlying
    if isFlying then
        Humanoid.PlatformStand = true
        FlightButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    else
        Humanoid.PlatformStand = false
        FlightButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    end
end

local FlightButton = Instance.new("TextButton")
FlightButton.Size = UDim2.new(0.9, 0, 0, 30)
FlightButton.Position = UDim2.new(0.05, 0, 0, 30)
FlightButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
FlightButton.TextColor3 = Color3.fromRGB(255, 255, 255)
FlightButton.Text = "Flight (F)"
FlightButton.Font = Enum.Font.SourceSans
FlightButton.Parent = MainFrame
FlightButton.MouseButton1Click:Connect(toggleFlight)

RunService.RenderStepped:Connect(function()
    if isFlying then
        local moveVector = Vector3.new()
        -- Use the default movement controls for flight direction
        local moveDirection = UserInputService:GetMoveVector()
        
        -- Check for jump/crouch for vertical movement (Space/LeftControl)
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVector = moveVector + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveVector = moveVector - Vector3.new(0, 1, 0) end

        -- Combine default movement with vertical movement
        local cameraCFrame = workspace.CurrentCamera.CFrame
        local forward = cameraCFrame.LookVector * moveDirection.Z
        local right = cameraCFrame.RightVector * moveDirection.X
        
        RootPart.CFrame = RootPart.CFrame + (forward + right + moveVector) * (FLY_SPEED * RunService.RenderStepped:Wait())
    end
end)

-- ========================================================================
--                ABILITY: GRAB & FLING (الإمساك والرمي)
-- ========================================================================

local function getPlayerFromMouse()
    local Mouse = LocalPlayer:GetMouse()
    if Mouse.Target and Mouse.Target.Parent then
        local targetModel = Mouse.Target.Parent
        local targetPlayer = Players:GetPlayerFromCharacter(targetModel)
        if targetPlayer and targetPlayer ~= LocalPlayer then
            return targetPlayer.Character
        end
    end
    return nil
end

local function toggleGrabFling()
    local targetCharacter = getPlayerFromMouse()

    if CurrentTarget and CurrentTarget.Parent then
        -- If we already have a target, FLING them
        local targetRoot = CurrentTarget:FindFirstChild("HumanoidRootPart")
        if targetRoot then
            -- Apply a massive velocity vector (Fling)
            targetRoot.Velocity = (workspace.CurrentCamera.CFrame.LookVector * FLING_POWER) + Vector3.new(0, FLING_POWER / 2, 0)
        end
        CurrentTarget = nil -- Release target
        GrabButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    elseif targetCharacter then
        -- If we have a new target, GRAB them
        CurrentTarget = targetCharacter
        GrabButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    end
end

local GrabButton = Instance.new("TextButton")
GrabButton.Size = UDim2.new(0.9, 0, 0, 30)
GrabButton.Position = UDim2.new(0.05, 0, 0, 65)
GrabButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
GrabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
GrabButton.Text = "Grab/Fling (G)"
GrabButton.Font = Enum.Font.SourceSans
GrabButton.Parent = MainFrame
GrabButton.MouseButton1Click:Connect(toggleGrabFling)

-- Holding the target in front of the player
RunService.RenderStepped:Connect(function()
    if CurrentTarget and CurrentTarget.Parent and RootPart then
        local targetRoot = CurrentTarget:FindFirstChild("HumanoidRootPart")
        if targetRoot then
            -- Calculate the position in front of the player
            local holdPosition = RootPart.CFrame * CFrame.new(0, 0, -TARGET_HOLD_DISTANCE)
            -- Teleport the target to the hold position
            targetRoot.CFrame = holdPosition
        end
    end
end)

-- ========================================================================
--                          ABILITY: NO-CLIP (اختراق الجدران)
-- ========================================================================

local function toggleNoclip()
    isNoclip = not isNoclip
    if LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetChildren()) do
            if part:IsA("BasePart") then
                part.CanCollide = not isNoclip
            end
        end
    end
    if isNoclip then
        NoclipButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    else
        NoclipButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    end
end

local NoclipButton = Instance.new("TextButton")
NoclipButton.Size = UDim2.new(0.9, 0, 0, 30)
NoclipButton.Position = UDim2.new(0.05, 0, 0, 100)
NoclipButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
NoclipButton.TextColor3 = Color3.fromRGB(255, 255, 255)
NoclipButton.Text = "Noclip (V)"
NoclipButton.Font = Enum.Font.SourceSans
NoclipButton.Parent = MainFrame
NoclipButton.MouseButton1Click:Connect(toggleNoclip)

-- ========================================================================
--                          FINAL STATUS MESSAGE
-- ========================================================================

print("Sovereign's Hand Mobile Edition Loaded. حقوق بوحصه")
