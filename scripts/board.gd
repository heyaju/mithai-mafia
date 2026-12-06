extends RefCounted

const SIZE := 8
const TYPES := 6
var cells: Array[int] = []
var rng := RandomNumberGenerator.new()

func start(seed_value: int = -1) -> void:
	if seed_value == -1:
		rng.randomize()
	else:
		rng.seed = seed_value
	shuffle_board()

func shuffle_board() -> void:
	while true:
		cells.clear()
		for y in range(SIZE):
			for x in range(SIZE):
				var options: Array[int] = []
				for t in range(TYPES):
					if x >= 2 and cells[-1] == t and cells[-2] == t:
						continue
					if y >= 2 and cells[(y-1)*SIZE+x] == t and cells[(y-2)*SIZE+x] == t:
						continue
					options.append(t)
				cells.append(options[rng.randi_range(0, options.size()-1)])
		if has_move():
			return

func adjacent(a: int, b: int) -> bool:
	if a < 0 or b < 0 or a >= SIZE*SIZE or b >= SIZE*SIZE:
		return false
	return abs(a % SIZE - b % SIZE) + abs(floori(float(a)/SIZE) - floori(float(b)/SIZE)) == 1

func swap(a: int, b: int) -> void:
	var t := cells[a]
	cells[a] = cells[b]
	cells[b] = t

func matches() -> Array[int]:
	var found: Dictionary = {}
	for y in range(SIZE):
		for x in range(SIZE):
			var i := y*SIZE+x
			var t := cells[i]
			if t < 0:
				continue
			if x < SIZE-2 and cells[i+1] == t and cells[i+2] == t:
				for k in range(3):
					found[i+k] = true
			if y < SIZE-2 and cells[i+SIZE] == t and cells[i+2*SIZE] == t:
				for k in range(3):
					found[i+k*SIZE] = true
	var result: Array[int] = []
	for i in found:
		result.append(i)
	return result

func has_move() -> bool:
	for i in range(cells.size()):
		for j in [i+1, i+SIZE]:
			if not adjacent(i, j):
				continue
			swap(i, j)
			var valid := not matches().is_empty()
			swap(i, j)
			if valid:
				return true
	return false

func clear_and_refill(hit: Array[int]) -> void:
	for i in hit:
		cells[i] = -1
	for x in range(SIZE):
		var write := SIZE-1
		for y in range(SIZE-1, -1, -1):
			var t := cells[y*SIZE+x]
			if t >= 0:
				cells[write*SIZE+x] = t
				write -= 1
		while write >= 0:
			cells[write*SIZE+x] = rng.randi_range(0, TYPES-1)
			write -= 1
