SUMMARY = "Smart Ventilator Qt HMI"
DESCRIPTION = "Qt/QML ventilator HMI simulator with SQLite audit persistence"
LICENSE = "CLOSED"

SRC_URI = "git://github.com/Budor/Smart-Ventilator-Respiratory-Monitoring-UI.git;protocol=https;branch=main"
SRCREV = "${AUTOREV}"

S = "${WORKDIR}/git"

inherit qt6-cmake systemd

DEPENDS += "qtdeclarative qtdeclarative-native qtmultimedia qtbase qtvirtualkeyboard"
RDEPENDS:${PN} += "qtdeclarative-qmlplugins qtbase-plugins qtvirtualkeyboard qtvirtualkeyboard-qmlplugins"

EXTRA_OECMAKE += "-DAPP_VERSION=${PV} -DBUILD_ID=${SRCPV}"

do_install:append() {
    install -d ${D}${bindir}
    install -m 0755 ${B}/MedicalProject ${D}${bindir}/smart-ventilator-ui

    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${S}/deploy/systemd/smart-ventilator-ui.service ${D}${systemd_system_unitdir}/
    install -m 0644 ${S}/deploy/systemd/smart-ventilator-gpu-power.service ${D}${systemd_system_unitdir}/

    install -d ${D}${datadir}/licenses/${PN}
    install -m 0644 ${S}/assets/fonts/Apache-2.0.txt ${S}/assets/fonts/NOTICE.txt ${D}${datadir}/licenses/${PN}/
}

SYSTEMD_SERVICE:${PN} = "smart-ventilator-ui.service"
SYSTEMD_AUTO_ENABLE:${PN} = "enable"

FILES:${PN} += " \
    ${systemd_system_unitdir}/smart-ventilator-gpu-power.service \
    ${datadir}/licenses/${PN}/* \
"
