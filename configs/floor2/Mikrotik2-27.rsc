# ===== Mikrotik2-27 (Floor 2 - VLAN 20) =====
/system identity set name="Mikrotik2-27"
/interface bridge add name=bridge-sw vlan-filtering=no

/interface bridge port
add bridge=bridge-sw interface=ether1 comment="Trunk-Uplink"
add bridge=bridge-sw interface=ether2 pvid=20
add bridge=bridge-sw interface=ether3 pvid=20
add bridge=bridge-sw interface=ether4 pvid=20
add bridge=bridge-sw interface=ether5 pvid=20
add bridge=bridge-sw interface=ether6 pvid=20

/interface bridge vlan
add bridge=bridge-sw tagged=ether1 untagged=ether2,ether3,ether4,ether5,ether6 vlan-ids=20

/interface bridge set bridge-sw vlan-filtering=yes