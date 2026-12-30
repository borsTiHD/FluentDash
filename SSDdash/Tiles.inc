;Layout of SSDdash.ini and SSDdash_wide_tiles.ini: a small circle per drive, the text next to it
;Positions are relative to the previous meter (r), the order is: Area, RingBack, Ring, ActivityBack, Activity, Letter, Percent, Label, Temp, Free, State

[Variables]
;-- Name of the layout for Drives.lua, which moves the texts together if some of them are hidden --
DriveLayout=Tiles
;-- Height of the highlighted area and distance between two rows --
DriveHeight=56
DriveRow=61

[styleText]
FontFace=#Font#
FontColor=#textColor#
FontSize=9
TransformationMatrix=1;0;0;1;0;(9 * #FontShiftCenter#)
StringAlign=LeftCenter
Antialias=1
Hidden=1

[styleRound]
StartAngle=(Rad(270))
RotationAngle=(Rad(360))
Solid=1
AntiAlias=1
Hidden=1

[styleArea]
Shape=Rectangle 0,0,#DriveWidth#,#DriveHeight#,6 | Fill Color 0,0,0,1 | StrokeWidth 0
Hidden=1

[styleRingBack]
LineStart=18
LineLength=24
LineColor=0,0,0,100
X=30r
Y=28r

[styleRing]
LineStart=18
LineLength=24
LineColor=#GreenColor#
X=0r
Y=0r

[styleActivityBack]
LineStart=13
LineLength=16
LineColor=0,0,0,60
X=0r
Y=0r

[styleActivity]
LineStart=13
LineLength=16
LineColor=#GraphColor1#
X=0r
Y=0r

[styleLetter]
FontSize=11
TransformationMatrix=1;0;0;1;0;(11 * #FontShiftCenter#)
StringAlign=CenterCenter
X=0r
Y=0r

[stylePercent]
FontSize=9
TransformationMatrix=1;0;0;1;0;(9 * #FontShiftCenter#)
StringAlign=RightCenter
FontColor=#textColorDark#
X=(#DriveWidth# - 6 - 30)r
Y=0r

[styleLabel]
FontSize=8
TransformationMatrix=1;0;0;1;0;(8 * #FontShiftCenter#)
FontColor=#textColorDark#
W=(#DriveWidth# - 98)
H=14
ClipString=1
X=(62 - (#DriveWidth# - 6))r
Y=-16r

[styleTemp]
FontSize=8
TransformationMatrix=1;0;0;1;0;(8 * #FontShiftCenter#)
StringAlign=RightCenter
FontColor=#textColorDark#
X=(#DriveWidth# - 6 - 62)r
Y=0r

[styleFree]
FontSize=10
TransformationMatrix=1;0;0;1;0;(10 * #FontShiftCenter#)
X=(62 - (#DriveWidth# - 6))r
Y=16r

[styleState]
FontSize=8
TransformationMatrix=1;0;0;1;0;(8 * #FontShiftCenter#)
FontColor=#textColorDark#
X=0r
Y=17r
