local Tetrominoes = {}

Tetrominoes.Colors = {
	I = Color3.fromRGB(0, 255, 255),
	J = Color3.fromRGB(0, 0, 255),
	L = Color3.fromRGB(255, 170, 0),
	O = Color3.fromRGB(255, 255, 0),
	S = Color3.fromRGB(0, 255, 0),
	T = Color3.fromRGB(170, 0, 255),
	Z = Color3.fromRGB(255, 0, 0)
}

-- Shapes are defined as a list of (x, y) coordinates relative to a center.
-- Using a simplified rotation system references (typically Super Rotation System is complex, so we'll do simple offsets)
-- 0,0 is the center of rotation usually.
Tetrominoes.Shapes = {
	I = {
		{ { -1, 0 }, { 0, 0 }, { 1, 0 }, { 2, 0 } }, -- 0 deg
		{ { 1, -1 }, { 1, 0 }, { 1, 1 }, { 1, 2 } }, -- 90 deg
	},
	J = {
		{ { -1, 1 }, { -1, 0 }, { 0, 0 }, { 1, 0 } },
		{ { 1, 1 }, { 0, 1 }, { 0, 0 }, { 0, -1 } },
		{ { 1, -1 }, { 1, 0 }, { 0, 0 }, { -1, 0 } },
		{ { -1, -1 }, { 0, -1 }, { 0, 0 }, { 0, 1 } }
	},
	L = {
		{ { 1, 1 }, { -1, 0 }, { 0, 0 }, { 1, 0 } },
		{ { 1, -1 }, { 0, 1 }, { 0, 0 }, { 0, -1 } },
		{ { -1, -1 }, { 1, 0 }, { 0, 0 }, { -1, 0 } },
		{ { -1, 1 }, { 0, -1 }, { 0, 0 }, { 0, 1 } }
	},
	O = {
		{ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } } -- O doesn't rotate effectively
	},
	S = {
		{ { -1, 0 }, { 0, 0 }, { 0, 1 }, { 1, 1 } },
		{ { 0, 1 }, { 0, 0 }, { 1, 0 }, { 1, -1 } }
	},
	T = {
		{ { 0, 1 }, { -1, 0 }, { 0, 0 }, { 1, 0 } },
		{ { 1, 0 }, { 0, 1 }, { 0, 0 }, { 0, -1 } },
		{ { 0, -1 }, { 1, 0 }, { 0, 0 }, { -1, 0 } },
		{ { -1, 0 }, { 0, -1 }, { 0, 0 }, { 0, 1 } }
	},
	Z = {
		{ { -1, 1 }, { 0, 1 }, { 0, 0 }, { 1, 0 } },
		{ { 1, 1 }, { 1, 0 }, { 0, 0 }, { 0, -1 } }
	}
}

-- Helper to get rotated shape indices efficiently
function Tetrominoes.GetShape(type, rotationIndex)
	local shapes = Tetrominoes.Shapes[type]
	if #shapes == 1 then return shapes[1] end
	return shapes[(rotationIndex - 1) % #shapes + 1]
end

return Tetrominoes
