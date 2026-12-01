/* HOSTGONE.EXE: what a build lists of a directory the host deleted while the guest waited, once
 * the guest makes the directory again.
 *
 *   usage: HOSTGONE <folder> <held file> <go file> <report>
 *          e.g. HOSTGONE D:\X C:\HELD.TXT C:\GO.TXT C:\HG.TXT
 *
 * hostgone.sh beside this file makes <folder> and fills it. The program lists <folder>\*.* with
 * 4Eh and 4Fh, creates <held file> and waits for <go file>, which the host writes once it has
 * deleted <folder>, makes <folder> again with 39h, and lists it again. A line each:
 *
 *   hostgone|<step>|listed=<n>|<the names the search returned, in order, or ->
 *   hostgone|released=<0 when the host never answered>
 *   hostgone|made|rc=<error of the 39h>
 *   hostgone|end
 */
#include <dos.h>
#include <dpmi.h>
#include <go32.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <sys/movedata.h>

#define BLOCK_PARAS 64
#define DTA_OFF 0
#define PATH_OFF 128
#define NAMES_MAX 24
#define HELD_SECONDS 60

static unsigned long g_lin;
static unsigned short g_seg;
static FILE *g_out;

static int int21(__dpmi_regs *r) { __dpmi_int(0x21, r); return (r->x.flags & 1) ? r->x.ax : 0; }

static int path_call(int ax, const char *path)
{
    __dpmi_regs r;
    dosmemput(path, strlen(path) + 1, g_lin + PATH_OFF);
    memset(&r, 0, sizeof r);
    r.x.ax = (unsigned short)ax; r.x.ds = g_seg; r.x.dx = PATH_OFF;
    return int21(&r);
}

static int get_attr(const char *path)
{
    __dpmi_regs r;
    dosmemput(path, strlen(path) + 1, g_lin + PATH_OFF);
    memset(&r, 0, sizeof r);
    r.x.ax = 0x4300; r.x.ds = g_seg; r.x.dx = PATH_OFF;
    return int21(&r);
}

static void dta_name(char *name)
{
    dosmemget(g_lin + DTA_OFF + 30, 13, name);
    name[12] = 0;
}

/* 3Ch then 3Eh: an empty file. */
static int make_file(const char *path)
{
    __dpmi_regs r;
    int rc;
    dosmemput(path, strlen(path) + 1, g_lin + PATH_OFF);
    memset(&r, 0, sizeof r);
    r.x.ax = 0x3C00; r.x.cx = 0; r.x.ds = g_seg; r.x.dx = PATH_OFF;
    rc = int21(&r);
    if (rc) return rc;
    {
        unsigned short h = r.x.ax;
        memset(&r, 0, sizeof r);
        r.x.ax = 0x3E00; r.x.bx = h;
        return int21(&r);
    }
}

/* step <name> <folder>: 4Eh a search of <folder>\*.* with every attribute, 4Fh to its end. The
 * DTA is set again first: the C library moves it for the writes between the two steps. */
static void step(const char *name, const char *folder)
{
    char pattern[160], line[NAMES_MAX * 13 + 1] = "", got[13];
    int first, next = 0, n = 0;
    __dpmi_regs r;
    memset(&r, 0, sizeof r);
    r.h.ah = 0x1A; r.x.ds = g_seg; r.x.dx = DTA_OFF;
    __dpmi_int(0x21, &r);
    snprintf(pattern, sizeof pattern, "%s\\*.*", folder);
    dosmemput(pattern, strlen(pattern) + 1, g_lin + PATH_OFF);
    memset(&r, 0, sizeof r);
    r.x.ax = 0x4E00; r.x.cx = 0x3F; r.x.ds = g_seg; r.x.dx = PATH_OFF;
    first = int21(&r);
    while (first == 0 && n < NAMES_MAX) {
        dta_name(got);
        if (n) strcat(line, ",");
        strcat(line, got);
        n++;
        memset(&r, 0, sizeof r);
        r.h.ah = 0x4F;
        next = int21(&r);
        if (next != 0) break;
    }
    fprintf(g_out, "hostgone|%s|listed=%d|%s\n", name, n, n ? line : "-");
}

int main(int argc, char **argv)
{
    FILE *held;
    clock_t limit;
    int released = 1, made;

    if (argc != 5) { fprintf(stderr, "usage: HOSTGONE <folder> <held> <go> <report>\n"); return 2; }
    g_out = fopen(argv[4], "w");
    if (!g_out) { fprintf(stderr, "HOSTGONE: cannot write %s\n", argv[4]); return 2; }
    /* A block of its own: the C library writes its files through the transfer buffer. */
    {
        int sel;
        __dpmi_regs r;
        g_seg = (unsigned short)__dpmi_allocate_dos_memory(BLOCK_PARAS, &sel);
        if (g_seg == 0xFFFF) { fprintf(stderr, "HOSTGONE: no DOS memory\n"); return 3; }
        g_lin = (unsigned long)g_seg * 16;
        memset(&r, 0, sizeof r);
        r.h.ah = 0x1A; r.x.ds = g_seg; r.x.dx = DTA_OFF;
        __dpmi_int(0x21, &r);

        /* The folder is the guest's own: the cache's entries are the ones its calls made. */
        made = path_call(0x3900, argv[1]);
        fprintf(g_out, "hostgone|setup|rc=%d\n", made);
        {
            int i;
            char name[200];
            for (i = 1; i <= 5; i++) {
                snprintf(name, sizeof name, "%s\\F%04d.TXT", argv[1], i);
                make_file(name);
            }
        }
        step("before", argv[1]);
        held = fopen(argv[2], "w");
        if (held) { fputs("held\n", held); fclose(held); }
        limit = clock() + (clock_t)HELD_SECONDS * CLOCKS_PER_SEC;
        while (get_attr(argv[3]) != 0) {
            if (clock() > limit) { released = 0; break; }
            delay(20);
        }
        fprintf(g_out, "hostgone|released=%d\n", released);
        made = path_call(0x3900, argv[1]);
        fprintf(g_out, "hostgone|made|rc=%d\n", made);
        step("after", argv[1]);
        /* The entry AddEntry can leave inside the folder it was asked to add: the folder's own
         * name, a child the host never made. */
        {
            const char *leaf = strrchr(argv[1], '\\');
            char child[200];
            snprintf(child, sizeof child, "%s\\%s", argv[1], leaf ? leaf + 1 : argv[1]);
            fprintf(g_out, "hostgone|child|cd=%d\n", path_call(0x3B00, child));
        }
        fprintf(g_out, "hostgone|end\n");
        fclose(g_out);
        __dpmi_free_dos_memory(sel);
    }
    return 0;
}
