# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [0.2.0] - 2026-02-02

### Summary
Full cluster automation now tested and validated end-to-end. Successfully deploys 4-node k3s cluster with Cilium CNI, replacing Flannel with eBPF-based networking. All roles are production-ready and idempotent.

### Added

#### Cilium CNI Integration
- **New `cilium` role**: Replaces k3s default Flannel CNI with Cilium for eBPF-based networking
  - Installs Cilium CLI (ARM64) on control plane
  - Uses `cilium install` command for installation (simpler than Helm charts)
  - Sets `k8sServiceHost` to control plane's `node_ip` for correct API server addressing
  - Idempotency check via `helm list` to skip if already installed
- **Cilium configuration in `group_vars/all.yml`**: Cluster-wide Cilium version (v1.16.3)
- **`cilium.yml` playbook**: Dedicated playbook for CNI installation after control plane is ready

#### Modular Playbook Architecture
- **`main.yml`**: Master orchestration playbook that imports all lifecycle phases in order
- **`install_k3s_server.yml`**: Control plane installation (separated from cluster.yml)
- **`install_k3s_agents.yml`**: Worker join phase (separated from cluster.yml)
- **`fetch_kubeconfig.yml`**: Kubeconfig retrieval and local configuration (extracted from k3s_server role)
- **`verify_cluster.yml`**: Post-deployment health checks (node readiness, pod status)
- **`reset_cluster.yml`**: Clean teardown playbook for cluster rebuilds
- **Deleted old playbooks**: Removed `cluster.yml` and `reset.yml` in favor of modular structure

#### Documentation
- **`docs/architecture.md`**: High-level cluster architecture and component overview
- **`docs/lifecycle.md`**: Detailed explanation of each deployment phase
- **`docs/networking.md`**: Cilium networking configuration and WiFi interface handling
- **`docs/diagrams.md`**: Topology and flow diagrams
- **`CONTRIBUTING.md`**: Contribution guidelines and development workflow

#### Templates
- **`k3s_agent/templates/k3s-agent.service.j2`**: Jinja2 template for k3s-agent systemd service environment configuration

### Changed

#### k3s Server Role (Major Refactor)
- **Removed kubeconfig fetching logic**: Moved to dedicated `fetch_kubeconfig.yml` playbook (separation of concerns)
- **Removed API readiness polling**: Verification now handled by `verify_cluster.yml` playbook
- **Simplified to fact-based pattern**: Role now only installs k3s and sets facts for downstream consumption
  - Reads cluster token from `/var/lib/rancher/k3s/server/node-token`
  - Reads kubeconfig from `/etc/rancher/k3s/k3s.yaml`
  - Sets `k3s_token` and `kubeconfig_content` facts for other roles/playbooks
- **Updated k3s server flags** (in `k3s_server/defaults/main.yml`):
  - `--flannel-backend=none`: Disables Flannel to allow Cilium CNI
  - `--disable-network-policy`: Delegates network policy enforcement to Cilium
  - `--disable traefik`: No default ingress controller
  - `--disable servicelb`: No default LoadBalancer (prepare for MetalLB)
  - Uses `{{ node_ip }}` variable for `--node-ip` and `--tls-san` consistency

#### k3s Agent Role (Major Refactor)
- **Token delegation pattern**: Reads token from control plane using `delegate_to: controlplane` and `run_once: true` (cleaner than hostvars lookup)
- **Jinja2 template approach**: Uses `k3s-agent.service.j2` template for systemd service configuration (replaces inline copy with content)
- **WiFi interface handling**: Forces `wlan0` as primary interface for Pi clusters running over WiFi
  - Sets `K3S_NODE_IP`, `K3S_NODE_EXTERNAL_IP`, `K3S_FLANNEL_IFACE`, and `K3S_KUBELET_ARGS` to use `wlan0`
  - **Critical operational note added**: Documents why `FLANNEL_IFACE=wlan0` is required even with Cilium (k3s and Cilium inherit interface selection from this variable; without it, BPF programs attach to eth0 and nodes stay NotReady)
