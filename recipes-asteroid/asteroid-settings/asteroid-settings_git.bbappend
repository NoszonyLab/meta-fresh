FILESEXTRAPATHS:prepend := "${THISDIR}/files:"
SRC_URI:append:fresh = " file://0001-Separate-volumes.patch"

# Later than those of the other layers that patch it
PR:append:fresh = ".volumes1"

inherit volume-texts
