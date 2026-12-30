# โปรเจกต์จำลองระบบเครือข่ายองค์กร อาคาร 4 ชั้น (EVE-NG & MikroTik)

โปรเจกต์จำลองระบบเครือข่ายองค์กรแบบ 3 ระดับ (3-Tier Architecture) สำหรับอาคาร 4 ชั้น ออกแบบและทดสอบบน **EVE-NG** โดยใช้ **MikroTik RouterOS (`7.21.5`)** แบ่งเครือข่ายออกเป็น 4 VLAN ด้วยการทำ Subnetting แบบ `/26` เพื่อรองรับอุปกรณ์ผู้ใช้งานได้สูงสุด **240 เครื่อง** ภายใต้โครงสร้าง Core, Distribution และ Access Layer อย่างเป็นระบบ

## ภาพรวมของแล็บ (Lab Overview)

* **แพลตฟอร์มจำลอง:** EVE-NG

* **อุปกรณ์ Core / Distribution / Access:** MikroTik RouterOS จำนวน 21 ตัว (`mikrotik-7.21.5`, 24 พอร์ต Ethernet, 1 vCPU, RAM 256 MB)

* **อุปกรณ์จำลองเครื่องลูกข่าย:** VPCS จำนวน 35 เครื่อง

* **การเชื่อมต่อภายนอก (WAN):** Cloud 1 ตัว (`Net` / `pnet0`)

* **สถาปัตยกรรมเครือข่าย:** Hierarchical 3-Tier Design (Core → Distribution ประจำชั้น → Access ประจำโซน)

* **เทคโนโลยีหลัก:** RouterOS v7 Bridge VLAN Filtering, Inter-VLAN Routing (SVI บน Core Router), DHCP Server และ NAT Masquerade

## แผนผังเครือข่าย (Network Topology)

![Network Topology](diagrams/topology.png)

> *หมายเหตุ: ในขั้นตอนการทดสอบจริง สามารถเปิดเครื่องทดสอบแบบแนวตั้งครบทั้ง 4 ชั้น (เช่น `VPC1-1`, `VPC2-9`, `VPC3-17` และ `VPC4-25`) เพื่อตรวจสอบการเชื่อมต่อทั้ง Intra-VLAN, Inter-VLAN และการออกอินเทอร์เน็ตไปพร้อมกัน โดยช่วยประหยัดทรัพยากร RAM และ CPU ของเครื่องโฮสต์*

## แผนการแบ่ง VLAN และ IP Address (`/26` Subnetting)

การแบ่งวง `192.168.14.0/24` ออกเป็น Subnet `/26` จำนวน 4 วง จะได้ **62 Usable Host IP ต่อ VLAN** (หัก Default Gateway วงละ 1 หมายเลข เหลือ 61 IP สำหรับเครื่องลูกข่าย รวมทั้งหมด **244 IP** รองรับโจทย์ 240 เครื่องได้พอดี)

เมื่อนับรวมทั้ง 4 ชั้น ทุก VLAN (`10`, `20`, `30`, `40`) จะถูกกระจายไปยัง **Access Switch วงละ 4 ตัวเท่ากัน** เพื่อให้สัดส่วนการใช้งาน IP ในแต่ละ Subnet สมดุลกันทั้งอาคาร

| VLAN ID | Network Address | Subnet Mask | Default Gateway | ช่วงแจก DHCP Pool | Broadcast | ชั้น / โซนที่ใช้งาน | 
| ----- | ----- | ----- | ----- | ----- | ----- | ----- | 
| **VLAN 10** | `192.168.14.0/26` | `255.255.255.192` | `192.168.14.1` | `.2 – .62` | `.63` | ชั้น 1, ชั้น 2, ชั้น 3 (×2 โซน) | 
| **VLAN 20** | `192.168.14.64/26` | `255.255.255.192` | `192.168.14.65` | `.66 – .126` | `.127` | ชั้น 1, ชั้น 2, ชั้น 3 (×2 โซน) | 
| **VLAN 30** | `192.168.14.128/26` | `255.255.255.192` | `192.168.14.129` | `.130 – .190` | `.191` | ชั้น 1, ชั้น 2, ชั้น 4 (×2 โซน) | 
| **VLAN 40** | `192.168.14.192/26` | `255.255.255.192` | `192.168.14.193` | `.194 – .254` | `.255` | ชั้น 1, ชั้น 2, ชั้น 4 (×2 โซน) | 

