# Traffic Control Scenarios Script

INTERFACE="eth0"

reset_tc() {
    echo "Resetting TC rules..."
    sudo tc qdisc del dev $INTERFACE root 2>/dev/null
    sudo tc qdisc del dev $INTERFACE ingress 2>/dev/null
    echo "TC rules cleared"
}

apply_tbf() {
    echo "Applying TBF - 2.5Mbps rate, 20K burst, 50ms latency"
    reset_tc
    sudo tc qdisc add dev $INTERFACE root tbf rate 2.5mbit burst 20k latency 50ms
    echo "TBF applied successfully"
    sudo tc qdisc show dev $INTERFACE
}

apply_htb() {
    echo "Applying HTB - 2.5Mbps guaranteed, 5Mbps max"
    reset_tc
    sudo tc qdisc add dev $INTERFACE root handle 1: htb default 10
    sudo tc class add dev $INTERFACE parent 1: classid 1:1 htb rate 5mbit burst 20k
    sudo tc class add dev $INTERFACE parent 1:1 classid 1:10 htb rate 2.5mbit ceil 5mbit burst 20k
    sudo tc qdisc add dev $INTERFACE parent 1:10 handle 10: sfq perturb 10
    echo "HTB applied successfully"
    sudo tc qdisc show dev $INTERFACE
    sudo tc class show dev $INTERFACE
}

apply_policing() {
    echo "Applying Traffic Policing - drop at 3.5Mbps"
    sudo tc qdisc del dev $INTERFACE ingress 2>/dev/null
    sudo tc qdisc add dev $INTERFACE ingress
    sudo tc filter add dev $INTERFACE parent ffff: protocol ip u32 \
        match ip src 0.0.0.0/0 police rate 3.5mbit burst 100k drop flowid :1
    echo "Policing applied successfully"
    sudo tc filter show dev $INTERFACE parent ffff:
}

# Menu
echo "TC Scenario Manager"
echo "1. Apply TBF"
echo "2. Apply HTB"
echo "3. Apply Policing"
echo "4. Reset all rules"
read -p "Choose scenario (1-4): " choice

case $choice in
    1) apply_tbf ;;
    2) apply_htb ;;
    3) apply_policing ;;
    4) reset_tc ;;
    *) echo "Invalid choice" ;;
esac
