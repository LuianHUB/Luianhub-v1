--[[
    LUIANHUB | RIVALS
    BLACK & WHITE EDITION
    MOBILE UI
    UI PREVIEW ONLY - NO GAMEPLAY EXPLOITS
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("LuianHUB")
if old then old:Destroy() end

local White = Color3.fromRGB(245,245,245)
local Black = Color3.fromRGB(10,10,10)
local Gray = Color3.fromRGB(35,35,35)

local Gui = Instance.new("ScreenGui")
Gui.Name = "LuianHUB"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.DisplayOrder = 9999
Gui.Parent = PlayerGui

local function New(class,props,parent)
    local obj = Instance.new(class)
    for k,v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Corner(obj,radius)
    New("UICorner",{
        CornerRadius = UDim.new(0,radius)
    },obj)
end

local function Stroke(obj,color,thickness)
    New("UIStroke",{
        Color = color or White,
        Thickness = thickness or 1
    },obj)
end

-- CONFIGURATION REGISTRY + SESSION STORAGE

local ConfigRegistry = {}
local SavedConfigs = {}
local SelectedConfig = nil
local AutoloadConfigName = nil

local function SaveConfigData()
    local success,encoded = pcall(function()
        return HttpService:JSONEncode({
            configs = SavedConfigs,
            autoload = AutoloadConfigName
        })
    end)

    if success then
        pcall(function()
            Player:SetAttribute("LuianHUB_ConfigData",encoded)
        end)
    else
        warn("LuianHUB: Could not save configuration data.")
    end
end

local function RestoreConfigData()
    local stored

    pcall(function()
        stored = Player:GetAttribute("LuianHUB_ConfigData")
    end)

    if type(stored) ~= "string" then
        return
    end

    local success,data = pcall(function()
        return HttpService:JSONDecode(stored)
    end)

    if not success or type(data) ~= "table" then
        warn("LuianHUB: Saved configuration data could not be read.")
        return
    end

    if type(data.configs) == "table" then
        for name,snapshot in pairs(data.configs) do
            if type(name) == "string"
            and type(snapshot) == "table" then
                SavedConfigs[name] = snapshot
            end
        end
    end

    if type(data.autoload) == "string"
    and SavedConfigs[data.autoload] then
        AutoloadConfigName = data.autoload
    end
end

RestoreConfigData()

local function RegisterConfigControl(control)
    table.insert(ConfigRegistry,control)
end

local function GetConfigSnapshot()
    local snapshot = {}

    for i,control in ipairs(ConfigRegistry) do
        snapshot[i] = control.GetConfigValue()
    end

    return snapshot
end

local function ApplyConfigSnapshot(snapshot)
    if type(snapshot) ~= "table" then
        return false
    end

    for i,control in ipairs(ConfigRegistry) do
        local value = snapshot[i]

        if value ~= nil then
            local success,err = pcall(function()
                control.SetConfigValue(value)
            end)

            if not success then
                warn("LuianHUB: Could not apply setting "..i,err)
            end
        end
    end

    return true
end

-- MAIN WINDOW

local Main = New("Frame",{
    Name = "Main",
    Size = UDim2.fromOffset(350,390),
    Position = UDim2.new(0.5,-175,0.5,-195),
    BackgroundColor3 = Black,
    BorderSizePixel = 0
},Gui)

Corner(Main,8)
Stroke(Main,White,1.2)

local Header = New("Frame",{
    Size = UDim2.new(1,0,0,48),
    BackgroundColor3 = Color3.fromRGB(15,15,15),
    BorderSizePixel = 0
},Main)

Corner(Header,8)

local Logo = New("TextLabel",{
    Size = UDim2.fromOffset(35,35),
    Position = UDim2.fromOffset(9,6),
    BackgroundTransparency = 1,
    Text = "ϟ",
    TextColor3 = White,
    TextSize = 30,
    Font = Enum.Font.GothamBold
},Header)

local Title = New("TextLabel",{
    Size = UDim2.fromOffset(220,30),
    Position = UDim2.fromOffset(45,9),
    BackgroundTransparency = 1,
    Text = "LuianHUB | RIVALS",
    TextColor3 = White,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
},Header)

local Close = New("TextButton",{
    Size = UDim2.fromOffset(27,27),
    Position = UDim2.new(1,-34,0,10),
    BackgroundColor3 = Gray,
    Text = "×",
    TextColor3 = White,
    TextSize = 20,
    Font = Enum.Font.GothamBold
},Header)
Corner(Close,5)

local Minimize = New("TextButton",{
    Size = UDim2.fromOffset(27,27),
    Position = UDim2.new(1,-67,0,10),
    BackgroundColor3 = Gray,
    Text = "−",
    TextColor3 = White,
    TextSize = 20,
    Font = Enum.Font.GothamBold
},Header)
Corner(Minimize,5)

local TitleGradient = New("UIGradient",{
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,White),
        ColorSequenceKeypoint.new(0.5,Color3.fromRGB(80,80,80)),
        ColorSequenceKeypoint.new(1,White)
    })
},Title)

local LogoGradient = New("UIGradient",{
    Color = TitleGradient.Color
},Logo)

task.spawn(function()
    while Gui.Parent do
        TweenService:Create(
            TitleGradient,
            TweenInfo.new(2,Enum.EasingStyle.Linear),
            {Rotation = TitleGradient.Rotation+180}
        ):Play()

        TweenService:Create(
            LogoGradient,
            TweenInfo.new(2,Enum.EasingStyle.Linear),
            {Rotation = LogoGradient.Rotation+180}
        ):Play()

        task.wait(2)
    end
end)

-- MAIN WINDOW DRAGGING

local dragging = false
local dragStart
local startPosition

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position-dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset+delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset+delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- TABS

