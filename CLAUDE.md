# claude.md
**Project Context: Automated Raspberry Pi 4 k3s Cluster Using Ansible**

## Overview
This repository contains infrastructure‑as‑code for provisioning a **4‑node Raspberry Pi 4 k3s cluster** using **Ansible**, with my **laptop as the control machine**. The goal is a fully reproducible workflow where I can reflash the Pis, plug them in, and run Ansible to produce a working cluster with minimal manual steps.

This file provides Claude with the persistent context and expectations needed to assist with design, implementation, and iteration.

---

## Objectives

### **1. Local Initialization (Laptop → Pis)**
- Discover Pis on the LAN
- Push SSH keys
- Assign hostnames
- Configure static IPs or DHCP reservations
- Generate or update the Ansible inventory

### **2. OS Preparation (Ansible)**
- Update packages
- Enable container‑friendly kernel settings (cgroups, sysctl, swap off)
- Install dependencies required by k3s
- Apply a minimal security baseline (SSH hardening, user setup)

### **3. Cluster Setup**
- Install **k3s server** on one Pi (control plane)
- Install **k3s agents** on the remaining Pis
- Securely distribute the join token
- Configure storage (local-path or Longhorn)
- Configure networking (default flannel or alternative CNI)

### **4. Post‑Cluster Automation**
- Install common add‑ons (Traefik, metrics-server, kube-vip, MetalLB, etc.)
- Fetch kubeconfig to my laptop
- Validate cluster health

---

## What I Expect From Claude
Claude should help me:
- Design and refine the Ansible directory structure
- Create roles for bootstrap, OS prep, k3s server, and k3s agents
- Write idempotent, clean, reviewer‑friendly YAML
- Propose secure token distribution patterns
- Suggest improvements to maintainability and reproducibility
- Provide explanations of tradeoffs (e.g., kube-vip vs MetalLB)
- Optionally help integrate GitOps (Flux/ArgoCD)

Claude should avoid:
- Overly complex solutions
- Vendor‑specific Pi tooling unless necessary
- Monolithic playbooks

---

## Constraints & Preferences
- OS: **Ubuntu Server 22.04 ARM64** on all Pis
- Prefer **Ansible roles** over large playbooks
- Prefer **minimal, reproducible, declarative** automation
- Keep YAML clean and reviewer‑friendly
- Avoid unnecessary abstraction unless it improves clarity
- Assume a single control-plane node unless I explicitly request HA

## Learning & Exploration Priorities
- I want to learn Cilium and eBPF networking
- I want to understand Kubernetes CNIs beyond flannel
- I want to explore overlay vs native routing models
- I want to understand how k3s integrates with external CNIs


---

## Suggested Repository Layout

ansible/
  inventories/
    pi-cluster/
      hosts.ini
      group_vars/
        all.yml
        master.yml
        workers.yml
  roles/
    bootstrap/
    os_prep/
    k3s_server/
    k3s_agent/
  playbooks/
    bootstrap.yml
    cluster.yml
    reset.yml

---

## Deliverables Claude May Generate
- Role skeletons
- Playbook examples
- Inventory templates
- Secure token distribution strategies
- Commands to run from my laptop
- Optional diagrams or workflow descriptions
- Optional GitOps integration patterns

---

## Style Expectations
- Clear, concise explanations
- YAML that is readable and maintainable
- Idempotent Ansible tasks
- Explicit assumptions
- No unnecessary magic
