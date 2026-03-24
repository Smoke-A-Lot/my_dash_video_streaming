# Traffic Control Scenarios

## Reset command (run before each scenario)
sudo tc qdisc del dev eth0 root 2>/dev/null

## Scenario 1 - TBF (Token Bucket Filter)
sudo tc qdisc add dev eth0 root tbf rate 2.5mbit burst 20k latency 50ms

## Scenario 2 - HTB (Hierarchical Token Bucket)
sudo tc qdisc add dev eth0 root handle 1: htb default 10
sudo tc class add dev eth0 parent 1: classid 1:1 htb rate 5mbit burst 20k
sudo tc class add dev eth0 parent 1:1 classid 1:10 htb rate 2.5mbit ceil 5mbit burst 20k
sudo tc qdisc add dev eth0 parent 1:10 handle 10: sfq perturb 10

## Scenario 3 - Traffic Policing (run on Client VM)
sudo tc qdisc add dev eth0 ingress
sudo tc filter add dev eth0 parent ffff: protocol ip u32 match ip src 0.0.0.0/0 police rate 3.5mbit burst 100k drop flowid :1
