-- ===== RuzgarZorx UI Framework (Foxname-style dark minimal, standalone) =====
local RZUI = (function()
	local TweenService = game:GetService("TweenService")
	local UIS = game:GetService("UserInputService")
	local TextService = game:GetService("TextService")
	local CoreGui = (gethui and gethui()) or game:GetService("CoreGui")

	local COL = {
		shell = Color3.fromRGB(12, 10, 26),
		panel = Color3.fromRGB(11, 10, 24),
		card = Color3.fromRGB(28, 27, 46),
		cardHi = Color3.fromRGB(40, 38, 64),
		glass = Color3.fromRGB(22, 18, 52),
		glassHi = Color3.fromRGB(42, 36, 90),
		glassT = 0.38,
		glassHiT = 0.26,
		navSel = Color3.fromRGB(255, 255, 255),
		text = Color3.fromRGB(248, 247, 253),
		sub = Color3.fromRGB(202, 196, 232),
		muted = Color3.fromRGB(165, 158, 204),
		icon = Color3.fromRGB(190, 182, 236),
		green = Color3.fromRGB(48, 209, 88),
		blue = Color3.fromRGB(10, 132, 255),
		blue2 = Color3.fromRGB(118, 182, 255),
		accent = Color3.fromRGB(130, 148, 255),
		purple = Color3.fromRGB(196, 152, 255),
		red = Color3.fromRGB(255, 95, 110),
		track = Color3.fromRGB(74, 70, 108),
		white = Color3.fromRGB(255, 255, 255),
	}

	local WREF = nil

	local function new(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props or {}) do o[k] = v end
		if parent then o.Parent = parent end
		return o
	end

	local function corner(o, r)
		return new("UICorner", { CornerRadius = UDim.new(0, r) }, o)
	end

	local function strokeOf(o, color, trans, thick)
		return new("UIStroke", {
			Color = color or COL.white,
			Transparency = trans == nil and 0.86 or trans,
			Thickness = thick or 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, o)
	end

	local function textStroke(lbl, trans, thick)
		return new("UIStroke", {
			Color = Color3.fromRGB(8, 6, 24),
			Transparency = trans == nil and 0.55 or trans,
			Thickness = thick or 1.3,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
		}, lbl)
	end

	local function padOf(o, t, r, b, l)
		return new("UIPadding", {
			PaddingTop = UDim.new(0, t or 0),
			PaddingRight = UDim.new(0, r or 0),
			PaddingBottom = UDim.new(0, b or 0),
			PaddingLeft = UDim.new(0, l or 0),
		}, o)
	end

	local function gradOf(o, c1, c2, rot, t1, t2)
		return new("UIGradient", {
			Color = ColorSequence.new(c1, c2),
			Rotation = rot or 0,
			Transparency = NumberSequence.new(t1 or 0, t2 or 0),
		}, o)
	end

	local function tween(o, t, props, style)
		local info = TweenInfo.new(t or 0.16, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tw = TweenService:Create(o, info, props)
		tw:Play()
		return tw
	end

	local function keep(conn)
		if WREF then WREF:Keep(conn) end
		return conn
	end

	-- ===== Toggle row (pill card + green switch) =====
	local function createToggle(parent, cfg)
		cfg = cfg or {}
		local state = cfg.Default and true or false
		local desc = cfg.Description or cfg.Desc
		local h = desc and 62 or 52
		local row = new("TextButton", {
			Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = COL.glass, BackgroundTransparency = COL.glassT,
			BorderSizePixel = 0, AutoButtonColor = false, Text = "", LayoutOrder = cfg.Order or 0,
		}, parent)
		corner(row, 14)
		strokeOf(row, COL.white, 0.88, 1)

		new("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(16, desc and 10 or 0),
			Size = UDim2.new(1, -84, 0, desc and 20 or h),
			Font = Enum.Font.GothamMedium, Text = cfg.Name or "Toggle", TextSize = 13,
			TextColor3 = COL.text, TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = desc and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		if desc then
			new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 31), Size = UDim2.new(1, -84, 0, 16),
				Font = Enum.Font.Gotham, Text = desc, TextSize = 11, TextColor3 = COL.sub,
				TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
			}, row)
		end

		local track = new("Frame", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(46, 26),
			BackgroundColor3 = state and COL.green or COL.track, BorderSizePixel = 0,
		}, row)
		corner(track, 13)
		local knob = new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, state and 23 or 3, 0.5, 0), Size = UDim2.fromOffset(20, 20),
			BackgroundColor3 = COL.white, BorderSizePixel = 0,
		}, track)
		corner(knob, 10)
		new("UIStroke", { Color = Color3.fromRGB(0, 0, 0), Transparency = 0.86, Thickness = 1 }, knob)

		local function render(anim)
			local kp = UDim2.new(0, state and 23 or 3, 0.5, 0)
			if anim then
				tween(knob, 0.18, { Position = kp }, Enum.EasingStyle.Back)
				tween(track, 0.16, { BackgroundColor3 = state and COL.green or COL.track })
			else
				knob.Position = kp
				track.BackgroundColor3 = state and COL.green or COL.track
			end
		end
		render(false)

		row.MouseEnter:Connect(function()
			tween(row, 0.12, { BackgroundColor3 = COL.glassHi, BackgroundTransparency = COL.glassHiT })
		end)
		row.MouseLeave:Connect(function()
			tween(row, 0.12, { BackgroundColor3 = COL.glass, BackgroundTransparency = COL.glassT })
		end)
		row.MouseButton1Click:Connect(function()
			state = not state
			render(true)
			if cfg.Callback then pcall(cfg.Callback, state) end
		end)

		local ctl = {}
		function ctl:Set(v, silent)
			state = v and true or false
			render(true)
			if not silent and cfg.Callback then pcall(cfg.Callback, state) end
		end
		function ctl:Get() return state end
		ctl.Row = row
		return ctl
	end

	-- ===== Slider (Foxname style: label above, pill card with blue track) =====
	local function createSlider(parent, cfg)
		cfg = cfg or {}
		local minv = tonumber(cfg.Min or cfg.Minimum) or 0
		local maxv = tonumber(cfg.Max or cfg.Maximum) or 100
		if maxv <= minv then maxv = minv + 1 end
		local prec = tonumber(cfg.Precision) or 0
		local val = math.clamp(tonumber(cfg.Default) or minv, minv, maxv)
		local function fmt(v)
			if prec <= 0 then return tostring(math.floor(v + 0.5)) end
			return string.format("%." .. tostring(prec) .. "f", v)
		end

		local row = new("Frame", {
			Size = UDim2.new(1, 0, 0, 76), BackgroundTransparency = 1,
			LayoutOrder = cfg.Order or 0,
		}, parent)

		local nameLbl = new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 0), Size = UDim2.new(1, -90, 0, 18),
			Font = Enum.Font.GothamSemibold, Text = cfg.Name or "Slider", TextSize = 14, TextColor3 = COL.text,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		textStroke(nameLbl)
		local valLbl = new("TextLabel", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 0), Size = UDim2.fromOffset(80, 18),
			Font = Enum.Font.GothamBold, Text = fmt(val), TextSize = 14, TextColor3 = COL.blue2,
			TextXAlignment = Enum.TextXAlignment.Right,
		}, row)
		textStroke(valLbl, 0.6, 1.2)

		local card = new("Frame", {
			Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 48),
			BackgroundColor3 = COL.glass, BackgroundTransparency = COL.glassT, BorderSizePixel = 0,
		}, row)
		corner(card, 14)
		strokeOf(card, COL.white, 0.88, 1)

		local left = 20
		local right = 20
		if cfg.Icon then
			new("TextLabel", {
				BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 17, 0.5, 0), Size = UDim2.fromOffset(24, 24),
				Font = Enum.Font.GothamBold, Text = cfg.Icon, TextSize = 15, TextColor3 = COL.icon,
			}, card)
			left = 48
		end
		if cfg.IconRight then
			new("TextLabel", {
				BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -15, 0.5, 0), Size = UDim2.fromOffset(24, 24),
				Font = Enum.Font.GothamBold, Text = cfg.IconRight, TextSize = 15, TextColor3 = COL.icon,
			}, card)
			right = 46
		end

		local track = new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, left, 0.5, 0), Size = UDim2.new(1, -(left + right), 0, 4),
			BackgroundColor3 = COL.track, BorderSizePixel = 0,
		}, card)
		corner(track, 2)
		local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = COL.blue, BorderSizePixel = 0 }, track)
		corner(fill, 2)
		local knob = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(20, 14),
			BackgroundColor3 = COL.white, BorderSizePixel = 0,
		}, track)
		corner(knob, 7)
		new("UIStroke", { Color = Color3.fromRGB(0, 0, 0), Transparency = 0.8, Thickness = 1 }, knob)

		local hit = new("TextButton", {
			BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1),
			Text = "", AutoButtonColor = false,
		}, card)

		local function apply()
			local frac = (val - minv) / (maxv - minv)
			fill.Size = UDim2.new(frac, 0, 1, 0)
			knob.Position = UDim2.new(frac, 0, 0.5, 0)
			valLbl.Text = fmt(val)
		end
		apply()

		local dragging = false
		local function fromX(x)
			local frac = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			local p = 10 ^ prec
			local raw = math.floor((minv + (maxv - minv) * frac) * p + 0.5) / p
			raw = math.clamp(raw, minv, maxv)
			if raw ~= val then
				val = raw
				apply()
				if cfg.Callback then pcall(cfg.Callback, val) end
			end
		end
		hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				fromX(input.Position.X)
			end
		end)
		keep(UIS.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				fromX(input.Position.X)
			end
		end))
		keep(UIS.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end))
		card.MouseEnter:Connect(function()
			tween(card, 0.12, { BackgroundColor3 = COL.glassHi, BackgroundTransparency = COL.glassHiT })
		end)
		card.MouseLeave:Connect(function()
			tween(card, 0.12, { BackgroundColor3 = COL.glass, BackgroundTransparency = COL.glassT })
		end)

		local ctl = {}
		function ctl:Set(v, silent)
			v = tonumber(v)
			if v == nil then return end
			val = math.clamp(v, minv, maxv)
			apply()
			if not silent and cfg.Callback then pcall(cfg.Callback, val) end
		end
		function ctl:Get() return val end
		ctl.Row = row
		return ctl
	end

	-- ===== Button (rounded pill, flat colors) =====
	local function createButton(parent, cfg, sizeOverride)
		cfg = cfg or {}
		local variant = cfg.Variant or "secondary"
		local h = tonumber(cfg.Height) or 42
		local label = cfg.Name or cfg.Text or "Button"
		if cfg.Icon and cfg.Icon ~= "" then label = tostring(cfg.Icon) .. "  " .. tostring(label) end
		local btn = new("TextButton", {
			Size = sizeOverride or UDim2.new(1, 0, 0, h),
			BackgroundColor3 = COL.card, BorderSizePixel = 0,
			AutoButtonColor = false, Font = Enum.Font.GothamSemibold,
			Text = label, TextSize = tonumber(cfg.TextSize) or 13,
			TextColor3 = COL.text, LayoutOrder = cfg.Order or 0,
		}, parent)
		corner(btn, math.clamp(math.floor(h * 0.36), 8, 18))
		local base, hover, txt = COL.glass, COL.glassHi, COL.text
		local baseT, hoverT = COL.glassT, COL.glassHiT
		if variant == "primary" or variant == "accent" then
			base, hover, txt = COL.blue, Color3.fromRGB(38, 148, 255), COL.white
			baseT, hoverT = 0, 0
		elseif variant == "danger" then
			base, hover, txt = Color3.fromRGB(96, 30, 54), Color3.fromRGB(146, 40, 62), Color3.fromRGB(255, 158, 166)
			baseT, hoverT = 0.22, 0.12
		elseif variant == "green" then
			base, hover, txt = COL.green, Color3.fromRGB(64, 222, 104), COL.white
			baseT, hoverT = 0, 0
		end
		btn.BackgroundColor3 = base
		btn.BackgroundTransparency = baseT
		btn.TextColor3 = txt
		strokeOf(btn, COL.white, 0.88, 1)
		btn.MouseEnter:Connect(function()
			tween(btn, 0.12, { BackgroundColor3 = hover, BackgroundTransparency = hoverT })
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, 0.12, { BackgroundColor3 = base, BackgroundTransparency = baseT })
		end)
		btn.MouseButton1Click:Connect(function()
			if btn.Active == false then return end
			if cfg.Callback then pcall(cfg.Callback) end
		end)
		btn.Active = true
		return btn
	end

	-- ===== Section (flat group: header + pill rows) =====
	local function createSection(page, title, subtitle, opts)
		opts = opts or {}
		local isFirst = page._order == 1
		local card = new("Frame", {
			Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, BorderSizePixel = 0,
			LayoutOrder = page._order,
		}, page.Frame)
		page._order = page._order + 1
		new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, card)

		local reserve = isFirst and 112 or 0
		local rightW = 0
		local rightBtn = nil
		if opts.RightButton then
			local rc = opts.RightButton
			rightW = math.max(80, #tostring(rc.Name or "Btn") * 7 + (rc.Icon and 22 or 0) + 34)
		elseif opts.Badge then
			local bd = opts.Badge
			rightW = 34 + #tostring(bd.Text or "") * 7
		end

		local head = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1, LayoutOrder = 0,
		}, card)
		local left = new("Frame", {
			Size = UDim2.new(1, -(reserve + (rightW > 0 and (rightW + 10) or 0)), 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, head)
		new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, left)
		local secTitle = new("TextLabel", {
			Size = UDim2.new(1, 0, 0, 21), BackgroundTransparency = 1, Font = Enum.Font.GothamBold,
			Text = title or "Section", TextSize = 17, TextColor3 = COL.text,
			TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1,
		}, left)
		textStroke(secTitle, 0.5, 1.5)
		if subtitle and subtitle ~= "" then
			local secSub = new("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
				Font = Enum.Font.Gotham, Text = subtitle, TextSize = 12, TextColor3 = COL.sub,
				TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2,
			}, left)
			textStroke(secSub, 0.6, 1.2)
		end
		if opts.RightButton then
			local rc = opts.RightButton
			rightBtn = createButton(head, {
				Name = rc.Name, Icon = rc.Icon, Variant = rc.Variant or "secondary", Height = 32, TextSize = 12, Callback = rc.Callback,
			}, UDim2.fromOffset(rightW, 32))
			rightBtn.AnchorPoint = Vector2.new(1, 0)
			rightBtn.Position = UDim2.new(1, -reserve, 0, 0)
		elseif opts.Badge then
			local bd = opts.Badge
			local badge = new("Frame", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -reserve, 0, 2), Size = UDim2.fromOffset(rightW, 26),
				BackgroundColor3 = COL.glass, BackgroundTransparency = 0.3, BorderSizePixel = 0,
			}, head)
			corner(badge, 13)
			strokeOf(badge, COL.white, 0.88, 1)
			local dot = new("Frame", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(7, 7),
				BackgroundColor3 = bd.Color or COL.green, BorderSizePixel = 0,
			}, badge)
			corner(dot, 4)
			new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(25, 0), Size = UDim2.new(1, -31, 1, 0),
				Font = Enum.Font.GothamBold, Text = bd.Text or "", TextSize = 10, TextColor3 = COL.text,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, badge)
		end

		local sec = { Frame = card, _n = 0 }
		local function nxt()
			sec._n = sec._n + 1
			return sec._n
		end
		function sec:Toggle(c)
			c = c or {}
			c.Order = nxt()
			return createToggle(card, c)
		end
		function sec:Slider(c)
			c = c or {}
			c.Order = nxt()
			return createSlider(card, c)
		end
		function sec:Button(c)
			c = c or {}
			c.Order = nxt()
			return createButton(card, c)
		end
		function sec:ButtonRow(list)
			list = list or {}
			local n = #list
			if n == 0 then return end
			local h = tonumber(list[1].Height) or 42
			local gap = 10
			local holder = new("Frame", {
				Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = nxt(),
			}, card)
			for i, b in ipairs(list) do
				b.Height = b.Height or h
				local btn = createButton(holder, b, UDim2.new(1 / n, -((n - 1) * gap) / n, 0, h))
				btn.Position = UDim2.new((i - 1) / n, (i - 1) * gap / n, 0, 0)
			end
		end
		function sec:Label(text, color)
			local l = new("TextLabel", {
				Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
				Position = UDim2.fromOffset(4, 0),
				Font = Enum.Font.Gotham, Text = text or "", TextSize = 12, TextColor3 = color or COL.sub,
				TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
				LayoutOrder = nxt(),
			}, card)
			return { Set = function(_, v) l.Text = tostring(v) end, Label = l }
		end
		function sec:Note(text)
			return sec:Label(text, COL.muted)
		end
		function sec:Divider()
			return new("Frame", {
				Size = UDim2.new(1, -8, 0, 1), BackgroundColor3 = COL.white, BackgroundTransparency = 0.92,
				BorderSizePixel = 0, LayoutOrder = nxt(), Position = UDim2.fromOffset(4, 0),
			}, card)
		end
		function sec:LegendRow(name, color, right)
			local row = new("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = COL.glass, BackgroundTransparency = COL.glassT, BorderSizePixel = 0, LayoutOrder = nxt() }, card)
			corner(row, 12)
			strokeOf(row, COL.white, 0.88, 1)
			local dot = new("Frame", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(10, 10),
				BackgroundColor3 = color, BorderSizePixel = 0,
			}, row)
			corner(dot, 5)
			new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -140, 1, 0),
				Font = Enum.Font.GothamMedium, Text = name, TextSize = 13, TextColor3 = COL.text,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, row)
			new("TextLabel", {
				BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 0),
				Size = UDim2.new(0, 110, 1, 0), Font = Enum.Font.Gotham, Text = right or "", TextSize = 12,
				TextColor3 = COL.sub, TextXAlignment = Enum.TextXAlignment.Right,
			}, row)
			return row
		end
		function sec:InfoRow(name, value)
			local row = new("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = COL.glass, BackgroundTransparency = COL.glassT, BorderSizePixel = 0, LayoutOrder = nxt() }, card)
			corner(row, 12)
			strokeOf(row, COL.white, 0.88, 1)
			new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -176, 1, 0),
				Font = Enum.Font.Gotham, Text = name, TextSize = 13, TextColor3 = COL.sub,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, row)
			new("TextLabel", {
				BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 0),
				Size = UDim2.new(0, 160, 1, 0), Font = Enum.Font.GothamMedium, Text = tostring(value or ""), TextSize = 13,
				TextColor3 = COL.text, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
			}, row)
			return row
		end
		function sec:Stats(items)
			local gap = 10
			local n = #items
			local holder = new("Frame", { Size = UDim2.new(1, 0, 0, 78), BackgroundTransparency = 1, LayoutOrder = nxt() }, card)
			local map = {}
			for i, it in ipairs(items) do
				local c = new("Frame", {
					Position = UDim2.new((i - 1) / n, (i - 1) * gap / n, 0, 0),
					Size = UDim2.new(1 / n, -((n - 1) * gap) / n, 1, 0),
					BackgroundColor3 = COL.glass, BackgroundTransparency = COL.glassT, BorderSizePixel = 0,
				}, holder)
				corner(c, 14)
				strokeOf(c, COL.white, 0.88, 1)
				local dot = new("Frame", {
					Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(7, 7),
					BackgroundColor3 = it.Color or COL.blue2, BorderSizePixel = 0,
				}, c)
				corner(dot, 4)
				local val = new("TextLabel", {
					BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 24), Size = UDim2.new(1, -20, 0, 26),
					Font = Enum.Font.GothamBold, Text = tostring(it.Value or 0), TextSize = 21, TextColor3 = COL.text,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, c)
				new("TextLabel", {
					BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 52), Size = UDim2.new(1, -20, 0, 14),
					Font = Enum.Font.Gotham, Text = it.Name or "", TextSize = 11, TextColor3 = COL.sub,
					TextXAlignment = Enum.TextXAlignment.Left,
				}, c)
				map[it.Key or it.Name] = val
			end
			return { Set = function(_, key, v) local l = map[key]; if l then l.Text = tostring(v) end end }
		end
		sec.RightButton = rightBtn
		return sec
	end

	-- ===== Window =====
	local RZUI = {}
	RZUI.__index = RZUI

	function RZUI:CreateWindow(cfg)
		cfg = cfg or {}
		local W = setmetatable({}, RZUI)
		W.Pages = {}
		W.Toasts = {}
		W.Connections = {}
		W.Visible = true
		W.Maximized = false
		W.ScaleMul = 1
		W.OnVisibility = nil
		WREF = W

		function W:Keep(c)
			self.Connections[#self.Connections + 1] = c
			return c
		end

		local title = tostring(cfg.Title or "RUZGARZORX")
		local badgeText = tostring(cfg.Badge or "HUB")
		local subtitle = tostring(cfg.Subtitle or "")
		local keybind = cfg.Keybind or Enum.KeyCode.RightControl
		local normalSize = cfg.Size or Vector2.new(940, 620)
		local curSize = normalSize
		local function viewportSize()
			return (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
		end
		local function computeBig()
			local vp = viewportSize()
			return Vector2.new(math.clamp(math.floor(vp.X * 0.86), 980, 1660), math.clamp(math.floor(vp.Y * 0.86), 650, 950))
		end

		local RADIUS = 22
		local gui = new("ScreenGui", {
			Name = "RuzgarZorxHub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			IgnoreGuiInset = true, DisplayOrder = 999,
		}, CoreGui)
		W.Gui = gui

		local main = new("Frame", {
			Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(curSize.X, curSize.Y), BackgroundColor3 = COL.shell,
			BorderSizePixel = 0, ClipsDescendants = true,
		}, gui)
		W.Main = main
		corner(main, RADIUS)

		local scaleObj = new("UIScale", { Scale = 1 }, main)
		W.ScaleObj = scaleObj

		-- ===== Free positioning (window can be dragged; offset from screen center, unscaled px) =====
		local offX, offY = 0, 0
		local savedOff = nil
		local function currentScale()
			local s = tonumber(scaleObj.Scale) or 1
			if s < 0.05 then s = 0.05 end
			return s
		end
		local function applyPos()
			main.Position = UDim2.new(0.5, offX, 0.5, offY)
		end
		local function clampOff()
			local vp = viewportSize()
			local s = currentScale()
			local maxOx = math.max(0, vp.X * 0.5 - curSize.X * s * 0.5 - 6) / s
			local maxOy = math.max(0, vp.Y * 0.5 - curSize.Y * s * 0.5 - 6) / s
			offX = math.clamp(offX, -maxOx, maxOx)
			offY = math.clamp(offY, -maxOy, maxOy)
			applyPos()
		end
		local function centerWindow()
			offX, offY = 0, 0
			applyPos()
		end
		function W:Center()
			centerWindow()
		end
		function W:SetOffset(x, y)
			offX = tonumber(x) or 0
			offY = tonumber(y) or 0
			clampOff()
		end
		function W:GetOffset()
			return offX, offY
		end
		local function refreshScale()
			local vp = viewportSize()
			local base = math.clamp(math.min(vp.X / (curSize.X + 50), vp.Y / (curSize.Y + 50)), 0.45, 1.05)
			local s = base * (tonumber(W.ScaleMul) or 1)
			s = math.min(s, vp.X / (curSize.X + 8), vp.Y / (curSize.Y + 8))
			scaleObj.Scale = s
			clampOff()
		end
		refreshScale()
		W.ScaleObj = scaleObj
		function W:SetScale(mul)
			self.ScaleMul = math.clamp(tonumber(mul) or 1, 0.6, 1.6)
			refreshScale()
		end
		W:Keep(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
			local cam = workspace.CurrentCamera
			if cam then W:Keep(cam:GetPropertyChangedSignal("ViewportSize"):Connect(refreshScale)) end
			refreshScale()
		end))
		do
			local c0 = workspace.CurrentCamera
			if c0 then
				W:Keep(c0:GetPropertyChangedSignal("ViewportSize"):Connect(function()
					if W.Maximized then
						curSize = computeBig()
						main.Size = UDim2.fromOffset(curSize.X, curSize.Y)
					end
					refreshScale()
				end))
			end
		end

		-- ===== Full-window anime artwork background (Foxname style, rounded frame) =====
		local bgFallback = new("Frame", {
			Name = "ArtFallback", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(30, 24, 80),
			BorderSizePixel = 0, ZIndex = 1,
		}, main)
		gradOf(bgFallback, Color3.fromRGB(34, 27, 92), Color3.fromRGB(124, 108, 210), 45)
		corner(bgFallback, RADIUS)
		local bgImg = new("ImageLabel", {
			Name = "ArtImage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			Image = "", ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 2,
		}, main)
		corner(bgImg, RADIUS)
		local bgTint = new("Frame", {
			Name = "Tint", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(9, 7, 24),
			BackgroundTransparency = 0.86, BorderSizePixel = 0, ZIndex = 3,
		}, main)
		corner(bgTint, RADIUS)
		local sideShade = new("Frame", {
			Name = "SideShade", Size = UDim2.new(0, 330, 1, 0), BackgroundColor3 = Color3.fromRGB(9, 7, 26),
			BorderSizePixel = 0, ZIndex = 4,
		}, main)
		corner(sideShade, RADIUS)
		new("UIGradient", {
			Rotation = 0,
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.40), NumberSequenceKeypoint.new(1, 1) }),
		}, sideShade)
		-- rounded light frame border drawn on top of every layer
		local frameBorder = new("Frame", {
			Name = "Border", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			ZIndex = 45, Active = false,
		}, main)
		corner(frameBorder, RADIUS)
		strokeOf(frameBorder, COL.white, 0.84, 1.3)
		do
			local artUrl = cfg.Art
			local cacheName = cfg.ArtCache or "ruzgarzorx_bg_v2.jpg"
			if artUrl and artUrl ~= "" then
				task.spawn(function()
					local okA, res = pcall(function()
						local gca = getcustomasset or getsynasset
						local wf = writefile or writefileasync
						if type(gca) ~= "function" or type(wf) ~= "function" then return nil end
						local has = false
						if type(isfile) == "function" then has = isfile(cacheName) == true end
						if not has then
							local data = game:HttpGet(artUrl)
							if type(data) ~= "string" or #data < 256 then return nil end
							wf(cacheName, data)
						end
						return gca(cacheName)
					end)
					if okA and type(res) == "string" and res ~= "" and bgImg and bgImg.Parent then
						bgImg.Image = res
						bgImg.Visible = true
					end
				end)
			end
		end

		-- ===== Sidebar (transparent list over the artwork) =====
		local sideW = 212
		local sidebar = new("Frame", {
			Name = "Sidebar", Size = UDim2.new(0, sideW, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 6,
		}, main)
		W.Sidebar = sidebar

		-- Brand block (logo shows the cat artwork; "R" gradient is the fallback until it loads)
		local logoTargets = {}
		local brand = new("Frame", { Name = "Brand", Size = UDim2.new(1, 0, 0, 70), BackgroundTransparency = 1 }, sidebar)
		local logo = new("Frame", { Position = UDim2.fromOffset(16, 18), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = COL.blue, BorderSizePixel = 0, ClipsDescendants = true }, brand)
		corner(logo, 10)
		new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBlack, Text = "R", TextSize = 18, TextColor3 = COL.white, ZIndex = 1 }, logo)
		local logoImg = new("ImageLabel", {
			Name = "LogoImage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			Image = "", ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 2,
		}, logo)
		corner(logoImg, 10)
		logoTargets[#logoTargets + 1] = logoImg
		local titleW = TextService:GetTextSize(title, 13, Enum.Font.GothamBlack, Vector2.new(1000, 100)).X
		local brandTitle = new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(59, 17), Size = UDim2.fromOffset(titleW + 6, 17),
			Font = Enum.Font.GothamBlack, Text = title, TextSize = 14, TextColor3 = COL.text,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, brand)
		textStroke(brandTitle, 0.45, 1.4)
		local badgeW = TextService:GetTextSize(badgeText, 9, Enum.Font.GothamBold, Vector2.new(1000, 100)).X + 14
		local badge = new("Frame", {
			Position = UDim2.fromOffset(59 + titleW + 8, 19), Size = UDim2.fromOffset(badgeW, 14),
			BackgroundColor3 = COL.blue, BorderSizePixel = 0,
		}, brand)
		corner(badge, 5)
		new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold, Text = badgeText, TextSize = 9, TextColor3 = COL.white }, badge)
		local brandSub = new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(59, 37), Size = UDim2.fromOffset(140, 14),
			Font = Enum.Font.Gotham, Text = subtitle, TextSize = 10, TextColor3 = COL.sub,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, brand)
		textStroke(brandSub, 0.55, 1.2)
		do
			local logoGrad = new("UIGradient", {
				Rotation = 35,
				Color = ColorSequence.new(Color3.fromRGB(96, 140, 255), Color3.fromRGB(150, 104, 255)),
			}, logo)
			logo.BackgroundColor3 = COL.white
		end

		-- Nav
		local navList = new("Frame", { Name = "Nav", Position = UDim2.fromOffset(12, 74), Size = UDim2.new(0, sideW - 24, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, sidebar)
		new("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder }, navList)

		-- User card (bottom)
		local userCard = new("Frame", {
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -12), Size = UDim2.new(0, sideW - 24, 0, 56),
			BackgroundColor3 = COL.glass, BackgroundTransparency = 0.34, BorderSizePixel = 0,
		}, sidebar)
		corner(userCard, 14)
		strokeOf(userCard, COL.white, 0.88, 1)
		local avatar = new("ImageLabel", {
			Position = UDim2.fromOffset(11, 11), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = COL.card,
			BorderSizePixel = 0,
			Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(lp and lp.UserId or 0) .. "&w=48&h=48",
		}, userCard)
		corner(avatar, 17)
		local online = new("Frame", {
			AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromOffset(44, 44), Size = UDim2.fromOffset(10, 10),
			BackgroundColor3 = COL.green, BorderSizePixel = 0,
		}, userCard)
		corner(online, 5)
		new("UIStroke", { Color = COL.glass, Thickness = 2 }, online)
		local dn = tostring((lp and (lp.DisplayName or lp.Name)) or "Player")
		if #dn > 14 then dn = string.sub(dn, 1, 13) .. "..." end
		new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(54, 10), Size = UDim2.new(1, -60, 0, 17),
			Font = Enum.Font.GothamSemibold, Text = dn, TextSize = 12, TextColor3 = COL.text,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, userCard)
		new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(54, 28), Size = UDim2.new(1, -58, 0, 14),
			Font = Enum.Font.Gotham, Text = "RuzgarZorx v2  ·  RightCtrl", TextSize = 9, TextColor3 = COL.sub,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, userCard)

		-- ===== Content region (transparent: controls + rows float over the artwork) =====
		local content = new("Frame", {
			Name = "Content", Position = UDim2.fromOffset(sideW, 8), Size = UDim2.new(1, -(sideW + 8), 1, -16),
			BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 10,
		}, main)
		W.Content = content

		-- Window controls (top-right title strip; each button has its own generous hit area and
		-- clear spacing so close can never be hit while dragging or clicking rows below)
		local controls = new("Frame", {
			Name = "Controls", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 8),
			Size = UDim2.fromOffset(126, 30), BackgroundTransparency = 1, ZIndex = 20,
		}, main)
		local CTRL_COL = Color3.fromRGB(230, 226, 250)
		local function ctrlBtn(glyph, xoff, glyphSize, onClick, danger)
			local b = new("TextButton", {
				Position = UDim2.fromOffset(xoff, 0), Size = UDim2.fromOffset(30, 30),
				BackgroundColor3 = danger and COL.red or COL.white,
				BackgroundTransparency = danger and 0.72 or 1, BorderSizePixel = 0, AutoButtonColor = false,
				Font = Enum.Font.GothamBold, Text = glyph, TextSize = glyphSize or 14,
				TextColor3 = danger and COL.white or CTRL_COL, ZIndex = 21,
			}, controls)
			corner(b, 15)
			b.MouseEnter:Connect(function()
				if danger then
					tween(b, 0.1, { BackgroundColor3 = COL.red, BackgroundTransparency = 0.05, TextColor3 = COL.white })
				else
					tween(b, 0.1, { BackgroundColor3 = COL.white, BackgroundTransparency = 0.84, TextColor3 = COL.white })
				end
			end)
			b.MouseLeave:Connect(function()
				tween(b, 0.12, { BackgroundTransparency = danger and 0.72 or 1, TextColor3 = danger and COL.white or CTRL_COL })
			end)
			b.MouseButton1Click:Connect(onClick)
			return b
		end
		local minBtn = ctrlBtn("–", 2, 20, function() W:Minimize() end, false)
		local maxBtn = ctrlBtn("□", 48, 15, function() W:ToggleMaximize() end, false)
		ctrlBtn("×", 96, 18, function() W:Close() end, true)

		-- ===== Dragging (move the window: top title strip / sidebar brand / empty background) =====
		local dragZone = new("TextButton", {
			Name = "DragZone", Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -150, 0, 46),
			BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Text = "", ZIndex = 16,
		}, main)
		local bgDrag = new("Frame", {
			Name = "BgDrag", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			Active = true, ZIndex = 5,
		}, main)
		do
			local dragging = false
			local dragStart, startOx, startOy = nil, 0, 0
			local function beginDrag(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					dragStart = input.Position
					startOx, startOy = offX, offY
				end
			end
			dragZone.InputBegan:Connect(beginDrag)
			bgDrag.InputBegan:Connect(beginDrag)
			W:Keep(UIS.InputChanged:Connect(function(input)
				if not dragging then return end
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					local d = input.Position - dragStart
					local s = currentScale()
					offX = startOx + d.X / s
					offY = startOy + d.Y / s
					clampOff()
				end
			end))
			W:Keep(UIS.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end))
		end

		local PageMeta = {}
		PageMeta.__index = PageMeta

		function W:Page(name, icon)
			local idx = #self.Pages + 1
			local btn = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = COL.navSel, BackgroundTransparency = 1, BorderSizePixel = 0,
				AutoButtonColor = false, Text = "", LayoutOrder = idx,
			}, navList)
			corner(btn, 12)
			local iconLbl = new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(24, 42),
				Font = Enum.Font.GothamBold, Text = icon or "•", TextSize = 15, TextColor3 = COL.icon,
			}, btn)
			textStroke(iconLbl, 0.55, 1.2)
			local lbl = new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -50, 1, 0),
				Font = Enum.Font.GothamSemibold, Text = name, TextSize = 14, TextColor3 = COL.sub,
				TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
			}, btn)
			textStroke(lbl, 0.5, 1.3)

			-- Pages start below the title strip so rows/thumbsticks never sit under the window controls
			local pageFrame = new("ScrollingFrame", {
				Name = "Page_" .. name, Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40),
				BackgroundTransparency = 1, BorderSizePixel = 0,
				CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3,
				ScrollBarImageColor3 = COL.white, ScrollBarImageTransparency = 0.74, ScrollingDirection = Enum.ScrollingDirection.Y,
				Visible = false, ClipsDescendants = true,
			}, content)
			new("UIListLayout", { Padding = UDim.new(0, 22), SortOrder = Enum.SortOrder.LayoutOrder }, pageFrame)
			padOf(pageFrame, 56, 24, 14, 24)

			local page = setmetatable({
				Name = name, Window = self, Frame = pageFrame, Button = btn,
				Icon = iconLbl, Label = lbl, _order = 1, Active = false,
			}, PageMeta)
			self.Pages[idx] = page

			btn.MouseButton1Click:Connect(function() self:SelectPage(idx) end)
			btn.MouseEnter:Connect(function()
				if not page.Active then tween(btn, 0.12, { BackgroundTransparency = 0.92 }) end
			end)
			btn.MouseLeave:Connect(function()
				if not page.Active then tween(btn, 0.12, { BackgroundTransparency = 1 }) end
			end)
			return page
		end

		function W:SelectPage(idx)
			if type(idx) == "table" then
				for i, p in ipairs(self.Pages) do if p == idx then idx = i break end end
			end
			for i, p in ipairs(self.Pages) do
				local on = (i == idx)
				p.Active = on
				p.Frame.Visible = on
				tween(p.Button, 0.14, { BackgroundTransparency = on and 0.86 or 1 })
				tween(p.Label, 0.14, { TextColor3 = on and COL.white or COL.sub })
				tween(p.Icon, 0.14, { TextColor3 = on and COL.white or COL.icon })
			end
			self.CurrentPage = idx
			if self.OnPage then pcall(self.OnPage, idx) end
		end

		function PageMeta:Section(title, subtitle, opts)
			return createSection(self, title, subtitle, opts)
		end

		-- ===== Minimize pill =====
		local mini = new("Frame", {
			Name = "Mini", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 20, 1, -20),
			Size = UDim2.fromOffset(176, 40), BackgroundColor3 = COL.shell,
			BorderSizePixel = 0, Visible = false,
		}, gui)
		W.Mini = mini
		corner(mini, 20)
		strokeOf(mini, COL.white, 0.86, 1)
		local mlogo = new("Frame", { Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = COL.blue, BorderSizePixel = 0, ClipsDescendants = true }, mini)
		corner(mlogo, 8)
		new("UIGradient", { Rotation = 35, Color = ColorSequence.new(Color3.fromRGB(96, 140, 255), Color3.fromRGB(150, 104, 255)) }, mlogo)
		mlogo.BackgroundColor3 = COL.white
		new("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBlack, Text = "R", TextSize = 13, TextColor3 = COL.white, ZIndex = 1 }, mlogo)
		local mlogoImg = new("ImageLabel", {
			Name = "MiniLogoImage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
			Image = "", ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 2,
		}, mlogo)
		corner(mlogoImg, 8)
		logoTargets[#logoTargets + 1] = mlogoImg

		-- Logo artwork loader (cat picture in the brand box; falls back to the "R" gradient if unavailable)
		do
			local logoUrl = cfg.Logo
			local logoCache = cfg.LogoCache or "ruzgarzorx_cat_v1.jpg"
			if logoUrl and logoUrl ~= "" then
				task.spawn(function()
					local okL, resL = pcall(function()
						local gca = getcustomasset or getsynasset
						local wf = writefile or writefileasync
						if type(gca) ~= "function" or type(wf) ~= "function" then return nil end
						local has = false
						if type(isfile) == "function" then has = isfile(logoCache) == true end
						if not has then
							local data = game:HttpGet(logoUrl)
							if type(data) ~= "string" or #data < 128 then return nil end
							wf(logoCache, data)
						end
						return gca(logoCache)
					end)
					if okL and type(resL) == "string" and resL ~= "" then
						for _, t in ipairs(logoTargets) do
							if t and t.Parent then
								t.Image = resL
								t.Visible = true
							end
						end
					end
				end)
			end
		end
		new("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(41, 0), Size = UDim2.new(1, -62, 1, 0), Font = Enum.Font.GothamBold, Text = title .. " " .. badgeText, TextSize = 10, TextColor3 = COL.text, TextXAlignment = Enum.TextXAlignment.Left }, mini)
		local mdot = new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = COL.green, BorderSizePixel = 0 }, mini)
		corner(mdot, 4)
		local mhit = new("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, mini)
		mhit.MouseEnter:Connect(function() tween(mini, 0.12, { BackgroundColor3 = Color3.fromRGB(26, 26, 28) }) end)
		mhit.MouseLeave:Connect(function() tween(mini, 0.12, { BackgroundColor3 = COL.shell }) end)
		local miniMoved = false
		mhit.MouseButton1Click:Connect(function()
			if miniMoved then miniMoved = false return end
			W:Open()
		end)
		do
			local dragging, dragStart, startPos = false, nil, nil
			mhit.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true; dragStart = input.Position; startPos = mini.Position
				end
			end)
			W:Keep(UIS.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					local d = input.Position - dragStart
					if d.X * d.X + d.Y * d.Y > 16 then
						miniMoved = true
						mini.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
					end
				end
			end))
			W:Keep(UIS.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
			end))
		end

		-- ===== Toast notifications =====
		local toasts = new("Frame", {
			Name = "Toasts", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 52),
			Size = UDim2.fromOffset(300, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 30,
		}, main)
		new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Right }, toasts)
		local toastOrder = 0

		function W:Notify(n)
			n = n or {}
			local tTitle = n.Title or title
			local tDesc = tostring(n.Description or n.Content or "")
			local life = tonumber(n.Lifetime or n.Duration) or 4
			toastOrder = toastOrder + 1
			local toast = new("Frame", {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Color3.fromRGB(34, 34, 37),
				BorderSizePixel = 0, LayoutOrder = toastOrder, ZIndex = 30,
			}, toasts)
			corner(toast, 14)
			strokeOf(toast, COL.white, 0.88, 1)
			padOf(toast, 12, 14, 12, 16)
			new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, toast)
			local headRow = new("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 31 }, toast)
			local tdot = new("Frame", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(6, 6),
				BackgroundColor3 = COL.blue, BorderSizePixel = 0, ZIndex = 32,
			}, headRow)
			corner(tdot, 3)
			new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(13, 0), Size = UDim2.new(1, -13, 1, 0),
				Font = Enum.Font.GothamSemibold, Text = tTitle,
				TextSize = 12, TextColor3 = COL.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 32,
			}, headRow)
			if tDesc ~= "" then
				new("TextLabel", {
					Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
					Font = Enum.Font.Gotham, Text = tDesc, TextSize = 11, TextColor3 = COL.sub, TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 32,
				}, toast)
			end
			local pTrack = new("Frame", {
				Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = COL.white, BackgroundTransparency = 0.88,
				BorderSizePixel = 0, LayoutOrder = 3, ZIndex = 32, ClipsDescendants = true,
			}, toast)
			corner(pTrack, 1)
			local pFill = new("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = COL.blue, BorderSizePixel = 0, ZIndex = 33 }, pTrack)
			corner(pFill, 1)
			local sc = new("UIScale", { Scale = 0.92 }, toast)
			tween(sc, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
			if life > 0 then
				tween(pFill, life, { Size = UDim2.new(0, 0, 1, 0) }, Enum.EasingStyle.Linear)
			end
			table.insert(self.Toasts, toast)
			if #self.Toasts > 4 then
				local old = table.remove(self.Toasts, 1)
				if old and old.Parent then old:Destroy() end
			end
			local function removeToast()
				for i, t in ipairs(self.Toasts) do
					if t == toast then table.remove(self.Toasts, i); break end
				end
				if toast.Parent then
					tween(sc, 0.15, { Scale = 0.9 })
					tween(toast, 0.15, { BackgroundTransparency = 1 })
					task.delay(0.17, function() if toast.Parent then toast:Destroy() end end)
				end
			end
			do
				local removing = false
				local function kill() if not removing then removing = true; removeToast() end end
				if life > 0 then task.delay(life, kill) end
				toast.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then kill() end
				end)
			end
			return toast
		end

		-- ===== Visibility (position is kept where the user dragged it) =====
		function W:ApplyVisibility()
			local vis = self.Visible
			if vis then clampOff() end
			main.Visible = vis
			mini.Visible = (not vis) and self.MiniAllowed == true
			if self.OnVisibility then pcall(self.OnVisibility, vis) end
		end
		function W:Open()
			self.Visible = true
			self.MiniAllowed = false
			self:ApplyVisibility()
		end
		function W:Minimize()
			self.Visible = false
			self.MiniAllowed = true
			self:ApplyVisibility()
		end
		function W:Close()
			self.Visible = false
			self.MiniAllowed = false
			self:ApplyVisibility()
		end
		function W:SetVisible(v)
			if v then self:Open() else self:Close() end
		end
		function W:Toggle()
			if self.Visible then self:Minimize() else self:Open() end
		end
		function W:ToggleMaximize()
			self.Maximized = not self.Maximized
			if self.Maximized then
				savedOff = { x = offX, y = offY }
				offX, offY = 0, 0
				curSize = computeBig()
			else
				curSize = normalSize
				if savedOff then offX, offY = savedOff.x, savedOff.y else offX, offY = 0, 0 end
			end
			if maxBtn then maxBtn.Text = self.Maximized and "▣" or "□" end
			refreshScale()
			tween(main, 0.22, { Size = UDim2.fromOffset(curSize.X, curSize.Y) })
		end

		W:Keep(UIS.InputBegan:Connect(function(input, gpe)
			if gpe then return end
			if input.KeyCode == keybind then
				if W.Visible then W:Minimize() else W:Open() end
			end
		end))

		function W:Destroy()
			for _, c in ipairs(self.Connections) do pcall(function() c:Disconnect() end) end
			self.Connections = {}
			for _, t in ipairs(self.Toasts) do if t.Parent then pcall(function() t:Destroy() end) end end
			self.Toasts = {}
			if self.Gui then pcall(function() self.Gui:Destroy() end) end
			self.Gui = nil
			if WREF == self then WREF = nil end
		end

		W.MiniAllowed = false
		return W
	end

	return RZUI
end)()

-- Standalone module return (loadstring ile disari alinir)
return RZUI
