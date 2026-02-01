# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [Unreleased]

### Changed

#### Configuration Architecture
- **Simplified `group_vars/all.yml`**: Now contains only connection settings (ansible_user, python interpreter, SSH key) plus shared k3s settings (version, cluster_cidr, service_cidr)
- **Simplified `group_vars/master.yml`**: Reduced to single `node_role: "server"` variable
- **Simplified `group_vars/workers.yml`**: Reduced to single `node_role: "agent"` variable
- **Moved role-specific defaults** to individual role `defaults/main.yml` files for better encapsulation

#### Bootstrap Role
- Simplified `bootstrap/tasks/main.yml` to focus on core bootstrap tasks only:
  - Added Python installation check (raw command)
  - Streamlined SSH key installation using ed25519 key
  - Set hostname and update /etc/hosts
  - Removed SSH hardening tasks (moved to os_prep)
- Updated to use `gather_facts: false` in bootstrap playbook for fresh nodes without Python

#### OS Prep Role
- **Consolidated `os_prep/tasks/main.yml`**: Combined system prep and SSH hardening into single cohesive role
  - System package installation
  - Timezone configuration
  - Swap disablement
  - Cgroup kernel parameters for k3s
  - SSH hardening (password auth, root login)
  - Cluster nodes in /etc/hosts
- **Updated `os_prep/defaults/main.yml`**: Added timezone, system_packages list, and cgroup_cmdline variable
- **Refactored `os_prep/handlers/main.yml`**: Changed from `reboot pi` to `reboot_required` (debug message) and added `restart_ssh` handler

#### Playbooks
- **`bootstrap.yml`**: Simplified to single play targeting all hosts with gather_facts disabled
- **`cluster.yml`**: Streamlined to three clear phases (os_prep, k3s_server, k3s_agent) targeting appropriate host groups
- **`reset.yml`**: Rewritten to use simpler task-based approach instead of complex conditional logic with k3s scripts

#### Ansible Configuration
- **`ansible.cfg`**: Added `deprecation_warnings = False` to reduce noise during development

### Added
- **CLAUDE.md**: Added "Learning & Exploration Priorities" section documenting goals:
  - Learn Cilium and eBPF networking
  - Understand Kubernetes CNIs beyond flannel
  - Explore overlay vs native routing models
  - Understand k3s integration with external CNIs

### In Progress
- Testing bootstrap and os_prep roles
- Refactoring k3s_server and k3s_agent roles (pending)

---

## Initial Scaffold - 2026-02-01

### Added
- Complete Ansible directory structure
- Four roles: bootstrap, os_prep, k3s_server, k3s_agent
- Three playbooks: bootstrap.yml, cluster.yml, reset.yml
- Inventory structure with group_vars
- README.md with quick start guide
- .gitignore for Ansible artifacts
