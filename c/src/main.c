#include <stdbool.h>

#include "grid.h"
#include "patterns.h"
#include "raylib.h"

#define SCREEN_WIDTH 800
#define SCREEN_HEIGHT 600
#define GRID_WIDTH 200
#define GRID_HEIGHT 150
#define CELL_PADDING 1
#define UPDATE_INTERVAL_MS 20.0f

static void RandomizeGrid(Grid *grid) {
    for (int i = 0; i < grid->width * grid->height; i++) {
        grid->data[i] = (GetRandomValue(0, 999) < 700) ? CELL_ALIVE : CELL_DEAD;
    }
}

static int LiveNeighborsCount(const Grid *grid, int x, int y) {
    static const int offsets[8][2] = {
        {-1, 0}, {1, 0}, {0, -1}, {0, 1}, {-1, -1}, {1, -1}, {-1, 1}, {1, 1},
    };
    int count = 0;
    for (int i = 0; i < 8; i++) {
        Cell neighbor;
        if (GridGetSafe(grid, x + offsets[i][0], y + offsets[i][1], &neighbor)
            && neighbor == CELL_ALIVE) {
            count++;
        }
    }
    return count;
}

/// Advances `grid` by one generation using the standard Game of Life rules,
/// writing the result into `nextGrid` (both must be the same size).
static void StepGeneration(const Grid *grid, Grid *nextGrid) {
    // Any live cell with fewer than two live neighbours dies, as if by underpopulation.
    // Any live cell with two or three live neighbours lives on to the next generation.
    // Any live cell with more than three live neighbours dies, as if by overpopulation.
    // Any dead cell with exactly three live neighbours becomes a live cell, as if by
    // reproduction.
    for (int y = 0; y < grid->height; y++) {
        for (int x = 0; x < grid->width; x++) {
            int neighbors = LiveNeighborsCount(grid, x, y);
            Cell current = GridGet(grid, x, y);
            Cell next;
            if (current == CELL_ALIVE) {
                next = (neighbors == 2 || neighbors == 3) ? CELL_ALIVE : CELL_DEAD;
            } else {
                next = (neighbors == 3) ? CELL_ALIVE : CELL_DEAD;
            }
            GridSet(nextGrid, x, y, next);
        }
    }
}

int main(void) {
    InitWindow(SCREEN_WIDTH, SCREEN_HEIGHT, "Game of Life");
    SetTargetFPS(60);

    Grid grid = GridCreate(GRID_WIDTH, GRID_HEIGHT, CELL_DEAD);
    Grid nextGrid = GridCreate(GRID_WIDTH, GRID_HEIGHT, CELL_DEAD);

    RandomizeGrid(&grid);
    bool isPaused = true;
    float accumulator = 0;

    int screenSize = (SCREEN_WIDTH < SCREEN_HEIGHT) ? SCREEN_WIDTH : SCREEN_HEIGHT;
    int gridMinDimension = (grid.width < grid.height) ? grid.width : grid.height;
    int cellSize = screenSize / gridMinDimension;

    while (!WindowShouldClose()) {
        float dt = GetFrameTime() * 1000.0f;

        if (IsKeyPressed(KEY_SPACE)) {
            isPaused = !isPaused;
        } else if (IsKeyPressed(KEY_R)) {
            RandomizeGrid(&grid);
        } else if (IsKeyPressed(KEY_G)) {
            SetupGliderGun(&grid, 1, 1);
        } else if (IsKeyPressed(KEY_ONE)) {
            SetupPulsar(&grid);
        } else if (IsKeyPressed(KEY_TWO)) {
            SetupPentadecathlon(&grid);
        } else if (IsKeyPressed(KEY_THREE)) {
            SetupRPentomino(&grid);
        } else if (IsKeyPressed(KEY_FOUR)) {
            SetupAcorn(&grid);
        } else if (IsKeyPressed(KEY_FIVE)) {
            SetupDiehard(&grid);
        } else if (IsKeyPressed(KEY_SIX)) {
            SetupLWSS(&grid);
        } else if (IsKeyPressed(KEY_SEVEN)) {
            SetupMWSS(&grid);
        } else if (IsKeyPressed(KEY_EIGHT)) {
            SetupHWSS(&grid);
        } else if (IsKeyPressed(KEY_NINE)) {
            SetupSimkinGliderGun(&grid);
        } else if (IsKeyPressed(KEY_ZERO)) {
            SetupToad(&grid);
        } else if (IsKeyPressed(KEY_B)) {
            SetupBeacon(&grid);
        }

        accumulator += dt;

        if (accumulator >= UPDATE_INTERVAL_MS) {
            if (!isPaused) {
                StepGeneration(&grid, &nextGrid);
                Grid tmp = grid;
                grid = nextGrid;
                nextGrid = tmp;
            }
            accumulator -= UPDATE_INTERVAL_MS;
        }

        BeginDrawing();
        ClearBackground(BLACK);

        for (int y = 0; y < grid.height; y++) {
            for (int x = 0; x < grid.width; x++) {
                Color color = (GridGet(&grid, x, y) == CELL_ALIVE) ? ORANGE : BLACK;
                DrawRectangle(
                    x * cellSize + CELL_PADDING, y * cellSize + CELL_PADDING,
                    cellSize - CELL_PADDING * 2, cellSize - CELL_PADDING * 2, color);
            }
        }

        EndDrawing();
    }

    GridFree(&grid);
    GridFree(&nextGrid);
    CloseWindow();
    return 0;
}
