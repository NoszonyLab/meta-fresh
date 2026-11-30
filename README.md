# meta-fresh: AsteroidOS for the Galaxy Watch4 (SM-R870)

Yocto layer for [AsteroidOS](https://asteroidos.org) on the Samsung Galaxy
Watch4 44 mm running One UI 6 from
[gw4-oneui6-downgrade](https://github.com/NoszonyLab/gw4-oneui6-downgrade).
The image starts from a DSU slot, next to One UI: a boot is a one-shot, the next
restart goes back to One UI.

Nothing of Samsung's is in this repository or in the image. Android's system
and vendor, its init scripts, APEXes and SELinux policy are read from the
watch's partitions at run time (`fresh-android`).

| Recipe | What it does |
|---|---|
| `fresh-stage1` | `/system/bin/init` of the slot: from Android's first-stage init to systemd |
| `fresh-android` | One UI's init, service managers and graphics allocator in an LXC container |
| `fresh-setup` | SSH keys, Wi-Fi driver and networks from `/cache/wifi-adb`; logs on `/cache/asteroid` |
| `fresh-hardware` | vibrator for the user, touch bezel and lower button, swap in zram, frequency boost for audio |
| `fresh-sensors` | heart rate, motion, pressure and light from the sensor hub: adaptors for sensorfw, a test tool |
| `fresh-gnss` | position, speed, altitude and satellites on D-Bus from the vendor's GNSS HAL, `gnss-test` |
| `asteroid-ride` | cycling computer, from a repository next to this one (`RIDE_REPO`) |
| `aod-offload` | hardware always-on display: library for the launcher and a test tool; off unless `AOD_OFFLOAD=1` is in `/var/lib/environment/compositor/20-device.conf` |
| `phone-link` | internet through AsteroidOSSync over Bluetooth, when there is no Wi-Fi; `phone-linkctl`; its GATT service in `asteroid-btsyncd` |
| `libhybris` | compat layers for HWC2 and buffers in process (no Android build), thread-local variables of Mali |

The kernel is in the boot partition (gw4-kernel-4.19, `feature/systemd-lxc`).
