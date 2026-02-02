# Project Context: Raspberry Pi ARM64 k3s Cluster with Cilium

This repository defines a fully automated, reproducible ARM64 Kubernetes cluster built on Raspberry Pi hardware. The cluster uses k3s as the control plane and Cilium as the CNI. All provisioning, configuration, and lifecycle operations are performed through Ansible with a strong emphasis on idempotency, clarity, and single‑source‑of‑truth design.

This file provides persistent context for AI assistants (Claude, Copilot, etc.) to ensure consistent guidance aligned with the project’s philosophy.

---

## Core Principles

- **Idempotency first**: Every playbook and role must converge cleanly on repeated runs. No hidden state, no drift.
- **Inventory as the source of truth**: Node identity, IPs, and cluster‑wide settings must be derived from the Ansible inventory, not duplicated in variables.
- **Operational clarity**: Prefer explicit, minimal, reviewer‑friendly automation over clever abstractions.
- **Deterministic cluster state**: Reset, bootstrap, and install flows must produce the same result every time.
- **ARM64‑native**: All binaries, images, and tooling must support ARM64 without emulation.

---

## Current Cluster Architecture

- **Control plane**: 1× Raspberry Pi (Ubuntu 24.04, k3s v1.35)
- **Workers**: 3× Raspberry Pis (Ubuntu 24.04)
- **Networking**: Cilium v1.16.3 (installed via CLI)
- **Container runtime**: containerd (k3s‑managed)
- **Node IPs**: Pulled directly from inventory (`node_ip`)

---

## Cilium State (as of latest update)

Cilium is installed in its **minimal configuration**, providing:

- eBPF datapath
- kube‑proxy replacement (auto‑detected)
- Node routing
- Basic L3/L4 networking

**Not yet enabled** (future exploration):

- Hubble (Relay, UI, L7 visibility)
- Service Mesh (sidecar‑less mTLS)
- Gateway API (Envoy‑powered ingress)
- BGP Control Plane
- ClusterMesh (multi‑cluster networking)
- L7 policies (HTTP, gRPC, DNS)
- eBPF metrics stack (Prometheus/Grafana)
- Envoy L7 extensions
- Tetragon (runtime security observability)

These components represent the next phase of learning and cluster evolution.

---

## Recent Work (48‑hour debugging session)

- Fixed node IP misalignment between inventory and actual network interfaces.
- Rebuilt cluster from scratch to eliminate partial Cilium installs.
- Corrected Cilium install command to use API server IP from inventory.
- Ensured Cilium CLI is installed on the control plane via Ansible.
- Re‑established clean idempotency guards using Helm release detection.
- Verified full cluster convergence (all nodes Ready, all pods healthy).

---

## Design Expectations for AI Assistants

- Always anchor recommendations to **observable cluster state**.
- Prefer explicit commands and YAML over abstract descriptions.
- Avoid Helm‑chart magic unless explicitly requested.
- When suggesting changes, provide reviewer‑friendly diffs or drop‑in replacements.
- Respect the project’s minimalism: no unnecessary roles, no over‑engineering.
- When discussing Cilium, prioritize:
  - eBPF datapath clarity
  - operational tradeoffs
  - reproducibility in automation

---

## Future Directions (high‑value exploration areas)

1. **Enable Hubble (Relay + UI + CLI)**  
   Best entry point for learning eBPF and visualizing cluster traffic.

2. **Enable strict kube‑proxy replacement**  
   Full eBPF NodePort, host‑routing, and DSR.

3. **Add Cilium Network Policies**  
   Identity‑based L3/L4/L7 rules.

4. **Explore Cilium Service Mesh**  
   Sidecar‑less mTLS and L7 routing.

5. **Integrate Gateway API**  
   Modern ingress with Envoy.

6. **Experiment with BGP Control Plane**  
   Advertise service IPs to your home router.

7. **Add eBPF metrics + Grafana dashboards**  
   Deep visibility into datapath performance.

8. **Evaluate Tetragon**  
   Runtime security and process observability.

---

## Notes for Future Automation

- Cilium install must always use:
  - `k8sServiceHost={{ hostvars['controlplane'].node_ip }}`
  - `k8sServicePort=6443`
- Idempotency guard should rely on Helm release detection, not DaemonSets.
- Reset playbook must fully remove Cilium CRDs and configs.
- Consider adding a Cilium upgrade path separate from install.

---

## How to Use This File

AI assistants should read this file before generating:

- Ansible roles or tasks  
- Cilium configuration  
- Cluster debugging steps  
- Architectural recommendations  
- Documentation updates  

This ensures guidance remains aligned with the project’s philosophy and current state.
