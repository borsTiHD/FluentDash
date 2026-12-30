[Variables]

;Most options (background, update rate, distances, limits, ...) can also be changed in the settings window: right-click a skin and
;choose "FrostDash settings". It saves them in UserSettings.inc, which replaces the values of this file (see the last line).

;-- BACKGROUND --

;Look of the background of all skins. Refresh all skins after changing it (tray icon > Refresh all).
;  Acrylic     = blurred desktop
;  Tinted      = blurred desktop, darkened with BackgroundColor (easier to read on a bright desktop)
;  Clear       = the desktop without blur, darkened with BackgroundColor
;  Solid       = only BackgroundColor
;  Gradient    = from BackgroundColor to BackgroundColor2
;  Outline     = only a thin line around the skin
;  None        = no background at all
;Every name is a file in @Resources\Background\Styles, a copy with a new name is a style of your own.
BackgroundStyle=Acrylic

;Details windows open in front of other programs, so Clear, Outline and None are hard to read there.
;Choose another style for them if you use one of these, e.g. Solid.
DetailsBackgroundStyle=#BackgroundStyle#

;Colors of the styles. The text is white, so they should be dark.
BackgroundColor=24,24,30
BackgroundColor2=62,48,92

;Corners and border of all skins and details windows.
;  Round       = round corners, Windows draws a thin line and a shadow on all sides (Windows 11)
;  Soft        = like Round with a smaller shadow
;  Small       = slightly round corners with a smaller shadow
;  Square      = square corners, with a line and a shadow on the sides in BackgroundBorder
BackgroundCorners=Round
;Only for Square: All, None or some of the sides, e.g. Left | Right. The line is one pixel outside of the skin.
;Without BackgroundLineColor the line and its shadow come from Windows, which does not draw Bottom alone and nothing for Clear.
BackgroundBorder=All
;0 hides the line, the shadow of round corners stays.
BackgroundLine=1
;Color like 0,150,136, empty = color of Windows. Square corners have no shadow with a color, because the skin draws the line itself.
BackgroundLineColor=

;-- GRAPHS --

;Look of all graphs: the ones in the skins, behind the values (CPU cores, GPU) and in the details windows.
;  Area        = curves with a filled area and a point at the current value
;  Line        = only the glowing curves
;  Bars        = columns, a second value is a curve
;  Classic     = thin lines with every single value
GraphStyle=Area

;Colors of the first and the second value of a graph. High values turn to the High colors, use the same color to turn that off.
;The labels of the graphs and the activity of the drives (read, write) use them, too.
GraphColor1=45,224,200
GraphColor1High=70,210,245
GraphColor2=166,132,255
GraphColor2High=196,90,255

;-- FONTS --

;Can be chosen in the settings window. Bahnschrift is part of Windows 10 and 11, Segoe UI Variable Display of Windows 11.
;Inter, Inter Display and Figtree are in @Resources\Fonts, files there are loaded without installing them.
;Any other installed font works as well.
Font=Bahnschrift
;Move all texts down, in pixels per point of the font size, because Bahnschrift sits too high. Set both to 0 for another font.
;FontShift is for texts that are aligned at their top (titles), FontShiftCenter for vertically centered ones.
FontShift=0.215
FontShiftCenter=0.08

fontSize=12
fontSizeSmaller=10

;-- COLORS --

amber500=255,193,7
amber900=255,111,0

blue500=86,119,252
blue900=42,54,177

bluegrey500=96,125,139
bluegrey900=38,50,56

brown500=121,85,72
brown900=62,39,35

cyan500=0,188,212
cyan900=0,96,100

deeporange500=255,87,34
deeporange900=191,54,12

deeppurple500=103,58,183
deeppurple900=49,27,146

green500Alpha=37,155,36,100
green500=37,155,36
green900=13,83,2

grey50BrightAlpha=255,255,255,100
grey50DarkAlpha=255,255,255,30
grey50=250,250,250
grey200=238,238,238
grey300=190,190,190
grey500=96,125,139
grey900Alpha=33,33,33,100
grey900=33,33,33,200

indigo500=63,81,181
indigo900=26,35,126

lightblue500=3,169,244
lightblue800=2,119,189
lightblue900=1,87,155

lightgreen500=139,195,74
lightgreen900=51,105,30

