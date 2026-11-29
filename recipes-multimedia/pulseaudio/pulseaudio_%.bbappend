# The Android side is One UI 6 (Android 14). meta-asteroid's stock bbappend adds
# pulseaudio-modules-droid-jb2q to pulseaudio-server's RDEPENDS for every
# hybris-machine, but jb2q's audio_policy_conf parser only handles Android <=
# 10 schemas. Swap jb2q for pulseaudio-modules-droid (RPROVIDED by the
# merhybris recipe, the only provider in this layer set) which parses
# A11+ schemas, plus the HIDL bridge and the audiosystem-passthrough helper
# that the A12+ binderized audio HAL needs.
RDEPENDS:pulseaudio-server:remove:fresh = "pulseaudio-modules-droid-jb2q"
RDEPENDS:pulseaudio-server:append:fresh = " pulseaudio-modules-droid pulseaudio-modules-droid-hidl audiosystem-passthrough"
