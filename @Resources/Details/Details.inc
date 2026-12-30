;Shared by all details windows (CPUdash\Details, GPUdash\Details, ...): window options, background, styles and footer.
;The windows run hidden. The info button of a dash shows its window, see Details.lua.

[Rainmeter]
Group=FluentDetails
AccurateText=1
DynamicWindowSize=1
;Defaults for the first start: hidden and in front of the other windows
DefaultStartHidden=1
DefaultAlwaysOnTop=1
DefaultDraggable=0
DefaultSavePosition=0
DefaultFadeDuration=150
;Closes the window, the pin keeps it open. D.click() finds out what was clicked.
LeftMouseUpAction=[!CommandMeasure measureDetails "D.click($MouseX$, $MouseY$)"]
OnFocusAction=[!CommandMeasure measureDetails "D.focus(true)"]
;The delay leaves time for the focus to reach the other window (skin or details window)
OnUnfocusAction=[!CommandMeasure measureDetails "D.focus(false)"][!Delay 50][!CommandMeasure measureDetails "D.unfocus()"]
;The short delay puts several steps of the wheel together
MouseScrollUpAction=[!CommandMeasure measureDetails "D.zoom(1)"][!Delay 120][!CommandMeasure measureDetails "D.zoomDone()"]
MouseScrollDownAction=[!CommandMeasure measureDetails "D.zoom(-1)"][!Delay 120][!CommandMeasure measureDetails "D.zoomDone()"]

[Variables]
;The look is the same for all details windows (DetailsBackgroundStyle in Variables.inc)
BackgroundStyle=#DetailsBackgroundStyle#
BackgroundWidth=#DetailsWidth#
BackgroundHeight=#DetailsHeight#
@IncludeBackground=#@#Background\Background.inc

;All positions and sizes are written for 100 %, Rainmeter enlarges the whole window (zoom of the skin, see Details.lua).
;The group Text is updated at once when the window opens. The graphs are not in it, they would get an extra point.

[styleText]
FontFace=#Font#
FontColor=#textColor#
FontSize=9
TransformationMatrix=1;0;0;1;0;(9 * #FontShiftCenter#)
StringAlign=LeftCenter
Antialias=1
Group=Text

[styleRight]
StringAlign=RightCenter

[styleDark]
FontColor=#textColorDark#
FontSize=8
TransformationMatrix=1;0;0;1;0;(8 * #FontShiftCenter#)

[styleTitle]
FontFace=#Font#
FontColor=#textColorDark#
FontSize=15
TransformationMatrix=1;0;0;1;0;(15 * #FontShift#)
Antialias=1
ClipString=1
Group=Text
X=20
Y=20
W=(#DetailsWidth# - 100)
H=25

[styleBar]
BarOrientation=Horizontal
BarColor=#GreenColor#
SolidColor=#barBGColor#
Group=Text

[styleGraph]
SolidColor=#barBGColor#
AntiAlias=1
W=300
H=60

[CloseText]
Meter=String
MeterStyle=styleText | styleRight
Text=x
FontSize=12
TransformationMatrix=1;0;0;1;0;(12 * #FontShiftCenter#)
X=(#DetailsWidth# - 20)
Y=30

[PinIcon]
;Pin of the icon font of Windows 10 and 11, filled while the window is pinned
Meter=String
MeterStyle=styleText
FontFace=Segoe MDL2 Assets
TransformationMatrix=1;0;0;1;0;0
FontColor=#textColorDark#
FontSize=11
StringAlign=CenterCenter
Text=[\xE840]
X=(#DetailsWidth# - 48)
Y=31

[Footer]
Meter=String
MeterStyle=styleText | styleDark
Text=
X=20
Y=(#DetailsHeight# - 24)
