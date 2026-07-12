import raylib

let screenWidth: Int32 = 1600
let screenHeight: Int32 = 1200
let gridSize: Int32 = 10
let cellPadding = 1
let updateInMilliseconds: Float = 20

struct Grid<T>: Sendable where T: Sendable {
    private var data: [T]
    let width: Int
    let height: Int

    init(width: Int, height: Int, initialValue: T) {
        precondition(width > 0 && height > 0, "Width and height must be greater than zero.")
        self.width = width
        self.height = height
        data = Array(repeating: initialValue, count: width * height)
    }

    @inline(__always) subscript(x: Int, y: Int) -> T {
        get { data[y * width + x] }
        set { data[y * width + x] = newValue }
    }

    @inline(__always) subscript(safe x: Int, y: Int) -> T? {
        get {
            guard x >= 0 && x < width && y >= 0 && y < height else { return nil }
            return data[y * width + x]
        }
    }
}

extension Grid: MutableCollection {
    typealias Index = Int
    var startIndex: Int { data.startIndex }
    var endIndex: Int { data.endIndex }
    func index(after i: Int) -> Int { data.index(after: i) }
    subscript(position: Int) -> T {
        get { data[position] }
        set { data[position] = newValue }
    }
}

enum Cell {
    case alive
    case dead
}

struct Game {
    var grid: Grid<Cell>
    var generation: Int = 1
    var isPaused = true
    var accumulator: Float = 0
}

func nextGrid(_ grid: Grid<Cell>) -> Grid<Cell> {
    var nextGrid = grid
    for y in 0..<grid.height {
        for x in 0..<grid.width {
            let neighbors = liveNeighborsCount(grid, x: x, y: y)
            switch grid[x, y] {
            case .alive:
                nextGrid[x, y] = (neighbors == 2 || neighbors == 3) ? .alive : .dead
            case .dead:
                nextGrid[x, y] = (neighbors == 3) ? .alive : .dead
            }
        }
    }
    return nextGrid
}

func main() {
    InitWindow(screenWidth, screenHeight, "Game of Life")
    SetTargetFPS(60)

    var game = Game(grid: Grid<Cell>(width: 200, height: 150, initialValue: .dead))
    randomize(&game)

    let screenSize = min(screenWidth, screenHeight)
    let cellSize = Int(screenSize) / min(game.grid.width, game.grid.height)

    while !WindowShouldClose() {
        let dt = GetFrameTime() * 1000.0

        if IsKeyPressed(KEY_SPACE) {
            game.isPaused.toggle()
        } else if IsKeyPressed(KEY_R) {
            randomize(&game)
        } else if IsKeyPressed(KEY_G) {
            setupGliderGun(&game)
        } else if IsKeyPressed(KEY_ONE) {
            setupPulsar(&game)
        } else if IsKeyPressed(KEY_TWO) {
            setupPentadecathlon(&game)
        } else if IsKeyPressed(KEY_THREE) {
            setupRPentomino(&game)
        } else if IsKeyPressed(KEY_FOUR) {
            setupAcorn(&game)
        } else if IsKeyPressed(KEY_FIVE) {
            setupDiehard(&game)
        } else if IsKeyPressed(KEY_SIX) {
            setupLWSS(&game)
        } else if IsKeyPressed(KEY_SEVEN) {
            setupMWSS(&game)
        } else if IsKeyPressed(KEY_EIGHT) {
            setupHWSS(&game)
        } else if IsKeyPressed(KEY_NINE) {
            setupSimkinGliderGun(&game)
        } else if IsKeyPressed(KEY_ZERO) {
            setupToad(&game)
        } else if IsKeyPressed(KEY_B) {
            setupBeacon(&game)
        }

        game.accumulator += dt

        // Any live cell with fewer than two live neighbours dies, as if by underpopulation.
        // Any live cell with two or three live neighbours lives on to the next generation.
        // Any live cell with more than three live neighbours dies, as if by overpopulation.
        // Any dead cell with exactly three live neighbours becomes a live cell, as if by reproduction.
        if game.accumulator >= updateInMilliseconds {
            if !game.isPaused {
                game.grid = nextGrid(game.grid)
                game.generation += 1
            }
            game.accumulator -= updateInMilliseconds
        }

        BeginDrawing()
        ClearBackground(.black)
        for y in 0..<game.grid.height {
            for x in 0..<game.grid.width {
                let color: Color = (game.grid[x, y] == .alive) ? .orange : .black
                DrawRectangle(
                    Int32(x * cellSize + cellPadding), Int32(y * cellSize + cellPadding),
                    Int32(cellSize - cellPadding * 2), Int32(cellSize - cellPadding * 2),
                    color
                )
            }
        }
        DrawText("Generation: \(game.generation)", 0, 0, 14, .white)
        EndDrawing()
    }

    CloseWindow()
}