local Tabs = New("ScrollingFrame",{
    Size = UDim2.new(1,-14,0,38),
    Position = UDim2.fromOffset(7,55),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = White,
    ScrollingDirection = Enum.ScrollingDirection.X,
    CanvasSize = UDim2.fromOffset(540,0)
},Main)

New("UIListLayout",{
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0,5),
    SortOrder = Enum.SortOrder.LayoutOrder
},Tabs)

local Pages = New("Frame",{
    Size = UDim2.new(1,-14,1,-125),
    Position = UDim2.fromOffset(7,100),
    BackgroundTransparency = 1
},Main)

local PageNames = {
    "Aim",
    "ESP",
    "Character",
    "Visuals",
    "Configurations"
}

local PageFrames = {}
local TabButtons = {}

local function CreatePage(name)
    local page = New("ScrollingFrame",{
        Name = name,
        Size = UDim2.fromScale(1,1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = White,
        CanvasSize = UDim2.fromOffset(0,0),
        Visible = false
    },Pages)

    local layout = New("UIListLayout",{
        Padding = UDim.new(0,8),
        SortOrder = Enum.SortOrder.LayoutOrder
    },page)

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        page.CanvasSize = UDim2.fromOffset(
            0,
            layout.AbsoluteContentSize.Y+10
        )
    end)

    PageFrames[name] = page
    return page
end

for i,name in ipairs(PageNames) do
    local button = New("TextButton",{
        Size = UDim2.fromOffset(
            name == "Configurations" and 115 or 78,
            30
        ),
        BackgroundColor3 = Gray,
        Text = name,
        TextColor3 = White,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        LayoutOrder = i
    },Tabs)

    Corner(button,5)
    TabButtons[name] = button
    CreatePage(name)

    button.MouseButton1Click:Connect(function()
        for pageName,page in pairs(PageFrames) do
            page.Visible = pageName == name

            TabButtons[pageName].BackgroundColor3 =
                pageName == name
                and Color3.fromRGB(90,90,90)
                or Gray
        end
    end)
end

PageFrames.Aim.Visible = true
TabButtons.Aim.BackgroundColor3 = Color3.fromRGB(90,90,90)

-- UI HELPERS

local function AddSection(parent,text)
    return New("TextLabel",{
        Size = UDim2.new(1,-5,0,23),
        BackgroundTransparency = 1,
        Text = "— "..text.." —",
        TextColor3 = White,
        TextSize = 12,
        Font = Enum.Font.GothamBold
    },parent)
end

