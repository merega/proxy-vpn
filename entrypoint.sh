#!/usr/bin/env bash

# Запуск OpenVPN
#/usr/sbin/openvpn --config /etc/openvpn/${COUNTRY}.conf --daemon #& openvpn_pid=$!

# Ожидание запуска OpenVPN
#sleep 10

# Запуск Tinyproxy
#/usr/bin/tinyproxy -d -c /etc/tinyproxy/tinyproxy.conf

# Ожидание завершения работы OpenVPN
#wait $openvpn_pid

#ip route add 192.168.0.0/16 via 172.17.0.1 #dev eth0
DOCKER_GATEWAY=$(ip route |grep default |awk '{ print $3 }')

DOCKER_ROUTE=(192.168.0.0/16 \
	10.131.0.0/16 \
	0.0.0.0/0)

for address_client in ${DOCKER_ROUTE[@]}; do
ip route add $address_client via $DOCKER_GATEWAY
done

/usr/bin/supervisord -c /etc/supervisor/conf.d/supervisord.conf

