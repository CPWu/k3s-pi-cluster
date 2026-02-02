# Cluster Lifecycle

This document explains the full lifecycle executed by `playbooks/main.yml`.

---

## 1. bootstrap

- Installs SSH keys  
- Sets hostnames  
- Populates `/etc/hosts`  
- Ensures Python is available  

Runs once per node after flashing.

---

## 2. os_prep

- Installs required packages  
- Enables cgroups  
- Disables swap  
- Hardens SSH  
- Ensures kernel flags  

Safe to re-run anytime.

---

## 3. k3s_server

- Downloads k3s installer  
- Installs control plane  
- Ensures service is running  
- Reads cluster token  
- Reads kubeconfig  

Idempotent: skips install if k3s is already present.

---

## 4. k3s_agents

- Reads server token  
- Installs k3s agent  
- Joins cluster  
- Ensures service is running  

Idempotent: skips install if agent is already present.

---

## 5. cilium

- Downloads Cilium CLI  
- Renders values file  
- Installs Cilium (only if not already installed)  

Idempotent: checks `cilium status` before installing.

---

## 6. fetch_kubeconfig

- Pulls kubeconfig from control plane  
- Writes to `~/.kube/pi-cluster-config`

---

## 7. verify_cluster

- `kubectl get nodes`  
- `kubectl get pods -A`  

Purely observational.

---

## 8. reset_cluster (optional)

- Stops k3s services  
- Runs uninstall scripts  
- Removes binaries and data directories  

Leaves nodes ready for a fresh deploy.
