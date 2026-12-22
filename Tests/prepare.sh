#!/bin/zsh
set -eu
cd "${0:A:h}"
sample(){
  say -v "$2" -o "$1.aiff" "$3"
  afconvert "$1.aiff" "$1.wav" -f WAVE -d LEI16@16000
}
sample a Tingting '先打开计算器，然后打开日历'
sample b Tingting '改成打开词典'
sample c Tingting '停止'
sample test Samantha 'Open Safari'

sample chain Tingting '打开计算器，然后打开词典'
sample web Tingting '点击开始测试，然后点击测试内容输入框'
