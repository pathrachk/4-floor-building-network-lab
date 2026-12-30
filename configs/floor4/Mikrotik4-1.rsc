# ===== Mikrotik4-1 (Floor 4 Distribution) =====
/system identity set name="Mikrotik4-1"
/interface bridge add name=bridge-sw vlan-filtering=no

/interface bridge port
add bridge=bridge-sw interface=ether1 comment="Uplink-Core"
add bridge=bridge-sw interface=ether2 comment="To-Vlan30-35"
add bridge=bridge-sw interface=ether3 comment="To-Vlan30-36"
add bridge=bridge-sw interface=ether4 comment="To-Vlan40-37"
add bridge=bridge-sw interface=ether5 comment="To-Vlan40-38"

/interface bridge vlan
add bridge=bridge-sw tagged=ether1,ether2,ether3 vlan-ids=30
add bridge=bridge-sw tagged=ether1,ether4,ether5 vlan-ids=40

/interface bridge set bridge-sw vlan-filtering=yes