func clear(_ game: inout Game) {
    for i in game.grid.indices { game.grid[i] = .dead }
    reset(&game)
}

func reset(_ game: inout Game) {
    game.generation = 1
}

func randomize(_ game: inout Game) {
    for i in game.grid.indices {
        game.grid[i] = if Float.random(in: 0..<1.0) < 0.5 { .alive } else { .dead }
    }
    reset(&game)
}

func placePattern(_ game: inout Game, cells: [(Int, Int)], offsetX: Int, offsetY: Int) {
    clear(&game)
    for (x, y) in cells {
        let gx = x + offsetX
        let gy = y + offsetY
        if gx >= 0 && gx < game.grid.width && gy >= 0 && gy < game.grid.height {
            game.grid[gx, gy] = .alive
        }
    }
}

func liveNeighborsCount(_ grid: Grid<Cell>, x: Int, y: Int) -> Int {
    var count = 0
    if grid[safe: x - 1, y] == .alive { count += 1 }  // left
    if grid[safe: x + 1, y] == .alive { count += 1 }  // right
    if grid[safe: x, y - 1] == .alive { count += 1 }  // up
    if grid[safe: x, y + 1] == .alive { count += 1 }  // down
    if grid[safe: x - 1, y - 1] == .alive { count += 1 }  // up-left
    if grid[safe: x + 1, y - 1] == .alive { count += 1 }  // up-right
    if grid[safe: x - 1, y + 1] == .alive { count += 1 }  // down-left
    if grid[safe: x + 1, y + 1] == .alive { count += 1 }  // down-right
    return count
}

func setupGliderGun(_ game: inout Game, offsetX: Int = 1, offsetY: Int = 1) {
    placePattern(
        &game,
        cells: [
            (0, 4), (0, 5), (1, 4), (1, 5),  // left block
            (10, 4), (10, 5), (10, 6),
            (11, 3), (11, 7),
            (12, 2), (12, 8),
            (13, 2), (13, 8),
            (14, 5),
            (15, 3), (15, 7),
            (16, 4), (16, 5), (16, 6),
            (17, 5),
            (20, 2), (20, 3), (20, 4),
            (21, 2), (21, 3), (21, 4),
            (22, 1), (22, 5),
            (24, 0), (24, 1), (24, 5), (24, 6),
            (34, 2), (34, 3), (35, 2), (35, 3),  // right block
        ], offsetX: offsetX, offsetY: offsetY)
}

func setupPulsar(_ game: inout Game) {
    // Period-3 oscillator, placed near the center.
    let cells: [(Int, Int)] = [
        (2, 0), (3, 0), (4, 0), (8, 0), (9, 0), (10, 0),
        (0, 2), (5, 2), (7, 2), (12, 2),
        (0, 3), (5, 3), (7, 3), (12, 3),
        (0, 4), (5, 4), (7, 4), (12, 4),
        (2, 5), (3, 5), (4, 5), (8, 5), (9, 5), (10, 5),
        (2, 7), (3, 7), (4, 7), (8, 7), (9, 7), (10, 7),
        (0, 8), (5, 8), (7, 8), (12, 8),
        (0, 9), (5, 9), (7, 9), (12, 9),
        (0, 10), (5, 10), (7, 10), (12, 10),
        (2, 12), (3, 12), (4, 12), (8, 12), (9, 12), (10, 12),
    ]
    placePattern(&game, cells: cells, offsetX: game.grid.width / 2 - 6, offsetY: game.grid.height / 2 - 6)
}

