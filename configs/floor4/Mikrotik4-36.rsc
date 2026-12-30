# ===== Mikrotik4-36 (Floor 4 - VLAN 30) =====
/system identity set name="Mikrotik4-36"
/interface bridge add name=bridge-sw vlan-filtering=no

/interface bridge port
add bridge=bridge-sw interface=ether1 comment="Trunk-Uplink"
add bridge=bridge-sw interface=ether2 pvid=30
add bridge=bridge-sw interface=ether3 pvid=30
add bridge=bridge-sw interface=ether4 pvid=30
add bridge=bridge-sw interface=ether5 pvid=30
add bridge=bridge-sw interface=ether6 pvid=30

/interface bridge vlan
add bridge=bridge-sw tagged=ether1 untagged=ether2,ether3,ether4,ether5,ether6 vlan-ids=30

/interface bridge set bridge-sw vlan-filtering=yes