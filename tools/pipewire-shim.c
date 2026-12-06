/* pipewire-shim.c: the twelve libpipewire-0.3 functions loup.ui.backend.pipewire binds, loaded with dlopen when the
 * game starts instead of linked. The Linux build then needs no PipeWire to link and runs without it: when
 * libpipewire-0.3.so.0 (1.4 or newer) cannot be loaded, pw_check_library_version answers false, the backend's
 * pwAcquire fails with Unsupported and the game plays silently. Where PipeWire is installed, each call goes straight
 * through to the library. */
#include <dlfcn.h>
#include <stdbool.h>
#include <stdint.h>
#include <stddef.h>

static void *lib;
static int tried;

static void *sym(const char *name) {
    if (!tried) {
        tried = 1;
        lib = dlopen("libpipewire-0.3.so.0", RTLD_NOW | RTLD_LOCAL);
    }
    return lib ? dlsym(lib, name) : NULL;
}

#define FWD(ret, name, params, args, fallback)                  \
    ret name params {                                           \
        static ret (*f) params;                                 \
        if (!f) f = (ret (*) params) sym(#name);                \
        if (!f) return fallback;                                \
        return f args;                                          \
    }
#define FWDV(name, params, args)                                \
    void name params {                                          \
        static void (*f) params;                                \
        if (!f) f = (void (*) params) sym(#name);               \
        if (f) f args;                                          \
    }

FWD(bool, pw_check_library_version, (int major, int minor, int micro), (major, minor, micro), false)
FWDV(pw_init, (int *argc, char ***argv), (argc, argv))
FWD(void *, pw_loop_new, (const void *props), (props), NULL)
FWD(int, pw_loop_get_fd, (void *loop), (loop), -1)
FWDV(pw_loop_enter, (void *loop), (loop))
FWDV(pw_loop_leave, (void *loop), (loop))
FWD(int, pw_loop_iterate, (void *loop, int timeout), (loop, timeout), -1)
FWD(void *, pw_properties_new_string, (const char *args), (args), NULL)
FWD(void *, pw_stream_new_simple, (void *loop, const char *name, void *props, const void *events, void *data),
    (loop, name, props, events, data), NULL)
FWD(int, pw_stream_connect, (void *stream, int direction, uint32_t target, int flags, const void **params,
    uint32_t n), (stream, direction, target, flags, params, n), -1)
FWD(void *, pw_stream_dequeue_buffer, (void *stream), (stream), NULL)
FWD(int, pw_stream_queue_buffer, (void *stream, void *buffer), (stream, buffer), -1)
FWDV(pw_stream_destroy, (void *stream), (stream))
