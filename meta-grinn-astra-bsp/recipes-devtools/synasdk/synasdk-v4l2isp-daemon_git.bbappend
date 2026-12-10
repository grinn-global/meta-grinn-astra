FILESEXTRAPATHS:prepend:grinn-astra-1680-platform := "${THISDIR}/${PN}:"

SRC_URI:append:grinn-astra-1680-platform = " \
	file://isp_media_server.sh \
	file://isp-cameras/ov5647.conf \
	file://isp-cameras/ov5647-480p.conf \
	file://isp-cameras/imx477.conf \
"

GRINN_ISP_CAM0 ?= "none"
GRINN_ISP_CAM1 ?= "none"
GRINN_ISP_CAM0_I2C_BUS ?= ""
GRINN_ISP_CAM0_MIPI_ID ?= ""
GRINN_ISP_CAM1_I2C_BUS ?= ""
GRINN_ISP_CAM1_MIPI_ID ?= ""

do_install:append:grinn-astra-1680-platform() {
	install -d ${D}${datadir}/isp-cameras
	install -m 0644 ${WORKDIR}/isp-cameras/*.conf ${D}${datadir}/isp-cameras/

	if [ -f ${D}${sysconfdir}/default/isp_media_server ]; then
		cat >> ${D}${sysconfdir}/default/isp_media_server <<-EOF

			# Camera per ISP port, one of /usr/share/isp-cameras/*.conf or "none".
			ISP_CAM0=${GRINN_ISP_CAM0}
			ISP_CAM1=${GRINN_ISP_CAM1}

			# Camera connector wiring of this board.
			ISP_CAM0_I2C_BUS=${GRINN_ISP_CAM0_I2C_BUS}
			ISP_CAM0_MIPI_ID=${GRINN_ISP_CAM0_MIPI_ID}
			ISP_CAM1_I2C_BUS=${GRINN_ISP_CAM1_I2C_BUS}
			ISP_CAM1_MIPI_ID=${GRINN_ISP_CAM1_MIPI_ID}
		EOF
	fi
}

PACKAGE_ARCH:grinn-astra-1680-platform = "${MACHINE_ARCH}"

CONFFILES:${PN} += "${sysconfdir}/default/isp_media_server"
