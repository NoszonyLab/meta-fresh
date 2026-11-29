# The Android side is One UI 6 (Android 14). meta-asteroid's stock bbappend adds
# pulseaudio-modules-droid-jb2q to pulseaudio-server's RDEPENDS for every
# hybris-machine, but jb2q's audio_policy_conf parser only handles Android <=
# 10 schemas. Swap jb2q for pulseaudio-modules-droid (RPROVIDED by the
# merhybris recipe, the only provider in this layer set) which parses
# A11+ schemas, plus the HIDL bridge and the audiosystem-passthrough helper
# that the A12+ binderized audio HAL needs.
RDEPENDS:pulseaudio-server:remove:fresh = "pulseaudio-modules-droid-jb2q"
RDEPENDS:pulseaudio-server:append:fresh = " pulseaudio-modules-droid pulseaudio-modules-droid-hidl audiosystem-passthrough"

# The vendor's policy file includes one that is not on the watch, and
# module-droid-card refuses the whole file for it: it gets its own. The HAL is
# version 2.0, without the create_audio_patch that the module calls by default.
# Closing the HAL crashes the process: on unload the module exits the whole
# server instead, and the server does not exit when idle.
FILESEXTRAPATHS:prepend:fresh := "${THISDIR}/files:"
SRC_URI:append:fresh = " file://audio_policy_fresh.xml file://daemon-fresh.conf"

do_install:append:fresh() {
    install -m 0644 ${UNPACKDIR}/audio_policy_fresh.xml ${D}${sysconfdir}/pulse/audio_policy_fresh.xml
    install -D -m 0644 ${UNPACKDIR}/daemon-fresh.conf ${D}${sysconfdir}/pulse/daemon.conf.d/50-fresh.conf
    sed -i 's#^load-module module-droid-card .*#& config=/etc/pulse/audio_policy_fresh.xml use_legacy_stream_set_parameters=true unload_call_exit=true#' ${D}${sysconfdir}/pulse/default.pa
    grep -q 'module-droid-card .*config=' ${D}${sysconfdir}/pulse/default.pa
}