lime500=205,220,57
lime900=130,119,23

orange500=255,152,0
orange900=230,81,0

pink500=233,30,99
pink900=136,14,79

purple500=156,39,176
purple900=74,20,140

red500=229,28,35
red900=176,18,10

teal500=0,150,136
teal900=0,77,64

yellow500=255,235,59
yellow800=249,168,37
yellow900=245,127,23

;-- USER OPTIONS --

;Update rate of all skins in milliseconds, do not go below 1000.
;UpdateDivider/UpdateRate in the skins count these updates (UpdateDivider=5 -> every 10 seconds).
SkinUpdate=2000

;Distance in pixels between the skins and to the edges of the screen when a skin is moved.
;The settings window turns the snapping on or off.
SnapGap=16

textColor=255,255,255
textColorDark=#grey50BrightAlpha#
barBGColor=#grey50DarkAlpha#
highlightColor=#grey50BrightAlpha#
dataColor=#lightgreen900#
bgColor=#grey900#
circleColor=#grey300#

;-- iOS SEMANTIC COLORS (Monterey Style) --
;Threshold colors for the round load rings: <75% green, 75-90% yellow, >=90% red.
GreenColor=2dd255
YellowColor=ffc70a
RedColor=eb5546
YellowStarts=75
RedStarts=90

;-- CPU temperature in degrees at which the text turns yellow or red --
CPUTempYellowStarts=80
CPUTempRedStarts=95

;-- Highest power of the CPU in watts = top of the power graph in the details window (i7-13700K: 253) --
CPU-PowerLimit=253

;-- GPU temperatures: GPU core / hot spot and VRAM (these two may get hotter) --
GPUTempYellowStarts=80
GPUTempRedStarts=88
GPUHotTempYellowStarts=95
GPUHotTempRedStarts=105

;-- Load ring default colors (set dynamically by IfConditions) --
GPUloadColor=#GreenColor#
VRAMColor=#GreenColor#
FanSpeedColor=#GreenColor#
GPUTempColor=#textColor#
GPUHotSpotTempColor=#textColor#
GPUVRAMTempColor=#textColor#
RAMColor=#GreenColor#
CommitColor=#GreenColor#
PageFileColor=#GreenColor#

;-- Network Adapter --
NetworkAdapterNumber=Best

;-- Ping target for the connection quality --
PingTarget=1.1.1.1

;-- FRITZ!Box as router: 1 = show live data of the whole internet connection, 0 = this PC only --
;The speed of the connection is read from the FRITZ!Box and does not have to be set.
FritzBox=1


;------------------------
;------ SSDdash ---------
;------------------------

;-- Drives to show --
;Empty = all fixed drives, a new drive appears by itself. Or choose drives and their order, e.g. CEDG
;(this way network drives and USB sticks can be shown, too).
DriveLetters=

;-- Used space in percent at which the bar turns yellow or red --
DriveYellowStarts=80
DriveRedStarts=90

;-- Drive temperatures. If LibreHardwareMonitor knows the limit of a drive, it is used instead. --
SSDTempYellowStarts=60
SSDTempRedStarts=70
HDDTempYellowStarts=45
HDDTempRedStarts=55

;------------------------
;----- COOLINGdash ------
;------------------------
;The limits of CPU, GPU and drives are the ones of the other skins.

;-- RAM modules, mainboard (chipset, voltage regulators, PCIe slot) and the two "System" sensors of the mainboard --
RAMTempYellowStarts=55
RAMTempRedStarts=70
BoardTempYellowStarts=75
BoardTempRedStarts=90
SystemTempYellowStarts=45
SystemTempRedStarts=55

;-- Names of the mainboard sensors in the order of LibreHardwareMonitor, "-" hides a sensor --
;LibreHardwareMonitor only numbers the sensors of the Z790 AORUS ELITE AX. These are its names for the sister boards with the
;same chip (e.g. Z790 GAMING X AX). The third temperature is the CPU, which is already shown.
BoardTempNames=System 1|Chipset|-|PCIe slot|VRM|System 2
BoardFanNames=CPU Fan|SYS Fan|SYS Fan 2|SYS Fan 3|Pump|CPU OPT Fan

;-- Fan speed in rpm at which the bar is full (GPU fans show their real percentage) --
FanMaxSpeed=2000
PumpMaxSpeed=3000
RadiatorMaxSpeed=2400

