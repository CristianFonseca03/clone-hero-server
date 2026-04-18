#!/bin/sh
get_ini_value() {
    sed -n "s/^$2\s*=\s*//p" "$1" | tr -d '\r'
}

INI=/app/config/server-settings.ini

NAME=$(get_ini_value "$INI" serverName)
PASSWORD=$(get_ini_value "$INI" connectPassword)
IP=$(get_ini_value "$INI" connectip)
PORT=$(get_ini_value "$INI" connectPort)

printf "%s\n%s\n%s\n%s\n" "$NAME" "$PASSWORD" "$IP" "$PORT" | /app/Server
