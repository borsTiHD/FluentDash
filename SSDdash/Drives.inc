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
;-- Temperature and life (HWiNFO or LibreHardwareMonitor, see SensorSource in Variables.inc) --
;Everything else comes from Windows.
@IncludeSensors=#@#Sensors\#SensorSource#\Drives.inc

[Background]
;This is only used to get the same border width around the entire widget, it does not have any other visual purpose except this.
;Drives.lua sets the size, also the position of the drives. Hidden drives stay in the corner, otherwise they would enlarge the window.
Meter=Image
SolidColor=0,0,0,1
W=(Ceil((40 + #Columns# * #DriveWidth# + (#Columns# - 1) * #DriveGap#) * #SkinZoom#))
H=(Ceil(93 * #SkinZoom#))

;------------------------
;--------PLUGINS---------
;------------------------

[FrostedGlass]
Measure=Plugin
Plugin=FrostedGlass
Type=Acrylic
Corner=Round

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

[measureDisk1]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=1

[measureDisk2]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=2

[measureDisk3]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=3

[measureDisk4]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=4

[measureDisk5]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=5

[measureDisk6]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=6

[measureDisk7]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=7

[measureDisk8]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=8

[measureDisk9]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=9

[measureDisk10]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=10

[measureDisk11]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=11

[measureDisk12]
Measure=Plugin
Plugin=UsageMonitor
Category=PhysicalDisk
Counter=% Idle Time
Index=12

;-- One set per place. Drives.lua fills in the drive letter and enables them. --
;Read, write and activity are measured per drive letter, also if two letters are on the same disk.

;-- Place 1 --

[measureDrive1Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive1Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive1Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive1Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive1Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

;Idle, read and write are all 0 as long as there is no data yet
[measureDrive1Active]
Measure=Calc
Formula=((measureDrive1Idle + measureDrive1Read + measureDrive1Write) = 0 ? 0 : Clamp(100 - measureDrive1Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

;Square root scale (1 % -> 10, 25 % -> 50, 100 % -> 100), otherwise the usual few percent would be invisible
[measureDrive1Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive1Active))
MinValue=0
MaxValue=100
Disabled=1

;-- Place 2 --

[measureDrive2Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive2Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive2Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive2Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive2Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

[measureDrive2Active]
Measure=Calc
Formula=((measureDrive2Idle + measureDrive2Read + measureDrive2Write) = 0 ? 0 : Clamp(100 - measureDrive2Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

[measureDrive2Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive2Active))
MinValue=0
MaxValue=100
Disabled=1

;-- Place 3 --

[measureDrive3Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive3Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive3Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive3Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive3Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

[measureDrive3Active]
Measure=Calc
Formula=((measureDrive3Idle + measureDrive3Read + measureDrive3Write) = 0 ? 0 : Clamp(100 - measureDrive3Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

[measureDrive3Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive3Active))
MinValue=0
MaxValue=100
Disabled=1

;-- Place 4 --

[measureDrive4Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive4Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive4Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive4Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive4Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

[measureDrive4Active]
Measure=Calc
Formula=((measureDrive4Idle + measureDrive4Read + measureDrive4Write) = 0 ? 0 : Clamp(100 - measureDrive4Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

[measureDrive4Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive4Active))
MinValue=0
MaxValue=100
Disabled=1

;-- Place 5 --

[measureDrive5Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive5Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive5Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive5Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive5Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

[measureDrive5Active]
Measure=Calc
Formula=((measureDrive5Idle + measureDrive5Read + measureDrive5Write) = 0 ? 0 : Clamp(100 - measureDrive5Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

[measureDrive5Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive5Active))
MinValue=0
MaxValue=100
Disabled=1

;-- Place 6 --

[measureDrive6Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive6Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive6Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive6Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive6Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

[measureDrive6Active]
Measure=Calc
Formula=((measureDrive6Idle + measureDrive6Read + measureDrive6Write) = 0 ? 0 : Clamp(100 - measureDrive6Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

[measureDrive6Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive6Active))
MinValue=0
MaxValue=100
Disabled=1

;-- Place 7 --

[measureDrive7Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive7Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive7Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive7Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive7Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

[measureDrive7Active]
Measure=Calc
Formula=((measureDrive7Idle + measureDrive7Read + measureDrive7Write) = 0 ? 0 : Clamp(100 - measureDrive7Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

[measureDrive7Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive7Active))
MinValue=0
MaxValue=100
Disabled=1

;-- Place 8 --

[measureDrive8Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive8Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive8Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive8Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive8Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

[measureDrive8Active]
Measure=Calc
Formula=((measureDrive8Idle + measureDrive8Read + measureDrive8Write) = 0 ? 0 : Clamp(100 - measureDrive8Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

[measureDrive8Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive8Active))
MinValue=0
MaxValue=100
Disabled=1

;-- Place 9 --

[measureDrive9Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive9Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive9Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive9Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive9Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

[measureDrive9Active]
Measure=Calc
Formula=((measureDrive9Idle + measureDrive9Read + measureDrive9Write) = 0 ? 0 : Clamp(100 - measureDrive9Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

[measureDrive9Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive9Active))
MinValue=0
MaxValue=100
Disabled=1

;-- Place 10 --

[measureDrive10Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive10Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive10Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive10Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive10Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

[measureDrive10Active]
Measure=Calc
Formula=((measureDrive10Idle + measureDrive10Read + measureDrive10Write) = 0 ? 0 : Clamp(100 - measureDrive10Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

[measureDrive10Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive10Active))
MinValue=0
MaxValue=100
Disabled=1

;-- Place 11 --

[measureDrive11Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive11Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive11Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive11Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive11Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

[measureDrive11Active]
Measure=Calc
Formula=((measureDrive11Idle + measureDrive11Read + measureDrive11Write) = 0 ? 0 : Clamp(100 - measureDrive11Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

[measureDrive11Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive11Active))
MinValue=0
MaxValue=100
Disabled=1

;-- Place 12 --

[measureDrive12Used]
Measure=FreeDiskSpace
Drive=C:
InvertMeasure=1
Label=1
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive12Free]
Measure=FreeDiskSpace
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[measureDrive12Idle]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=% Idle Time
Name=C:
Disabled=1

[measureDrive12Read]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Read Bytes/sec
Name=C:
Disabled=1

[measureDrive12Write]
Measure=Plugin
Plugin=UsageMonitor
Category=LogicalDisk
Counter=Disk Write Bytes/sec
Name=C:
Disabled=1

[measureDrive12Active]
Measure=Calc
Formula=((measureDrive12Idle + measureDrive12Read + measureDrive12Write) = 0 ? 0 : Clamp(100 - measureDrive12Idle, 0, 100))
MinValue=0
MaxValue=100
Disabled=1

[measureDrive12Graph]
Measure=Calc
Formula=(10 * Sqrt(measureDrive12Active))
MinValue=0
MaxValue=100
Disabled=1

;Has to be the last measure, so that it sees the current values
[measureDrives]
Measure=Script
ScriptFile=#CURRENTPATH#Drives.lua

;------------------------
;---------DRIVES---------
;------------------------
;Drives.lua lights up the area of a busy drive. The meter Drive<n>Area shows the details as tooltip, a double click on it opens the drive.

;-- Info button: shows or hides the details window next to this skin --

[InfoButton]
Meter=Shape
Shape=Ellipse (9 * #SkinZoom#),(9 * #SkinZoom#),(6 * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 1 | Stroke Color #textColorDark#
X=(Round((29 + #Columns# * #DriveWidth# + (#Columns# - 1) * #DriveGap# - 9) * #SkinZoom#))
Y=(Round(2 * #SkinZoom#))
DynamicVariables=1
ToolTipText=Details
MouseOverAction=[!SetOption InfoText FontColor "#textColor#"][!UpdateMeter InfoText][!Redraw]
MouseLeaveAction=[!SetOption InfoText FontColor "#textColorDark#"][!UpdateMeter InfoText][!Redraw]
LeftMouseUpAction=[!CommandMeasure measureDrives "Details(true)"][!CommandMeasure measureDetails "D.toggle(#CURRENTCONFIGX#, #CURRENTCONFIGY#, #CURRENTCONFIGWIDTH#)" "#ROOTCONFIG#\SSDdash\Details"]

[InfoText]
Meter=String
MeterStyle=styleZoom
FontFace=#Font#
FontColor=#textColorDark#
FontSize=8
StringAlign=CenterCenter
Antialias=1
Text=i
X=(29 + #Columns# * #DriveWidth# + (#Columns# - 1) * #DriveGap#)
Y=11

;-- Place 1 --

[Drive1Area]
Meter=Shape
Group=Drive1
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(1)"]
X=0
Y=0

[Drive1]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive1
X=0
Y=0

[Drive1RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive1

[Drive1Ring]
Meter=Roundline
MeasureName=measureDrive1Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive1

[Drive1ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive1

[Drive1Activity]
Meter=Roundline
MeasureName=measureDrive1Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive1

[Drive1Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive1

[Drive1Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive1

[Drive1Label]
Meter=String
MeasureName=measureDrive1Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive1

[Drive1Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive1

[Drive1Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive1

[Drive1State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive1

;-- Place 2 --

[Drive2Area]
Meter=Shape
Group=Drive2
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(2)"]
X=0
Y=0

[Drive2]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive2
X=0
Y=0

[Drive2RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive2

[Drive2Ring]
Meter=Roundline
MeasureName=measureDrive2Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive2

[Drive2ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive2

[Drive2Activity]
Meter=Roundline
MeasureName=measureDrive2Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive2

[Drive2Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive2

[Drive2Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive2

[Drive2Label]
Meter=String
MeasureName=measureDrive2Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive2

[Drive2Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive2

[Drive2Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive2

[Drive2State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive2

;-- Place 3 --

[Drive3Area]
Meter=Shape
Group=Drive3
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(3)"]
X=0
Y=0

[Drive3]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive3
X=0
Y=0

[Drive3RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive3

[Drive3Ring]
Meter=Roundline
MeasureName=measureDrive3Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive3

[Drive3ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive3

[Drive3Activity]
Meter=Roundline
MeasureName=measureDrive3Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive3

[Drive3Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive3

[Drive3Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive3

[Drive3Label]
Meter=String
MeasureName=measureDrive3Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive3

[Drive3Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive3

[Drive3Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive3

[Drive3State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive3

;-- Place 4 --

[Drive4Area]
Meter=Shape
Group=Drive4
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(4)"]
X=0
Y=0

[Drive4]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive4
X=0
Y=0

[Drive4RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive4

[Drive4Ring]
Meter=Roundline
MeasureName=measureDrive4Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive4

[Drive4ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive4

[Drive4Activity]
Meter=Roundline
MeasureName=measureDrive4Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive4

[Drive4Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive4

[Drive4Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive4

[Drive4Label]
Meter=String
MeasureName=measureDrive4Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive4

[Drive4Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive4

[Drive4Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive4

[Drive4State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive4

;-- Place 5 --

[Drive5Area]
Meter=Shape
Group=Drive5
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(5)"]
X=0
Y=0

[Drive5]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive5
X=0
Y=0

[Drive5RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive5

[Drive5Ring]
Meter=Roundline
MeasureName=measureDrive5Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive5

[Drive5ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive5

[Drive5Activity]
Meter=Roundline
MeasureName=measureDrive5Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive5

[Drive5Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive5

[Drive5Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive5

[Drive5Label]
Meter=String
MeasureName=measureDrive5Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive5

[Drive5Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive5

[Drive5Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive5

[Drive5State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive5

;-- Place 6 --

[Drive6Area]
Meter=Shape
Group=Drive6
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(6)"]
X=0
Y=0

[Drive6]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive6
X=0
Y=0

[Drive6RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive6

[Drive6Ring]
Meter=Roundline
MeasureName=measureDrive6Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive6

[Drive6ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive6

[Drive6Activity]
Meter=Roundline
MeasureName=measureDrive6Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive6

[Drive6Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive6

[Drive6Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive6

[Drive6Label]
Meter=String
MeasureName=measureDrive6Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive6

[Drive6Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive6

[Drive6Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive6

[Drive6State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive6

;-- Place 7 --

[Drive7Area]
Meter=Shape
Group=Drive7
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(7)"]
X=0
Y=0

[Drive7]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive7
X=0
Y=0

[Drive7RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive7

[Drive7Ring]
Meter=Roundline
MeasureName=measureDrive7Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive7

[Drive7ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive7

[Drive7Activity]
Meter=Roundline
MeasureName=measureDrive7Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive7

[Drive7Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive7

[Drive7Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive7

[Drive7Label]
Meter=String
MeasureName=measureDrive7Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive7

[Drive7Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive7

[Drive7Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive7

[Drive7State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive7

;-- Place 8 --

[Drive8Area]
Meter=Shape
Group=Drive8
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(8)"]
X=0
Y=0

[Drive8]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive8
X=0
Y=0

[Drive8RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive8

[Drive8Ring]
Meter=Roundline
MeasureName=measureDrive8Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive8

[Drive8ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive8

[Drive8Activity]
Meter=Roundline
MeasureName=measureDrive8Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive8

[Drive8Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive8

[Drive8Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive8

[Drive8Label]
Meter=String
MeasureName=measureDrive8Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive8

[Drive8Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive8

[Drive8Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive8

[Drive8State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive8

;-- Place 9 --

[Drive9Area]
Meter=Shape
Group=Drive9
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(9)"]
X=0
Y=0

[Drive9]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive9
X=0
Y=0

[Drive9RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive9

[Drive9Ring]
Meter=Roundline
MeasureName=measureDrive9Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive9

[Drive9ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive9

[Drive9Activity]
Meter=Roundline
MeasureName=measureDrive9Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive9

[Drive9Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive9

[Drive9Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive9

[Drive9Label]
Meter=String
MeasureName=measureDrive9Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive9

[Drive9Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive9

[Drive9Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive9

[Drive9State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive9

;-- Place 10 --

[Drive10Area]
Meter=Shape
Group=Drive10
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(10)"]
X=0
Y=0

[Drive10]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive10
X=0
Y=0

[Drive10RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive10

[Drive10Ring]
Meter=Roundline
MeasureName=measureDrive10Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive10

[Drive10ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive10

[Drive10Activity]
Meter=Roundline
MeasureName=measureDrive10Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive10

[Drive10Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive10

[Drive10Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive10

[Drive10Label]
Meter=String
MeasureName=measureDrive10Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive10

[Drive10Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive10

[Drive10Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive10

[Drive10State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive10

;-- Place 11 --

[Drive11Area]
Meter=Shape
Group=Drive11
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(11)"]
X=0
Y=0

[Drive11]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive11
X=0
Y=0

[Drive11RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive11

[Drive11Ring]
Meter=Roundline
MeasureName=measureDrive11Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive11

[Drive11ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive11

[Drive11Activity]
Meter=Roundline
MeasureName=measureDrive11Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive11

[Drive11Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive11

[Drive11Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive11

[Drive11Label]
Meter=String
MeasureName=measureDrive11Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive11

[Drive11Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive11

[Drive11Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive11

[Drive11State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive11

;-- Place 12 --

[Drive12Area]
Meter=Shape
Group=Drive12
Hidden=1
Shape=Rectangle 0,0,(#DriveWidth# * #SkinZoom#),(#DriveHeight# * #SkinZoom#) | Fill Color 0,0,0,1 | StrokeWidth 0
LeftMouseDoubleClickAction=[!CommandMeasure measureDrives "Open(12)"]
X=0
Y=0

[Drive12]
Meter=Shape
MeterStyle=styleArea | styleZoom
Group=Drive12
X=0
Y=0

[Drive12RingBack]
Meter=Roundline
MeterStyle=styleRound | styleRingBack | styleZoom
Group=Drive12

[Drive12Ring]
Meter=Roundline
MeasureName=measureDrive12Used
MeterStyle=styleRound | styleRing | styleZoom
Group=Drive12

[Drive12ActivityBack]
Meter=Roundline
MeterStyle=styleRound | styleActivityBack | styleZoom
Group=Drive12

[Drive12Activity]
Meter=Roundline
MeasureName=measureDrive12Graph
MeterStyle=styleRound | styleActivity | styleZoom
Group=Drive12

[Drive12Letter]
Meter=String
MeterStyle=styleText | styleLetter | styleZoom
Group=Drive12

[Drive12Percent]
Meter=String
MeterStyle=styleText | stylePercent | styleZoom
Group=Drive12

[Drive12Label]
Meter=String
MeasureName=measureDrive12Used
MeterStyle=styleText | styleLabel | styleZoom
Group=Drive12

[Drive12Temp]
Meter=String
MeterStyle=styleText | styleTemp | styleZoom
Group=Drive12

[Drive12Free]
Meter=String
MeterStyle=styleText | styleFree | styleZoom
Group=Drive12

[Drive12State]
Meter=String
MeterStyle=styleText | styleState | styleZoom
Group=Drive12
