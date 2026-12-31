;Styles of the skins. The ones of the details windows are in Details\Details.inc. A skin includes this file in [Variables].
;The last style wins: MeterStyle=styleText | styleValue. Own options of a meter win over all styles. A skin must not have a style of
;its own with one of these names, it would change the shared one.
;No Group and no Y here, Stack.lua only finds them in the file of the skin.

[Variables]
;-- Info button (Details\Button.inc): upper left corner, radius of the circle and size of the letter --
InfoX=322
InfoY=21
InfoRadius=8
InfoFontSize=9

;-- Texts --

[styleText]
FontFace=#Font#
FontColor=#textColor#
FontSize=10
TransformationMatrix=1;0;0;1;0;(10 * #FontShiftCenter#)
StringAlign=LeftCenter
Antialias=1

;Title of a skin, aligned at the top. Not together with styleText
[styleTitle]
FontFace=#Font#
FontColor=#textColorDark#
FontSize=15
TransformationMatrix=1;0;0;1;0;(15 * #FontShift#)
Antialias=1
X=20
Y=20

;Long titles end before the info button
[styleTitleClip]
ClipString=1
W=295
H=25

[styleCenter]
StringAlign=CenterCenter

;Rows next to the ring: name, value and a second value in gray, which needs an X
[styleLabel]
X=145

[styleValue]
StringAlign=RightCenter
X=340

[styleNote]
FontColor=#textColorDark#
StringAlign=RightCenter

;In the ring: value and the text below it
[styleRingValue]
FontSize=15
TransformationMatrix=1;0;0;1;0;(15 * #FontShiftCenter#)
StringAlign=CenterCenter

[styleRingText]
FontColor=#textColorDark#
FontSize=9
TransformationMatrix=1;0;0;1;0;(9 * #FontShiftCenter#)
StringAlign=CenterCenter

;Small tiles: name and value
[styleTileName]
FontColor=255,255,255,160
FontSize=8
TransformationMatrix=1;0;0;1;0;(8 * #FontShiftCenter#)

[styleTileValue]
FontSize=9
TransformationMatrix=1;0;0;1;0;(9 * #FontShiftCenter#)
StringAlign=RightCenter

;-- Lists of programs --

[styleTopBar]
BarOrientation=Horizontal
BarColor=255,255,255,50
SolidColor=#barBGColor#
X=20
W=320
H=16

[styleTopName]
FontSize=9
TransformationMatrix=1;0;0;1;0;(9 * #FontShiftCenter#)
Text=%1
ClipString=1
X=26
W=240
H=16

[styleTopValue]
FontSize=9
TransformationMatrix=1;0;0;1;0;(9 * #FontShiftCenter#)
StringAlign=RightCenter
NumOfDecimals=1
X=334

;-- Rings, bars and tiles --

;The color is the one of the empty ring behind the value. Size: LineStart and LineLength
[styleRing]
StartAngle=(Rad(270))
RotationAngle=(Rad(360))
LineColor=0,0,0,100
Solid=1
AntiAlias=1

;Bar below a row
[styleBar]
BarOrientation=Horizontal
BarColor=#highlightColor#
SolidColor=#barBGColor#
X=145
W=195
H=3

;Background of a tile
[styleTile]
SolidColor=#barBGColor#
W=104
H=15
