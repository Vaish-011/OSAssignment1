#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <fcntl.h>
#include <string.h>
#include <time.h>
#include <errno.h>

/*
 * process_tree.c
 *
 * Creates a process tree using fork(). Each process logs one line to
 * "process_log.txt" with its PID, PPID, level, and a role/name.
 *
 * Usage: ./process_tree <max_depth> <children_per_node>
 *
 * Example: ./process_tree 3 2
 * This will create a binary tree of depth 3 (root is level 0).
 *
 * Each parent waits for its children to finish before exiting so the
 * tree is cleanly formed and logged.
 */

void log_process(int level, const char *role) {
    pid_t pid = getpid();
    pid_t ppid = getppid();
    char buf[256];
    int len = snprintf(buf, sizeof(buf), "PID:%d PPID:%d LEVEL:%d ROLE:%s\n",
                       (int)pid, (int)ppid, level, role);
    if (len <= 0) return;

    int fd = open("process_log.txt", O_WRONLY | O_CREAT | O_APPEND, 0644);
    if (fd < 0) {
        // fallback to stderr
        fprintf(stderr, "Failed to open log file: %s\n", strerror(errno));
        return;
    }
    /* Use a single write to avoid interleaving */
    ssize_t w = write(fd, buf, (size_t)len);
    (void)w;
    close(fd);
}

void create_tree(int level, int max_depth, int children, const char *role_prefix) {
    char role[64];

    snprintf(role, sizeof(role), "%s-L%d", role_prefix, level);
    log_process(level, role);

    if (level >= max_depth) {
        /* Leaf node: nothing more to fork */
        return;
    }

    pid_t *child_pids = malloc(sizeof(pid_t) * children);
    if (!child_pids) {
        perror("malloc");
        exit(1);
    }

    for (int i = 0; i < children; ++i) {
        pid_t pid = fork();
        if (pid < 0) {
            perror("fork");
            /* Continue trying other children */
            child_pids[i] = -1;
            continue;
        } else if (pid == 0) {
            /* child */
            char child_prefix[80];
            snprintf(child_prefix, sizeof(child_prefix), "%s.C%d", role_prefix, i+1);
            /* Add a tiny stagger to improve readability of logs */
            struct timespec ts = {0, (i+1) * 10000000}; /* 10ms, 20ms, ... */
            nanosleep(&ts, NULL);

            create_tree(level + 1, max_depth, children, child_prefix);
            /* Child done - exit cleanly */
            free(child_pids);
            _exit(0);
        } else {
            /* parent */
            child_pids[i] = pid;
        }
    }

    /* Parent waits for all children */
    for (int i = 0; i < children; ++i) {
        if (child_pids[i] > 0) {
            int status;
            waitpid(child_pids[i], &status, 0);
        }
    }
    free(child_pids);
}
int main(int argc, char **argv) {
    if (argc != 3) {
        fprintf(stderr, "Usage: %s <max_depth> <children_per_node>\n", argv[0]);
        fprintf(stderr, "Example: %s 3 2  # depth 3, 2 children per node\n", argv[0]);
        return 1;
    }
    int max_depth = atoi(argv[1]);
    int children = atoi(argv[2]);
    if (max_depth < 0 || max_depth > 8) {
        fprintf(stderr, "max_depth must be between 0 and 8\n");
        return 1;
    }
    if (children < 0 || children > 6) {
        fprintf(stderr, "children_per_node must be between 0 and 6\n");
        return 1;
    }

    /* Remove old log */
    unlink("process_log.txt");

    log_process(0, "ROOT");
    create_tree(0, max_depth, children, "ROOT");

    return 0;
}