local function AddToggle(parent,name,callback)
    local row = New("Frame",{
        Size = UDim2.new(1,-5,0,35),
        BackgroundColor3 = Color3.fromRGB(20,20,20),
        BorderSizePixel = 0
    },parent)

    Corner(row,5)

    New("TextLabel",{
        Size = UDim2.new(1,-65,1,0),
        Position = UDim2.fromOffset(10,0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = White,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    },row)

    local enabled = false

    local toggle = New("TextButton",{
        Size = UDim2.fromOffset(38,20),
        Position = UDim2.new(1,-47,0.5,-10),
        BackgroundColor3 = Gray,
        Text = "OFF",
        TextColor3 = White,
        TextSize = 9,
        Font = Enum.Font.GothamBold
    },row)

    Corner(toggle,5)

    local function SetValue(value)
        enabled = value == true

        toggle.Text = enabled and "ON" or "OFF"
        toggle.BackgroundColor3 = enabled and White or Gray
        toggle.TextColor3 = enabled and Black or White

        if callback then
            callback(enabled)
        end
    end

    toggle.MouseButton1Click:Connect(function()
        SetValue(not enabled)
    end)

    RegisterConfigControl({
        GetConfigValue = function()
            return enabled
        end,

        SetConfigValue = SetValue
    })

    return row
end

local function AddDropdown(parent,name,options)
    local selected = 1
    local opened = false
    local animationId = 0

    local holder = New("Frame",{
        Size = UDim2.new(1,-5,0,35),
        BackgroundTransparency = 1,
        ClipsDescendants = true
    },parent)

    local button = New("TextButton",{
        Size = UDim2.new(1,0,0,35),
        BackgroundColor3 = Color3.fromRGB(20,20,20),
        TextColor3 = White,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        Text = name..": "..options[selected].."  ▼"
    },holder)

    Corner(button,5)

    local list = New("Frame",{
        Size = UDim2.new(1,0,0,#options*30),
        Position = UDim2.fromOffset(0,38),
        BackgroundColor3 = Color3.fromRGB(15,15,15),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false
    },holder)

    Corner(list,5)
    Stroke(list,White,1)

    New("UIListLayout",{
        Padding = UDim.new(0,2),
        SortOrder = Enum.SortOrder.LayoutOrder
    },list)

    local choices = {}

    local function SetDropdownValue(value)
        for i,option in ipairs(options) do
            if option == value then
                selected = i
                button.Text = name..": "..options[selected].."  ▼"
                return
            end
        end
    end

    RegisterConfigControl({
        GetConfigValue = function()
            return options[selected]
        end,

        SetConfigValue = SetDropdownValue
    })

    local function CloseDropdown()
        opened = false
        animationId += 1
        local currentId = animationId

        button.Text = name..": "..options[selected].."  ▼"

        TweenService:Create(
            holder,
            TweenInfo.new(0.22,Enum.EasingStyle.Quart),
            {Size = UDim2.new(1,-5,0,35)}
        ):Play()

        TweenService:Create(
            list,
            TweenInfo.new(0.15),
            {BackgroundTransparency = 1}
        ):Play()

        for _,item in ipairs(choices) do
            TweenService:Create(
                item,
                TweenInfo.new(0.12),
                {
                    BackgroundTransparency = 1,
                    TextTransparency = 1
                }
            ):Play()
        end

        task.delay(0.23,function()
            if animationId == currentId and not opened then
                list.Visible = false
            end
        end)
    end

    for i,option in ipairs(options) do
        local choice = New("TextButton",{
            Size = UDim2.new(1,-6,0,28),
            BackgroundColor3 = Gray,
            BackgroundTransparency = 1,
            Text = option,
            TextColor3 = White,
            TextTransparency = 1,
            TextSize = 11,
            Font = Enum.Font.Gotham,
            LayoutOrder = i
        },list)

        Corner(choice,4)
        choices[i] = choice

        choice.MouseButton1Click:Connect(function()
            selected = i
            CloseDropdown()
        end)
    end

    button.MouseButton1Click:Connect(function()
        if opened then
            CloseDropdown()
            return
        end

        opened = true
        animationId += 1
        local currentId = animationId

        list.Visible = true
        button.Text = name..": "..options[selected].."  ▲"

        list.BackgroundTransparency = 1

        for _,item in ipairs(choices) do
            item.BackgroundTransparency = 1
            item.TextTransparency = 1
        end

        TweenService:Create(
            holder,
            TweenInfo.new(0.28,Enum.EasingStyle.Quart),
            {Size = UDim2.new(1,-5,0,43+#options*30)}
        ):Play()

        TweenService:Create(
            list,
            TweenInfo.new(0.22),
            {BackgroundTransparency = 0}
        ):Play()

        for i,item in ipairs(choices) do
            task.delay(i*0.025,function()
                if opened and animationId == currentId then
                    TweenService:Create(
                        item,
                        TweenInfo.new(0.2),
                        {
                            BackgroundTransparency = 0,
                            TextTransparency = 0
                        }
                    ):Play()
                end
            end)
        end
    end)

    return holder
end

local function AddSlider(parent,name,min,max)
    local container = New("Frame",{
        Size = UDim2.new(1,-5,0,55),
        BackgroundColor3 = Color3.fromRGB(20,20,20)
    },parent)

    Corner(container,5)

    local value = min

    New("TextLabel",{
        Size = UDim2.new(0.5,-10,0,23),
        Position = UDim2.fromOffset(8,0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = White,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    },container)

    local numberBox = New("TextBox",{
        Size = UDim2.fromOffset(48,23),
        Position = UDim2.new(1,-58,0,3),
        BackgroundColor3 = Gray,
        Text = tostring(value),
        TextColor3 = White,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        ClearTextOnFocus = false
    },container)

    Corner(numberBox,4)

    local slider = New("TextButton",{
        Size = UDim2.new(1,-25,0,4),
        Position = UDim2.fromOffset(12,41),
        BackgroundColor3 = Gray,
        Text = "",
        AutoButtonColor = false
    },container)

    Corner(slider,5)

    local fill = New("Frame",{
        Size = UDim2.new(0,0,1,0),
        BackgroundColor3 = White,
        BorderSizePixel = 0
    },slider)

    Corner(fill,5)

    local knob = New("Frame",{
        Size = UDim2.fromOffset(14,14),
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.new(0,0,0.5,0),
        BackgroundColor3 = White,
        BorderSizePixel = 0,
        ZIndex = 3
    },slider)

    Corner(knob,20)
    Stroke(knob,Color3.fromRGB(150,150,150),1)

    local function SetValue(newValue)
        if type(newValue) ~= "number" then return end

        value = math.clamp(math.floor(newValue+0.5),min,max)

        local percent = (value-min)/(max-min)

        fill.Size = UDim2.new(percent,0,1,0)
        knob.Position = UDim2.new(percent,0,0.5,0)
        numberBox.Text = tostring(value)
    end

    numberBox.FocusLost:Connect(function()
        local entered = tonumber(numberBox.Text)

        if entered then
            SetValue(entered)
        else
            numberBox.Text = tostring(value)
        end
    end)

    local function SetFromInput(input)
        local width = slider.AbsoluteSize.X
        if width <= 0 then return end

        local percent = math.clamp(
            (input.Position.X-slider.AbsolutePosition.X)/width,
            0,1
        )

        SetValue(min+(max-min)*percent)
    end

    local sliderDragging = false

    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            sliderDragging = true
            SetFromInput(input)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if sliderDragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            SetFromInput(input)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            sliderDragging = false
        end
    end)

    SetValue(min)

    RegisterConfigControl({
        GetConfigValue = function()
            return value
        end,

        SetConfigValue = SetValue
    })
end

local function AddMasterSwitch(parent,title,subtitle,callback)
    local card = New("Frame",{
        Size = UDim2.new(1,-5,0,52),
        BackgroundColor3 = Color3.fromRGB(24,24,24),
        BorderSizePixel = 0
    },parent)

    Corner(card,7)

    local outline = New("UIStroke",{
        Color = Color3.fromRGB(110,110,110),
        Thickness = 1.2
    },card)

    New("UIGradient",{
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0,Color3.fromRGB(30,30,30)),
            ColorSequenceKeypoint.new(1,Color3.fromRGB(10,10,10))
        })
    },card)

    New("TextLabel",{
        Size = UDim2.new(1,-85,0,22),
        Position = UDim2.fromOffset(12,5),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = White,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    },card)

    New("TextLabel",{
        Size = UDim2.new(1,-85,0,16),
        Position = UDim2.fromOffset(12,27),
        BackgroundTransparency = 1,
        Text = subtitle,
        TextColor3 = Color3.fromRGB(145,145,145),
        TextSize = 9,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    },card)

    local switch = New("TextButton",{
        Size = UDim2.fromOffset(45,24),
        Position = UDim2.new(1,-57,0.5,-12),
        BackgroundColor3 = Gray,
        Text = "",
        AutoButtonColor = false
    },card)

    Corner(switch,15)

    local knob = New("Frame",{
        Size = UDim2.fromOffset(18,18),
        Position = UDim2.fromOffset(3,3),
        BackgroundColor3 = White,
        BorderSizePixel = 0
    },switch)

    Corner(knob,20)

    local enabled = false

    local function SetEnabled(value)
        enabled = value == true

        TweenService:Create(
            knob,
            TweenInfo.new(0.22,Enum.EasingStyle.Quart),
            {
                Position = enabled and UDim2.new(1,-21,0,3)
                    or UDim2.fromOffset(3,3),
                BackgroundColor3 = enabled and Black or White
            }
        ):Play()

        TweenService:Create(
            switch,
            TweenInfo.new(0.22),
            {BackgroundColor3 = enabled and White or Gray}
        ):Play()

        TweenService:Create(
            outline,
            TweenInfo.new(0.22),
            {
                Color = enabled and White or Color3.fromRGB(110,110,110),
                Thickness = enabled and 1.8 or 1.2
            }
        ):Play()

        if callback then
            callback(enabled)
        end
    end

    switch.MouseButton1Click:Connect(function()
        SetEnabled(not enabled)
    end)

    RegisterConfigControl({
        GetConfigValue = function()
            return enabled
        end,

        SetConfigValue = SetEnabled
    })

    return {
        Card = card,
        Switch = switch,
        SetEnabled = SetEnabled
    }
end

-- AIM TAB

local Aim = PageFrames.Aim
AddSection(Aim,"AIM SETTINGS")

local AimContent = New("Frame",{
    Size = UDim2.new(1,-5,0,0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
    Visible = false
},Aim)

New("UIListLayout",{
    Padding = UDim.new(0,8),
    SortOrder = Enum.SortOrder.LayoutOrder
},AimContent)

AddMasterSwitch(
    Aim,
    "ENABLE AIM",
    "Toggle Aim settings",
    function(enabled)
        AimContent.Visible = enabled
    end
)

local aimTypeDropdown

AddToggle(AimContent,"Aimbot",function(enabled)
    aimTypeDropdown.Visible = enabled
end)

aimTypeDropdown = AddDropdown(AimContent,"Aim Type",{
    "Linear","Lock","Smooth"
})
aimTypeDropdown.Visible = false

local hitActivationDropdown

AddToggle(AimContent,"Silent Aim",function(enabled)
    hitActivationDropdown.Visible = enabled
end)

hitActivationDropdown = AddDropdown(AimContent,"Hit Activation",{
    "Head","Torso","Closest Part"
})
hitActivationDropdown.Visible = false

AddToggle(AimContent,"Show FOV Circle")
AddSlider(AimContent,"FOV",10,150)

-- ESP TAB

local ESP = PageFrames.ESP
AddSection(ESP,"ESP SETTINGS")

local ESPFeatures = {}

local PreviewStates = {
    ["Player Boxes"] = false,
    ["Player Names"] = false,
    ["Distance"] = false,
    ["Health Bar"] = false,
    ["Skeleton"] = false,
    ["Tracers"] = false
}

local PreviewEnabled = false
local PreviewCard
local PreviewModel
local PreviewRoot
local PreviewCamera
local PreviewWorld
local PreviewBox

local NameLabel
local DistanceLabel
local HealthBackground
local HealthFill
local HealthText
local TracerLine

local SkeletonObjects = {}
local rotationAngle = 0
local rotationSpeed = math.rad(12)
local AvatarBasePivot

local UpdatePreviewEffects

-- PREVIEW CARD

PreviewCard = New("Frame",{
    Name = "AvatarPreview",
    Size = UDim2.new(1,-5,0,245),
    BackgroundColor3 = Color3.fromRGB(17,17,17),
    BorderSizePixel = 0,
    Visible = false,
    LayoutOrder = 2
},ESP)

Corner(PreviewCard,7)
Stroke(PreviewCard,Color3.fromRGB(100,100,100),1)

New("TextLabel",{
    Size = UDim2.new(1,-15,0,22),
    Position = UDim2.fromOffset(8,3),
    BackgroundTransparency = 1,
    Text = "3D AVATAR PREVIEW",
    TextColor3 = White,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
},PreviewCard)

local Viewport = New("ViewportFrame",{
    Name = "AvatarViewport",
    Size = UDim2.new(1,-12,1,-34),
    Position = UDim2.fromOffset(6,28),
    BackgroundColor3 = Color3.fromRGB(8,8,8),
    BorderSizePixel = 0,
    Ambient = Color3.fromRGB(180,180,180),
    LightColor = White,
    LightDirection = Vector3.new(-1,-1,-1)
},PreviewCard)

Corner(Viewport,5)

PreviewWorld = New("WorldModel",{},Viewport)

PreviewCamera = New("Camera",{
    FieldOfView = 35
},Viewport)

Viewport.CurrentCamera = PreviewCamera

local LoadingLabel = New("TextLabel",{
    Size = UDim2.new(1,-20,0,40),
    Position = UDim2.new(0,10,0.5,-20),
    BackgroundTransparency = 1,
    Text = "LOADING YOUR AVATAR...",
    TextColor3 = White,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    TextWrapped = true,
    ZIndex = 8
},Viewport)

NameLabel = New("TextLabel",{
    Size = UDim2.fromOffset(190,18),
    Position = UDim2.fromOffset(8,6),
    BackgroundTransparency = 1,
    Text = "@"..Player.Name,
    TextColor3 = White,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = false,
    ZIndex = 5
},Viewport)

DistanceLabel = New("TextLabel",{
    Size = UDim2.fromOffset(130,16),
    Position = UDim2.fromOffset(8,24),
    BackgroundTransparency = 1,
    Text = "SELF PREVIEW",
    TextColor3 = Color3.fromRGB(190,190,190),
    TextSize = 9,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
    Visible = false,
    ZIndex = 5
},Viewport)

HealthBackground = New("Frame",{
    Size = UDim2.fromOffset(105,7),
    Position = UDim2.new(1,-113,0,10),
    BackgroundColor3 = Color3.fromRGB(55,55,55),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 5
},Viewport)
Corner(HealthBackground,4)

HealthFill = New("Frame",{
    Size = UDim2.fromScale(1,1),
    BackgroundColor3 = White,
    BorderSizePixel = 0
},HealthBackground)
Corner(HealthFill,4)

HealthText = New("TextLabel",{
    Size = UDim2.fromOffset(105,14),
    Position = UDim2.new(1,-113,0,19),
    BackgroundTransparency = 1,
    Text = "100%",
    TextColor3 = White,
    TextSize = 8,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Right,
    Visible = false,
    ZIndex = 5
},Viewport)

TracerLine = New("Frame",{
    Size = UDim2.fromOffset(2,50),
    AnchorPoint = Vector2.new(0,0.5),
    Position = UDim2.new(0.5,0,1,-5),
    BackgroundColor3 = White,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 6
},Viewport)

-- SKELETON PREVIEW

local function ClearSkeleton()
    for _,object in ipairs(SkeletonObjects) do
        if object and object.Parent then
            object:Destroy()
        end
    end

    table.clear(SkeletonObjects)
end

local function CreateSkeleton()
    ClearSkeleton()

    if not PreviewModel then return end

    local connections = {
        {"Head","UpperTorso"},
        {"UpperTorso","LowerTorso"},
        {"UpperTorso","LeftUpperArm"},
        {"LeftUpperArm","LeftLowerArm"},
        {"LeftLowerArm","LeftHand"},
        {"UpperTorso","RightUpperArm"},
        {"RightUpperArm","RightLowerArm"},
        {"RightLowerArm","RightHand"},
        {"LowerTorso","LeftUpperLeg"},
        {"LeftUpperLeg","LeftLowerLeg"},
        {"LeftLowerLeg","LeftFoot"},
        {"LowerTorso","RightUpperLeg"},
        {"RightUpperLeg","RightLowerLeg"},
        {"RightLowerLeg","RightFoot"}
    }

    for _,pair in ipairs(connections) do
        local part0 = PreviewModel:FindFirstChild(pair[1])
        local part1 = PreviewModel:FindFirstChild(pair[2])

        if part0 and part1
        and part0:IsA("BasePart")
        and part1:IsA("BasePart") then

            local attachment0 = Instance.new("Attachment")
            attachment0.Parent = part0

            local attachment1 = Instance.new("Attachment")
            attachment1.Parent = part1

            local beam = Instance.new("Beam")
            beam.Attachment0 = attachment0
            beam.Attachment1 = attachment1
            beam.Width0 = 0.035
            beam.Width1 = 0.035
            beam.Color = ColorSequence.new(White)
            beam.FaceCamera = true
            beam.LightEmission = 0.5
            beam.Parent = PreviewModel

            table.insert(SkeletonObjects,beam)
            table.insert(SkeletonObjects,attachment0)
            table.insert(SkeletonObjects,attachment1)
        end
    end
end

UpdatePreviewEffects = function()
    if not PreviewCard then return end

    NameLabel.Visible =
        PreviewEnabled and PreviewStates["Player Names"]

    DistanceLabel.Visible =
        PreviewEnabled and PreviewStates["Distance"]

    HealthBackground.Visible =
        PreviewEnabled and PreviewStates["Health Bar"]

    HealthText.Visible =
        PreviewEnabled and PreviewStates["Health Bar"]

    TracerLine.Visible =
        PreviewEnabled and PreviewStates["Tracers"]

    if PreviewBox then
        PreviewBox.Visible =
            PreviewEnabled and PreviewStates["Player Boxes"]
    end

    if PreviewEnabled and PreviewStates["Skeleton"] then
        if #SkeletonObjects == 0 then
            CreateSkeleton()
        end

        for _,object in ipairs(SkeletonObjects) do
            if object:IsA("Beam") then
                object.Enabled = true
            end
        end
    else
        for _,object in ipairs(SkeletonObjects) do
            if object:IsA("Beam") then
                object.Enabled = false
            end
        end
    end
end

-- AVATAR LOADING

local function LoadAvatar()
    LoadingLabel.Visible = true
    LoadingLabel.Text = "LOADING YOUR AVATAR..."

    local success,modelOrError = pcall(function()
        local description =
            Players:GetHumanoidDescriptionFromUserId(Player.UserId)

        return Players:CreateHumanoidModelFromDescription(
            description,
            Enum.HumanoidRigType.R15
        )
    end)

    if not success or not modelOrError then
        LoadingLabel.Text = "AVATAR COULD NOT LOAD"
        warn("LuianHUB avatar error:",modelOrError)
        return
    end

    local model = modelOrError
    model.Name = "LuianHUBPreviewAvatar"

    local humanoid = model:FindFirstChildOfClass("Humanoid")

    if not humanoid then
        model:Destroy()
        LoadingLabel.Text = "AVATAR HUMANOID NOT FOUND"
        return
    end

    for _,object in ipairs(model:GetDescendants()) do
        if object:IsA("Script")
        or object:IsA("LocalScript") then
            object:Destroy()

        elseif object:IsA("BasePart") then
            object.Anchored = false
            object.CanCollide = false
            object.CanTouch = false
            object.CanQuery = false
        end
    end

    model.Parent = PreviewWorld
    PreviewModel = model

    task.wait(0.15)

    for _,object in ipairs(model:GetDescendants()) do
        if object:IsA("BasePart") then
            object.Anchored = true
            object.CanCollide = false
            object.CanTouch = false
            object.CanQuery = false
        end
    end

    local root = model:FindFirstChild("HumanoidRootPart")

    if not root then
        model:Destroy()
        PreviewModel = nil
        LoadingLabel.Text = "AVATAR ROOT NOT FOUND"
        return
    end

    PreviewRoot = root

    local boxCFrame,boxSize = model:GetBoundingBox()

    model:PivotTo(
        CFrame.new(-boxCFrame.Position) * model:GetPivot()
    )

    AvatarBasePivot = model:GetPivot()
    rotationAngle = 0

    local cameraDistance = math.max(
        boxSize.X,
        boxSize.Y,
        boxSize.Z
    ) * 2.1

    PreviewCamera.CFrame = CFrame.lookAt(
        Vector3.new(0,boxSize.Y*0.05,cameraDistance),
        Vector3.new(0,0,0)
    )

    if PreviewBox then
        PreviewBox:Destroy()
    end

    PreviewBox = Instance.new("BoxHandleAdornment")
    PreviewBox.Name = "PreviewBox"
    PreviewBox.Adornee = PreviewRoot
    PreviewBox.Size = boxSize
    PreviewBox.CFrame = PreviewRoot.CFrame:ToObjectSpace(
        CFrame.new(0,0,0)
    )
    PreviewBox.Color3 = White
    PreviewBox.Transparency = 0.65
    PreviewBox.ZIndex = 5
    PreviewBox.AlwaysOnTop = true
    PreviewBox.Visible = false
    PreviewBox.Parent = PreviewRoot

    NameLabel.Text = "@"..Player.Name

    local percent = math.clamp(
        humanoid.Health/math.max(humanoid.MaxHealth,1),
        0,
        1
    )

    HealthFill.Size = UDim2.new(percent,0,1,0)
    HealthText.Text = tostring(math.floor(percent*100)).."%"

    LoadingLabel.Visible = false

    UpdatePreviewEffects()

    print("LuianHUB: Avatar preview loaded!")
end

task.spawn(function()
    local success,err = pcall(LoadAvatar)

    if not success then
        LoadingLabel.Visible = true
        LoadingLabel.Text = "AVATAR LOADING ERROR"
        warn("LuianHUB preview error:",err)
    end
end)

-- ESP MASTER SWITCH

local ESPMaster = AddMasterSwitch(
    ESP,
    "ENABLE ESP",
    "Toggle ESP preview features",
    function(enabled)
        PreviewEnabled = enabled
        PreviewCard.Visible = enabled

        for _,feature in ipairs(ESPFeatures) do
            feature.Visible = enabled
        end

        UpdatePreviewEffects()
    end
)

ESPMaster.Card.LayoutOrder = 1

local function AddESPFeature(name)
    local row = AddToggle(ESP,name,function(enabled)
        PreviewStates[name] = enabled
        UpdatePreviewEffects()
    end)

    row.Visible = false
    table.insert(ESPFeatures,row)
end

AddESPFeature("Player Boxes")
AddESPFeature("Player Names")
AddESPFeature("Distance")
AddESPFeature("Health Bar")
AddESPFeature("Skeleton")
AddESPFeature("Tracers")

-- AVATAR ROTATION

RunService.RenderStepped:Connect(function(deltaTime)
    if not Gui.Parent then return end
    if not PreviewEnabled then return end
    if not PreviewModel or not PreviewModel.Parent then return end
    if not AvatarBasePivot then return end

    rotationAngle += rotationSpeed*deltaTime

    PreviewModel:PivotTo(
        AvatarBasePivot*CFrame.Angles(0,rotationAngle,0)
    )

    if TracerLine.Visible and PreviewRoot then
        local screenPosition,onScreen =
            PreviewCamera:WorldToViewportPoint(
                PreviewRoot.Position
            )

        if onScreen then
            local startPoint = Vector2.new(
                Viewport.AbsoluteSize.X/2,
                Viewport.AbsoluteSize.Y-5
            )

            local endPoint = Vector2.new(
                screenPosition.X,
                screenPosition.Y
            )

            local difference = endPoint-startPoint

            TracerLine.Position = UDim2.fromOffset(
                startPoint.X,
                startPoint.Y
            )

            TracerLine.Size = UDim2.fromOffset(
                difference.Magnitude,
                2
            )

            TracerLine.Rotation = math.deg(
                math.atan2(difference.Y,difference.X)
            )
        end
    end
end)

-- CHARACTER TAB

local Character = PageFrames.Character
AddSection(Character,"CHARACTER SETTINGS")

AddToggle(Character,"Walkspeed")
AddToggle(Character,"No Clip")
AddToggle(Character,"Fly")
AddToggle(Character,"360 Helicopter")

-- VISUALS TAB

local Visuals = PageFrames.Visuals
AddSection(Visuals,"VISUAL SETTINGS")

AddToggle(Visuals,"No Textures")
AddToggle(Visuals,"Custom Skies")
AddToggle(Visuals,"Cosmetic Changer")
AddToggle(Visuals,"Brightness")
AddToggle(Visuals,"Fog")

-- CONFIGURATIONS TAB

local Config = PageFrames.Configurations
AddSection(Config,"CONFIG MANAGER")

-- NOTIFICATION

local function Notify(message)
    local notification = New("Frame",{
        Name = "ConfigNotification",
        Size = UDim2.fromOffset(260,42),
        Position = UDim2.new(0.5,-130,0,-55),
        BackgroundColor3 = Color3.fromRGB(18,18,18),
        BorderSizePixel = 0,
        ZIndex = 20
    },Gui)

    Corner(notification,7)
    Stroke(notification,White,1)

    local notificationText = New("TextLabel",{
        Size = UDim2.new(1,-16,1,0),
        Position = UDim2.fromOffset(8,0),
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = White,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextWrapped = true,
        ZIndex = 21
    },notification)

    TweenService:Create(
        notification,
        TweenInfo.new(0.35,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),
        {Position = UDim2.new(0.5,-130,0,18)}
    ):Play()

    task.delay(2.5,function()
        if notification and notification.Parent then
            local tween = TweenService:Create(
                notification,
                TweenInfo.new(0.3,Enum.EasingStyle.Quart,Enum.EasingDirection.In),
                {Position = UDim2.new(0.5,-130,0,-55)}
            )

            tween:Play()
            tween.Completed:Wait()

            if notification then
                notification:Destroy()
            end
        end
    end)
end

local ConfigNameBox = New("TextBox",{
    Size = UDim2.new(1,-5,0,38),
    BackgroundColor3 = Color3.fromRGB(20,20,20),
    Text = "",
    PlaceholderText = "Enter configuration name...",
    PlaceholderColor3 = Color3.fromRGB(130,130,130),
    TextColor3 = White,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    ClearTextOnFocus = false
},Config)

Corner(ConfigNameBox,6)
Stroke(ConfigNameBox,Color3.fromRGB(90,90,90),1)

local ButtonRow = New("Frame",{
    Size = UDim2.new(1,-5,0,38),
    BackgroundTransparency = 1
},Config)

New("UIListLayout",{
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0,7),
    SortOrder = Enum.SortOrder.LayoutOrder
},ButtonRow)

local CreateButton = New("TextButton",{
    Size = UDim2.new(0.5,-4,1,0),
    BackgroundColor3 = White,
    Text = "CREATE CONFIG",
    TextColor3 = Black,
    TextSize = 10,
    Font = Enum.Font.GothamBold
},ButtonRow)

Corner(CreateButton,6)

local LoadButton = New("TextButton",{
    Size = UDim2.new(0.5,-4,1,0),
    BackgroundColor3 = Color3.fromRGB(45,45,45),
    Text = "LOAD CONFIG",
    TextColor3 = White,
    TextSize = 10,
    Font = Enum.Font.GothamBold
},ButtonRow)

Corner(LoadButton,6)

-- AUTOLOAD AND DELETE BUTTONS

local ActionRow = New("Frame",{
    Size = UDim2.new(1,-5,0,38),
    BackgroundTransparency = 1
},Config)

New("UIListLayout",{
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0,7),
    SortOrder = Enum.SortOrder.LayoutOrder
},ActionRow)

