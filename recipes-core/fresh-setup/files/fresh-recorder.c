/*
 * fresh-recorder <file>: copies the kernel log to a file and syncs it after
 * every batch, so that a panic leaves its prelude on disk. Audit records are
 * left out: with a permissive policy they are most of the log.
 *
 * SPDX-License-Identifier: GPL-2.0-or-later
 */
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#define LIMIT (8 << 20)

int main(int argc, char **argv)
{
    static char batch[65536];
    char record[8192];
    size_t total = 0;
    int in, out;

    if (argc != 2)
        return 2;
    in = open("/dev/kmsg", O_RDONLY | O_NONBLOCK | O_CLOEXEC);
    out = open(argv[1], O_WRONLY | O_CREAT | O_TRUNC | O_CLOEXEC, 0600);
    if (in < 0 || out < 0) {
        perror("fresh-recorder");
        return 1;
    }
    while (total < LIMIT) {
        struct pollfd p = { .fd = in, .events = POLLIN };
        size_t used = 0;
        poll(&p, 1, -1);
        while (used + sizeof(record) < sizeof(batch)) {
            ssize_t n = read(in, record, sizeof(record) - 1);
            char *text, *end;
            if (n < 0 && (errno == EPIPE || errno == EINTR))
                continue; /* records were overwritten */
            if (n <= 0)
                break;
            record[n] = 0;
            text = strchr(record, ';'); /* prefix;text, then the dictionary lines */
            if (!text)
                continue;
            end = strchr(text, '\n');
            if (end)
                end[1] = 0;
            if (strncmp(text + 1, "audit:", 6) == 0)
                continue;
            n = strlen(record);
            memcpy(batch + used, record, n);
            used += n;
        }
        if (!used)
            continue;
        if (write(out, batch, used) != (ssize_t)used)
            break;
        fdatasync(out);
        total += used;
        usleep(20000);
    }
    return 0;
}
