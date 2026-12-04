#include "raw_file.h"

int main(void)
{
    const uint8_t bytes[] = { 0x00, 0x7f, 0x80, 0xff };
    const raw_file file = { .bytes = bytes, .length = sizeof(bytes) };
    const raw_file empty = { .bytes = NULL, .length = 0 };

    for (size_t offset = 0; offset < file.length; ++offset) {
        const raw_file_byte byte = raw_file_read(file, offset);
        if (!byte.available || byte.value != bytes[offset]) {
            return 1;
        }
    }

    return raw_file_read(file, file.length).available ||
           raw_file_read(file, SIZE_MAX).available ||
           raw_file_read(empty, 0).available;
}