local AutoloadButton = New("TextButton",{
    Size = UDim2.new(0.5,-4,1,0),
    BackgroundColor3 = Color3.fromRGB(55,55,55),
    Text = "SET AS AUTOLOAD",
    TextColor3 = White,
    TextSize = 9,
    Font = Enum.Font.GothamBold
},ActionRow)

Corner(AutoloadButton,6)

local DeleteButton = New("TextButton",{
    Size = UDim2.new(0.5,-4,1,0),
    BackgroundColor3 = Color3.fromRGB(65,30,30),
    Text = "DELETE CONFIG",
    TextColor3 = White,
    TextSize = 9,
    Font = Enum.Font.GothamBold
},ActionRow)

Corner(DeleteButton,6)

local ConfigListButton = New("TextButton",{
    Size = UDim2.new(1,-5,0,38),
    BackgroundColor3 = Color3.fromRGB(20,20,20),
    Text = "SELECT CONFIG  ▼",
    TextColor3 = White,
    TextSize = 11,
    Font = Enum.Font.GothamBold
},Config)

Corner(ConfigListButton,6)
Stroke(ConfigListButton,Color3.fromRGB(75,75,75),1)

local ConfigList = New("Frame",{
    Size = UDim2.new(1,-5,0,0),
    BackgroundColor3 = Color3.fromRGB(15,15,15),
    ClipsDescendants = true,
    Visible = false
},Config)

