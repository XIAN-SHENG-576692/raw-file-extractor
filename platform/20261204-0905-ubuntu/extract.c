#include "bundled_file.h"
#include "raw_file.h"

/* Ubuntu glibc stdio declarations used by this translation unit. */
struct _IO_FILE;
extern struct _IO_FILE *stdout;
int setvbuf(struct _IO_FILE *restrict stream, char *restrict buffer,
            int mode, size_t size);
int printf(const char *restrict format, ...);
int fclose(struct _IO_FILE *stream);

enum {
    EXIT_OK = 0,
    EXIT_OUTPUT_ERROR = 1,
    STDOUT_FULL_BUFFERING = 0, /* glibc _IOFBF */
    STDOUT_BUFFER_BYTES = 64 * 1024
};

int main(void)
{
    const raw_file file = {
        .bytes = bundled_bytes,
        .length = sizeof(bundled_bytes) - sizeof(*bundled_bytes)
    };
    char output_buffer[STDOUT_BUFFER_BYTES];
    int status = EXIT_OK;

    if (setvbuf(stdout, output_buffer, STDOUT_FULL_BUFFERING,
                sizeof(output_buffer)) != 0) {
        return EXIT_OUTPUT_ERROR;
    }

    for (size_t offset = 0; ; ++offset) {
        const raw_file_byte byte = raw_file_read(file, offset);
        if (!byte.available) {
            break;
        }
        const unsigned int value = byte.value;

        if (printf("%02X", value) < 0) {
            status = EXIT_OUTPUT_ERROR;
            break;
        }
    }

    if (fclose(stdout) != 0) {
        status = EXIT_OUTPUT_ERROR;
    }

    return status;
}
