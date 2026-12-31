# Home Assistant App: Zigbee2MQTT Proxy

[![Docker Pulls](https://img.shields.io/docker/pulls/zigbee2mqtt/zigbee2mqtt-proxy-amd64.svg?style=flat-square&logo=docker)](https://cloud.docker.com/u/zigbee2mqtt/repository/docker/dwelch2101/zigbee2mqtt-proxy-amd64)

⚠️ This app does not contain Zigbee2MQTT ⚠️

This app acts as a proxy to an external running Zigbee2MQTT instance.
The sole purpose of this app is to add a Zigbee2MQTT icon to the sidebar of Home Assistant which will open the frontend of an external running Zigbee2MQTT instance.

## Options

- `server` (required): this should be the local URL on which the Zigbee2MQTT frontend is running, e.g. `http://192.168.2.43:8080`. Make sure there is no trailing slash!
- `auth_token` (optional): only use when you have an `auth_token` set for the frontend in the Zigbee2MQTT configuration.

## Running more than one proxy

Home Assistant can only install an app once. If you have more than one external Zigbee2MQTT instance, you can add another proxy as a local app. It uses the same prebuilt image, so nothing has to be built.

1. Create a folder named `zigbee2mqtt_proxy_2` in the local apps folder of Home Assistant. With the Samba share app this is the `local_apps` share (`addons` on older versions).
2. Create a file named `config.json` in that folder:

   ```json
   {
     "name": "Zigbee2MQTT Proxy 2",
     "version": "0.3.0",
     "slug": "zigbee2mqtt_proxy_2",
     "description": "Proxy for a second externally running Zigbee2MQTT",
     "url": "https://github.com/zigbee2mqtt/hassio-zigbee2mqtt/tree/master/zigbee2mqtt-proxy",
     "arch": ["aarch64", "amd64"],
     "boot": "auto",
     "init": true,
     "ingress": true,
     "timeout": 30,
     "panel_icon": "mdi:zigbee",
     "panel_title": "Zigbee2MQTT 2",
     "ports": {
       "8099/tcp": null
     },
     "ports_description": {
       "8099/tcp": "Frontend tcp-listen port"
     },
     "options": {
       "server": null,
       "auth_token": ""
     },
     "schema": {
       "server": "url",
       "auth_token": "str?"
     },
     "image": "ghcr.io/zigbee2mqtt/zigbee2mqtt-proxy-{arch}"
   }
   ```

3. In the app store, open the menu and select **Check for updates**. The new app is listed under **Local apps**.
4. Install it, set `server` in its configuration, start it and enable **Show in sidebar**.

For every additional proxy, use a different folder name, `name`, `slug` and `panel_title`.

A local app is not updated automatically. To update it, change `version` to the version in the [`config.json`](https://github.com/zigbee2mqtt/hassio-zigbee2mqtt/blob/master/zigbee2mqtt-proxy/config.json) of this app, check for updates again and install the update.
