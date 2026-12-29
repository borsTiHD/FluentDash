;Space and activity of the drives, used by SSDdash (Drives.inc) and its details window.
;Plugin=UsageMonitor cannot be inherited, Rainmeter would look for a file UsageMonitor.dll that does not exist anymore.
;The scripts fill in the drive letter and enable the measures of the drives that exist.
;Read, write and activity are measured per drive letter, also if two letters are on the same disk.
;Active: idle, read and write are all 0 as long as there is no data yet.
;Graph: square root scale (1 % -> 10, 25 % -> 50, 100 % -> 100), otherwise the usual few percent would be invisible.

[driveSpace]
Drive=C:
IgnoreRemovable=0
UpdateDivider=5
Disabled=1

[driveCounter]
Category=LogicalDisk
Name=C:
Disabled=1

[drivePercent]
MinValue=0
MaxValue=100
Disabled=1

;-- Place 1 --

[measureDrive1Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive1Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive1Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive1Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive1Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive1Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive1Idle + measureDrive1Read + measureDrive1Write) = 0 ? 0 : Clamp(100 - measureDrive1Idle, 0, 100))

[measureDrive1Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive1Active))

;-- Place 2 --

[measureDrive2Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive2Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive2Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive2Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive2Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive2Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive2Idle + measureDrive2Read + measureDrive2Write) = 0 ? 0 : Clamp(100 - measureDrive2Idle, 0, 100))

[measureDrive2Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive2Active))

;-- Place 3 --

[measureDrive3Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive3Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive3Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive3Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive3Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive3Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive3Idle + measureDrive3Read + measureDrive3Write) = 0 ? 0 : Clamp(100 - measureDrive3Idle, 0, 100))

[measureDrive3Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive3Active))

;-- Place 4 --

[measureDrive4Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive4Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive4Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive4Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive4Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive4Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive4Idle + measureDrive4Read + measureDrive4Write) = 0 ? 0 : Clamp(100 - measureDrive4Idle, 0, 100))

[measureDrive4Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive4Active))

;-- Place 5 --

[measureDrive5Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive5Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive5Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive5Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive5Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive5Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive5Idle + measureDrive5Read + measureDrive5Write) = 0 ? 0 : Clamp(100 - measureDrive5Idle, 0, 100))

[measureDrive5Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive5Active))

;-- Place 6 --

[measureDrive6Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive6Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive6Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive6Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive6Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive6Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive6Idle + measureDrive6Read + measureDrive6Write) = 0 ? 0 : Clamp(100 - measureDrive6Idle, 0, 100))

[measureDrive6Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive6Active))

;-- Place 7 --

[measureDrive7Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive7Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive7Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive7Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive7Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive7Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive7Idle + measureDrive7Read + measureDrive7Write) = 0 ? 0 : Clamp(100 - measureDrive7Idle, 0, 100))

[measureDrive7Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive7Active))

;-- Place 8 --

[measureDrive8Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive8Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive8Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive8Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive8Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive8Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive8Idle + measureDrive8Read + measureDrive8Write) = 0 ? 0 : Clamp(100 - measureDrive8Idle, 0, 100))

[measureDrive8Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive8Active))

;-- Place 9 --

[measureDrive9Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive9Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive9Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive9Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive9Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive9Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive9Idle + measureDrive9Read + measureDrive9Write) = 0 ? 0 : Clamp(100 - measureDrive9Idle, 0, 100))

[measureDrive9Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive9Active))

;-- Place 10 --

[measureDrive10Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive10Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive10Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive10Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive10Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive10Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive10Idle + measureDrive10Read + measureDrive10Write) = 0 ? 0 : Clamp(100 - measureDrive10Idle, 0, 100))

[measureDrive10Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive10Active))

;-- Place 11 --

[measureDrive11Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive11Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive11Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive11Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive11Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive11Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive11Idle + measureDrive11Read + measureDrive11Write) = 0 ? 0 : Clamp(100 - measureDrive11Idle, 0, 100))

[measureDrive11Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive11Active))

;-- Place 12 --

[measureDrive12Used]
Measure=FreeDiskSpace
@Inherit=driveSpace
InvertMeasure=1
Label=1

[measureDrive12Free]
Measure=FreeDiskSpace
@Inherit=driveSpace

[measureDrive12Idle]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=% Idle Time

[measureDrive12Read]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Read Bytes/sec

[measureDrive12Write]
Measure=Plugin
Plugin=UsageMonitor
@Inherit=driveCounter
Counter=Disk Write Bytes/sec

[measureDrive12Active]
Measure=Calc
@Inherit=drivePercent
Formula=((measureDrive12Idle + measureDrive12Read + measureDrive12Write) = 0 ? 0 : Clamp(100 - measureDrive12Idle, 0, 100))

[measureDrive12Graph]
Measure=Calc
@Inherit=drivePercent
Formula=(10 * Sqrt(measureDrive12Active))
