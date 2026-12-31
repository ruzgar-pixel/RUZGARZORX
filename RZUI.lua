--[[
=====================================================================
  RuzgarZorx UI - Sade Surum (tek dosya, acik kaynak, okunakli kod)

  Kullanim:
    local RZUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/ruzgar-pixel/RUZGARZORX/main/RuzgarZorx_UI.lua"))()

    local win = RZUI:CreateWindow({
        Title = "RUZGARZORX", Badge = "HUB", Subtitle = "Oyun adi",
        Keybind = Enum.KeyCode.RightControl,
        -- Asagidakiler opsiyonel (resim yuklemek icin):
        -- Art = "https://.../bg.jpg",   ArtCache = "bg.jpg",
        -- Logo = "https://.../cat.jpg", LogoCache = "cat.jpg",
    })

    local page = win:Page("Main", "◈")
    local sec = page:Section("Bolum", "Kisa aciklama")

    local sw = sec:Toggle({ Name = "Ozellik", Description = "Aciklama", Default = false,
        Callback = function(deger) print(deger) end })
    local sl = sec:Slider({ Name = "Hiz", Min = 16, Max = 200, Default = 48,
        Callback = function(deger) print(deger) end })
    sec:Button({ Name = "Calistir", Variant = "primary", Callback = function() end })

  Toggle: sw:Set(true), sw:Get()   |   Slider: sl:Set(120), sl:Get()
  Pencere: sag ustte - (kucult), □ (buyut), x (kapat). Ust seritten veya
  bos arka plandan tutup surukleyebilirsin. RightCtrl ac/kapa yapar.
=====================================================================
]]

local RZUI = {}
RZUI.__index = RZUI

local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local CoreGui = (gethui and gethui()) or game:GetService("CoreGui")

-- Renk paleti
local C = {
	text = Color3.fromRGB(248, 247, 253),
	sub = Color3.fromRGB(198, 194, 224),
	muted = Color3.fromRGB(150, 146, 180),
	white = Color3.fromRGB(255, 255, 255),
	red = Color3.fromRGB(255, 72, 84),
	green = Color3.fromRGB(48, 209, 88),
	blue = Color3.fromRGB(88, 120, 255),
	blueHi = Color3.fromRGB(120, 150, 255),
	glass = Color3.fromRGB(26, 22, 60),
	glassHi = Color3.fromRGB(48, 42, 98),
	track = Color3.fromRGB(70, 68, 96),
	panel = Color3.fromRGB(12, 10, 26),
}
local GLASS_T = 0.42       -- normal satir saydamligi
local GLASS_HI_T = 0.28    -- hover saydamligi

-- Kucuk yardimcilar
local function new(className, props, parent)
	local obj = Instance.new(className)
	for k, v in pairs(props or {}) do obj[k] = v end
	if parent then obj.Parent = parent end
	return obj
end

