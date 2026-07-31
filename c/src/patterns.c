#include "patterns.h"

#include <stddef.h>

void PlacePattern(Grid *grid, const Point *cells, int count, int offsetX, int offsetY) {
    GridClear(grid);
    for (int i = 0; i < count; i++) {
        int gx = cells[i].x + offsetX;
        int gy = cells[i].y + offsetY;
        if (gx >= 0 && gx < grid->width && gy >= 0 && gy < grid->height) {
            GridSet(grid, gx, gy, CELL_ALIVE);
        }
    }
}

void SetupGliderGun(Grid *grid, int offsetX, int offsetY) {
    static const Point cells[] = {
        {0, 4}, {0, 5}, {1, 4}, {1, 5},  // left block
        {10, 4}, {10, 5}, {10, 6},
        {11, 3}, {11, 7},
        {12, 2}, {12, 8},
        {13, 2}, {13, 8},
        {14, 5},
        {15, 3}, {15, 7},
        {16, 4}, {16, 5}, {16, 6},
        {17, 5},
        {20, 2}, {20, 3}, {20, 4},
        {21, 2}, {21, 3}, {21, 4},
        {22, 1}, {22, 5},
        {24, 0}, {24, 1}, {24, 5}, {24, 6},
        {34, 2}, {34, 3}, {35, 2}, {35, 3},  // right block
    };
    PlacePattern(grid, cells, sizeof(cells) / sizeof(cells[0]), offsetX, offsetY);
}

void SetupPulsar(Grid *grid) {
    // Period-3 oscillator, placed near the center.
    static const Point cells[] = {
        {2, 0}, {3, 0}, {4, 0}, {8, 0}, {9, 0}, {10, 0},
        {0, 2}, {5, 2}, {7, 2}, {12, 2},
        {0, 3}, {5, 3}, {7, 3}, {12, 3},
        {0, 4}, {5, 4}, {7, 4}, {12, 4},
        {2, 5}, {3, 5}, {4, 5}, {8, 5}, {9, 5}, {10, 5},
        {2, 7}, {3, 7}, {4, 7}, {8, 7}, {9, 7}, {10, 7},
        {0, 8}, {5, 8}, {7, 8}, {12, 8},
        {0, 9}, {5, 9}, {7, 9}, {12, 9},
        {0, 10}, {5, 10}, {7, 10}, {12, 10},
        {2, 12}, {3, 12}, {4, 12}, {8, 12}, {9, 12}, {10, 12},
    };
    PlacePattern(
        grid, cells, sizeof(cells) / sizeof(cells[0]), grid->width / 2 - 6, grid->height / 2 - 6);
}

void SetupPentadecathlon(Grid *grid) {
    // Period-15 oscillator.
    static const Point cells[] = {
        {1, 0}, {1, 1}, {0, 2}, {2, 2}, {1, 3}, {1, 4},
        {1, 5}, {1, 6}, {0, 7}, {2, 7}, {1, 8}, {1, 9},
    };
    PlacePattern(
        grid, cells, sizeof(cells) / sizeof(cells[0]), grid->width / 2 - 1, grid->height / 2 - 5);
}

void SetupRPentomino(Grid *grid) {
    static const Point cells[] = {{1, 0}, {2, 0}, {0, 1}, {1, 1}, {1, 2}};
    PlacePattern(
        grid, cells, sizeof(cells) / sizeof(cells[0]), grid->width / 2, grid->height / 2);
}

void SetupAcorn(Grid *grid) {
    static const Point cells[] = {
        {1, 0}, {3, 1}, {0, 2}, {1, 2}, {4, 2}, {5, 2}, {6, 2},
    };
    PlacePattern(
        grid, cells, sizeof(cells) / sizeof(cells[0]), grid->width / 2 - 3, grid->height / 2);
}

void SetupDiehard(Grid *grid) {
    // Vanishes completely after 130 generations.
    static const Point cells[] = {
        {6, 0}, {0, 1}, {1, 1}, {1, 2}, {5, 2}, {6, 2}, {7, 2},
    };
    PlacePattern(
        grid, cells, sizeof(cells) / sizeof(cells[0]), grid->width / 2 - 3, grid->height / 2);
}

void SetupLWSS(Grid *grid) {
    // Lightweight spaceship: travels orthogonally with period 4.
    static const Point cells[] = {
        {0, 0}, {3, 0},
        {4, 1},
        {0, 2}, {4, 2},
        {1, 3}, {2, 3}, {3, 3}, {4, 3},
    };
    PlacePattern(grid, cells, sizeof(cells) / sizeof(cells[0]), 2, grid->height / 2);
}

void SetupMWSS(Grid *grid) {
    // Middleweight spaceship.
    static const Point cells[] = {
        {1, 0}, {2, 0}, {3, 0}, {4, 0}, {5, 0},
        {0, 1}, {5, 1},
        {5, 2},
        {0, 3}, {4, 3},
        {2, 4},
    };
    PlacePattern(grid, cells, sizeof(cells) / sizeof(cells[0]), 2, grid->height / 2);
}

void SetupHWSS(Grid *grid) {
    // Heavyweight spaceship.
    static const Point cells[] = {
        {1, 0}, {2, 0}, {3, 0}, {4, 0}, {5, 0}, {6, 0},
        {0, 1}, {6, 1},
        {6, 2},
        {0, 3}, {5, 3},
        {2, 4}, {3, 4},
    };
    PlacePattern(grid, cells, sizeof(cells) / sizeof(cells[0]), 2, grid->height / 2);
}

void SetupSimkinGliderGun(Grid *grid) {
    // Simkin glider gun: emits gliders with period 120.
    static const Point cells[] = {
        {0, 0}, {1, 0}, {0, 1}, {1, 1},
        {7, 0}, {8, 0}, {7, 1}, {8, 1},
        {4, 3}, {5, 3}, {4, 4}, {5, 4},
        {22, 9}, {23, 9}, {25, 9},
        {21, 10}, {26, 10},
        {21, 11}, {27, 11}, {24, 11}, {25, 11},
        {21, 12}, {26, 12},
        {22, 13}, {23, 13}, {25, 13},
        {35, 16}, {36, 16},
        {35, 17},
        {37, 18},
        {33, 19}, {34, 19}, {37, 19}, {38, 19}, {39, 19},
    };
    PlacePattern(grid, cells, sizeof(cells) / sizeof(cells[0]), 2, 2);
}

void SetupToad(Grid *grid) {
    // Period-2 oscillator.
    static const Point cells[] = {
        {1, 0}, {2, 0}, {3, 0},
        {0, 1}, {1, 1}, {2, 1},
    };
    PlacePattern(
        grid, cells, sizeof(cells) / sizeof(cells[0]), grid->width / 2 - 2, grid->height / 2);
}

void SetupBeacon(Grid *grid) {
    // Period-2 oscillator.
    static const Point cells[] = {
        {0, 0}, {1, 0},
        {0, 1},
        {3, 2},
        {2, 3}, {3, 3},
    };
    PlacePattern(
        grid, cells, sizeof(cells) / sizeof(cells[0]), grid->width / 2 - 2, grid->height / 2 - 2);
}
