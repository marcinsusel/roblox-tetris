local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local TetrisGame = require(ReplicatedStorage.Shared.TetrisGame)

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Constants
local CELL_SIZE = 25
local ROWS = 20
local COLS = 10
local TICK_RATE = 0.5 -- Seconds per drop

-- Setup UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TetrisGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, COLS * CELL_SIZE, 0, ROWS * CELL_SIZE)
mainFrame.Position = UDim2.new(0.5, -(COLS * CELL_SIZE)/2, 0.5, -(ROWS * CELL_SIZE)/2)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.Parent = screenGui

local scoreLabel = Instance.new("TextLabel")
scoreLabel.Size = UDim2.new(1, 0, 0, 30)
scoreLabel.Position = UDim2.new(0, 0, 0, -35)
scoreLabel.BackgroundTransparency = 1
scoreLabel.TextColor3 = Color3.new(1, 1, 1)
scoreLabel.TextSize = 24
scoreLabel.Text = "Score: 0"
scoreLabel.Parent = mainFrame

local cells = {}

for r = 1, ROWS do
	cells[r] = {}
	for c = 1, COLS do
		local cell = Instance.new("Frame")
		cell.Size = UDim2.new(0, CELL_SIZE - 2, 0, CELL_SIZE - 2) -- -2 for gap
		cell.Position = UDim2.new(0, (c-1) * CELL_SIZE + 1, 0, (r-1) * CELL_SIZE + 1)
		cell.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
		cell.BorderSizePixel = 0
		cell.Parent = mainFrame
		cells[r][c] = cell
	end
end

-- Game Instance
local gameInstance = TetrisGame.new()

-- Input Handling
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	
	if input.KeyCode == Enum.KeyCode.A or input.KeyCode == Enum.KeyCode.Left then
		gameInstance:Move(-1, 0, 0)
	elseif input.KeyCode == Enum.KeyCode.D or input.KeyCode == Enum.KeyCode.Right then
		gameInstance:Move(1, 0, 0)
	elseif input.KeyCode == Enum.KeyCode.S or input.KeyCode == Enum.KeyCode.Down then
		gameInstance:Move(0, 1, 0) -- Soft drop
	elseif input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.Up then
		gameInstance:Move(0, 0, 1) -- Rotate
	elseif input.KeyCode == Enum.KeyCode.R then
		gameInstance = TetrisGame.new() -- Reset
	end
	
	-- Instant update after input
	UpdateView()
end)

-- Game Loop
local lastTick = tick()

function UpdateView()
	local grid, score, gameOver = gameInstance:GetState()
	
	scoreLabel.Text = "Score: " .. score .. (gameOver and " (GAME OVER - Press R)" or "")
	
	for r = 1, ROWS do
		for c = 1, COLS do
			local color = grid[r][c]
			if color then
				cells[r][c].BackgroundColor3 = color
			else
				cells[r][c].BackgroundColor3 = Color3.fromRGB(50, 50, 50)
			end
		end
	end
end

RunService.Heartbeat:Connect(function()
	if tick() - lastTick > TICK_RATE then
		gameInstance:Tick()
		lastTick = tick()
		UpdateView()
	end
end)

gameInstance:SpawnPiece()
UpdateView()
