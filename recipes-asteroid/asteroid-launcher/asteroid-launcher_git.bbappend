FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# The stock precondition of hybris machines waits for something this container
# never creates.
SRC_URI:append:fresh = " file://asteroid-launcher-precondition-fresh \
                        file://0001-lipstick-don-t-redraw-the-ambient-screen-on-every-resume.patch \
                        file://0002-compositor-a-back-button.patch"

do_install:append:fresh() {
    install -m 0755 ${UNPACKDIR}/asteroid-launcher-precondition-fresh ${D}/usr/bin/asteroid-launcher-precondition
}