;-- Corsair water cooler: folder of the sensor log of iCUE and the beginning of the name of the cooler in it --
;Only iCUE can read the cooler, so logging has to be started in the settings of iCUE (sensors: coolant and fans of the cooler).
;The skin takes the newest log. Without a folder or a running log it leaves these values out.
iCUELogFolder=D:\Stuff\iCUE
iCUEDevice=H150i
CoolantTempYellowStarts=45
CoolantTempRedStarts=55

;------------------------
;----- BATTERYdash ------
;------------------------

;-- Charge in percent at which the ring turns yellow or red --
BatteryYellowStarts=30
BatteryRedStarts=15

;-- Ask the devices every n skin updates (30 = once a minute). The context menu of the skin asks them at once. --
BatteryCheckRate=30

;------------------------
;---- SENSOR SOURCE -----
;------------------------

;Where CPUdash, GPUdash, SSDdash, COOLINGdash and RAMdash (temperature only) read their sensors from:
;  LibreHardwareMonitor = LibreHardwareMonitor, no plugin needed
;                         (web server has to run: Options > Remote Web Server > Run, port 8085)
;  HWiNFO               = HWiNFO with shared memory support + HWiNFO plugin
;Refresh the skins after changing it.
SensorSource=LibreHardwareMonitor

; Physischer VRAM der GPU in MB (RTX 4080 = 16 GiB, aus HardwareInformation.qwMemorySize = 16376 MB)
GPU0-VRAMMemoryTotal=16376
; Power limit of the GPU in watts (nvidia-smi --query-gpu=power.limit --format=csv)
GPU0-PowerLimit=320

;------------------------
;- LibreHardwareMonitor -
;------------------------

;Sensor IDs: http://localhost:8085/data.json ("SensorId")

;Read the sensors of RAMdash and SSDdash every n skin updates, they change slowly. The other skins read theirs at every update.
LHM-CheckRate=5

; The CPU needs no IDs, CPUdash finds its sensors by their name

; The mainboard shows twice the speed of the pump (Corsair H150i, compared with iCUE). 1 = show the value as it is
PumpRpmFactor=0.5

; Motherboard
LHM-MOBO-PUMP-Fan=/lpc/it8689e/0/fan/4
LHM-MOBO-SYS1-Fan=/lpc/it8689e/0/fan/1

; RAM modules (the number is the slot)
LHM-DIMM1-Temp=/memory/dimm/1/temperature/0
LHM-DIMM2-Temp=/memory/dimm/3/temperature/0

; GPU 1
LHM-GPU0-Usage=/gpu-nvidia/0/load/0
LHM-GPU0-Temp=/gpu-nvidia/0/temperature/0
; "D3D Dedicated Memory Used" (MB)
LHM-GPU0-VRAMUsage=/gpu-nvidia/0/smalldata/3
LHM-GPU0-VRAMClock=/gpu-nvidia/0/clock/4
LHM-GPU0-Fan0=/gpu-nvidia/0/control/1
LHM-GPU0-Power=/gpu-nvidia/0/power/0
LHM-GPU0-CoreClock=/gpu-nvidia/0/clock/0
LHM-GPU0-HotSpotTemp=/gpu-nvidia/0/temperature/2
LHM-GPU0-VRAMTemp=/gpu-nvidia/0/temperature/3
LHM-GPU0-3D=/gpu-nvidia/0/load/7
LHM-GPU0-Video=/gpu-nvidia/0/load/2
LHM-GPU0-MemCtrl=/gpu-nvidia/0/load/1
LHM-GPU0-Fan0RPM=/gpu-nvidia/0/fan/1
LHM-GPU0-Voltage=/gpu-nvidia/0/voltage/0

; Drives need no IDs, SSDdash finds them by itself

;------------------------
;------- HWiNFO ---------
;------------------------

; CPU - Power Usage
HWiNFO-CPU-SensorId-Power=0xf0002a00
HWiNFO-CPU-SensorInstance=0x0
HWiNFO-CPU-PowerUsage=0x5000000

; CPU - Clock (the load comes from Windows)
HWiNFO-CPU-SensorId=0xf0000300
;Without the last two digits, they are the number of the core (00, 01, ...)
HWiNFO-CPU-CoreClock=0x60000

