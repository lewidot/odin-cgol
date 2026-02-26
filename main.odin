// Conway's Game of Life
// 1. Any live cell with fewer than 2 live neighbours dies (underpopulation).
// 2. Any live cell with 2 or 3 live neighbours survives.
// 3. Any live cell with more than 3 live neighbours dies (overpopulation).
// 4. Any dead cell with exactly 3 live neighbours becomes alive (reproduction).

package main

import "core:fmt"
import "core:math/rand"
import rl "vendor:raylib"

GRID_SIZE :: 100

// The 8 directions: up-left, up, up-right, left, right, down-left, down, down-right.
NEIGHBOURS :: [8][2]int{{-1, -1}, {-1, 0}, {-1, 1}, {0, -1}, {0, 1}, {1, -1}, {1, 0}, {1, 1}}

// Seconds between simulation ticks.
STEP_INTERVAL :: 0.075

// Grid is a fixed size 2D array.
// e.g. 100 rows with 100 columns.
// `true` means alive and `false` means dead which makes it simple to count neighbours.
Grid :: [GRID_SIZE][GRID_SIZE]bool

// The game state.
// The current grid and a timer that controls the simulation speed.
// The timer is so that it does not iterate at the frame rate, instead allowing us to accumulate time between state changes.
State :: struct {
	grid:     Grid,
	time_acc: f32,
}

// Initialise the starting Grid state.
// Each cell has a 50% chance of being alive.
init_grid :: proc() -> Grid {
	grid: Grid

	// Loop through each row.
	for y in 0 ..< GRID_SIZE {
		// Loop through each column in the row.
		for x in 0 ..< GRID_SIZE {
			// Assign a boolean value whether the random number is greater than or equal to 0.5.
			grid[y][x] = rand.float32() >= 0.5
		}
	}

	return grid
}

// Compute the next generation from the current grid.
step :: proc(current: Grid) -> Grid {
	next: Grid

	// Iterate over the entire grid, checking all neighbours for each cell.
	for y in 0 ..< GRID_SIZE {
		for x in 0 ..< GRID_SIZE {
			// Count live neighbours.
			live_neighbours := 0

			// Calculate position in the grid for each neighbour.
			for n in NEIGHBOURS {
				ny := y + n[0]
				nx := x + n[1]

				// Bounds check to make sure neighbour is within the grid.
				// Must be index 0 to 99.
				if ny >= 0 && ny < GRID_SIZE && nx >= 0 && nx < GRID_SIZE {
					// Cast the boolean to an int for each valid neighbour to track neighbour count.
					live_neighbours += int(current[ny][nx])
				}
			}

			// Apply the game rules.
			if current[y][x] {
				// Value is true so the cell is alive.
				// If the number of live neighbours is 2 or 3, then the cell will survive.
				// If the expression is true than the next grid cell will be true, otherwise it will be false.
				next[y][x] = live_neighbours == 2 || live_neighbours == 3
			} else {
				// Value is false so the cell is dead.
				// The cell will stay dead unless it has 3 live neighbours.
				next[y][x] = live_neighbours == 3
			}

		}}

	return next
}

// The game update loop that runs every frame.
update :: proc(state: ^State) {
	// Accumulate the time since the last frame.
	state.time_acc += rl.GetFrameTime()

	// Step to the next iteration when enough time has passed.
	if state.time_acc > STEP_INTERVAL {
		// Reset timer.
		state.time_acc = 0
		state.grid = step(state.grid)
	}
}

// The render procedure to run each frame that displays the grid state.
render :: proc(state: ^State) {
	// Get the current window dimensions. This handles resizing.
	screen_w := f32(rl.GetScreenWidth())
	screen_h := f32(rl.GetScreenHeight())

	// Use 90% of the smaller dimension so the grid fits with padding.
	min_dim := min(screen_w, screen_h)
	grid_length := 0.9 * min_dim

	// Centre the grid on the screen.
	start_x: f32
	start_y: f32

	if screen_h > screen_w {
		// Window is taller so center vertically with x axis padding.
		start_x = 0.1 * min_dim
		start_y = (screen_h - grid_length) / 2
	} else {
		// Window is square or wide so center horizontally.
		start_y = 0.1 * min_dim
		start_x = (screen_w - grid_length) / 2
	}

	// Each cell is a square.
	cell_size := grid_length / f32(GRID_SIZE)

	// Draw the grid.
	rl.BeginDrawing()
	defer rl.EndDrawing()

	rl.ClearBackground(rl.BLACK)

	// Iterate through grid and draw a rectangle for each alive cell.
	for y in 0 ..< GRID_SIZE {
		y_pos := start_y + f32(y) * cell_size

		for x in 0 ..< GRID_SIZE {
			if state.grid[y][x] {
				// Draw a rectangle with position, size and colour.
				rl.DrawRectangleV(
					{start_x + f32(x) * cell_size, y_pos},
					{cell_size - 1, cell_size - 1}, // size (1px gap)
					rl.RED,
				)
			}
		}
	}

}

main :: proc() {
	// Create the raylib window.
	rl.InitWindow(800, 600, "Conway's Game of Life")
	defer rl.CloseWindow()

	// Let the user resize the window.
	rl.SetWindowState({.WINDOW_RESIZABLE})

	// Target 60fps.
	rl.SetTargetFPS(60)

	// Initialise the state.
	state := State {
		grid     = init_grid(),
		time_acc = 0,
	}

	// Run the simulation.
	for !rl.WindowShouldClose() {
		update(&state)
		render(&state)
	}
}
