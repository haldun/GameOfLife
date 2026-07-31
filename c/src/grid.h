#ifndef GRID_H
#define GRID_H

#include <stdbool.h>
#include <stdlib.h>
#include <string.h>

typedef enum {
    CELL_DEAD = 0,
    CELL_ALIVE = 1,
} Cell;

typedef struct {
    Cell *data;
    int width;
    int height;
} Grid;

static inline Grid GridCreate(int width, int height, Cell initialValue) {
    Grid grid = {
        .data = (Cell *)malloc(sizeof(Cell) * (size_t)(width * height)),
        .width = width,
        .height = height,
    };
    for (int i = 0; i < width * height; i++) grid.data[i] = initialValue;
    return grid;
}

static inline void GridFree(Grid *grid) {
    free(grid->data);
    grid->data = NULL;
    grid->width = 0;
    grid->height = 0;
}

static inline Cell GridGet(const Grid *grid, int x, int y) {
    return grid->data[y * grid->width + x];
}

static inline void GridSet(Grid *grid, int x, int y, Cell value) {
    grid->data[y * grid->width + x] = value;
}

/// Returns true and writes the cell value through `out` if (x, y) is within
/// bounds; returns false (leaving `out` untouched) otherwise.
static inline bool GridGetSafe(const Grid *grid, int x, int y, Cell *out) {
    if (x < 0 || x >= grid->width || y < 0 || y >= grid->height) return false;
    *out = grid->data[y * grid->width + x];
    return true;
}

static inline void GridClear(Grid *grid) {
    memset(grid->data, CELL_DEAD, sizeof(Cell) * (size_t)(grid->width * grid->height));
}

static inline void GridCopyFrom(Grid *dst, const Grid *src) {
    memcpy(dst->data, src->data, sizeof(Cell) * (size_t)(src->width * src->height));
}

#endif  // GRID_H
