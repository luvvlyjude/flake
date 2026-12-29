#define NOLIBC_IGNORE_ERRNO
#define NOLIBC_NO_RUNTIME
#define NOLIBC_OMIT_FRAME_POINTER
#include <nolibc.h>
#include <linux/auxvec.h>
#include <linux/in.h>
#include <linux/sysinfo.h>
#include <asm/socket.h>
#include <asm/statfs.h>

#define AF_INET 2
#define SOCK_DGRAM 2

#define GREEN "ACT/"
#define RED   "PWR/"

static void load(const char *path, char *buf, size_t size) {
    int fd = open(path, O_RDONLY);
    ssize_t n = read(fd, buf, size - 1);
    close(fd);
    buf[n > 0 ? n : 0] = '\0';
}

static int set(const char *path, const char *value) {
    int fd = open(path, O_WRONLY);
    if (fd < 0) return 1;
    ssize_t len = strlen(value), n = write(fd, value, len);
    close(fd);
    return n != len;
}

#define blink(led, delay) (set(led "trigger", "timer") || \
                           set(led "delay_on", delay) || set(led "delay_off", delay))

static unsigned number(const char *p, unsigned base) {
    unsigned value = 0;
    while (*p == ' ') ++p;
    for (; *p >= '0'; ++p) value = value * base + (*p <= '9' ? *p - '0' : *p - 'A' + 10);
    return value;
}

struct monitor {
    int ping, thermal;
    uint16_t seq;
};

// Linux ping sockets fill in the echo identifier and checksum.
static bool reachable(struct monitor *m, uint32_t address) {
    struct sockaddr_in peer = { .sin_family = AF_INET, .sin_addr.s_addr = address };
    uint16_t echo[4] = { 8, 0, 0, ++m->seq }; // ICMP echo request
    if (syscall(__NR_sendto, m->ping, echo, sizeof echo, 0, &peer, sizeof peer) != sizeof echo)
        return false;
    // Skip late replies to earlier pings. The socket gives up after a quiet second.
    while (read(m->ping, echo, sizeof echo) == sizeof echo)
        if (!(echo[0] & 0xff) && echo[3] == m->seq) return true;
    return false;
}

static bool gateway_up(struct monitor *m) {
    // Lines are padded to 128 bytes and the default route sorts first.
    char buf[257];
    load("/proc/net/route", buf, sizeof buf);
    if (strlen(buf) != 256) return false;
    const char *p = strchr(buf + 128, '\t');
    if (!p || strncmp(p, "\t00000000\t", 10)) return false;
    uint32_t gateway = number(p + 10, 16);
    return gateway && reachable(m, gateway);
}

static int memory_high(void) {
    struct sysinfo info;
    if (syscall(__NR_sysinfo, &info)) return -1;
    // Free RAM is a floor for MemAvailable, and far cheaper to read than meminfo.
    if (info.freeram > info.totalram / 4) return 0;

    char buf[256];
    load("/proc/meminfo", buf, sizeof buf);
    const char *available = strstr(buf, "MemAvailable:");
    if (!available) return -1;
    unsigned total_kib = (info.totalram >> 10) * info.mem_unit;
    return number(available + 13, 10) <= total_kib / 10;
}

static int disk_high(void) {
    struct statfs64 disk;
    if (syscall(__NR_statfs64, "/persist", sizeof disk, &disk))
        return -1;
    // At 90% usage, used blocks equal nine times the available blocks.
    return disk.f_blocks - disk.f_bfree >= disk.f_bavail * 9;
}

static int pressure(struct monitor *m) {
    char buf[32];
    ssize_t n = pread(m->thermal, buf, sizeof buf - 1, 0);
    if (n <= 0) return -1;
    buf[n] = '\0';
    if (number(buf, 10) >= 75000) return 1; // 75 °C
    int memory = memory_high();
    return memory ? memory : disk_high();
}

// Keep the last sample and the displayed alerts in one byte.
enum { HIGH = 1, OFFLINE = 2, RED_BLINK = 4, SLOW = 8, FAST = 16 };

// Kept out of the endless loop so its stack canary is checked on every return.
static __attribute__((noinline)) int cycle(struct monitor *m, int previous) {
    int high = pressure(m);
    // 1.1.1.1, then 8.8.8.8
    bool online = reachable(m, 0x01010101) || reachable(m, 0x08080808);
    unsigned char next = (high > 0 ? HIGH : 0) | (online ? 0 : OFFLINE);

    // Require two bad samples to blink, but clear on the first good one.
    unsigned repeated = previous >= 0 ? previous & next : 0;
    if (repeated & HIGH) next |= RED_BLINK;
    if (repeated & OFFLINE) next |= gateway_up(m) ? SLOW : FAST;

    unsigned changed = previous >= 0 ? (unsigned)(previous ^ next) : ~0u;
    int error = 0;
    if (changed & RED_BLINK)
        error |= (next & RED_BLINK) ? blink(RED, "500") : set(RED "brightness", "0");
    if (changed & (SLOW | FAST)) {
        const char *delay = (next & SLOW) ? "500" : "125";
        error |= (next & (SLOW | FAST)) ? blink(GREEN, delay) : set(GREEN "trigger", "default-on");
    }

    if (error || high < 0) write(2, "LED check failed\n", 17);
    return error ? -1 : next;
}

static __attribute__((noinline)) int run(bool day) {
    if (!day) return set(GREEN "brightness", "0") | set(RED "brightness", "0");

    struct monitor m = {
        .ping = syscall(__NR_socket, AF_INET, SOCK_DGRAM, IPPROTO_ICMP),
        .thermal = open("/sys/class/thermal/thermal_zone0/temp", O_RDONLY),
    };
    long timeout[2] = { 1, 0 };
    struct timespec wake;
    if (m.ping < 0 ||
        syscall(__NR_setsockopt, m.ping, SOL_SOCKET, SO_RCVTIMEO_OLD, timeout, sizeof timeout) ||
        clock_gettime(CLOCK_MONOTONIC, &wake))
        return 1;

    int previous = -1;
    for (;;) {
        previous = cycle(&m, previous);
        wake.tv_sec += 30;
        if (clock_nanosleep(CLOCK_MONOTONIC, TIMER_ABSTIME, &wake, NULL)) return 1;
    }
}

__attribute__((used, noreturn)) void __stack_chk_fail(void) {
    __builtin_trap();
}

// The stack canary is the kernel's AT_RANDOM bytes, found through the thread
// register, so the program has no globals and never needs a writable page.
__attribute__((used, noreturn, optimize("no-stack-protector"))) static void start(long *sp) {
    char **argv = (char **)(sp + 1);
    long *aux = sp + sp[0] + 2;
    while (*aux++); // skip the environment
    while (aux[0] != AT_RANDOM) aux += 2;
    syscall(__ARM_NR_set_tls, aux[1]);
    _exit(run(sp[0] == 2 && !strcmp(argv[1], "day")));
}

__asm__(".pushsection .text._start,\"ax\"\n.thumb\n.thumb_func\n.global _start\n_start:\n"
        "mov r0, sp; b start\n.popsection");
