FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# The stock precondition of hybris machines waits for something this container
# never creates.
SRC_URI:append:fresh = " file://asteroid-launcher-precondition-fresh \
                        file://0001-lipstick-don-t-redraw-the-ambient-screen-on-every-resume.patch \
                        file://0002-compositor-a-back-button.patch \
                        file://0003-lipstick-hand-the-ambient-screen-over-to-the-display.patch \
                        file://0004-compositor-the-power-button-goes-to-the-watchface.patch \
                        file://0005-lipstick-keep-the-language-for-the-next-session.patch"

PR:append:fresh = ".fresh2"

do_install:append:fresh() {
    install -m 0755 ${UNPACKDIR}/asteroid-launcher-precondition-fresh ${D}/usr/bin/asteroid-launcher-precondition
}
