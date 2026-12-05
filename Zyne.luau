-- Zynz Enhanced v18 - responsive square minimize chip
-- Zynz.lua - advanced responsive Roblox UI library
-- Features: window controls, tabs, keybinds, multi-select dropdowns, notifications, color tools, and static source scanning
-- Client-side use: local Zynz = loadstring(...)() or require(ModuleScript)
-- API: local Window = Zynz:CreateWindow({Name="Zynz"}); local MainTab = Window:CreateTab({Name="Main"})
-- Built-in themes are bundled in this single file.

local Zynz = {}
Zynz.__index = Zynz

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

-- MainTabTheme presets:
--   "Modern"   = icy cyan/white accent with a resize-aware soft outer aura
--   "Script" = emerald forest / cyber theme based on the supplied HTML
--   "Orbit" = deep-space theme with planets, stars, nebula, and click-position shockwaves
--   "Clock" = antique gold clockwork scene with Roman numerals and a Heavy Bell of Doom
local PALETTES = {
    Default = {
        Window = Color3.fromRGB(0, 0, 0), Tab = Color3.fromRGB(8, 8, 8),
        TabSelected = Color3.fromRGB(32, 32, 32), Component = Color3.fromRGB(7, 7, 7),
        ComponentHover = Color3.fromRGB(20, 20, 20), Control = Color3.fromRGB(3, 3, 3),
        Popup = Color3.fromRGB(5, 5, 5), Line = Color3.fromRGB(125, 125, 125),
        Text = Color3.fromRGB(245, 245, 245), Muted = Color3.fromRGB(155, 155, 155),
        Accent = Color3.fromRGB(235, 235, 235), Aura = Color3.fromRGB(255, 255, 255),
    },
    Modern = {
        -- CyanSpace: deep midnight surfaces with bright cyan glass-like accents.
        Window = Color3.fromRGB(5, 11, 22), Tab = Color3.fromRGB(9, 23, 39),
        TabSelected = Color3.fromRGB(0, 105, 132), Component = Color3.fromRGB(12, 31, 49),
        ComponentHover = Color3.fromRGB(17, 48, 68), Control = Color3.fromRGB(7, 24, 40),
        Popup = Color3.fromRGB(6, 19, 34), Line = Color3.fromRGB(0, 190, 224),
        Text = Color3.fromRGB(232, 249, 255), Muted = Color3.fromRGB(132, 178, 198),
        Accent = Color3.fromRGB(0, 225, 255), Aura = Color3.fromRGB(0, 190, 255),
    },
    -- Script Fault: colors sampled from the supplied HTML theme.
    ["Script"] = {
        Window = Color3.fromRGB(1, 16, 10), Tab = Color3.fromRGB(3, 37, 23),
        TabSelected = Color3.fromRGB(10, 92, 51), Component = Color3.fromRGB(5, 43, 27),
        ComponentHover = Color3.fromRGB(8, 61, 37), Control = Color3.fromRGB(3, 34, 21),
        Popup = Color3.fromRGB(3, 37, 23), Line = Color3.fromRGB(28, 112, 69),
        Text = Color3.fromRGB(229, 245, 236), Muted = Color3.fromRGB(134, 179, 154),
        Accent = Color3.fromRGB(34, 197, 94), Aura = Color3.fromRGB(74, 222, 128),
    },
    -- Orbit: deep-space palette based on the supplied Orbital HTML reference.
    Orbit = {
        Window = Color3.fromRGB(5, 5, 8), Tab = Color3.fromRGB(12, 12, 20),
        TabSelected = Color3.fromRGB(74, 63, 105), Component = Color3.fromRGB(15, 15, 24),
        ComponentHover = Color3.fromRGB(25, 23, 38), Control = Color3.fromRGB(8, 8, 14),
        Popup = Color3.fromRGB(10, 10, 17), Line = Color3.fromRGB(105, 91, 139),
        Text = Color3.fromRGB(240, 235, 225), Muted = Color3.fromRGB(157, 150, 169),
        Accent = Color3.fromRGB(220, 190, 255), Aura = Color3.fromRGB(255, 190, 135),
    },
    Clock = {
        Window = Color3.fromRGB(13, 9, 3), Tab = Color3.fromRGB(31, 22, 8),
        TabSelected = Color3.fromRGB(132, 91, 19), Component = Color3.fromRGB(34, 24, 9),
        ComponentHover = Color3.fromRGB(52, 38, 15), Control = Color3.fromRGB(19, 14, 6),
        Popup = Color3.fromRGB(23, 17, 7), Line = Color3.fromRGB(201, 150, 31),
        Text = Color3.fromRGB(255, 233, 168), Muted = Color3.fromRGB(183, 151, 87),
        Accent = Color3.fromRGB(255, 215, 106), Aura = Color3.fromRGB(255, 190, 60),
    },
}
local COLORS = table.clone(PALETTES.Default)
local ACTIVE_THEME = "Default"
local THEME_DECORATORS = {}



-- Orbit: a native Roblox-UI adaptation of the supplied Orbital HTML scene.
-- Roblox does not expose an HTML Canvas in Luau, so the same visual language is
-- recreated with lightweight Frames, UIStrokes, and one RenderStepped animator.
THEME_DECORATORS.Orbit = function(root, colors)
    local scene = Instance.new("Frame")
    scene.Name = "OrbitSolarSystemScene"
    scene.BackgroundColor3 = Color3.fromRGB(5, 5, 8)
    scene.BackgroundTransparency = 0
    scene.BorderSizePixel = 0
    scene.Size = UDim2.fromScale(1, 1)
    scene.Position = UDim2.fromScale(0, 0)
    scene.ZIndex = 1
    scene.ClipsDescendants = true
    scene.Parent = root
    Instance.new("UICorner", scene).CornerRadius = UDim.new(0, 15)

    local function circle(parent, name, size, position, color, transparency, z)
        local obj = Instance.new("Frame")
        obj.Name = name
        obj.AnchorPoint = Vector2.new(0.5, 0.5)
        obj.Size = size
        obj.Position = position
        obj.BackgroundColor3 = color
        obj.BackgroundTransparency = transparency or 0
        obj.BorderSizePixel = 0
        obj.ZIndex = z or 1
        obj.Parent = parent
        Instance.new("UICorner", obj).CornerRadius = UDim.new(1, 0)
        return obj
    end

    -- Two restrained nebula clouds, echoing the purple/red radial gradients.
    local nebulaA = circle(scene, "VioletNebula", UDim2.new(0.95, 0, 0.95, 0), UDim2.new(0.28, 0, 0.36, 0), Color3.fromRGB(70, 40, 120), 0.91, 1)
    local nebulaB = circle(scene, "RoseNebula", UDim2.new(0.82, 0, 0.82, 0), UDim2.new(0.78, 0, 0.72, 0), Color3.fromRGB(120, 40, 60), 0.93, 1)

    local stars = {}
    local mobileDevice = UserInputService.TouchEnabled
    local starCount = math.clamp(math.floor((root.AbsoluteSize.X * root.AbsoluteSize.Y) / 2600), mobileDevice and 22 or 28, mobileDevice and 58 or 100)
    for i = 1, starCount do
        local star = circle(scene, "OrbitStar" .. i,
            UDim2.fromOffset(math.random(1, 3), math.random(1, 3)),
            UDim2.fromScale(math.random(), math.random()),
            Color3.fromRGB(245, 245, 255), 0.2 + math.random() * 0.55, 2)
        table.insert(stars, {Object=star, Phase=math.random() * math.pi * 2, Speed=0.45 + math.random() * 1.2, Depth=0.2 + math.random() * 0.8})
    end

    local center = circle(scene, "SolarGlow", UDim2.fromOffset(74, 74), UDim2.fromScale(0.5, 0.5), Color3.fromRGB(255, 145, 75), 0.91, 2)
    local sunAura = circle(scene, "SunAura", UDim2.fromOffset(42, 42), UDim2.fromScale(0.5, 0.5), Color3.fromRGB(255, 190, 125), 0.78, 2)
    local sun = circle(scene, "SunCore", UDim2.fromOffset(19, 19), UDim2.fromScale(0.5, 0.5), Color3.fromRGB(255, 218, 165), 0, 3)
    local sunStroke = Instance.new("UIStroke")
    sunStroke.Color = Color3.fromRGB(255, 155, 95)
    sunStroke.Thickness = 1.2
    sunStroke.Transparency = 0.18
    sunStroke.Parent = sun

    local configs = {
        {Radius=0.105, Size=3, Color=Color3.fromRGB(255,216,160), Speed=0.78, Phase=0.0},
        {Radius=0.155, Size=4, Color=Color3.fromRGB(160,212,255), Speed=0.57, Phase=1.2, Moon=true},
        {Radius=0.205, Size=5, Color=Color3.fromRGB(255,159,133), Speed=0.42, Phase=2.5},
        {Radius=0.265, Size=3, Color=Color3.fromRGB(200,168,255), Speed=0.31, Phase=3.8, Moon=true},
        {Radius=0.325, Size=6, Color=Color3.fromRGB(127,212,192), Speed=0.23, Phase=5.1},
        {Radius=0.385, Size=2, Color=Color3.fromRGB(255,192,224), Speed=0.17, Phase=0.7},
    }
    local planets = {}
    for i, config in ipairs(configs) do
        local orbit = Instance.new("Frame")
        orbit.Name = "PlanetOrbit" .. i
        orbit.AnchorPoint = Vector2.new(0.5, 0.5)
        orbit.Position = UDim2.fromScale(0.5, 0.5)
        orbit.Size = UDim2.fromScale(config.Radius * 2, config.Radius * 2)
        orbit.BackgroundTransparency = 1
        orbit.BorderSizePixel = 0
        orbit.ZIndex = 1
        orbit.Parent = scene
        Instance.new("UICorner", orbit).CornerRadius = UDim.new(1, 0)
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(190, 175, 225)
        stroke.Thickness = 1
        stroke.Transparency = 0.91
        stroke.Parent = orbit

        local planet = circle(scene, "OrbitPlanet" .. i, UDim2.fromOffset(config.Size * 2, config.Size * 2), UDim2.fromScale(0.5, 0.5), config.Color, 0, 4)
        local glow = circle(scene, "PlanetAura" .. i, UDim2.fromOffset(config.Size * 7, config.Size * 7), UDim2.fromScale(0.5, 0.5), config.Color, 0.82, 3)
        local moon
        if config.Moon then moon = circle(scene, "PlanetMoon" .. i, UDim2.fromOffset(3,3), UDim2.fromScale(0.5,0.5), Color3.fromRGB(232,232,240), 0, 4) end
        planets[i] = {Config=config, Planet=planet, Glow=glow, Moon=moon, Angle=config.Phase}
    end

    -- A sparse asteroid belt, deliberately capped for mobile performance.
    local asteroids = {}
    for i = 1, math.clamp(math.floor(starCount * 0.32), 8, mobileDevice and 16 or 28) do
        local dot = circle(scene, "Asteroid" .. i, UDim2.fromOffset(1,1), UDim2.fromScale(0.5,0.5), Color3.fromRGB(200,180,140), 0.35, 3)
        table.insert(asteroids, {Object=dot, Angle=math.random() * math.pi * 2, Speed=(0.10 + math.random() * 0.12) * (math.random() < 0.3 and -1 or 1), Radius=0.235 + math.random() * 0.018})
    end

    local pointer = Vector2.new(0, 0)
    local targetPointer = Vector2.new(0, 0)
    local inputConnection = UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local size = scene.AbsoluteSize
            if size.X > 0 and size.Y > 0 then
                targetPointer = Vector2.new(math.clamp((input.Position.X / size.X) - 0.5, -0.5, 0.5), math.clamp((input.Position.Y / size.Y) - 0.5, -0.5, 0.5))
            end
        end
    end)

    local elapsed = 0
    local renderConnection
    renderConnection = RunService.RenderStepped:Connect(function(dt)
        if not scene.Parent then return end
        dt = math.min(dt, 0.05)
        elapsed = elapsed + dt
        pointer = pointer:Lerp(targetPointer, 0.055)
        local size = scene.AbsoluteSize
        local minSide = math.min(size.X, size.Y)
        local shift = Vector2.new(pointer.X * 10, pointer.Y * 10)
        for _, starData in ipairs(stars) do
            starData.Phase = starData.Phase + dt * starData.Speed
            local twinkle = 0.38 + (math.sin(starData.Phase) * 0.5 + 0.5) * 0.52
            starData.Object.BackgroundTransparency = 1 - twinkle
            starData.Object.Position = UDim2.new(starData.Object.Position.X.Scale, shift.X * starData.Depth, starData.Object.Position.Y.Scale, shift.Y * starData.Depth)
        end
        local pulse = 1 + math.sin(elapsed * 1.15) * 0.055
        sun.Size = UDim2.fromOffset(19 * pulse, 19 * pulse)
        sunAura.Size = UDim2.fromOffset(42 * pulse, 42 * pulse)
        center.Size = UDim2.fromOffset(74 * pulse, 74 * pulse)
        for _, data in ipairs(planets) do
            local c = data.Config
            data.Angle = data.Angle + c.Speed * dt
            local radius = minSide * c.Radius
            local x = size.X * 0.5 + math.cos(data.Angle) * radius + shift.X
            local y = size.Y * 0.5 + math.sin(data.Angle) * radius * 0.72 + shift.Y
            data.Planet.Position = UDim2.fromOffset(x, y)
            data.Glow.Position = UDim2.fromOffset(x, y)
            if data.Moon then
                local moonAngle = elapsed * 2.1 + data.Angle
                data.Moon.Position = UDim2.fromOffset(x + math.cos(moonAngle) * (c.Size * 3), y + math.sin(moonAngle) * (c.Size * 3))
            end
        end
        for _, data in ipairs(asteroids) do
            data.Angle = data.Angle + data.Speed * dt
            local radius = minSide * data.Radius
            data.Object.Position = UDim2.fromOffset(size.X * 0.5 + math.cos(data.Angle) * radius + shift.X, size.Y * 0.5 + math.sin(data.Angle) * radius * 0.72 + shift.Y)
        end
    end)

    -- Keep the entire Orbit scene strictly decorative: it must never sit
    -- above controls or capture mouse/touch input. All scene visuals share
    -- the lowest GUI layer; the window UI is created afterward on top.
    scene.Active = false
    scene.Selectable = false
    scene.ZIndex = 1
    for _, descendant in ipairs(scene:GetDescendants()) do
        if descendant:IsA("GuiObject") then
            descendant.ZIndex = 1
            descendant.Active = false
            descendant.Selectable = false
        end
    end

    scene.Destroying:Connect(function()
        if renderConnection then renderConnection:Disconnect() end
        if inputConnection then inputConnection:Disconnect() end
    end)
    return scene
end

-- Clockwork: an animated antique clock scene, kept behind the interactive UI.
-- The clock is intentionally a watermark/background so it never blocks tabs or controls.
THEME_DECORATORS.Clock = function(root, colors)
    local gold = Color3.fromRGB(201, 150, 31)
    local paleGold = Color3.fromRGB(255, 233, 168)
    local dark = Color3.fromRGB(11, 8, 4)
    local scene = Instance.new("Frame")
    scene.Name = "ClockworkBackground"
    scene.Size = UDim2.fromScale(1, 1)
    scene.Position = UDim2.fromScale(0, 0)
    scene.BackgroundColor3 = dark
    scene.BorderSizePixel = 0
    scene.ClipsDescendants = true
    scene.ZIndex = 1
    scene.Parent = root
    Instance.new("UICorner", scene).CornerRadius = UDim.new(0, 15)
    local bgGradient = Instance.new("UIGradient")
    bgGradient.Rotation = 35
    bgGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 23, 8)),
        ColorSequenceKeypoint.new(0.52, Color3.fromRGB(13, 9, 3)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 2, 1)),
    })
    bgGradient.Parent = scene

    -- Small warm dust particles in the background.
    for i = 1, 26 do
        local dust = Instance.new("Frame")
        dust.Name = "ClockDust" .. i
        dust.AnchorPoint = Vector2.new(0.5, 0.5)
        dust.Position = UDim2.fromScale(math.random(), math.random())
        dust.Size = UDim2.fromOffset(math.random(1, 3), math.random(1, 3))
        dust.BackgroundColor3 = paleGold
        dust.BackgroundTransparency = 0.45 + math.random() * 0.4
        dust.BorderSizePixel = 0
        dust.ZIndex = 1
        dust.Parent = scene
        Instance.new("UICorner", dust).CornerRadius = UDim.new(1, 0)
    end

    local face = Instance.new("Frame")
    face.Name = "ClockFace"
    face.AnchorPoint = Vector2.new(0.5, 0.5)
    face.Position = UDim2.fromScale(0.5, 0.62)
    face.Size = UDim2.fromScale(0.52, 0.62)
    face.BackgroundColor3 = Color3.fromRGB(27, 19, 7)
    face.BackgroundTransparency = 0.12
    face.BorderSizePixel = 0
    face.ZIndex = 2
    face.Parent = scene
    Instance.new("UICorner", face).CornerRadius = UDim.new(1, 0)
    local faceGradient = Instance.new("UIGradient")
    faceGradient.Rotation = 125
    faceGradient.Color = ColorSequence.new(Color3.fromRGB(61, 47, 18), Color3.fromRGB(5, 3, 1))
    faceGradient.Parent = face
    local outerStroke = Instance.new("UIStroke")
    outerStroke.Color = gold
    outerStroke.Thickness = 5
    outerStroke.Transparency = 0.16
    outerStroke.Parent = face
    local innerRim = Instance.new("Frame")
    innerRim.Name = "InnerRim"
    innerRim.AnchorPoint = Vector2.new(0.5, 0.5)
    innerRim.Position = UDim2.fromScale(0.5, 0.5)
    innerRim.Size = UDim2.fromScale(0.91, 0.91)
    innerRim.BackgroundTransparency = 1
    innerRim.BorderSizePixel = 0
    innerRim.ZIndex = 2
    innerRim.Parent = face
    Instance.new("UICorner", innerRim).CornerRadius = UDim.new(1, 0)
    local innerStroke = Instance.new("UIStroke")
    innerStroke.Color = Color3.fromRGB(105, 74, 18)
    innerStroke.Thickness = 2
    innerStroke.Transparency = 0.18
    innerStroke.Parent = innerRim

    local roman = {"XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"}
    local numberLabels = {}
    for i, numeral in ipairs(roman) do
        local angle = math.rad((i - 1) * 30 - 90)
        local number = Instance.new("TextLabel")
        number.Name = "Roman" .. numeral
        number.AnchorPoint = Vector2.new(0.5, 0.5)
        number.Position = UDim2.fromScale(0.5, 0.5)
        number.Size = UDim2.fromScale(0.16, 0.13)
        number.BackgroundTransparency = 1
        number.Text = numeral
        number.Font = Enum.Font.Garamond
        number.TextColor3 = gold
        number.TextTransparency = 0.12
        number.TextScaled = true
        number.ZIndex = 3
        number.Parent = face
        local constraint = Instance.new("UITextSizeConstraint")
        constraint.MinTextSize = 10
        constraint.MaxTextSize = 29
        constraint.Parent = number
        numberLabels[i] = {Object=number, Angle=angle}
    end

    -- Raised gold top hat, centered above the clock face.
    local hat = Instance.new("Frame")
    hat.Name = "ClockTopHat"
    hat.AnchorPoint = Vector2.new(0.5, 1)
    hat.Position = UDim2.new(0.5, 0, 0.285, 0)
    hat.Size = UDim2.fromScale(0.25, 0.14)
    hat.BackgroundTransparency = 1
    hat.ZIndex = 1
    hat.Parent = scene
    local crown = Instance.new("Frame")
    crown.Name = "HatCrown"
    crown.AnchorPoint = Vector2.new(0.5, 1)
    crown.Position = UDim2.fromScale(0.5, 0.88)
    crown.Size = UDim2.fromScale(0.66, 0.9)
    crown.BackgroundColor3 = Color3.fromRGB(201, 150, 31)
    crown.BorderSizePixel = 0
    crown.ZIndex = 1
    crown.Parent = hat
    Instance.new("UICorner", crown).CornerRadius = UDim.new(0.12, 0)
    local crownGradient = Instance.new("UIGradient")
    crownGradient.Rotation = 155
    crownGradient.Color = ColorSequence.new(Color3.fromRGB(255, 226, 132), Color3.fromRGB(103, 70, 12))
    crownGradient.Parent = crown
    local crownStroke = Instance.new("UIStroke")
    crownStroke.Color = paleGold
    crownStroke.Thickness = 1.5
    crownStroke.Transparency = 0.12
    crownStroke.Parent = crown
    local brim = Instance.new("Frame")
    brim.Name = "HatBrim"
    brim.AnchorPoint = Vector2.new(0.5, 0.5)
    brim.Position = UDim2.fromScale(0.5, 0.88)
    brim.Size = UDim2.fromScale(1, 0.22)
    brim.BackgroundColor3 = gold
    brim.BorderSizePixel = 0
    brim.ZIndex = 1
    brim.Parent = hat
    Instance.new("UICorner", brim).CornerRadius = UDim.new(1, 0)
    local brimStroke = Instance.new("UIStroke")
    brimStroke.Color = paleGold
    brimStroke.Thickness = 1.4
    brimStroke.Parent = brim

    -- Each hand uses a tiny center pivot. The shaft extends upward from that
    -- pivot, so rotation happens around the actual clock center instead of
    -- orbiting around the shaft midpoint.
    local function hand(name, width, lengthRatio, color, z)
        local pivot = Instance.new("Frame")
        pivot.Name = name .. "Pivot"
        pivot.AnchorPoint = Vector2.new(0.5, 0.5)
        pivot.Position = UDim2.fromScale(0.5, 0.5)
        pivot.Size = UDim2.fromOffset(0, 0)
        pivot.BackgroundTransparency = 1
        pivot.BorderSizePixel = 0
        pivot.ZIndex = z
        pivot.Parent = face

        local shaft = Instance.new("Frame")
        shaft.Name = name
        shaft.AnchorPoint = Vector2.new(0.5, 1)
        shaft.Position = UDim2.fromOffset(0, 0)
        shaft.Size = UDim2.fromOffset(width, 1)
        shaft.BackgroundColor3 = color
        shaft.BorderSizePixel = 0
        shaft.ZIndex = z
        shaft.Parent = pivot
        Instance.new("UICorner", shaft).CornerRadius = UDim.new(1, 0)
        return {Pivot=pivot, Object=shaft, Width=width, Ratio=lengthRatio}
    end
    local hourData = hand("HourHand", 6, 0.24, Color3.fromRGB(255, 215, 106), 4)
    local minuteData = hand("MinuteHand", 4, 0.34, Color3.fromRGB(230, 192, 80), 5)
    local secondData = hand("RedSecondHand", 2, 0.39, Color3.fromRGB(255, 82, 58), 6)
    local hourHand, minuteHand, secondHand = hourData.Pivot, minuteData.Pivot, secondData.Pivot
    local pin = Instance.new("Frame")
    pin.Name = "ClockCenterPin"
    pin.AnchorPoint = Vector2.new(0.5, 0.5)
    pin.Position = UDim2.fromScale(0.5, 0.5)
    pin.Size = UDim2.fromOffset(9, 9)
    pin.BackgroundColor3 = paleGold
    pin.BorderSizePixel = 0
    pin.ZIndex = 7
    pin.Parent = face
    Instance.new("UICorner", pin).CornerRadius = UDim.new(1, 0)
    local pinStroke = Instance.new("UIStroke")
    pinStroke.Color = gold
    pinStroke.Thickness = 2
    pinStroke.Parent = pin

    -- Bell shockwave overlay.
    local bellRing = Instance.new("Frame")
    bellRing.Name = "ClockBellWave"
    bellRing.AnchorPoint = Vector2.new(0.5, 0.5)
    bellRing.Position = UDim2.fromScale(0.5, 0.5)
    bellRing.Size = UDim2.fromScale(0.72, 0.72)
    bellRing.BackgroundTransparency = 1
    bellRing.BorderSizePixel = 0
    bellRing.ZIndex = 8
    bellRing.Parent = face
    Instance.new("UICorner", bellRing).CornerRadius = UDim.new(1, 0)
    local waveStroke = Instance.new("UIStroke")
    waveStroke.Color = paleGold
    waveStroke.Thickness = 4
    waveStroke.Transparency = 1
    waveStroke.Parent = bellRing

    local clockCaption = Instance.new("TextLabel")
    clockCaption.Name = "ClockworkCaption"
    clockCaption.AnchorPoint = Vector2.new(0.5, 1)
    clockCaption.Position = UDim2.fromScale(0.5, 0.975)
    clockCaption.Size = UDim2.fromScale(0.8, 0.05)
    clockCaption.BackgroundTransparency = 1
    clockCaption.Text = "•ClockWork•"
    clockCaption.Font = Enum.Font.Garamond
    clockCaption.TextColor3 = Color3.fromRGB(255, 220, 140)
    clockCaption.TextTransparency = 0.18
    clockCaption.TextScaled = true
    clockCaption.ZIndex = 2
    clockCaption.Parent = scene

    local clickSound = Instance.new("Sound")
    clickSound.Name = "ClockClickSound"
    clickSound.SoundId = "rbxassetid://6895079853"
    clickSound.Volume = 0.32
    clickSound.Parent = root
    local bellSound = Instance.new("Sound")
    bellSound.Name = "HeavyBellOfDoom"
    bellSound.SoundId = "rbxassetid://9118823103"
    bellSound.Volume = 0.9
    bellSound.Parent = root

    local lastMinute = math.floor(DateTime.now().UnixTimestampMillis / 60000)
    local elapsed = 0
    local renderConnection
    local function ringBell()
        bellRing.Size = UDim2.fromScale(0.72, 0.72)
        waveStroke.Transparency = 0.08
        waveStroke.Thickness = 4
        TweenService:Create(bellRing, TweenInfo.new(1.55, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Size = UDim2.fromScale(1.18, 1.18),
        }):Play()
        TweenService:Create(waveStroke, TweenInfo.new(1.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Transparency = 1, Thickness = 1,
        }):Play()
        bellSound.TimePosition = 0
        bellSound:Play()
    end

    renderConnection = RunService.RenderStepped:Connect(function(dt)
        if not scene.Parent then return end
        elapsed = elapsed + math.min(dt, 0.05)
        local now = DateTime.now():ToLocalTime()
        local fractional = (DateTime.now().UnixTimestampMillis % 1000) / 1000
        local seconds = now.Second + fractional
        local minutes = now.Minute + seconds / 60
        local hours = (now.Hour % 12) + minutes / 60
        local faceHeight = face.AbsoluteSize.Y
        hourData.Object.Size = UDim2.fromOffset(hourData.Width, faceHeight * hourData.Ratio)
        minuteData.Object.Size = UDim2.fromOffset(minuteData.Width, faceHeight * minuteData.Ratio)
        secondData.Object.Size = UDim2.fromOffset(secondData.Width, faceHeight * secondData.Ratio)
        secondHand.Rotation = seconds * 6
        minuteHand.Rotation = minutes * 6
        hourHand.Rotation = hours * 30
        -- Detect the exact minute rollover so the bell still fires if a frame is skipped.
        local minuteKey = math.floor(DateTime.now().UnixTimestampMillis / 60000)
        if minuteKey ~= lastMinute then
            lastMinute = minuteKey
            ringBell()
        end
        local pulse = 1 + math.sin(elapsed * 1.1) * 0.018
        outerStroke.Thickness = 5 * pulse
        for _, item in ipairs(numberLabels) do
            local radiusX = face.AbsoluteSize.X * 0.385
            local radiusY = face.AbsoluteSize.Y * 0.385
            item.Object.Position = UDim2.new(0.5, math.cos(item.Angle) * radiusX, 0.5, math.sin(item.Angle) * radiusY)
        end
    end)

    -- Put the complete Clock scene on a dedicated lowest ZIndex layer.
    -- With Global ZIndexBehavior this keeps the hat, clock face, numerals,
    -- hands, and caption behind every window control (tabs, buttons, toggles,
    -- dropdowns, sliders, inputs, and other interactive elements).
    scene.ZIndex = 0
    scene.Active = false
    scene.Selectable = false
    for _, descendant in ipairs(scene:GetDescendants()) do
        if descendant:IsA("GuiObject") then
            descendant.ZIndex = 0
            descendant.Active = false
            descendant.Selectable = false
        end
    end
    scene.Destroying:Connect(function()
        if renderConnection then renderConnection:Disconnect() end
    end)
    return scene
end

