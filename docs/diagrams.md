# Diagrams

## Cluster Topology

    controlplane (k3s server)
    │
    ├── dataplane01 (k3s agent)
    ├── dataplane02 (k3s agent)
    └── dataplane03 (k3s agent)

---

## Automation Flow

    +-------------+
    | bootstrap   |
    +-------------+
           ↓
    +-------------+
    | os_prep     |
    +-------------+
           ↓
    +-------------+
    | k3s_server  |
    +-------------+
           ↓
    +-------------+
    | k3s_agents  |
    +-------------+
           ↓
    +-------------+
    | cilium      |
    +-------------+
           ↓
    +------------------+
    | fetch_kubeconfig |
    +------------------+
           ↓
    +------------------+
    | verify_cluster   |
    +------------------+

---

## Reset Flow

    reset_cluster
       ├── stop services
       ├── uninstall scripts
       ├── remove binaries
       └── remove data dirs
