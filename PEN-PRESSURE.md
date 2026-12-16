# Focus Pen Pro pressure bridge

Moved out of `XiaomiStylus` (`system_app`) into the dedicated vendor daemon `piano-pen-pressure` (`device/xiaomi/piano/stylus/piano-pen-pressure.cpp`).

- Reads only the `hidraw` device whose Bluetooth HID identity is `0005:0022:5081` (Xiaomi Focus Pen Pro) or `0005:0022:3281` (POCO Focus Pen Pro), accepts only 15-byte report `5`, and forwards unsigned bytes through stock `ITouchFeature::setModeLongValue` (transaction 8), mode `1088`.
- `system_app` no longer has any `hidraw_device` SELinux permission; only the dedicated `piano_pen_pressure` vendor domain has read-only (`getattr open read`) access, matching stock HyperOS's separation (`hidservice`).
- Stock `OS4.0.6.0.XPYCNXM` binary analysis confirms the dispatch path: `vendor.xiaomi.hw.touchfeature-service` (`ITouchFeature::setModeLongValue`, transaction 8) explicitly intercepts mode `1088` (`0x440`) before the generic `/dev/xiaomi-touch` ioctl and forwards it to `/odm/lib64/libtouchreport.so` (`thp_daemon_cmd_process`) -> `libtouchreport_hal.so` -> `libtouchreport_alg.so` (`stylus_dump_pressure` / `hal_stylus_data_process`), rather than the kernel driver's `set_mode_long_value`.

Runtime validation on device is still required: verify HID discovery/permissions, mode return, disconnect/reconnect, hover/contact pressure, pen keys/laser and other pen models on piano.
