#!/bin/bash
# README 데모 GIF용으로 Claude Code 화면을 흉내 내는 스크립트. 실제로 촬영하지 않는다.
# 다시 만들기: 저장소 루트에서 `vhs demo/demo.tape`
o=$'\e[38;5;209m' g=$'\e[32m' b=$'\e[1m' d=$'\e[2m' r=$'\e[0m'
say() { for w in $1; do printf '%s ' "$w"; sleep 0.05; done; echo; }
clear
printf '%s✻%s Welcome to %sClaude Code%s\n\n' "$o" "$r" "$b" "$r"
printf '%s>%s ' "$b" "$r"; read -r _; printf '\e[?25l\n'  # 입력 뒤에는 커서를 숨긴다
printf '%s●%s %sSkill%s(cc-camera-for-mac)\n' "$o" "$r" "$b" "$r"; sleep 0.5
printf '  Opening the camera on your iPhone. Take the shot and tap %sUse Photo%s.\n\n' "$b" "$r"; sleep 0.7
printf '%s●%s %sBash%s(capture.sh --out ./photos)\n' "$g" "$r" "$b" "$r"
s='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏'
for i in $(seq 0 29); do printf '\r  ⎿  %s%s Waiting for your iPhone...%s' "$d" "${s:i%10:1}" "$r"; sleep 0.1; done
printf '\r\e[K  ⎿  photos/iphone-20261208-184354.jpg\n\n'; sleep 0.5
printf '%s●%s %sRead%s(photos/iphone-20261208-184354.jpg)\n' "$g" "$r" "$b" "$r"
printf '  ⎿  Read image (482KB)\n\n'; sleep 0.7
printf '%s●%s ' "$o" "$r"; say "Total is \$16.50: two lattes (\$5.50 each), a croissant (\$4.00) and \$1.50 tax."
sleep 3
