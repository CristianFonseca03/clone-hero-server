#!/bin/sh
set -e

get_ini_value() {
    sed -n "s/^$2\s*=\s*//p" "$1" | tr -d '\r'
}

INI=/app/config/server-settings.ini

if [ ! -f "$INI" ]; then
    echo "ERROR: config file not found: $INI" >&2
    exit 1
fi

NAME=$(get_ini_value "$INI" serverName)
PASSWORD=$(get_ini_value "$INI" connectPassword)
IP=$(get_ini_value "$INI" connectip)
PORT=$(get_ini_value "$INI" connectPort)

if [ -z "$NAME" ]; then
    echo "ERROR: serverName is not set in $INI" >&2
    exit 1
fi

if [ -z "$PORT" ]; then
    echo "ERROR: connectPort is not set in $INI" >&2
    exit 1
fi

printf "%s\n%s\n%s\n%s\n" "$NAME" "$PASSWORD" "$IP" "$PORT" | /app/Server
