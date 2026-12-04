#ifndef RAW_FILE_H
#define RAW_FILE_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

typedef struct {
    const uint8_t *bytes;
    size_t length;
} raw_file;

typedef struct {
    bool available;
    unsigned int value;
} raw_file_byte;

static inline raw_file_byte raw_file_read(const raw_file file, const size_t offset)
{
    if (offset >= file.length) {
        return (raw_file_byte){ .available = false };
    }

    return (raw_file_byte){ .available = true, .value = file.bytes[offset] };
}

#endif
