# Networking Architecture (Cilium + eBPF)

This document describes the networking architecture of the Raspberry Pi k3s cluster,
with a focus on **Cilium**, **eBPF**, and how they integrate with k3s.

The cluster uses:

- Cilium CNI  
- eBPF dataplane  
- kube-proxy replacement  
- IPv4 pod and service networking  
- No overlay from flannel  
- No Traefik or ServiceLB  

This results in a clean, modern, high‑performance Kubernetes networking stack.

---

## 1. Why Cilium

Cilium provides:

- **eBPF-based dataplane** (no iptables)
- **kube-proxy replacement**
- **High performance service routing**
- **Native load balancing**
- **NetworkPolicy enforcement**
- **Hubble observability**
- **Better performance on ARM64 than iptables-based CNIs**

Cilium is a natural fit for Raspberry Pi clusters because:

- ARM64 is fully supported  
- eBPF avoids expensive iptables rules  
- It reduces CPU overhead on small nodes  

---

## 2. Cilium Deployment Model

Cilium is installed via the Cilium CLI:

    cilium install --version <version> --values /tmp/cilium-values.yaml

The installation is **idempotent**:

- The role checks `cilium status`  
- If Cilium is already installed, the install step is skipped  

This ensures the cluster lifecycle can be re-run safely.

---

## 3. kube-proxy Replacement

k3s normally installs kube-proxy, but in this cluster:

- kube-proxy is **disabled**
- Cilium provides service routing via eBPF

Benefits:

- Lower latency  
- No iptables churn  
- Better scalability  
- Cleaner debugging  

---

## 4. Pod Networking

Pod CIDR and Service CIDR are defined in:

    inventories/pi-cluster/group_vars/all.yml

Example:

    pod_cidr: "10.42.0.0/16"
    service_cidr: "10.43.0.0/16"

Cilium manages:

- Pod IP allocation  
- Routing  
- Encapsulation (if needed)  
- Node-to-node communication  

On a flat LAN (like most Pi clusters), Cilium can run in **native routing mode**.

---

## 5. Node-to-Node Routing

Cilium supports:

- Direct routing (preferred)
- VXLAN
- Geneve

For Raspberry Pi clusters on a single LAN:

- **Direct routing** is used  
- No encapsulation overhead  
- Nodes communicate directly via their LAN IPs  

This is ideal for small clusters.

---

## 6. Service Networking

Cilium replaces kube-proxy with:

- eBPF-based load balancing  
- Session affinity  
- DSR (Direct Server Return) support  
- Node-local routing  

This improves:

- Throughput  
- Latency  
- CPU usage  

Especially on ARM64 hardware.

---

## 7. NetworkPolicy

Cilium enforces Kubernetes NetworkPolicies using eBPF.

This provides:

- Faster policy evaluation  
- No iptables rules  
- Better scalability  

Policies can be added later without modifying the cluster architecture.

---

## 8. Hubble (Optional)

Hubble provides:

- Flow visibility  
- Service dependency graphs  
- NetworkPolicy debugging  
- DNS visibility  

To enable Hubble:

    cilium hubble enable
    cilium hubble ui

This can be added as a future enhancement.

---

## 9. Summary

This cluster uses a modern, high‑performance networking stack:

- Cilium CNI  
- eBPF dataplane  
- kube-proxy replacement  
- Direct routing  
- Clean pod/service CIDRs  
- Optional Hubble observability  

The result is a fast, efficient, and maintainable Kubernetes network on Raspberry Pi hardware.
