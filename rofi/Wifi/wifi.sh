#!/usr/bin/env bash

nmcli -t d wifi rescan
LIST=$(nmcli --fields SSID,SECURITY,BARS device wifi list | sed '/^--/d' | sed 1d | sed -E "s/WPA*.?\S/~~/g" | sed "s/~~ ~~/~~/g;s/802\.1X//g;s/--/~~/g;s/  *~/~/g;s/~  */~/g;s/_/ /g" | column -t -s '~')

# current WiFi status
CONSTATE=$(nmcli -fields WIFI g)
TOGGLE="Enable WiFi 直"
[[ "$CONSTATE" =~ "enabled" ]] && TOGGLE="Disable WiFi 睊"

# rofi menu
CHENTRY=$(echo -e "$TOGGLE\n$LIST" | uniq -u | rofi -dmenu -selected-row 1 -config "./theme.rasi")
CHSSID=$(echo "$CHENTRY" | awk '{print $1}')

[ -z "$CHENTRY" ] && exit

# toggle WiFi
if [[ "$CHENTRY" =~ "Enable" ]]; then
	nmcli radio wifi on
	exit
elif [[ "$CHENTRY" =~ "Disable" ]]; then
	nmcli radio wifi off
	exit
fi

# check if known connection exists
if nmcli connection show "$CHSSID" &>/dev/null; then
	nmcli connection up "$CHSSID" && notify-send "Connected to $CHSSID"
else
	# ask password only if network has lock symbol
	if [[ "$CHENTRY" =~ "" ]]; then
		WIFIPASS=$(rofi -dmenu -p "Password for $CHSSID: " -lines 1)
		nmcli device wifi connect "$CHSSID" password "$WIFIPASS" && notify-send "Connected to $CHSSID" || notify-send "Connection failed"
	else
		nmcli device wifi connect "$CHSSID" && notify-send "Connected to $CHSSID" || notify-send "Connection failed"
	fi
fi
