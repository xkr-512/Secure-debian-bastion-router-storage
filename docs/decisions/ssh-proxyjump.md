# SSH ProxyJump (Bastion)

From `cli-client`, access to `srv-storage` is done via `gw-bastion` (jump host) using SSH keys only (no password authentication).

Goal : enforce a single entry point to the lab, then rely on network hardening (firewall) to prevent direct access to internal servers.
