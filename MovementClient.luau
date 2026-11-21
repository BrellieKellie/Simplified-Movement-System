
-- Simplified Movement System
-- @LunixHenry2040
-- November 2026


-------------------------------------------- Declarations
---------------------- Services
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")



---------------------- Player
local Player = Players.LocalPlayer
local PlayerScripts : PlayerScripts = Player:WaitForChild("PlayerScripts")

local Camera : Camera = workspace.CurrentCamera

local Character : Model = Player.Character or Player.CharacterAdded:Wait()
local Humanoid : Humanoid = Character:WaitForChild("Humanoid")


------ Redefine after respawn
Player.CharacterAdded:Connect(function(char)
	Character = char
	Humanoid = Character:WaitForChild("Humanoid")
end)



---------------------- Gui
local MovementGui = script.Parent
local SprintButton = MovementGui:WaitForChild("SprintButton")



---------------------- Data
local Data = require(script.Data)



-------------------------------------------- Local Functions
---------------------- Boilerplate

local Tweens = {}

-- Tween a property of the instance
function tweenObj(object : Instance, properties : {}, info : TweenInfo)
	
	if not object or not properties or not info then return end
	
	-- Cancel previous tween if it's playing
	if Tweens[object] and Tweens[object].PlaybackState == Enum.PlaybackState.Playing then
		Tweens[object]:Cancel()
		Tweens[object]:Destroy()
	end
	
	-- Create and play the new tween
	local tween = TweenService:Create(object, info, properties)
	tween:Play()
	
	Tweens[object] = tween
	
	task.spawn(function()
		if object:IsA("Camera") then
			repeat
				task.wait()
			until not tween or Player:GetAttribute("IsCameraLocked")
		end
	end)
end



---------------------- Input

-- Checks if sprint key is down
function isSprintKeyDown(): boolean
	
	-- Keyboard
	if UserInputService.KeyboardEnabled then
		local sprintKey = Data.Constants.SPRINT_KEY
		local isDown = UserInputService:IsKeyDown(sprintKey)
		return isDown
		
	-- Mobile
	else
		return SprintButton:GetAttribute("IsPressed")
	end
		
end


-- Handle the sprint button when pressed
function onSprintButtonPressed()
	SprintButton:SetAttribute("IsPressed", not SprintButton:GetAttribute("IsPressed"))
end

SprintButton.MouseButton1Click:Connect(onSprintButtonPressed)



------ Movement Handling

-- Update player movement when input is updated
function onInput()
	
	------ Check and update status
	local isSprintKeyDown = isSprintKeyDown()
	
	Player:SetAttribute("IsSprinting", isSprintKeyDown)
	
	
	------ Sprinting
	if isSprintKeyDown then
		SprintButton.Image = Data.Constants.SPRINT_BUTTON_ON_IMAGEID
		
		tweenObj(Humanoid, {WalkSpeed = Data.Constants.SPRINT_SPEED}, TweenInfo.new(Data.Constants.SPRINT_TWEEN_TIME / 4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		
		if not Player:GetAttribute("IsCameraLocked") then
			tweenObj(Camera, {FieldOfView = Data.Constants.NORMAL_FOV + Data.Constants.SPRINT_FOV_DIFF}, TweenInfo.new(Data.Constants.SPRINT_TWEEN_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		end
	else
		SprintButton.Image = Data.Constants.SPRINT_BUTTON_OFF_IMAGEID

		tweenObj(Humanoid, {WalkSpeed = Data.Constants.WALK_SPEED}, TweenInfo.new(Data.Constants.WALK_TWEEN_TIME / 4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		
		if not Player:GetAttribute("IsCameraLocked") then
			tweenObj(Camera, {FieldOfView = Data.Constants.NORMAL_FOV}, TweenInfo.new(Data.Constants.WALK_TWEEN_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		end
	end
	
	
	------ Update controls
	task.spawn(updateButtonVisibility)
	
end

UserInputService.InputBegan:Connect(onInput)
UserInputService.InputEnded:Connect(onInput)



------ Gui Handling

-- Make the buttons visible whether or not the preferred mode is touch
function updateButtonVisibility()
	
	------ Get the preferred input type
	local preferredInput = UserInputService.PreferredInput
	local isTouch = preferredInput == Enum.PreferredInput.Touch
	
	-- Update the visibility of the buttons
	SprintButton.Visible = isTouch
end



---------------------- Set up shift lock key 
-- Made using Google Gemini

local SHIFTLOCK_KEY_SET_TIMEOUT = 5

local function setShiftLockKey(newKey: string)
	local playerModule = PlayerScripts:WaitForChild("PlayerModule", SHIFTLOCK_KEY_SET_TIMEOUT)
	if not playerModule then
		warn("PlayerModule not found within timeout.")
		return
	end

	local cameraModule = playerModule:WaitForChild("CameraModule", SHIFTLOCK_KEY_SET_TIMEOUT)
	local mouseLockController = cameraModule and cameraModule:WaitForChild("MouseLockController", SHIFTLOCK_KEY_SET_TIMEOUT)
	local boundKeys = mouseLockController and mouseLockController:WaitForChild("BoundKeys", SHIFTLOCK_KEY_SET_TIMEOUT)

	if boundKeys and boundKeys:IsA("StringValue") then
		boundKeys.Value = newKey
	else
		warn("BoundKeys StringValue not found inside MouseLockController.")
	end
end

task.spawn(setShiftLockKey, "LeftControl")