-- Script Fault HTML-inspired atmosphere, built entirely with native Roblox UI.
THEME_DECORATORS["Script"] = function(root, colors)
    local scene = Instance.new("Frame")
    scene.Name = "ScriptAtmosphere"
    scene.BackgroundTransparency = 1
    scene.BorderSizePixel = 0
    scene.Size = UDim2.fromScale(1, 1)
    scene.Position = UDim2.fromScale(0, 0)
    scene.ZIndex = 1
    scene.ClipsDescendants = true
    scene.Parent = root

    local sky = Instance.new("Frame")
    sky.Name = "GreenSkyGlow"
    sky.AnchorPoint = Vector2.new(0.5, 0)
    sky.Position = UDim2.new(0.5, 0, 0, -85)
    sky.Size = UDim2.new(1.15, 0, 0, 260)
    sky.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
    sky.BackgroundTransparency = 0.88
    sky.BorderSizePixel = 0
    sky.ZIndex = 1
    sky.Parent = scene
    Instance.new("UICorner", sky).CornerRadius = UDim.new(1, 0)
    local skyGradient = Instance.new("UIGradient")
    skyGradient.Rotation = 90
    skyGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.12),
        NumberSequenceKeypoint.new(0.55, 0.55),
        NumberSequenceKeypoint.new(1, 1),
    })
    skyGradient.Parent = sky

    -- Fine 60px-style grid, intentionally subtle so controls remain readable.
    for x = 0, 16 do
        local line = Instance.new("Frame")
        line.Name = "GridVertical" .. x
        line.Position = UDim2.new(x / 16, 0, 0, 0)
        line.Size = UDim2.new(0, 1, 1, 0)
        line.BackgroundColor3 = Color3.fromRGB(62, 170, 105)
        line.BackgroundTransparency = 0.94
        line.BorderSizePixel = 0
        line.ZIndex = 1
        line.Parent = scene
    end
    for y = 0, 10 do
        local line = Instance.new("Frame")
        line.Name = "GridHorizontal" .. y
        line.Position = UDim2.new(0, 0, y / 10, 0)
        line.Size = UDim2.new(1, 0, 0, 1)
        line.BackgroundColor3 = Color3.fromRGB(62, 170, 105)
        line.BackgroundTransparency = 0.955
        line.BorderSizePixel = 0
        line.ZIndex = 1
        line.Parent = scene
    end

    -- Rounded scene layer keeps the Script backdrop aligned with the window corners.
    Instance.new("UICorner", scene).CornerRadius = UDim.new(0, 15)

    -- Rising emerald particles. Each particle is destroyed after it exits the top edge,
    -- then a replacement is spawned; the scene owns every particle and stops on cleanup.
    local function runFirefly(index)
        task.spawn(function()
            while scene.Parent do
                local mote = Instance.new("Frame")
                mote.Name = "Firefly" .. index
                local x = ((index * 37 + math.random(0, 19)) % 96) / 100
                local size = index % 4 == 0 and 4 or 3
                mote.AnchorPoint = Vector2.new(0.5, 0.5)
                mote.Position = UDim2.new(x, 0, 1.04, 0)
                mote.Size = UDim2.fromOffset(size, size)
                mote.BackgroundColor3 = colors.Aura
                mote.BackgroundTransparency = 0.22
                mote.BorderSizePixel = 0
                mote.ZIndex = 2
                mote.Parent = scene
                Instance.new("UICorner", mote).CornerRadius = UDim.new(1, 0)

                local duration = 4.5 + math.random() * 3.5
                local rise = TweenService:Create(mote, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
                    Position = UDim2.new(x, 0, -0.07, 0),
                    BackgroundTransparency = 1,
                })
                rise:Play()
                rise.Completed:Wait()
                if mote.Parent then mote:Destroy() end
                if not scene.Parent then break end
                task.wait(0.12 + math.random() * 0.55)
            end
        end)
    end
    for i = 1, 12 do runFirefly(i) end
    return scene
end

-- Shared low-cost atmosphere used by the non-Script themes.
-- These layers stay at the back of the window and never cover interactive controls.
local function createThemeScene(root, name)
    local scene = Instance.new("Frame")
    scene.Name = name
    scene.BackgroundTransparency = 1
    scene.BorderSizePixel = 0
    scene.Size = UDim2.fromScale(1, 1)
    scene.Position = UDim2.fromScale(0, 0)
    scene.ZIndex = 1
    scene.ClipsDescendants = true
    scene.Parent = root
    Instance.new("UICorner", scene).CornerRadius = UDim.new(0, 15)
    return scene
end

local function addThemeParticles(scene, color, count, startTransparency, sizeMin, sizeMax, durationMin, durationMax, driftX)
    for index = 1, count do
        task.spawn(function()
            task.wait((index - 1) * 0.19)
            while scene.Parent do
                local mote = Instance.new("Frame")
                mote.Name = "AmbientParticle" .. index
                local x = 0.04 + ((index * 31 + math.random(0, 23)) % 92) / 100
                local size = math.random(sizeMin, sizeMax)
                mote.AnchorPoint = Vector2.new(0.5, 0.5)
                mote.Position = UDim2.new(x, 0, 1.04, 0)
                mote.Size = UDim2.fromOffset(size, size)
                mote.BackgroundColor3 = color
                mote.BackgroundTransparency = startTransparency
                mote.BorderSizePixel = 0
                mote.ZIndex = 2
                mote.Parent = scene
                Instance.new("UICorner", mote).CornerRadius = UDim.new(1, 0)

                local duration = durationMin + math.random() * (durationMax - durationMin)
                local offset = (math.random() - 0.5) * driftX
                local tween = TweenService:Create(mote, TweenInfo.new(duration, Enum.EasingStyle.Linear), {
                    Position = UDim2.new(math.clamp(x + offset, 0.02, 0.98), 0, -0.06, 0),
                    BackgroundTransparency = 1,
                })
                tween:Play()
                tween.Completed:Wait()
                if mote.Parent then mote:Destroy() end
                if not scene.Parent then break end
                task.wait(0.15 + math.random() * 0.45)
            end
        end)
    end
end

-- Modern: mechanical CyanSpace atmosphere. No particle or connection system is used.
THEME_DECORATORS.Modern = function(root, colors)
    local scene = createThemeScene(root, "ModernMechanicalAtmosphere")

    -- Soft pale silhouette behind the mechanism, kept subtle so controls remain readable.
    local silhouette = Instance.new("Frame")
    silhouette.Name = "ModernPaleSilhouette"
    silhouette.AnchorPoint = Vector2.new(0.5, 0.5)
    silhouette.Position = UDim2.new(0.76, 0, 0.66, 0)
    silhouette.Size = UDim2.new(0.92, 0, 1.12, 0)
    silhouette.BackgroundColor3 = Color3.fromRGB(202, 239, 248)
    silhouette.BackgroundTransparency = 0.88
    silhouette.BorderSizePixel = 0
    silhouette.ZIndex = 1
    silhouette.Parent = scene
    Instance.new("UICorner", silhouette).CornerRadius = UDim.new(1, 0)
    local silhouetteGradient = Instance.new("UIGradient")
    silhouetteGradient.Rotation = 25
    silhouetteGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(230, 250, 255)),
        ColorSequenceKeypoint.new(0.48, Color3.fromRGB(112, 205, 228)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 22, 42)),
    })
    silhouetteGradient.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.22),
        NumberSequenceKeypoint.new(0.55, 0.72),
        NumberSequenceKeypoint.new(1, 1),
    })
    silhouetteGradient.Parent = silhouette

    -- Subtle technical grid beneath the mechanical artwork.
    for x = 0, 12 do
        local line = Instance.new("Frame")
        line.Name = "ModernGridVertical" .. x
        line.Position = UDim2.new(x / 12, 0, 0, 0)
        line.Size = UDim2.new(0, 1, 1, 0)
        line.BackgroundColor3 = Color3.fromRGB(115, 220, 245)
        line.BackgroundTransparency = 0.968
        line.BorderSizePixel = 0
        line.ZIndex = 1
        line.Parent = scene
    end
    for y = 0, 8 do
        local line = Instance.new("Frame")
        line.Name = "ModernGridHorizontal" .. y
        line.Position = UDim2.new(0, 0, y / 8, 0)
        line.Size = UDim2.new(1, 0, 0, 1)
        line.BackgroundColor3 = Color3.fromRGB(115, 220, 245)
        line.BackgroundTransparency = 0.972
        line.BorderSizePixel = 0
        line.ZIndex = 1
        line.Parent = scene
    end

    -- One premium mechanical gear, centered behind the interface.
    -- The entire assembly rotates as one object so it reads as a single machine wheel.
    local machine = Instance.new("CanvasGroup")
    machine.Name = "ModernRotatingMachine"
    machine.AnchorPoint = Vector2.new(0.5, 0.5)
    machine.Position = UDim2.fromScale(0.5, 0.5)
    machine.Size = UDim2.fromOffset(208, 208)
    machine.BackgroundTransparency = 1
    machine.GroupTransparency = 1
    machine.BorderSizePixel = 0
    machine.ZIndex = 1
    machine.Parent = scene

    -- Faint outer aura and concentric machining rings. These are details of the
    -- same wheel, not extra gears, and stay safely on the background ZIndex.
    local outerAura = Instance.new("Frame")
    outerAura.Name = "GearOuterAura"
    outerAura.AnchorPoint = Vector2.new(0.5, 0.5)
    outerAura.Position = UDim2.fromScale(0.5, 0.5)
    outerAura.Size = UDim2.fromScale(0.98, 0.98)
    outerAura.BackgroundColor3 = Color3.fromRGB(0, 120, 151)
    outerAura.BackgroundTransparency = 0.91
    outerAura.BorderSizePixel = 0
    outerAura.ZIndex = 1
    outerAura.Parent = machine
    Instance.new("UICorner", outerAura).CornerRadius = UDim.new(1, 0)
    local auraStroke = Instance.new("UIStroke")
    auraStroke.Color = Color3.fromRGB(0, 173, 205)
    auraStroke.Thickness = 2
    auraStroke.Transparency = 0.58
    auraStroke.Parent = outerAura

    local ring = Instance.new("Frame")
    ring.Name = "GearMachinedRing"
    ring.AnchorPoint = Vector2.new(0.5, 0.5)
    ring.Position = UDim2.fromScale(0.5, 0.5)
    ring.Size = UDim2.fromScale(0.82, 0.82)
    ring.BackgroundTransparency = 1
    ring.BorderSizePixel = 0
    ring.ZIndex = 1
    ring.Parent = machine
    Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
    local ringStroke = Instance.new("UIStroke")
    ringStroke.Color = Color3.fromRGB(0, 103, 132)
    ringStroke.Thickness = 2
    ringStroke.Transparency = 0.24
    ringStroke.Parent = ring

    -- Soft offset glyph gives the single cog depth without adding another wheel.
    local gearShadow = Instance.new("TextLabel")
    gearShadow.Name = "GearDepthShadow"
    gearShadow.AnchorPoint = Vector2.new(0.5, 0.5)
    gearShadow.Position = UDim2.new(0.5, 2, 0.5, 4)
    gearShadow.Size = UDim2.fromScale(0.88, 0.88)
    gearShadow.BackgroundTransparency = 1
    gearShadow.BorderSizePixel = 0
    gearShadow.Text = "⚙"
    gearShadow.Font = Enum.Font.GothamBold
    gearShadow.TextScaled = true
    gearShadow.TextColor3 = Color3.fromRGB(0, 12, 22)
    gearShadow.TextTransparency = 0.22
    gearShadow.ZIndex = 1
    gearShadow.Parent = machine

    local gear = Instance.new("TextLabel")
    gear.Name = "MainMachineGear"
    gear.AnchorPoint = Vector2.new(0.5, 0.5)
    gear.Position = UDim2.fromScale(0.5, 0.5)
    gear.Size = UDim2.fromScale(0.88, 0.88)
    gear.BackgroundTransparency = 1
    gear.BorderSizePixel = 0
    gear.Text = "⚙"
    gear.Font = Enum.Font.GothamBold
    gear.TextScaled = true
    gear.TextColor3 = Color3.fromRGB(0, 104, 132)
    gear.TextStrokeColor3 = Color3.fromRGB(0, 24, 38)
    gear.TextStrokeTransparency = 0.12
    gear.ZIndex = 1
    gear.Parent = machine
    local gearStroke = Instance.new("UIStroke")
    gearStroke.Color = Color3.fromRGB(24, 190, 218)
    gearStroke.Thickness = 1.15
    gearStroke.Transparency = 0.42
    gearStroke.Parent = gear

    -- Precision hub and inner bearing, aligned to the cog's center.
    local bearing = Instance.new("Frame")
    bearing.Name = "GearBearing"
    bearing.AnchorPoint = Vector2.new(0.5, 0.5)
    bearing.Position = UDim2.fromScale(0.5, 0.5)
    bearing.Size = UDim2.fromOffset(25, 25)
    bearing.BackgroundColor3 = Color3.fromRGB(0, 39, 55)
    bearing.BackgroundTransparency = 0.12
    bearing.BorderSizePixel = 0
    bearing.ZIndex = 1
    bearing.Parent = machine
    Instance.new("UICorner", bearing).CornerRadius = UDim.new(1, 0)
    local bearingStroke = Instance.new("UIStroke")
    bearingStroke.Color = Color3.fromRGB(20, 174, 204)
    bearingStroke.Thickness = 1.5
    bearingStroke.Transparency = 0.2
    bearingStroke.Parent = bearing

    local bearingCore = Instance.new("Frame")
    bearingCore.Name = "GearBearingCore"
    bearingCore.AnchorPoint = Vector2.new(0.5, 0.5)
    bearingCore.Position = UDim2.fromScale(0.5, 0.5)
    bearingCore.Size = UDim2.fromOffset(7, 7)
    bearingCore.BackgroundColor3 = Color3.fromRGB(36, 204, 226)
    bearingCore.BackgroundTransparency = 0.08
    bearingCore.BorderSizePixel = 0
    bearingCore.ZIndex = 1
    bearingCore.Parent = bearing
    Instance.new("UICorner", bearingCore).CornerRadius = UDim.new(1, 0)

    -- One continuous, smooth rotation for the complete gear assembly.
    local spin = TweenService:Create(machine, TweenInfo.new(18, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {
        Rotation = 360,
    })
    spin:Play()

    -- Exact repeating visibility cycle requested: fade in, hold 1.35s,
    -- fade out, hold 1.25s, then repeat indefinitely.
    task.spawn(function()
        while scene.Parent do
            machine.GroupTransparency = 1
            local fadeIn = TweenService:Create(machine, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                GroupTransparency = 0.1,
            })
            fadeIn:Play()
            fadeIn.Completed:Wait()
            if not scene.Parent then break end
            task.wait(1.35)

            local fadeOut = TweenService:Create(machine, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
                GroupTransparency = 1,
            })
            fadeOut:Play()
            fadeOut.Completed:Wait()
            if not scene.Parent then break end
            task.wait(1.25)
        end
    end)

    scene.Destroying:Connect(function()
        -- Destroying the scene also destroys all gears and their active tweens.
    end)
    return scene
end

local function resolveThemeName(themeName)
    local wanted = string.lower(tostring(themeName or "Modern"))
    -- "Script" is the only accepted name for this theme. Old labels such as
    -- "Script Aja" intentionally fall back to Modern instead of being aliases.
    if wanted == "random" then
        local choices = {}
        for name in pairs(PALETTES) do
            table.insert(choices, name)
        end
        table.sort(choices)
        return choices[math.random(1, #choices)]
    end
    for name in pairs(PALETTES) do
        if string.lower(name) == wanted then return name end
    end
    return "Modern"
end

local function applyTheme(themeName)
    ACTIVE_THEME = resolveThemeName(themeName)
    for key, value in pairs(PALETTES[ACTIVE_THEME]) do COLORS[key] = value end
end
local function controlColor() return COLORS.Control or COLORS.Component end
local function popupColor() return COLORS.Popup or COLORS.Component end
local function classicFont() return false and Enum.Font.Arial or Enum.Font.Gotham end
local function cornerRadius(modern, classic)
    -- All themes use the same rounded geometry.
    return modern or 10
end

local function attachClockClickSound(obj)
    if not obj or not obj:IsA("GuiObject") or obj:GetAttribute("ClockClickBound") then return end
    local root = obj
    while root and root.Name ~= "Window" do root = root.Parent end
    local sound = root and root:FindFirstChild("ClockClickSound")
    if not sound then return end
    obj:SetAttribute("ClockClickBound", true)
    if obj:IsA("GuiButton") then
        obj.Activated:Connect(function()
            if sound.Parent then sound.TimePosition = 0; sound:Play() end
        end)
    elseif obj:IsA("TextBox") then
        obj.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if sound.Parent then sound.TimePosition = 0; sound:Play() end
            end
        end)
    else
        obj.Active = true
        obj.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                if sound.Parent then sound.TimePosition = 0; sound:Play() end
            end
        end)
    end
end

local function make(className, props, parent)
    local obj = Instance.new(className)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    -- Remember which palette role each color property represents so SetTheme()
    -- can recolor existing UI objects, not only newly-created controls.
    local roleOrder = {
        BackgroundColor3 = {"Window", "Tab", "TabSelected", "Component", "ComponentHover", "Control", "Popup"},
        TextColor3 = {"Text", "Muted", "Accent"},
        PlaceholderColor3 = {"Muted", "Text"},
        Color = {"Line", "Accent", "Aura"},
    }
    for property, roles in pairs(roleOrder) do
        local value = props and props[property]
        if value ~= nil then
            for _, role in ipairs(roles) do
                if COLORS[role] ~= nil and value == COLORS[role] then
                    obj:SetAttribute("ZynzThemeRole_" .. property, role)
                    break
                end
            end
        end
    end
    if ACTIVE_THEME == "Clock" and (obj:IsA("GuiButton") or obj:IsA("TextBox")) then
        attachClockClickSound(obj)
    end
    return obj
end

local function round(obj, radius)
    local requestedRadius = radius or 8
    local corner = make("UICorner", {CornerRadius = UDim.new(0, ACTIVE_THEME == "Default" and 0 or requestedRadius)}, obj)
    corner:SetAttribute("ZyneSavedCornerRadius", UDim.new(0, requestedRadius))
end

local function addTextConstraint(obj, minSize, maxSize)
    minSize = math.max(7, minSize or 7)
    maxSize = math.max(minSize, maxSize or minSize)
    make("UITextSizeConstraint", {MinTextSize = minSize, MaxTextSize = maxSize}, obj)
end

-- Responsive sizing: phone + tablet use the same touch-friendly component sizes;
-- desktop uses the same layout with proportionally larger controls.
local function getDeviceClass()
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(900, 700)
    if UserInputService.TouchEnabled and viewport.X <= 700 then return "phone" end
    if UserInputService.TouchEnabled and viewport.X <= 1400 then return "tablet" end
    if viewport.X <= 900 then return "tablet" end
    return "pc"
end

local CUSTOM_TEXT_SIZE_OVERRIDE = nil
local function getScale()
    if CUSTOM_TEXT_SIZE_OVERRIDE then
        return math.clamp(math.floor(CUSTOM_TEXT_SIZE_OVERRIDE), 7, 24)
    end
    local device = getDeviceClass()
    if device == "pc" then return 13 end
    if device == "tablet" then return 11 end
    return 11
end

local function rowHeight()
    return getDeviceClass() == "pc" and 52 or 42
end

local function controlHeight()
    return getDeviceClass() == "pc" and 34 or 30
end

local function tabWidth()
    return getDeviceClass() == "pc" and 146 or 116
end

local function applyWindowSize(root)
    local camera = workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(900, 700)
    local device = getDeviceClass()
    local availableWidth, availableHeight
    if device == "pc" then
        availableWidth = math.min(1100, viewport.X * 0.62)
        availableHeight = viewport.Y - 48
    elseif device == "tablet" then
        availableWidth = math.min(900, viewport.X * 0.78)
        availableHeight = viewport.Y - 32
    else
        availableWidth = viewport.X - 20
        availableHeight = viewport.Y - 64
    end
    -- Phone: portrait ratio width:height = 2.3:3.3.
    -- Tablet and PC: landscape ratio width:height = 3.3:2.3.
    local ratio = device == "phone" and (2.3 / 3.3) or (3.3 / 2.3)
    local width = math.min(availableWidth, availableHeight * ratio)
    local height = width / ratio
    -- Keep the requested ratio exact; the viewport bounds take priority over minimums.
    root.Size = UDim2.new(0, math.max(1, math.floor(width)), 0, math.max(1, math.floor(height)))
end

local function label(parent, text, props)
    props = props or {}
    local obj = make("TextLabel", {
        Name = props.Name or "Label",
        BackgroundTransparency = 1,
        Text = tostring(text or ""),
        TextColor3 = props.TextColor3 or COLORS.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = getScale(),
        TextScaled = true,
        TextWrapped = false,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left,
        TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center,
        Size = props.Size or UDim2.new(1, 0, 1, 0),
        Position = props.Position or UDim2.new(),
    }, parent)
    addTextConstraint(obj, props.MinTextSize or 7, props.MaxTextSize or getScale())
    return obj
end

local function makeDraggable(frame, handle)
    -- Dragging starts ONLY when the input begins on this explicit handle.
    -- Track the initiating input so unrelated touches/controls cannot move the window.
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    handle = handle or frame

    handle.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        if dragging then return end

        dragging = true
        dragInput = input
        dragStart = input.Position
        startPos = frame.Position

        local endedConnection
        endedConnection = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                dragInput = nil
                dragStart = nil
                startPos = nil
                if endedConnection then endedConnection:Disconnect() end
            end
        end)
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging or not dragInput then return end

        local isMouseDrag = dragInput.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement
        local isTouchDrag = dragInput.UserInputType == Enum.UserInputType.Touch
            and input == dragInput
        if not isMouseDrag and not isTouchDrag then return end

        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end)
end

local function connectHover(button)
    button.MouseEnter:Connect(function() TweenService:Create(button, TweenInfo.new(0.12), {BackgroundColor3 = COLORS.ComponentHover}):Play() end)
    button.MouseLeave:Connect(function() TweenService:Create(button, TweenInfo.new(0.12), {BackgroundColor3 = COLORS.Component}):Play() end)
end

-- Top-right notification manager. Each toast has an independent duration timer and exit tween.
local notificationManagers = setmetatable({}, {__mode = "k"})
local function getNotificationManager(gui)
    if not gui then return nil end
    if notificationManagers[gui] then return notificationManagers[gui] end
    local host = gui
    if not host:IsA("ScreenGui") then
        local parent = host
        local existing = parent:FindFirstChild("ZynzNotifications")
        if existing and existing:IsA("ScreenGui") then
            host = existing
        else
            host = make("ScreenGui", {
                Name = "ZynzNotifications",
                ResetOnSpawn = false,
                IgnoreGuiInset = true,
                DisplayOrder = 1001,
                ZIndexBehavior = Enum.ZIndexBehavior.Global,
            }, parent)
        end
    end
    local manager = {Items = {}, Gui = host}
    notificationManagers[gui] = manager
    local function relayout()
        local y = 12
        for _, item in ipairs(manager.Items) do
            if item.Frame and item.Frame.Parent then
                item.TargetY = y
                if not item.Exiting and not item.Entering then
                    TweenService:Create(item.Frame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.new(1, -12, 0, y)}):Play()
                end
                y = y + item.Frame.AbsoluteSize.Y + 8
            end
        end
    end
    manager.Show = function(opts)
        opts = opts or {}
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(800, 600)
        local width = math.clamp(math.floor(viewport.X * 0.42), 180, 270)
        if viewport.X < 430 then width = math.max(155, viewport.X - 24) end
        local height = 66
        local duration = math.max(0.1, tonumber(opts.Duration) or 3)
        local frame = make("Frame", {Name="ZynzNotification", AnchorPoint=Vector2.new(1,0), Position=UDim2.new(1, width + 24, 0, 12), Size=UDim2.new(0,width,0,height), BackgroundColor3=COLORS.Component, BorderSizePixel=0, ClipsDescendants=true, ZIndex=250}, host)
        round(frame, 9)
        frame:SetAttribute("ZynzThemeRole_BackgroundColor3", "Component")
        local toastStroke = make("UIStroke", {Color=COLORS.Line, Thickness=1, Transparency=0.15}, frame)
        toastStroke:SetAttribute("ZynzThemeRole_Color", "Line")
        if ACTIVE_THEME == "Script" then
            local gradient = make("UIGradient", {Rotation=0, Color=ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(2,24,15)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(5,65,35)), ColorSequenceKeypoint.new(1, Color3.fromRGB(2,24,15))})}, frame)
            local scan = make("Frame", {Name="EmeraldScanLine", Position=UDim2.new(0,0,0,0), Size=UDim2.new(0,3,1,0), BackgroundColor3=COLORS.Aura, BackgroundTransparency=0.72, BorderSizePixel=0, ZIndex=250}, frame)
            task.spawn(function()
                while scan.Parent do
                    scan.Position = UDim2.new(0,-3,0,0)
                    local sweep = TweenService:Create(scan, TweenInfo.new(1.7, Enum.EasingStyle.Linear), {Position=UDim2.new(1,0,0,0)})
                    sweep:Play(); sweep.Completed:Wait()
                    if scan.Parent then task.wait(0.35) end
                end
            end)
            task.spawn(function()
                while gradient.Parent do
                    local tween = TweenService:Create(gradient, TweenInfo.new(5, Enum.EasingStyle.Linear), {Rotation=360})
                    tween:Play(); tween.Completed:Wait()
                    if gradient.Parent then gradient.Rotation=0 end
                end
            end)
        end
                local titleLabel=label(frame, opts.Name or "Notification", {Position=UDim2.new(0,10,0,6), Size=UDim2.new(1,-20,0,20), MaxTextSize=math.max(7,getScale()+1), MinTextSize=7}); titleLabel.ZIndex=251
        local bodyLabel=label(frame, opts.Paragraph or opts.Content or opts.Text or "", {Position=UDim2.new(0,10,0,27), Size=UDim2.new(1,-20,0,25), TextColor3=COLORS.Muted, MaxTextSize=getScale(), MinTextSize=7, TextYAlignment=Enum.TextYAlignment.Top}); bodyLabel.ZIndex=251
        local track = make("Frame", {Name="TimerLine", Position=UDim2.new(0,0,1,-3), Size=UDim2.new(1,0,0,3), BackgroundColor3=Color3.fromRGB(65,65,65), BorderSizePixel=0, ZIndex=252}, frame)
        track:SetAttribute("ZynzThemeRole_BackgroundColor3", "Line")
        local fill = make("Frame", {Name="TimerFill", Size=UDim2.fromScale(1,1), BackgroundColor3=COLORS.Accent, BorderSizePixel=0, ZIndex=253}, track)
        fill:SetAttribute("ZynzThemeRole_BackgroundColor3", "Accent")
        local item = {Frame=frame, Exiting=false, Entering=true, Duration=duration}
        table.insert(manager.Items, item)
        relayout()
        local enterTween = TweenService:Create(frame, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {Position=UDim2.new(1,-12,0,item.TargetY or 12)})
        enterTween:Play()
        enterTween.Completed:Connect(function() item.Entering = false end)
        local timer = TweenService:Create(fill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size=UDim2.new(0,0,1,0)})
        timer:Play()
        task.delay(duration, function()
            if not frame.Parent or item.Exiting then return end
            item.Exiting = true
            local exit = TweenService:Create(frame, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Position=UDim2.new(1,width+30,0,item.TargetY or 12)})
            exit:Play()
            exit.Completed:Wait()
            if frame.Parent then frame:Destroy() end
            for i, existing in ipairs(manager.Items) do if existing == item then table.remove(manager.Items, i); break end end
            relayout()
        end)
        return frame
    end
    return manager
end

