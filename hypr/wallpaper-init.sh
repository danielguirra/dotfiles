#!/bin/bash
# Inicia o daemon do awww
awww-daemon &

# Espera 1 segundo para o socket ser criado no sistema
sleep 1

# Aplica o wallpaper do Putin
awww img "/home/da/Downloads/putin.png"
