# Process Tree Visualizer (Family Tree of Processes)

This repository demonstrates **process creation and management** using `fork()` in C.
It builds a process tree (parent → child → grandchild ...) and logs each process's
PID, PPID, level, and role into `process_log.txt`. A small Python visualizer parses
the log and prints an ASCII family/organization tree.

This is ideal for Operating Systems assignments to **demonstrate process management,**
`fork()`, `waitpid()`, and parent-child relationships in a clear visual way.

## Files
- `process_tree.c` : C program that builds the process tree and logs to `process_log.txt`
- `visualize.py`   : Python script to render the logged process tree as ASCII art
- `Makefile`       : build target for the C program
- `run.sh`         : helper to build, run example, and visualize
- `README.md`      : this file
- `.gitignore`     : common ignores

## How to build & run
Requirements: `gcc`, `python3`, standard Linux environment.

1. Build:
```bash
make
```

2. Run the process tree generator. Syntax:
```bash
./process_tree <max_depth> <children_per_node>
# e.g.
./process_tree 3 2
```
This will create a tree of depth 3 (root is level 0) with 2 children per node (binary tree).

3. Visualize:
```bash
python3 visualize.py process_log.txt
```

Example output (ASCII):
```
ROOT (PID=12345)
├── ROOT.C1-L1 (PID=12346)
│   ├── ROOT.C1.C1-L2 (PID=12348)
│   └── ROOT.C1.C2-L2 (PID=12349)
└── ROOT.C2-L1 (PID=12347)
    ├── ROOT.C2.C1-L2 (PID=12350)
    └── ROOT.C2.C2-L2 (PID=12351)
```

## Notes & suggestions
- Keep `max_depth` small on systems with process limits. Reasonable defaults: depth ≤ 4 and children ≤ 3.
- The program writes `process_log.txt` in the current directory (it is overwritten each run).
- Parent processes wait for child processes to finish to keep the tree structured in logs.
- You can extend this project with themes (family roles, organization chart, process timing, scheduling simulation, etc.).

## License
MIT License — use for learning and assignments.
