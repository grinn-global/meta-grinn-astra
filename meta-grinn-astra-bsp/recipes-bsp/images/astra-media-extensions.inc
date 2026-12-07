IMAGE_INSTALL:append = " \
	gstreamer1.0-python \
	packagegroup-core-full-cmdline-utils \
	python3-modules \
	python3-pip \
	python3-venv \
"

IMAGE_INSTALL:append:grinn-astra-1680-platform = " \
	image-sensor-demo \
	networkmanager-nmtui \
	terrasat-modem \
"

IMAGE_INSTALL:append:grinn-astra-1680-ada = " \
	hdmi-rx-demo \
"

IMAGE_INSTALL:append:grinn-astra-1680-sbc = " \
	i2c-utils-optiga-trust \
"

IMAGE_INSTALL:append:grinn-astra-261x-sbc = " \
	can-utils \
	i2c-utils-optiga-trust \
	image-sensor-demo \
	iproute2 \
"