; CPU - DTS / Temp
HWiNFO-CPU-SensorId-DTS=0xf0000400
HWiNFO-CPU-CoreTemp=0x10000

; Motherboard
HWiNFO-MOBO-SensorId=0xf0008689
HWiNFO-MOBO-SensorInstance=0x0
HWiNFO-MOBO-PUMP-Fan=0x3000004
HWiNFO-MOBO-SYS1-Fan=0x3000001

; GPU 1
HWiNFO-GPU0-SensorId=0xe0002000
HWiNFO-GPU0-SensorInstance=0x14
HWiNFO-GPU0-Usage=0x7000000
; HWiNFO-GPU0-TotalGPUPower=0x80000fa
HWiNFO-GPU0-Temp=0x1000000
; 0x80000fd = "GPU D3D Memory Dedicated" (MB) - belegter dedizierter VRAM (CurrentValue)
HWiNFO-GPU0-VRAMUsage=0x80000fd
HWiNFO-GPU0-VRAMClock=0x6000004
HWiNFO-GPU0-Fan0=0x8000000
HWiNFO-GPU0-Fan1=0x8000001
HWiNFO-GPU0-Power=0x5000000
HWiNFO-GPU0-CoreClock=0x6000000
HWiNFO-GPU0-Voltage=0x2000000

; C: SSD970 1TB NVMe
HWiNFO-SSD970-1TB-Letters=CE
HWiNFO-SSD970-1TB-SensorId=0xf0000100
HWiNFO-SSD970-1TB-SensorInstance=0x3
HWiNFO-SSD970-1TB-Life=0x7000000
HWiNFO-SSD970-1TB-Temp=0x1000000
HWiNFO-SSD970-1TB-Warning=0x8000001
HWiNFO-SSD970-1TB-Failure=0x8000000

; D: ST4000VN008 4TB
HWiNFO-ST4000-4TB-Letters=D
HWiNFO-ST4000-4TB-SensorId=0xf0000100
HWiNFO-ST4000-4TB-SensorInstance=0x0
HWiNFO-ST4000-4TB-Temp=0x1000000
HWiNFO-ST4000-4TB-Warning=0x8000001
HWiNFO-ST4000-4TB-Failure=0x8000000

; F: SSD860 1TB
HWiNFO-SSD860-1TB-Letters=F
HWiNFO-SSD860-1TB-SensorId=0xf0000100
HWiNFO-SSD860-1TB-SensorInstance=0x1
HWiNFO-SSD860-1TB-Life=0x7000000
HWiNFO-SSD860-1TB-Temp=0x1000001
HWiNFO-SSD860-1TB-Warning=0x8000001
HWiNFO-SSD860-1TB-Failure=0x8000000

; G: SSD990 2 TB
HWiNFO-SSD990-2TB-Letters=G
HWiNFO-SSD990-2TB-SensorId=0xf0000100
HWiNFO-SSD990-2TB-SensorInstance=0x2
HWiNFO-SSD990-2TB-Life=0x7000000
HWiNFO-SSD990-2TB-Temp=0x1000000
HWiNFO-SSD990-2TB-Warning=0x8000001
HWiNFO-SSD990-2TB-Failure=0x8000000

; H: SSD950 500 GB
HWiNFO-SSD950-500GB-Letters=H
HWiNFO-SSD950-500GB-SensorId=0xf0000100
HWiNFO-SSD950-500GB-SensorInstance=0x4
HWiNFO-SSD950-500GB-Life=0x7000000
HWiNFO-SSD950-500GB-Temp=0x1000000
HWiNFO-SSD950-500GB-Warning=0x8000001
HWiNFO-SSD950-500GB-Failure=0x8000000

;-- NOTES --

;Height of NOTESdash without zoom
NotesHeight=256

;-- WEATHER --

;The place is chosen in the skin (click its name) and saved in UserSettings.inc.
;C = Celsius and km/h, F = Fahrenheit and mph
WeatherUnit=C
;Language of the names of the places: en, de, fr, es, it, pt, ru, tr, hi
WeatherPlaceLanguage=de

;Everything the user has set in the settings window or in a skin. Has to stay the last line.
@IncludeUser=#ROOTCONFIGPATH#UserSettings.inc