## ตารางการเชื่อมต่อพอร์ต (Port Mapping)

### 1. Core Layer (`MikroTik0`)

| พอร์ตบน Core | อุปกรณ์ปลายทาง | พอร์ตปลายทาง | หน้าที่ / รายละเอียด | 
| ----- | ----- | ----- | ----- | 
| `ether1` | `Net` (`pnet0`) | — | ขา WAN ออกอินเทอร์เน็ต (DHCP Client + NAT) | 
| `ether4` | `VPC` (Core-1) | `eth0` | Access Port (VLAN 10) สำหรับเครื่องทดสอบ / จัดการระบบต่อตรง | 
| `ether5` | `VPC` (Core-2) | `eth0` | Access Port (VLAN 20) สำหรับเครื่องทดสอบ / จัดการระบบต่อตรง | 
| `ether6` | `VPC` (Core-3) | `eth0` | Access Port (VLAN 30) สำหรับเครื่องทดสอบ / จัดการระบบต่อตรง | 
| `ether7` | *(Reserved)* | — | Access Port (VLAN 40) สำรองสำหรับต่อทดสอบบน Core | 
| `ether24` | `Mikrotik1-1` | `ether1` | ลิงก์ 802.1Q Trunk ไปยัง Distribution ชั้น 1 | 
| `ether8` | `Mikrotik2-1` | `ether1` | ลิงก์ 802.1Q Trunk ไปยัง Distribution ชั้น 2 | 
| `ether9` | `Mikrotik3-1` | `ether1` | ลิงก์ 802.1Q Trunk ไปยัง Distribution ชั้น 3 | 
| `ether10` | `Mikrotik4-1` | `ether1` | ลิงก์ 802.1Q Trunk ไปยัง Distribution ชั้น 4 | 

### 2. Distribution & Access Layers (ชั้น 1–4)

สวิตช์ระดับ Distribution (`Mikrotik1-1` ถึง `Mikrotik4-1`) และ Access Switch ทุกตัวทำงานที่ **Layer 2** ด้วยฟีเจอร์ Bridge VLAN Filtering โดยใช้พอร์ต `ether1` เป็น Trunk Uplink และตั้งพอร์ต `ether2`–`ether6` บน Access Switch เป็น Untagged Access Port

