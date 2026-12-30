;Tiles of the cores in CPUdash. CPUdash.lua sets position, width, name and color and hides the places without a core.
;Only the first 16 places can be large tiles, those have a clock and a temperature.

[styleCoreGraph]
SolidColor=#barBGColor#
PrimaryColor=#GreenColor#48
W=77
H=15

[styleCoreText]
FontFace=#Font#
FontColor=#textColor#
FontSize=9
TransformationMatrix=1;0;0;1;0;(9 * #FontShiftCenter#)
StringAlign=RightCenter
Antialias=1

[styleCoreName]
FontColor=255,255,255,160
FontSize=8
TransformationMatrix=1;0;0;1;0;(8 * #FontShiftCenter#)
StringAlign=LeftCenter

[styleCoreClock]
FontColor=255,255,255,160

;-- Place 1 --

[Core1Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore1
Group=Cores | Core1

[Core1Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core1

[Core1Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore1
Text=%1%
Group=Cores | Core1

[Core1Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core1

[Core1Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core1

;-- Place 2 --

[Core2Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore2
Group=Cores | Core2

[Core2Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core2

[Core2Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore2
Text=%1%
Group=Cores | Core2

[Core2Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core2

[Core2Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core2

;-- Place 3 --

[Core3Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore3
Group=Cores | Core3

[Core3Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core3

[Core3Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore3
Text=%1%
Group=Cores | Core3

[Core3Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core3

[Core3Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core3

;-- Place 4 --

[Core4Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore4
Group=Cores | Core4

[Core4Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core4

[Core4Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore4
Text=%1%
Group=Cores | Core4

[Core4Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core4

[Core4Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core4

;-- Place 5 --

[Core5Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore5
Group=Cores | Core5

[Core5Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core5

[Core5Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore5
Text=%1%
Group=Cores | Core5

[Core5Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core5

[Core5Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core5

;-- Place 6 --

[Core6Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore6
Group=Cores | Core6

[Core6Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core6

[Core6Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore6
Text=%1%
Group=Cores | Core6

[Core6Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core6

[Core6Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core6

;-- Place 7 --

[Core7Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore7
Group=Cores | Core7

[Core7Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core7

[Core7Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore7
Text=%1%
Group=Cores | Core7

[Core7Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core7

[Core7Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core7

;-- Place 8 --

[Core8Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore8
Group=Cores | Core8

[Core8Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core8

[Core8Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore8
Text=%1%
Group=Cores | Core8

[Core8Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core8

[Core8Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core8

;-- Place 9 --

[Core9Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore9
Group=Cores | Core9

[Core9Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core9

[Core9Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore9
Text=%1%
Group=Cores | Core9

[Core9Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core9

[Core9Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core9

;-- Place 10 --

[Core10Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore10
Group=Cores | Core10

[Core10Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core10

[Core10Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore10
Text=%1%
Group=Cores | Core10

[Core10Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core10

[Core10Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core10

;-- Place 11 --

[Core11Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore11
Group=Cores | Core11

[Core11Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core11

[Core11Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore11
Text=%1%
Group=Cores | Core11

[Core11Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core11

[Core11Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core11

;-- Place 12 --

[Core12Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore12
Group=Cores | Core12

[Core12Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core12

[Core12Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore12
Text=%1%
Group=Cores | Core12

[Core12Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core12

[Core12Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core12

;-- Place 13 --

[Core13Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore13
Group=Cores | Core13

[Core13Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core13

[Core13Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore13
Text=%1%
Group=Cores | Core13

[Core13Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core13

[Core13Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core13

;-- Place 14 --

[Core14Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore14
Group=Cores | Core14

[Core14Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core14

[Core14Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore14
Text=%1%
Group=Cores | Core14

[Core14Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core14

[Core14Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core14

;-- Place 15 --

[Core15Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore15
Group=Cores | Core15

[Core15Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core15

[Core15Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore15
Text=%1%
Group=Cores | Core15

[Core15Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core15

[Core15Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core15

;-- Place 16 --

[Core16Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore16
Group=Cores | Core16

[Core16Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core16

[Core16Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore16
Text=%1%
Group=Cores | Core16

[Core16Clock]
Meter=String
MeterStyle=styleCoreText | styleCoreClock
Group=Cores | Core16

[Core16Temp]
Meter=String
MeterStyle=styleCoreText
Group=Cores | Core16

;-- Place 17 --

[Core17Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore17
Group=Cores | Core17

[Core17Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core17

[Core17Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore17
Text=%1%
Group=Cores | Core17

;-- Place 18 --

[Core18Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore18
Group=Cores | Core18

[Core18Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core18

[Core18Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore18
Text=%1%
Group=Cores | Core18

;-- Place 19 --

[Core19Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore19
Group=Cores | Core19

[Core19Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core19

[Core19Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore19
Text=%1%
Group=Cores | Core19

;-- Place 20 --

[Core20Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore20
Group=Cores | Core20

[Core20Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core20

[Core20Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore20
Text=%1%
Group=Cores | Core20

;-- Place 21 --

[Core21Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore21
Group=Cores | Core21

[Core21Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core21

[Core21Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore21
Text=%1%
Group=Cores | Core21

;-- Place 22 --

[Core22Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore22
Group=Cores | Core22

[Core22Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core22

[Core22Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore22
Text=%1%
Group=Cores | Core22

;-- Place 23 --

[Core23Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore23
Group=Cores | Core23

[Core23Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core23

[Core23Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore23
Text=%1%
Group=Cores | Core23

;-- Place 24 --

[Core24Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore24
Group=Cores | Core24

[Core24Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core24

[Core24Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore24
Text=%1%
Group=Cores | Core24

;-- Place 25 --

[Core25Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore25
Group=Cores | Core25

[Core25Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core25

[Core25Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore25
Text=%1%
Group=Cores | Core25

;-- Place 26 --

[Core26Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore26
Group=Cores | Core26

[Core26Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core26

[Core26Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore26
Text=%1%
Group=Cores | Core26

;-- Place 27 --

[Core27Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore27
Group=Cores | Core27

[Core27Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core27

[Core27Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore27
Text=%1%
Group=Cores | Core27

;-- Place 28 --

[Core28Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore28
Group=Cores | Core28

[Core28Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core28

[Core28Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore28
Text=%1%
Group=Cores | Core28

;-- Place 29 --

[Core29Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore29
Group=Cores | Core29

[Core29Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core29

[Core29Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore29
Text=%1%
Group=Cores | Core29

;-- Place 30 --

[Core30Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore30
Group=Cores | Core30

[Core30Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core30

[Core30Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore30
Text=%1%
Group=Cores | Core30

;-- Place 31 --

[Core31Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore31
Group=Cores | Core31

[Core31Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core31

[Core31Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore31
Text=%1%
Group=Cores | Core31

;-- Place 32 --

[Core32Graph]
Meter=Histogram
MeterStyle=styleCoreGraph
MeasureName=measureCore32
Group=Cores | Core32

[Core32Name]
Meter=String
MeterStyle=styleCoreText | styleCoreName
Group=Cores | Core32

[Core32Load]
Meter=String
MeterStyle=styleCoreText
MeasureName=measureCore32
Text=%1%
Group=Cores | Core32
