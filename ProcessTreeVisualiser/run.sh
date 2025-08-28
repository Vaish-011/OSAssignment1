#!/usr/bin/env bash
set -euo pipefail
make
# example: depth 3, 2 children per node
./process_tree 3 2
echo
echo "Visualization:"
python3 visualize.py process_log.txt