function Zynz:CreateWindow(options)
    options = options or {}
    CUSTOM_TEXT_SIZE_OVERRIDE = nil
    local initialTheme = options.MainTabTheme or options.Theme or "Default"
    applyTheme(initialTheme)
    local gui = make("ScreenGui", {
        Name = "ZynzUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        DisplayOrder = 999,
    }, (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui"))
    local old = gui.Parent:FindFirstChild("ZynzUI")
    if old and old ~= gui then old:Destroy() end

    -- Modern aura is attached directly to the window below. This keeps it aligned
    -- through dragging/resizing and guarantees it is destroyed with the window.
    local auraOuter, auraInner
    local modernDecorationConnection

    local root = make("Frame", {
        Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0.88, 0, 0.72, 0), BackgroundColor3 = COLORS.Window, BorderSizePixel = false and 1 or 0,
        ClipsDescendants = false,
        BackgroundTransparency = ACTIVE_THEME == "Clock" and 1 or 0,
        ZIndex = 1,
    }, gui)
    applyWindowSize(root)

    -- WindowType controls only the tab navigation container. Right keeps the
    -- library's original layout and remains the default.
    local validWindowTypes = {Right=true, Left=true, Down=true, Up=true}
    local windowType = tostring(options.WindowType or "Right")
    if not validWindowTypes[windowType] then windowType = "Right" end
    local resolvedWindowType = windowType
    local tabList, page, tabListLayout, content
    local window
    local function applyWindowType(requestedType, animate)
        requestedType = tostring(requestedType or "Right")
        if not validWindowTypes[requestedType] then requestedType = "Right" end
        if not tabList or not page or not tabListLayout then
            windowType = requestedType
            resolvedWindowType = requestedType
            return requestedType
        end

        local side = requestedType == "Right" or requestedType == "Left"
        local railHeight = rowHeight() + 12
        tabListLayout.FillDirection = side and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
        tabListLayout.HorizontalAlignment = side and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Left
        tabListLayout.VerticalAlignment = side and Enum.VerticalAlignment.Top or Enum.VerticalAlignment.Center
        tabListLayout.Padding = UDim.new(0, 5)

        if side then
            page.Position = UDim2.new(0, requestedType == "Left" and (tabWidth()+8) or 0, 0, 0)
            page.Size = UDim2.new(1, -(tabWidth()+8), 1, 0)
            tabList.AnchorPoint = Vector2.new(requestedType == "Right" and 1 or 0, 0)
            tabList.Position = UDim2.new(requestedType == "Right" and 1 or 0, requestedType == "Right" and -4 or 4, 0, 0)
            tabList.Size = UDim2.new(0, tabWidth(), 1, 0)
            tabList.ScrollingDirection = Enum.ScrollingDirection.Y
            tabList.CanvasSize = UDim2.new(0, 0, 0, tabListLayout.AbsoluteContentSize.Y + 12)
            for _, item in ipairs((window and window._tabs) or {}) do
                item.Button.Size = UDim2.new(1, 0, 0, rowHeight())
            end
        else
            local atBottom = requestedType == "Down"
            page.Position = UDim2.new(0, 0, 0, atBottom and 0 or (railHeight+8))
            page.Size = UDim2.new(1, 0, 1, -(railHeight+8))
            -- Top/bottom tab rails wrap their tab buttons and stay left-aligned.
            local availableWidth = math.max(1, content.AbsoluteSize.X - 8)
            -- Fit the viewport to the tabs that exist. If they overflow, only
            -- this tab rail scrolls instead of reserving a wide empty overlay.
            local fittedWidth = math.min(availableWidth, math.max(1, tabListLayout.AbsoluteContentSize.X + 10))
            -- Keep the top/bottom rail close to the left edge of the GUI.
            -- Its width is fitted to the actual tab count and grows as tabs are added.
            tabList.AnchorPoint = Vector2.new(0, atBottom and 1 or 0)
            tabList.Position = UDim2.new(0, 4, atBottom and 1 or 0, atBottom and -4 or 4)
            tabList.Size = UDim2.new(0, fittedWidth, 0, railHeight)
            tabList.ScrollingDirection = Enum.ScrollingDirection.X
            tabList.CanvasSize = UDim2.new(0, tabListLayout.AbsoluteContentSize.X + 10, 0, 0)
            for _, item in ipairs((window and window._tabs) or {}) do
                item.Button.Size = UDim2.new(0, math.max(92, tabWidth()), 1, -12)
            end
        end
        windowType = requestedType
        resolvedWindowType = requestedType
        return requestedType
    end

    make("UISizeConstraint", {MinSize = Vector2.new(260, 195), MaxSize = Vector2.new(1100, 825)}, root)

    round(root, cornerRadius(15, 4))
    local rootStroke = make("UIStroke", {Color = COLORS.Line, Thickness = ACTIVE_THEME == "Default" and 1 or (ACTIVE_THEME == "Modern" and 1.5 or 1.1), Transparency = ACTIVE_THEME == "Default" and 0 or (ACTIVE_THEME == "Modern" and 0.12 or (ACTIVE_THEME == "Clock" and 0.08 or 0.25))}, root)
    if ACTIVE_THEME == "Modern" then
        auraOuter = make("UIStroke", {Name="ZynzModernAuraOuter", Color=COLORS.Aura, Thickness=8, Transparency=0.84, ApplyStrokeMode=Enum.ApplyStrokeMode.Border}, root)
        auraInner = make("UIStroke", {Name="ZynzModernAuraInner", Color=Color3.fromRGB(218,247,255), Thickness=2, Transparency=0.68, ApplyStrokeMode=Enum.ApplyStrokeMode.Border}, root)
    end
    -- Modern theme intentionally has no animated car decoration.

    local externalThemeDecoration
    local function refreshExternalThemeDecoration()
        if externalThemeDecoration and externalThemeDecoration.Parent then
            externalThemeDecoration:Destroy()
        end
        externalThemeDecoration = nil
        local decorate = THEME_DECORATORS[ACTIVE_THEME]
        if type(decorate) == "function" then
            local ok, decoration = pcall(decorate, root, COLORS)
            if ok and typeof(decoration) == "Instance" then
                externalThemeDecoration = decoration
            elseif not ok then
                warn("[Zynz] Theme decoration failed for " .. ACTIVE_THEME .. ": " .. tostring(decoration))
            end
        end
    end

    -- Orbit shockwaves use the exact pointer/touch position from the control event.
    -- Only explicitly bound controls call this; empty-window clicks never reach it.
    local function triggerOrbitShockwave(screenPosition)
        if ACTIVE_THEME ~= "Orbit" or not screenPosition or not root.Parent then return end
        -- InputObject.Position is a Vector3; convert its screen X/Y to root-local coordinates.
        local pointerPosition = Vector2.new(screenPosition.X, screenPosition.Y)
        local localPosition = pointerPosition - root.AbsolutePosition
        local palette = {Color3.fromRGB(220,210,255), Color3.fromRGB(255,200,150), Color3.fromRGB(160,200,255)}
        for index = 1, 3 do
            local ring = Instance.new("Frame")
            ring.Name = "OrbitInteractionShockwave"
            ring.AnchorPoint = Vector2.new(0.5, 0.5)
            ring.Position = UDim2.fromOffset(localPosition.X, localPosition.Y)
            ring.Size = UDim2.fromOffset(5 + index * 3, 5 + index * 3)
            ring.BackgroundTransparency = 1
            ring.BorderSizePixel = 0
            ring.ZIndex = 80
            ring.Parent = root
            Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
            local stroke = Instance.new("UIStroke")
            stroke.Color = palette[index]
            stroke.Thickness = index == 1 and 2 or 1.25
            stroke.Transparency = 0.12 + index * 0.12
            stroke.Parent = ring
            local duration = 0.62 + index * 0.08
            local tween = TweenService:Create(ring, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(54 + index * 25, 54 + index * 25),
            })
            local fade = TweenService:Create(stroke, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Transparency = 1,
                Thickness = 0.5,
            })
            tween:Play()
            fade:Play()
            task.delay(duration + 0.08, function()
                if ring.Parent then ring:Destroy() end
            end)
        end
    end

    local function bindOrbitShockwave(target)
        if ACTIVE_THEME ~= "Orbit" or not target or not target:IsA("GuiObject") then return end
        target.Active = true
        target.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                triggerOrbitShockwave(input.Position)
            end
        end)
    end

    refreshExternalThemeDecoration()
    -- Keep theme artwork at its authored/original brightness. The header orb
    -- controls its brightness dynamically; do not pre-dim it here.


    -- Script-built Orange scene: pumpkin, ghost, bats, cobwebs and moon (no lantern).
    -- All decorations are assembled from native Roblox UI objects; no image assets are required.
    if ACTIVE_THEME == "Orange" then
        local scene = make("Frame", {
            Name = "OrangeSceneBackground", BackgroundTransparency = 1, BorderSizePixel = 0,
            Position = UDim2.new(0.025, 0, 0.19, 0), Size = UDim2.new(0.36, 0, 0.73, 0),
            ZIndex = 1, ClipsDescendants = false,
        }, root)

        local function sceneLine(parent, name, x1, y1, x2, y2, color, thickness, transparency)
            local dx, dy = x2-x1, y2-y1
            local length = math.sqrt(dx*dx + dy*dy)
            local line = make("Frame", {Name=name, AnchorPoint=Vector2.new(0.5,0.5),
                Position=UDim2.fromScale((x1+x2)/2,(y1+y2)/2), Size=UDim2.new(length,0,0,thickness),
                Rotation=math.deg(math.atan2(dy,dx)), BackgroundColor3=color,
                BackgroundTransparency=transparency or 0, BorderSizePixel=0, ZIndex=1}, parent)
            round(line, thickness)
            return line
        end

        local function sceneBall(parent, name, x, y, size, color, transparency)
            local ball = make("Frame", {Name=name, AnchorPoint=Vector2.new(0.5,0.5),
                Position=UDim2.fromScale(x,y), Size=UDim2.new(0,size,0,size), BackgroundColor3=color,
                BackgroundTransparency=transparency or 0, BorderSizePixel=0, ZIndex=1}, parent)
            round(ball, 1)
            return ball
        end

        local orange = Color3.fromRGB(245, 112, 31)
        local orangeLight = Color3.fromRGB(255, 155, 54)
        local purple = Color3.fromRGB(125, 70, 170)
        local dark = Color3.fromRGB(42, 25, 53)
        local gold = Color3.fromRGB(255, 197, 76)
        local leaf = Color3.fromRGB(76, 133, 58)

        -- Crescent moon and distant stars.
        sceneBall(scene, "MoonBase", 0.78, 0.12, 36, gold, 0.08)
        sceneBall(scene, "MoonCutout", 0.82, 0.095, 31, COLORS.Window, 0)
        for i, star in ipairs({{0.15,0.10},{0.40,0.17},{0.60,0.06},{0.91,0.28},{0.14,0.35}}) do
            sceneLine(scene, "StarH"..i, star[1]-0.025,star[2],star[1]+0.025,star[2],gold,2,0.12)
            sceneLine(scene, "StarV"..i, star[1],star[2]-0.025,star[1],star[2]+0.025,gold,2,0.12)
        end

        -- Friendly ghost built from a rounded head, body and eyes.
        local ghost = make("Frame", {Name="GhostBody", AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.23,0.30),
            Size=UDim2.new(0,37,0,42), BackgroundColor3=Color3.fromRGB(245,239,255), BackgroundTransparency=0.04,
            BorderSizePixel=0, ZIndex=1}, scene)
        round(ghost, 18)
        make("UIStroke", {Color=Color3.fromRGB(190,170,220), Thickness=1, Transparency=0.25}, ghost)
        -- Small scallops suggest the ghost's floating sheet.
        for i=1,3 do sceneBall(scene,"GhostHem"..i,0.23+(i-2)*0.095,0.365,12,Color3.fromRGB(245,239,255),0.04) end
        sceneBall(scene,"GhostEyeL",0.218,0.29,4,dark,0)
        sceneBall(scene,"GhostEyeR",0.252,0.29,4,dark,0)
        sceneBall(scene,"GhostMouth",0.235,0.32,4,dark,0)

        -- Pumpkin body: overlapping orange lobes, green stem, triangular eyes and grin.
        local pumpkin = make("Frame", {Name="PumpkinBody", AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.49,0.69),
            Size=UDim2.new(0,100,0,76), BackgroundColor3=orange, BorderSizePixel=0, ZIndex=1}, scene)
        round(pumpkin, 28)
        make("UIStroke", {Color=Color3.fromRGB(255,180,82), Thickness=2, Transparency=0.12}, pumpkin)
        for i, x in ipairs({0.18,0.34,0.50,0.66,0.82}) do
            local rib = make("Frame", {Name="PumpkinRib"..i, AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(x,0,0.52,0),
                Size=UDim2.new(0, i==3 and 22 or 16, 0, 66), BackgroundColor3=i%2==0 and orangeLight or Color3.fromRGB(218,83,25),
                BackgroundTransparency=0.30, BorderSizePixel=0, ZIndex=1}, pumpkin)
            round(rib, 12)
        end
        local stem = make("Frame", {Name="PumpkinStem", AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(0.53,0,0,2),
            Size=UDim2.new(0,14,0,18), Rotation=12, BackgroundColor3=leaf, BorderSizePixel=0, ZIndex=1}, pumpkin)
        round(stem, 4)
        -- Face pieces sit above the pumpkin lobes.
        sceneLine(pumpkin,"JackEyeLeftA",0.22,0.35,0.34,0.53,Color3.fromRGB(58,29,54),4,0)
        sceneLine(pumpkin,"JackEyeLeftB",0.22,0.53,0.34,0.35,Color3.fromRGB(58,29,54),4,0)
        sceneLine(pumpkin,"JackEyeRightA",0.66,0.35,0.78,0.53,Color3.fromRGB(58,29,54),4,0)
        sceneLine(pumpkin,"JackEyeRightB",0.66,0.53,0.78,0.35,Color3.fromRGB(58,29,54),4,0)
        sceneLine(pumpkin,"JackGrinTop",0.29,0.68,0.70,0.68,Color3.fromRGB(58,29,54),4,0)
        sceneLine(pumpkin,"JackGrinLeft",0.29,0.68,0.37,0.79,Color3.fromRGB(58,29,54),3,0)
        sceneLine(pumpkin,"JackGrinRight",0.70,0.68,0.62,0.79,Color3.fromRGB(58,29,54),3,0)

        -- Tiny bat silhouettes, assembled from triangles-like angled wings and a body.
        for i, bat in ipairs({{0.45,0.27,0.65},{0.87,0.61,0.48}}) do
            local x,y,scale=bat[1],bat[2],bat[3]
            sceneLine(scene,"BatWingL"..i,x,y,x-0.045*scale,y-0.025*scale,dark,3,0.02)
            sceneLine(scene,"BatWingL2_"..i,x-0.045*scale,y-0.025*scale,x-0.07*scale,y+0.015*scale,dark,3,0.02)
            sceneLine(scene,"BatWingR"..i,x,y,x+0.045*scale,y-0.025*scale,dark,3,0.02)
            sceneLine(scene,"BatWingR2_"..i,x+0.045*scale,y-0.025*scale,x+0.07*scale,y+0.015*scale,dark,3,0.02)
            sceneLine(scene,"BatBody"..i,x,y-0.012*scale,x,y+0.022*scale,dark,4,0.02)
        end

        -- Ground mist and small decorative stones.
        sceneLine(scene,"MistLine1",0.08,0.88,0.45,0.88,purple,3,0.28)
        sceneLine(scene,"MistLine2",0.53,0.91,0.91,0.91,purple,3,0.28)
        sceneBall(scene,"GroundDot1",0.12,0.82,5,gold,0.12)
        sceneBall(scene,"GroundDot2",0.87,0.84,6,orangeLight,0.12)
    end

    -- Script-built White tree background: no external image or asset ID required.
    -- Made from UI Frames, rotated line segments, and small ornament circles.
    if ACTIVE_THEME == "White" then
        local tree = make("Frame", {
            Name = "WhiteTreeBackground",
            BackgroundTransparency = 1, BorderSizePixel = 0,
            Position = UDim2.new(0.035, 0, 0.205, 0),
            Size = UDim2.new(0.34, 0, 0.69, 0),
            ZIndex = 1,
        }, root)

        local function treeLine(name, x1, y1, x2, y2, color, thickness, transparency)
            local dx, dy = x2 - x1, y2 - y1
            local length = math.sqrt(dx * dx + dy * dy)
            local line = make("Frame", {
                Name = name, AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale((x1 + x2) / 2, (y1 + y2) / 2),
                Size = UDim2.new(length, 0, 0, thickness),
                Rotation = math.deg(math.atan2(dy, dx)),
                BackgroundColor3 = color, BackgroundTransparency = transparency or 0,
                BorderSizePixel = 0, ZIndex = 1,
            }, tree)
            round(line, thickness)
            return line
        end

        local function treeBall(name, x, y, color, size)
            local ball = make("Frame", {
                Name = name, AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(x, y), Size = UDim2.new(0, size, 0, size),
                BackgroundColor3 = color, BackgroundTransparency = 0.06,
                BorderSizePixel = 0, ZIndex = 1,
            }, tree)
            round(ball, 1)
            make("UIStroke", {Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.52}, ball)
            local shine = make("Frame", {Name = "Highlight", Position = UDim2.new(0.22, 0, 0.17, 0), Size = UDim2.new(0.22, 0, 0.22, 0), BackgroundColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 0.18, BorderSizePixel = 0, ZIndex = 1}, ball)
            round(shine, 1)
        end

        local leaf = Color3.fromRGB(42, 137, 78)
        local leafLight = Color3.fromRGB(69, 170, 99)
        local wire = Color3.fromRGB(232, 190, 81)
        -- Visible evergreen body: layered green tiers ensure the tree never looks hollow.
        local function treeTier(name, x, y, w, h, color)
            local tier = make("Frame", {
                Name = name, AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(w, h),
                BackgroundColor3 = color, BackgroundTransparency = 0.03,
                BorderSizePixel = 0, ZIndex = 1,
            }, tree)
            round(tier, 5)
            return tier
        end
        treeTier("EvergreenTopFill", 0.50, 0.27, 0.30, 0.25, Color3.fromRGB(32, 119, 64))
        treeTier("EvergreenMiddleFill", 0.50, 0.48, 0.51, 0.27, Color3.fromRGB(27, 105, 56))
        treeTier("EvergreenBottomFill", 0.50, 0.68, 0.72, 0.28, Color3.fromRGB(22, 91, 48))
        -- Bright branch edges give the filled tiers a recognizable fir-tree silhouette.
        treeLine("TreeLeftTop", 0.50, 0.12, 0.29, 0.39, leafLight, 8, 0.02)
        treeLine("TreeRightTop", 0.50, 0.12, 0.71, 0.39, leafLight, 8, 0.02)
        treeLine("TreeLeftMiddle", 0.50, 0.27, 0.20, 0.59, leaf, 10, 0.02)
        treeLine("TreeRightMiddle", 0.50, 0.27, 0.80, 0.59, leaf, 10, 0.02)
        treeLine("TreeLeftBottom", 0.50, 0.43, 0.10, 0.79, leafLight, 11, 0.02)
        treeLine("TreeRightBottom", 0.50, 0.43, 0.90, 0.79, leafLight, 11, 0.02)
        treeLine("TreeTrunk", 0.50, 0.77, 0.50, 0.94, Color3.fromRGB(150, 94, 53), 10, 0.10)

        -- Gold garlands are made from short angled line segments, not an image.
        local garlands = {
            {0.34,0.31,0.48,0.36},{0.48,0.36,0.64,0.31},
            {0.26,0.48,0.46,0.54},{0.46,0.54,0.70,0.47},
            {0.17,0.66,0.43,0.72},{0.43,0.72,0.79,0.64},
        }
        for i, g in ipairs(garlands) do
            treeLine("GoldGarland" .. i, g[1], g[2], g[3], g[4], wire, 2, 0.12)
        end

        treeBall("RedOrnament1", 0.40, 0.28, Color3.fromRGB(236, 68, 76), 9)
        treeBall("GoldOrnament1", 0.62, 0.35, Color3.fromRGB(255, 210, 89), 8)
        treeBall("BlueOrnament1", 0.28, 0.48, Color3.fromRGB(101, 201, 239), 8)
        treeBall("RedOrnament2", 0.68, 0.51, Color3.fromRGB(236, 68, 76), 10)
        treeBall("GoldOrnament2", 0.42, 0.61, Color3.fromRGB(255, 210, 89), 8)
        treeBall("PurpleOrnament", 0.60, 0.70, Color3.fromRGB(194, 133, 255), 8)
        treeBall("RedOrnament3", 0.22, 0.72, Color3.fromRGB(236, 68, 76), 9)
        treeBall("BlueOrnament2", 0.76, 0.66, Color3.fromRGB(101, 201, 239), 7)
        treeBall("GoldOrnament3", 0.51, 0.43, Color3.fromRGB(255, 210, 89), 7)
        treeBall("RedOrnament4", 0.34, 0.57, Color3.fromRGB(236, 68, 76), 7)

        -- Tiny snow glints around the tree add depth without cluttering the panel.
        for i, flake in ipairs({
            {0.08,0.22,4},{0.88,0.30,3},{0.12,0.43,3},{0.91,0.53,4},
            {0.08,0.68,3},{0.86,0.82,4},{0.28,0.12,3},{0.73,0.15,3},
        }) do
            local snow = make("TextLabel", {
                Name="TreeSnowGlint"..i, BackgroundTransparency=1,
                Position=UDim2.fromScale(flake[1],flake[2]), Size=UDim2.fromOffset(10,10),
                Text="✦", TextColor3=Color3.fromRGB(220,245,255), TextTransparency=0.16,
                TextSize=flake[3]+5, Font=Enum.Font.GothamBold, ZIndex=1,
            }, tree)
        end

        -- Add layered branchlets so the silhouette reads as a fir tree, not three flat triangles.
        local branchlets = {
            {0.43,0.24,0.34,0.32},{0.57,0.24,0.66,0.32},
            {0.39,0.34,0.28,0.43},{0.61,0.34,0.72,0.43},
            {0.34,0.45,0.22,0.55},{0.66,0.45,0.78,0.55},
            {0.29,0.57,0.15,0.69},{0.71,0.57,0.85,0.69},
            {0.25,0.68,0.12,0.77},{0.75,0.68,0.88,0.77},
        }
        for i, b in ipairs(branchlets) do
            treeLine("FirBranchlet"..i,b[1],b[2],b[3],b[4],i%2==0 and leafLight or leaf,4,0.04)
        end

        -- Fine snow dusting on a few branch tips.
        for i, tip in ipairs({
            {0.35,0.31,0.43,0.29},{0.57,0.30,0.65,0.32},
            {0.26,0.46,0.35,0.43},{0.66,0.44,0.74,0.47},
            {0.17,0.63,0.27,0.60},{0.72,0.60,0.82,0.63},
        }) do
            treeLine("SnowOnBranch"..i,tip[1],tip[2],tip[3],tip[4],Color3.fromRGB(218,242,239),2,0.14)
        end

        -- Small multicolour bulbs along the garlands, each with a tiny white glint.
        local bulbs = {
            {0.36,0.32},{0.44,0.35},{0.53,0.35},{0.62,0.32},
            {0.28,0.49},{0.38,0.52},{0.49,0.53},{0.60,0.51},{0.70,0.48},
            {0.19,0.66},{0.31,0.69},{0.43,0.70},{0.56,0.69},{0.68,0.67},{0.79,0.64},
        }
        local bulbColors = {
            Color3.fromRGB(255,75,82), Color3.fromRGB(255,214,94),
            Color3.fromRGB(103,207,255), Color3.fromRGB(255,255,226),
            Color3.fromRGB(208,132,255),
        }
        for i, bulb in ipairs(bulbs) do
            treeBall("GarlandBulb"..i,bulb[1],bulb[2],bulbColors[(i-1)%#bulbColors+1],5)
        end

        -- Layered presents at the foot of the tree.
        local function gift(name,x,y,w,h,base,ribbon)
            local box = make("Frame", {
                Name=name, AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(x,y),
                Size=UDim2.new(0,w,0,h), BackgroundColor3=base, BorderSizePixel=0, ZIndex=1,
            },tree)
            round(box,2)
            make("UIStroke",{Color=Color3.fromRGB(255,235,190),Thickness=1,Transparency=0.35},box)
            make("Frame",{Name="RibbonVertical",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.new(0,3,1,0),BackgroundColor3=ribbon,BorderSizePixel=0,ZIndex=1},box)
            make("Frame",{Name="RibbonHorizontal",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.new(1,0,0,3),BackgroundColor3=ribbon,BorderSizePixel=0,ZIndex=1},box)
            local lid=make("Frame",{Name="Lid",AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,0,1),Size=UDim2.new(1,4,0,4),BackgroundColor3=base:Lerp(Color3.new(1,1,1),0.18),BorderSizePixel=0,ZIndex=1},box)
            round(lid,2)
        end
        gift("PresentRuby",0.30,0.86,19,15,Color3.fromRGB(186,42,55),Color3.fromRGB(255,215,112))
        gift("PresentGold",0.51,0.88,22,17,Color3.fromRGB(229,169,54),Color3.fromRGB(248,247,220))
        gift("PresentBlue",0.72,0.86,18,14,Color3.fromRGB(47,124,177),Color3.fromRGB(255,99,115))

        -- Trunk bark texture, plus a subtle snow base.
        treeLine("TrunkBark1",0.47,0.82,0.47,0.91,Color3.fromRGB(104,62,39),2,0.08)
        treeLine("TrunkBark2",0.53,0.84,0.53,0.92,Color3.fromRGB(194,132,78),2,0.10)
        treeLine("SnowBase",0.18,0.95,0.83,0.95,Color3.fromRGB(207,235,246),3,0.18)

        -- A crisp five-point-style star made from gold strokes with a soft halo.
        local starGlow=make("Frame",{Name="StarGlow",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.075),Size=UDim2.fromOffset(20,20),BackgroundColor3=Color3.fromRGB(255,211,83),BackgroundTransparency=0.76,BorderSizePixel=0,ZIndex=1},tree)
        round(starGlow,1)
        treeLine("StarSlashA", 0.43, 0.075, 0.57, 0.075, Color3.fromRGB(255, 224, 126), 3, 0)
        treeLine("StarSlashB", 0.50, 0.025, 0.50, 0.125, Color3.fromRGB(255, 224, 126), 3, 0)
        treeLine("StarSlashC", 0.455, 0.035, 0.545, 0.115, Color3.fromRGB(255, 224, 126), 2, 0)
        treeLine("StarSlashD", 0.545, 0.035, 0.455, 0.115, Color3.fromRGB(255, 224, 126), 2, 0)
    end

    local header = make("Frame", {
        Name="Header", Size=UDim2.new(1,0,0,44), BackgroundColor3=COLORS.Window,
        BackgroundTransparency=false and 1 or 0,
        BorderSizePixel=0, ClipsDescendants=true,
    }, root)
    -- The header overlays the window's top edge; round it in every theme so
    -- Modern and Script cannot cover the rounded top corners of the window.
    round(header, cornerRadius(15, 4))
        local seasonalHeader = ACTIVE_THEME == "Orange" or ACTIVE_THEME == "White"
    -- Dedicated top-strip drag surface. It stops before the minimize/opacity/close controls.
    local dragHandle = make("Frame", {
        Name = "HeaderDragHandle", Position = UDim2.new(0, 0, 0, 0),
        Size = UDim2.new(1, -112, 1, 0), BackgroundTransparency = 1,
        BorderSizePixel = 0, Active = true, ZIndex = 1,
    }, header)
    -- Reserve a dedicated brand lane on the left and a control lane on the right.
    -- This prevents the theme logo, opacity orb, minimize, and close controls from overlapping.
    local titleLeft = (ACTIVE_THEME == "Modern" or ACTIVE_THEME == "Script" or false or ACTIVE_THEME == "Orbit" or ACTIVE_THEME == "Clock") and 46 or (ACTIVE_THEME == "Orange" and 46 or (ACTIVE_THEME == "White" and 42 or 12))
    local title = label(header, options.Name or "Zynz", {Size=UDim2.new(1, -(titleLeft + 116), 1, 0), Position=UDim2.new(0,titleLeft,0,0), MaxTextSize=18, MinTextSize=9})
    if ACTIVE_THEME == "Script" then
        title.Font = Enum.Font.SciFi
        title.TextColor3 = COLORS.Aura
    end
    title.Font = false and Enum.Font.ArialBold or Enum.Font.GothamBold
    if ACTIVE_THEME == "Modern" or ACTIVE_THEME == "Script" or false or ACTIVE_THEME == "Orbit" or ACTIVE_THEME == "Clock" then
        title.Position = UDim2.new(0, 46, 0, 2)
        title.Size = UDim2.new(1, -190, 0, 25)
        if false then
            title.Font = Enum.Font.GothamBlack
            title.TextColor3 = Color3.fromRGB(248, 239, 229)
            title.TextSize = 16
        elseif ACTIVE_THEME == "Script" then
            title.Font = Enum.Font.SciFi
            title.TextColor3 = COLORS.Aura
        elseif ACTIVE_THEME == "Clock" then
            title.Font = Enum.Font.Garamond
            title.TextColor3 = COLORS.Accent
            title.TextSize = 18
        end

        local badgeColor = COLORS.Component
        local badgeStrokeColor = COLORS.Accent
        local badgeLetterColor = COLORS.Accent
        local slashColor = Color3.new(COLORS.Aura.R / 5, COLORS.Aura.G / 5, COLORS.Aura.B / 5)
        local letter = ACTIVE_THEME == "Clock" and "XII" or (ACTIVE_THEME == "Modern" and "M" or (ACTIVE_THEME == "Script" and "S" or (ACTIVE_THEME == "Orbit" and "O" or "C")))
        local brand = make("Frame", {
            Name="ThemeBrandBadge", Position=UDim2.new(0,10,0,9), Size=UDim2.fromOffset(27,27),
            BackgroundColor3=badgeColor, BorderSizePixel=0, ZIndex=3,
        }, header)
        round(brand, 7)
        make("UIStroke", {Color=badgeStrokeColor, Thickness=1.3, Transparency=0.18}, brand)
        local brandSlash = make("Frame", {Name="BrandSlash", AnchorPoint=Vector2.new(0.5,0.5),
            Position=UDim2.fromScale(0.5,0.5), Size=UDim2.new(0,2,0,19), Rotation=25,
            BackgroundColor3=slashColor, BorderSizePixel=0, ZIndex=4}, brand)
        brandSlash.Visible = ACTIVE_THEME ~= "Clock"
        local brandLetter = label(brand, letter, {Size=UDim2.fromScale(1,1), TextXAlignment=Enum.TextXAlignment.Center,
            TextColor3=badgeLetterColor, MaxTextSize=17, MinTextSize=12})
        brandLetter.Font = ACTIVE_THEME == "Clock" and Enum.Font.Garamond or Enum.Font.GothamBlack
        if ACTIVE_THEME == "Clock" then brandLetter.TextSize = 10 end
        brandLetter.ZIndex = 5

        local subline = label(header, ACTIVE_THEME == "Clock" and "CLOCKWORK ONLINE" or "SYSTEM ONLINE", {
            Name="ThemeHeaderStatus", Position=UDim2.new(0,47,0,25), Size=UDim2.new(0,140,0,12),
            TextXAlignment=Enum.TextXAlignment.Left, TextColor3=COLORS.Muted,
            MaxTextSize=7, MinTextSize=6,
        })
        subline.Font = Enum.Font.Code
        local statusDot = make("Frame", {Name="ThemeStatusDot", Position=UDim2.new(0,0,0.5,-2),
            Size=UDim2.fromOffset(4,4), BackgroundColor3=COLORS.Accent, BorderSizePixel=0}, subline)
        round(statusDot, 4)
        subline.Text = ACTIVE_THEME == "Clock" and "   CLOCKWORK ONLINE" or "   SYSTEM ONLINE"
    end

    if false then
        -- These are the actual visible moving header animations: Crimson above,
        -- green below. Their tracks move in opposite directions.
        local function createContrastHeaderRail(name, y, color, startsLeft)
            local rail = make("Frame", {
                Name=name, Position=UDim2.new(0,15,0,y),
                Size=UDim2.new(1,-30,0,3), BackgroundTransparency=1,
                BorderSizePixel=0, ClipsDescendants=true, ZIndex=6,
            }, header)
            round(rail, 3)
            local track = make("Frame", {
                Name=name.."Track", Size=UDim2.new(2,0,1,0),
                Position=UDim2.new(startsLeft and 0 or -1,0,0,0),
                BackgroundTransparency=1, BorderSizePixel=0, ZIndex=6,
            }, rail)
            for copy=0,1 do
                for i=-1,23 do
                    local slash = make("Frame", {
                        Name="MovingColorSlash"..copy.."_"..i,
                        AnchorPoint=Vector2.new(0.5,0.5),
                        Position=UDim2.new(copy*0.5+(i/23)*0.5,0,0.5,0),
                        Size=UDim2.new(0,7,0,7), Rotation=45,
                        BackgroundColor3=color, BorderSizePixel=0, ZIndex=7,
                    }, track)
                    round(slash, 7)
                end
            end
            task.spawn(function()
                while rail.Parent do
                    local fromX = startsLeft and 0 or -1
                    local toX = startsLeft and -1 or 0
                    track.Position = UDim2.new(fromX,0,0,0)
                    local tween = TweenService:Create(track, TweenInfo.new(5.2,Enum.EasingStyle.Linear),
                        {Position=UDim2.new(toX,0,0,0)})
                    tween:Play()
                    tween.Completed:Wait()
                end
            end)
        end
        createContrastHeaderRail("ContrastHeaderCrimsonAnimation", 1, Color3.fromRGB(220,20,60), true)
        createContrastHeaderRail("ContrastHeaderGreenAnimation", 38, Color3.fromRGB(34,197,94), false)
    end
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextTruncate = Enum.TextTruncate.AtEnd
    if false then title.TextColor3 = Color3.fromRGB(255,255,255) end
    -- Make the title an explicit active drag target. Its bounds stop before the window controls.
    title.Active = false -- clicks pass through to the dedicated header drag surface
    title.Selectable = false
    if ACTIVE_THEME == "Orange" then
        -- Tiny script-drawn pumpkin badge in the header; no external image/asset ID.
        local badge = make("Frame", {Name="OrangePumpkinBadge", BackgroundColor3=Color3.fromRGB(245,112,31), BorderSizePixel=0,
            Size=UDim2.new(0,23,0,20), Position=UDim2.new(0,10,0,12), ZIndex=2}, header)
        round(badge, 8)
        make("UIStroke", {Color=Color3.fromRGB(255,177,79), Thickness=1, Transparency=0.12}, badge)
        local badgeStem = make("Frame", {Name="PumpkinBadgeStem", BackgroundColor3=Color3.fromRGB(76,133,58), BorderSizePixel=0,
            Size=UDim2.new(0,5,0,7), Position=UDim2.new(0.43,0,0,-4), Rotation=8, ZIndex=2}, badge)
        round(badgeStem, 2)
        for i, x in ipairs({0.28,0.50,0.72}) do
            local rib = make("Frame", {Name="BadgeRib"..i, BackgroundColor3=Color3.fromRGB(255,177,79), BackgroundTransparency=0.38,
                BorderSizePixel=0, Size=UDim2.new(0,3,0.76,0), Position=UDim2.new(x,-1.5,0.12,0), ZIndex=2}, badge)
            round(rib, 2)
        end
        local seasonalMark = label(header, "☾", {Name="OrangeMark", Size=UDim2.new(0,16,1,0), Position=UDim2.new(0,34,0,0), TextXAlignment=Enum.TextXAlignment.Center, TextColor3=COLORS.Accent, MaxTextSize=14, MinTextSize=8})
        seasonalMark.Font = Enum.Font.GothamBold
    elseif ACTIVE_THEME == "White" then
        -- Script-drawn White tree is placed behind the window content; header uses a text-only snowflake.
        local seasonalMark = label(header, "❄", {Name="WhiteMark", Size=UDim2.new(0,26,1,0), Position=UDim2.new(0,10,0,0), TextXAlignment=Enum.TextXAlignment.Center, TextColor3=COLORS.Accent, MaxTextSize=18, MinTextSize=8})
        seasonalMark.Font = Enum.Font.GothamBold
    end
    local minimize = make("TextButton", {Name="Minimize", Text="−", Font=Enum.Font.GothamBold, TextSize=18, TextColor3=COLORS.Text, BackgroundColor3=COLORS.Component, BorderSizePixel=0, Size=UDim2.new(0,32,0,32), Position=UDim2.new(1,-72,0,6), AutoButtonColor=false}, header)
    round(minimize, cornerRadius(9, 3))
    bindOrbitShockwave(minimize)
    if false then
                minimize.Font = Enum.Font.ArialBold
        minimize.TextColor3 = Color3.fromRGB(0,0,0)
        minimize.BackgroundColor3 = Color3.fromRGB(211,211,211)
        minimize:SetAttribute("ZynzThemeRole_BackgroundColor3", nil)
        make("UIStroke", {Color=Color3.fromRGB(255,255,255), Thickness=1}, minimize)
    end
    local close = make("TextButton", {Name="Close", Text="×", Font=Enum.Font.GothamBold, TextSize=18, TextColor3=COLORS.Text, BackgroundColor3=COLORS.Component, BorderSizePixel=0, Size=UDim2.new(0,32,0,32), Position=UDim2.new(1,-36,0,6), AutoButtonColor=false}, header)
    round(close, cornerRadius(9, 3))
    bindOrbitShockwave(close)

    -- Theme-specific opacity orb beside the minimize/delete controls.
    -- The orb starts at 0.4 transparency; clicking it makes selected shell panels translucent.
    local opacityOrb = make("TextButton", {
        Name="OpacityOrb", Text="", AutoButtonColor=false,
        AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(1,-128,0,22),
        Size=UDim2.fromOffset(17,17), BackgroundColor3=COLORS.Accent,
        BackgroundTransparency=0.4, BorderSizePixel=0, ZIndex=12,
    }, header)
    local orbCorner = round(opacityOrb, 9)
    bindOrbitShockwave(opacityOrb)
    local orbStroke = make("UIStroke", {Color=COLORS.Line, Thickness=1.25, Transparency=0.12}, opacityOrb)
    local orbGradient = make("UIGradient", {Rotation=45, Color=ColorSequence.new(COLORS.Accent, COLORS.Component)}, opacityOrb)
    if false then
        opacityOrb.Size = UDim2.fromOffset(15,15)
        opacityOrb.BackgroundColor3 = Color3.fromRGB(42,42,48)
        orbGradient.Enabled = false
        orbStroke.Color = Color3.fromRGB(255,255,255)
    elseif ACTIVE_THEME == "Orange" then
        opacityOrb.Text = "•"
        opacityOrb.TextColor3 = Color3.fromRGB(255,180,65)
        opacityOrb.TextSize = 15
        opacityOrb.BackgroundColor3 = Color3.fromRGB(67,28,91)
        orbStroke.Color = Color3.fromRGB(255,126,36)
    elseif ACTIVE_THEME == "White" then
        opacityOrb.BackgroundColor3 = Color3.fromRGB(190,42,55)
        orbStroke.Color = Color3.fromRGB(240,198,92)
        make("Frame", {Name="OrbShine", AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.31,0.28), Size=UDim2.fromScale(0.23,0.23), BackgroundColor3=Color3.fromRGB(255,255,255), BackgroundTransparency=0.1, BorderSizePixel=0, ZIndex=13}, opacityOrb)
    elseif ACTIVE_THEME == "Modern" then
        orbStroke.Color = Color3.fromRGB(0, 225, 255)
        orbGradient.Color = ColorSequence.new(Color3.fromRGB(0, 238, 255), Color3.fromRGB(0, 67, 112))
    end
    -- The header orb cycles the THEME BACKGROUND ARTWORK through three levels:
    -- darker -> brighter -> original artwork, then repeats. The window shell,
    -- header, tabs, and controls are deliberately excluded from this effect.
    local backgroundCycle = 0
    local artworkColorRecords = {}
    local artworkGradientRecords = {}
    local seenArtworkObjects = {}

    local function addArtworkObject(object)
        if not object or seenArtworkObjects[object] then return end
        seenArtworkObjects[object] = true

        if object:IsA("GuiObject") and object.BackgroundTransparency < 1 then
            table.insert(artworkColorRecords, {
                Object = object,
                Property = "BackgroundColor3",
                Original = object.BackgroundColor3,
            })
        end
        if object:IsA("ImageLabel") or object:IsA("ImageButton") then
            table.insert(artworkColorRecords, {
                Object = object,
                Property = "ImageColor3",
                Original = object.ImageColor3,
            })
        elseif object:IsA("UIStroke") then
            table.insert(artworkColorRecords, {
                Object = object,
                Property = "Color",
                Original = object.Color,
            })
        elseif object:IsA("UIGradient") then
            table.insert(artworkGradientRecords, {
                Object = object,
                Original = object.Color,
            })
        end
    end

    local function collectArtworkTree(instance)
        addArtworkObject(instance)
        for _, descendant in ipairs(instance:GetDescendants()) do
            addArtworkObject(descendant)
        end
    end

    -- At this point the theme artwork has been created, while the tab/content
    -- controls have not. Capture every direct background scene under the window,
    -- including scenes named Atmosphere/Orbit/Modern rather than "Background".
    -- Explicitly exclude the header and non-visual root adornments.
    for _, child in ipairs(root:GetChildren()) do
        if child ~= header and child:IsA("GuiObject") then
            collectArtworkTree(child)
        end
    end

    local function tintColor(color, factor)
        return Color3.new(
            math.clamp(color.R * factor, 0, 1),
            math.clamp(color.G * factor, 0, 1),
            math.clamp(color.B * factor, 0, 1)
        )
    end

    local function tintSequence(sequence, factor)
        local keypoints = {}
        for _, keypoint in ipairs(sequence.Keypoints) do
            table.insert(keypoints, ColorSequenceKeypoint.new(
                keypoint.Time,
                tintColor(keypoint.Value, factor)
            ))
        end
        return ColorSequence.new(keypoints)
    end

    local function setArtworkBrightness(factor)
        for _, record in ipairs(artworkColorRecords) do
            local object = record.Object
            if object and object.Parent then
                TweenService:Create(object, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    [record.Property] = tintColor(record.Original, factor),
                }):Play()
            end
        end
        for _, record in ipairs(artworkGradientRecords) do
            local object = record.Object
            if object and object.Parent then
                object.Color = tintSequence(record.Original, factor)
            end
        end
    end

    local function setBackgroundCycle(nextState)
        backgroundCycle = nextState
        local brightness = backgroundCycle == 1 and 0.38
            or (backgroundCycle == 2 and 1.35 or 1)
        setArtworkBrightness(brightness)

        local orbColors = {
            COLORS.Accent:Lerp(Color3.new(0, 0, 0), 0.10),
            COLORS.Accent:Lerp(Color3.new(1, 1, 1), 0.12),
            COLORS.Accent,
        }
        TweenService:Create(opacityOrb, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = orbColors[backgroundCycle + 1],
            BackgroundTransparency = 0.12,
            Size = UDim2.fromOffset(backgroundCycle == 0 and 17 or 19, backgroundCycle == 0 and 17 or 19),
        }):Play()
        TweenService:Create(orbStroke, TweenInfo.new(0.16), {
            Transparency = backgroundCycle == 0 and 0.12 or 0,
            Thickness = backgroundCycle == 0 and 1.25 or 1.7,
        }):Play()
    end

    opacityOrb.Activated:Connect(function()
        setBackgroundCycle((backgroundCycle + 1) % 3)
    end)

    -- Library settings shortcut: sits to the left of the opacity orb and minimize button.
    local settingsIsActive = false
    local settingsButton = make("TextButton", {
        Name="LibrarySettingsButton", Text="⚙", Font=Enum.Font.GothamBold, TextSize=16,
        TextColor3=COLORS.Text, BackgroundColor3=COLORS.Component,
        BackgroundTransparency=0.08, BorderSizePixel=0, AutoButtonColor=false,
        Size=UDim2.fromOffset(28,32), Position=UDim2.new(1,-108,0,6), ZIndex=12,
    }, header)
    round(settingsButton, cornerRadius(9, 3))
    local settingsButtonStroke = make("UIStroke", {Color=COLORS.Line, Thickness=1, Transparency=0.48}, settingsButton)
    settingsButton.MouseEnter:Connect(function()
        TweenService:Create(settingsButton, TweenInfo.new(0.12), {BackgroundColor3=COLORS.ComponentHover}):Play()
        TweenService:Create(settingsButtonStroke, TweenInfo.new(0.12), {Color=COLORS.Accent, Transparency=0.12}):Play()
    end)
    settingsButton.MouseLeave:Connect(function()
        TweenService:Create(settingsButton, TweenInfo.new(0.12), {BackgroundColor3=settingsIsActive and COLORS.Accent or COLORS.Component}):Play()
        TweenService:Create(settingsButtonStroke, TweenInfo.new(0.12), {Color=COLORS.Line, Transparency=0.48}):Play()
    end)
    if false then close.Font = Enum.Font.ArialBold; close.TextColor3 = Color3.fromRGB(238,238,242); make("UIStroke", {Color=Color3.fromRGB(90,90,100), Thickness=1}, close) end
    local minimizeStroke = make("UIStroke", {Color=COLORS.Line, Thickness=1, Transparency=0.55}, minimize)
    local closeStroke = make("UIStroke", {Color=COLORS.Line, Thickness=1, Transparency=0.55}, close)
    local function styleHeaderControl(button, stroke, isClose)
        button.MouseEnter:Connect(function()
            local hoverColor = isClose and Color3.fromRGB(190, 55, 68) or COLORS.ComponentHover
            if false and button == minimize then hoverColor = Color3.fromRGB(232,232,232) end
            TweenService:Create(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3=hoverColor}):Play()
            TweenService:Create(stroke, TweenInfo.new(0.12), {Color=isClose and Color3.fromRGB(255, 120, 130) or (false and Color3.fromRGB(255,255,255) or COLORS.Accent), Transparency=0.05}):Play()
        end)
        button.MouseLeave:Connect(function()
            local baseColor = COLORS.Component
            if false and button == minimize then baseColor = Color3.fromRGB(211,211,211) end
            TweenService:Create(button, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundColor3=baseColor}):Play()
            TweenService:Create(stroke, TweenInfo.new(0.14), {Color=false and button == minimize and Color3.fromRGB(255,255,255) or COLORS.Line, Transparency=0.55}):Play()
        end)
    end
    styleHeaderControl(minimize, minimizeStroke, false)
    styleHeaderControl(close, closeStroke, true)

    -- Subtle accent separator under the title bar.
    local headerLine = make("Frame", {Name="HeaderAccent", Position=ACTIVE_THEME == "Default" and UDim2.new(0,0,0,0) or UDim2.new(0,12,0,43), Size=ACTIVE_THEME == "Default" and UDim2.new(1,0,0,3) or UDim2.new(1,-24,0,1), BackgroundColor3=ACTIVE_THEME == "Default" and Color3.fromRGB(255,255,255) or COLORS.Accent, BackgroundTransparency=ACTIVE_THEME == "Default" and 0 or (ACTIVE_THEME == "Modern" and 0.12 or 0.25), BorderSizePixel=0}, root)
    local rainbowHeaderGradient = make("UIGradient", {Rotation=0, Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255,255,255)),
        ColorSequenceKeypoint.new(0.16, Color3.fromRGB(255,0,0)),
        ColorSequenceKeypoint.new(0.30, Color3.fromRGB(255,153,0)),
        ColorSequenceKeypoint.new(0.43, Color3.fromRGB(255,255,0)),
        ColorSequenceKeypoint.new(0.57, Color3.fromRGB(0,255,0)),
        ColorSequenceKeypoint.new(0.70, Color3.fromRGB(0,255,255)),
        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(0,102,255)),
        ColorSequenceKeypoint.new(0.93, Color3.fromRGB(153,0,255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255,255,255)),
    }), Enabled=ACTIVE_THEME == "Default"}, headerLine)
    if false then
        headerLine.BackgroundTransparency = 0.08
        local headerLineGradient = make("UIGradient", {Rotation=0, Color=ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(65,65,70)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(145,145,150)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(65,65,70)),
        })}, headerLine)
    end

    content = make("Frame", {Name="Content", Position=UDim2.new(0,10,0,50), Size=UDim2.new(1,-20,1,-60), BackgroundTransparency=1}, root)
    page = make("Frame", {Name="Page", Position=UDim2.new(0,0,0,0), Size=UDim2.new(1,-(tabWidth()+8),1,0), BackgroundTransparency=1}, content)
    local pages = make("Folder", {Name="Pages"}, page)
    tabList = make("ScrollingFrame", {Name="Tabs", AnchorPoint=Vector2.new(1,0), Position=UDim2.new(1,-4,0,0), Size=UDim2.new(0,tabWidth(),1,0), BackgroundColor3=COLORS.Component, BackgroundTransparency=0, BorderSizePixel=0, ClipsDescendants=true, ScrollBarThickness=4, ScrollBarImageColor3=COLORS.Line, ScrollingDirection=Enum.ScrollingDirection.Y, ScrollingEnabled=true, Active=true, ElasticBehavior=Enum.ElasticBehavior.Always, CanvasPosition=Vector2.new(0,0), CanvasSize=UDim2.new(0,0,0,0), AutomaticCanvasSize=Enum.AutomaticSize.None}, content)
    round(tabList, cornerRadius(11, 3))
    make("UIStroke", {Name="TabRailStroke", Color=COLORS.Line:Lerp(COLORS.Text, 0.30), Thickness=1.35, Transparency=0.08}, tabList)
    tabListLayout = make("UIListLayout", {Padding=UDim.new(0,5), SortOrder=Enum.SortOrder.LayoutOrder}, tabList)
    tabListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        if windowType == "Up" or windowType == "Down" then
            local availableWidth = math.max(1, content.AbsoluteSize.X - 8)
            -- Fit the viewport to the tabs that exist. If they overflow, only
            -- this tab rail scrolls instead of reserving a wide empty overlay.
            local fittedWidth = math.min(availableWidth, math.max(1, tabListLayout.AbsoluteContentSize.X + 10))
            tabList.Size = UDim2.new(0, fittedWidth, 0, rowHeight() + 12)
            tabList.AnchorPoint = Vector2.new(0, windowType == "Down" and 1 or 0)
            tabList.Position = UDim2.new(0, 4, windowType == "Down" and 1 or 0, windowType == "Down" and -4 or 4)
            tabList.CanvasSize = UDim2.new(0,tabListLayout.AbsoluteContentSize.X + 10,0,0)
        else
            tabList.CanvasSize = UDim2.new(0,0,0,tabListLayout.AbsoluteContentSize.Y + 12)
        end
    end)
    applyWindowType(windowType, false)
    make("UIPadding", {PaddingTop=UDim.new(0,6), PaddingLeft=UDim.new(0,5), PaddingRight=UDim.new(0,5), PaddingBottom=UDim.new(0,6)}, tabList)

    -- The minimized chip lives in PlayerGui at a low DisplayOrder so Roblox HUD elements
    -- can render above it. The full window stays in the executor UI container.
    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local oldRestoreGui = playerGui:FindFirstChild("ZynzMinimizedUI")
    if oldRestoreGui then oldRestoreGui:Destroy() end
    local restoreGui = make("ScreenGui", {
        Name = "ZynzMinimizedUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 100000,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
    }, playerGui)
    local restore = make("TextButton", {Name="RestoreZynz", Text="", Font=Enum.Font.GothamBlack,
        TextColor3=COLORS.Text, TextTransparency=1, TextStrokeTransparency=1,
        TextSize=18, TextScaled=false, BackgroundColor3=COLORS.Component,
        BackgroundTransparency=0, BorderSizePixel=0, Visible=false, Size=UDim2.new(0,42,0,42),
        Position=UDim2.new(0,14,0.5,-21), AutoButtonColor=false, Active=true, ZIndex=100}, restoreGui)
    round(restore, 7)
    local restoreStroke = make("UIStroke", {Color=COLORS.Line, Thickness=1.2, Transparency=0.12}, restore)
    local minimizeTransparency = 0
    local restoreArt
    local restoreLabel
    local restoreBaseColor = COLORS.Component

    local function refreshMinimizeAppearance()
        if restoreArt and restoreArt.Parent then restoreArt:Destroy() end
        if restoreLabel and restoreLabel.Parent then restoreLabel:Destroy() end
        local oldGradient = restore:FindFirstChildOfClass("UIGradient")
        if oldGradient then oldGradient:Destroy() end
        local oldCorner = restore:FindFirstChildOfClass("UICorner")
        if oldCorner then oldCorner:Destroy() end

        restoreBaseColor = COLORS.Component
        restore.BackgroundColor3 = restoreBaseColor
        restore.BackgroundTransparency = 0
        restoreStroke.Color = COLORS.Line
        restoreStroke.Thickness = 1.25
        restoreStroke.Transparency = 0.08
        restoreLabel = nil

        local art = make("Frame", {
            Name="MinimizeThemeArt", BackgroundTransparency=1, BorderSizePixel=0,
            Position=UDim2.fromScale(0,0), Size=UDim2.fromScale(1,1),
            ClipsDescendants=true, ZIndex=101,
        }, restore)
        restoreArt = art

        local function panel(name, x, y, w, h, color, transparency, radius)
            local obj = make("Frame", {
                Name=name, Position=UDim2.fromScale(x,y), Size=UDim2.fromScale(w,h),
                BackgroundColor3=color or COLORS.Accent,
                BackgroundTransparency=transparency == nil and 0 or transparency,
                BorderSizePixel=0, ZIndex=102,
            }, art)
            if radius then round(obj, radius) end
            return obj
        end
        local function ring(name, x, y, w, h, color, thickness, transparency)
            local obj = panel(name,x,y,w,h,COLORS.Component,1,100)
            make("UIStroke", {
                Color=color or COLORS.Accent,
                Thickness=thickness or 1,
                Transparency=transparency or 0,
            }, obj)
            return obj
        end
        local function dot(name, x, y, size, color)
            return panel(name,x,y,size,size,color or COLORS.Accent,0,size*30)
        end
        local function line(name, x, y, w, h, rotation, color, transparency)
            local obj = panel(name,x,y,w,h,color or COLORS.Accent,transparency or 0,2)
            obj.AnchorPoint = Vector2.new(0.5,0.5)
            obj.Rotation = rotation or 0
            return obj
        end

        local cornerRadiusForTheme = ACTIVE_THEME == "Default" and 2 or 10
        if ACTIVE_THEME == "Clock" or ACTIVE_THEME == "Orbit" then
            cornerRadiusForTheme = 24
        elseif ACTIVE_THEME == "Script" then
            cornerRadiusForTheme = 8
        end
        round(restore, cornerRadiusForTheme)

        if ACTIVE_THEME == "Default" then
            restoreBaseColor = COLORS.Window
            restore.BackgroundColor3 = restoreBaseColor
            restoreStroke.Color = COLORS.Line
            restoreStroke.Thickness = 1.35
            -- Classic framed tile with a clear inner bevel and four corner caps.
            panel("DefaultTopRail",0.08,0.08,0.84,0.045,COLORS.Text,0.05,2)
            panel("DefaultBottomRail",0.08,0.875,0.84,0.035,COLORS.Line,0.08,2)
            panel("DefaultLeftRail",0.08,0.13,0.035,0.72,COLORS.Line,0.12,2)
            panel("DefaultRightRail",0.885,0.13,0.035,0.72,COLORS.Line,0.12,2)
            ring("DefaultInnerFrame",0.17,0.17,0.66,0.66,COLORS.Text,0.7,0.58)
            for i=1,4 do
                local x = (i==1 or i==3) and 0.12 or 0.82
                local y = (i<=2) and 0.12 or 0.82
                panel("DefaultCornerCap"..i,x,y,0.06,0.06,COLORS.Text,0.02,2)
            end
            panel("DefaultTopGlint",0.22,0.205,0.56,0.018,COLORS.Text,0.72,2)
            ring("DefaultOuterBevel",0.035,0.035,0.93,0.93,COLORS.Text,0.65,0.68)
            panel("DefaultCenterPlate",0.29,0.29,0.42,0.42,COLORS.Component,0.72,4)
            ring("DefaultCenterPlateLine",0.29,0.29,0.42,0.42,COLORS.Line,0.7,0.28)
            panel("DefaultSideMarkL",0.205,0.46,0.07,0.025,COLORS.Accent,0.12,2)
            panel("DefaultSideMarkR",0.725,0.46,0.07,0.025,COLORS.Accent,0.12,2)

        elseif ACTIVE_THEME == "Modern" then
            restoreBaseColor = COLORS.Window
            restore.BackgroundColor3 = restoreBaseColor
            restoreStroke.Color = COLORS.Accent
            restoreStroke.Thickness = 1.8
            restoreStroke.Transparency = 0.02
            make("UIGradient", {
                Rotation=45,
                Color=ColorSequence.new(COLORS.Component, COLORS.Window),
            }, restore)
            -- Larger tilted glass chassis gives Modern a distinct silhouette.
            local modernDiamond = panel("ModernDiamondChassis",0.205,0.205,0.59,0.59,COLORS.Component,1,8)
            modernDiamond.Rotation = 45
            make("UIStroke",{Color=COLORS.Aura,Thickness=1.35,Transparency=0.12},modernDiamond)
            local modernCore = panel("ModernCoreFrame",0.17,0.17,0.66,0.66,COLORS.Component,1,8)
            make("UIStroke",{Color=COLORS.Accent,Thickness=0.8,Transparency=0.28},modernCore)
            ring("ModernOuterGlass",0.045,0.045,0.91,0.91,COLORS.Aura,1.15,0.22)
            ring("ModernInsetGlass",0.12,0.12,0.76,0.76,COLORS.Accent,0.8,0.36)
            panel("ModernTopGlow",0.19,0.13,0.62,0.035,COLORS.Aura,0.12,3)
            panel("ModernBottomGlow",0.27,0.84,0.46,0.018,COLORS.Accent,0.34,3)
            -- Four precision corner brackets.
            for i=1,4 do
                local x = (i==1 or i==3) and 0.15 or 0.79
                local y = (i<=2) and 0.22 or 0.72
                panel("ModernBracketH"..i,x,y,0.06,0.025,COLORS.Accent,0.04,2)
                panel("ModernBracketV"..i,x,y,0.025,0.06,COLORS.Accent,0.04,2)
            end
            dot("ModernStatusA",0.23,0.70,0.045,COLORS.Aura)
            dot("ModernStatusB",0.72,0.23,0.045,COLORS.Aura)
            local modernCoreDiamond = panel("ModernCoreDiamond",0.365,0.365,0.27,0.27,COLORS.Component,1,5)
            modernCoreDiamond.Rotation = 45
            make("UIStroke",{Color=COLORS.Aura,Thickness=1.1,Transparency=0.08},modernCoreDiamond)
            ring("ModernCoreInset",0.345,0.345,0.31,0.31,COLORS.Text,0.55,0.62)
            panel("ModernTopAccent",0.39,0.255,0.22,0.018,COLORS.Text,0.28,2)
            panel("ModernBottomAccent",0.39,0.727,0.22,0.018,COLORS.Text,0.45,2)

        elseif ACTIVE_THEME == "Script" then
            restoreBaseColor = COLORS.Window
            restore.BackgroundColor3 = restoreBaseColor
            restoreStroke.Color = COLORS.Accent
            restoreStroke.Thickness = 1.7
            ring("ScriptInnerFrame",0.08,0.08,0.84,0.84,COLORS.Accent,1.15,0.18)
            -- Distinct angular circuit chassis and connected traces.
            panel("ScriptCornerTopLeftH",0.10,0.13,0.23,0.035,COLORS.Aura,0.02,2)
            panel("ScriptCornerTopLeftV",0.10,0.13,0.035,0.20,COLORS.Aura,0.02,2)
            panel("ScriptCornerBottomRightH",0.67,0.83,0.23,0.035,COLORS.Aura,0.02,2)
            panel("ScriptCornerBottomRightV",0.865,0.65,0.035,0.215,COLORS.Aura,0.02,2)
            -- Circuit traces are routed as connected horizontal/vertical segments.
            panel("ScriptTraceTop",0.18,0.20,0.48,0.025,COLORS.Accent,0.12,2)
            panel("ScriptTraceLeft",0.18,0.20,0.025,0.23,COLORS.Accent,0.12,2)
            panel("ScriptTraceRight",0.66,0.20,0.025,0.20,COLORS.Accent,0.12,2)
            panel("ScriptTraceMid",0.33,0.72,0.49,0.025,COLORS.Accent,0.12,2)
            panel("ScriptTraceDrop",0.33,0.56,0.025,0.17,COLORS.Accent,0.12,2)
            line("ScriptTraceDiagonal",0.64,0.44,0.22,0.025,-35,COLORS.Aura,0.12)
            for i=1,5 do
                dot("ScriptNode"..i,
                    ({0.15,0.63,0.63,0.30,0.82})[i],
                    ({0.17,0.17,0.72,0.72,0.43})[i],
                    0.075,COLORS.Aura)
            end
            panel("ScriptTopGlow",0.25,0.11,0.50,0.025,COLORS.Aura,0.18,2)
            ring("ScriptCorePlate",0.285,0.285,0.43,0.43,COLORS.Aura,1.0,0.22)
            panel("ScriptCoreBack",0.36,0.36,0.28,0.28,COLORS.Component,0.48,3)
            panel("ScriptTraceLower",0.18,0.82,0.20,0.025,COLORS.Accent,0.08,2)
            panel("ScriptTraceUpperRight",0.80,0.20,0.06,0.025,COLORS.Accent,0.08,2)
            dot("ScriptPortA",0.145,0.79,0.055,COLORS.Aura)
            dot("ScriptPortB",0.80,0.145,0.055,COLORS.Aura)

        elseif ACTIVE_THEME == "Orbit" then
            restoreBaseColor = COLORS.Window
            restore.BackgroundColor3 = restoreBaseColor
            restoreStroke.Color = COLORS.Accent
            restoreStroke.Thickness = 1.65
            ring("OrbitOuterRing",0.045,0.30,0.91,0.40,COLORS.Aura,1.8,0.02).Rotation = -34
            ring("OrbitInnerRing",0.17,0.075,0.66,0.85,COLORS.Accent,1.25,0.12).Rotation = 34
            ring("OrbitEquator",0.11,0.37,0.78,0.26,COLORS.Text,0.8,0.42).Rotation = -18
            ring("OrbitCoreHalo",0.30,0.30,0.40,0.40,COLORS.Aura,0.8,0.45)
            -- Planet with a fine atmospheric rim and a small moon.
            dot("OrbitPlanetShadow",0.64,0.28,0.24,COLORS.Window)
            dot("OrbitPlanetRim",0.65,0.29,0.21,COLORS.Aura)
            dot("OrbitPlanet",0.675,0.315,0.16,COLORS.Accent)
            panel("OrbitPlanetGlint",0.705,0.34,0.055,0.018,COLORS.Text,0.18,2)
            dot("OrbitMoon",0.13,0.68,0.075,COLORS.Aura)
            dot("OrbitStarA",0.22,0.18,0.055,COLORS.Text)
            dot("OrbitStarB",0.79,0.76,0.045,COLORS.Text)
            dot("OrbitStarC",0.82,0.20,0.035,COLORS.Aura)
            line("OrbitStarRayA",0.20,0.12,0.10,0.018,0,COLORS.Text,0.12)
            line("OrbitStarRayB",0.25,0.075,0.018,0.10,0,COLORS.Text,0.12)
            ring("OrbitOuterHalo",0.075,0.075,0.85,0.85,COLORS.Text,0.65,0.68)
            ring("OrbitPlanetAtmosphere",0.615,0.255,0.29,0.29,COLORS.Text,0.75,0.34)
            line("OrbitTrailA",0.12,0.57,0.18,0.018,-28,COLORS.Aura,0.12)
            line("OrbitTrailB",0.70,0.62,0.17,0.018,-28,COLORS.Aura,0.12)
            dot("OrbitSatellite",0.79,0.49,0.045,COLORS.Text)

        elseif ACTIVE_THEME == "Clock" then
            restoreBaseColor = COLORS.Window
            restore.BackgroundColor3 = restoreBaseColor
            restoreStroke.Color = COLORS.Accent
            restoreStroke.Thickness = 2
            ring("ClockOuterBezel",0.025,0.025,0.95,0.95,COLORS.Aura,2.4,0.01)
            ring("ClockBezelHighlight",0.075,0.075,0.85,0.85,COLORS.Text,0.8,0.48)
            ring("ClockInnerBezel",0.135,0.135,0.73,0.73,COLORS.Accent,1.35,0.08)
            ring("ClockDialInset",0.205,0.205,0.59,0.59,COLORS.Aura,0.8,0.38)
            -- Twelve dial marks share one exact center and radial spacing.
            for i=0,11 do
                local angle = math.rad(i*30-90)
                local cx = 0.5 + math.cos(angle)*0.365
                local cy = 0.5 + math.sin(angle)*0.365
                local major = i%3 == 0
                local marker = panel("ClockTick"..i,
                    0, 0,
                    major and 0.026 or 0.016,
                    major and 0.078 or 0.048,
                    COLORS.Accent,0,2)
                marker.AnchorPoint = Vector2.new(0.5,0.5)
                marker.Position = UDim2.fromScale(cx,cy)
                marker.Rotation = i*30
            end
            -- Small case rivets and a crown complete the watch silhouette.
            for i=0,3 do
                local angle = math.rad(i*90+45)
                dot("ClockRivet"..i,0.5+math.cos(angle)*0.425-0.018,
                    0.5+math.sin(angle)*0.425-0.018,0.036,COLORS.Aura)
            end
            panel("ClockCrown",0.465,0.005,0.07,0.055,COLORS.Accent,0,3)
            panel("ClockCrownLine",0.478,0.018,0.044,0.012,COLORS.Text,0.3,2)
            local hourHand = line("ClockHourHand",0.5,0.5,0.045,0.23,35,COLORS.Text,0)
            hourHand.AnchorPoint = Vector2.new(0.5,1)
            hourHand.Position = UDim2.fromScale(0.5,0.5)
            local minuteHand = line("ClockMinuteHand",0.5,0.5,0.026,0.33,145,COLORS.Accent,0)
            minuteHand.AnchorPoint = Vector2.new(0.5,1)
            minuteHand.Position = UDim2.fromScale(0.5,0.5)
            dot("ClockPivotOuter",0.465,0.465,0.07,COLORS.Aura)
            dot("ClockPivotInner",0.482,0.482,0.036,COLORS.Text)
            ring("ClockOuterCaseLine",0.005,0.005,0.99,0.99,COLORS.Text,0.65,0.62)
            ring("ClockDialFineLine",0.245,0.245,0.51,0.51,COLORS.Text,0.55,0.68)
            for i=0,3 do
                local angle = math.rad(i*90-90)
                local x = 0.5 + math.cos(angle)*0.285
                local y = 0.5 + math.sin(angle)*0.285
                dot("ClockQuarterPin"..i,x-0.012,y-0.012,0.024,COLORS.Text)
            end
            panel("ClockCaseFoot",0.405,0.94,0.19,0.035,COLORS.Accent,0.08,3)
        end

        restoreLabel = make("TextLabel", {
            Name="RestoreZyneLetter", Text="Z", Font=ACTIVE_THEME == "Clock" and Enum.Font.Garamond or Enum.Font.GothamBlack,
            TextColor3=COLORS.Text, TextStrokeColor3=COLORS.Window,
            TextStrokeTransparency=ACTIVE_THEME == "Default" and 1 or (ACTIVE_THEME == "Clock" and 0.18 or 0.28),
            TextScaled=true, TextWrapped=false, BackgroundTransparency=1,
            BorderSizePixel=0, AnchorPoint=Vector2.new(0.5,0.5),
            Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromScale(ACTIVE_THEME == "Clock" and 0.25 or (ACTIVE_THEME == "Orbit" and 0.34 or 0.38), ACTIVE_THEME == "Clock" and 0.25 or (ACTIVE_THEME == "Orbit" and 0.34 or 0.38)), 
            ZIndex=110, Active=false, Selectable=false,
        }, restore)
        make("UITextSizeConstraint", {MinTextSize=15, MaxTextSize=25}, restoreLabel)
    end

    refreshMinimizeAppearance()

    -- Square compact restore chip; its text uses the active theme palette, not forced white.
    restore.MouseEnter:Connect(function()
        TweenService:Create(restore, TweenInfo.new(0.13), {BackgroundColor3=COLORS.ComponentHover}):Play()
        TweenService:Create(restoreStroke, TweenInfo.new(0.13), {Transparency=false and 0.58 or 0.08, Thickness=false and 0.65 or 1.4}):Play()
        restore.TextColor3 = COLORS.Text
        restore.TextTransparency = 0
        restore.TextStrokeTransparency = 0.35
    end)
    restore.MouseLeave:Connect(function()
        TweenService:Create(restore, TweenInfo.new(0.15), {BackgroundColor3=restoreBaseColor}):Play()
        local strokeColor = (ACTIVE_THEME == "Default") and COLORS.Line or COLORS.Accent
        local strokeThickness = (ACTIVE_THEME == "Clock" or ACTIVE_THEME == "Modern") and 1.8 or 1.35
        TweenService:Create(restoreStroke, TweenInfo.new(0.15), {Color=strokeColor, Transparency=0.08, Thickness=strokeThickness}):Play()
    end)
    makeDraggable(root, dragHandle) -- ALL themes: drag only from the top header strip above the header line; sides and bottom are not drag zones.
    -- The minimized chip has its own drag controller. A drag is not a click, and its
    -- position is preserved when the main window is minimized again.
    local restoreDragInput, restoreDragStart, restoreStartPos
    local restoreDragged = false
    -- Scale the compact restore chip from the actual viewport, so it stays
    -- proportionate on phones, tablets, and desktop without device-specific guesses.
    local function updateRestoreResponsiveSize()
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(900, 700)
        local shortestSide = math.min(viewport.X, viewport.Y)
        local chipSize = math.clamp(math.floor(shortestSide * 0.06), 40, 54)
        restore.Size = UDim2.new(0, chipSize, 0, chipSize)
        if restoreLabel and restoreLabel.Parent then restoreLabel.TextSize = math.clamp(math.floor(chipSize * 0.46), 15, 25) end
    end
    updateRestoreResponsiveSize()
    restore.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
        restoreDragInput = input
        restoreDragStart = input.Position
        restoreStartPos = restore.Position
        restoreDragged = false
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not restoreDragInput then return end
        local matching = (restoreDragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement)
            or (restoreDragInput.UserInputType == Enum.UserInputType.Touch and input == restoreDragInput)
        if not matching then return end
        local delta = input.Position - restoreDragStart
        if math.abs(delta.X) > 6 or math.abs(delta.Y) > 6 then
            restoreDragged = true
        end
        restore.Position = UDim2.new(restoreStartPos.X.Scale, restoreStartPos.X.Offset + delta.X,
            restoreStartPos.Y.Scale, restoreStartPos.Y.Offset + delta.Y)
    end)
    UserInputService.InputEnded:Connect(function(input)
        if restoreDragInput and (input == restoreDragInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            restoreDragInput, restoreDragStart, restoreStartPos = nil, nil, nil
        end
    end)

    -- Only the top header strip above HeaderAccent can drag the main window.

    -- Touch-friendly invisible resize controls on both bottom corners.
    -- The large circular hit area makes resizing easier on phones/tablets.
    local resizing, resizeCorner, resizeStart, sizeStart, posStart, holdToken = false, nil, nil, nil, nil, 0
    local activeHandle, activeArrow = nil, nil

    local function hideResizeArrow()
        if activeArrow then activeArrow:Destroy(); activeArrow=nil end
    end

    local function showResizeArrow(rightSide)
        hideResizeArrow()
        local arrow = make("TextLabel", {
            Name = "ResizeDirectionHint", BackgroundTransparency = 1,
            Text = rightSide and "<" or ">", Font = Enum.Font.GothamBlack,
            TextSize = 42, TextColor3 = COLORS.Text, TextStrokeTransparency = 0.25,
            TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
            AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(54, 54),
            Position = UDim2.new(0, 0, 0, 0), ZIndex = 100,
        }, gui)
        local function updateArrow()
            if not arrow.Parent or not root.Parent then return end
            local p = root.AbsolutePosition
            local sz = root.AbsoluteSize
            -- Keep the hint outside the window, near the chosen bottom corner,
            -- pointing inward toward the bottom-center resize direction.
            local x = rightSide and (p.X + sz.X + 20) or (p.X - 20)
            local y = p.Y + sz.Y + 2
            arrow.Position = UDim2.fromOffset(x, y)
        end
        updateArrow()
        activeArrow = arrow
        return updateArrow
    end

    local arrowUpdater
    local function addResizeHandle(name, rightSide)
        local handle = make("TextButton", {
            Name=name, Text="", AutoButtonColor=false, BackgroundTransparency=1,
            AnchorPoint=Vector2.new(rightSide and 1 or 0,1),
            Position=UDim2.new(rightSide and 1 or 0,0,1,0),
            Size=UDim2.fromOffset(64,64), ZIndex=30,
        }, root)
        -- Invisible quarter-corner hit target: easy to touch, but no visible circle or grip.
        -- The button is a square hitbox anchored to the selected corner; only its inward quarter is useful.
        local touchArc = make("Frame", {
            Name="TouchQuarterCircle", AnchorPoint=Vector2.new(rightSide and 1 or 0,1),
            Position=UDim2.new(rightSide and 1 or 0,0,1,0), Size=UDim2.fromOffset(64,64),
            BackgroundTransparency=1, BorderSizePixel=0, ZIndex=30,
        }, handle)

        handle.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            holdToken += 1
            local token = holdToken
            local origin = input.Position
            activeHandle = handle
            task.delay(0.5, function()
                if token ~= holdToken or not handle.Parent or activeHandle ~= handle then return end
                resizing = true
                resizeCorner = rightSide and "Right" or "Left"
                resizeStart = origin
                sizeStart = root.AbsoluteSize
                posStart = root.Position
                arrowUpdater = showResizeArrow(rightSide)
            end)
        end)
        local function release(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            holdToken += 1
            resizing = false
            resizeCorner = nil
            activeHandle = nil
            arrowUpdater = nil
            hideResizeArrow()
        end
        handle.InputEnded:Connect(release)
    end

    addResizeHandle("ResizeBottomRight", true)
    addResizeHandle("ResizeBottomLeft", false)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            resizing = false
            resizeCorner = nil
            activeHandle = nil
            arrowUpdater = nil
            hideResizeArrow()
            holdToken += 1
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not resizing or not resizeStart or not sizeStart then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local delta = input.Position - resizeStart
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(800,600)
        local minW, minH = 260, 195
        local maxW, maxH = math.min(1100, viewport.X - 16), math.min(825, viewport.Y - 16)
        local w = math.clamp(sizeStart.X + (resizeCorner == "Right" and delta.X or -delta.X), minW, math.max(minW,maxW))
        local h = math.clamp(sizeStart.Y + delta.Y, minH, math.max(minH,maxH))
        -- Update root size continuously; Roblox's layout/constraints recalculate its contents as it changes.
        root.Size = UDim2.new(0,w,0,h)
        local shiftX = (w-sizeStart.X)/2 * (resizeCorner == "Right" and 1 or -1)
        local shiftY = (h-sizeStart.Y)/2
        root.Position = UDim2.new(posStart.X.Scale,posStart.X.Offset+shiftX,posStart.Y.Scale,posStart.Y.Offset+shiftY)
        if arrowUpdater then arrowUpdater() end
    end)

    local toggleCleanups = {}
    local settingsTab
    local creatingLibrarySettingsTab = false
    window = {Gui=gui, Root=root, _tabs={}, _active=nil, _restore=restore, _initialTabNeutral=false}
    window.WindowType = windowType
    window.ResolvedWindowType = resolvedWindowType
    function window:SetWindowType(value)
        local resolved = applyWindowType(value, true)
        self.WindowType = windowType
        self.ResolvedWindowType = resolved
        return resolved
    end
    Zynz._activeWindow = window

    -- Optional executor-backed configuration persistence. Config identity is tied
    -- to ScriptId (or FileName by default), preventing another script's settings
    -- from being applied accidentally.
    local configOptions = type(options.ConfigurationSaving) == "table" and options.ConfigurationSaving or {}
    local configEnabled = configOptions.Enabled == true
    local configFolder = tostring(configOptions.FolderName or "Zyne")
    local configFile = tostring(configOptions.FileName or "Config")
    local configIdentity = tostring(configOptions.ScriptId or configFile)
    local configPath = configFolder .. "/" .. configFile .. ".json"
    window._configControls = {}
    window._configEnabled = configEnabled
    window._configIdentity = configIdentity
    window._configPath = configPath

    local function encodeConfigValue(value)
        local valueType = typeof(value)
        if valueType == "Color3" then
            return {__ZyneType="Color3", R=value.R, G=value.G, B=value.B}
        elseif valueType == "EnumItem" then
            return {__ZyneType="EnumItem", EnumType=value.EnumType.Name, Name=value.Name}
        elseif type(value) == "table" then
            local copy = {}
            for key, item in pairs(value) do copy[key] = encodeConfigValue(item) end
            return copy
        end
        if type(value) == "number" or type(value) == "string" or type(value) == "boolean" then
            return value
        end
        return nil
    end

    local function decodeConfigValue(value)
        if type(value) ~= "table" then return value end
        if value.__ZyneType == "Color3" then
            return Color3.new(tonumber(value.R) or 1, tonumber(value.G) or 1, tonumber(value.B) or 1)
        elseif value.__ZyneType == "EnumItem" then
            local ok, enumValue = pcall(function() return Enum[value.EnumType][value.Name] end)
            if ok then return enumValue end
            return nil
        end
        local copy = {}
        for key, item in pairs(value) do copy[key] = decodeConfigValue(item) end
        return copy
    end

    function window:SaveConfiguration()
        if not configEnabled then return false, "ConfigurationSaving is disabled" end
        if type(writefile) ~= "function" or type(readfile) ~= "function" or type(isfile) ~= "function" or type(makefolder) ~= "function" then
            warn("[Zyne] Configuration saving requires executor file APIs (readfile/writefile/isfile/makefolder).")
            return false, "File APIs unavailable"
        end
        local ok, result = pcall(function()
            if type(isfolder) == "function" then
                if not isfolder(configFolder) then makefolder(configFolder) end
            else
                pcall(makefolder, configFolder)
            end
            local values = {}
            for key, entry in pairs(self._configControls) do
                local success, value = pcall(entry.Get)
                if success then values[key] = encodeConfigValue(value) end
            end
            local payload = {
                __ZyneConfigId = configIdentity,
                __ZyneVersion = 1,
                Values = values,
            }
            writefile(configPath, HttpService:JSONEncode(payload))
            return true
        end)
        if not ok then
            warn("[Zyne] Could not save configuration: " .. tostring(result))
            return false, result
        end
        return true
    end

    function window:LoadConfiguration()
        if not configEnabled then return false, "ConfigurationSaving is disabled" end
        if type(readfile) ~= "function" or type(isfile) ~= "function" then
            warn("[Zyne] Configuration loading requires executor file APIs (readfile/isfile).")
            return false, "File APIs unavailable"
        end
        local ok, payload = pcall(function()
            if not isfile(configPath) then return nil end
            return HttpService:JSONDecode(readfile(configPath))
        end)
        if not ok then
            warn("[Zyne] Could not read configuration: " .. tostring(payload))
            return false, payload
        end
        if type(payload) ~= "table" then return false, "Configuration not found" end
        if payload.__ZyneConfigId ~= configIdentity then
            return false, "Configuration belongs to a different script"
        end
        local values = type(payload.Values) == "table" and payload.Values or {}
        self._loadingConfig = true
        for key, value in pairs(values) do
            local entry = self._configControls[key]
            if entry then
                local decoded = decodeConfigValue(value)
                if decoded ~= nil then
                    local applied, err = pcall(entry.Set, decoded)
                    if not applied then warn("[Zyne] Could not load setting " .. tostring(key) .. ": " .. tostring(err)) end
                end
            end
        end
        self._loadingConfig = false
        return true
    end

    function window:RegisterConfigControl(key, getter, setter)
        if not configEnabled or key == nil or tostring(key) == "" then return end
        key = tostring(key)
        self._configControls[key] = {Get=getter, Set=setter}
    end

    local function markConfigChanged()
        if not configEnabled or window._loadingConfig or window._savePending then return end
        window._savePending = true
        task.delay(0.25, function()
            window._savePending = false
            if window.Gui and window.Gui.Parent and not window._loadingConfig then
                window:SaveConfiguration()
            end
        end)
    end

    -- Change between built-in themes at runtime. Existing tabs, labels, buttons,
    -- controls, popups and strokes are recolored using their recorded palette roles.
    function window:SetTheme(themeName)
        if type(themeName) ~= "string" then return false end
        local requestedTheme = string.lower(themeName)
        local resolvedTheme = resolveThemeName(themeName)
        if requestedTheme ~= "random" and not PALETTES[resolvedTheme] then return false end
        applyTheme(resolvedTheme)
        refreshMinimizeAppearance()
        refreshExternalThemeDecoration()
        -- Keep the opacity orb distinctive for every theme when themes change at runtime.
        if opacityOrb and opacityOrb.Parent then
            opacityOrb.BackgroundColor3 = COLORS.Accent
            opacityOrb.BackgroundTransparency = shellTranslucent and 0 or 0.4
            orbStroke.Color = COLORS.Line
            orbGradient.Color = ColorSequence.new(COLORS.Accent, COLORS.Component)
            orbGradient.Enabled = true
            opacityOrb.Text = ACTIVE_THEME == "Orange" and "•" or ""
            opacityOrb.TextColor3 = ACTIVE_THEME == "Orange" and Color3.fromRGB(255,180,65) or COLORS.Text
            if false then
                opacityOrb.BackgroundColor3 = Color3.fromRGB(42,42,48)
                orbStroke.Color = Color3.fromRGB(255,255,255)
                opacityOrb.Size = UDim2.fromOffset(15,15)
            elseif ACTIVE_THEME == "Orange" then
                opacityOrb.BackgroundColor3 = Color3.fromRGB(67,28,91)
                orbStroke.Color = Color3.fromRGB(255,126,36)
                opacityOrb.Size = UDim2.fromOffset(17,17)
            elseif ACTIVE_THEME == "White" then
                opacityOrb.BackgroundColor3 = Color3.fromRGB(190,42,55)
                orbStroke.Color = Color3.fromRGB(240,198,92)
                opacityOrb.Size = UDim2.fromOffset(17,17)
            elseif ACTIVE_THEME == "Modern" then
                orbStroke.Color = Color3.fromRGB(0, 225, 255)
                orbGradient.Color = ColorSequence.new(Color3.fromRGB(0, 238, 255), Color3.fromRGB(0, 67, 112))
                opacityOrb.Size = UDim2.fromOffset(17,17)
            else
                opacityOrb.Size = UDim2.fromOffset(17,17)
            end
        end
        for _, obj in ipairs(gui:GetDescendants()) do
            if ACTIVE_THEME == "Clock" and (obj:IsA("GuiButton") or obj:IsA("TextBox") or obj.Name == "Rail" or obj.Name == "Thumb" or obj.Name == "Picker" or obj.Name == "Hue") then attachClockClickSound(obj) end
            for property, roles in pairs({
                BackgroundColor3 = true, TextColor3 = true,
                PlaceholderColor3 = true, Color = true,
            }) do
                local role = obj:GetAttribute("ZynzThemeRole_" .. property)
                if role and COLORS[role] then
                    pcall(function() obj[property] = COLORS[role] end)
                end
            end
            if (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) and not (externalThemeDecoration and obj:IsDescendantOf(externalThemeDecoration)) then
                if false then
                    obj.Font = Enum.Font.Arial
                elseif (ACTIVE_THEME == "Script" and obj == title) or (ACTIVE_THEME == "Modern" and obj == title) then
                    obj.Font = Enum.Font.SciFi
                else
                    obj.Font = Enum.Font.Gotham
                end
            end
        end
        -- Explicitly refresh the window shell, theme logo and tab states.
        local themeBrand = header:FindFirstChild("ThemeBrandBadge")
        local themeBrandText = themeBrand and themeBrand:FindFirstChildWhichIsA("TextLabel")
        if themeBrandText then
            themeBrandText.Text = ACTIVE_THEME == "Clock" and "XII" or (ACTIVE_THEME == "Modern" and "M" or (ACTIVE_THEME == "Script" and "S" or (ACTIVE_THEME == "Orbit" and "O" or "C")))
            themeBrandText.Font = ACTIVE_THEME == "Clock" and Enum.Font.Garamond or Enum.Font.GothamBlack
            themeBrandText.TextSize = ACTIVE_THEME == "Clock" and 10 or 17
            themeBrandText.TextColor3 = COLORS.Accent
        end
        local brandSlashObject = themeBrand and themeBrand:FindFirstChild("BrandSlash")
        if brandSlashObject then brandSlashObject.Visible = ACTIVE_THEME ~= "Clock" end
        local themeStatus = header:FindFirstChild("ThemeHeaderStatus")
        if themeStatus then themeStatus.Text = ACTIVE_THEME == "Clock" and "   CLOCKWORK ONLINE" or "   SYSTEM ONLINE" end
        if title and title.Parent then
            title.Font = ACTIVE_THEME == "Clock" and Enum.Font.Garamond or ((ACTIVE_THEME == "Script" or ACTIVE_THEME == "Modern") and Enum.Font.SciFi or (false and Enum.Font.GothamBlack or Enum.Font.Gotham))
            title.TextColor3 = (ACTIVE_THEME == "Script" or ACTIVE_THEME == "Clock") and COLORS.Accent or COLORS.Text
        end
        if settingsButton and settingsButton.Parent then
            settingsIsActive = window._active == settingsTab
            settingsButton.BackgroundColor3 = settingsIsActive and COLORS.Accent or COLORS.Component
            settingsButton.TextColor3 = settingsIsActive and Color3.fromRGB(17,22,8) or COLORS.Text
            if settingsButtonStroke then settingsButtonStroke.Color = COLORS.Line end
        end
        root.BackgroundColor3 = COLORS.Window
        root.BackgroundTransparency = ACTIVE_THEME == "Default" and 0 or (ACTIVE_THEME == "Clock" and (shellTranslucent and 0.24 or 1) or (shellTranslucent and 0.24 or 0))
        if rootStroke then
            rootStroke.Color = ACTIVE_THEME == "Default" and Color3.fromRGB(125,125,125) or COLORS.Line
            rootStroke.Thickness = ACTIVE_THEME == "Default" and 1 or (ACTIVE_THEME == "Modern" and 1.5 or 1.1)
            rootStroke.Transparency = ACTIVE_THEME == "Default" and 0 or (ACTIVE_THEME == "Modern" and 0.12 or (ACTIVE_THEME == "Clock" and 0.08 or 0.25))
        end
        header.BackgroundColor3 = COLORS.Window
        header.BackgroundTransparency = ACTIVE_THEME == "Default" and 0 or (shellTranslucent and 0.24 or 0)
        if headerLine and headerLine.Parent then
            headerLine.Position = ACTIVE_THEME == "Default" and UDim2.new(0,0,0,0) or UDim2.new(0,12,0,43)
            headerLine.Size = ACTIVE_THEME == "Default" and UDim2.new(1,0,0,3) or UDim2.new(1,-24,0,1)
            headerLine.BackgroundColor3 = ACTIVE_THEME == "Default" and Color3.fromRGB(255,255,255) or COLORS.Accent
            headerLine.BackgroundTransparency = ACTIVE_THEME == "Default" and 0 or (ACTIVE_THEME == "Modern" and 0.12 or 0.25)
            rainbowHeaderGradient.Enabled = ACTIVE_THEME == "Default"
        end
        for _, corner in ipairs(gui:GetDescendants()) do
            if corner:IsA("UICorner") then
                if ACTIVE_THEME == "Default" then
                    if corner:GetAttribute("ZyneSavedCornerRadius") == nil then corner:SetAttribute("ZyneSavedCornerRadius", corner.CornerRadius) end
                    corner.CornerRadius = UDim.new(0,0)
                elseif corner:GetAttribute("ZyneSavedCornerRadius") ~= nil then
                    corner.CornerRadius = corner:GetAttribute("ZyneSavedCornerRadius")
                    corner:SetAttribute("ZyneSavedCornerRadius", nil)
                end
            elseif corner.Name == "Thumb" and corner.Parent and corner.Parent.Name == "Rail" then
                corner.Visible = ACTIVE_THEME ~= "Default"
            end
        end
        -- Tab rail follows the active palette; its outline is brighter but remains theme-derived.
        local tabLineColor = COLORS.Line:Lerp(COLORS.Text, 0.30)
        tabList.BackgroundTransparency = 0
        tabList.BackgroundColor3 = COLORS.Component
        local railStroke = tabList:FindFirstChild("TabRailStroke")
        if railStroke then
            railStroke.Color = tabLineColor
            railStroke.Thickness = 1.35
            railStroke.Transparency = 0.08
        end
        for _, item in ipairs(window._tabs) do
            local visuallyActive = item == window._active
            item.Button.BackgroundColor3 = visuallyActive and COLORS.Accent or COLORS.Component
            item.Button.BackgroundTransparency = 0.1
            item.Button.TextTransparency = 0.1
            item.Label.TextColor3 = COLORS.Text
            item.Label.TextStrokeColor3 = Color3.fromRGB(255,45,85)
            item.Label.TextStrokeTransparency = 1
            local tabIconObject = item.Button:FindFirstChild("TabIcon")
            if tabIconObject then
                if tabIconObject:IsA("ImageLabel") then
                    tabIconObject.ImageTransparency = 0.1
                elseif tabIconObject:IsA("TextLabel") then
                    tabIconObject.TextTransparency = 0.1
                    tabIconObject.TextColor3 = visuallyActive and COLORS.Text or COLORS.Accent
                    tabIconObject.TextStrokeTransparency = 1
                elseif tabIconObject:IsA("Frame") then
                    local iconColor = visuallyActive and COLORS.Text or COLORS.Accent
                    for _, iconPart in ipairs(tabIconObject:GetDescendants()) do
                        if iconPart:IsA("Frame") then
                            iconPart.BackgroundColor3 = iconColor
                        elseif iconPart:IsA("UIStroke") then
                            iconPart.Color = iconColor
                        elseif iconPart:IsA("TextLabel") then
                            iconPart.TextColor3 = iconColor
                            iconPart.TextStrokeTransparency = 1
                        end
                    end
                end
            end
            local tabStroke = item.Button:FindFirstChildOfClass("UIStroke")
            if tabStroke then
                -- Crisp, brighter outline derived from the current theme palette.
                tabStroke.Color = visuallyActive and COLORS.Text:Lerp(COLORS.Accent, 0.22) or tabLineColor
                tabStroke.Transparency = visuallyActive and 0.04 or 0.12
                tabStroke.Thickness = visuallyActive and 1.45 or 1.2
            end
            local activeMark = item.Button:FindFirstChild("ActiveMark")
            if activeMark then
                activeMark.BackgroundColor3 = COLORS.Accent
                activeMark.Visible = false
            end
            item.Page.ScrollBarImageColor3 = COLORS.Line
        end
        local stroke = root:FindFirstChildOfClass("UIStroke")
        if stroke then stroke.Color = COLORS.Line end
        return true
    end
    function window:CreateTab(tabOptions)
        tabOptions = tabOptions or {}
        local tabName = tostring(tabOptions.Name or "Tab")
        local tabIcon = tabOptions.Icon or tabOptions.Image
        local function createVectorTabIcon(iconName, parent, baseZ)
            local root = make("Frame", {
                Name="TabIcon", BackgroundTransparency=1, BorderSizePixel=0,
                Size=UDim2.fromOffset(24,24), AnchorPoint=Vector2.new(0,0.5),
                Position=UDim2.new(0,5,0.5,0),
                ZIndex=baseZ+4, Active=false, Selectable=false, ClipsDescendants=false,
            }, parent)
            -- Geometry is drawn at native 24px coordinates inside the 24px icon canvas.
            local accent = COLORS.Accent
            local iconOffsetX = 0
            local function shape(name, x, y, w, h, color, radius, rotation, transparency)
                local item = make("Frame", {
                    Name=name, BorderSizePixel=0, BackgroundColor3=color or accent,
                    BackgroundTransparency=transparency or 0,
                    Size=UDim2.fromOffset(w,h), Position=UDim2.fromOffset(x+iconOffsetX,y),
                    Rotation=rotation or 0, ZIndex=baseZ+5, Active=false, Selectable=false,
                }, root)
                if radius then round(item, radius) end
                item:SetAttribute("ZyneAccentIcon", true)
                return item
            end
            local function circle(name, x, y, diameter, color, hollow, thickness)
                local item = shape(name,x,y,diameter,diameter,color,diameter/2,0,hollow and 1 or 0)
                if hollow then
                    make("UIStroke", {Color=color or accent, Thickness=thickness or 2, Transparency=0, ApplyStrokeMode=Enum.ApplyStrokeMode.Border}, item)
                end
                return item
            end
            local function line(name, x1, y1, x2, y2, color, thickness)
                -- Use a centre-anchored rectangle with square caps. This keeps the
                -- endpoints mathematically aligned after rotation, preventing tiny
                -- gaps where connected icon strokes meet (especially the Stats graph).
                local dx, dy = x2-x1, y2-y1
                local length = math.sqrt(dx*dx+dy*dy)
                local angle = math.deg(math.atan2(dy,dx))
                local strokeWidth = thickness or 2
                local item = make("Frame", {
                    Name=name, BorderSizePixel=0, BackgroundColor3=color or accent,
                    BackgroundTransparency=0,
                    AnchorPoint=Vector2.new(0.5,0.5),
                    Position=UDim2.fromOffset((x1+x2)/2+iconOffsetX,(y1+y2)/2),
                    Size=UDim2.fromOffset(length+0.7,strokeWidth),
                    Rotation=angle, ZIndex=baseZ+5, Active=false, Selectable=false,
                }, root)
                item:SetAttribute("ZyneAccentIcon", true)
                return item
            end
            local key = tostring(iconName):lower()
            -- Optical centring corrections for silhouettes whose visual mass is asymmetric.
            if key == "fist" then iconOffsetX = 0.8 end
            if key == "sea" then iconOffsetX = -0.55 end
            if key == "stats" then
                -- Detailed analytics tile: framed columns, baseline, rising graph and grid marks.
                local panel=shape("StatsPanel",2.8,3.2,18.4,17.5,accent,2.6,0,1)
                make("UIStroke",{Color=accent,Thickness=1.45,Transparency=0},panel)
                line("StatsGridTop",5,8,19,8,accent,0.65)
                line("StatsGridMid",5,12,19,12,accent,0.65)
                line("StatsBaseline",4.5,19,20,19,accent,1.25)
                shape("StatsBarShort",6,14.7,2.5,4.3,accent,0.7)
                shape("StatsBarMedium",10.6,11.1,2.5,7.9,accent,0.7)
                shape("StatsBarTall",15.2,7.6,2.5,11.4,accent,0.7)
                -- Connected rising polyline. Each segment overlaps at its join so
                -- the graph remains continuous on fractional display scales.
                line("StatsTrendA",5.4,11.2,9.2,8.45,accent,1.45)
                line("StatsTrendB",8.9,8.45,13.15,9.15,accent,1.45)
                line("StatsTrendC",12.9,9.15,18.9,4.65,accent,1.45)
                line("StatsArrowUpper",16.2,4.65,19.0,4.65,accent,1.25)
                line("StatsArrowSide",19.0,4.65,19.0,7.45,accent,1.25)
            elseif key == "setting" or key == "settings" then
                -- Symmetric precision gear with layered rim, hub and eight teeth.
                for i=0,7 do
                    local a=math.rad(i*45)
                    local cx,cy=12+math.cos(a)*9.1,12+math.sin(a)*9.1
                    shape("GearToothOuter"..i,cx-1.45,cy-2.15,2.9,4.3,accent,0.8,i*45+90)
                end
                circle("GearOuterRim",4.1,4.1,15.8,accent,true,1.8)
                circle("GearInnerRim",6.4,6.4,11.2,accent,true,1.25)
                circle("GearHubRing",8.7,8.7,6.6,accent,true,1.5)
                circle("GearHubCore",10.45,10.45,3.1,accent,false)
                for i=0,3 do
                    local a=math.rad(i*90+45)
                    line("GearHubMark"..i,12+math.cos(a)*3.8,12+math.sin(a)*3.8,12+math.cos(a)*5.1,12+math.sin(a)*5.1,accent,0.9)
                end
            elseif key == "game" or key == "main" or key == "game/main" then
                -- Detailed controller shell, shoulder housings, D-pad, buttons and status lights.
                local body=shape("ControllerBody",2,6.4,20,11.8,accent,5.2,0,1)
                make("UIStroke",{Color=accent,Thickness=1.7,Transparency=0},body)
                line("ControllerTopSeam",7,7.2,17,7.2,accent,0.85)
                shape("ControllerLeftShoulder",4.1,5.2,5.2,2.4,accent,1.1,0,1)
                make("UIStroke",{Color=accent,Thickness=1.1,Transparency=0},root:FindFirstChild("ControllerLeftShoulder"))
                shape("ControllerRightShoulder",14.7,5.2,5.2,2.4,accent,1.1,0,1)
                make("UIStroke",{Color=accent,Thickness=1.1,Transparency=0},root:FindFirstChild("ControllerRightShoulder"))
                shape("DpadHorizontal",4.6,11,6.4,1.8,accent,0.8)
                shape("DpadVertical",6.9,8.7,1.8,6.4,accent,0.8)
                line("DpadCenterLine",7.8,9.2,7.8,14.7,accent,0.55)
                circle("ActionButtonAOuter",14.1,8.8,4.2,accent,true,1.15)
                circle("ActionButtonAInner",15.3,10,1.8,accent,false)
                circle("ActionButtonBOuter",17.8,12.1,4.2,accent,true,1.15)
                circle("ActionButtonBInner",19,13.3,1.8,accent,false)
                line("ControllerCenterSeam",11.5,13,12.5,13,accent,0.9)
                circle("ControllerLedOne",10.2,15.3,1.1,accent,false)
                circle("ControllerLedTwo",12.3,15.3,1.1,accent,false)
            elseif key == "fighting" then
                -- Two ornate crossed swords with blade edges, fuller lines, guards and wrapped grips.
                line("BladeAOuter",4.2,19.8,19.2,4.8,accent,2.15)
                line("BladeAEdge",5.8,18.2,18.5,5.5,accent,0.8)
                line("BladeAFuller",7.1,16.9,16.8,7.2,accent,0.65)
                line("BladeBOuter",4.8,4.8,19.8,19.8,accent,2.15)
                line("BladeBEdge",5.5,5.5,18.2,18.2,accent,0.8)
                line("BladeBFuller",7.2,7.2,16.9,16.9,accent,0.65)
                line("GuardAOuter",2.6,12.8,9.2,19.4,accent,2)
                line("GuardAInner",3.8,12.1,9.9,18.2,accent,0.75)
                line("GuardBOuter",14.8,4.6,21.4,11.2,accent,2)
                line("GuardBInner",14.1,5.3,20.2,11.4,accent,0.75)
                line("GripA",2.4,20.6,4.7,18.3,accent,2.6)
                line("GripB",19.3,5.7,21.6,3.4,accent,2.6)
                line("GripWrapA1",2.8,19.1,4,20.3,accent,0.75)
                line("GripWrapA2",3.7,18.2,4.9,19.4,accent,0.75)
                line("GripWrapB1",19.1,4.9,20.3,6.1,accent,0.75)
                line("GripWrapB2",20,4,21.2,5.2,accent,0.75)
                circle("PommelA",1.3,19.5,2.5,accent,false)
                circle("PommelB",20.2,1.9,2.5,accent,false)
                circle("CrossGuardMedallion",10.3,10.3,3.4,accent,true,1)
            elseif key == "sea" then
                -- Layered seascape: detailed sun, horizon, crest highlights and three wave bands.
                circle("SeaSunOuter",9.3,2.2,6.5,accent,true,1.35)
                line("SunRayTop",11.5,1.2,12.5,0.2,accent,1)
                line("SunRayUpperRight",15.3,3.6,16.7,3.2,accent,1)
                line("SunRayUpperLeft",8.7,3.6,7.3,3.2,accent,1)
                line("SunRayRight",16.6,7.1,17.8,7.7,accent,1)
                line("SunRayLeft",7.4,7.1,6.2,7.7,accent,1)
                line("SeaHorizon",2.8,9.4,21.2,9.4,accent,1.3)
                line("WaveOneA",2.8,12.2,7.1,12.2,accent,1.9)
                line("WaveOneB",7.1,12.2,10.2,10.8,accent,1.9)
                line("WaveOneC",10.2,10.8,14.2,12.2,accent,1.9)
                line("WaveOneD",14.2,12.2,19.4,12.2,accent,1.9)
                line("WaveOneHighlight",8.1,13.2,10.1,12.4,accent,0.75)
                line("WaveTwoA",2.5,16.3,6.8,16.3,accent,1.9)
                line("WaveTwoB",6.8,16.3,10.2,14.9,accent,1.9)
                line("WaveTwoC",10.2,14.9,14.1,16.3,accent,1.9)
                line("WaveTwoD",14.1,16.3,20.8,16.3,accent,1.9)
                line("WaveThreeA",5,20.2,9,20.2,accent,1.7)
                line("WaveThreeB",9,20.2,12,19,accent,1.7)
                line("WaveThreeC",12,19,16,20.2,accent,1.7)
                line("WaveThreeD",16,20.2,19,20.2,accent,1.7)
            elseif key == "fist" then
                -- Full boxing glove silhouette with shaped fingers, knuckle seams and cuff detail.
                local palm=shape("GlovePalm",5.1,10,13.6,9.5,accent,3.7,0,1)
                make("UIStroke",{Color=accent,Thickness=1.7,Transparency=0},palm)
                shape("GloveFingerOne",5.2,5.6,3.1,7.1,accent,1.5)
                shape("GloveFingerTwo",8.8,4.1,3.2,8.4,accent,1.5)
                shape("GloveFingerThree",12.5,4.5,3.2,8,accent,1.5)
                shape("GloveFingerFour",16.2,6.7,2.8,6.3,accent,1.35)
                line("GloveFingerSeamOne",6.8,6.4,6.8,9.4,accent,0.7)
                line("GloveFingerSeamTwo",10.4,5,10.4,9.2,accent,0.7)
                line("GloveFingerSeamThree",14.1,5.4,14.1,9.3,accent,0.7)
                line("GloveThumbOuter",3.1,11.8,7.7,15.9,accent,2.5)
                line("GloveThumbInner",4.2,11.4,8.1,14.8,accent,0.8)
                line("GlovePalmSeam",8.1,15.8,16.5,15.8,accent,0.8)
                shape("GloveCuff",7.1,19.2,11.6,3.2,accent,1.1,0,1)
                make("UIStroke",{Color=accent,Thickness=1.35,Transparency=0},root:FindFirstChild("GloveCuff"))
                line("GloveCuffBand",7.7,20.7,18.1,20.7,accent,0.85)
                line("GloveWristSeamA",9,22,9,22.8,accent,0.7)
                line("GloveWristSeamB",16.8,22,16.8,22.8,accent,0.7)
            elseif key == "automatic" then
                -- Precision automation dial with eight ticks, double bezel, hands and control marks.
                circle("AutoOuterBezel",2.8,2.8,18.4,accent,true,1.8)
                circle("AutoInnerBezel",5,5,14,accent,true,0.8)
                for i=0,7 do
                    local a=math.rad(i*45)
                    local x1,y1=12+math.cos(a)*7.4,12+math.sin(a)*7.4
                    local x2,y2=12+math.cos(a)*9,12+math.sin(a)*9
                    line("AutoTickMajor"..i,x1,y1,x2,y2,accent,1.15)
                end
                for i=0,7 do
                    local a=math.rad(i*45+22.5)
                    local x1,y1=12+math.cos(a)*8,12+math.sin(a)*8
                    local x2,y2=12+math.cos(a)*8.7,12+math.sin(a)*8.7
                    line("AutoTickMinor"..i,x1,y1,x2,y2,accent,0.65)
                end
                line("AutoMinuteHand",12,12,12,6.3,accent,1.8)
                line("AutoHourHand",12,12,16.4,14.7,accent,2)
                line("AutoHandHighlight",12.8,11.9,15.4,13.6,accent,0.65)
                circle("AutoPivotOuter",10.4,10.4,3.2,accent,true,0.9)
                circle("AutoPivotCore",11.2,11.2,1.6,accent,false)
                line("AutoControlStem",12,1.2,12,2.8,accent,1.1)
                line("AutoControlLeft",9.3,2.3,14.7,2.3,accent,1.1)
            elseif key == "shop" then
                -- Recognizable premium shopping bag: rounded arch handle, broad bag body,
                -- side gussets, reinforced rim, folded corners and a centred stitched label.
                line("BagHandleLeft",7.2,9.1,7.2,6.2,accent,1.65)
                line("BagHandleTopLeft",7.2,6.2,8.1,4.5,accent,1.65)
                line("BagHandleTop",8.1,4.5,15.9,4.5,accent,1.65)
                line("BagHandleTopRight",15.9,4.5,16.8,6.2,accent,1.65)
                line("BagHandleRight",16.8,6.2,16.8,9.1,accent,1.65)
                line("BagHandleInnerLeft",8.7,9.1,8.7,6.8,accent,0.8)
                line("BagHandleInnerTop",8.7,6.8,15.3,6.8,accent,0.8)
                line("BagHandleInnerRight",15.3,6.8,15.3,9.1,accent,0.8)
                local bag=shape("ShoppingBagBody",3.8,8.7,16.4,12.5,accent,2.4,0,1)
                make("UIStroke",{Color=accent,Thickness=1.8,Transparency=0},bag)
                line("BagTopRim",4.8,9.7,19.2,9.7,accent,1.15)
                line("BagBottomSeam",5.4,19.6,18.6,19.6,accent,0.75)
                line("BagLeftGusset",4.8,10.8,6,18.5,accent,0.75)
                line("BagRightGusset",19.2,10.8,18,18.5,accent,0.75)
                line("BagFoldLeft",5.8,10.5,8.1,12.4,accent,0.8)
                line("BagFoldRight",18.2,10.5,15.9,12.4,accent,0.8)
                line("BagPanelLeft",7.2,12.1,7.2,17.7,accent,0.65)
                line("BagPanelRight",16.8,12.1,16.8,17.7,accent,0.65)
                -- Small stitched label panel, centred on the bag body.
                shape("BagLabelPanel",9.4,13.1,5.2,3.5,accent,0.8,0,1)
                make("UIStroke",{Color=accent,Thickness=0.85,Transparency=0},root:FindFirstChild("BagLabelPanel"))
                line("BagLabelSeam",10.5,14.85,13.5,14.85,accent,0.75)
            elseif key == "information" or key == "info" then
                -- Refined information medallion with double border, dot, stem and baseline details.
                circle("InfoOuterRim",2.8,2.8,18.4,accent,true,1.8)
                circle("InfoInnerRim",5,5,14,accent,true,0.75)
                circle("InfoDotOuter",9.8,5.8,4.4,accent,true,0.8)
                circle("InfoDot",11,7,2,accent,false)
                shape("InfoStem",10.8,11,2.4,6.2,accent,1.1)
                line("InfoStemHighlight",11.4,11.8,11.4,16.1,accent,0.65)
                shape("InfoBase",8.8,17.8,6.4,1.8,accent,0.8)
                line("InfoBaseHighlight",9.5,18.2,14.5,18.2,accent,0.6)
            else
                -- Detailed neutral fallback emblem.
                circle("GenericOuterRim",2.8,2.8,18.4,accent,true,1.8)
                circle("GenericInnerRim",5.3,5.3,13.4,accent,true,0.9)
                shape("GenericCore",8.5,8.5,7,7,accent,1.8)
                line("GenericSlash",7,17,17,7,accent,1)
                line("GenericCross",12,5.8,12,18.2,accent,0.7)
            end
            return root
        end
        local function setTabIconColor(iconRoot, color)
            if not iconRoot then return end
            for _, descendant in ipairs(iconRoot:GetDescendants()) do
                if descendant:IsA("Frame") then
                    descendant.BackgroundColor3 = color
                elseif descendant:IsA("UIStroke") then
                    descendant.Color = color
                elseif descendant:IsA("TextLabel") then
                    descendant.TextColor3 = color
                    descendant.TextStrokeTransparency = 1
                end
            end
            if iconRoot:IsA("TextLabel") then
                iconRoot.TextColor3 = color
                iconRoot.TextStrokeTransparency = 1
            end
        end
        local horizontalTabs = windowType == "Up" or windowType == "Down"
        local tabButton = make("TextButton", {Name=tabName.."TabButton", Text="", BackgroundColor3=COLORS.Component, BackgroundTransparency=0, BorderSizePixel=0, Size=horizontalTabs and UDim2.new(0,math.max(92,tabWidth()),1,-12) or UDim2.new(1,0,0,rowHeight()), AutoButtonColor=false, Active=true}, tabList)
        round(tabButton, cornerRadius(10, 2))
        if tabIcon then
            local iconText = tostring(tabIcon)
            local iconKey = iconText:lower()
            local customIconNames = {
                stats=true, setting=true, settings=true, game=true, main=true, ["game/main"]=true,
                fighting=true, sea=true, fist=true, automatic=true, shop=true, information=true, info=true,
            }
            if customIconNames[iconKey] then
                createVectorTabIcon(iconText, tabButton, tabButton.ZIndex)
            elseif iconText:match("^%d+$") or iconText:match("^rbxassetid://%d+$") then
                local imageId = iconText:match("^rbxassetid://") and iconText or ("rbxassetid://"..iconText)
                make("ImageLabel", {Name="TabIcon", BackgroundTransparency=1, Image=imageId, Size=UDim2.fromOffset(24,24), Position=UDim2.new(0,5,0.5,-12), ScaleType=Enum.ScaleType.Fit, ImageTransparency=0.1, ZIndex=tabButton.ZIndex+5, Active=false, Selectable=false}, tabButton)
            else
                make("TextLabel", {Name="TabIcon", BackgroundTransparency=1, Text=iconText, TextColor3=COLORS.Accent, TextTransparency=0.1, Font=Enum.Font.GothamBold, TextSize=16, Size=UDim2.fromOffset(24,24), Position=UDim2.new(0,5,0.5,-12), TextXAlignment=Enum.TextXAlignment.Center, TextYAlignment=Enum.TextYAlignment.Center, ZIndex=tabButton.ZIndex+5, Active=false, Selectable=false}, tabButton)
            end
        end
        -- Text is a separate foreground label so it always renders above the icon.
        -- It is non-active, allowing taps to pass through to the tab's main TextButton.
        local tabLabel = make("TextLabel", {Name="TabText", BackgroundTransparency=1, Text=tabName, Font=Enum.Font.GothamMedium, TextColor3=COLORS.Text, TextTransparency=0.04, TextStrokeColor3=Color3.fromRGB(255,45,85), TextStrokeTransparency=1, TextSize=getScale(), TextScaled=true, TextTruncate=Enum.TextTruncate.AtEnd, TextXAlignment=Enum.TextXAlignment.Left, TextYAlignment=Enum.TextYAlignment.Center, Position=UDim2.new(0,tabIcon and 36 or 12,0,0), Size=UDim2.new(1,-(tabIcon and 42 or 18),1,0), ZIndex=tabButton.ZIndex+20, Active=false, Selectable=false}, tabButton)
        addTextConstraint(tabLabel, 7, getScale())
        local tabStroke = make("UIStroke", {Color=COLORS.Line, Thickness=1.2, Transparency=0.16}, tabButton)
        local activeMark = make("Frame", {Name="ActiveMark", AnchorPoint=Vector2.new(0,0.5), Position=UDim2.new(0,-2,0.5,0), Size=UDim2.new(0,3,0,math.max(12,rowHeight()-14)), BackgroundColor3=COLORS.Accent, BorderSizePixel=0, Visible=false}, tabButton)
        round(activeMark, 3)
        tabButton.MouseEnter:Connect(function()
            if window._active ~= nil and window._active.Button ~= tabButton then
                TweenService:Create(tabButton, TweenInfo.new(0.12), {BackgroundColor3=COLORS.ComponentHover}):Play()
            end
        end)
        tabButton.MouseLeave:Connect(function()
            if window._active == nil or window._active.Button ~= tabButton then
                TweenService:Create(tabButton, TweenInfo.new(0.12), {BackgroundColor3=COLORS.Component}):Play()
            end
        end)
        local tabPage = make("ScrollingFrame", {Name=tabName, Size=UDim2.fromScale(1,1), BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=2, ScrollBarImageColor3=COLORS.Line, Visible=false, CanvasSize=UDim2.new(), AutomaticCanvasSize=Enum.AutomaticSize.Y}, pages)
        make("UIListLayout", {Padding=UDim.new(0,7), SortOrder=Enum.SortOrder.LayoutOrder}, tabPage)
        make("UIPadding", {PaddingTop=UDim.new(0,2), PaddingRight=UDim.new(0,5), PaddingBottom=UDim.new(0,4)}, tabPage)
        local tab = {Name=tabName, Page=tabPage, Button=tabButton, Label=tabLabel, _order=0}
        local function activate()
            -- Ignore repeated taps on the already active tab to prevent visual flicker.
            if window._active == tab then return end
            settingsIsActive = false
            if settingsButton then
                settingsButton.BackgroundColor3 = COLORS.Component
                settingsButton.TextColor3 = COLORS.Text
            end
            window._initialTabNeutral = false
            for _, item in ipairs(window._tabs) do
                item.Page.Visible = false
                item.Button.BackgroundColor3 = COLORS.Component
                item.Label.TextColor3 = COLORS.Text
                item.Label.TextStrokeColor3 = Color3.fromRGB(255,45,85)
                item.Label.TextStrokeTransparency = 1
                local inactiveIcon = item.Button:FindFirstChild("TabIcon")
                setTabIconColor(inactiveIcon, COLORS.Accent)
                local stroke = item.Button:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Color = false and Color3.fromRGB(112,55,69) or COLORS.Line
                    stroke.Transparency = false and 0.24 or 0.42
                    stroke.Thickness = false and 1 or 1
                end
                local mark = item.Button:FindFirstChild("ActiveMark")
                if mark then mark.Visible = false end
            end
            tabPage.Visible = true
            tabButton.BackgroundColor3 = COLORS.Accent
            tabLabel.TextColor3 = COLORS.Text
            tabLabel.TextStrokeColor3 = Color3.fromRGB(255,45,85)
            tabLabel.TextStrokeTransparency = 1
            local selectedIcon = tabButton:FindFirstChild("TabIcon")
            -- Selected tabs use the theme text color for the entire icon so it stays visible
            -- against the accent-filled selected tab; no black or mixed-color fragments.
            setTabIconColor(selectedIcon, COLORS.Text)
            -- Selection is shown by the tab fill and ActiveMark, not a glowing outline.
            tabStroke.Color = COLORS.Accent
            tabStroke.Transparency = 0.16
            tabStroke.Thickness = 1.4
            activeMark.Visible = false
            window._active = tab
        end
        tab.Select = activate
        -- Use the tab's own button for input so its text and icon area activate together.
        bindOrbitShockwave(tabButton)
        tabButton.Activated:Connect(function()
            activate()
        end)
        tabButton.LayoutOrder = #window._tabs + 1
        table.insert(window._tabs, tab)
        if window._active == nil and not creatingLibrarySettingsTab then
            tabPage.Visible = true
            window._active = tab
            tabButton.BackgroundColor3 = COLORS.Accent
            tabLabel.TextColor3 = COLORS.Text
            tabLabel.TextStrokeColor3 = Color3.fromRGB(255,45,85)
            tabLabel.TextStrokeTransparency = 1
            setTabIconColor(tabButton:FindFirstChild("TabIcon"), COLORS.Text)
            tabStroke.Color = COLORS.Accent
            tabStroke.Transparency = 0.16
            tabStroke.Thickness = 1.4
            activeMark.Visible = false
        end

        local function nextOrder(obj)
            tab._order += 1
            obj.LayoutOrder = tab._order
            return obj
        end
        local function component(name, height)
            local frame = make("Frame", {
                Name=name, Size=UDim2.new(1,0,0,height or rowHeight()),
                BackgroundColor3=COLORS.Component, BackgroundTransparency=0.3, BorderSizePixel=0, ClipsDescendants=true,
            }, tabPage)
            round(frame, cornerRadius(10, 3))
            if false then
                local accentRail = make("Frame", {
                    Name="ContrastComponentAccent", Position=UDim2.new(0,0,0.5,-7),
                    Size=UDim2.new(0,2,0,14), BackgroundColor3=COLORS.Accent,
                    BackgroundTransparency=0.28, BorderSizePixel=0, ZIndex=2,
                }, frame)
                round(accentRail, 2)
            end
            local stroke
            if false then
                stroke = make("UIStroke", {Color=Color3.fromRGB(128,128,128), Thickness=1, Transparency=0}, frame)
            else
                stroke = make("UIStroke", {
                    Color=COLORS.Line, Thickness=1,
                    Transparency=ACTIVE_THEME == "Modern" and 0.42 or (false and 0.24 or 0.34),
                }, frame)
                frame.MouseEnter:Connect(function()
                    if not frame.Parent then return end
                    TweenService:Create(frame, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        BackgroundColor3=COLORS.ComponentHover,
                    }):Play()
                    if stroke.Parent then
                        TweenService:Create(stroke, TweenInfo.new(0.12), {Color=COLORS.Accent, Transparency=0.12}):Play()
                    end
                end)
                frame.MouseLeave:Connect(function()
                    if not frame.Parent then return end
                    TweenService:Create(frame, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        BackgroundColor3=COLORS.Component,
                    }):Play()
                    if stroke.Parent then
                        TweenService:Create(stroke, TweenInfo.new(0.14), {
                            Color=COLORS.Line, Transparency=ACTIVE_THEME == "Modern" and 0.42 or (false and 0.24 or 0.34),
                        }):Play()
                    end
                end)
            end
            return nextOrder(frame)
        end
        local function componentName(parent, name, rightWidth)
            return label(parent, name or "", {Size=UDim2.new(1,-(rightWidth or 12),1,0), Position=UDim2.new(0,9,0,0), MaxTextSize=getScale(), MinTextSize=7})
        end

        function tab:CreateButton(opts)
            opts=opts or {}
            local frame=component("Button",rowHeight())
            local txt=componentName(frame,opts.Name or "Button",62)
            local clickText=label(frame,"Click",{Name="ClickHint",Size=UDim2.new(0,48,1,0),Position=UDim2.new(1,-54,0,0),TextXAlignment=Enum.TextXAlignment.Right,TextColor3=false and Color3.fromRGB(0,0,128) or COLORS.Accent,MaxTextSize=getScale(),MinTextSize=5})
            clickText.ZIndex=2
            if false then clickText.Font=Enum.Font.ArialBold end
            local hit=make("TextButton",{Name="Hitbox",Text="",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=1,AutoButtonColor=false},frame)
            bindOrbitShockwave(hit)
            hit.MouseButton1Click:Connect(function() if type(opts.Callback)=="function" then task.spawn(opts.Callback) end end)
            return {Frame=frame,Label=txt,ClickLabel=clickText}
        end

        function tab:CreateToggle(opts)
            opts=opts or {}; local frame=component("Toggle",rowHeight()); componentName(frame,opts.Name or "Toggle",38)
            local state=opts.Value == true or opts.ValueRn == true
            local track=make("Frame",{Name="Track",AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-7,0.5,0),Size=UDim2.new(0,34,0,18),BackgroundColor3=state and COLORS.Accent or Color3.fromRGB(65,65,65),BackgroundTransparency=0.3,BorderSizePixel=0},frame); round(track,8)
            local knob=make("Frame",{Name="Knob",Position=state and UDim2.new(1,-16,0,0) or UDim2.new(0,1,0,0),Size=UDim2.new(0,18,0,18),BackgroundColor3=Color3.fromRGB(250,250,250),BorderSizePixel=0},track); round(knob,8)
            local hit=make("TextButton",{Name="Hitbox",Text="",BackgroundTransparency=1,Size=UDim2.fromScale(1,1)},frame)
            bindOrbitShockwave(hit)
            local function set(v,call)
                state=v==true
                TweenService:Create(track,TweenInfo.new(.12),{BackgroundColor3=state and COLORS.Accent or Color3.fromRGB(65,65,65)}):Play()
                knob:TweenPosition(state and UDim2.new(1,-16,0,0) or UDim2.new(0,1,0,0),Enum.EasingDirection.Out,Enum.EasingStyle.Quad,.12,true)
                if call and type(opts.Callback)=="function" then task.spawn(opts.Callback,state) end
                if call and not window._destroying then markConfigChanged() end
            end
            hit.MouseButton1Click:Connect(function() set(not state,true) end)
            local toggleControl = {Frame=frame,GetValue=function() return state end,SetValue=function(_,v) set(v,true) end}
            window:RegisterConfigControl(opts.Flag or (tab.Name .. "/" .. tostring(opts.Name or "Toggle")), function() return state end, function(v) set(v,true) end)
            if not opts.LibrarySetting then
                table.insert(toggleCleanups, function()
                    if state then set(false, true) end
                end)
            end
            return toggleControl
        end

        function tab:CreateSlider(opts)
            opts=opts or {}; local frame=component("Slider",43); componentName(frame,opts.Name or "Slider",48)
            local min,max=1,100
            if type(opts.Range)=="table" then min=tonumber(opts.Range[1]) or 1; max=tonumber(opts.Range[2]) or 100
            elseif type(opts.Range)=="number" then max=opts.Range
            elseif type(opts.Range)=="string" then local a,b=opts.Range:match("([%-]?%d+)%s*[%-%:]%s*([%-]?%d+)"); min=tonumber(a) or 1; max=tonumber(b) or 100 end
            min=tonumber(opts.Min) or min; max=tonumber(opts.Max) or max; if max<=min then max=min+1 end
            local value=math.clamp(tonumber(opts.Value) or min,min,max)
            local valueText=label(frame,tostring(value),{Size=UDim2.new(0,38,0,14),Position=UDim2.new(1,-43,0,2),TextXAlignment=Enum.TextXAlignment.Right,MaxTextSize=getScale(),MinTextSize=7,TextColor3=COLORS.Muted})
            local rail=make("Frame",{Name="Rail",Position=UDim2.new(0,9,1,-12),Size=UDim2.new(1,-18,0,4),BackgroundColor3=Color3.fromRGB(65,65,65),BackgroundTransparency=0.3,BorderSizePixel=0},frame); round(rail,4)
            if ACTIVE_THEME == "Clock" then attachClockClickSound(rail) end
            bindOrbitShockwave(rail)
            local fill=make("Frame",{Name="Fill",Size=UDim2.new((value-min)/(max-min),0,1,0),BackgroundColor3=COLORS.Accent,BorderSizePixel=0},rail); round(fill,4)
            local thumb=make("Frame",{Name="Thumb",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new((value-min)/(max-min),0,.5,0),Size=UDim2.new(0,18,0,18),BackgroundColor3=Color3.fromRGB(250,250,250),BorderSizePixel=0,ZIndex=3,Visible=ACTIVE_THEME ~= "Default"},rail); round(thumb,20); make("UIStroke",{Color=COLORS.Accent,Thickness=1},thumb)
            if ACTIVE_THEME == "Clock" then attachClockClickSound(thumb) end
            bindOrbitShockwave(thumb)
            local dragging=false
            local function update(input,call)
                local pct=math.clamp((input.Position.X-rail.AbsolutePosition.X)/math.max(rail.AbsoluteSize.X,1),0,1)
                local raw=min+(max-min)*pct
                local step=tonumber(opts.Increment or opts.Step) or 1
                value=math.clamp(math.floor((raw-min)/step+0.5)*step+min,min,max)
                local normalized=(value-min)/(max-min)
                fill.Size=UDim2.new(normalized,0,1,0); thumb.Position=UDim2.new(normalized,0,.5,0); valueText.Text=tostring(value)
                if call and type(opts.Callback)=="function" then task.spawn(opts.Callback,value) end
                if call then markConfigChanged() end
            end
            local function begin(input) dragging=true; update(input,true) end
            thumb.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then begin(input) end end)
            rail.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then begin(input) end end)
            UserInputService.InputChanged:Connect(function(input) if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then update(input,true) end end)
            UserInputService.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end end)
            local sliderControl = {Frame=frame,GetValue=function() return value end,SetValue=function(_,v) value=math.clamp(tonumber(v) or min,min,max); local p=(value-min)/(max-min); fill.Size=UDim2.new(p,0,1,0); thumb.Position=UDim2.new(p,0,.5,0); valueText.Text=tostring(value); if type(opts.Callback)=="function" then task.spawn(opts.Callback,value) end; markConfigChanged() end}
            window:RegisterConfigControl(opts.Flag or (tab.Name .. "/" .. tostring(opts.Name or "Slider")), function() return value end, function(v) sliderControl:SetValue(v) end)
            return sliderControl
        end

        function tab:CreateParagraph(ParagraphSettings)
            -- Rayfield (original) paragraph API:
            -- Tab:CreateParagraph({Title = "...", Content = "..."})
            -- Paragraph:Set({Title = "...", Content = "..."})
            ParagraphSettings = ParagraphSettings or {}

            local ParagraphValue = {}
            local Paragraph = make("Frame", {
                Name = "Paragraph",
                Size = UDim2.new(1, -10, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = COLORS.Component,
                BackgroundTransparency = 0.3,
                BorderSizePixel = 0
            }, tabPage)
            round(Paragraph, cornerRadius(9, 0))
            nextOrder(Paragraph)

            local ParagraphStroke = make("UIStroke", {
                Color = COLORS.Line,
                Thickness = 1,
                Transparency = 1
            }, Paragraph)

            make("UIPadding", {
                PaddingTop = UDim.new(0, 8),
                PaddingBottom = UDim.new(0, 8),
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10)
            }, Paragraph)

            make("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 5)
            }, Paragraph)

            local Title = make("TextLabel", {
                Name = "Title",
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = tostring(ParagraphSettings.Title or ""),
                TextColor3 = COLORS.Text,
                Font = Enum.Font.GothamBold,
                TextSize = getScale(),
                TextScaled = false,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextTransparency = 1
            }, Paragraph)
            make("UITextSizeConstraint", {MinTextSize = getScale(), MaxTextSize = getScale()}, Title)

            local Content = make("TextLabel", {
                Name = "Content",
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = tostring(ParagraphSettings.Content or ""),
                TextColor3 = COLORS.Text,
                Font = Enum.Font.Gotham,
                TextSize = getScale(),
                TextScaled = false,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextTransparency = 1
            }, Paragraph)
            make("UITextSizeConstraint", {MinTextSize = getScale(), MaxTextSize = getScale()}, Content)

            TweenService:Create(Paragraph, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {
                BackgroundTransparency = 0.3
            }):Play()
            TweenService:Create(ParagraphStroke, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {
                Transparency = 0
            }):Play()
            TweenService:Create(Title, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {
                TextTransparency = 0
            }):Play()
            TweenService:Create(Content, TweenInfo.new(0.7, Enum.EasingStyle.Quint), {
                TextTransparency = 0
            }):Play()

            function ParagraphValue:Set(NewParagraphSettings)
                assert(type(NewParagraphSettings) == "table", "Paragraph:Set expects {Title = string, Content = string}")
                Title.Text = tostring(NewParagraphSettings.Title or "")
                Content.Text = tostring(NewParagraphSettings.Content or "")
            end

            return ParagraphValue
        end

        function tab:CreateSection(opts)
            local sectionName = "Section"
            if type(opts) == "string" then
                sectionName = opts
            elseif type(opts) == "table" then
                sectionName = tostring(opts.Name or opts.Title or "Section")
            end
            local frame=make("Frame",{Name="Section",Size=UDim2.new(1,0,0,26),BackgroundTransparency=1,BorderSizePixel=0},tabPage)
            nextOrder(frame)
            local txt=label(frame,sectionName,{Size=UDim2.new(1,-8,1,0),Position=UDim2.new(0,3,0,0),TextColor3=COLORS.Muted,MaxTextSize=getScale(),MinTextSize=7})
            return {Frame=frame,Label=txt}
        end

        function tab:CreateInput(opts)
            opts=opts or {}; local frame=component("Input",rowHeight()); componentName(frame,opts.Name or "Input",95)
            local input=make("TextBox",{Name="InputBox",AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-6,.5,0),Size=UDim2.new(0,110,0,controlHeight()),BackgroundColor3=controlColor(),BackgroundTransparency=0.3,BorderSizePixel=0,Text=tostring(opts.Default or ""),PlaceholderText=opts.Placeholder or "Enter...",TextColor3=COLORS.Text,PlaceholderColor3=COLORS.Muted,Font=Enum.Font.Gotham,TextSize=getScale(),TextScaled=true,ClearTextOnFocus=false},frame); round(input,cornerRadius(5,0)); if false then input.Font = Enum.Font.Arial; make("UIStroke", {Color=Color3.fromRGB(128,128,128), Thickness=1}, input) end; addTextConstraint(input,7,getScale())
            bindOrbitShockwave(input)
            input.FocusLost:Connect(function(enter) if type(opts.Callback)=="function" then task.spawn(opts.Callback,input.Text,enter) end; markConfigChanged() end)
            local inputControl = {Frame=frame,Input=input,GetValue=function() return input.Text end,SetValue=function(_,v) input.Text=tostring(v); if type(opts.Callback)=="function" then task.spawn(opts.Callback,input.Text,false) end; markConfigChanged() end}
            window:RegisterConfigControl(opts.Flag or (tab.Name .. "/" .. tostring(opts.Name or "Input")), function() return input.Text end, function(v) inputControl:SetValue(v) end)
            return inputControl
        end

        function tab:CreateDropdown(opts)
            opts=opts or {}; local frame=component("Dropdown",rowHeight()); componentName(frame,opts.Name or "Dropdown",100)
            local optionsList=opts.Options or {}
            local chosen=tostring(opts.CurrentOption or optionsList[1] or "Select")
            local function closedText() return chosen end
            local function openedText() return chosen end
            local drop=make("TextButton",{Name="Select",AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-5,.5,0),Size=UDim2.new(0,116,0,controlHeight()),BackgroundColor3=controlColor(),BackgroundTransparency=0.3,BorderSizePixel=0,Text=closedText(),TextColor3=COLORS.Text,Font=Enum.Font.Gotham,TextSize=getScale(),TextScaled=true,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=Enum.TextXAlignment.Left,AutoButtonColor=false,ZIndex=4},frame)
            round(drop,cornerRadius(5,0)); if false then drop.Font = Enum.Font.Arial; make("UIStroke", {Color=Color3.fromRGB(128,128,128), Thickness=1}, drop) end; addTextConstraint(drop,7,getScale())
            bindOrbitShockwave(drop)
            make("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,17)},drop)
            local arrow=make("TextLabel",{Name="DropdownArrow",AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-2,.5,0),Size=UDim2.new(0,12,0,20),BackgroundTransparency=1,Text="v",Rotation=0,TextColor3=COLORS.Text,Font=false and Enum.Font.ArialBold or Enum.Font.GothamBold,TextSize=14,TextScaled=false,TextXAlignment=Enum.TextXAlignment.Center,TextYAlignment=Enum.TextYAlignment.Center,ZIndex=5},drop)
            local popup
            local popupTween
            local function closePopup()
                if popup then
                    local oldPopup = popup
                    popup = nil
                    if popupTween then pcall(function() popupTween:Cancel() end); popupTween=nil end
                    local closeTween = TweenService:Create(oldPopup, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Size = UDim2.new(oldPopup.Size.X.Scale, oldPopup.Size.X.Offset, 0, 0),
                        Position = oldPopup.Position - UDim2.fromOffset(0, 4),
                    })
                    closeTween:Play()
                    closeTween.Completed:Connect(function() if oldPopup.Parent then oldPopup:Destroy() end end)
                end
                drop.Text=closedText()
                arrow.Text="v"
                arrow.Rotation=0
            end
            local function choose(value)
                chosen=tostring(value); closePopup()
                if type(opts.Callback)=="function" then task.spawn(opts.Callback,value) end
                markConfigChanged()
            end
            local function openPopup()
                if popup then closePopup(); return end
                if #optionsList==0 then return end
                local rowH=math.max(30,controlHeight())
                local totalRows=math.ceil(#optionsList/2)
                local visibleRows=math.min(totalRows,3)
                local camera=workspace.CurrentCamera
                local viewport=camera and camera.ViewportSize or Vector2.new(800,600)
                local popupWidth=math.min(math.max(200,drop.AbsoluteSize.X),math.max(180,viewport.X-8))
                local screenX=math.clamp(drop.AbsolutePosition.X,4,math.max(4,viewport.X-popupWidth-4))
                local screenY=drop.AbsolutePosition.Y+drop.AbsoluteSize.Y+2
                local targetPosition=UDim2.fromOffset(screenX,screenY)
                local popupHeight=visibleRows*rowH+38
                -- Parent the menu to the ScreenGui, not the scrolling tab. This anchors it directly below the dropdown control and prevents it appearing at the top of the tab.
                popup=make("Frame",{Name="DropdownOptions",Position=targetPosition-UDim2.fromOffset(0,7),Size=UDim2.new(0,popupWidth,0,0),BackgroundColor3=popupColor(),BorderSizePixel=false and 1 or 0,ZIndex=200,ClipsDescendants=true},gui)
                round(popup,cornerRadius(6,0)); make("UIStroke",{Color=COLORS.Line,Thickness=1,Transparency=false and 0 or 0.15},popup)
                local closeButton=make("TextButton",{Name="CloseButton",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-5,0,4),Size=UDim2.new(0,21,0,20),BackgroundColor3=COLORS.Tab,BorderSizePixel=0,Text="×",TextColor3=COLORS.Text,Font=Enum.Font.GothamBold,TextSize=16,TextScaled=false,AutoButtonColor=false,ZIndex=203},popup)
                round(closeButton,cornerRadius(4,0))
                closeButton.MouseButton1Click:Connect(closePopup)
                local list=make("ScrollingFrame",{Name="Options",Position=UDim2.new(0,5,0,28),Size=UDim2.new(1,-10,1,-33),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollingDirection=Enum.ScrollingDirection.Y,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(0,0,0,0),ZIndex=201},popup)
                local grid=make("UIGridLayout",{Name="TwoLaneLayout",CellSize=UDim2.new(0.5,-3,0,rowH),CellPadding=UDim2.new(0,4,0,4),SortOrder=Enum.SortOrder.LayoutOrder},list)
                for i,value in ipairs(optionsList) do
                    local item=make("TextButton",{Name="Option",LayoutOrder=i,Text=tostring(value),TextColor3=(false and tostring(value)==chosen) and Color3.fromRGB(255,255,255) or COLORS.Text,Font=classicFont(),TextSize=getScale(),TextScaled=true,TextTruncate=Enum.TextTruncate.AtEnd,BackgroundColor3=tostring(value)==chosen and COLORS.TabSelected or COLORS.Tab,BorderSizePixel=0,AutoButtonColor=false,ZIndex=202},list)
                    round(item,cornerRadius(4,0)); if false then make("UIStroke",{Color=Color3.fromRGB(128,128,128),Thickness=1},item) end; make("UIPadding",{PaddingLeft=UDim.new(0,5),PaddingRight=UDim.new(0,3)},item); addTextConstraint(item,7,getScale())
                    bindOrbitShockwave(item)
                    item.MouseButton1Click:Connect(function() choose(value) end)
                end
                local function updateCanvas()
                    list.CanvasSize=UDim2.new(0,0,0,grid.AbsoluteContentSize.Y+2)
                end
                grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)
                updateCanvas()
                drop.Text=openedText()
                arrow.Text="^"
                arrow.Rotation=0
                popupTween = TweenService:Create(popup, TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                    Position = targetPosition,
                    Size = UDim2.new(0,popupWidth,0,popupHeight),
                })
                popupTween:Play()
            end
            drop.MouseButton1Click:Connect(openPopup)
            tabPage:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                if popup then closePopup() end
            end)
            local dropdownControl = {Frame=frame,GetValue=function() return chosen end,SetValue=function(_,v) chosen=tostring(v); drop.Text=popup and openedText() or closedText(); if type(opts.Callback)=="function" then task.spawn(opts.Callback,chosen) end; markConfigChanged() end,Open=openPopup,Close=closePopup}
            window:RegisterConfigControl(opts.Flag or (tab.Name .. "/" .. tostring(opts.Name or "Dropdown")), function() return chosen end, function(v) dropdownControl:SetValue(v) end)
            return dropdownControl
        end

        function tab:CreateLabel(opts)
            opts = type(opts) == "table" and opts or {Name = tostring(opts or "Label")}
            local frame = make("Frame", {Name="Label", Size=UDim2.new(1,0,0,opts.Height or 24), BackgroundTransparency=1, BorderSizePixel=0}, tabPage)
            nextOrder(frame)
            local txt = label(frame, opts.Name or opts.Text or "Label", {Position=UDim2.new(0,4,0,0), Size=UDim2.new(1,-8,1,0), TextColor3=opts.Color or COLORS.Text, MaxTextSize=getScale(), MinTextSize=7})
            return {Frame=frame, Label=txt, SetText=function(_, value) txt.Text=tostring(value) end, SetColor=function(_, color) if typeof(color)=="Color3" then txt.TextColor3=color end end}
        end

        function tab:CreateDivider(opts)
            opts = opts or {}
            local frame = make("Frame", {Name="Divider", Size=UDim2.new(1,0,0,opts.Height or 7), BackgroundTransparency=1, BorderSizePixel=0}, tabPage)
            nextOrder(frame)
            make("Frame", {Name="Line", AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.fromScale(0.5,0.5), Size=UDim2.new(1,-8,0,1), BackgroundColor3=opts.Color or COLORS.Line, BorderSizePixel=0}, frame)
            return {Frame=frame}
        end

        function tab:CreateKeybind(opts)
            opts = opts or {}
            local frame = component("Keybind", rowHeight())
            componentName(frame, opts.Name or "Keybind", 92)
            local current = opts.KeyCode or opts.Default or Enum.KeyCode.RightControl
            if typeof(current) == "string" then current = Enum.KeyCode[current] or Enum.KeyCode.RightControl end
            if typeof(current) ~= "EnumItem" then current = Enum.KeyCode.RightControl end
            local listening = false
            local button = make("TextButton", {Name="KeyButton", AnchorPoint=Vector2.new(1,.5), Position=UDim2.new(1,-6,.5,0), Size=UDim2.new(0,100,0,controlHeight()), BackgroundColor3=controlColor(), BackgroundTransparency=0.3, BorderSizePixel=0, Text=current.Name, TextColor3=COLORS.Text, Font=Enum.Font.Gotham, TextSize=getScale(), TextScaled=true, AutoButtonColor=false}, frame)
            round(button,cornerRadius(5,0)); if false then button.Font=Enum.Font.Arial; make("UIStroke",{Color=Color3.fromRGB(128,128,128),Thickness=1},button) end; addTextConstraint(button,7,getScale())
            bindOrbitShockwave(button)
            button.MouseButton1Click:Connect(function() listening=true; button.Text="Press key..." end)
            local connection
            connection=UserInputService.InputBegan:Connect(function(input, processed)
                if not button.Parent then if connection then connection:Disconnect() end; return end
                if listening then
                    if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
                        current=input.KeyCode; listening=false; button.Text=current.Name
                        if type(opts.Callback)=="function" then task.spawn(opts.Callback,current) end
                        markConfigChanged()
                    elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 then
                        current=input.UserInputType; listening=false; button.Text=current.Name:gsub("MouseButton", "Mouse ")
                        if type(opts.Callback)=="function" then task.spawn(opts.Callback,current) end
                        markConfigChanged()
                    end
                elseif not processed and input.KeyCode == current and type(opts.Callback)=="function" then
                    task.spawn(opts.Callback,current)
                end
            end)
            local keybindControl = {Frame=frame, Button=button, GetValue=function() return current end,
                SetValue=function(_, key) if typeof(key)=="string" then key=Enum.KeyCode[key] end; if typeof(key)=="EnumItem" then current=key; button.Text=current.Name; if type(opts.Callback)=="function" then task.spawn(opts.Callback,current) end; markConfigChanged() end end,
                BeginCapture=function() listening=true; button.Text="Press key..." end,
                Destroy=function() if connection then connection:Disconnect() end; if frame then frame:Destroy() end end}
            window:RegisterConfigControl(opts.Flag or (tab.Name .. "/" .. tostring(opts.Name or "Keybind")), function() return current end, function(v) keybindControl:SetValue(v) end)
            return keybindControl
        end

        function tab:CreateMultiDropdown(opts)
            opts=opts or {}
            local frame=component("MultiDropdown",rowHeight())
            componentName(frame,opts.Name or "Multi Select",105)
            local available=opts.Options or {}
            local selected={}
            local initial=opts.CurrentOptions or opts.Default or {}
            for _,value in ipairs(initial) do selected[tostring(value)]=true end
            local function selectedText()
                local values={}
                for _,value in ipairs(available) do if selected[tostring(value)] then table.insert(values,tostring(value)) end end
                if #values==0 then return "Select..." end
                local joined=table.concat(values,", ")
                return #joined>22 and (joined:sub(1,19).."...") or joined
            end
            local button=make("TextButton",{Name="MultiSelectButton",AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-5,.5,0),Size=UDim2.new(0,116,0,controlHeight()),BackgroundColor3=controlColor(),BackgroundTransparency=0.3,BorderSizePixel=0,Text=selectedText().." ▾",TextColor3=COLORS.Text,Font=Enum.Font.Gotham,TextSize=getScale(),TextScaled=true,TextTruncate=Enum.TextTruncate.AtEnd,AutoButtonColor=false,ZIndex=4},frame)
            round(button,cornerRadius(5,0)); if false then button.Font=Enum.Font.Arial; make("UIStroke",{Color=Color3.fromRGB(128,128,128),Thickness=1},button) end; addTextConstraint(button,7,getScale())
            bindOrbitShockwave(button)
            local popup
            local function closePopup() if popup then popup:Destroy(); popup=nil end; if button.Parent then button.Text=selectedText().." ▾" end end
            local function toggle(value)
                local key=tostring(value); selected[key]=not selected[key] or nil
                if type(opts.Callback)=="function" then
                    local result={}; for _,v in ipairs(available) do if selected[tostring(v)] then table.insert(result,v) end end
                    task.spawn(opts.Callback,result)
                end
                markConfigChanged()
                if popup and popup.Parent then
                    for _,child in ipairs(popup:GetDescendants()) do
                        if child:IsA("TextButton") and child:GetAttribute("OptionValue")==key then child.Text=(selected[key] and "✓  " or "   ")..key; child.BackgroundColor3=selected[key] and COLORS.TabSelected or COLORS.Tab; child.TextColor3=(false and selected[key]) and Color3.fromRGB(255,255,255) or COLORS.Text end
                    end
                    button.Text=selectedText().." ▴"
                end
            end
            local popupTween
            local function openPopup()
                if popup then closePopup(); return end
                if #available==0 then return end
                local rowH=math.max(30,controlHeight())
                local maxRows=math.min(#available,3)
                local camera=workspace.CurrentCamera
                local viewport=camera and camera.ViewportSize or Vector2.new(800,600)
                local popupWidth=math.min(math.max(200,button.AbsoluteSize.X),math.max(180,viewport.X-8))
                local screenX=math.clamp(button.AbsolutePosition.X,4,math.max(4,viewport.X-popupWidth-4))
                local screenY=button.AbsolutePosition.Y+button.AbsoluteSize.Y+2
                -- Match the regular Dropdown: parent to ScreenGui and position from absolute screen coordinates.
                local targetPosition=UDim2.fromOffset(screenX,screenY)
                local popupHeight=maxRows*rowH+38
                popup=make("Frame",{Name="MultiDropdownOptions",Position=targetPosition-UDim2.fromOffset(0,7),Size=UDim2.new(0,popupWidth,0,0),BackgroundColor3=popupColor(),BorderSizePixel=false and 1 or 0,ZIndex=200,ClipsDescendants=true},gui)
                round(popup,cornerRadius(6,0)); make("UIStroke",{Color=COLORS.Line,Thickness=1,Transparency=false and 0 or 0.15},popup)
                local closeButton=make("TextButton",{Name="CloseButton",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-5,0,4),Size=UDim2.new(0,21,0,20),BackgroundColor3=COLORS.Tab,BorderSizePixel=0,Text="×",TextColor3=COLORS.Text,Font=Enum.Font.GothamBold,TextSize=16,TextScaled=false,AutoButtonColor=false,ZIndex=203},popup)
                round(closeButton,cornerRadius(4,0))
                closeButton.MouseButton1Click:Connect(closePopup)
                local list=make("ScrollingFrame",{Name="Options",Position=UDim2.new(0,5,0,28),Size=UDim2.new(1,-10,1,-33),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.new(0,0,0,#available*rowH),ZIndex=201},popup)
                for i,value in ipairs(available) do
                    local key=tostring(value); local on=selected[key]==true
                    local item=make("TextButton",{Name="Option",Text=(on and "✓  " or "   ")..key,TextColor3=(false and on) and Color3.fromRGB(255,255,255) or COLORS.Text,Font=classicFont(),TextSize=getScale(),TextScaled=true,TextTruncate=Enum.TextTruncate.AtEnd,TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.new(0,0,0,(i-1)*rowH),Size=UDim2.new(1,-2,0,rowH),BackgroundColor3=on and COLORS.TabSelected or COLORS.Tab,BorderSizePixel=0,AutoButtonColor=false,ZIndex=202},list)
                    item:SetAttribute("OptionValue",key); round(item,cornerRadius(4,0)); make("UIPadding",{PaddingLeft=UDim.new(0,7),PaddingRight=UDim.new(0,4)},item); addTextConstraint(item,7,getScale())
                    bindOrbitShockwave(item)
                    item.MouseButton1Click:Connect(function() toggle(value) end)
                end
                button.Text=selectedText().." ▴"
                popupTween=TweenService:Create(popup,TweenInfo.new(0.20,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{
                    Position=targetPosition,
                    Size=UDim2.new(0,popupWidth,0,popupHeight),
                })
                popupTween:Play()
            end
            button.MouseButton1Click:Connect(openPopup)
            tabPage:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                if popup then closePopup() end
            end)
            local multiControl = {Frame=frame,GetValue=function() local result={}; for _,v in ipairs(available) do if selected[tostring(v)] then table.insert(result,v) end end; return result end,
                SetValue=function(_,values,call) selected={}; for _,v in ipairs(values or {}) do selected[tostring(v)]=true end; if popup then closePopup() end; button.Text=selectedText().." ▾"; if call~=false and type(opts.Callback)=="function" then task.spawn(opts.Callback,values or {}) end; markConfigChanged() end,
                Refresh=function(_,newOptions) available=newOptions or {}; if popup then closePopup() end; button.Text=selectedText().." ▾" end, Open=openPopup, Close=closePopup}
            window:RegisterConfigControl(opts.Flag or (tab.Name .. "/" .. tostring(opts.Name or "Multi Select")), function() return multiControl:GetValue() end, function(v) multiControl:SetValue(v,true) end)
            return multiControl
        end

        function tab:CreateColorPicker(opts)
            opts=opts or {}; local frame=component("ColorPicker",146); componentName(frame,opts.Name or "Color",0)
            local current=opts.CurrentColor or opts.Color or Color3.fromRGB(233,2,200)
            if typeof(current)~="Color3" then current=Color3.fromRGB(233,2,200) end
            local h,s,v=current:ToHSV()
            local picker=make("Frame",{Name="Picker",Position=UDim2.new(0,8,0,25),Size=UDim2.new(1,-16,0,67),BackgroundColor3=Color3.fromHSV(h,1,1),BorderSizePixel=0,ClipsDescendants=true},frame); round(picker,5)
            local sat=make("Frame",{Name="SaturationValue",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(255,255,255),BorderSizePixel=0},picker); round(sat,5)
            make("UIGradient",{Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(h,1,1))},sat)
            local black=make("Frame",{Name="BlackOverlay",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BorderSizePixel=0},sat); round(black,5)
            make("UIGradient",{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)})},black)
            local cursor=make("Frame",{Name="ColorCursor",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(s,0,1-v,0),Size=UDim2.new(0,13,0,13),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=4},picker); round(cursor,10); make("UIStroke",{Color=Color3.new(0,0,0),Thickness=1},cursor)
            local hue=make("Frame",{Name="Hue",Position=UDim2.new(0,0,1,-20),Size=UDim2.new(1,0,0,7),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0},frame); round(hue,4)
            make("UIGradient",{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,0,0)),ColorSequenceKeypoint.new(.17,Color3.fromRGB(255,255,0)),ColorSequenceKeypoint.new(.33,Color3.fromRGB(0,255,0)),ColorSequenceKeypoint.new(.5,Color3.fromRGB(0,255,255)),ColorSequenceKeypoint.new(.67,Color3.fromRGB(0,0,255)),ColorSequenceKeypoint.new(.83,Color3.fromRGB(255,0,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,0,0))})},hue)
            local hueKnob=make("Frame",{Name="HueThumb",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(h,0,.5,0),Size=UDim2.new(0,10,0,16),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=3},hue); round(hueKnob,3); make("UIStroke",{Color=Color3.fromRGB(20,20,20),Thickness=1},hueKnob)
            local rgb=make("Frame",{Name="RGBInputs",Position=UDim2.new(0,0,1,-11),Size=UDim2.new(1,0,0,11),BackgroundTransparency=1},frame)
            local boxes={}
            for i,channel in ipairs({"R","G","B"}) do
                local box=make("TextBox",{Name=channel,Position=UDim2.new((i-1)/3,0,0,0),Size=UDim2.new(1/3,-3,1,0),BackgroundColor3=controlColor(),BackgroundTransparency=0.3,BorderSizePixel=0,Text="0",TextColor3=COLORS.Text,Font=Enum.Font.Gotham,TextSize=getScale(),TextScaled=true,ClearTextOnFocus=false},rgb); round(box,3); addTextConstraint(box,7,getScale()); boxes[i]=box
            end
            local function refresh(call)
                current=Color3.fromHSV(h,s,v); picker.BackgroundColor3=Color3.fromHSV(h,1,1); sat:FindFirstChildOfClass("UIGradient").Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromHSV(h,1,1)); cursor.Position=UDim2.new(s,0,1-v,0); hueKnob.Position=UDim2.new(h,0,.5,0)
                local r,g,b=math.floor(current.R*255+.5),math.floor(current.G*255+.5),math.floor(current.B*255+.5)
                boxes[1].Text=tostring(r); boxes[2].Text=tostring(g); boxes[3].Text=tostring(b)
                if call and type(opts.Callback)=="function" then task.spawn(opts.Callback,current,{r,g,b}) end
                if call then markConfigChanged() end
            end
            local dragSat,dragHue=false,false
            local function setSat(input) s=math.clamp((input.Position.X-picker.AbsolutePosition.X)/picker.AbsoluteSize.X,0,1); v=1-math.clamp((input.Position.Y-picker.AbsolutePosition.Y)/picker.AbsoluteSize.Y,0,1); refresh(true) end
            local function setHue(input) h=math.clamp((input.Position.X-hue.AbsolutePosition.X)/hue.AbsoluteSize.X,0,1); refresh(true) end
            if ACTIVE_THEME == "Clock" then attachClockClickSound(picker); attachClockClickSound(hue) end
            bindOrbitShockwave(picker)
            bindOrbitShockwave(hue)
            picker.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragSat=true; setSat(input) end end)
            hue.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragHue=true; setHue(input) end end)
            UserInputService.InputChanged:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then if dragSat then setSat(input) elseif dragHue then setHue(input) end end end)
            UserInputService.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragSat=false; dragHue=false end end)
            for i,box in ipairs(boxes) do
                bindOrbitShockwave(box)
                box.FocusLost:Connect(function() local vals={tonumber(boxes[1].Text),tonumber(boxes[2].Text),tonumber(boxes[3].Text)}; for n=1,3 do vals[n]=math.clamp(math.floor(vals[n] or 0),0,255) end; current=Color3.fromRGB(vals[1],vals[2],vals[3]); h,s,v=current:ToHSV(); refresh(true) end)
            end
            refresh(false)
            local colorControl = {Frame=frame,GetValue=function() return current end,SetValue=function(_,color) if typeof(color)=="Color3" then current=color; h,s,v=current:ToHSV(); refresh(true) end end}
            window:RegisterConfigControl(opts.Flag or (tab.Name .. "/" .. tostring(opts.Name or "Color")), function() return current end, function(v) colorControl:SetValue(v) end)
            return colorControl
        end

        -- Friendly alias: both CreateColor and CreateColorPicker work.
        tab.CreateColor = tab.CreateColorPicker

        function tab:CreateNotification(opts)
            local manager=getNotificationManager(gui)
            if not manager then return nil end
            return manager.Show(opts or {})
        end

        return tab
    end

    -- Settings is a normal library page, opened from the gear button in the header.
    creatingLibrarySettingsTab = true
    settingsTab = window:CreateTab({Name="Settings", Icon="⚙"})
    creatingLibrarySettingsTab = false
    settingsTab.Button.Parent = nil -- keep the page out of the right-side tab list; the header gear is its tab button.
    local settingsPage = settingsTab.Page
    settingsButton.Activated:Connect(function()
        settingsTab:Select()
        settingsIsActive = true
        settingsButton.BackgroundColor3 = COLORS.Accent
        settingsButton.TextColor3 = Color3.fromRGB(17,22,8)
    end)

    local function settingsButtonReset()
        settingsIsActive = false
        settingsButton.BackgroundColor3 = COLORS.Component
        settingsButton.TextColor3 = COLORS.Text
    end
    for _, tabItem in ipairs(window._tabs) do
        if tabItem ~= settingsTab and tabItem.Button then
            tabItem.Button.Activated:Connect(settingsButtonReset)
        end
    end

    settingsTab:CreateSection({Name="Window Mode"})
    local windowTypeDropdown = settingsTab:CreateDropdown({
        Name = "Window Type",
        Options = {"Right", "Left", "Down", "Up"},
        CurrentOption = windowType,
        Callback = function(value)
            local resolved = window:SetWindowType(value)
            window.ResolvedWindowType = resolved
        end,
        Flag = "Window/WindowType",
    })

    settingsTab:CreateSection({Name="Minimize Transparency"})
    local transparencyInput
    transparencyInput = settingsTab:CreateInput({Name="Minimize Transparency", Default=tostring(minimizeTransparency), Placeholder="0 - 1", Callback=function(text)
        local value = tonumber(text)
        if not value then
            transparencyInput:SetValue(minimizeTransparency)
            return
        end
        minimizeTransparency = math.clamp(value, 0, 1)
        transparencyInput:SetValue(minimizeTransparency)
        restore.BackgroundTransparency = minimizeTransparency
        restoreStroke.Transparency = math.clamp(0.2 + minimizeTransparency * 0.7, 0, 1)
    end})

    settingsTab:CreateSection({Name="Gui Size"})
    local currentSize = root.AbsoluteSize
    local pendingTall = (currentSize.Y > 0 and currentSize.Y) or root.Size.Y.Offset
    local pendingLong = (currentSize.X > 0 and currentSize.X) or root.Size.X.Offset
    local defaultHeight = math.floor(pendingLong)
    local defaultTall = math.floor(pendingTall)
    local heightInput = settingsTab:CreateInput({Name="Height (Default " .. tostring(defaultHeight) .. ")", Default=tostring(defaultHeight), Placeholder="260 - 1100", Callback=function(text)
        pendingLong = tonumber(text) or pendingLong
    end})
    local tallInput = settingsTab:CreateInput({Name="Tall (Default " .. tostring(defaultTall) .. ")", Default=tostring(defaultTall), Placeholder="195 - 825", Callback=function(text)
        pendingTall = tonumber(text) or pendingTall
    end})
    settingsTab:CreateButton({Name="Confirm", Callback=function()
        local camera = workspace.CurrentCamera
        local viewport = camera and camera.ViewportSize or Vector2.new(900,700)
        local maxWidth = math.max(260, math.min(1100, viewport.X - 16))
        local maxHeight = math.max(195, math.min(825, viewport.Y - 16))
        local requestedWidth = tonumber(heightInput:GetValue()) or pendingLong or root.AbsoluteSize.X
        local requestedHeight = tonumber(tallInput:GetValue()) or pendingTall or root.AbsoluteSize.Y
        local width = math.clamp(math.floor(requestedWidth), 260, maxWidth)
        local height = math.clamp(math.floor(requestedHeight), 195, maxHeight)
        root.Size = UDim2.fromOffset(width, height)
        pendingLong, pendingTall = width, height
        heightInput:SetValue(width)
        tallInput:SetValue(height)
    end})

    settingsTab:CreateSection({Name="Text Size"})
    local textSizeInput = settingsTab:CreateInput({Name="Text Size", Default=tostring(getScale()), Placeholder="7 - 24"})
    settingsTab:CreateButton({Name="Confirm", Callback=function()
        local requested = tonumber(textSizeInput:GetValue()) or getScale()
        local chosen = math.clamp(math.floor(requested), 7, 24)
        CUSTOM_TEXT_SIZE_OVERRIDE = chosen
        for _, object in ipairs(gui:GetDescendants()) do
            if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
                object.TextSize = chosen
                local constraint = object:FindFirstChildOfClass("UITextSizeConstraint")
                if constraint then
                    constraint.MinTextSize = math.max(7, chosen - 2)
                    constraint.MaxTextSize = chosen
                end
            end
        end
        textSizeInput:SetValue(chosen)
    end})



    local function collapse()
        if not root.Visible then return end
        root.Visible=false
        restore.Visible=true
    end
    minimize.MouseButton1Click:Connect(collapse)
    local function destroyWindowUI()
        -- Persist the last live state before cleanup callbacks turn toggles off.
        if configEnabled then
            window._destroying = true
            window:SaveConfiguration()
        end
        -- Turn off every active toggle and fire its callback before removing the GUI.
        for _, turnOff in ipairs(toggleCleanups) do
            pcall(turnOff)
        end
        table.clear(toggleCleanups)
        if modernDecorationConnection then modernDecorationConnection:Disconnect(); modernDecorationConnection = nil end
        -- Explicit cleanup protects against any orphaned aura/resize hint instances.
        for _, name in ipairs({"ZynzAuraOuter", "ZynzAuraInner", "ZynzModernAuraOuter", "ZynzModernAuraInner", "ResizeDirectionHint"}) do
            local orphan = gui and gui:FindFirstChild(name, true)
            if orphan then orphan:Destroy() end
        end
        if activeArrow then activeArrow:Destroy(); activeArrow = nil end
        if restoreGui and restoreGui.Parent then restoreGui:Destroy() end
        if gui and gui.Parent then gui:Destroy() end
    end
    local confirmDialog
    local function showCloseConfirmation()
        if confirmDialog and confirmDialog.Parent then return end
        confirmDialog = make("Frame", {
            Name = "CloseConfirmation", AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 260, 0, 138),
            BackgroundColor3 = COLORS.Window, BorderSizePixel = 0, ZIndex = 500,
        }, gui)
        round(confirmDialog, cornerRadius(12, 0))
        make("UIStroke", {Color = COLORS.Accent, Thickness = false and 2 or 1.5, Transparency = 0.05}, confirmDialog)
        local titleText = "Are You Sure Want To Delete Zyne?"
        local prompt = label(confirmDialog, titleText, {
            Name = "ConfirmTitle", Position = UDim2.new(0, 12, 0, 15),
            Size = UDim2.new(1, -24, 0, 42), TextXAlignment = Enum.TextXAlignment.Center,
            TextColor3 = COLORS.Text, MaxTextSize = 18, MinTextSize = 10,
        })
        prompt.ZIndex = 501
        local detail = label(confirmDialog, "This action cannot be undone.", {
            Name = "ConfirmDescription", Position = UDim2.new(0, 12, 0, 55),
            Size = UDim2.new(1, -24, 0, 20), TextXAlignment = Enum.TextXAlignment.Center,
            TextColor3 = COLORS.Muted, MaxTextSize = 12, MinTextSize = 8,
        })
        detail.ZIndex = 501
        local buttonY = 96
        local yes = make("TextButton", {
            Name = "Yes", Text = "Yes", Font = false and Enum.Font.ArialBold or Enum.Font.GothamBold,
            TextSize = 14, TextColor3 = COLORS.Text, BackgroundColor3 = ACTIVE_THEME == "Orange" and Color3.fromRGB(145, 54, 31) or (ACTIVE_THEME == "White" and Color3.fromRGB(157, 20, 38) or COLORS.Accent),
            BorderSizePixel = 0, Position = UDim2.new(0, 18, 0, buttonY), Size = UDim2.new(0.5, -24, 0, 34), ZIndex = 501,
        }, confirmDialog)
        round(yes, cornerRadius(7, 0))
        if false then yes.TextColor3 = Color3.new(1,1,1) end
        local no = make("TextButton", {
            Name = "No", Text = "No", Font = false and Enum.Font.ArialBold or Enum.Font.GothamBold,
            TextSize = 14, TextColor3 = COLORS.Text, BackgroundColor3 = COLORS.Component,
            BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, buttonY), Size = UDim2.new(0.5, -24, 0, 34), ZIndex = 501,
        }, confirmDialog)
        round(no, cornerRadius(7, 0))
        make("UIStroke", {Color = COLORS.Line, Thickness = 1, Transparency = 0.3}, yes)
        make("UIStroke", {Color = COLORS.Line, Thickness = 1, Transparency = 0.3}, no)
        no.Activated:Connect(function()
            if confirmDialog then confirmDialog:Destroy(); confirmDialog = nil end
        end)
        yes.Activated:Connect(function()
            destroyWindowUI()
        end)
    end
    close.MouseButton1Click:Connect(showCloseConfirmation)
    restore.MouseButton1Click:Connect(function()
        if restoreDragged then restoreDragged = false; return end
        restore.Visible=false
        root.Visible=true
    end)
    function window:Minimize() root.Visible=false; restore.Visible=true end
    function window:Restore() restore.Visible=false; root.Visible=true end
    function window:SetVisible(value) root.Visible=value==true; restore.Visible=not root.Visible end
    function window:SetTitle(value) title.Text=tostring(value or "Zynz") end
    function window:GetActiveTab() return self._active end
    function window:SelectTab(name)
        for _, item in ipairs(self._tabs) do
            if (item == settingsTab and tostring(name) == "Settings") or item.Name == tostring(name) then
                for _, other in ipairs(self._tabs) do other.Page.Visible=false; other.Button.BackgroundColor3=COLORS.Tab end
                self._initialTabNeutral=false
                for _, other in ipairs(self._tabs) do
                    other.Page.Visible=false
                    other.Button.BackgroundColor3=COLORS.Component
                    other.Label.TextColor3=COLORS.Text
                    local st=other.Button:FindFirstChildOfClass("UIStroke")
                    if st then st.Color=COLORS.Line; st.Transparency=0.42; st.Thickness=1 end
                    local mark=other.Button:FindFirstChild("ActiveMark")
                    if mark then mark.Visible=false end
                end
                item.Page.Visible=true
                if settingsTab and item == settingsTab then
                    settingsIsActive = true
                    settingsButton.BackgroundColor3 = COLORS.Accent
                    settingsButton.TextColor3 = Color3.fromRGB(17,22,8)
                else
                    settingsIsActive = false
                    settingsButton.BackgroundColor3 = COLORS.Component
                    settingsButton.TextColor3 = COLORS.Text
                end
                item.Button.BackgroundColor3 = COLORS.Accent
                item.Label.TextColor3 = Color3.fromRGB(17,22,8)
                local st=item.Button:FindFirstChildOfClass("UIStroke")
                if st then
                    st.Color = false and COLORS.Accent or COLORS.Line
                    st.Transparency = false and 0.16 or 0.28
                    st.Thickness = false and 1.4 or 1
                end
                local mark=item.Button:FindFirstChild("ActiveMark")
                if mark then mark.Visible=true end
                self._active=item; return true
            end
        end
        return false
    end
    function window:Destroy()
        destroyWindowUI()
    end
    -- Lightweight text-only opening. Every theme uses its accent color; Script
    -- gets its own emerald grid-and-particle treatment to match its background.
    do
        local opening = Instance.new("Frame")
        opening.Name = "ZynzOpening"
        opening.BackgroundTransparency = 1
        opening.BorderSizePixel = 0
        opening.Size = UDim2.fromScale(1, 1)
        opening.Position = UDim2.fromScale(0, 0)
        opening.ZIndex = 240
        opening.ClipsDescendants = true
        opening.Parent = root
        if ACTIVE_THEME == "Script" then
            Instance.new("UICorner", opening).CornerRadius = UDim.new(0, 15)
        end

        local openingColor = ACTIVE_THEME == "Script" and Color3.fromRGB(74, 222, 128) or COLORS.Accent
        if ACTIVE_THEME == "Script" then
            for i = 1, 13 do
                local line = Instance.new("Frame")
                line.Name = "OpeningGridV" .. i
                line.Position = UDim2.new(i / 14, 0, 0, 0)
                line.Size = UDim2.new(0, 1, 1, 0)
                line.BackgroundColor3 = Color3.fromRGB(62, 170, 105)
                line.BackgroundTransparency = 0.88
                line.BorderSizePixel = 0
                line.ZIndex = 240
                line.Parent = opening
            end
            for i = 1, 8 do
                local line = Instance.new("Frame")
                line.Name = "OpeningGridH" .. i
                line.Position = UDim2.new(0, 0, i / 9, 0)
                line.Size = UDim2.new(1, 0, 0, 1)
                line.BackgroundColor3 = Color3.fromRGB(62, 170, 105)
                line.BackgroundTransparency = 0.91
                line.BorderSizePixel = 0
                line.ZIndex = 240
                line.Parent = opening
            end
            for i = 1, 8 do
                local dot = Instance.new("Frame")
                dot.Name = "OpeningParticle" .. i
                dot.AnchorPoint = Vector2.new(0.5, 0.5)
                dot.Position = UDim2.new(((i * 29) % 90 + 5) / 100, 0, 0.88, 0)
                dot.Size = UDim2.fromOffset(i % 3 == 0 and 4 or 3, i % 3 == 0 and 4 or 3)
                dot.BackgroundColor3 = openingColor
                dot.BackgroundTransparency = 0.2
                dot.BorderSizePixel = 0
                dot.ZIndex = 242
                dot.Parent = opening
                Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
                local drift = TweenService:Create(dot, TweenInfo.new(1.7 + i * 0.16, Enum.EasingStyle.Linear), {
                    Position = UDim2.new(dot.Position.X.Scale, 0, -0.06, 0),
                    BackgroundTransparency = 1,
                })
                drift:Play()
                drift.Completed:Connect(function() if dot.Parent then dot:Destroy() end end)
            end
        end

        local titleText = Instance.new("TextLabel")
        titleText.Name = "OpeningTitle"
        titleText.BackgroundTransparency = 1
        titleText.AnchorPoint = Vector2.new(0.5, 0.5)
        titleText.Position = UDim2.new(0.5, 0, 0.44, 0)
        titleText.Size = UDim2.new(0.9, 0, 0, 42)
        titleText.Font = ACTIVE_THEME == "Script" and Enum.Font.SciFi or Enum.Font.GothamBold
        titleText.Text = "Zynz The Library"
        titleText.TextColor3 = openingColor
        titleText.TextSize = getScale() + 3
        titleText.TextScaled = true
        titleText.TextTransparency = 1
        titleText.ZIndex = 245
        titleText.Parent = opening
        Instance.new("UITextSizeConstraint", titleText).MinTextSize = getScale()
        titleText:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize = getScale() + 3

        local madeBy = Instance.new("TextLabel")
        madeBy.Name = "OpeningCredit"
        madeBy.BackgroundTransparency = 1
        madeBy.AnchorPoint = Vector2.new(0.5, 0.5)
        madeBy.Position = UDim2.new(0.5, 0, 0.52, 0)
        madeBy.Size = UDim2.new(0.9, 0, 0, 26)
        madeBy.Font = Enum.Font.GothamMedium
        madeBy.Text = "Made By: Depparti"
        madeBy.TextColor3 = ACTIVE_THEME == "Script" and Color3.fromRGB(134, 179, 154) or COLORS.Muted
        madeBy.TextSize = math.max(11, getScale() - 2)
        madeBy.TextScaled = true
        madeBy.TextTransparency = 1
        madeBy.ZIndex = 245
        madeBy.Parent = opening
        local creditConstraint = Instance.new("UITextSizeConstraint")
        creditConstraint.MinTextSize = math.max(10, getScale() - 2)
        creditConstraint.MaxTextSize = getScale()
        creditConstraint.Parent = madeBy

        TweenService:Create(titleText, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
        TweenService:Create(madeBy, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
        task.delay(1.45, function()
            if not opening.Parent then return end
            local fadeInfo = TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            TweenService:Create(titleText, fadeInfo, {TextTransparency = 1}):Play()
            TweenService:Create(madeBy, fadeInfo, {TextTransparency = 1}):Play()
            for _, child in ipairs(opening:GetChildren()) do
                if child:IsA("Frame") then
                    TweenService:Create(child, fadeInfo, {BackgroundTransparency = 1}):Play()
                end
            end
            task.delay(0.48, function() if opening.Parent then opening:Destroy() end end)
        end)
    end

    if workspace.CurrentCamera then
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            updateRestoreResponsiveSize()
            -- Keep the user's current window size. Viewport changes (including
            -- the mobile keyboard opening while typing) must not restore defaults.
            applyWindowType(windowType, false)
        end)
        applyWindowSize(root)
    end
    if ACTIVE_THEME == "Default" then
        for _, corner in ipairs(gui:GetDescendants()) do
            if corner:IsA("UICorner") then
                if corner:GetAttribute("ZyneSavedCornerRadius") == nil then
                    corner:SetAttribute("ZyneSavedCornerRadius", corner.CornerRadius)
                end
                corner.CornerRadius = UDim.new(0, 0)
            end
        end
    end
    return window
