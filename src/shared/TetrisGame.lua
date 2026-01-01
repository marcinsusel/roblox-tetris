local Tetrominoes = require(script.Parent.Tetrominoes)

local TetrisGame = {}
TetrisGame.__index = TetrisGame

local ROWS = 20
local COLS = 10

function TetrisGame.new()
	local self = setmetatable({}, TetrisGame)
	self.Grid = {} -- 2D array [row][col] = color or nil
	self.Score = 0
	self.GameOver = false
	self.CurrentPiece = nil
	self.PieceRow = 0
	self.PieceCol = 0
	self.PieceRotation = 1
	
	-- Initialize empty grid
	for r = 1, ROWS do
		self.Grid[r] = {}
		for c = 1, COLS do
			self.Grid[r][c] = nil
		end
	end
	
	return self
end

function TetrisGame:SpawnPiece()
	local types = {"I", "J", "L", "O", "S", "T", "Z"}
	local type = types[math.random(1, #types)]
	
	self.CurrentPiece = type
	self.PieceRotation = 1
	self.PieceRow = 1
	self.PieceCol = math.floor(COLS / 2)
	
	-- Check immediate collision (Game Over)
	if self:CheckCollision(self.PieceRow, self.PieceCol, self.PieceRotation) then
		self.GameOver = true
	end
end

function TetrisGame:CheckCollision(row, col, rotation)
	local shape = Tetrominoes.GetShape(self.CurrentPiece, rotation)
	for _, block in ipairs(shape) do
		local r = row + block[2]
		local c = col + block[1]
		
		-- Boundary checks
		if c < 1 or c > COLS or r > ROWS then
			return true
		end
		
		-- Grid checks (only if r > 0, since pieces can spawn slightly above or at top)
		if r >= 1 and self.Grid[r] and self.Grid[r][c] then
			return true
		end
	end
	return false
end

function TetrisGame:LockPiece()
	local shape = Tetrominoes.GetShape(self.CurrentPiece, self.PieceRotation)
	for _, block in ipairs(shape) do
		local r = self.PieceRow + block[2]
		local c = self.PieceCol + block[1]
		if r >= 1 and r <= ROWS and c >= 1 and c <= COLS then
			self.Grid[r][c] = Tetrominoes.Colors[self.CurrentPiece]
		end
	end
	self:ClearLines()
	self:SpawnPiece()
end

function TetrisGame:ClearLines()
	local linesCleared = 0
	for r = ROWS, 1, -1 do
		local full = true
		for c = 1, COLS do
			if not self.Grid[r][c] then
				full = false
				break
			end
		end
		
		if full then
			linesCleared = linesCleared + 1
			-- Move everything down
			for above = r, 2, -1 do
				self.Grid[above] = self.Grid[above - 1]
			end
			self.Grid[1] = {} -- New empty top row
			-- Since we shifted down into 'r', we need to check 'r' again next iteration? 
			-- Actually with a simple for loop shifting down, it's safer to rebuild or iterate carefully.
			-- Let's use a simpler approach: create new grid without the full lines.
		end
	end
	
	-- Re-implement clear lines properly to correspond to standard simple algorithm
	if linesCleared > 0 then
		local newGrid = {}
		local r_idx = ROWS
		for r = ROWS, 1, -1 do
			local full = true
			for c = 1, COLS do
				if not self.Grid[r][c] then
					full = false
					break
				end
			end
			
			if not full then
				newGrid[r_idx] = self.Grid[r]
				r_idx = r_idx - 1
			end
		end
		
		-- Fill remaining top rows with empty
		for r = r_idx, 1, -1 do
			newGrid[r] = {}
		end
		self.Grid = newGrid
		self.Score = self.Score + (linesCleared * 100) -- Simple scoring
	end
end

function TetrisGame:Tick()
	if self.GameOver then return end
	
	if not self.CurrentPiece then
		self:SpawnPiece()
	else
		-- Try moving down
		if not self:CheckCollision(self.PieceRow + 1, self.PieceCol, self.PieceRotation) then
			self.PieceRow = self.PieceRow + 1
		else
			self:LockPiece()
		end
	end
end

function TetrisGame:Move(dx, dy, dRot)
	if self.GameOver or not self.CurrentPiece then return end
	
	-- Prioritize rotation, then movement
	local newRot = self.PieceRotation
	if dRot ~= 0 then
		local shapes = Tetrominoes.Shapes[self.CurrentPiece]
		-- shapes is array of rotations.
		-- logic in Tetrominoes says GetShape handles modulo.
		-- But we need to update the index.
		-- Let's just increment/decrement index.
		newRot = newRot + dRot
		-- Ensure positive 1-based index manually if needed or rely on GetShape logic?
		-- GetShape uses (index-1)%# + 1, so internal index can be anything.
	end
	
	local newRow = self.PieceRow + dy
	local newCol = self.PieceCol + dx
	
	if not self:CheckCollision(newRow, newCol, newRot) then
		self.PieceRow = newRow
		self.PieceCol = newCol
		self.PieceRotation = newRot
		return true
	end
	return false
end

function TetrisGame:GetState()
	-- Return a view of the grid with the active piece temporarily composed
	local displayGrid = {}
	for r = 1, ROWS do
		displayGrid[r] = {}
		for c = 1, COLS do
			displayGrid[r][c] = self.Grid[r][c]
		end
	end
	
	if self.CurrentPiece then
		local shape = Tetrominoes.GetShape(self.CurrentPiece, self.PieceRotation)
		local color = Tetrominoes.Colors[self.CurrentPiece]
		for _, block in ipairs(shape) do
			local r = self.PieceRow + block[2]
			local c = self.PieceCol + block[1]
			if r >= 1 and r <= ROWS and c >= 1 and c <= COLS then
				displayGrid[r][c] = color
			end
		end
	end
	
	return displayGrid, self.Score, self.GameOver
end

return TetrisGame
