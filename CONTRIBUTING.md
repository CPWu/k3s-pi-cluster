# Contributing

Thanks for your interest in contributing to the Raspberry Pi k3s cluster project.

This repository is designed around **clarity**, **idempotency**, and **predictability**.  
Please follow these guidelines to keep the project consistent.

---

## 🧭 Principles

- **One responsibility per role**  
- **One responsibility per playbook**  
- **Idempotency first**  
- **No hidden behavior**  
- **Variables live in `group_vars`**  
- **Prefer explicit over clever**  

---

## 🗂 Directory Expectations

- `roles/*` contain reusable logic  
- `playbooks/*` orchestrate roles  
- `inventories/*` define cluster topology  
- `group_vars/*` define configuration  

---

## 🧪 Testing Changes

Before submitting changes:

    ansible-playbook -i inventories/pi-cluster/hosts.ini playbooks/main.yml --check

Then run a full deploy on a clean cluster.

---

## 📝 Commit Messages

Use **Conventional Commits**:

    feat: add new cilium configuration option
    fix: correct hostname alignment logic
    refactor: simplify os_prep sysctl handling
    docs: update lifecycle documentation

---

## 🤝 Pull Requests

Please include:

- What changed  
- Why it changed  
- How it was tested  
- Any risks or breaking behavior  

Thank you for helping keep this project clean and maintainable.
