#!/bin/bash

# --- CONFIGURATION ---
declare -A NODES
NODES[101]="lxc 8 18"
NODES[105]="lxc 8 18"
NODES[106]="lxc 8 18"
NODES[108]="lxc 8 18"
NODES[109]="lxc 8 18"

# The 10# trick forces Bash to interpret the hour as base-10 (decimal)
CURRENT_HOUR=$(date +%k | tr -d ' ')

echo "Current Hour: $CURRENT_HOUR:00"

for ID in "${!NODES[@]}"; do
    read -r TYPE START END <<< "${NODES[$ID]}"
    
    IS_ACTIVE=0
    if [ "$START" -lt "$END" ]; then
        # Normal range (e.g., 8 to 18)
        [[ $CURRENT_HOUR -ge $START && $CURRENT_HOUR -lt $END ]] && IS_ACTIVE=1
    else
        # Overnight range (e.g., 18 to 2)
        [[ $CURRENT_HOUR -ge $START || $CURRENT_HOUR -lt $END ]] && IS_ACTIVE=1
    fi

    if [ "$IS_ACTIVE" -eq 1 ]; then
        echo "ID $ID ($TYPE) should be ON."
        if [ "$TYPE" == "lxc" ]; then
            pct start "$ID" 2>/dev/null || echo "Already running."
        else
            qm start "$ID" 2>/dev/null || echo "Already running."
        fi
    else
        echo "ID $ID ($TYPE) should be OFF."
        if [ "$TYPE" == "lxc" ]; then
            pct shutdown "$ID" --timeout 60 2>/dev/null || echo "Already off."
        else
            qm shutdown "$ID" --timeout 60 2>/dev/null || echo "Already off."
        fi
    fi
done
