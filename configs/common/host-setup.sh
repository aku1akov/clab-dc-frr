#!/bin/sh

num=${HOSTNAME#*-}

apk add -q --no-cache iproute2

# Создание mgmt VRF
ip link add mgmt type vrf table 1001
ip link set mgmt up
ip link set eth0 master mgmt up
#ip route add default vrf mgmt via 192.168.100.1

ip link add bond0 type bond mode 802.3ad lacp_rate fast min_links 1
ip link set eth1 down 
ip link set eth1 master bond0 
ip link set eth2 down 
ip link set eth2 master bond0 
ip link set bond0 mtu 9000 up
ip addr add dev bond0 10.10.10.1$num/24