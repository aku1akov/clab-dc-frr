<h1 align="center">
Схема физических соединений
</h1>

![Topology](./topo.clab.svg)

<h1 align="center">
Таблицы используемых значений
</h1>
<h2 align="left">
Инфраструктурные адреса
</h2>

| Сеть | Назначение | Принцип назначения |
| - | - | - |
| 192.168.100.0/24 | Out of band | Последний октет равен:<br> - для leaf-N = N + 20<br> - для spine-M = M + 100<br> - для border-L = L + 250<br> - для host-K = K + 200 |
| 10.0.0.0/24 | Адрес lo/vtep | Последний октет равен:<br> - для leaf-N = N<br> - для spine-M = M + 100<br> - для border-L = L + 200<br> |
| 10.0.1.0/24 | Адрес vtep для MLAG | Последний октет равен:<br> - min(M,N) для leaf-M + leaf-N |
| 10.255.1.0/24 | leaf-N <-> spine-1 /31 p2p | Последний октет равен:<br> - для leaf-N = Nx2 - 1<br> - для spine = Nx2 - 2 |
| 10.255.2.0/24 | leaf-N <-> spine-2 /31 p2p | Последний октет равен:<br> - для leaf-N = Nx2 - 1<br> - для spine = Nx2 - 2 |
| IPv6 link-local | MLAG peerlink | |


<h2 align="left">
Клиентские включения
</h2>

| VLAN | L2VNI | L3VNI | VRF | Network | L2VNI RT | L3VNI RT | Host |
| -    | -     | -     | -   | -       | -        | -        | -    |
| 10   | 10    | 4010  | Customer10 | 10.10.10.0/24 | 65000:20010 | 65000:30010 | host-1<br>host-4 |
| 20   | 20    | 4020  | Customer20 | 10.10.10.0/24 | 65000:20020 | 65000:30020 | host-2<br>host-5 |
| 30   | 30    | 4030  | Customer30 | 10.10.30.0/25<br>10.10.30.128/25 | 65000:20030 | 65000:30030 | host-3<br>host-6 |
