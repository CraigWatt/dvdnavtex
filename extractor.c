// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) 2024-2026 Craig Watt
#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <dvdread/dvd_reader.h>
#include <dvdread/ifo_read.h>

#define CHUNK_SIZE 100
#define SECTOR_SIZE 2048

static int is_nav_packet(const uint8_t *sector) {
    // The MPEG pack header precedes the PCI and DSI private-stream packets.
    return memcmp(sector, "\x00\x00\x01\xba", 4) == 0 &&
           memcmp(sector + 0x26, "\x00\x00\x01\xbf\x03\xd4\x00", 7) == 0 &&
           memcmp(sector + 0x400, "\x00\x00\x01\xbf\x03\xfa\x01", 7) == 0;
}

static int copy_title(dvd_file_t *file, unsigned number, uint32_t first, uint32_t last) {
    if (first > last || last > INT_MAX || DVDFileSize(file) <= (int)last) {
        fprintf(stderr, "Invalid sector range for title %u\n", number);
        return 1;
    }
    char path[64];
    snprintf(path, sizeof(path), "title_%02u.vob", number);
    FILE *out = fopen(path, "wbx");
    if (!out) {
        perror(path);
        return 1;
    }

    uint8_t buffer[SECTOR_SIZE * CHUNK_SIZE];
    unsigned nav_count = 0;
    uint32_t pos = first;
    while (pos <= last) {
        uint32_t count = last - pos + 1;
        if (count > CHUNK_SIZE) count = CHUNK_SIZE;
        if (DVDReadBlocks(file, (int)pos, count, buffer) != (int)count ||
            fwrite(buffer, SECTOR_SIZE, count, out) != count) {
            fprintf(stderr, "I/O failure at sector %u of title %u\n", pos, number);
            break;
        }
        for (uint32_t i = 0; i < count; ++i)
            nav_count += is_nav_packet(buffer + i * SECTOR_SIZE);
        pos += count;
    }
    if (fclose(out) != 0 || pos <= last) {
        fprintf(stderr, "Incomplete output: %s\n", path);
        remove(path);
        return 1;
    }
    printf("Title %u: sectors %u-%u, %u NAV packets -> %s\n",
           number, first, last, nav_count, path);
    return 0;
}

static int extract_title(dvd_reader_t *dvd, const title_info_t *title, unsigned number) {
    unsigned set = title->title_set_nr;
    unsigned local = title->vts_ttn;
    if (!set || !local) return 1;
    ifo_handle_t *ifo = ifoOpen(dvd, set);
    if (!ifo) return 1;
    int result = 1;

    // Resolve the local title through its chapter table. A title number
    // is not necessarily a program chain number.
    if (!ifo->vts_ptt_srpt || !ifo->vts_pgcit ||
        local > ifo->vts_ptt_srpt->nr_of_srpts) goto done;
    const ttu_t *chapters = &ifo->vts_ptt_srpt->title[local - 1];
    if (!chapters->nr_of_ptts || !chapters->ptt) goto done;
    unsigned chain = chapters->ptt[0].pgcn;
    if (!chain || chain > ifo->vts_pgcit->nr_of_pgci_srp) goto done;
    for (unsigned i = 1; i < chapters->nr_of_ptts; ++i) {
        if (chapters->ptt[i].pgcn != chain) {
            fprintf(stderr, "Multiple program chains are unsupported\n");
            goto done;
        }
    }
    const pgc_t *pgc = ifo->vts_pgcit->pgci_srp[chain - 1].pgc;
    if (!pgc || !pgc->nr_of_cells || !pgc->cell_playback) goto done;
    uint32_t first = UINT32_MAX, last = 0;
    for (unsigned i = 0; i < pgc->nr_of_cells; ++i) {
        const cell_playback_t *cell = &pgc->cell_playback[i];
        if (cell->first_sector > cell->last_sector) goto done;
        if (cell->first_sector < first) first = cell->first_sector;
        if (cell->last_sector > last) last = cell->last_sector;
        printf("Title %u cell %u: sectors %u-%u\n", number, i + 1,
               cell->first_sector, cell->last_sector);
    }
    dvd_file_t *file = DVDOpenFile(dvd, set, DVD_READ_TITLE_VOBS);
    if (file) {
        result = copy_title(file, number, first, last);
        DVDCloseFile(file);
    }
done:
    ifoClose(ifo);
    return result;
}

static void usage(FILE *stream) {
    fputs("Usage: dvdnavtex [--] DVD_DIRECTORY\n"
          "       dvdnavtex --help | --version\n\n"
          "Copy DVD titles to title_01.vob, title_02.vob, ... in the current directory.\n"
          "Pass the directory containing VIDEO_TS. Existing files are preserved.\n\n"
          "  -h, --help     Show this help\n"
          "  -V, --version  Print the version\n", stream);
}

int main(int argc, char **argv) {
    if (argc == 2 && (!strcmp(argv[1], "--help") || !strcmp(argv[1], "-h"))) {
        usage(stdout);
        return 0;
    }
    if (argc == 2 && (!strcmp(argv[1], "--version") || !strcmp(argv[1], "-V"))) {
        puts("dvdnavtex " DVDNAVTEX_VERSION);
        return 0;
    }
    const char *directory;
    if (argc == 3 && !strcmp(argv[1], "--")) {
        directory = argv[2];
    } else if (argc == 2 && argv[1][0] != '-') {
        directory = argv[1];
    } else {
        usage(stderr);
        return 1;
    }
    dvd_reader_t *dvd = DVDOpen(directory);
    if (!dvd) {
        fprintf(stderr, "Cannot open DVD: %s\n", directory);
        return 1;
    }
    ifo_handle_t *ifo = ifoOpen(dvd, 0);
    int failed = 0;
    if (!ifo || !ifo->tt_srpt || !ifo->tt_srpt->nr_of_srpts) {
        fprintf(stderr, "Cannot read DVD title table\n");
        failed = 1;
    } else {
        printf("Number of Titles: %u\n", ifo->tt_srpt->nr_of_srpts);
        for (unsigned i = 0; i < ifo->tt_srpt->nr_of_srpts; ++i) {
            if (extract_title(dvd, &ifo->tt_srpt->title[i], i + 1)) {
                fprintf(stderr, "Failed to extract title %u\n", i + 1);
                failed = 1;
            }
        }
    }
    if (ifo) ifoClose(ifo);
    DVDClose(dvd);
    return failed;
}
