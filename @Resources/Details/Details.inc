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
LeftMouseUpAction=[!CommandMeasure measureDetails "D.close()"]
;The short delay puts several steps of the wheel together
MouseScrollUpAction=[!CommandMeasure measureDetails "D.zoom(1)"][!Delay 120][!CommandMeasure measureDetails "D.zoomDone()"]
MouseScrollDownAction=[!CommandMeasure measureDetails "D.zoom(-1)"][!Delay 120][!CommandMeasure measureDetails "D.zoomDone()"]

[Background]
;Sets the size of the window
Meter=Shape
Shape=Rectangle 0,0,(#DetailsWidth# * #DetailsZoom#),(#DetailsHeight# * #DetailsZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0

[FrostedGlass]
Measure=Plugin
Plugin=FrostedGlass
Type=Acrylic
Corner=Round

;All positions and sizes are written for zoom 1. TransformationMatrix enlarges every meter when it is drawn, so a new
;meter needs it and the group Zoom, too (both are in the styles).
;The group Text is updated at once when the window opens. The graphs are not in it, they would get an extra point.

[styleText]
FontFace=#Font#
FontColor=#textColor#
FontSize=9
StringAlign=LeftCenter
Antialias=1
Group=Text | Zoom
TransformationMatrix=#DetailsZoom#;0;0;#DetailsZoom#;0;0

[styleRight]
StringAlign=RightCenter

[styleDark]
FontColor=#textColorDark#
FontSize=8

[styleTitle]
FontFace=#Font#
FontColor=#textColorDark#
FontSize=15
Antialias=1
ClipString=1
Group=Text | Zoom
TransformationMatrix=#DetailsZoom#;0;0;#DetailsZoom#;0;0
X=20
Y=20
W=(#DetailsWidth# - 70)
H=25

[styleBar]
BarOrientation=Horizontal
BarColor=#GreenColor#
SolidColor=#barBGColor#
Group=Text | Zoom
TransformationMatrix=#DetailsZoom#;0;0;#DetailsZoom#;0;0

[styleGraph]
Group=Zoom
TransformationMatrix=#DetailsZoom#;0;0;#DetailsZoom#;0;0
SolidColor=#barBGColor#
AntiAlias=1
W=300
H=60

[CloseText]
Meter=String
MeterStyle=styleText | styleRight
Text=x
FontSize=12
X=(#DetailsWidth# - 20)
Y=30

[Footer]
Meter=String
MeterStyle=styleText | styleDark
Text=
X=20
Y=(#DetailsHeight# - 24)
