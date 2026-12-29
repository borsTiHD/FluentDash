;The cores of the CPU, used by CPUdash and its details window. Cores.lua assigns the threads and enables the measures of the
;cores that exist. The load comes from Windows, no sensor source needed.
;The skin has to set the variable CoreScript = name of the measure with its script.

[measureCPUavg]
Measure=CPU
Processor=0

;-- Cores and their threads. Runs once, the result is saved in Cores.txt until the CPU changes. --
[measureTopology]
Measure=Plugin
Plugin=RunCommand
Program="%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
Parameter=-NoProfile -ExecutionPolicy Bypass -File "#ROOTCONFIGPATH#CPUdash\Topology.ps1"
State=Hide
OutputType=ANSI
Timeout=20000
FinishAction=[!CommandMeasure #CoreScript# "ReadTopology()"]

;-- A core is as busy as its busier thread --
[coreThread]
Processor=0
Disabled=1

[coreLoad]
MinValue=0
MaxValue=100
Disabled=1

[measureCore1T1]
Measure=CPU
@Inherit=coreThread

[measureCore1T2]
Measure=CPU
@Inherit=coreThread

[measureCore1]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore1T1, measureCore1T2)

[measureCore2T1]
Measure=CPU
@Inherit=coreThread

[measureCore2T2]
Measure=CPU
@Inherit=coreThread

[measureCore2]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore2T1, measureCore2T2)

[measureCore3T1]
Measure=CPU
@Inherit=coreThread

[measureCore3T2]
Measure=CPU
@Inherit=coreThread

[measureCore3]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore3T1, measureCore3T2)

[measureCore4T1]
Measure=CPU
@Inherit=coreThread

[measureCore4T2]
Measure=CPU
@Inherit=coreThread

[measureCore4]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore4T1, measureCore4T2)

[measureCore5T1]
Measure=CPU
@Inherit=coreThread

[measureCore5T2]
Measure=CPU
@Inherit=coreThread

[measureCore5]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore5T1, measureCore5T2)

[measureCore6T1]
Measure=CPU
@Inherit=coreThread

[measureCore6T2]
Measure=CPU
@Inherit=coreThread

[measureCore6]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore6T1, measureCore6T2)

[measureCore7T1]
Measure=CPU
@Inherit=coreThread

[measureCore7T2]
Measure=CPU
@Inherit=coreThread

[measureCore7]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore7T1, measureCore7T2)

[measureCore8T1]
Measure=CPU
@Inherit=coreThread

[measureCore8T2]
Measure=CPU
@Inherit=coreThread

[measureCore8]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore8T1, measureCore8T2)

[measureCore9T1]
Measure=CPU
@Inherit=coreThread

[measureCore9T2]
Measure=CPU
@Inherit=coreThread

[measureCore9]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore9T1, measureCore9T2)

[measureCore10T1]
Measure=CPU
@Inherit=coreThread

[measureCore10T2]
Measure=CPU
@Inherit=coreThread

[measureCore10]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore10T1, measureCore10T2)

[measureCore11T1]
Measure=CPU
@Inherit=coreThread

[measureCore11T2]
Measure=CPU
@Inherit=coreThread

[measureCore11]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore11T1, measureCore11T2)

[measureCore12T1]
Measure=CPU
@Inherit=coreThread

[measureCore12T2]
Measure=CPU
@Inherit=coreThread

[measureCore12]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore12T1, measureCore12T2)

[measureCore13T1]
Measure=CPU
@Inherit=coreThread

[measureCore13T2]
Measure=CPU
@Inherit=coreThread

[measureCore13]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore13T1, measureCore13T2)

[measureCore14T1]
Measure=CPU
@Inherit=coreThread

[measureCore14T2]
Measure=CPU
@Inherit=coreThread

[measureCore14]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore14T1, measureCore14T2)

[measureCore15T1]
Measure=CPU
@Inherit=coreThread

[measureCore15T2]
Measure=CPU
@Inherit=coreThread

[measureCore15]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore15T1, measureCore15T2)

[measureCore16T1]
Measure=CPU
@Inherit=coreThread

[measureCore16T2]
Measure=CPU
@Inherit=coreThread

[measureCore16]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore16T1, measureCore16T2)

[measureCore17T1]
Measure=CPU
@Inherit=coreThread

[measureCore17T2]
Measure=CPU
@Inherit=coreThread

[measureCore17]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore17T1, measureCore17T2)

[measureCore18T1]
Measure=CPU
@Inherit=coreThread

[measureCore18T2]
Measure=CPU
@Inherit=coreThread

[measureCore18]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore18T1, measureCore18T2)

[measureCore19T1]
Measure=CPU
@Inherit=coreThread

[measureCore19T2]
Measure=CPU
@Inherit=coreThread

[measureCore19]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore19T1, measureCore19T2)

[measureCore20T1]
Measure=CPU
@Inherit=coreThread

[measureCore20T2]
Measure=CPU
@Inherit=coreThread

[measureCore20]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore20T1, measureCore20T2)

[measureCore21T1]
Measure=CPU
@Inherit=coreThread

[measureCore21T2]
Measure=CPU
@Inherit=coreThread

[measureCore21]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore21T1, measureCore21T2)

[measureCore22T1]
Measure=CPU
@Inherit=coreThread

[measureCore22T2]
Measure=CPU
@Inherit=coreThread

[measureCore22]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore22T1, measureCore22T2)

[measureCore23T1]
Measure=CPU
@Inherit=coreThread

[measureCore23T2]
Measure=CPU
@Inherit=coreThread

[measureCore23]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore23T1, measureCore23T2)

[measureCore24T1]
Measure=CPU
@Inherit=coreThread

[measureCore24T2]
Measure=CPU
@Inherit=coreThread

[measureCore24]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore24T1, measureCore24T2)

[measureCore25T1]
Measure=CPU
@Inherit=coreThread

[measureCore25T2]
Measure=CPU
@Inherit=coreThread

[measureCore25]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore25T1, measureCore25T2)

[measureCore26T1]
Measure=CPU
@Inherit=coreThread

[measureCore26T2]
Measure=CPU
@Inherit=coreThread

[measureCore26]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore26T1, measureCore26T2)

[measureCore27T1]
Measure=CPU
@Inherit=coreThread

[measureCore27T2]
Measure=CPU
@Inherit=coreThread

[measureCore27]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore27T1, measureCore27T2)

[measureCore28T1]
Measure=CPU
@Inherit=coreThread

[measureCore28T2]
Measure=CPU
@Inherit=coreThread

[measureCore28]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore28T1, measureCore28T2)

[measureCore29T1]
Measure=CPU
@Inherit=coreThread

[measureCore29T2]
Measure=CPU
@Inherit=coreThread

[measureCore29]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore29T1, measureCore29T2)

[measureCore30T1]
Measure=CPU
@Inherit=coreThread

[measureCore30T2]
Measure=CPU
@Inherit=coreThread

[measureCore30]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore30T1, measureCore30T2)

[measureCore31T1]
Measure=CPU
@Inherit=coreThread

[measureCore31T2]
Measure=CPU
@Inherit=coreThread

[measureCore31]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore31T1, measureCore31T2)

[measureCore32T1]
Measure=CPU
@Inherit=coreThread

[measureCore32T2]
Measure=CPU
@Inherit=coreThread

[measureCore32]
Measure=Calc
@Inherit=coreLoad
Formula=Max(measureCore32T1, measureCore32T2)
