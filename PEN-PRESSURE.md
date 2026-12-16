# Focus Pen Pro pressure bridge

Adapted from YAAP Pad 8 PenReports. Reads only the hidraw device whose Bluetooth HID identity is 0005:0022:5081 (Xiaomi Focus Pen Pro) or 0005:0022:3281 (POCO Focus Pen Pro), accepts only 15-byte report 5, and forwards unsigned bytes through stock TouchFeature `setModeLongValue` (transaction 8), mode 1088, using the full 14-method V1 `ITouchFeature.aidl` client matching `vendor.xiaomi.hw.touchfeature-V1-ndk.so`.

The worker uses nonblocking read and 250 ms polling, bounded discovery/reopen retries, and cancellation on input disconnect/controller shutdown. Reader instances own their descriptors and stale readers cannot schedule replacement workers. HAL calls share the existing synchronized client. No firmware or refresh-rate changes.

XiaomiStylus shares system_app, so the optional policy grants read/open/getattr on hidraw_device to that shared domain, not solely to this package. It grants no write/ioctl access. HID identity filtering happens in the app. A dedicated package/domain would be required for package-isolated policy.

Stock `OS4.0.6.0.XPYCNXM` binary analysis confirms the dispatch path: `vendor.xiaomi.hw.touchfeature-service` (`ITouchFeature::setModeLongValue`, transaction 8) explicitly intercepts mode `1088` (`0x440`) before the generic `/dev/xiaomi-touch` ioctl and forwards it to `/odm/lib64/libtouchreport.so` (`thp_daemon_cmd_process`) -> `libtouchreport_hal.so` -> `libtouchreport_alg.so` (`stylus_dump_pressure` / `hal_stylus_data_process`), rather than the kernel driver's `set_mode_long_value`.

Runtime validation on device is still required: verify HID discovery/permissions, mode return, disconnect/reconnect, hover/contact pressure, pen keys/laser and other pen models on piano. The kernel HID filtering patch is separate and has not been imported by this change.

No device installation or runtime validation performed for this feature.
