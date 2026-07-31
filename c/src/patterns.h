#ifndef PATTERNS_H
#define PATTERNS_H

#include "grid.h"

typedef struct {
    int x;
    int y;
} Point;

/// Clears the grid, then stamps `cells` onto it, offset by (offsetX, offsetY).
/// Cells that fall outside the grid bounds are silently dropped.
void PlacePattern(Grid *grid, const Point *cells, int count, int offsetX, int offsetY);

void SetupGliderGun(Grid *grid, int offsetX, int offsetY);
void SetupPulsar(Grid *grid);
void SetupPentadecathlon(Grid *grid);
void SetupRPentomino(Grid *grid);
void SetupAcorn(Grid *grid);
void SetupDiehard(Grid *grid);
void SetupLWSS(Grid *grid);
void SetupMWSS(Grid *grid);
void SetupHWSS(Grid *grid);
void SetupSimkinGliderGun(Grid *grid);
void SetupToad(Grid *grid);
void SetupBeacon(Grid *grid);

#endif  // PATTERNS_H