- **Idempotent configuration updates**: Template always evaluated (even if k3s-agent already installed) to ensure drift correction
- **Cleaner install logic**: Uses `creates:` argument with shell installer for true idempotency
- **Enhanced handlers**: Added `reload systemd` and `restart k3s-agent` handlers for proper service management

#### Configuration Architecture
- **Enhanced `group_vars/all.yml`**: Added cluster-wide infrastructure settings
  - `os_packages`: Expanded package list with CA certificates and apt transport tools
  - `node_ip`: Reusable variable for node IP addressing (uses `ansible_host`)
  - `ssh_public_key_path`: Centralized SSH key path for bootstrap role
- **Maintained minimal `master.yml` and `workers.yml`**: Still use single `node_role` variable for clarity

#### Documentation
- **Overhauled README.md**: Completely rewritten to reflect modular playbook architecture
  - Documents full lifecycle: bootstrap → os_prep → k3s_server → k3s_agents → cilium → fetch_kubeconfig → verify
  - Explains idempotency guarantees
  - Updated workflow to use `main.yml` as primary entry point
  - Added reset and verification workflows
  - Mentions Cilium/Hubble as core components

### Testing & Validation
- ✅ **Bootstrap role**: Validated on 4-node Raspberry Pi cluster
- ✅ **OS prep role**: Validated on 4-node Raspberry Pi cluster
- ✅ **k3s_server role**: Control plane installation tested and functional
- ✅ **k3s_agent role**: Worker join process tested, all nodes joined successfully
- ✅ **Cilium role**: CNI installation validated, Cilium successfully replaced Flannel
- ✅ **End-to-end workflow**: Full `main.yml` playbook run successful (bootstrap → os_prep → k3s_server → k3s_agents → cilium → fetch_kubeconfig → verify)
- ✅ **Cluster health**: All nodes Ready, all system pods Running
- ✅ **WiFi networking**: wlan0 interface handling working correctly with Cilium

---

## [0.1.0] - 2026-02-01

### Summary
Initial working implementation with tested bootstrap and os_prep automation. Control plane and worker installation roles scaffolded but not yet validated.

### Added
- Complete Ansible directory structure (roles, playbooks, inventory, group_vars)
- **Bootstrap role**: Initial SSH key push, hostname configuration, /etc/hosts population
  - Python installation check via raw command
  - Ed25519 SSH key support
  - Hostname alignment with inventory
- **OS prep role**: System preparation for k3s
  - Package installation
  - Timezone configuration
  - Swap disablement
  - Cgroup kernel parameters
  - SSH hardening (disable password auth, disable root login)
  - Cluster node entries in /etc/hosts
- **k3s_server role** (scaffolded): Control plane installation logic
- **k3s_agent role** (scaffolded): Worker join logic
- **Playbooks**: bootstrap.yml, cluster.yml, os_prep.yml, reset.yml
- **Configuration structure**:
  - `group_vars/all.yml`: Connection settings, k3s version, cluster/service CIDRs
  - `group_vars/master.yml`: Single `node_role: "server"` variable
  - `group_vars/workers.yml`: Single `node_role: "agent"` variable
- **Documentation**: README.md with quick start, CLAUDE.md with project context
- **Infrastructure**: ansible.cfg with sensible defaults, .gitignore for Ansible artifacts

### Changed
- Moved role-specific defaults from group_vars to individual role `defaults/main.yml` for better encapsulation
- Separated SSH hardening from bootstrap into os_prep (better separation of concerns)
- Changed os_prep handlers from `reboot pi` to `reboot_required` (debug message) + `restart_ssh`

### Testing Status
- ✅ Bootstrap playbook: Validated on 4-node Raspberry Pi cluster
- ✅ OS prep playbook: Validated on 4-node Raspberry Pi cluster
- ⏳ k3s roles: Scaffolded, not yet tested
