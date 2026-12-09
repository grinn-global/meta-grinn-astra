#!/bin/sh
#
# Configure the VSI ISP sensor ports and start the ISP media server.
#
# Which camera sits on which port is set in /etc/default/isp_media_server:
#
#   ISP_CAM0=<camera>        camera on ISP port 0, "none" or empty to disable
#   ISP_CAM0_I2C_BUS=<n>     I2C bus of the port 0 camera connector
#   ISP_CAM0_MIPI_ID=<n>     CSI-2 receiver of the port 0 camera connector
#   ISP_CAM1, ISP_CAM1_I2C_BUS, ISP_CAM1_MIPI_ID  the same for port 1
#
# <camera> names a sensor description in /usr/share/isp-cameras/<camera>.conf
# (sensor driver, mode and calibration files in /usr/share). The I2C bus
# and MIPI id describe the carrier board.
#
# A port with a bad configuration is reported and skipped. The server is
# started when at least one port is configured.

NAME=isp_media_server
PATH=/sbin:/bin:/usr/sbin:/usr/bin
DESC="ISP Media Server"

DAEMON=/usr/bin/$NAME
CONFIG=/etc/default/$NAME
CAMERA_DIR=/usr/share/isp-cameras
ISP_DATA_DIR=/usr/share
ISP_PROC=/proc/vsi/isp_subdev0

mkdir -p /run/$NAME
RUN=/run/$NAME

PIDFILE="$RUN/$NAME.pid"

mkdir -p /var/log
VAR_LOG="/var/log"

LOGFILE="$VAR_LOG/isp.log"

test -f $DAEMON || exit 0

# shellcheck disable=SC1090
[ -r "$CONFIG" ] && . "$CONFIG"

SSD_OPTIONS="--oknodo --quiet  --make-pidfile --pidfile $PIDFILE  --exec $DAEMON"
SSD_KILL="--signal KILL --retry 5"

configure_port() {
	port=$1
	camera=$2

	case $camera in
	""|none)
		return 1
		;;
	esac

	if [ ! -r "$CAMERA_DIR/$camera.conf" ]; then
		echo "$NAME: port $port: unknown camera '$camera'" >&2
		return 1
	fi

	if [ -z "$3" ] || [ -z "$4" ]; then
		echo "$NAME: ISP_CAM${port}_I2C_BUS and ISP_CAM${port}_MIPI_ID must be set" >&2
		return 1
	fi

	(
		SENSOR='' MODE='' XML='' MANUAL_JSON='' AUTO_JSON='' CSI_CLOCK_RATE=''
		# shellcheck disable=SC1090
		. "$CAMERA_DIR/$camera.conf"

		XML=$ISP_DATA_DIR/$XML
		MANUAL_JSON=$ISP_DATA_DIR/$MANUAL_JSON
		AUTO_JSON=$ISP_DATA_DIR/$AUTO_JSON

		for f in "$XML" "$MANUAL_JSON" "$AUTO_JSON"; do
			if [ ! -r "$f" ]; then
				echo "$NAME: port $port: $camera: missing $f" >&2
				exit 1
			fi
		done

		# The driver keeps the last CSI clock until reboot, so always set
		# it. Without CSI_CLOCK_RATE use the port maximum.
		if [ "$port" = 0 ]; then
			: "${CSI_CLOCK_RATE:=600000000}"
		else
			: "${CSI_CLOCK_RATE:=300000000}"
		fi

		echo "$NAME: port $port: $camera (i2c bus $3, mipi $4)"
		echo "$port sensor=$SENSOR xml=$XML manu_json=$MANUAL_JSON" \
		     "auto_json=$AUTO_JSON i2c_bus_id=$3 mipi_id=$4 mode=$MODE" \
		     "csi_clock_rate=$CSI_CLOCK_RATE" > $ISP_PROC
	)
}

case $1 in
    start)
        ok=
        configure_port 0 "$ISP_CAM0" "$ISP_CAM0_I2C_BUS" "$ISP_CAM0_MIPI_ID" && ok=1
        configure_port 1 "$ISP_CAM1" "$ISP_CAM1_I2C_BUS" "$ISP_CAM1_MIPI_ID" && ok=1
        if [ -z "$ok" ]; then
            echo "$NAME: no camera configured, not starting"
            exit 0
        fi
        echo -n "Starting $DESC: "
        start-stop-daemon --start $SSD_OPTIONS  > $LOGFILE &
        echo "${DAEMON##*/}."
        ;;
    stop)
        echo -n "Stopping $DESC: "
        start-stop-daemon  --stop $SSD_OPTIONS $SSD_KILL
        echo "${DAEMON##*/}."
        ;;
    restart|force-reload)
        $0 stop
        sleep 1
        $0 start
        exit 0
        ;;
    status)
        status ${DAEMON} || exit $?
        ;;
    *)
        echo "Usage: $0 {start|stop|restart|force-reload|status}" >&2
        exit 1
        ;;
esac

exit 0