Corner(ConfigList,6)

New("UIListLayout",{
    Padding = UDim.new(0,4),
    SortOrder = Enum.SortOrder.LayoutOrder
},ConfigList)

local ConfigStatus = New("TextLabel",{
    Size = UDim2.new(1,-5,0,25),
    BackgroundTransparency = 1,
    Text = "No configuration selected",
    TextColor3 = Color3.fromRGB(150,150,150),
    TextSize = 10,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left
},Config)

local listOpen = false

local function GetConfigCount()
    local count = 0

    for _ in pairs(SavedConfigs) do
        count += 1
    end

    return count
end

local function RefreshConfigList()
    for _,child in ipairs(ConfigList:GetChildren()) do
        if child:IsA("TextButton")
        or child.Name == "EmptyMessage" then
            child:Destroy()
        end
    end

    local names = {}

    for name in pairs(SavedConfigs) do
        table.insert(names,name)
    end

    table.sort(names)

    for i,name in ipairs(names) do
        local isAutoload = AutoloadConfigName == name
        local isSelected = SelectedConfig == name

        local item = New("TextButton",{
            Size = UDim2.new(1,-8,0,32),
            BackgroundColor3 =
                isSelected
                and Color3.fromRGB(75,75,75)
                or Color3.fromRGB(30,30,30),
            Text = isAutoload
                and "   ★  "..name
                or "   "..name,
            TextColor3 = White,
            TextSize = 11,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = i
        },ConfigList)

        Corner(item,5)

        item.MouseButton1Click:Connect(function()
            SelectedConfig = name
            ConfigListButton.Text = name.."  ▼"
            ConfigStatus.Text = "Selected: "..name
            RefreshConfigList()
        end)
    end

    local count = GetConfigCount()
    local height = math.min(count*36,180)

    if count == 0 then
        height = 35

        New("TextLabel",{
            Name = "EmptyMessage",
            Size = UDim2.new(1,-8,0,30),
            BackgroundTransparency = 1,
            Text = "No saved configurations",
            TextColor3 = Color3.fromRGB(130,130,130),
            TextSize = 10,
            Font = Enum.Font.Gotham
        },ConfigList)
    end

    if listOpen then
        ConfigList.Size = UDim2.new(1,-5,0,height)
    end
