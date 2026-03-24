# DASH Video Streaming Project

## Overview
This project implements Dynamic Adaptive Streaming over HTTP (DASH)
using two Kali Linux VMs (Server and Client) connected over a network.
Traffic control scenarios are applied to emulate network conditions
and measure Quality of Experience (QoE) using MOS scoring.

## Project Structure
```
DASH-Video-Streaming/
├── server-setup/          # Server installation scripts
├── client-setup/          # Client setup and player files
├── dash-output/           # DASH manifests and segments
├── tc-scenarios/          # Traffic control scripts
├── iperf-results/         # iPerf test results
├── screenshots/           # Project screenshots
└── report/                # MOS scores and QoE analysis
```

## Requirements
- Oracle VirtualBox
- 2x Kali Linux VMs (Server + Client)
- ffmpeg
- Apache2
- iperf3
- dash.js player

## Installation & Deployment

### Server VM Setup
```bash
sudo apt update
sudo apt install ffmpeg apache2 iperf3 -y
chmod +x server-setup/server_setup.sh
./server-setup/server_setup.sh
```

### Client VM Setup
```bash
sudo apt install apache2 iperf3 firefox-esr -y
sudo mkdir -p /var/www/html/player
sudo cp client-setup/index.html /var/www/html/player/
sudo systemctl start apache2
firefox http://localhost/player/index.html
```

### Traffic Control Scenarios
```bash
chmod +x tc-scenarios/tc_scenarios.sh
sudo ./tc-scenarios/tc_scenarios.sh
```

## Video URLs
- Video 1: http://SERVER_IP/dash/video1/manifest.mpd
- Video 2: http://SERVER_IP/dash/video2/manifest.mpd
- Player:  http://CLIENT_IP/player/index.html

## TC Scenarios
| Scenario | Type | Parameters |
|---|---|---|
| TBF | Egress Server | 2.5Mbps rate, 20K burst, 50ms latency |
| HTB | Egress Server | 2.5Mbps guaranteed, 5Mbps max, 20K burst |
| Policing | Ingress Client | Drop at 3.5Mbps |

## MOS Results Summary
| Scenario | MOS Score | Quality |
|---|---|---|
| Baseline | 5 | Excellent |
| TBF |      [5] | [Excelent] |
| HTB |      [4] | [Good] |
| Policing | [3] | [Fair] |

## References
- ITU-T BT.500: https://www.itu.int/rec/R-REC-BT.500
- DASH Players: https://bitmovin.com/mpeg-dash-open-source-player-tools
- Traffic Control: https://tldp.org/HOWTO/Traffic-Control-HOWTO/intro.html
