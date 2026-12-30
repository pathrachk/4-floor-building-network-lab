# ===== MikroTik0 (Core Router) =====

# 1. System Identity
/system identity set name="MikroTik0"

# 2. WAN Interface, NAT Masquerade, and DNS
/ip dhcp-client add interface=ether1 disabled=no
/ip firewall nat add chain=srcnat out-interface=ether1 action=masquerade
/ip dns set allow-remote-requests=yes servers=8.8.8.8,1.1.1.1

# 3. Core Bridge and VLAN Interfaces (SVIs)
/interface bridge add name=bridge1 vlan-filtering=no
/interface vlan
add interface=bridge1 name=vlan10 vlan-id=10
add interface=bridge1 name=vlan20 vlan-id=20
add interface=bridge1 name=vlan30 vlan-id=30
add interface=bridge1 name=vlan40 vlan-id=40

# 4. Gateway IP Addresses per VLAN (/26 Subnetting)
/ip address
add address=192.168.14.1/26 interface=vlan10 network=192.168.14.0
add address=192.168.14.65/26 interface=vlan20 network=192.168.14.64
add address=192.168.14.129/26 interface=vlan30 network=192.168.14.128
add address=192.168.14.193/26 interface=vlan40 network=192.168.14.192

# 5. DHCP Pools, Servers, and Networks
/ip pool
add name=pool-vlan10 ranges=192.168.14.2-192.168.14.62
add name=pool-vlan20 ranges=192.168.14.66-192.168.14.126
add name=pool-vlan30 ranges=192.168.14.130-192.168.14.190
add name=pool-vlan40 ranges=192.168.14.194-192.168.14.254

/ip dhcp-server
add address-pool=pool-vlan10 interface=vlan10 name=dhcp-vlan10 disabled=no
add address-pool=pool-vlan20 interface=vlan20 name=dhcp-vlan20 disabled=no
add address-pool=pool-vlan30 interface=vlan30 name=dhcp-vlan30 disabled=no
add address-pool=pool-vlan40 interface=vlan40 name=dhcp-vlan40 disabled=no

/ip dhcp-server network
add address=192.168.14.0/26 dns-server=8.8.8.8,1.1.1.1 gateway=192.168.14.1
add address=192.168.14.64/26 dns-server=8.8.8.8,1.1.1.1 gateway=192.168.14.65
add address=192.168.14.128/26 dns-server=8.8.8.8,1.1.1.1 gateway=192.168.14.129
add address=192.168.14.192/26 dns-server=8.8.8.8,1.1.1.1 gateway=192.168.14.193

# 6. Bridge Ports (Direct Access Ports & 802.1Q Trunks) and VLAN Filtering
/interface bridge port
add bridge=bridge1 interface=ether4 pvid=10 comment="Core-Access-VLAN10"
add bridge=bridge1 interface=ether5 pvid=20 comment="Core-Access-VLAN20"
add bridge=bridge1 interface=ether6 pvid=30 comment="Core-Access-VLAN30"
add bridge=bridge1 interface=ether7 pvid=40 comment="Core-Access-VLAN40"
add bridge=bridge1 interface=ether24 comment="Trunk-Floor1"
add bridge=bridge1 interface=ether8 comment="Trunk-Floor2"
add bridge=bridge1 interface=ether9 comment="Trunk-Floor3"
add bridge=bridge1 interface=ether10 comment="Trunk-Floor4"

/interface bridge vlan
add bridge=bridge1 tagged=bridge1,ether24,ether8,ether9,ether10 untagged=ether4 vlan-ids=10
add bridge=bridge1 tagged=bridge1,ether24,ether8,ether9,ether10 untagged=ether5 vlan-ids=20
add bridge=bridge1 tagged=bridge1,ether24,ether8,ether9,ether10 untagged=ether6 vlan-ids=30
add bridge=bridge1 tagged=bridge1,ether24,ether8,ether9,ether10 untagged=ether7 vlan-ids=40

/interface bridge set bridge1 vlan-filtering=yes
