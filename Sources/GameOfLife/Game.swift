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
    private(set) var grid: Grid<Cell>
    private(set) var generation: Int = 1
    private(set) var isPaused = true
    private(set) var accumulator: Float = 0
}

func main() {
    InitWindow(screenWidth, screenHeight, "Game of Life")
    SetTargetFPS(60)

    var game = Game(grid: Grid<Cell>(width: 200, height: 150, initialValue: .dead))
    game.randomize()

    let screenSize = min(screenWidth, screenHeight)
    let cellSize = Int(screenSize) / min(game.grid.width, game.grid.height)

    while !WindowShouldClose() {
        let dt = GetFrameTime() * 1000.0

        if IsKeyPressed(KEY_SPACE) {
            game.toggle()
        } else if IsKeyPressed(KEY_R) {
            game.randomize()
        } else if IsKeyPressed(KEY_G) {
            game.setupGliderGun()
        } else if IsKeyPressed(KEY_ONE) {
            game.setupPulsar()
        } else if IsKeyPressed(KEY_TWO) {
            game.setupPentadecathlon()
        } else if IsKeyPressed(KEY_THREE) {
            game.setupRPentomino()
        } else if IsKeyPressed(KEY_FOUR) {
            game.setupAcorn()
        } else if IsKeyPressed(KEY_FIVE) {
            game.setupDiehard()
        } else if IsKeyPressed(KEY_SIX) {
            game.setupLWSS()
        } else if IsKeyPressed(KEY_SEVEN) {
            game.setupMWSS()
        } else if IsKeyPressed(KEY_EIGHT) {
            game.setupHWSS()
        } else if IsKeyPressed(KEY_NINE) {
            game.setupSimkinGliderGun()
        } else if IsKeyPressed(KEY_ZERO) {
            game.setupToad()
        } else if IsKeyPressed(KEY_B) {
            game.setupBeacon()
        }

        game.update(dt)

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

extension Game {
    mutating func update(_ dt: Float) {
        accumulator += dt

        // Any live cell with fewer than two live neighbours dies, as if by underpopulation.
        // Any live cell with two or three live neighbours lives on to the next generation.
        // Any live cell with more than three live neighbours dies, as if by overpopulation.
        // Any dead cell with exactly three live neighbours becomes a live cell, as if by reproduction.
        if accumulator >= updateInMilliseconds {
            if !isPaused {
                grid = grid.next()
                generation += 1
            }
            accumulator -= updateInMilliseconds
        }
    }

    mutating func toggle() {
        isPaused.toggle()
    }

    mutating func clear() {
        for i in grid.indices { grid[i] = .dead }
        reset()
    }

    mutating func reset() {
        generation = 1
    }

    mutating func randomize() {
        for i in grid.indices {
            grid[i] = if Float.random(in: 0..<1.0) < 0.5 { .alive } else { .dead }
        }
        reset()
    }

    mutating func placePattern(cells: [(Int, Int)], offsetX: Int, offsetY: Int) {
        clear()
        for (x, y) in cells {
            let gx = x + offsetX
            let gy = y + offsetY
            if gx >= 0 && gx < grid.width && gy >= 0 && gy < grid.height {
                grid[gx, gy] = .alive
            }
        }
    }
}

extension Grid<Cell> {
    func next() -> Self {
        var nextGrid = self
        for y in 0..<height {
            for x in 0..<width {
                let neighbors = liveNeighborsCount(x: x, y: y)
                switch self[x, y] {
                case .alive:
                    nextGrid[x, y] = (neighbors == 2 || neighbors == 3) ? .alive : .dead
                case .dead:
                    nextGrid[x, y] = (neighbors == 3) ? .alive : .dead
                }
            }
        }
        return nextGrid
    }

    private func liveNeighborsCount(x: Int, y: Int) -> Int {
        var count = 0
        if self[safe: x - 1, y] == .alive { count += 1 }  // left
        if self[safe: x + 1, y] == .alive { count += 1 }  // right
        if self[safe: x, y - 1] == .alive { count += 1 }  // up
        if self[safe: x, y + 1] == .alive { count += 1 }  // down
        if self[safe: x - 1, y - 1] == .alive { count += 1 }  // up-left
        if self[safe: x + 1, y - 1] == .alive { count += 1 }  // up-right
        if self[safe: x - 1, y + 1] == .alive { count += 1 }  // down-left
        if self[safe: x + 1, y + 1] == .alive { count += 1 }  // down-right
        return count
    }
}

extension Game {
    mutating func setupGliderGun(offsetX: Int = 1, offsetY: Int = 1) {
        placePattern(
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

    mutating func setupPulsar() {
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
        placePattern(cells: cells, offsetX: grid.width / 2 - 6, offsetY: grid.height / 2 - 6)
    }

    mutating func setupPentadecathlon() {
        // Period-15 oscillator.
        let cells: [(Int, Int)] = [
            (1, 0), (1, 1), (0, 2), (2, 2), (1, 3), (1, 4),
            (1, 5), (1, 6), (0, 7), (2, 7), (1, 8), (1, 9),
        ]
        placePattern(cells: cells, offsetX: grid.width / 2 - 1, offsetY: grid.height / 2 - 5)
    }

    mutating func setupRPentomino() {
        let cells: [(Int, Int)] = [(1, 0), (2, 0), (0, 1), (1, 1), (1, 2)]
        placePattern(cells: cells, offsetX: grid.width / 2, offsetY: grid.height / 2)
    }

    mutating func setupAcorn() {
        let cells: [(Int, Int)] = [
            (1, 0), (3, 1), (0, 2), (1, 2), (4, 2), (5, 2), (6, 2),
        ]
        placePattern(cells: cells, offsetX: grid.width / 2 - 3, offsetY: grid.height / 2)
    }

    mutating func setupDiehard() {
        // Vanishes completely after 130 generations.
        let cells: [(Int, Int)] = [
            (6, 0), (0, 1), (1, 1), (1, 2), (5, 2), (6, 2), (7, 2),
        ]
        placePattern(cells: cells, offsetX: grid.width / 2 - 3, offsetY: grid.height / 2)
    }

    mutating func setupLWSS() {
        // Lightweight spaceship: travels orthogonally with period 4.
        let cells: [(Int, Int)] = [
            (0, 0), (3, 0),
            (4, 1),
            (0, 2), (4, 2),
            (1, 3), (2, 3), (3, 3), (4, 3),
        ]
        placePattern(cells: cells, offsetX: 2, offsetY: grid.height / 2)
    }

    mutating func setupMWSS() {
        // Middleweight spaceship.
        let cells: [(Int, Int)] = [
            (1, 0), (2, 0), (3, 0), (4, 0), (5, 0),
            (0, 1), (5, 1),
            (5, 2),
            (0, 3), (4, 3),
            (2, 4),
        ]
        placePattern(cells: cells, offsetX: 2, offsetY: grid.height / 2)
    }

    mutating func setupHWSS() {
        // Heavyweight spaceship.
        let cells: [(Int, Int)] = [
            (1, 0), (2, 0), (3, 0), (4, 0), (5, 0), (6, 0),
            (0, 1), (6, 1),
            (6, 2),
            (0, 3), (5, 3),
            (2, 4), (3, 4),
        ]
        placePattern(cells: cells, offsetX: 2, offsetY: grid.height / 2)
    }

    mutating func setupSimkinGliderGun() {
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
        placePattern(cells: cells, offsetX: 2, offsetY: 2)
    }

    mutating func setupToad() {
        // Period-2 oscillator.
        let cells: [(Int, Int)] = [
            (1, 0), (2, 0), (3, 0),
            (0, 1), (1, 1), (2, 1),
        ]
        placePattern(cells: cells, offsetX: grid.width / 2 - 2, offsetY: grid.height / 2)
    }

    mutating func setupBeacon() {
        // Period-2 oscillator.
        let cells: [(Int, Int)] = [
            (0, 0), (1, 0),
            (0, 1),
            (3, 2),
            (2, 3), (3, 3),
        ]
        placePattern(cells: cells, offsetX: grid.width / 2 - 2, offsetY: grid.height / 2 - 2)
    }
}
