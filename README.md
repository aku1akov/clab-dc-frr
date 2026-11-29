 
# Архитектурный проект сетевой фабрики ЦОД (SaaS Platform)

## 1. Архитектурный обзор
Проект реализует двухуровневую CLOS-топологию (Spine-Leaf) с оверлеем EVPN-VXLAN для высоконагруженной мультиарендной SaaS-платформы.

### Ключевые решения:
- **Underlay**: eBGP (RFC 7938). Spines выделены в одну ASN (65000), каждый Leaf имеет уникальную ASN (65001–65005). Линк-сети: `/31`. MTU: `9100` (Jumbo Frames) для исключения фрагментации VXLAN инкапсуляции.
- **Overlay**: iBGP EVPN (ASN 65500). Spines выступают в роли BGP Route Reflector (RR) для адресного семейства `l2vpn evpn`.
- **Мультиарендность (Multi-tenancy)**: Реализована через VRF (L3VNI) и Symmetric IRB (Type-2 / Type-5 маршруты).
- **Отказоустойчивость хостов**:
  - `host-1` подключен к `leaf-1` и `leaf-2` через **EVPN Multi-Homing (EVPN-MH)** в режиме All-Active (ESI, LACP bypass/active).
  - `host-2` подключен к `leaf-3` и `leaf-4` через классический **MLAG** (эмулируется через bonded interfaces и Linux bridge c синхронизацией).
- **Out-of-band (OOB) Management**: Выделенный VRF `mgmt` на каждом сетевом элементе с отдельным сетевым интерфейсом (`eth0`).
- **QoS/Низкие задержки**: Для East-West трафика баз данных и кэш-нод реализована приоритизация DSCP (CS5/EF) через Linux Traffic Control (`tc` HTB/Prio + CoS mapping).

## 2. Логическая схема и адресация