| ชั้น | Distribution Switch | พอร์ตฝั่ง Dist. | Access Switch (`ether1` Uplink) | เครื่องลูกข่าย (`ether2` / `ether3`) | Access VLAN (`PVID`) | 
| ----- | ----- | ----- | ----- | ----- | ----- | 
| **ชั้น 1** | `Mikrotik1-1` | `ether2` | `Mikrotik1-21` | `VPC1-1`, `VPC1-2` | VLAN 10 | 
|  |  | `ether3` | `Mikrotik1-23` | `VPC1-3`, `VPC1-4` | VLAN 20 | 
|  |  | `ether4` | `Mikrotik1-24` | `VPC1-5`, `VPC1-6` | VLAN 30 | 
|  |  | `ether5` | `Mikrotik1-25` | `VPC1-7`, `VPC1-8` | VLAN 40 | 
| **ชั้น 2** | `Mikrotik2-1` | `ether2` | `Mikrotik2-26` | `VPC2-9`, `VPC2-10` | VLAN 10 | 
|  |  | `ether3` | `Mikrotik2-27` | `VPC2-11`, `VPC2-12` | VLAN 20 | 
|  |  | `ether4` | `Mikrotik2-28` | `VPC2-13`, `VPC2-14` | VLAN 30 | 
|  |  | `ether5` | `Mikrotik2-29` | `VPC2-15`, `VPC2-16` | VLAN 40 | 
| **ชั้น 3** | `Mikrotik3-1` | `ether2` | `Mikrotik3-30` | `VPC3-17`, `VPC3-18` | VLAN 10 | 
|  |  | `ether3` | `Mikrotik3-31` | `VPC3-19`, `VPC3-20` | VLAN 10 | 
|  |  | `ether4` | `Mikrotik3-32` | `VPC3-21`, `VPC3-22` | VLAN 20 | 
|  |  | `ether5` | `Mikrotik3-34` | `VPC3-23`, `VPC3-24` | VLAN 20 | 
| **ชั้น 4** | `Mikrotik4-1` | `ether2` | `Mikrotik4-35` | `VPC4-25`, `VPC4-26` | VLAN 30 | 
|  |  | `ether3` | `Mikrotik4-36` | `VPC4-27`, `VPC4-28` | VLAN 30 | 
|  |  | `ether4` | `Mikrotik4-37` | `VPC4-29`, `VPC4-30` | VLAN 40 | 
|  |  | `ether5` | `Mikrotik4-38` | `VPC4-31`, `VPC4-32` | VLAN 40 | 

## โครงสร้างไฟล์ใน Repository

```text
.
├── README.md
├── lab01.unl                                 # ไฟล์โครงสร้าง Topology ของ EVE-NG
├── diagrams/
│   └── topology.png                          # ภาพแผนผังเครือข่าย
├── configs/
│   ├── core/
│   │   └── MikroTik0.rsc                     # คอนฟิก Core Router (SVI, DHCP, NAT, Trunk)
│   ├── floor1/
│   │   ├── Mikrotik1-1.rsc                   # Distribution ชั้น 1
│   │   └── Mikrotik1-21..25.rsc              # Access Switch ชั้น 1 (4 ตัว)
│   ├── floor2/
│   │   ├── Mikrotik2-1.rsc                   # Distribution ชั้น 2
│   │   └── Mikrotik2-26..29.rsc              # Access Switch ชั้น 2 (4 ตัว)
│   ├── floor3/
│   │   ├── Mikrotik3-1.rsc                   # Distribution ชั้น 3
│   │   └── Mikrotik3-30..34.rsc              # Access Switch ชั้น 3 (4 ตัว)
│   └── floor4/
│       ├── Mikrotik4-1.rsc                   # Distribution ชั้น 4
│       └── Mikrotik4-35..38.rsc              # Access Switch ชั้น 4 (4 ตัว)
└── screenshots/
    ├── 01-dhcp-internet-vlan10-30.png        # ผลทดสอบ DHCP & ออกเน็ต (VLAN 10, 30)
    ├── 02-intra-inter-vlan-ping.png          # ผลทดสอบ Ping ภายในและข้าม VLAN
    ├── 03-dhcp-ping-vlan20-40.png            # ผลทดสอบ DHCP, ออกเน็ต & Ping (VLAN 20, 40)
    ├── 04-core-dhcp-leases.png               # ตาราง DHCP Leases บน Core Router
    ├── 05-core-bridge-vlan.png               # ตาราง Bridge VLAN Filtering บน Core Router
    └── 06-core-routing-table.png             # ตาราง Routing Table บน Core Router
```

## การตรวจสอบและทดสอบระบบ (Verification & Testing)

