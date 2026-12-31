local UNIT = 32
local ACCEL = 50 * UNIT -- pixels per second²
local DAMPING = 4
local WIDTH, HEIGHT
local dude = { x = 0, y = 0, vx = 0, vy = 0, ax = 0, ay = 0, w = UNIT, h = UNIT }
local dirX, dirY = 0, 0
local trail = {}

local controls = {
	w = { axis = "y", dir = -1, opposite = "s" },
	a = { axis = "x", dir = -1, opposite = "d" },
	s = { axis = "y", dir = 1, opposite = "w" },
	d = { axis = "x", dir = 1, opposite = "a" },
}

local function setDir(axis, dir)
	if axis == "x" then
		dirX = dir
	else
		dirY = dir
	end
end

-- handles one dimension, so x and y share the logic
local function bounce(pos, vel, size, limit)
	if pos < 0 then
		return 0, math.abs(vel)
	elseif pos + size > limit then
		return limit - size, -math.abs(vel)
	end
	return pos, vel
end

local function flatten(tbl, out)
	out = out or {}
	for i = 1, #tbl do
    	local v = tbl[i]
		if type(v) == "table" then
			flatten(v, out)
		else
			out[#out + 1] = v
		end
	end
	return out
end

function love.load()
	WIDTH, HEIGHT = love.graphics.getDimensions()
	table.insert(trail, {dude.x, dude.y})

end

function love.keypressed(key)
	if key == "q" then
		love.event.quit()
	end
	local c = controls[key]
	if c then
		setDir(c.axis, c.dir)
	end
end

function love.keyreleased(key)
	local c = controls[key]
	if c then
		-- if the opposite key is still held, go that way; otherwise stop
		setDir(c.axis, love.keyboard.isDown(c.opposite) and -c.dir or 0)
	end
end

function love.update(dt)
	local dx, dy = dirX, dirY

	-- stop diagonal movement from being faster
	if dx ~= 0 and dy ~= 0 then
		dx, dy = dx * math.sqrt(0.5), dy * math.sqrt(0.5)
	end

	dude.ax, dude.ay = dx * ACCEL, dy * ACCEL

	local decay = DAMPING ^ -dt
	dude.vx = (dude.vx + dude.ax * dt) * decay
	dude.vy = (dude.vy + dude.ay * dt) * decay

	dude.x, dude.vx = bounce(dude.x + dude.vx * dt, dude.vx, dude.w, WIDTH)
	dude.y, dude.vy = bounce(dude.y + dude.vy * dt, dude.vy, dude.h, HEIGHT)
	table.insert(trail, {dude.x, dude.y})
	while #trail > 10 do
		table.remove(trail)
	end
end

function love.draw()
	love.graphics.setColor(1, 1, 1)
	love.graphics.line(unpack(trail))
	love.graphics.print(("Accel: %.0f Velocity: %.0f"):format(dude.ax, dude.vx), 50, 50)

	love.graphics.setColor(1, 0, 1)
	love.graphics.rectangle("fill", dude.x, dude.y, dude.w, dude.h)
end
