SUMMARY = "Vibrator, input devices and swap of the Galaxy Watch4"
LICENSE = "GPL-2.0-or-later"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-2.0-or-later;md5=fed54355545ffd980b814dab4a3b312c"
COMPATIBLE_MACHINE = "fresh"
PACKAGE_ARCH = "${MACHINE_ARCH}"

SRC_URI = "file://fresh-vibrator.conf file://fresh-bezel.conf file://60-fresh-hardware.rules \
           file://fresh-zram.sh file://fresh-zram.service file://60-fresh-memory.conf"
S = "${UNPACKDIR}"

inherit systemd

RDEPENDS:${PN} = "util-linux-mkswap util-linux-swapon util-linux-swapoff"

do_install() {
    install -D -m 0644 fresh-vibrator.conf ${D}${nonarch_libdir}/tmpfiles.d/fresh-vibrator.conf
    install -m 0644 fresh-bezel.conf ${D}${nonarch_libdir}/tmpfiles.d/
    install -D -m 0644 60-fresh-hardware.rules ${D}${nonarch_base_libdir}/udev/rules.d/60-fresh-hardware.rules
    install -D -m 0644 60-fresh-memory.conf ${D}${nonarch_libdir}/sysctl.d/60-fresh-memory.conf
    install -D -m 0755 fresh-zram.sh ${D}${libexecdir}/fresh-zram.sh
    install -D -m 0644 fresh-zram.service ${D}${systemd_system_unitdir}/fresh-zram.service
}

SYSTEMD_SERVICE:${PN} = "fresh-zram.service"
FILES:${PN} += "${nonarch_libdir}/tmpfiles.d ${nonarch_libdir}/sysctl.d ${nonarch_base_libdir}/udev/rules.d"
