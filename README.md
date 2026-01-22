# Secure Debian Bastion Router Storage

Infra VirtualBox (Debian) :
- gw-bastion : routeur NAT + firewall + bastion SSH
- srv-storage : stockage (LVM + RAID1 optionnel), partages NFS/Samba, backups
- cli-client : poste de test + gestion Git

Repository layout:
- configs/ : configurations versionnées (sans secrets)
- docs/proofs/ : preuves courtes (commandes clés)
- scripts/ : automatisation
