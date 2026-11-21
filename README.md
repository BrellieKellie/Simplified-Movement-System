
# Simplified Movement System 
BrellieKellie (@LunixHenry2040)

Simple boilerplate-ish movement system. Great generic template to work from.

Features:
- Sprinting
- Walkspeed and FOV interpolation
- Data configurations module
- Touch controls
- Changes keyboard shiftlock/cameralock keybind (must have workspace.PlayerScriptsUseInputActionSystem -> Disabled)


Required to be placed in StarterGui. Hierarchy goes as follows:

Movement : ScreenGui
-> MovementClient.luau
    -> Data.luau
-> SprintButton : GuiButton
    -> ...
