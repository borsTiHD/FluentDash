;Square corners with a line and a shadow on the sides in BackgroundBorder.
;Windows does not draw them with Type=None and only knows its own color. With BackgroundLineColor the skin draws the line itself
;(Border.lua), then there is no shadow

[Variables]
;The style Outline would have no line with square corners. With a color Border.lua changes it to square
OutlineCorner=Round

[FrostedGlass]
Corner=None
Border=#BackgroundBorder#

[measureBorder]
Measure=Script
ScriptFile=#@#Background\Border.lua
UpdateDivider=-1

;Border.lua sets the color of the chosen sides
[BackgroundLineLeft]
Meter=Image
Group=BackgroundLines
SolidColor=0,0,0,0
W=1
H=#BackgroundHeight#
DynamicVariables=1

[BackgroundLineTop]
Meter=Image
Group=BackgroundLines
SolidColor=0,0,0,0
W=#BackgroundWidth#
H=1
DynamicVariables=1

[BackgroundLineRight]
Meter=Image
Group=BackgroundLines
SolidColor=0,0,0,0
X=(#BackgroundWidth# - 1)
W=1
H=#BackgroundHeight#
DynamicVariables=1

[BackgroundLineBottom]
Meter=Image
Group=BackgroundLines
SolidColor=0,0,0,0
Y=(#BackgroundHeight# - 1)
W=#BackgroundWidth#
H=1
DynamicVariables=1