end

function Zynz:LoadConfiguration()
    local active = self._activeWindow
    if not active then return false, "CreateWindow must be called first" end
    return active:LoadConfiguration()
end

function Zynz:SaveConfiguration()
    local active = self._activeWindow
    if not active then return false, "CreateWindow must be called first" end
    return active:SaveConfiguration()
end

Zynz.Version = "3.6.0-configuration-saving"
Zynz.Components = {"Button", "Toggle", "Slider", "Paragraph", "Section", "Label", "Divider", "Input", "Dropdown", "MultiDropdown", "Keybind", "ColorPicker", "Notification"}

function Zynz:SetTheme(theme)
    if type(theme) ~= "table" then return false end
    for key, value in pairs(theme) do
        if COLORS[key] and typeof(value) == "Color3" then COLORS[key] = value end
    end
    return true
end

function Zynz:GetTheme()
    local copy = {}
    for key, value in pairs(COLORS) do copy[key] = value end
    return copy
end

function Zynz:Notify(options)
    options=options or {}
    local gui=(gethui and gethui()) or (LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui"))
    if not gui then return nil end
    local manager=getNotificationManager(gui)
    if not manager then return nil end
    return manager.Show(options)
end

-- Static source scanner: parses UI declarations without executing the inspected source.
-- Optional opts.ResolveSource(url) may return source text for a URL; it must only fetch/read text.
local function scanBalanced(source, openAt)
    local depth, quote, longEq, i = 0, nil, nil, openAt
    while i <= #source do
        local c, n = source:sub(i,i), source:sub(i,i+1)
        if quote then
            if c == "\\" then i = i + 2
            elseif c == quote then quote = nil; i = i + 1
            else i = i + 1 end
        elseif longEq then
            local close = "]" .. string.rep("=", longEq) .. "]"
            local at = source:find(close, i, true)
            if not at then return nil end
            i = at + #close; longEq = nil
        elseif n == "--" then
            local eq = source:match("^%-%-%[(=*)%[", i)
            if eq then
                local close = "]"..eq.."]"; local at = source:find(close, i + 4 + #eq, true)
                if not at then return nil end
                i = at + #close
            else local nl = source:find("\n", i, true); i = nl and nl + 1 or #source + 1 end
        elseif c == '"' or c == "'" then quote = c; i = i + 1
        elseif c == "[" then
            local eq = source:match("^%[(=*)%[", i)
            if eq then longEq = #eq; i = i + #eq + 2 else i = i + 1 end
        elseif c == "(" or c == "{" then depth = depth + 1; i = i + 1
        elseif c == ")" or c == "}" then
            depth = depth - 1
            if depth == 0 then return source:sub(openAt, i), i end
            i = i + 1
        else i = i + 1 end
    end
    return nil
end

local function extractName(block)
    if type(block) ~= "string" then return nil end
    return block:match("Name%s*=%s*\"([^\"]*)\"")
        or block:match("Name%s*=%s*'([^']*)'")
end

local SCAN_COMPONENTS = {
    CreateButton="Button", CreateToggle="Toggle", CreateSlider="Slider",
    CreateParagraph="Paragraph", CreateSection="Section", CreateInput="Input",
    CreateDropdown="Dropdown", CreateMultiDropdown="MultiDropdown", CreateKeybind="Keybind",
    CreateLabel="Label", CreateDivider="Divider", CreateColor="Color", CreateColorPicker="ColorPicker",
    CreateNotification="Notification"
}

local function showScanLoading()
    local parent = (gethui and gethui()) or (LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui"))
    if not parent then return nil end
    local gui = make("ScreenGui", {
        Name = "ZynzScanLoading",
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 10000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, parent)
    local textLabel = make("TextLabel", {
        Name = "LoadingText",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(0, 240, 0, 28),
        BackgroundTransparency = 1,
        Text = "Zynz Library",
        TextColor3 = Color3.fromRGB(145, 145, 145),
        TextTransparency = 0,
        Font = Enum.Font.GothamMedium,
        TextSize = 16,
        TextScaled = true,
        TextWrapped = false,
        ZIndex = 10001,
    }, gui)
    addTextConstraint(textLabel, 12, 16)
    return gui, textLabel
end

local function hideScanLoading(gui, textLabel)
    if not gui or not gui.Parent then return end
    if textLabel and textLabel.Parent then
        local tween = TweenService:Create(textLabel, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 1})
        tween:Play()
        tween.Completed:Wait()
    end
    if gui.Parent then gui:Destroy() end
end

function Zynz:ScanScript(source, opts)
    opts = opts or {}
    local loadingGui, loadingText = showScanLoading()
    -- Give Roblox one frame to render the text before scanning begins.
    if loadingGui then
        local RunService = game:GetService("RunService")
        RunService.RenderStepped:Wait()
    end
    local report = {Tabs = {}, Findings = {}, Warnings = {}, SourceCount = 0}
    local seenSources, sequence = {}, 0
    local maxDepth = math.clamp(tonumber(opts.MaxLoadstringDepth) or 5, 0, 12)

    local function addWarning(message)
        table.insert(report.Warnings, message)
    end
    local function addFinding(kind, name, src, pos, extra)
        sequence += 1
        local item = {Kind=kind, Name=name or kind, Source=src, Position=pos, Order=sequence}
        if extra then for k,v in pairs(extra) do item[k]=v end end
        table.insert(report.Findings, item)
        return item
    end
    local function literalStringAt(src, pos)
        local i = pos
        while src:sub(i,i):match("%s") do i += 1 end
        local q = src:sub(i,i)
        if q == "'" or q == '"' then
            local j = i + 1
            while j <= #src do
                local c = src:sub(j,j)
                if c == "\\" then j += 2
                elseif c == q then
                    local raw = src:sub(i+1,j-1)
                    raw = raw:gsub("\\n", "\n"):gsub("\\r", "\r"):gsub("\\t", "\t"):gsub("\\\\", "\\")
                    return raw, j + 1
                else j += 1 end
            end
        end
        return nil
    end

    local scanSource
    scanSource = function(src, sourceLabel, depth)
        if type(src) ~= "string" then addWarning("Source tidak berupa teks: "..tostring(sourceLabel)); return end
        if depth > maxDepth then addWarning("Batas kedalaman loadstring tercapai di "..tostring(sourceLabel)); return end
        local fingerprint = tostring(#src)..":"..src:sub(1,180)..":"..src:sub(-180)
        if seenSources[fingerprint] then addWarning("Source berulang dilewati untuk mencegah loop: "..tostring(sourceLabel)); return end
        seenSources[fingerprint] = true
        report.SourceCount += 1

        local events, pos = {}, 1
        local activeTab = nil
        local pendingSources = {}
        while true do
            local a,b,method = src:find("[:%.]([%a_][%w_]*)%s*%(%s*{", pos)
            if not a then break end
            local open = src:find("{", b, true)
            local block, finish = scanBalanced(src, open)
            if block then
                if method == "CreateTab" then
                    table.insert(events, {pos=a, kind="Tab", block=block, finish=finish})
                elseif SCAN_COMPONENTS[method] then
                    table.insert(events, {pos=a, kind=SCAN_COMPONENTS[method], block=block, finish=finish})
                end
                pos = finish + 1
            else pos = b + 1 end
        end

        -- Find loadstring calls and inspect literal payloads / URL sources statically.
        pos = 1
        while true do
            local a,b = src:find("loadstring%s*%(", pos)
            if not a then break end
            local open = src:find("(", a, true)
            local args, finish = scanBalanced(src, open)
            if args then
                local payload = args:sub(2, -2)
                local literal = literalStringAt(payload, 1)
                local url = payload:match("HttpGet%s*%(%s*[\"']([^\"']+)[\"']")
                local ev = {pos=a, kind="Loadstring", block=payload, finish=finish, literal=literal, url=url}
                table.insert(events, ev)
                pos = finish + 1
            else pos = b + 1 end
        end
        table.sort(events, function(x,y) return x.pos < y.pos end)

        local previousTab = activeTab
        for _, ev in ipairs(events) do
            if ev.kind == "Tab" then
                local name = extractName(ev.block) or ("Tab "..tostring(#report.Tabs+1))
                local tab = {Name=name, Order=#report.Tabs+1, Components={}, Source=sourceLabel, Position=ev.pos}
                table.insert(report.Tabs, tab)
                activeTab = tab
                addFinding("Tab", name, sourceLabel, ev.pos, {Tab=tab})
            elseif ev.kind == "Loadstring" then
                addFinding("Loadstring", ev.url and ("External source: "..ev.url) or "Dynamic source", sourceLabel, ev.pos, {URL=ev.url, HasLiteral=ev.literal ~= nil})
                if ev.literal then
                    table.insert(pendingSources, {Source=ev.literal, Label=tostring(sourceLabel).." -> loadstring literal"})
                elseif ev.url and type(opts.ResolveSource) == "function" then
                    local ok, resolved = pcall(opts.ResolveSource, ev.url)
                    if ok and type(resolved) == "string" then table.insert(pendingSources, {Source=resolved, Label=ev.url})
                    else addWarning("Source URL belum bisa dibaca: "..ev.url) end
                elseif ev.url then
                    addWarning("Source eksternal belum dipindai (tidak ada ResolveSource): "..ev.url)
                else
                    addWarning("Isi loadstring dinamis tidak dapat dipastikan secara statis di "..tostring(sourceLabel))
                end
            else
                local name = extractName(ev.block) or ev.kind
                local finding = addFinding(ev.kind, name, sourceLabel, ev.pos, {Tab=activeTab})
                if activeTab then table.insert(activeTab.Components, finding)
                else addWarning(ev.kind.." ditemukan sebelum tab pertama: "..name) end
            end
        end
        -- Scan nested sources after this source so parent tabs retain source order.
        for _, pending in ipairs(pendingSources) do
            scanSource(pending.Source, pending.Label, depth+1)
        end
    end

    scanSource(source, opts.SourceName or "input", 0)
    table.sort(report.Tabs, function(a,b) return a.Order < b.Order end)
    report.Success = true
    hideScanLoading(loadingGui, loadingText)
    return report
end

Zynz = setmetatable({}, Zynz)

-- Return the library object for loadstring(... )().
return Zynz
