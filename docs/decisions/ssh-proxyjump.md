# SSH ProxyJump (Bastion)

Depuis `cli-client`, l'accès à `srv-storage` se fait via `gw-bastion` (jump host),
avec des clés SSH (pas de mot de passe).

Objectif : point d'entrée unique, puis durcissement réseau (firewall) pour limiter
l'accès direct aux serveurs internes.
