
-- Simplified Movement System
-- @LunixHenry2040
-- November 2026


--------------------------------------------------------------------------------
-- Declarations
--------------------------------------------------------------------------------

--// Services
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")


--// Constants
const SPRINT_KEYCODE = Enum.KeyCode.LeftShift
const SPRINT_SPEED = 18
const WALK_SPEED = StarterPlayer.CharacterWalkSpeed

const SPRINT_TWEEN_TIME = 1
const WALK_TWEEN_TIME = 1

const NORMAL_FOV = 80
const SPRINT_FOV_DIFF = 5

const SPRINT_BUTTON_ON_IMAGEID = "rbxassetid://80570509079778"
const SPRINT_BUTTON_OFF_IMAGEID = "rbxassetid://83138530284107"

const SHIFTLOCK_KEY_SET_TIMEOUT = 5


--// Player
local Player = Players.LocalPlayer
local PlayerScripts : PlayerScripts = Player:WaitForChild("PlayerScripts")

local Camera : Camera = workspace.CurrentCamera

local Character : Model = Player.Character or Player.CharacterAdded:Wait()
local Humanoid : Humanoid = Character:WaitForChild("Humanoid")

-- Redefine after respawn
Player.CharacterAdded:Connect(function(char)
	Character = char
	Humanoid = Character:WaitForChild("Humanoid")
end)


--// Gui
local MovementGui = script.Parent
local SprintButton = MovementGui:WaitForChild("SprintButton")


--// State
local Tweens = {}


--------------------------------------------------------------------------------
-- Functions
--------------------------------------------------------------------------------

--// Tween

-- Tween a property of the instance
function tweenObj(object : Instance, properties : {}, info : TweenInfo)
	if not object or not properties or not info then return end
	
	-- Check for existing tween on the same instance
	if Tweens[object] and Tweens[object].PlaybackState == Enum.PlaybackState.Playing then
		Tweens[object]:Cancel()
		Tweens[object]:Destroy()
	end
	
	-- Create and play the new tween
	local tween = TweenService:Create(object, info, properties)
	tween:Play()
	
	Tweens[object] = tween
	
	-- Special handling
	task.spawn(function()
		if object:IsA("Camera") then
			repeat
				task.wait()
			until not tween or Player:GetAttribute("IsCameraLocked")
		end
	end)
end


--// Input

-- Checks if sprint key is down
function isSprintKeyDown(): boolean
	
	-- Keyboard
	if UserInputService.KeyboardEnabled then
		local isDown = UserInputService:IsKeyDown(SPRINT_KEYCODE)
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


--// Movement Handling

-- Update player movement when input is updated
function onInput()
	
	-- Check and update status
	local isSprintKeyDown = isSprintKeyDown()
	
	Player:SetAttribute("IsSprinting", isSprintKeyDown)
	
	
	-- Sprinting
	if isSprintKeyDown then
		SprintButton.Image = SPRINT_BUTTON_ON_IMAGEID
		
		tweenObj(Humanoid, {WalkSpeed = SPRINT_SPEED}, TweenInfo.new(SPRINT_TWEEN_TIME / 4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		
		if not Player:GetAttribute("IsCameraLocked") then
			tweenObj(Camera, {FieldOfView = NORMAL_FOV + SPRINT_FOV_DIFF}, TweenInfo.new(SPRINT_TWEEN_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		end
	else
		SprintButton.Image = SPRINT_BUTTON_OFF_IMAGEID

		tweenObj(Humanoid, {WalkSpeed = WALK_SPEED}, TweenInfo.new(WALK_TWEEN_TIME / 4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		
		if not Player:GetAttribute("IsCameraLocked") then
			tweenObj(Camera, {FieldOfView = NORMAL_FOV}, TweenInfo.new(WALK_TWEEN_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))
		end
	end
	
	
	-- Update controls
	task.spawn(updateButtonVisibility)
	
end


--// Gui Handling

-- Make the buttons visible whether or not the preferred mode is touch
function updateButtonVisibility()
	
	-- Get the preferred input type
	local preferredInput = UserInputService.PreferredInput
	local isTouch = preferredInput == Enum.PreferredInput.Touch
	
	-- Update the visibility of the buttons
	SprintButton.Visible = isTouch
end


--// Keybind Handling

-- Set the shiftlock keybind. AI Disclosure: Made using Google Gemini.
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


--// Connections
SprintButton.MouseButton1Click:Connect(onSprintButtonPressed)
UserInputService.InputBegan:Connect(onInput)
UserInputService.InputEnded:Connect(onInput)


--// Initialize
task.spawn(setShiftLockKey, "LeftControl")