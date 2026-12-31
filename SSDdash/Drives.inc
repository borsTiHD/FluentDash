;Shared by SSDdash.ini (tiles, one column), SSDdash_wide.ini (circles, side by side) and SSDdash_wide_tiles.ini (tiles, three columns).
;The positions of the meters are in Circles.inc and Tiles.inc.
;
;The circle shows how full a drive is, the thin ring in it how busy it is. A drive that is working lights up in the
;color of what it does (reading or writing). Everything else is in the tooltip and in the details window.
;
;The skin has places for 12 drives. Drives.lua looks for the drives of this PC, assigns them to the
;places and hides the rest. A new drive appears by itself after a few seconds.

[Rainmeter]
;The details window is loaded together with this skin, but hidden. It closes when another window gets the focus.
OnRefreshAction=[!ActivateConfig "#ROOTCONFIG#\SSDdash\Details" "SSDdetails.ini"][!CommandMeasure measureDrives "Details(true)"]
OnUnfocusAction=[!Delay 50][!CommandMeasure measureDetails "D.unfocus()" "#ROOTCONFIG#\SSDdash\Details"]

[Variables]
;-- Info button in the upper right corner, smaller than in the other skins --
InfoConfig=SSDdash\Details
InfoX=(20 + #Columns# * #DriveWidth# + (#Columns# - 1) * #DriveGap#)
InfoY=2
InfoRadius=6
InfoFontSize=8
;-- Temperature and life from LibreHardwareMonitor --
;Everything else comes from Windows.
SensorScript=measureDrives
SensorRate=#LHM-CheckRate#
@IncludeSensors=#@#Sensors\LibreHardwareMonitor\Sensors.inc
;-- Space and activity of the drives --
@IncludeMeasures=#ROOTCONFIGPATH#SSDdash\DriveMeasures.inc
;-- Size of the skin, the look is the same for all skins (BackgroundStyle in Variables.inc) --
;Drives.lua changes both and the position of the drives. Hidden drives stay in the corner, otherwise they would enlarge the window.
BackgroundWidth=(40 + #Columns# * #DriveWidth# + (#Columns# - 1) * #DriveGap#)
BackgroundHeight=93
@IncludeBackground=#@#Background\Background.inc
;-- Fixed distance to the other skins --
@IncludeSnap=#@#Snap\Snap.inc

;------------------------
;-------MEASURES---------
;------------------------

;-- Used by Drives.lua to find the drive letters --
[measureDriveType]
Measure=FreeDiskSpace
Drive=C:
Type=1
IgnoreRemovable=0
UpdateDivider=-1

;-- Names of the physical disks, e.g. "3 C: E:" = Windows disk 3 with the drives C: and E: --

[diskName]
Category=PhysicalDisk
Counter=% Idle Time

[measureDisk1]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=1

[measureDisk2]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=2

[measureDisk3]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=3

[measureDisk4]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=4

[measureDisk5]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=5

[measureDisk6]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=6

[measureDisk7]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=7

[measureDisk8]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=8

[measureDisk9]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=9

[measureDisk10]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=10

[measureDisk11]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=11

[measureDisk12]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=diskName
Index=12

;Has to be the last measure, so that it sees the current values
[measureDrives]
Measure=Script
ScriptFile=#CURRENTPATH#Drives.lua

;------------------------
;---------DRIVES---------
;------------------------
;Drives.lua lights up the area of a busy drive (Drive<n>) and writes its tooltip, a double click on it opens the drive.

;-- Info button: shows or hides the details window next to this skin --
@IncludeButton=#@#Details\Button.inc

;-- Place 1 --

[Drive1]
Meter=Shape
MeterStyle=styleArea
Group=Drive1
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(1)"]
X=0
Y=0

[Drive1RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive1

[Drive1Ring]
Meter=Roundline
MeasureName=measureDrive1Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive1

[Drive1ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive1

[Drive1Activity]
Meter=Roundline
MeasureName=measureDrive1Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive1

[Drive1Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive1

[Drive1Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive1

[Drive1Label]
Meter=String
MeasureName=measureDrive1Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive1

[Drive1Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive1

[Drive1Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive1

[Drive1State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive1

;-- Place 2 --

[Drive2]
Meter=Shape
MeterStyle=styleArea
Group=Drive2
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(2)"]
X=0
Y=0

[Drive2RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive2

[Drive2Ring]
Meter=Roundline
MeasureName=measureDrive2Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive2

[Drive2ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive2

[Drive2Activity]
Meter=Roundline
MeasureName=measureDrive2Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive2

[Drive2Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive2

[Drive2Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive2

[Drive2Label]
Meter=String
MeasureName=measureDrive2Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive2

[Drive2Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive2

[Drive2Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive2

[Drive2State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive2

;-- Place 3 --

[Drive3]
Meter=Shape
MeterStyle=styleArea
Group=Drive3
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(3)"]
X=0
Y=0

[Drive3RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive3

[Drive3Ring]
Meter=Roundline
MeasureName=measureDrive3Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive3

[Drive3ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive3

[Drive3Activity]
Meter=Roundline
MeasureName=measureDrive3Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive3

[Drive3Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive3

[Drive3Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive3

[Drive3Label]
Meter=String
MeasureName=measureDrive3Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive3

[Drive3Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive3

[Drive3Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive3

[Drive3State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive3

;-- Place 4 --

[Drive4]
Meter=Shape
MeterStyle=styleArea
Group=Drive4
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(4)"]
X=0
Y=0

[Drive4RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive4

[Drive4Ring]
Meter=Roundline
MeasureName=measureDrive4Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive4

[Drive4ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive4

[Drive4Activity]
Meter=Roundline
MeasureName=measureDrive4Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive4

[Drive4Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive4

[Drive4Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive4

[Drive4Label]
Meter=String
MeasureName=measureDrive4Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive4

[Drive4Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive4

[Drive4Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive4

[Drive4State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive4

;-- Place 5 --

[Drive5]
Meter=Shape
MeterStyle=styleArea
Group=Drive5
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(5)"]
X=0
Y=0

[Drive5RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive5

[Drive5Ring]
Meter=Roundline
MeasureName=measureDrive5Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive5

[Drive5ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive5

[Drive5Activity]
Meter=Roundline
MeasureName=measureDrive5Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive5

[Drive5Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive5

[Drive5Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive5

[Drive5Label]
Meter=String
MeasureName=measureDrive5Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive5

[Drive5Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive5

[Drive5Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive5

[Drive5State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive5

;-- Place 6 --

[Drive6]
Meter=Shape
MeterStyle=styleArea
Group=Drive6
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(6)"]
X=0
Y=0

[Drive6RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive6

[Drive6Ring]
Meter=Roundline
MeasureName=measureDrive6Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive6

[Drive6ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive6

[Drive6Activity]
Meter=Roundline
MeasureName=measureDrive6Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive6

[Drive6Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive6

[Drive6Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive6

[Drive6Label]
Meter=String
MeasureName=measureDrive6Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive6

[Drive6Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive6

[Drive6Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive6

[Drive6State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive6

;-- Place 7 --

[Drive7]
Meter=Shape
MeterStyle=styleArea
Group=Drive7
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(7)"]
X=0
Y=0

[Drive7RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive7

[Drive7Ring]
Meter=Roundline
MeasureName=measureDrive7Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive7

[Drive7ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive7

[Drive7Activity]
Meter=Roundline
MeasureName=measureDrive7Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive7

[Drive7Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive7

[Drive7Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive7

[Drive7Label]
Meter=String
MeasureName=measureDrive7Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive7

[Drive7Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive7

[Drive7Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive7

[Drive7State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive7

;-- Place 8 --

[Drive8]
Meter=Shape
MeterStyle=styleArea
Group=Drive8
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(8)"]
X=0
Y=0

[Drive8RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive8

[Drive8Ring]
Meter=Roundline
MeasureName=measureDrive8Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive8

[Drive8ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive8

[Drive8Activity]
Meter=Roundline
MeasureName=measureDrive8Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive8

[Drive8Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive8

[Drive8Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive8

[Drive8Label]
Meter=String
MeasureName=measureDrive8Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive8

[Drive8Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive8

[Drive8Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive8

[Drive8State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive8

;-- Place 9 --

[Drive9]
Meter=Shape
MeterStyle=styleArea
Group=Drive9
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(9)"]
X=0
Y=0

[Drive9RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive9

[Drive9Ring]
Meter=Roundline
MeasureName=measureDrive9Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive9

[Drive9ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive9

[Drive9Activity]
Meter=Roundline
MeasureName=measureDrive9Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive9

[Drive9Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive9

[Drive9Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive9

[Drive9Label]
Meter=String
MeasureName=measureDrive9Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive9

[Drive9Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive9

[Drive9Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive9

[Drive9State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive9

;-- Place 10 --

[Drive10]
Meter=Shape
MeterStyle=styleArea
Group=Drive10
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(10)"]
X=0
Y=0

[Drive10RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive10

[Drive10Ring]
Meter=Roundline
MeasureName=measureDrive10Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive10

[Drive10ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive10

[Drive10Activity]
Meter=Roundline
MeasureName=measureDrive10Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive10

[Drive10Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive10

[Drive10Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive10

[Drive10Label]
Meter=String
MeasureName=measureDrive10Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive10

[Drive10Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive10

[Drive10Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive10

[Drive10State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive10

;-- Place 11 --

[Drive11]
Meter=Shape
MeterStyle=styleArea
Group=Drive11
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(11)"]
X=0
Y=0

[Drive11RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive11

[Drive11Ring]
Meter=Roundline
MeasureName=measureDrive11Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive11

[Drive11ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive11

[Drive11Activity]
Meter=Roundline
MeasureName=measureDrive11Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive11

[Drive11Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive11

[Drive11Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive11

[Drive11Label]
Meter=String
MeasureName=measureDrive11Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive11

[Drive11Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive11

[Drive11Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive11

[Drive11State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive11

;-- Place 12 --

[Drive12]
Meter=Shape
MeterStyle=styleArea
Group=Drive12
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(12)"]
X=0
Y=0

[Drive12RingBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleUsedBack
Group=Drive12

[Drive12Ring]
Meter=Roundline
MeasureName=measureDrive12Used
MeterStyle=styleRing | styleDrive | styleUsed
Group=Drive12

[Drive12ActivityBack]
Meter=Roundline
MeterStyle=styleRing | styleDrive | styleActivityBack
Group=Drive12

[Drive12Activity]
Meter=Roundline
MeasureName=measureDrive12Graph
MeterStyle=styleRing | styleDrive | styleActivity
Group=Drive12

[Drive12Letter]
Meter=String
MeterStyle=styleText | styleDrive | styleLetter
Group=Drive12

[Drive12Percent]
Meter=String
MeterStyle=styleText | styleDrive | stylePercent
Group=Drive12

[Drive12Label]
Meter=String
MeasureName=measureDrive12Used
MeterStyle=styleText | styleDrive | styleName
Group=Drive12

[Drive12Temp]
Meter=String
MeterStyle=styleText | styleDrive | styleTemp
Group=Drive12

[Drive12Free]
Meter=String
MeterStyle=styleText | styleDrive | styleFree
Group=Drive12

[Drive12State]
Meter=String
MeterStyle=styleText | styleDrive | styleState
Group=Drive12
