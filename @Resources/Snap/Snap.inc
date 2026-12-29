;-- Keeps a fixed distance to the other skins, see SnapGap in Variables.inc --
;The skin itself only has the entry of the context menu.
[Rainmeter]
Group=FluentDash
MouseOverAction=[!CommandMeasure measureSnap "Hover(true)"]
MouseLeaveAction=[!CommandMeasure measureSnap "Hover(false)"]

[measureSnap]
Measure=Script
ScriptFile=#@#Snap\Snap.lua
Group=FluentSnap
