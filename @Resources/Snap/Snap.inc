;-- Keeps a fixed distance to the other skins, see SnapGap in Variables.inc --
;Also opens the settings window with the context menu. A skin with entries of its own starts with ContextTitle2.
[Rainmeter]
ContextTitle=FluentDash settings
ContextAction=[!ActivateConfig "#ROOTCONFIG#\Settings" "Settings.ini"]
Group=FluentDash
MouseOverAction=[!CommandMeasure measureSnap "Hover(true)"]
MouseLeaveAction=[!CommandMeasure measureSnap "Hover(false)"]

[measureSnap]
Measure=Script
ScriptFile=#@#Snap\Snap.lua
Group=FluentSnap