- [x] **ทดสอบการแจก IP ผ่าน DHCP:** รันคำสั่ง `dhcp` บนเครื่อง VPCS ในแต่ละ VLAN (`10`–`40`) เพื่อยืนยันว่าได้รับ IP และ Default Gateway ตรงตามช่วง `192.168.14.0/26`–`.192/26`
- [x] **ทดสอบการเชื่อมต่อภายใน VLAN เดียวกัน (Intra-VLAN):** ทดสอบ `ping` ระหว่างเครื่องที่อยู่ VLAN เดียวกันแต่ต่างชั้น (เช่น `VPC1-1` → `VPC2-9` และ `VPC2-9` → `VPC3-17` ใน VLAN 10)
- [x] **ทดสอบการเชื่อมต่อข้าม VLAN (Inter-VLAN Routing):** ทดสอบ `ping` ข้ามวง VLAN ผ่าน `MikroTik0` (เช่น `VPC3-17` ใน VLAN 10 ↔ `VPC4-25` ใน VLAN 30 และ `VPC3-21` ใน VLAN 20 → `VPC1-1` ใน VLAN 10)
- [x] **ทดสอบการออกอินเทอร์เน็ต (Outbound WAN):** ทดสอบ `ping 8.8.8.8` จากเครื่อง VPCS เพื่อยืนยันการทำงานของ NAT Masquerade และ DNS ผ่าน `MikroTik0` (`ether1` → `pnet0`)

### หลักฐานผลการทดสอบ (Test Evidence)

#### 1. การรับ IP ผ่าน DHCP และออกอินเทอร์เน็ต (VLAN 10 & VLAN 30)
![DHCP and Internet Test VLAN 10 and 30](screenshots/01-dhcp-internet-vlan10-30.png)

#### 2. การทดสอบ Ping ภายใน VLAN (Intra-VLAN) และข้าม VLAN (Inter-VLAN)
![Intra-VLAN and Inter-VLAN Ping Test](screenshots/02-intra-inter-vlan-ping.png)

#### 3. การรับ IP ผ่าน DHCP, ออกอินเทอร์เน็ต และ Ping ข้าม VLAN (VLAN 20 & VLAN 40)
![DHCP and Ping Test VLAN 20 and 40](screenshots/03-dhcp-ping-vlan20-40.png)

#### 4. การตรวจสอบสถานะบน Core Router (`MikroTik0`)
- **ตาราง DHCP Leases (`/ip/dhcp-server/lease/print`):**

![Core Router DHCP Leases](screenshots/04-core-dhcp-leases.png)

- **ตาราง Bridge VLAN Filtering (`/interface/bridge/vlan/print`):**

![Core Router Bridge VLAN](screenshots/05-core-bridge-vlan.png)

- **ตาราง Routing Table (`/ip/route/print`):**

![Core Router Routing Table](screenshots/06-core-routing-table.png)

## แนวทางการพัฒนาต่อยอดและความปลอดภัย (Security & Production Considerations)

* **การเข้ารหัสการจัดการอุปกรณ์:** ในแล็บจำลองนี้ใช้ Telnet สำหรับเข้า Console ทดสอบเบื้องต้น แต่หากนำไปใช้งานจริง (Production) ควรปิด Telnet และเปลี่ยนมาใช้ **SSH** โดยจำกัดสิทธิ์ให้เข้าถึงได้เฉพาะจาก Management VLAN เท่านั้น

* **การทำ VLAN Pruning บนลิงก์ Core → Distribution:** ปัจจุบัน Distribution Switch ทุกตัวได้จำกัด VLAN บนพอร์ตขาลงไปยัง Access Switch แล้ว และสามารถทำ VLAN Pruning เพิ่มเติมบน Core Router (`MikroTik0`) เพื่อให้ลิงก์ไปยังชั้น 3 (`ether9`) ส่งผ่านเฉพาะ VLAN 10, 20 และชั้น 4 (`ether10`) ส่งผ่านเฉพาะ VLAN 30, 40 เพื่อลดทราฟฟิก Broadcast ที่ไม่จำเป็น

* **ระบบสำรองและการเฝ้าระวัง (Redundancy & Monitoring):** สามารถต่อยอดเพิ่มลิงก์สำรอง (LACP/RSTP) ระหว่าง Core และ Distribution รวมถึงกำหนด Management IP ให้สวิตช์แต่ละตัวเพื่อรองรับการทำ Monitoring ผ่าน ICMP/SNMP ในอนาคต
