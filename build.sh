#!/bin/sh
set -e
cd "$(dirname "$0")"
machin encode src/rules.src src/walk.src src/scan.src src/skill.src src/main.src > skleaks.mfl
machin build skleaks.mfl -o skleaks
