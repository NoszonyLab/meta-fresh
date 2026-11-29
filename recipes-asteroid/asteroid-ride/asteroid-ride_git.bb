SUMMARY = "Cycling computer for AsteroidOS"
DESCRIPTION = "Records rides from GNSS, heart rate and the barometer into FIT \
files: a QML application, a daemon for the user and a small root helper that \
holds a wake lock. Nothing of it starts by itself."
LICENSE = "GPL-3.0-or-later"
LIC_FILES_CHKSUM = "file://LICENSE;md5=84dcc94da3adb52b53ae4fa38fe49e5d"

# The last commit of a local repository, by default the one next to this layer;
# set RIDE_REPO in local.conf for another place, RIDE_SRC_URI for another kind.
RIDE_REPO ?= "${@os.path.realpath(os.path.join(d.getVar('THISDIR'), '../../../asteroid-ride'))}"
RIDE_SRC_URI ?= "git://${RIDE_REPO};protocol=file;branch=main"
SRC_URI = "${RIDE_SRC_URI}"
SRCREV = "${AUTOREV}"
PV = "0.1.0+git"

require recipes-asteroid/asteroid-apps/asteroid-app.inc

DEPENDS += "qtbase qtdeclarative qtsensors sqlite3 systemd"
# Found at run time: sensorfw's backend of QtSensors. GNSS is org.fresh.Gnss,
# of fresh-gnss.
RDEPENDS:${PN} += "qtsensors-plugins"
RRECOMMENDS:${PN} += "fresh-gnss"

EXTRA_OECMAKE += "-DBUILD_TESTING=OFF \
                  -DSYSTEM_UNIT_DIR=${systemd_system_unitdir} \
                  -DUSER_UNIT_DIR=${systemd_user_unitdir}"

FILES:${PN} += "${systemd_user_unitdir} ${systemd_system_unitdir} ${datadir}/dbus-1"
