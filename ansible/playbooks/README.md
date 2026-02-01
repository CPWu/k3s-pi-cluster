# Playbooks Overview

This directory contains the three lifecycle playbooks used to manage the Raspberry Pi k3s cluster.  
Each playbook is intentionally minimal and delegates all real logic to roles.

---

## 1. `bootstrap.yml`
Prepares freshly flashed Raspberry Pi nodes so they can be managed by Ansible.

**Targets:** `bootstrap` inventory group  
**Requires:** SSH reachability (password or temporary key)  
**Does:**
- Installs Python if missing  
- Pushes SSH keys  
- Sets hostnames  
- Configures networking  
- Prepares nodes for fact gathering  
- Ensures nodes are ready for the cluster phase  

**Does NOT:**
- Install k3s  
- Modify cluster state  
- Touch already‑configured nodes  

---

## 2. `cluster.yml`
Builds the entire k3s cluster after bootstrap is complete.

**Targets:**  
- `all` → OS prep  
- `master` → k3s server  
- `workers` → k3s agents  

**Does:**
- Applies OS hardening and prerequisites  
- Installs k3s server on the control plane  
- Generates and distributes the join token  
- Installs k3s agents on worker nodes  

**Does NOT:**
- Discover hosts  
- Reset or wipe nodes  
- Modify networking outside k3s  

---

## 3. `reset.yml`
Removes k3s from all nodes so the cluster can be rebuilt cleanly.

**Targets:** `all`  
**Does:**
- Stops k3s  
- Removes k3s data directories  
- Leaves OS intact  

**Does NOT:**
- Reinstall OS  
- Remove users or SSH keys  
- Undo bootstrap configuration  

---

## Usage

Typical lifecycle:

```bash
ansible-playbook playbooks/bootstrap.yml
ansible-playbook playbooks/cluster.yml
# ... use the cluster ...
ansible-playbook playbooks/reset.yml
