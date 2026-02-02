# Architecture Overview

This project automates a Raspberry Pi k3s cluster using Ansible.  
The architecture has two layers:

---

## 1. Cluster Architecture

    +-------------------+        +-------------------+
    |   controlplane    |        |   dataplane01     |
    |  k3s server       |        |  k3s agent        |
    +-------------------+        +-------------------+

    +-------------------+        +-------------------+
    |   dataplane02     |        |   dataplane03     |
    |  k3s agent        |        |  k3s agent        |
    +-------------------+        +-------------------+

- Single control plane  
- Three worker nodes  
- Cilium CNI  
- kube-proxy disabled  
- Traefik disabled  
- ServiceLB disabled  

---

## 2. Automation Architecture

    bootstrap → os_prep → k3s_server → k3s_agents → cilium → kubeconfig → verify

Each phase is:

- A separate playbook  
- A separate role  
- Idempotent  
- Declarative  

---

## Key Design Choices

### Idempotency

Every role converges cleanly.  
You can run `main.yml` repeatedly without breaking the cluster.

### Single Source of Truth

All configuration lives in:

    ansible/inventories/pi-cluster/group_vars/all.yml

### Minimalism

Each role does one thing.  
Each playbook orchestrates one role.

### Predictability

The lifecycle is explicit and ordered.

---

## Networking

- Cilium CNI  
- eBPF dataplane  
- kube-proxy replacement  
- Pod CIDR and Service CIDR defined in `group_vars/all.yml`

---

## Storage

- No default storage class  
- Ready for Longhorn or OpenEBS