end

ConfigListButton.MouseButton1Click:Connect(function()
    listOpen = not listOpen

    if listOpen then
        RefreshConfigList()
        ConfigList.Visible = true

        ConfigListButton.Text =
            (SelectedConfig or "SELECT CONFIG").."  ▲"

        TweenService:Create(
            ConfigList,
            TweenInfo.new(0.25,Enum.EasingStyle.Quart),
            {
                Size = UDim2.new(
                    1,-5,0,math.min(
                        math.max(GetConfigCount(),1)*36,
                        180
                    )
                )
            }
        ):Play()
    else
        ConfigListButton.Text =
            (SelectedConfig or "SELECT CONFIG").."  ▼"

        local tween = TweenService:Create(
            ConfigList,
            TweenInfo.new(0.2,Enum.EasingStyle.Quart),
            {Size = UDim2.new(1,-5,0,0)}
        )

        tween:Play()

        task.delay(0.21,function()
            if not listOpen then
                ConfigList.Visible = false
            end
        end)
    end
end)

-- CREATE CONFIG

CreateButton.MouseButton1Click:Connect(function()
    local name = ConfigNameBox.Text
    name = name:match("^%s*(.-)%s*$")

    if name == "" then
        ConfigStatus.Text = "Enter a configuration name first"
        return
    end

    if #name > 25 then
        ConfigStatus.Text = "Name must be 25 characters or less"
        return
    end

    SavedConfigs[name] = GetConfigSnapshot()
    SelectedConfig = name

    SaveConfigData()

    ConfigListButton.Text = name.."  ▼"
    ConfigStatus.Text = "Saved configuration: "..name

    RefreshConfigList()
    Notify(name.." created successfully")
end)

