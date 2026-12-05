#!/bin/sh

# setup sysctl params
sysctl -qw net.ipv4.ip_forward=1
sysctl -qw net.ipv4.tcp_l3mdev_accept=1
sysctl -qw net.ipv4.udp_l3mdev_accept=1
sysctl -qw net.ipv4.conf.all.arp_ignore=1
sysctl -qw net.ipv4.conf.all.arp_notify=1
sysctl -qw net.ipv4.conf.all.arp_announce=2
sysctl -qw net.ipv6.conf.all.disable_ipv6=1
sysctl -qw net.ipv4.conf.default.arp_notify=1
sysctl -qw net.ipv4.conf.default.arp_ignore=1
sysctl -qw net.ipv4.conf.default.arp_announce=2
sysctl -qw net.ipv6.conf.default.disable_ipv6=1

# num=${HOSTNAME#*-}
num=$1

# Создание mgmt VRF
ip link add mgmt type vrf table 1001
ip link set mgmt up
ip link set eth0 master mgmt up
# ip route add default vrf mgmt via 192.168.100.1

# Создание VLAN-aware моста
ip link add bridge0 type bridge vlan_filtering 1 vlan_default_pvid 0 mcast_snooping 0
ip link set bridge0 mtu 9200 up

# Создание VXLAN-интерфейса в режиме Single VXLAN Device
ip link add vxlan0 type vxlan nolearning external vnifilter dstport 4789
ip link set vxlan0 master bridge0 mtu 9200 up

# Включение vlan_tunnel, suppress ARP/ND и выключение learning на порту моста vxlan0
bridge link set dev vxlan0 vlan_tunnel on neigh_suppress on learning off
bridge vlan del dev vxlan0 vid 1

for vlan_id in 10 20; do
    # Add customer VRFs
    ip link add cust$vlan_id type vrf table 10$vlan_id
    ip link set cust$vlan_id up

    # Add LAG interfaces
    ip link add lag$vlan_id type bond mode 802.3ad lacp_rate fast min_links 1 xmit_hash_policy layer3+4
    ip link set lag$vlan_id mtu 9200 up
    ip link set lag$vlan_id type bond ad_actor_system 44:38:39:ff:$2:$vlan_id

    # Добавление LAG в мост и настройка access VLAN (PVID + untagged)
    ip link set lag$vlan_id master bridge0
    bridge vlan del dev lag$vlan_id vid 1
    bridge vlan add dev lag$vlan_id vid $vlan_id pvid untagged

    # Привязка VLAN <-> VNI (SVD) для L2VNI
    bridge vlan add dev vxlan0 vid $vlan_id
    bridge vlan add dev vxlan0 vid $vlan_id tunnel_info id $vlan_id
    bridge vni  add dev vxlan0 vni $vlan_id

    # Привязка VLAN <-> VNI (SVD) для L3VNI
    bridge vlan add dev vxlan0 vid 40$vlan_id
    bridge vlan add dev vxlan0 vid 40$vlan_id tunnel_info id 40$vlan_id
    bridge vni  add dev vxlan0 vni 40$vlan_id

    ip link add vlan$vlan_id link bridge0 type vlan id $vlan_id
    ip link set vlan$vlan_id master cust$vlan_id mtu 9200 up
    bridge vlan add vid $vlan_id dev bridge0 self

    ip link add vlan40$vlan_id link bridge0 type vlan id 40$vlan_id
    ip link set vlan40$vlan_id master cust$vlan_id mtu 9200 up
    bridge vlan add vid 40$vlan_id dev bridge0 self

    ip link add gwvl$vlan_id link vlan$vlan_id type macvlan mode private
    ip link set gwvl$vlan_id master cust$vlan_id mtu 9200 address 00:00:5e:00:$vlan_id:01 up
    ip addr add 10.10.10.1/24 dev gwvl$vlan_id

    bridge fdb add 00:00:5e:00:$vlan_id:01 dev bridge0 self local

done

# Добавление физических портов в bond
ip link set eth5 down && ip link set eth5 master lag10 && ip link set eth5 up
ip link set eth6 down && ip link set eth6 master lag20 && ip link set eth6 up

# Настройка Loopback, p2p и vxlan
ip addr add 10.0.0.$num/32 dev lo
ip addr add 10.255.1.$((num * 2 - 1))/31 dev eth1
ip addr add 10.255.2.$((num * 2 - 1))/31 dev eth2
ip link set vxlan0 type vxlan local 10.0.0.$num

# Назначение физических IP на SVI
ip addr add 10.10.10.25$num/24 dev vlan10
ip addr add 10.10.10.25$num/24 dev vlan20
