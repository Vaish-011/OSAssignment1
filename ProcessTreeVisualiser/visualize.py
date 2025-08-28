#!/usr/bin/env python3
"""
visualize.py

Reads 'process_log.txt' produced by process_tree and prints an ASCII
family tree showing parent -> children relations.

Log format (each line):
PID:<pid> PPID:<ppid> LEVEL:<level> ROLE:<role>

Usage:
    python3 visualize.py process_log.txt
"""

import sys
from collections import defaultdict

def parse_log(path):
    nodes = {}
    children = defaultdict(list)
    with open(path, 'r') as f:
        for line in f:
            line = line.strip()
            if not line: continue
            parts = {}
            for pair in line.split():
                if ':' in pair:
                    k,v = pair.split(':',1)
                    parts[k] = v
            pid = int(parts.get('PID', -1))
            ppid = int(parts.get('PPID', -1))
            level = int(parts.get('LEVEL', -1))
            role = parts.get('ROLE', 'N/A')
            nodes[pid] = {'pid': pid, 'ppid': ppid, 'level': level, 'role': role}
            children[ppid].append(pid)
    return nodes, children

def print_tree(nodes, children, root_pid, prefix=''):
    if root_pid not in nodes:
        print(f"No node with PID {root_pid} in logs")
        return
    node = nodes[root_pid]
    label = f"{node['role']} (PID={node['pid']})"
    print(prefix + label)
    kids = children.get(root_pid, [])
    for i, kid in enumerate(kids):
        is_last = (i == len(kids)-1)
        new_prefix = prefix + ('    ' if is_last else '│   ')
        branch = '└── ' if is_last else '├── '
        print(prefix + branch, end='')
        print_tree(nodes, children, kid, new_prefix)

def main():
    if len(sys.argv) < 2:
        print("Usage: python3 visualize.py process_log.txt")
        return
    path = sys.argv[1]
    nodes, children = parse_log(path)
    # find root(s) -- those whose PPID not in nodes OR level==0
    roots = []
    for pid, info in nodes.items():
        if info['level'] == 0 or info['ppid'] not in nodes:
            roots.append(pid)
    if not roots:
        print("No root found in logs")
        return
    for r in roots:
        print_tree(nodes, children, r)

if __name__ == "__main__":
    main()
