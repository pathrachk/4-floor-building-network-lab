# ===== Mikrotik4-37 (Floor 4 - VLAN 40) =====
/system identity set name="Mikrotik4-37"
/interface bridge add name=bridge-sw vlan-filtering=no

/interface bridge port
add bridge=bridge-sw interface=ether1 comment="Trunk-Uplink"
add bridge=bridge-sw interface=ether2 pvid=40
add bridge=bridge-sw interface=ether3 pvid=40
add bridge=bridge-sw interface=ether4 pvid=40
add bridge=bridge-sw interface=ether5 pvid=40
add bridge=bridge-sw interface=ether6 pvid=40

/interface bridge vlan
add bridge=bridge-sw tagged=ether1 untagged=ether2,ether3,ether4,ether5,ether6 vlan-ids=40

/interface bridge set bridge-sw vlan-filtering=yes