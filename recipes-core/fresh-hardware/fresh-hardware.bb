SUMMARY = "Vibrator, input devices, swap and scheduler groups of the Galaxy Watch4"
LICENSE = "GPL-2.0-or-later"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-2.0-or-later;md5=fed54355545ffd980b814dab4a3b312c"
COMPATIBLE_MACHINE = "fresh"
PACKAGE_ARCH = "${MACHINE_ARCH}"

SRC_URI = "file://fresh-vibrator.conf file://fresh-bezel.conf file://60-fresh-hardware.rules"
S = "${UNPACKDIR}"

do_install() {
    install -D -m 0644 fresh-vibrator.conf ${D}${nonarch_libdir}/tmpfiles.d/fresh-vibrator.conf
    install -m 0644 fresh-bezel.conf ${D}${nonarch_libdir}/tmpfiles.d/
    install -D -m 0644 60-fresh-hardware.rules ${D}${nonarch_base_libdir}/udev/rules.d/60-fresh-hardware.rules
}

FILES:${PN} += "${nonarch_libdir}/tmpfiles.d ${nonarch_base_libdir}/udev/rules.d"
