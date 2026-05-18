-----------------------------------------------------------
-- Map Type (size)
-----------------------------------------------------------

-- "Blitz": close quarters, 1 main obj (~15min)
R8DERZ.MAPTYPE_SMALL = 1

-- "Raid": ground vehicles, 1 main obj, 0-2 side objs (~30min)
R8DERZ.MAPTYPE_MEDIUM = 2

-- "Expedition": air spawns, ground + air vehicles, 2 main obj, 3 side objectives (~45min)
R8DERZ.MAPTYPE_LARGE = 4

-----------------------------------------------------------
-- Round State
-----------------------------------------------------------

-- Not in game yet
R8DERZ.ROUND_PREGAME = 0

-- players in level
R8DERZ.ROUND_PLAYING = 1

-- triggered escape sequence
R8DERZ.ROUND_ESCAPE = 2

-- post-game, win or lose
R8DERZ.ROUND_FINISHED = 3