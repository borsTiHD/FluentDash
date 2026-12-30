;Layout of SSDdash_wide.ini: one large circle per drive, the text below it
;Positions are relative to the previous meter (r), the order is: Area, RingBack, Ring, ActivityBack, Activity, Letter, Percent, Label, Temp, Free, State

[Variables]
;-- Name of the layout for Drives.lua, which moves the texts together if some of them are hidden --
DriveLayout=Circles
;-- Height of the highlighted area and distance between two rows --
DriveHeight=144
DriveRow=150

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
LineStart=27
LineLength=34
LineColor=0,0,0,100
X=(#DriveWidth# / 2 - 0)r
Y=41r

[styleRing]
LineStart=27
LineLength=34
LineColor=#GreenColor#
X=(#DriveWidth# / 2 - (#DriveWidth# / 2))r
Y=0r

[styleActivityBack]
LineStart=21
LineLength=25
LineColor=0,0,0,60
X=(#DriveWidth# / 2 - (#DriveWidth# / 2))r
Y=0r

[styleActivity]
LineStart=21
LineLength=25
LineColor=#GraphColor1#
X=(#DriveWidth# / 2 - (#DriveWidth# / 2))r
Y=0r

[styleLetter]
FontSize=14
TransformationMatrix=1;0;0;1;0;(14 * #FontShiftCenter#)
StringAlign=CenterCenter
X=(#DriveWidth# / 2 - (#DriveWidth# / 2))r
Y=-4r

[stylePercent]
FontSize=8
TransformationMatrix=1;0;0;1;0;(8 * #FontShiftCenter#)
StringAlign=CenterCenter
FontColor=#textColorDark#
X=(#DriveWidth# / 2 - (#DriveWidth# / 2))r
Y=14r

[styleLabel]
FontSize=8
TransformationMatrix=1;0;0;1;0;(8 * #FontShiftCenter#)
StringAlign=CenterCenter
FontColor=#textColorDark#
W=(#DriveWidth# - 10)
H=27
ClipString=1
X=(#DriveWidth# / 2 - (#DriveWidth# / 2))r
Y=42r

[styleTemp]
FontSize=8
TransformationMatrix=1;0;0;1;0;(8 * #FontShiftCenter#)
StringAlign=RightCenter
FontColor=#textColorDark#
X=(#DriveWidth# - 5 - (#DriveWidth# / 2))r
Y=-83r

[styleFree]
FontSize=9
TransformationMatrix=1;0;0;1;0;(9 * #FontShiftCenter#)
StringAlign=CenterCenter
X=(#DriveWidth# / 2 - (#DriveWidth# - 5))r
Y=105r

[styleState]
FontSize=8
TransformationMatrix=1;0;0;1;0;(8 * #FontShiftCenter#)
StringAlign=CenterCenter
FontColor=#textColorDark#
X=(#DriveWidth# / 2 - (#DriveWidth# / 2))r
Y=16r
