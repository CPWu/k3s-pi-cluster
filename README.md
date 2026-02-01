# Raspberry Pi k3s Cluster

Automated deployment of a 4-node k3s cluster on Raspberry Pi 4 using Ansible.

## Prerequisites

- 4x Raspberry Pi 4 (4GB+ RAM recommended)
- Ubuntu Server 22.04 ARM64 flashed on SD cards
- All Pis connected to same network
- Ansible installed on your laptop: `pip install ansible`

## Quick Start

### 1. Initial Discovery (First Time Setup)

After flashing fresh Ubuntu images:

```bash
# Find Pis on your network (they'll have default hostname 'ubuntu')
nmap -sn 192.168.1.0/24 | grep -B 2 "Raspberry"

# Test SSH access (default password: ubuntu)
ssh ubuntu@<pi-ip>
```

### 2. Update Inventory

Edit `ansible/inventories/pi-cluster/hosts.ini` with actual IP addresses of your Pis.

### 3. Run Bootstrap

```bash
cd ansible

# First run - sets up SSH keys, hostnames, basic security
ansible-playbook playbooks/bootstrap.yml -k  # -k prompts for initial SSH password
```

### 4. Deploy Cluster

```bash
# Install k3s cluster
ansible-playbook playbooks/cluster.yml
```

### 5. Access Cluster

```bash
# Kubeconfig is automatically fetched to ~/.kube/pi-cluster-config
export KUBECONFIG=~/.kube/pi-cluster-config
kubectl get nodes
```

## Playbooks

| Playbook | Purpose | When to Run |
|----------|---------|-------------|
| `bootstrap.yml` | Initial Pi setup (SSH, hostname, security) | First time after flashing |
| `cluster.yml` | Install and configure k3s cluster | After bootstrap |
| `reset.yml` | Teardown k3s (for fresh start) | When you need to rebuild |

## Directory Structure

```
ansible/
├── ansible.cfg              # Ansible configuration
├── inventories/
│   └── pi-cluster/
│       ├── hosts.ini        # Node inventory
│       └── group_vars/      # Variable definitions
├── roles/
│   ├── bootstrap/           # Initial SSH & hostname setup
│   ├── os_prep/             # OS configuration for k3s
│   ├── k3s_server/          # Control plane installation
│   └── k3s_agent/           # Worker node installation
└── playbooks/
    ├── bootstrap.yml        # Initial setup
    ├── cluster.yml          # Full cluster deployment
    └── reset.yml            # Cluster teardown
```

## Configuration

Key variables in `inventories/pi-cluster/group_vars/`:

- `all.yml` - Common settings (k3s version, networking, packages)
- `master.yml` - Control plane configuration
- `workers.yml` - Worker node configuration

## Workflow

1. **Flash** Ubuntu Server 22.04 ARM64 to SD cards
2. **Boot** Pis and connect to network
3. **Bootstrap** - Run `bootstrap.yml` to configure SSH and hostnames
4. **Deploy** - Run `cluster.yml` to install k3s
5. **Verify** - Use kubectl to check cluster status

## Troubleshooting

### Can't SSH to Pi
```bash
# Reset SSH keys if you reflashed
ssh-keygen -R <pi-ip>
```

### Reset Cluster
```bash
ansible-playbook playbooks/reset.yml
```

### Check k3s Status
```bash
ansible master -m shell -a "systemctl status k3s"
ansible workers -m shell -a "systemctl status k3s-agent"
```

## Next Steps

- Install MetalLB for LoadBalancer services
- Deploy Longhorn for persistent storage
- Set up GitOps with Flux or ArgoCD
- Configure ingress controller (Traefik/nginx)
- Add monitoring (Prometheus/Grafana)

## Notes

- Default k3s Traefik and ServiceLB are disabled (defined in `group_vars/master.yml`)
- Master node has NoSchedule taint (optional - remove from `master.yml` if you want workloads on master)
- Cluster uses flannel CNI (k3s default)
- All nodes configured with cgroup memory accounting and swap disabled