local function round(obj, radius)
	return new("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, obj)
end

local function stroke(obj, transparency, thickness)
	return new("UIStroke", { Color = C.white, Transparency = transparency or 0.86, Thickness = thickness or 1 }, obj)
end

local function tween(obj, seconds, props)
	TweenService:Create(obj, TweenInfo.new(seconds or 0.15), props):Play()
end

local function viewport()
	local cam = workspace.CurrentCamera
	return (cam and cam.ViewportSize) or Vector2.new(1280, 720)
end

-- Resim yukle: URL'den indirir, executor'un dosyasina yazar, asset id dondurur
local function loadImage(url, cache, targets)
	if type(url) ~= "string" or url == "" then return end
	task.spawn(function()
		local ok, asset = pcall(function()
			local getAsset = getcustomasset or getsynasset
			local writeFile = writefile or writefileasync
			if type(getAsset) ~= "function" or type(writeFile) ~= "function" then return nil end
			local exists = type(isfile) == "function" and isfile(cache) == true
			if not exists then
				local data = game:HttpGet(url)
				if type(data) ~= "string" or #data < 128 then return nil end
				writeFile(cache, data)
			end
			return getAsset(cache)
		end)
		if ok and type(asset) == "string" and asset ~= "" then
			for _, target in ipairs(targets) do
				if target and target.Parent then
					target.Image = asset
					target.Visible = true
				end
			end
		end
	end)
end

function RZUI:CreateWindow(cfg)
	cfg = cfg or {}
	local W = setmetatable({}, RZUI)
	W.Pages = {}
	W.Toasts = {}
	W.Connections = {}
	W.Visible = true
	W.Maximized = false
	W.MiniAllowed = true
	W.Title = cfg.Title or "RUZGARZORX"

	local keybind = cfg.Keybind or Enum.KeyCode.RightControl
	local normalSize = Vector2.new(940, 620)
	local curSize = normalSize
	local scaleObj
	local offX, offY = 0, 0
	local savedOff = nil

	local function keep(connection)
		table.insert(W.Connections, connection)
		return connection
	end

	-- ===================== Pencere iskeleti =====================
	local gui = new("ScreenGui", {
		Name = "RuzgarZorxHub", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, CoreGui)
	W.Gui = gui

	local main = new("Frame", {
		Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(curSize.X, curSize.Y), BackgroundColor3 = C.panel,
		BorderSizePixel = 0, ClipsDescendants = true,
	}, gui)
	W.Main = main
	round(main, 22)

	scaleObj = new("UIScale", { Scale = 1 }, main)
	W.ScaleObj = scaleObj

	-- ---- Konum / boyut / olcek ----
	local function currentScale()
		local s = tonumber(scaleObj.Scale) or 1
		if s < 0.05 then s = 0.05 end
		return s
	end

	local function applyPos()
		main.Position = UDim2.new(0.5, offX, 0.5, offY)
	end

	local function clampOff()
		local vp = viewport()
		local s = currentScale()
		local maxX = math.max(0, vp.X * 0.5 - curSize.X * s * 0.5 - 6) / s
		local maxY = math.max(0, vp.Y * 0.5 - curSize.Y * s * 0.5 - 6) / s
		offX = math.clamp(offX, -maxX, maxX)
		offY = math.clamp(offY, -maxY, maxY)
		applyPos()
	end

	local function refreshScale()
		local vp = viewport()
		local base = math.clamp(math.min(vp.X / (curSize.X + 50), vp.Y / (curSize.Y + 50)), 0.45, 1.05)
		local s = base * (tonumber(W.ScaleMul) or 1)
		s = math.min(s, vp.X / (curSize.X + 8), vp.Y / (curSize.Y + 8))
		scaleObj.Scale = s
		clampOff()
	end

	local function computeBig()
		local vp = viewport()
		return Vector2.new(math.min(vp.X - 60, 1400), math.min(vp.Y - 60, 800))
	end

	function W:Center()
		offX, offY = 0, 0
		applyPos()
	end

	function W:SetOffset(x, y)
		offX = tonumber(x) or 0
		offY = tonumber(y) or 0
		clampOff()
	end

	function W:GetOffset()
		return offX, offY
	end

	function W:SetScale(multiplier)
		self.ScaleMul = math.clamp(tonumber(multiplier) or 1, 0.6, 1.6)
		refreshScale()
	end

	refreshScale()

	-- ===================== Arka plan katmanlari =====================
	local artFallback = new("Frame", {
		Name = "ArtFallback", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(34, 27, 92),
		BorderSizePixel = 0, ZIndex = 1,
	}, main)
	round(artFallback, 22)
	new("UIGradient", {
		Rotation = 45,
		Color = ColorSequence.new(Color3.fromRGB(34, 27, 92), Color3.fromRGB(124, 108, 210)),
	}, artFallback)

	local artImage = new("ImageLabel", {
		Name = "ArtImage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		Image = "", ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 2,
	}, main)
	round(artImage, 22)

	local tint = new("Frame", {
		Name = "Tint", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(9, 7, 24),
		BackgroundTransparency = 0.86, BorderSizePixel = 0, ZIndex = 3,
	}, main)

	local sideShade = new("Frame", {
		Name = "SideShade", Size = UDim2.new(0, 330, 1, 0), BackgroundColor3 = Color3.fromRGB(9, 7, 26),
		BorderSizePixel = 0, ZIndex = 4,
	}, main)
	new("UIGradient", {
		Rotation = 0,
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.40),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}, sideShade)

	-- Bos arka plan: basili tutup surukleyince pencere tasinir
	local bgDrag = new("Frame", {
		Name = "BgDrag", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		Active = true, ZIndex = 5,
	}, main)

	-- ===================== Kenar cizgisi (en ustte) =====================
	local border = new("Frame", {
		Name = "Border", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		Active = false, ZIndex = 45,
	}, main)
	round(border, 22)
	stroke(border, 0.84, 1.3)

	-- ===================== Sol menu (sidebar) =====================
	local sidebar = new("Frame", {
		Name = "Sidebar", Size = UDim2.new(0, 250, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 12,
	}, main)
	W.Sidebar = sidebar

	-- Marka kutusu (kedi logo + baslik + rozet + alt baslik)
	local brand = new("Frame", { Name = "Brand", Size = UDim2.new(1, 0, 0, 70), BackgroundTransparency = 1 }, sidebar)
	local logoBox = new("Frame", {
		Position = UDim2.fromOffset(16, 18), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = C.blue,
		BorderSizePixel = 0, ClipsDescendants = true,
	}, brand)
	round(logoBox, 10)
	new("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBlack,
		Text = "R", TextSize = 18, TextColor3 = C.white, ZIndex = 1,
	}, logoBox)
	local logoImage = new("ImageLabel", {
		Name = "LogoImage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		Image = "", ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 2,
	}, logoBox)
	round(logoImage, 10)

	local titleLabel = new("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(58, 16), Size = UDim2.fromOffset(150, 18),
		Font = Enum.Font.GothamBlack, Text = W.Title, TextSize = 15, TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, brand)
	if cfg.Badge and cfg.Badge ~= "" then
		local badgeW = math.max(30, #tostring(cfg.Badge) * 7 + 14)
		local badge = new("Frame", {
			Position = UDim2.fromOffset(58 + math.min(#W.Title, 11) * 8 + 6, 18), Size = UDim2.fromOffset(badgeW, 16),
			BackgroundColor3 = C.blue, BorderSizePixel = 0,
		}, brand)
		round(badge, 8)
		new("TextLabel", {
			BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBold,
			Text = tostring(cfg.Badge), TextSize = 9, TextColor3 = C.white,
		}, badge)
	end
	new("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(58, 36), Size = UDim2.new(1, -64, 0, 14),
		Font = Enum.Font.Gotham, Text = cfg.Subtitle or "", TextSize = 10, TextColor3 = C.sub,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, brand)

	-- Menu listesi (sayfalar buraya eklenir)
	local navList = new("Frame", {
		Name = "Nav", Position = UDim2.fromOffset(12, 74), Size = UDim2.new(1, -24, 1, -160),
		BackgroundTransparency = 1, BorderSizePixel = 0,
	}, sidebar)
	new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, navList)

	new("TextLabel", {
		BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 18, 1, -16),
		Size = UDim2.new(1, -36, 0, 16), Font = Enum.Font.Gotham, Text = "RuzgarZorx Hub  ·  RightCtrl",
		TextSize = 9, TextColor3 = C.muted, TextXAlignment = Enum.TextXAlignment.Left,
	}, sidebar)

	-- ===================== Icerik alani =====================
	local content = new("Frame", {
		Name = "Content", Position = UDim2.fromOffset(258, 8), Size = UDim2.new(1, -266, 1, -16),
		BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 10,
	}, main)
	W.Content = content

	-- ===================== Pencere kontrolleri (sag ust, ayri butonlar) =====================
	-- Ust serit 40px yuksekliginde bos alandir; sayfa satirlari bu seridin ALTINDAN baslar.
	local controls = new("Frame", {
		Name = "Controls", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 8),
		Size = UDim2.fromOffset(126, 30), BackgroundTransparency = 1, ZIndex = 20,
	}, main)

	local function makeControl(glyph, xOffset, glyphSize, onClick, isClose)
		local btn = new("TextButton", {
			Position = UDim2.fromOffset(xOffset, 0), Size = UDim2.fromOffset(30, 30),
			BackgroundColor3 = isClose and C.red or C.white, BackgroundTransparency = isClose and 0.72 or 1,
			BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBold,
			Text = glyph, TextSize = glyphSize, TextColor3 = isClose and C.white or Color3.fromRGB(230, 226, 250),
			ZIndex = 21,
		}, controls)
		round(btn, 15)
		btn.MouseEnter:Connect(function()
			if isClose then
				tween(btn, 0.1, { BackgroundColor3 = C.red, BackgroundTransparency = 0.05, TextColor3 = C.white })
			else
				tween(btn, 0.1, { BackgroundColor3 = C.white, BackgroundTransparency = 0.84, TextColor3 = C.white })
			end
		end)
		btn.MouseLeave:Connect(function()
			tween(btn, 0.12, {
				BackgroundTransparency = isClose and 0.72 or 1,
				TextColor3 = isClose and C.white or Color3.fromRGB(230, 226, 250),
			})
		end)
		btn.MouseButton1Click:Connect(onClick)
		return btn
	end

	local minButton = makeControl("–", 2, 20, function() W:Minimize() end, false)
	local maxButton = makeControl("□", 48, 15, function() W:ToggleMaximize() end, false)
	makeControl("×", 96, 18, function() W:Close() end, true)

	-- ===================== Surukleme =====================
	-- Sadece ust serit (40px) + sol ust marka bolgesi surukler; satirlarin uzerinde degildir.
	local dragZone = new("TextButton", {
		Name = "DragZone", Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -150, 0, 46),
		BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Text = "", ZIndex = 16,
	}, main)

	do
		local dragging = false
		local startPos, startOffX, startOffY
		local function beginDrag(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				startPos = input.Position
				startOffX, startOffY = offX, offY
			end
		end
		dragZone.InputBegan:Connect(beginDrag)
		bgDrag.InputBegan:Connect(beginDrag)
		keep(UIS.InputChanged:Connect(function(input)
			if not dragging then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				local delta = input.Position - startPos
				local s = currentScale()
				offX = startOffX + delta.X / s
				offY = startOffY + delta.Y / s
				clampOff()
			end
		end))
		keep(UIS.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end))
	end

	-- ===================== Elemanlar (Toggle / Slider / Button / Label) =====================
	local function createLabel(holder, text, color, order)
		local label = new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 0), Size = UDim2.new(1, -8, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, Text = text or "", TextSize = 12,
			TextColor3 = color or C.sub, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = order or 0,
		}, holder)
		return { Label = label, Set = function(self, value) label.Text = tostring(value) end }
	end

	local function createButton(holder, options, sizeOverride)
		options = options or {}
		local variant = options.Variant or "secondary"
		local height = tonumber(options.Height) or 42
		local text = options.Name or options.Text or "Buton"
		if options.Icon and options.Icon ~= "" then text = tostring(options.Icon) .. "  " .. tostring(text) end

		local btn = new("TextButton", {
			Size = sizeOverride or UDim2.new(1, 0, 0, height), BackgroundColor3 = C.glass,
			BackgroundTransparency = GLASS_T, BorderSizePixel = 0, AutoButtonColor = false,
			Font = Enum.Font.GothamSemibold, Text = text, TextSize = tonumber(options.TextSize) or 13,
			TextColor3 = C.text, LayoutOrder = options.Order or 0,
		}, holder)
		round(btn, math.clamp(math.floor(height * 0.36), 8, 18))

		local base, hover, textColor, baseT, hoverT = C.glass, C.glassHi, C.text, GLASS_T, GLASS_HI_T
		if variant == "primary" or variant == "accent" then
			base, hover, textColor, baseT, hoverT = C.blue, C.blueHi, C.white, 0, 0
		elseif variant == "danger" then
			base, hover, textColor, baseT, hoverT = Color3.fromRGB(96, 30, 54), Color3.fromRGB(146, 40, 62), Color3.fromRGB(255, 158, 166), 0.22, 0.12
		elseif variant == "green" then
			base, hover, textColor, baseT, hoverT = C.green, Color3.fromRGB(64, 222, 104), C.white, 0, 0
		end
		btn.BackgroundColor3, btn.BackgroundTransparency, btn.TextColor3 = base, baseT, textColor
		stroke(btn, 0.88, 1)

		btn.MouseEnter:Connect(function() tween(btn, 0.12, { BackgroundColor3 = hover, BackgroundTransparency = hoverT }) end)
		btn.MouseLeave:Connect(function() tween(btn, 0.12, { BackgroundColor3 = base, BackgroundTransparency = baseT }) end)
		btn.MouseButton1Click:Connect(function()
			if options.Callback then pcall(options.Callback) end
		end)
		return btn
	end

	local function createToggle(holder, options)
		options = options or {}
		local state = options.Default == true
		local description = options.Description and options.Description ~= "" and options.Description or nil

		local row = new("TextButton", {
			Size = UDim2.new(1, 0, 0, description and 58 or 48), BackgroundColor3 = C.glass,
			BackgroundTransparency = GLASS_T, BorderSizePixel = 0, AutoButtonColor = false, Text = "",
			LayoutOrder = options.Order or 0,
		}, holder)
		round(row, 14)
		stroke(row, 0.88, 1)

		new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(16, description and 9 or 0),
			Size = UDim2.new(1, -86, 0, description and 20 or 48), Font = Enum.Font.GothamMedium,
			Text = options.Name or "Toggle", TextSize = 13, TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = description and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		if description then
			new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 31), Size = UDim2.new(1, -86, 0, 16),
				Font = Enum.Font.Gotham, Text = description, TextSize = 11, TextColor3 = C.sub,
				TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
			}, row)
		end

		local track = new("Frame", {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(46, 26),
			BackgroundColor3 = state and C.green or C.track, BorderSizePixel = 0,
		}, row)
		round(track, 13)
		local knob = new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, state and 23 or 3, 0.5, 0),
			Size = UDim2.fromOffset(20, 20), BackgroundColor3 = C.white, BorderSizePixel = 0,
		}, track)
		round(knob, 10)

		local function render(animate)
			local knobPos = UDim2.new(0, state and 23 or 3, 0.5, 0)
			if animate then
				tween(knob, 0.18, { Position = knobPos })
				tween(track, 0.16, { BackgroundColor3 = state and C.green or C.track })
			else
				knob.Position = knobPos
				track.BackgroundColor3 = state and C.green or C.track
			end
		end
		render(false)

		row.MouseEnter:Connect(function() tween(row, 0.12, { BackgroundColor3 = C.glassHi, BackgroundTransparency = GLASS_HI_T }) end)
		row.MouseLeave:Connect(function() tween(row, 0.12, { BackgroundColor3 = C.glass, BackgroundTransparency = GLASS_T }) end)
		row.MouseButton1Click:Connect(function()
			state = not state
			render(true)
			if options.Callback then pcall(options.Callback, state) end
		end)

		local control = { Row = row }
		function control:Set(value, silent)
			state = value and true or false
			render(true)
			if not silent and options.Callback then pcall(options.Callback, state) end
		end
		function control:Get()
			return state
		end
		return control
	end

	local function createSlider(holder, options)
		options = options or {}
		local minValue = tonumber(options.Min or options.Minimum) or 0
		local maxValue = tonumber(options.Max or options.Maximum) or 100
		if maxValue <= minValue then maxValue = minValue + 1 end
		local precision = tonumber(options.Precision) or 0
		local value = math.clamp(tonumber(options.Default) or minValue, minValue, maxValue)

		local function formatValue(v)
			if precision <= 0 then return tostring(math.floor(v + 0.5)) end
			return string.format("%." .. tostring(precision) .. "f", v)
		end

		local row = new("Frame", {
			Size = UDim2.new(1, 0, 0, 76), BackgroundTransparency = 1, BorderSizePixel = 0,
			LayoutOrder = options.Order or 0,
		}, holder)

		new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 0), Size = UDim2.new(1, -90, 0, 18),
			Font = Enum.Font.GothamSemibold, Text = options.Name or "Slider", TextSize = 14,
			TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, row)
		local valueLabel = new("TextLabel", {
			BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 0),
			Size = UDim2.fromOffset(80, 18), Font = Enum.Font.GothamBold, Text = formatValue(value),
			TextSize = 14, TextColor3 = C.blueHi, TextXAlignment = Enum.TextXAlignment.Right,
		}, row)

		local card = new("Frame", {
			Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = C.glass,
			BackgroundTransparency = GLASS_T, BorderSizePixel = 0,
		}, row)
		round(card, 14)
		stroke(card, 0.88, 1)

		local leftPad, rightPad = 20, 20
		if options.Icon and options.Icon ~= "" then
			new("TextLabel", {
				BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 17, 0.5, 0),
				Size = UDim2.fromOffset(24, 24), Font = Enum.Font.GothamBold, Text = tostring(options.Icon),
				TextSize = 15, TextColor3 = C.sub,
			}, card)
			leftPad = 48
		end

		local track = new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, leftPad, 0.5, 0),
			Size = UDim2.new(1, -(leftPad + rightPad), 0, 4), BackgroundColor3 = C.track, BorderSizePixel = 0,
		}, card)
		round(track, 2)
		local fill = new("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.blue, BorderSizePixel = 0 }, track)
		round(fill, 2)
		local knob = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(20, 14),
			BackgroundColor3 = C.white, BorderSizePixel = 0,
		}, track)
		round(knob, 7)

		-- Seffaf tiklama alani (card'in tamami)
		local hit = new("TextButton", {
			Name = "SliderHit", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "",
			AutoButtonColor = false,
		}, card)

		local function apply()
			local fraction = (value - minValue) / (maxValue - minValue)
			fill.Size = UDim2.new(fraction, 0, 1, 0)
			knob.Position = UDim2.new(fraction, 0, 0.5, 0)
			valueLabel.Text = formatValue(value)
		end
		apply()

		local dragging = false
		local function setFromX(x)
			local width = math.max(track.AbsoluteSize.X, 1)
			local fraction = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
			local step = 10 ^ precision
			local newValue = math.floor((minValue + (maxValue - minValue) * fraction) * step + 0.5) / step
			newValue = math.clamp(newValue, minValue, maxValue)
			if newValue ~= value then
				value = newValue
				apply()
				if options.Callback then pcall(options.Callback, value) end
			end
		end
		hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				setFromX(input.Position.X)
			end
		end)
		keep(UIS.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				setFromX(input.Position.X)
			end
		end))
		keep(UIS.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end))
		card.MouseEnter:Connect(function() tween(card, 0.12, { BackgroundColor3 = C.glassHi, BackgroundTransparency = GLASS_HI_T }) end)
		card.MouseLeave:Connect(function() tween(card, 0.12, { BackgroundColor3 = C.glass, BackgroundTransparency = GLASS_T }) end)

		local control = { Row = row }
		function control:Set(v, silent)
			v = tonumber(v)
			if v == nil then return end
			value = math.clamp(v, minValue, maxValue)
			apply()
			if not silent and options.Callback then pcall(options.Callback, value) end
		end
		function control:Get()
			return value
		end
		return control
	end

	-- ===================== Sayfa sistemi =====================
	local PageMeta = {}
	PageMeta.__index = PageMeta

	-- Bolum (section) olusturur; altina Toggle/Slider/Button/Label eklenir
	local function createSection(page, title, subtitle, opts)
		opts = opts or {}
		local card = new("Frame", {
			Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
			BorderSizePixel = 0, LayoutOrder = page._order,
		}, page.Frame)
		page._order = page._order + 1
		new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, card)

		local header = new("Frame", {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 0,
		}, card)
		new("TextLabel", {
			BackgroundTransparency = 1, Size = UDim2.new(1, -110, 0, 21), Font = Enum.Font.GothamBold,
			Text = title or "Bolum", TextSize = 17, TextColor3 = C.text,
			TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1,
		}, header)
		if subtitle and subtitle ~= "" then
			new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 23), Size = UDim2.new(1, -110, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y, Font = Enum.Font.Gotham, Text = subtitle, TextSize = 12,
				TextColor3 = C.sub, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2,
			}, header)
		end
		if opts.Badge then
			local badgeText = tostring(opts.Badge.Text or "")
			local badgeW = 34 + #badgeText * 7
			local badge = new("Frame", {
				AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 2), Size = UDim2.fromOffset(badgeW, 26),
				BackgroundColor3 = C.glass, BackgroundTransparency = 0.3, BorderSizePixel = 0,
			}, header)
			round(badge, 13)
			stroke(badge, 0.88, 1)
			local dot = new("Frame", {
				Position = UDim2.fromOffset(10, 9), Size = UDim2.fromOffset(8, 8),
				BackgroundColor3 = opts.Badge.Color or C.green, BorderSizePixel = 0,
			}, badge)
			round(dot, 4)
			new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -30, 1, 0),
				Font = Enum.Font.GothamBold, Text = badgeText, TextSize = 10, TextColor3 = C.text,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, badge)
		end

		local section = { Frame = card, _index = 0 }
		local function nextOrder()
			section._index = section._index + 1
			return section._index
		end

		function section:Toggle(options)
			options = options or {}
			options.Order = nextOrder()
			return createToggle(card, options)
		end

		function section:Slider(options)
			options = options or {}
			options.Order = nextOrder()
			return createSlider(card, options)
		end

		function section:Button(options)
			options = options or {}
			options.Order = nextOrder()
			return createButton(card, options)
		end

		function section:ButtonRow(list)
			list = list or {}
			local count = #list
			if count == 0 then return end
			local height = tonumber(list[1].Height) or 42
			local gap = 10
			local holder = new("Frame", {
				Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1, BorderSizePixel = 0,
				LayoutOrder = nextOrder(),
			}, card)
			for i, options in ipairs(list) do
				local btn = createButton(holder, options, UDim2.new(1 / count, -((count - 1) * gap) / count, 0, height))
				btn.Position = UDim2.new((i - 1) / count, (i - 1) * gap / count, 0, 0)
			end
		end

		function section:Label(text, color)
			return createLabel(card, text, color, nextOrder())
		end

		function section:Note(text)
			return createLabel(card, text, C.muted, nextOrder())
		end

		function section:Divider()
			return new("Frame", {
				Size = UDim2.new(1, -8, 0, 1), BackgroundColor3 = C.white, BackgroundTransparency = 0.92,
				BorderSizePixel = 0, LayoutOrder = nextOrder(),
			}, card)
		end

		function section:LegendRow(name, color, right)
			local row = new("Frame", {
				Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = C.glass, BackgroundTransparency = GLASS_T,
				BorderSizePixel = 0, LayoutOrder = nextOrder(),
			}, card)
			round(row, 12)
			stroke(row, 0.88, 1)
			local dot = new("Frame", {
				AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(10, 10),
				BackgroundColor3 = color or C.white, BorderSizePixel = 0,
			}, row)
			round(dot, 5)
			new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(34, 0), Size = UDim2.new(1, -120, 1, 0),
				Font = Enum.Font.GothamSemibold, Text = name or "", TextSize = 12, TextColor3 = C.text,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, row)
			new("TextLabel", {
				BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(100, 16), Font = Enum.Font.Gotham, Text = right or "",
				TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right,
			}, row)
			return row
		end

		function section:InfoRow(name, value)
			local row = new("Frame", {
				Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, BorderSizePixel = 0,
				LayoutOrder = nextOrder(),
			}, card)
			new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 0), Size = UDim2.new(0.5, 0, 1, 0),
				Font = Enum.Font.Gotham, Text = name or "", TextSize = 12, TextColor3 = C.sub,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, row)
			local valueLabel = new("TextLabel", {
				BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 0),
				Size = UDim2.new(0.5, 0, 1, 0), Font = Enum.Font.GothamSemibold, Text = tostring(value or ""),
				TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}, row)
			return { Set = function(self, v) valueLabel.Text = tostring(v) end, Value = valueLabel }
		end

		function section:Stats(items)
			local rows = {}
			for _, item in ipairs(items or {}) do
				rows[item.Key] = section:InfoRow(item.Name, item.Value)
			end
			return {
				Set = function(self, key, value)
					local row = rows[key]
					if row then row:Set(value) end
				end,
			}
		end

		return section
	end

	function W:Page(name, icon)
		local index = #self.Pages + 1
		local button = new("TextButton", {
			Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.white, BackgroundTransparency = 1,
			BorderSizePixel = 0, AutoButtonColor = false, Text = "", LayoutOrder = index,
		}, navList)
		round(button, 12)

		local iconLabel = new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(24, 42),
			Font = Enum.Font.GothamBold, Text = icon or "•", TextSize = 15, TextColor3 = C.sub,
		}, button)
		local nameLabel = new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -50, 1, 0),
			Font = Enum.Font.GothamSemibold, Text = name, TextSize = 14, TextColor3 = C.sub,
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, button)

		-- Sayfalar ust seridin ALTINDAN baslar (y = 40): kontrol butonlariyla cakismaz
		local pageFrame = new("ScrollingFrame", {
			Name = "Page_" .. tostring(name), Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40),
			BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = C.white,
			ScrollBarImageTransparency = 0.74, ScrollingDirection = Enum.ScrollingDirection.Y,
			Visible = false, ClipsDescendants = true,
		}, content)
		new("UIListLayout", { Padding = UDim.new(0, 22), SortOrder = Enum.SortOrder.LayoutOrder }, pageFrame)
		new("UIPadding", {
			PaddingLeft = UDim.new(0, 56), PaddingRight = UDim.new(0, 24),
			PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 24),
		}, pageFrame)

		local page = setmetatable({
			Name = name, Window = self, Frame = pageFrame, Button = button,
			Icon = iconLabel, Label = nameLabel, _order = 1, Active = false,
		}, PageMeta)
		self.Pages[index] = page

		button.MouseButton1Click:Connect(function() self:SelectPage(index) end)
		button.MouseEnter:Connect(function()
			if not page.Active then tween(button, 0.12, { BackgroundTransparency = 0.92 }) end
		end)
		button.MouseLeave:Connect(function()
			if not page.Active then tween(button, 0.12, { BackgroundTransparency = 1 }) end
		end)
		-- Ilk sayfa otomatik secilir
		if index == 1 then self:SelectPage(1) end
		return page
	end

	function W:SelectPage(index)
		if type(index) == "table" then
			for i, page in ipairs(self.Pages) do
				if page == index then index = i break end
			end
		end
		for i, page in ipairs(self.Pages) do
			local isActive = (i == index)
			page.Active = isActive
			page.Frame.Visible = isActive
			tween(page.Button, 0.14, { BackgroundTransparency = isActive and 0.86 or 1 })
			tween(page.Label, 0.14, { TextColor3 = isActive and C.white or C.sub })
			tween(page.Icon, 0.14, { TextColor3 = isActive and C.white or C.sub })
		end
		self.CurrentPage = index
		if self.OnPage then pcall(self.OnPage, index) end
	end

	function PageMeta:Section(title, subtitle, options)
		return createSection(self, title, subtitle, options)
	end

	-- ===================== Kucultunce cikan kucuk pill =====================
	local mini = new("Frame", {
		Name = "Mini", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 20, 1, -20),
		Size = UDim2.fromOffset(176, 40), BackgroundColor3 = C.panel, BorderSizePixel = 0, Visible = false, ZIndex = 30,
	}, gui)
	W.Mini = mini
	round(mini, 20)
	stroke(mini, 0.86, 1)

	local miniLogo = new("Frame", {
		Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = C.blue,
		BorderSizePixel = 0, ClipsDescendants = true,
	}, mini)
	round(miniLogo, 8)
	new("TextLabel", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Font = Enum.Font.GothamBlack,
		Text = "R", TextSize = 13, TextColor3 = C.white, ZIndex = 1,
	}, miniLogo)
	local miniLogoImage = new("ImageLabel", {
		Name = "MiniLogoImage", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
		Image = "", ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 2,
	}, miniLogo)
	round(miniLogoImage, 8)
	new("TextLabel", {
		BackgroundTransparency = 1, Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -46, 1, 0),
		Font = Enum.Font.GothamBold, Text = W.Title, TextSize = 12, TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, mini)
	local miniClick = new("TextButton", {
		BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "", AutoButtonColor = false, ZIndex = 3,
	}, mini)
	miniClick.MouseButton1Click:Connect(function() W:Open() end)

	-- Resimleri yukle (art + logo). Hata olursa renkli yedekler kalir.
	loadImage(cfg.Art, cfg.ArtCache or "ruzgarzorx_bg.jpg", { artImage })
	loadImage(cfg.Logo, cfg.LogoCache or "ruzgarzorx_cat.jpg", { logoImage, miniLogoImage })

	-- ===================== Bildirimler (toast) =====================
	local toastHolder = new("Frame", {
		Name = "Toasts", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.fromOffset(300, 10), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 60,
	}, gui)
	new("UIListLayout", {
		Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Bottom,
	}, toastHolder)

	function W:Notify(info)
		info = info or {}
		local lifetime = tonumber(info.Lifetime) or 3
		local description = info.Description and tostring(info.Description) or ""
		local height = description ~= "" and 52 or 38

		local toast = new("Frame", {
			Name = "Toast", Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = C.panel,
			BackgroundTransparency = 0.06, BorderSizePixel = 0, LayoutOrder = #self.Toasts + 1,
		}, toastHolder)
		round(toast, 12)
		stroke(toast, 0.82, 1)
		new("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -24, 0, 16),
			Font = Enum.Font.GothamBold, Text = tostring(info.Title or "Bilgi"), TextSize = 13,
			TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
		}, toast)
		if description ~= "" then
			new("TextLabel", {
				BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 25), Size = UDim2.new(1, -24, 0, 15),
				Font = Enum.Font.Gotham, Text = description, TextSize = 11, TextColor3 = C.sub,
				TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
			}, toast)
		end
		table.insert(self.Toasts, toast)

		if lifetime > 0 then
			task.delay(lifetime, function()
				if not toast.Parent then return end
				tween(toast, 0.25, { BackgroundTransparency = 1 })
				task.wait(0.28)
				if toast.Parent then toast:Destroy() end
			end)
		end
		return toast
	end

	-- ===================== Gorunurluk ve pencere dugmeleri =====================
	function W:ApplyVisibility()
		local visible = self.Visible
		if visible then clampOff() end
		main.Visible = visible
		mini.Visible = (not visible) and self.MiniAllowed == true
		if self.OnVisibility then pcall(self.OnVisibility, visible) end
	end

	function W:Open()
		self.Visible = true
		self:ApplyVisibility()
	end

	function W:Minimize()
		self.Visible = false
		self:ApplyVisibility()
	end

	function W:Close()
		self:Destroy()
	end

	function W:SetVisible(value)
		if value then self:Open() else self:Minimize() end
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
			if savedOff then
				offX, offY = savedOff.x, savedOff.y
			else
				offX, offY = 0, 0
			end
		end
		maxButton.Text = self.Maximized and "▣" or "□"
		refreshScale()
		tween(main, 0.22, { Size = UDim2.fromOffset(curSize.X, curSize.Y) })
	end

	function W:Destroy()
		for _, connection in ipairs(self.Connections) do pcall(function() connection:Disconnect() end) end
		self.Connections = {}
		for _, toast in ipairs(self.Toasts) do
			if toast.Parent then pcall(function() toast:Destroy() end) end
		end
		self.Toasts = {}
		if self.Gui then pcall(function() self.Gui:Destroy() end) end
		self.Gui = nil
	end

	-- RightCtrl: pencereyi ac / kucult
	keep(UIS.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if input.KeyCode == keybind then
			if W.Visible then W:Minimize() else W:Open() end
		end
	end))

	return W
end

return RZUI
