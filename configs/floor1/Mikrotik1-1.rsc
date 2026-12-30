# ===== Mikrotik1-1 (Floor 1 Distribution) =====
/system identity set name="Mikrotik1-1"
/interface bridge add name=bridge-sw vlan-filtering=no

/interface bridge port
add bridge=bridge-sw interface=ether1 comment="Uplink-Core"
add bridge=bridge-sw interface=ether2 comment="To-Vlan10-21"
add bridge=bridge-sw interface=ether3 comment="To-Vlan20-23"
add bridge=bridge-sw interface=ether4 comment="To-Vlan30-24"
add bridge=bridge-sw interface=ether5 comment="To-Vlan40-25"

/interface bridge vlan
add bridge=bridge-sw tagged=ether1,ether2 vlan-ids=10
add bridge=bridge-sw tagged=ether1,ether3 vlan-ids=20
add bridge=bridge-sw tagged=ether1,ether4 vlan-ids=30
add bridge=bridge-sw tagged=ether1,ether5 vlan-ids=40

/interface bridge set bridge-sw vlan-filtering=yes