SUMMARY = "Vibrator, input devices, swap and scheduler groups of the Galaxy Watch4"
LICENSE = "GPL-2.0-or-later"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-2.0-or-later;md5=fed54355545ffd980b814dab4a3b312c"
COMPATIBLE_MACHINE = "fresh"
PACKAGE_ARCH = "${MACHINE_ARCH}"

SRC_URI = "file://fresh-vibrator.conf"
S = "${UNPACKDIR}"

do_install() {
    install -D -m 0644 fresh-vibrator.conf ${D}${nonarch_libdir}/tmpfiles.d/fresh-vibrator.conf
}

FILES:${PN} += "${nonarch_libdir}/tmpfiles.d"
