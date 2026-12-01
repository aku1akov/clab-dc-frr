0. Требования:
- Linux (Ubuntu/Debian);
- Docker
- Containerlab

2. Копирование репозитория и запуск стенда:
```
git clone https://github.com/aku1akov/clab-dc-frr.git
cd clab-dc-frr

clab deploy -t topo.clab.yml
```

2. Проверка наличия всех underlay и overlay bgp сессий:
```
docker exec -it spine-1 vtysh -c "show bgp summary"

docker exec -it spine-2 vtysh -c "show bgp summary"

docker exec -it leaf-1 vtysh -c "show bgp summary"

docker exec -it leaf-1 vtysh -c "show bgp ipv4"
```

3. Проверка наличия маршрутов type-2, type-3, type-5:
```
docker exec -it leaf-1 vtysh -c "sh bgp l2vpn evpn route type 2"

docker exec -it leaf-1 vtysh -c "sh bgp l2vpn evpn route type 3"

docker exec -it leaf-1 vtysh -c "sh bgp l2vpn evpn route type 5"
```

4. Проверка наличия маршрутов type-1, type-4 для ES и корректного выбора DF:
```
docker exec -it leaf-3 vtysh -c "sh bgp l2vpn evpn route type 4"

docker exec -it leaf-3 vtysh -c "sh bgp l2vpn evpn route type 1"

docker exec -it leaf-3 vtysh -c "show bgp l2vpn evpn es"

docker exec -it leaf-3 vtysh -c "show evpn es"

docker exec -it leaf-4 vtysh -c "show evpn es"
```

5. Проверка статуса mlag:
```
docker exec -it leaf-1 sh -c "clagctl"

docker exec -it leaf-2 sh -c "clagctl"
```

6. Проверка базовой связности между хостами:
- host-1 - anycast-gw ```docker exec -it host-1 sh -c "ping -c 2 10.10.10.1"```
- host-1 - host-4 ```docker exec -it host-1 sh -c "ping -c 2 10.10.10.104"```
- host-2 - host-5 ```docker exec -it host-2 sh -c "ping -c 2 10.10.10.105"```
- host-3 - host-6 ```docker exec -it host-3 sh -c "ping -c 2 10.10.30.206"```

7. Проверка изоляции между хостами в разных VRF:
- host-1 - host-5 ```docker exec -it host-2 sh -c "ping -c 2 10.10.10.105"```

8. Эмуляция проверки выхода во внешнюю сеть через border-1:
```
docker exec -it host-1 sh -c "traceroute -n 8.8.8.8"
```

9. Эмуляция отказа leaf-1 (проверка mlag) и leaf-3 (проверка evpn mh) - ```docker stop leaf-1 leaf-3```

10. Проверка статуса mlag на leaf-2 и DF на leaf-4:
```
docker exec -it leaf-2 sh -c "clagctl"

docker exec -it leaf-4 vtysh -c "show evpn es"
```

11. Повторная проверка базовой связности аналогично п.6 и п.8:
```
docker exec -it host-1 sh -c "ping -c 2 10.10.10.1"

docker exec -it host-1 sh -c "ping -c 2 10.10.10.104"

docker exec -it host-2 sh -c "ping -c 2 10.10.10.105"

docker exec -it host-3 sh -c "ping -c 2 10.10.30.206"

docker exec -it host-1 sh -c "traceroute -n 8.8.8.8"
```

12. Остановка стенда
```
clab destroy -t topo.clab.yml --cleanup
```