-- LOAD CONFIG

LoadButton.MouseButton1Click:Connect(function()
    if not SelectedConfig then
        ConfigStatus.Text = "Select a configuration first"
        return
    end

    local snapshot = SavedConfigs[SelectedConfig]

    if not snapshot then
        ConfigStatus.Text = "Configuration not found"
        return
    end

    local loadedName = SelectedConfig

    local success = ApplyConfigSnapshot(snapshot)

    if success then
        ConfigStatus.Text = "Loaded configuration: "..loadedName
        Notify(loadedName.." has been loaded")
    else
        ConfigStatus.Text = "Could not load configuration"
    end
end)

-- SET AUTOLOAD

AutoloadButton.MouseButton1Click:Connect(function()
    if not SelectedConfig then
        ConfigStatus.Text = "Select a configuration first"
        return
    end

    if not SavedConfigs[SelectedConfig] then
        ConfigStatus.Text = "Configuration not found"
        return
    end

    AutoloadConfigName = SelectedConfig

    SaveConfigData()
    RefreshConfigList()

    ConfigStatus.Text = "Autoload set: "..SelectedConfig
    Notify(SelectedConfig.." set as autoload")
end)

-- DELETE CONFIG

DeleteButton.MouseButton1Click:Connect(function()
    if not SelectedConfig then
        ConfigStatus.Text = "Select a configuration first"
        return
    end

    local deletedName = SelectedConfig

    if not SavedConfigs[deletedName] then
        ConfigStatus.Text = "Configuration not found"
        return
    end

    SavedConfigs[deletedName] = nil

    if AutoloadConfigName == deletedName then
        AutoloadConfigName = nil
    end

    SelectedConfig = nil

    ConfigListButton.Text = "SELECT CONFIG  ▼"
    ConfigStatus.Text = "Deleted configuration: "..deletedName

    SaveConfigData()
    RefreshConfigList()

    Notify(deletedName.." deleted")
end)

