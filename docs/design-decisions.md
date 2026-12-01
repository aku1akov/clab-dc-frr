<h1 align="center">
Архитектурные решения
</h1>

Описаны базовые архитектурные решения, которые позволяют реализовать требуемый функционал.

<h3 align="left">
Протокол маршрутизации
</h3>

В качестве протокола маршрутизации используется BGP, что дает следующие преимущества:
- один протокол маршрутизации для Underlay и Overlay;
- не требуется полносвязная топология iBGP сессий за счет функционала route-reflector;
- автоматическое изучение адресов VTEP;
- частичный перенос на control plane изучение MAC адресов;
- EVPN Multi-Homing All-Active;
- Anycast Gateway.

<h3 align="left">
BGP ASN, RD, RT
</h3>

Для Underlay сети используется eBGP. ASN назначаются по следующему принципу:
- для leaf - 65000 + номер leaf;
- для spine - 65100 + номер spine;
- для border - 65200 + номер border;


Для Overlay сети используется iBGP и единый ASN 65000 с route-reflector на обоих spine.

RD назначаются по принципу:
- для L2 VNI - Node_eBGP_ASN:2xxxx, где xxxx - номер VLAN/VNI;
- для L3 VNI - Node_eBGP_ASN:3xxxx, где xxxx - номер VLAN/VNI;


RT назначаются по принципу:
- для L2 VNI - 65000:2xxxx, где xxxx - номер VLAN/VNI;
- для L3 VNI - 65000:3xxxx, где xxxx - номер VLAN/VNI;

<h3 align="left">
MLAG vs EVPN MH, DF election
</h3>

Для хостов host-1, host-2, host-3 на коммутаторах leaf-1 и leaf-2 реализована схема работы MLAG. leaf-1 является primary.

Для хостов host-4, host-5, host-6 на коммутаторах leaf-3 и leaf-4 реализована схема работы EVPN MH All-Active. leaf-3 является DF для всех трех ES.
