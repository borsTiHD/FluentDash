Original by: https://github.com/Mazeby/FluentDash  
Adapted to my own needs :)

## Sensors

CPUdash (8core), GPUdash, SSDdash and RAMdash (temperature only) can read their sensors from two sources. Set `SensorSource` in `Variables.inc` and refresh the skins:

- `LibreHardwareMonitor`: needs [LibreHardwareMonitor](https://github.com/LibreHardwareMonitor/LibreHardwareMonitor) with its web server running (Options > Remote Web Server > Run, port 8085) and the [LibreMeter](https://github.com/abichinger/LibreMeter) plugin.
- `HWiNFO`: needs HWiNFO with shared memory support enabled and the HWiNFO plugin (`@Resources/RedistrutablePlugin`).

The sensor IDs in `Variables.inc` depend on your hardware. For LibreHardwareMonitor you find them at http://localhost:8085/data.json (`SensorId`). If an ID does not exist, its value stays 0 and the Rainmeter log names it. SSDdash needs no IDs with LibreHardwareMonitor and shows new drives by itself.
