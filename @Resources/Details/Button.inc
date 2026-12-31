;Info button of a skin: shows or hides its details window. The skin includes it after its title and sets in [Variables]:
;  InfoConfig = config of the window below FrostDash, e.g. CPUdash\Details
;The place and the size are in Styles.inc (InfoX, InfoY, InfoRadius, InfoFontSize), a skin can overwrite them after the include.

[InfoButton]
Meter=Shape
Shape=Ellipse 9,9,#InfoRadius# | Fill Color 0,0,0,1 | StrokeWidth 1 | Stroke Color #textColorDark#
X=#InfoX#
Y=#InfoY#
DynamicVariables=1
ToolTipText=Details
MouseOverAction=[!SetOption InfoText FontColor "#textColor#"][!UpdateMeter InfoText][!Redraw]
MouseLeaveAction=[!SetOption InfoText FontColor "#textColorDark#"][!UpdateMeter InfoText][!Redraw]
LeftMouseUpAction=[!CommandMeasure measureDetails "D.toggle(#CURRENTCONFIGX#, #CURRENTCONFIGY#, [$SkinZoomedW])" "#ROOTCONFIG#\#InfoConfig#"]

;In the middle of the button
[InfoText]
Meter=String
MeterStyle=styleText | styleRingText
FontSize=#InfoFontSize#
TransformationMatrix=1;0;0;1;0;(#InfoFontSize# * #FontShiftCenter#)
Text=i
X=9r
Y=9r
