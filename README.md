# Raspberry Pi k3s Cluster (Ansible‑Driven, Fully Idempotent)

This repository automates the provisioning of a **4‑node Raspberry Pi 4 k3s cluster** using **Ansible**.
The workflow is fully **declarative**, **idempotent**, and designed for repeatable cluster rebuilds with minimal manual steps.

**Status**: ✅ Production-ready – Fully tested and validated on 4-node Raspberry Pi 4 cluster with Cilium CNI

---

## 🚀 Cluster Lifecycle

The cluster is built through a clear sequence of phases:

1. **bootstrap** – initial SSH access, hostname alignment, base identity
2. **os_prep** – kernel, cgroups, swap, packages, SSH hardening
3. **k3s_server** – control plane installation
4. **k3s_agents** – worker node join
5. **cilium** – Cilium CNI installation
6. **fetch_kubeconfig** – kubeconfig pulled to your laptop
7. **verify_cluster** – health checks (nodes + pods)
8. **cloudflare_tunnel** (optional) – secure external access via Cloudflare Tunnel

All phases are **idempotent** and safe to re‑run.

---

## 📦 Prerequisites

- Raspberry Pi 4 (4GB+ recommended), running **Ubuntu Server 22.04 ARM64**
- All nodes connected to the same LAN
- Ansible installed on your laptop  

    pip install ansible

- SSH key available for Ansible to push during bootstrap

---

## 🗂 Inventory Setup

Edit:

    ansible/inventories/pi-cluster/hosts.ini

Define:

- `controlplane`
- `dataplane01`
- `dataplane02`
- `dataplane03`

Cluster‑wide settings live in:

    ansible/inventories/pi-cluster/group_vars/all.yml

---

## 🧹 First‑Time Bootstrap

Run once after flashing fresh Ubuntu images:

    cd ansible
    ansible-playbook -i inventories/pi-cluster/hosts.ini playbooks/bootstrap.yml -k

`-k` prompts for the default Ubuntu password.

Bootstrap performs:

- SSH key installation  
- Hostname alignment  
- `/etc/hosts` population  
- Basic identity setup  

---

## 🏗 Deploy the Cluster

    ansible-playbook -i inventories/pi-cluster/hosts.ini playbooks/main.yml

This runs the full lifecycle:

    bootstrap → os_prep → k3s_server → k3s_agents → cilium → kubeconfig → verify

---

## 🔑 Access the Cluster

Your kubeconfig is fetched automatically:

    ~/.kube/pi-cluster-config

Use it:

    export KUBECONFIG=~/.kube/pi-cluster-config
    kubectl get nodes

---

## 🔍 Verification

You can re-run verification at any time:

    ansible-playbook -i inventories/pi-cluster/hosts.ini playbooks/main.yml --tags verify

This checks:

- Node readiness
- System pod health

---

## 🌐 Cloudflare Tunnel (Optional)

Expose cluster services securely via Cloudflare Tunnel with identity-gated access:

1. Create a `.env` file in the project root:

    ```bash
    CF_ACCOUNT_ID=your-account-id
    CF_API_TOKEN=your-api-token
    CF_ZONE_ID=your-zone-id
    CF_DOMAIN=yourdomain.com
    TUNNEL_NAME=k3s-cluster
    ```

2. Deploy the tunnel:

    ```bash
    ./scripts/deploy-cloudflare-tunnel.sh
    ```

This installs `cloudflared` on the control plane and creates tunnel ingress rules for:
- k3s API server (`k3s-api.yourdomain.com`)
- Future services (ArgoCD UI, Hubble UI, etc.)

You can customize ingress rules in `ansible/roles/cloudflare_tunnel/defaults/main.yml`.

---

## 🧨 Reset / Teardown

To remove k3s cleanly from all nodes:

    ansible-playbook -i inventories/pi-cluster/hosts.ini playbooks/reset_cluster.yml

This removes:

- k3s binaries  
- k3s services  
- k3s data directories  
- CNI state  

Nodes remain bootstrapped and ready for a fresh `main.yml` run.

---

## 📁 Repository Structure

    ansible/
    ├── ansible.cfg
    ├── inventories/
    │   └── pi-cluster/
    │       ├── hosts.ini
    │       └── group_vars/
    │           ├── all.yml
    │           ├── master.yml
    │           └── workers.yml
    ├── roles/
    │   ├── bootstrap/
    │   ├── os_prep/
    │   ├── k3s_server/
    │   ├── k3s_agent/
    │   ├── cilium/
    │   └── cloudflare_tunnel/
    └── playbooks/
        ├── bootstrap.yml
        ├── main.yml
        ├── reset_cluster.yml
        ├── verify_cluster.yml
        └── deploy_cloudflare_tunnel.yml
    scripts/
    └── deploy-cloudflare-tunnel.sh

---

## 🧭 Design Principles

This project follows:

- **Idempotency** – every role converges cleanly  
- **Single source of truth** – cluster settings live in `group_vars`  
- **Minimalism** – each playbook does one thing  
- **Predictability** – lifecycle is explicit and ordered  
- **Reviewer‑friendly YAML** – no magic, no hidden behavior  

---

## 📈 Next Steps (Optional Enhancements)

- **GitOps with ArgoCD** – Now possible with Cloudflare Tunnel for external access
- **Hubble UI** – Cilium observability and traffic visualization
- MetalLB for LoadBalancer services
- Longhorn or OpenEBS for storage
- Prometheus/Grafana monitoring stack
- Cloudflare Access policies for fine-grained service authentication  

---

## 📚 Additional Documentation

- `docs/architecture.md` – high‑level architecture
- `docs/lifecycle.md` – detailed lifecycle phases
- `docs/networking.md` – Cilium CNI and WiFi interface configuration
- `docs/diagrams.md` – topology and flow diagrams
- `CONTRIBUTING.md` – development workflow and contribution guidelines
