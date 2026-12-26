#!/usr/bin/bash
mkdir -p /srv/hass/mosquitto

# Run on local machine:
# scp docker-compose.yaml hass....:/srv/hass/

MQTT_PASS=$(openssl rand -hex 16)
echo "$MQTT_PASS"

sudo install -m 640 -o 1883 -g 1883 /dev/null /srv/hass/mosquitto/pwfile
docker run --rm -v /srv/hass/mosquitto:/config eclipse-mosquitto:latest sh -c "mosquitto_passwd -b /config/pwfile 'mqtt' '$MQTT_PASS'"

docker compose up -d