func setupPentadecathlon(_ game: inout Game) {
    // Period-15 oscillator.
    let cells: [(Int, Int)] = [
        (1, 0), (1, 1), (0, 2), (2, 2), (1, 3), (1, 4),
        (1, 5), (1, 6), (0, 7), (2, 7), (1, 8), (1, 9),
    ]
    placePattern(
        &game, cells: cells, offsetX: game.grid.width / 2 - 1, offsetY: game.grid.height / 2 - 5)
}

func setupRPentomino(_ game: inout Game) {
    let cells: [(Int, Int)] = [(1, 0), (2, 0), (0, 1), (1, 1), (1, 2)]
    placePattern(&game, cells: cells, offsetX: game.grid.width / 2, offsetY: game.grid.height / 2)
}

func setupAcorn(_ game: inout Game) {
    let cells: [(Int, Int)] = [
        (1, 0), (3, 1), (0, 2), (1, 2), (4, 2), (5, 2), (6, 2),
    ]
    placePattern(
        &game, cells: cells, offsetX: game.grid.width / 2 - 3, offsetY: game.grid.height / 2)
}

func setupDiehard(_ game: inout Game) {
    // Vanishes completely after 130 generations.
    let cells: [(Int, Int)] = [
        (6, 0), (0, 1), (1, 1), (1, 2), (5, 2), (6, 2), (7, 2),
    ]
    placePattern(
        &game, cells: cells, offsetX: game.grid.width / 2 - 3, offsetY: game.grid.height / 2)
}

func setupLWSS(_ game: inout Game) {
    // Lightweight spaceship: travels orthogonally with period 4.
    let cells: [(Int, Int)] = [
        (0, 0), (3, 0),
        (4, 1),
        (0, 2), (4, 2),
        (1, 3), (2, 3), (3, 3), (4, 3),
    ]
    placePattern(&game, cells: cells, offsetX: 2, offsetY: game.grid.height / 2)
}

func setupMWSS(_ game: inout Game) {
    // Middleweight spaceship.
    let cells: [(Int, Int)] = [
        (1, 0), (2, 0), (3, 0), (4, 0), (5, 0),
        (0, 1), (5, 1),
        (5, 2),
        (0, 3), (4, 3),
        (2, 4),
    ]
    placePattern(&game, cells: cells, offsetX: 2, offsetY: game.grid.height / 2)
}

func setupHWSS(_ game: inout Game) {
    // Heavyweight spaceship.
    let cells: [(Int, Int)] = [
        (1, 0), (2, 0), (3, 0), (4, 0), (5, 0), (6, 0),
        (0, 1), (6, 1),
        (6, 2),
        (0, 3), (5, 3),
        (2, 4), (3, 4),
    ]
    placePattern(&game, cells: cells, offsetX: 2, offsetY: game.grid.height / 2)
}

func setupSimkinGliderGun(_ game: inout Game) {
    // Simkin glider gun: emits gliders with period 120.
    let cells: [(Int, Int)] = [
        (0, 0), (1, 0), (0, 1), (1, 1),
        (7, 0), (8, 0), (7, 1), (8, 1),
        (4, 3), (5, 3), (4, 4), (5, 4),
        (22, 9), (23, 9), (25, 9),
        (21, 10), (26, 10),
        (21, 11), (27, 11), (24, 11), (25, 11),
        (21, 12), (26, 12),
        (22, 13), (23, 13), (25, 13),
        (35, 16), (36, 16),
        (35, 17),
        (37, 18),
        (33, 19), (34, 19), (37, 19), (38, 19), (39, 19),
    ]
    placePattern(&game, cells: cells, offsetX: 2, offsetY: 2)
}

func setupToad(_ game: inout Game) {
    // Period-2 oscillator.
    let cells: [(Int, Int)] = [
        (1, 0), (2, 0), (3, 0),
        (0, 1), (1, 1), (2, 1),
    ]
    placePattern(&game, cells: cells, offsetX: game.grid.width / 2 - 2, offsetY: game.grid.height / 2)
}

func setupBeacon(_ game: inout Game) {
    // Period-2 oscillator.
    let cells: [(Int, Int)] = [
        (0, 0), (1, 0),
        (0, 1),
        (3, 2),
        (2, 3), (3, 3),
    ]
    placePattern(&game, cells: cells, offsetX: game.grid.width / 2 - 2, offsetY: game.grid.height / 2 - 2)
}
