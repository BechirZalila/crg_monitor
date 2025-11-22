#! /bin/bash

# 0. Affichage en Anglais
export LANG=C

# 1. Créer l'en-tête du fichier CSV
echo "Timestamp;CPU_Usage(%);RAM_Usage(Mb);RAM_Usage(%);GPU_Usage(%);GPU_Mem_Used(MB)"

# 2. Lancer la boucle de surveillance
while true; do
    # Récupérer l'heure
    TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

    # Récupérer CPU (100% - %Idle) depuis top
    # Note : Cette commande peut varier légèrement selon votre distribution, mais fonctionne sur la plupart.
    CPU=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print 100 - $1}')

    # Récupérer RAM (%) depuis free
    RAM_USED=$(free -m | awk '/Mem:/ { printf("%.2f"), $3 }')
    RAM=$(free -m | awk '/Mem:/ { printf("%.2f"), $3/$2*100 }')

    # Récupérer GPU et Mémoire GPU depuis nvidia-smi
    GPU_DATA=$(nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv,noheader,nounits)

    # Combiner et afficher (avec tee pour voir en direct et sauver dans le fichier)
    echo "$TIMESTAMP;$CPU;$RAM_USED;$RAM;$GPU_DATA"
    sleep 5
done
