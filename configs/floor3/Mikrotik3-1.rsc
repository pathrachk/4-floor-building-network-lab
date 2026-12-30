# ===== Mikrotik3-1 (Floor 3 Distribution) =====
/system identity set name="Mikrotik3-1"
/interface bridge add name=bridge-sw vlan-filtering=no

/interface bridge port
add bridge=bridge-sw interface=ether1 comment="Uplink-Core"
add bridge=bridge-sw interface=ether2 comment="To-Vlan10-30"
add bridge=bridge-sw interface=ether3 comment="To-Vlan10-31"
add bridge=bridge-sw interface=ether4 comment="To-Vlan20-32"
add bridge=bridge-sw interface=ether5 comment="To-Vlan20-34"

/interface bridge vlan
add bridge=bridge-sw tagged=ether1,ether2,ether3 vlan-ids=10
add bridge=bridge-sw tagged=ether1,ether4,ether5 vlan-ids=20

/interface bridge set bridge-sw vlan-filtering=yes