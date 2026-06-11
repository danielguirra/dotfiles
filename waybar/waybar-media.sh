#!/bin/bash

# Configuração temporária do CAVA
CAVA_CONFIG="/tmp/waybar_cava_config"
cat <<EOF > "$CAVA_CONFIG"
[general]
bars = 12
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 6
EOF

# Array com os blocos Unicode corretos em UTF-8
bar_chars=("_" "▂" "▄" "▅" "▆" "▇" "█")

# Executa o CAVA
cava -p "$CAVA_CONFIG" | while read -r line; do
    # Remove barras duplicadas que o cava possa cuspir
    clean_line=$(echo "$line" | sed 's,//,,g')
    
    # Reconstrói a string de barras caractere por caractere de forma segura
    bars=""
    for (( i=0; i<${#clean_line}; i++ )); do
        num="${clean_line:$i:1}"
        # Verifica se é um número válido entre 0 e 7
        if [[ "$num" =~ [0-7] ]]; then
            bars+="${bar_chars[$num]}"
        fi
    done
    
    PLAYER_STATUS=$(playerctl status 2>/dev/null)
    
    if [ "$PLAYER_STATUS" = "Playing" ]; then
        MEDIA_INFO=$(playerctl metadata --format "{{ artist }} - {{ title }}" 2>/dev/null)
        if [ ${#MEDIA_INFO} -gt 30 ]; then
            MEDIA_INFO="${MEDIA_INFO:0:27}..."
        fi
        # Escapa aspas para não quebrar o JSON
        MEDIA_INFO=$(echo "$MEDIA_INFO" | sed 's/"/\\"/g')
        echo "{\"text\": \"$bars $MEDIA_INFO\", \"class\": \"playing\"}"
    elif [ "$PLAYER_STATUS" = "Paused" ]; then
        echo "{\"text\": \"⏸️ Pausado\", \"class\": \"paused\"}"
    else
        echo "{\"text\": \"\", \"class\": \"stopped\"}"
    fi
done