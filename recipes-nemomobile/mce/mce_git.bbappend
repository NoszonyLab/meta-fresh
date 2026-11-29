FILESEXTRAPATHS:prepend:fresh := "${THISDIR}/mce:"
SRC_URI:append:fresh = " file://0001-battery-udev-present-is-no-charger-when-there-is-online.patch \
                        file://60-fresh.ini"

do_install:append:fresh() {
    install -m 0644 ${UNPACKDIR}/60-fresh.ini ${D}${sysconfdir}/mce/60-fresh.ini
    # Tilt-to-wake turns the display on at every raise of the wrist: a choice of
    # the user, in Settings > Display
    printf '\n/system/osso/dsm/display/wrist_sensor_enabled=false\n' >> ${D}${localstatedir}/lib/mce/builtin-gconf.values
}
