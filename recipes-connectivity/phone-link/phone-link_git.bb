SUMMARY = "Internet over Bluetooth through the phone"
DESCRIPTION = "Network interface whose connections AsteroidOSSync opens on the \
phone, over an LE L2CAP channel: after Wi-Fi, for the user's programs, only \
while something is transferred."
LICENSE = "GPL-2.0-or-later"
LIC_FILES_CHKSUM = "file://LICENSE;md5=b234ee4d69f5fce4486a80fdaf4a4263"

# The last commit of a local repository, by default the one next to this layer;
# set PHONE_LINK_REPO in local.conf for another place.
PHONE_LINK_REPO ?= "${@os.path.realpath(os.path.join(d.getVar('THISDIR'), '../../../phone-link'))}"
PHONE_LINK_SRC_URI ?= "git://${PHONE_LINK_REPO};protocol=file;branch=main"
SRC_URI = "${PHONE_LINK_SRC_URI}"
SRCREV = "${AUTOREV}"
PV = "0.1.0+git"

DEPENDS = "systemd"
# The GATT service that tells the phone about it
RRECOMMENDS:${PN} = "asteroid-btsyncd"

inherit pkgconfig systemd update-alternatives

EXTRA_OEMAKE = "-C ${S}/watch"

do_compile() {
    oe_runmake CC="${CC}" CFLAGS="${CFLAGS}" LDFLAGS="${LDFLAGS}" all
}

do_install() {
    oe_runmake CC="${CC}" CFLAGS="${CFLAGS}" LDFLAGS="${LDFLAGS}" DESTDIR=${D} install
}

SYSTEMD_SERVICE:${PN} = "phone-link.service"
FILES:${PN} += "${datadir}/dbus-1"

# Before connman's (100): its proxy stays the first name server
ALTERNATIVE_PRIORITY = "200"
ALTERNATIVE:${PN} = "resolv-conf"
ALTERNATIVE_TARGET[resolv-conf] = "${sysconfdir}/resolv-conf.phone-link"
ALTERNATIVE_LINK_NAME[resolv-conf] = "${sysconfdir}/resolv.conf"
