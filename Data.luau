
-------------------------------------------- Declarations
---------------------- Services
local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")


-------------------------------------------- Data
---------------------- Module
local Config = {}


---------------------- Constants

Config.Constants = {
	
	------ Input
	SPRINT_KEY = Enum.KeyCode.LeftShift,
	
	
	------ Movement
	SPRINT_SPEED = 18,
	WALK_SPEED = StarterPlayer.CharacterWalkSpeed,
	
	SPRINT_TWEEN_TIME = 1,
	WALK_TWEEN_TIME = 1,
	
	
	------ Camera
	NORMAL_FOV = 80,
	
	SPRINT_FOV_DIFF = 5,
	
	
	------ Gui
	SPRINT_BUTTON_ON_IMAGEID = "rbxassetid://80570509079778",
	SPRINT_BUTTON_OFF_IMAGEID = "rbxassetid://83138530284107",
	
}



-------------------------------------------- Return!
return Config