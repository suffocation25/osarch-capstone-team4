# Pixel Steppe Studio | Hardware standard

Variant 2 · Team 4 · Milestone 2 · Prices checked 27 December 2026

**Proposed purchase: 8,598,090 KZT** for 15 complete desks, a dedicated Ubuntu host, an external backup drive and a 24-port switch. This is a procurement estimate for the physical studio. The lab inventory reports the actual virtual machines separately.

## 1. What each team gets

Each desk includes one Samsung 24-inch Full HD IPS monitor and a wired Logitech keyboard and mouse. Windows prices include one Pro OEM licence per Windows desk. Both tower models ship without an OS.

| Role | Desks | Tower and OS | KZT per desk | Total KZT |
|---|---:|---|---:|---:|
| Web developers | 7 | A · Ubuntu Desktop LTS | 422,980 | 2,960,860 |
| Designers | 4 | B · Windows 11 Pro | 763,870 | 3,055,480 |
| Project managers | 2 | A · Windows 11 Pro | 525,970 | 1,051,940 |
| Sales manager | 1 | A · Windows 11 Pro | 525,970 | 525,970 |
| Founder | 1 | A · Windows 11 Pro | 525,970 | 525,970 |
| **All desks** | **15** | | | **8,120,220** |

- **Developers** use the same Ubuntu release and toolchain to reproduce staging issues locally. Tower A covers an editor, browser, Git and a small development stack. Pilot the heaviest project before ordering seven machines. If containers cause sustained swapping, price a 32 GB upgrade first.
- **Designers** keep Windows for their existing workflow. Tower B doubles memory and roughly doubles local storage for layered assets, caches and concurrent applications. Its dedicated GPU supports accelerated effects. For browser-only design work, test Tower A with a representative file before paying the premium. The display targets web work. Colour-critical print work needs a separate display review.
- **Project managers** review staging builds while using video calls and issue trackers. **Sales** demonstrates those builds in a browser. **The founder** reviews project status and budgets. These four desks share one Windows configuration so a replacement machine can serve any of the three roles.

## 2. Vendor quotes and purchase quantities

All rows use the online price in KZT observed on 27 December 2026. Links to catalogues include a model or stock code for lookup. Confirm branch stock, quantities and final quotes before purchase.

| Item | Vendor and listing | Qty | Unit KZT | Extended KZT |
|---|---|---:|---:|---:|
| A · WW-KZ i5-14400, 16 GB DDR5, 512 GB SSD | [Shop.kz 186762](https://shop.kz/offer/kompyuter-ofisnyy-ww-kz-intel-core-i5-14400-512-gb-ssd-16-gb-ddr-5/) | 12 | 362,490 | 4,349,880 |
| B · WW-KZ i5-14400, 32 GB DDR4, 1 TB SSD, RTX 3050 6 GB | [Shop.kz 200052](https://shop.kz/offer/kompyuter-igrovoy-ww-kz-intel-core-i5-14400-rtx-3050-6-gb-1-tb-ssd-32-gb-ddr-4/) | 4 | 600,390 | 2,401,560 |
| Samsung Essential G3 LS24HG310EIXCI | [Shop.kz 199987](https://shop.kz/offer/monitor-24-samsung-essential-g3-g310-ls24hg310eixci-black/) | 15 | 47,500 | 712,500 |
| Logitech MK120 USB set | [Sulpak 920-002561](https://www.sulpak.kz/f/klaviaturiy/almaty/1210_115-6686_1) | 15 | 12,990 | 194,850 |
| Windows 11 Pro 64-bit OEM, FQC-10548 | [Shop.kz 158797](https://shop.kz/almaty/offers/operatsionnye-sistemy/filter/a_soft_pack-is-oem_prodaetsya_tolko_v_komplekte_s_kompyuterom/apply/) | 8 | 102,990 | 823,920 |
| Ubuntu LTS, 7 desktops and 1 server | No paid support subscription | 8 | 0 | 0 |
| D-Link DGS-1024C/F6/E Gigabit switch | [Shop.kz 194641](https://shop.kz/offers/kommutatory-switch/24-portovye-kommutatory/) | 1 | 52,990 | 52,990 |
| Transcend ESD380C 1 TB USB SSD | [Shop.kz Transcend catalogue](https://shop.kz/almaty/offers/usb-vneshnie-zhestkie-diski/filter/fltr_brand-is-transcend/apply/) | 1 | 62,390 | 62,390 |
| **Total** | | | | **8,598,090** |

Order the eight OEM licences together with their PCs and request installation. The Windows Enterprise Evaluation image used in the lab is excluded from production purchasing. The estimate assumes the office already has a router, Ethernet cabling and meeting equipment. Delivery, labour, application subscriptions and a UPS are outside this estimate.

## 3. Shared infrastructure

The twelfth A tower runs Ubuntu Server at `192.168.56.10` without a permanent monitor. Gitea holds the team's repositories and Nginx serves staging builds. Budget **477,870 KZT** for this tower, the switch and backup SSD. Fifteen desks, the server and one router uplink occupy 17 ports, leaving seven free.

This assumes light internal use with no continuous build workers. A single internal SSD is a downtime risk. Keep scheduled Git backups on the separate external drive, restrict access and test restoration. A permanently attached drive remains exposed to host failure or accidental deletion. Add an off-site copy before relying on this system for production data.

## 4. Cost decisions and acceptance

A uniform fleet of 15 B desks with Windows would cost 11,458,050 KZT before shared infrastructure. The proposed desks save **3,337,830 KZT**. Choosing A for eleven desks saves 2,616,900 KZT and using Ubuntu on seven of them saves a further 720,930 KZT. Confirm developer tool compatibility before committing to Ubuntu.

Before rollout, verify one desk per profile. Open a typical design file, build a project from Gitea and load the staging URL from each desk. Record any exceptions alongside the hardware inventory.

