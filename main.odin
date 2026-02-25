// Conway's Game of Life
// 1. Any live cell with fewer than 2 live neighbours dies (underpopulation).
// 2. Any live cell with 2 or 3 live neighbours survives.
// 3. Any live cell with more than 3 live neighbours dies (overpopulation).
// 4. Any dead cell with exactly 3 live neighbours becomes alive (reproduction).

package main

import "core:fmt"
import "core:math/rand"

GRID_SIZE :: 100

// Grid is a fixed size 2D array.
// e.g. 100 rows with 100 columns.
// `true` means alive and `false` means dead which makes it simple to count neighbours.
Grid :: [GRID_SIZE][GRID_SIZE]bool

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

main :: proc() {
	grid := init_grid()

	fmt.println(grid[0][:10])
}