RefreshConfigList()

-- AUTOLOAD CONFIG ON SCRIPT START

if AutoloadConfigName and SavedConfigs[AutoloadConfigName] then
    local loadedName = AutoloadConfigName
    local success = ApplyConfigSnapshot(SavedConfigs[loadedName])

    if success then
        SelectedConfig = loadedName
        ConfigListButton.Text = loadedName.."  ▼"
        ConfigStatus.Text = "Loaded configuration: "..loadedName

        RefreshConfigList()
        Notify(loadedName.." has been loaded")
    end
end

-- FOOTER

New("TextLabel",{
    Size = UDim2.new(1,-15,0,17),
    Position = UDim2.new(0,8,1,-20),
    BackgroundTransparency = 1,
    Text = "LuianHUB                         v1.0",
    TextColor3 = Color3.fromRGB(145,145,145),
    TextSize = 9,
    Font = Enum.Font.Gotham
},Main)

-- MINIMIZE / CLOSE

local minimized = false

Minimize.MouseButton1Click:Connect(function()
    minimized = not minimized

    Tabs.Visible = not minimized
    Pages.Visible = not minimized

    Main.Size = minimized
        and UDim2.fromOffset(350,48)
        or UDim2.fromOffset(350,390)

    Minimize.Text = minimized and "+" or "−"
end)

Close.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

-- FLOATING LH BUTTON

local Floating = New("TextButton",{
    Name = "FloatingLH",
    Size = UDim2.fromOffset(43,43),
    Position = UDim2.new(0,20,0.5,-20),
    BackgroundColor3 = Black,
    Text = "LH",
    TextColor3 = White,
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
},Gui)

Corner(Floating,9)
Stroke(Floating,White,1.5)

local floatDragging = false
local moved = false
local floatStart
local floatPosition
local activeInput

Floating.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        floatDragging = true
        moved = false
        activeInput = input
        floatStart = input.Position
        floatPosition = Floating.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if not floatDragging then return end

    local isMovement =
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input == activeInput

    if isMovement then
        local delta = input.Position-floatStart

        if delta.Magnitude > 5 then
            moved = true
        end

        if moved then
            Floating.Position = UDim2.new(
                floatPosition.X.Scale,
                floatPosition.X.Offset+delta.X,
                floatPosition.Y.Scale,
                floatPosition.Y.Offset+delta.Y
            )
        end
    end
end)

UIS.InputEnded:Connect(function(input)
    if input == activeInput
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        if floatDragging and not moved then
            Main.Visible = not Main.Visible
        end

        floatDragging = false
        activeInput = nil
    end
end)

print("LuianHUB | RIVALS loaded!")
print("ESP preview system initialized!")
print("Configuration manager initialized!")
