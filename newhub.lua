--[[ OathHub 2.0 — release card
     two paths out: new build / old build
     new: https://raw.githubusercontent.com/Pykamoir/LolHoot/refs/heads/main/newui.lua
     old: https://raw.githubusercontent.com/Pykamoir/LolHoot/refs/heads/main/newhub.lua ]]
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local APP = "OathHubRelease"

local NEW_URL = "https://raw.githubusercontent.com/Pykamoir/LolHoot/refs/heads/main/newui.lua"
local OLD_URL = "https://raw.githubusercontent.com/Pykamoir/LolHoot/refs/heads/main/oldui.lua"

local function note(s)
	warn("[oathhub-release] " .. tostring(s))
end

local function guarded(tag, fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then note("FAIL " .. tag .. ": " .. tostring(err)) end
	return ok, err
end

local ROOT = LP:WaitForChild("PlayerGui")

---------------------------------------------------------------------
-- host selection — PlayerGui first, probe, roll back on failure
---------------------------------------------------------------------
local function hostList()
	local out = { { box = ROOT, label = "PlayerGui" } }
	local ok, hui = pcall(function() return gethui() end)
	if ok and hui and hui ~= ROOT then out[#out + 1] = { box = hui, label = "gethui" } end
	local okc, cg = pcall(function() return game:GetService("CoreGui") end)
	if okc and cg and cg ~= ROOT then out[#out + 1] = { box = cg, label = "CoreGui" } end
	return out
end

local function sweep()
	local names = { "OathHubRelease", "OathHubPromo", "OathHub" }
	for _ = 1, 2 do
		for _, h in ipairs(hostList()) do
			local ok, kids = pcall(function() return h.box:GetChildren() end)
			if ok and kids then
				for _, c in ipairs(kids) do
					local okn, nm = pcall(function() return c.Name end)
					if okn and type(nm) == "string" then
						for _, n in ipairs(names) do
							if nm == n then pcall(function() c:Destroy() end) end
						end
					end
				end
			end
		end
		task.wait()
	end
end

local function makeGui()
	local ok, sg = pcall(function()
		local g = Instance.new("ScreenGui")
		g.Name = APP
		g.ResetOnSpawn = false
		g.IgnoreGuiInset = true
		g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		g.DisplayOrder = 998
		return g
	end)
	return ok and sg or nil
end

local function tryHost(sg, container)
	local ok = pcall(function() sg.Parent = container end)
	if not ok or sg.Parent ~= container then return false end
	local probe = Instance.new("Frame")
	probe.Size = UDim2.fromOffset(2, 2)
	probe.BackgroundTransparency = 1
	probe.Parent = sg
	task.wait(0.06)
	local ok2, size = pcall(function() return probe.AbsoluteSize end)
	probe:Destroy()
	if not ok2 then return false end
	if typeof(size) == "Vector2" and size.X <= 0 then return false end
	return true
end

local function pickHost()
	for _, h in ipairs(hostList()) do
		local sg = makeGui()
		if sg and tryHost(sg, h.box) then return sg, h.label end
		if sg then pcall(function() sg:Destroy() end) end
	end
	return nil, "?"
end

---------------------------------------------------------------------
-- primitives
---------------------------------------------------------------------
local BG = Color3.fromRGB(16, 17, 19)
local DEEP = Color3.fromRGB(11, 12, 14)
local SURF = Color3.fromRGB(24, 25, 28)
local HEAD = Color3.fromRGB(20, 21, 24)
local LINE = Color3.fromRGB(44, 46, 51)
local HAIR = Color3.fromRGB(34, 36, 40)
local SSURF = Color3.fromRGB(34, 36, 40)
local DIM = Color3.fromRGB(158, 162, 170)
local MUTE = Color3.fromRGB(104, 108, 116)
local TEXT = Color3.fromRGB(238, 240, 243)
local ACCENT = Color3.fromRGB(88, 208, 176)
local GREEN = Color3.fromRGB(104, 206, 128)
local AMBER = Color3.fromRGB(226, 176, 108)
local RED = Color3.fromRGB(232, 96, 96)
local GOLD = Color3.fromRGB(255, 200, 60)
local MONO = Enum.Font.Code

local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 4)
	c.Parent = inst
	return c
end

local function edge(inst, col, alpha)
	local s = Instance.new("UIStroke")
	s.Color = col or LINE
	s.Thickness = 1
	s.Transparency = alpha or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function px(parent, name, x, y, w, h, col, transp, rad)
	local f = Instance.new("Frame")
	f.Name = name
	f.Position = UDim2.fromOffset(x, y)
	f.Size = UDim2.fromOffset(w, h)
	f.BackgroundColor3 = col or BG
	f.BorderSizePixel = 0
	if transp then f.BackgroundTransparency = transp end
	if rad then corner(f, rad) end
	f.Parent = parent
	return f
end

local function txt(parent, text, x, y, w, h, col, size, align, wrap)
	local l = Instance.new("TextLabel")
	l.Position = UDim2.fromOffset(x, y)
	l.Size = UDim2.fromOffset(w, h)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = col or DIM
	l.TextSize = size or 11
	l.Font = MONO
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	if wrap then
		l.TextWrapped = true
		l.TextYAlignment = Enum.TextYAlignment.Top
	end
	l.Parent = parent
	return l
end

local function btn(parent, name, x, y, w, h, col, size)
	local b = Instance.new("TextButton")
	b.Name = name or "btn"
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, h)
	b.BackgroundColor3 = col or SURF
	b.BorderSizePixel = 0
	b.AutoButtonColor = false
	b.Font = MONO
	b.TextSize = size or 11
	b.TextColor3 = TEXT
	b.Text = ""
	b.Active = true
	b.Selectable = true
	b.Parent = parent
	corner(b, 6)
	return b
end

local function on(b, fn)
	local last = 0
	local function fire()
		local now = os.clock()
		if now - last < 0.2 then return end
		last = now
		guarded("click", fn)
	end
	b.Activated:Connect(fire)
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.Touch then
			fire()
		end
	end)
end

---------------------------------------------------------------------
-- geometry
---------------------------------------------------------------------
local WW, WH = 560, 520
local TITLEH = 30
local BODY_Y = TITLEH + 4
local ACT_H = 62
local ACT_Y = WH - ACT_H - 12
local BODY_H = ACT_Y - BODY_Y - 10

local gui, win, header, strip, content, statusT
local launching = false
local minimised = false

---------------------------------------------------------------------
-- launch
---------------------------------------------------------------------
local function launch(url, label)
	if launching then return end
	launching = true
	statusT.Text = "loading " .. label .. " …"
	statusT.TextColor3 = AMBER
	win.Visible = false

	task.spawn(function()
		task.wait(0.22)
		local ok, err = pcall(function()
			local src = game:HttpGet(url)
			local fn = loadstring(src)
			if not fn then error("loadstring returned nil") end
			fn()
		end)
		if ok then return end
		note("launch " .. label .. ": " .. tostring(err))
		if win then win.Visible = true end
		statusT.Text = ("%s failed to load — %s"):format(label, tostring(err):sub(1, 90))
		statusT.TextColor3 = RED
		launching = false
	end)
end

---------------------------------------------------------------------
-- window
---------------------------------------------------------------------
local function shell()
	win.Active = true

	header = px(win, "Header", 0, 0, WW, TITLEH, HEAD, nil, 10)
	local ttl = txt(header, "OATHHUB", 14, 0, 130, TITLEH, TEXT, 12)
	ttl.TextYAlignment = Enum.TextYAlignment.Center
	local tag = txt(header, "version 2", 84, 0, 140, TITLEH, ACCENT, 10)
	tag.TextYAlignment = Enum.TextYAlignment.Center

	local closeB = btn(header, "Close", WW - 30, 5, 22, 20, SURF, 11)
	closeB.Text = "x"
	closeB.TextColor3 = DIM
	local minB = btn(header, "Min", WW - 56, 5, 22, 20, SURF, 11)
	minB.Text = "-"
	minB.TextColor3 = DIM

	local dragging, dragStart, startPos = false, nil, nil
	local function mouseish(i)
		return i.UserInputType == Enum.UserInputType.MouseButton1
			or i.UserInputType == Enum.UserInputType.Touch
	end
	header.InputBegan:Connect(function(i)
		if mouseish(i) then
			dragging, dragStart, startPos = true, i.Position, win.Position
		end
	end)
	header.InputEnded:Connect(function(i)
		if mouseish(i) then dragging = false end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if not dragging then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement
			or i.UserInputType == Enum.UserInputType.Touch then
			local d = i.Position - dragStart
			win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)

	on(closeB, function() if gui then pcall(function() gui:Destroy() end) end end)
	closeB.MouseEnter:Connect(function()
		closeB.BackgroundColor3 = RED
		closeB.TextColor3 = DEEP
	end)
	closeB.MouseLeave:Connect(function()
		closeB.BackgroundColor3 = SURF
		closeB.TextColor3 = DIM
	end)
	minB.MouseEnter:Connect(function()
		minB.BackgroundColor3 = SSURF
		minB.TextColor3 = TEXT
	end)
	minB.MouseLeave:Connect(function()
		minB.BackgroundColor3 = SURF
		minB.TextColor3 = DIM
	end)

	-------------------------------------------------------------
	-- body
	-------------------------------------------------------------
	content = px(win, "Body", 0, BODY_Y, WW, BODY_H, BG, 1)

	local hero = px(content, "Hero", 14, 0, WW - 28, 92, SURF, nil, 10)
	edge(hero, LINE, 0.4)
	px(hero, "Bar", 0, 0, 4, 92, ACCENT, nil, 2)
	local badge = px(hero, "Badge", WW - 100, 14, 74, 18, ACCENT, nil, 4)
	local bt = txt(badge, "NEW BUILD", 0, 0, 74, 18, DEEP, 9, Enum.TextXAlignment.Center)
	bt.TextYAlignment = Enum.TextYAlignment.Center

	local h1 = txt(hero, "OATHHUB 2.0", 18, 16, WW - 200, 30, TEXT, 26)
	h1.TextYAlignment = Enum.TextYAlignment.Center
	local h2 = txt(hero, "rebuilt for stability — same toolkit, less breakage", 18, 48, WW - 60, 16, DIM, 11)
	h2.TextTruncate = Enum.TextTruncate.AtEnd
	local h3 = txt(hero, "release · dec 2026", 18, 66, WW - 60, 14, MUTE, 10)

	-------------------------------------------------------------
	-- notes
	-------------------------------------------------------------
	local NOTES_Y = 104
	local scroll = Instance.new("ScrollingFrame")
	scroll.Position = UDim2.fromOffset(14, NOTES_Y)
	scroll.Size = UDim2.fromOffset(WW - 28, BODY_H - NOTES_Y - 4)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = SSURF
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingEnabled = true
	scroll.Parent = content
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 2)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = scroll

	local order = 0
	local function section(text)
		order = order + 1
		local f = px(scroll, "Sec", 0, 0, WW - 36, 22, BG, 1)
		f.LayoutOrder = order
		txt(f, text, 0, 6, WW - 40, 16, ACCENT, 10)
		txt(f, string.rep("-", 44), 0, 16, WW - 40, 6, HAIR, 9)
	end

	local function item(text, col)
		order = order + 1
		local f = px(scroll, "Item", 0, 0, WW - 36, 15, BG, 1)
		f.LayoutOrder = order
		txt(f, "+", 0, 0, 10, 15, col or GREEN, 11)
		local l = txt(f, text, 14, 0, WW - 54, 15, col or TEXT, 11)
		l.TextTruncate = Enum.TextTruncate.AtEnd
	end

	local function para(text)
		order = order + 1
		local f = px(scroll, "Para", 0, 0, WW - 36, 28, BG, 1)
		f.LayoutOrder = order
		local l = txt(f, text, 0, 0, WW - 40, 28, DIM, 11, nil, true)
		l.TextYAlignment = Enum.TextYAlignment.Top
	end

	section("what changed")
	item("election bar repaints off the game's own signal, not a poll")
	item("host probing — a dead CoreGui can no longer blank the UI")
	item("full-strength bars, gold at 100-101", GOLD)
	item("close, minimise and drag restored and hardened")
	item("tracker hard-stops when you switch players")
	item("no grey box artefacts behind scroll panels")

	parts = {}
	section("why it holds up")
	para("every container the window can live in is probed before it is trusted, and rolled back the moment it reports nothing. colour is a band table, so nothing washes out mid-range. the read path is signal driven, so a bad frame cannot zero a good count.")

	section("before you pick")
	para("both builds are live and stay separate. this card closes itself once one boots, so nothing stacks.")

	-------------------------------------------------------------
	-- actions
	-------------------------------------------------------------
	local act = px(win, "Actions", 0, ACT_Y, WW, ACT_H, BG, 1)
	px(act, "Rule", 14, 0, WW - 28, 1, HAIR)

	statusT = txt(act, "pick a build — nothing changes until you do", 14, 8, WW - 28, 14, MUTE, 10)
	statusT.TextTruncate = Enum.TextTruncate.AtEnd

	local BW = math.floor((WW - 28 - 8) / 2)
	local newB = btn(act, "New", 14, 30, BW, 24, ACCENT, 11)
	newB.Text = "continue with new UI"
	newB.TextColor3 = DEEP
	local oldB = btn(act, "Old", 14 + BW + 8, 30, BW, 24, SURF, 11)
	oldB.Text = "continue with old UI"
	oldB.TextColor3 = TEXT
	edge(oldB, LINE)

	newB.MouseEnter:Connect(function()
		if not launching then newB.BackgroundColor3 = Color3.fromRGB(112, 232, 200) end
	end)
	newB.MouseLeave:Connect(function() newB.BackgroundColor3 = ACCENT end)
	oldB.MouseEnter:Connect(function()
		oldB.BackgroundColor3 = SSURF
		oldB.TextColor3 = TEXT
	end)
	oldB.MouseLeave:Connect(function() oldB.BackgroundColor3 = SURF end)

	on(newB, function() launch(NEW_URL, "new ui") end)
	on(oldB, function() launch(OLD_URL, "old ui") end)

	-------------------------------------------------------------
	-- strip (minimise)
	-------------------------------------------------------------
	local function setMin(state)
		if not win then return end
		minimised = state
		content.Visible = not state
		act.Visible = not state
		header.Visible = not state
		win.Size = UDim2.fromOffset(WW, state and 22 or WH)
		if state then
			if not strip then
				strip = px(win, "Strip", 0, 0, WW, 22, HEAD, nil, 8)
				edge(strip, LINE)
				local lb = txt(strip, "OATHHUB 2.0  ·  click to restore", 12, 0, WW - 24, 22, ACCENT, 10)
				lb.TextYAlignment = Enum.TextYAlignment.Center
				local moved, from, spos, drag = false, nil, nil, false
				strip.InputBegan:Connect(function(i)
					if not mouseish(i) then return end
					moved, from, spos, drag = false, i.Position, win.Position, true
				end)
				strip.InputEnded:Connect(function(i)
					if not mouseish(i) then return end
					drag = false
					if not moved and from and (i.Position - from).Magnitude < 4 then
						setMin(false)
					end
				end)
				UserInputService.InputChanged:Connect(function(i)
					if not drag then return end
					if i.UserInputType ~= Enum.UserInputType.MouseMovement
						and i.UserInputType ~= Enum.UserInputType.Touch then return end
					local d = i.Position - from
					if d.Magnitude > 4 then moved = true end
					win.Position = UDim2.new(spos.X.Scale, spos.X.Offset + d.X,
						spos.Y.Scale, spos.Y.Offset + d.Y)
				end)
			end
			strip.Visible = true
		elseif strip then
			strip.Visible = false
		end
	end
	on(minB, function() setMin(not minimised) end)
end

---------------------------------------------------------------------
-- boot
---------------------------------------------------------------------
local STEPS = { "resolving host", "mounting release card", "ready" }

local function boot()
	gui = pickHost() or nil
	if not gui then
		local pg = LP:FindFirstChildOfClass("PlayerGui")
		gui = makeGui()
		if gui and pg then pcall(function() gui.Parent = pg end) end
	end
	if not gui or not gui.Parent then
		warn("[OathHubRelease] no usable GUI host")
		return
	end

	local bf = px(gui, "Boot", 0, 0, 340, 120, SURF, nil, 10)
	bf.Position = UDim2.new(0.5, -170, 0.5, -60)
	edge(bf, LINE, 0.4)
	txt(bf, "OATHHUB 2.0", 16, 14, 240, 18, TEXT, 13)
	txt(bf, "release card", 16, 32, 240, 14, MUTE, 10)
	local track = px(bf, "Track", 16, 58, 308, 3, SSURF, nil, 2)
	local fill = px(track, "Fill", 0, 0, 3, 3, ACCENT, nil, 2)
	local lg = txt(bf, "", 16, 70, 308, 40, DIM, 10, nil, true)

	for i, s in ipairs(STEPS) do
		TweenService:Create(fill, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
			Size = UDim2.new(i / #STEPS, 0, 1, 0),
		}):Play()
		lg.Text = lg.Text .. "· " .. s .. "\n"
		task.wait(0.18)
	end
	task.wait(0.2)
	bf:Destroy()

	win = px(gui, "Window", 0, 0, WW, WH, BG, nil, 10)
	win.Position = UDim2.new(0.5, -WW / 2, 0.5, -WH / 2)
	edge(win, LINE, 0.35)

	local ok, err = pcall(shell)
	if not ok then note("shell: " .. tostring(err)) end
end

guarded("sweep", sweep)
task.spawn(function()
	local ok, err = pcall(boot)
	if not ok then warn("[OathHubRelease] boot: " .. tostring(err)) end
end)
