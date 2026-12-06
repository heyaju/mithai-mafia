extends SceneTree

const Board = preload("res://scripts/board.gd")

func _initialize() -> void:
	var board = Board.new()
	for seed_value in range(100):
		board.start(seed_value)
		if board.cells.size() != 64 or not board.matches().is_empty() or not board.has_move():
			push_error("Invalid initial board: %s" % seed_value)
			quit(1)
			return
		if board.adjacent(7, 8) or not board.adjacent(0, 8) or not board.adjacent(0, 1):
			push_error("Adjacency failure")
			quit(1)
			return
		var before = board.cells.duplicate()
		board.swap(0, 1)
		board.swap(0, 1)
		if before != board.cells:
			push_error("Swap reversal failure")
			quit(1)
			return
		board.cells[0] = 0
		board.cells[1] = 0
		board.cells[2] = 0
		var hit: Array[int] = board.matches()
		if not (0 in hit and 1 in hit and 2 in hit):
			push_error("Match detection failure")
			quit(1)
			return
		board.clear_and_refill(hit)
		for tile in board.cells:
			if tile < 0 or tile >= Board.TYPES:
				push_error("Refill failure")
				quit(1)
				return
	print("PASS: 100 seeded boards, adjacency, swaps, matches and refill")
	quit(0)
