--[[
	redz Library V5 — versão melhorada (v1.3.0)

	Novidades da v1.3.0:
	  • Section com ícone (à esquerda do título) que aceita QUALQUER imagem, não só os ícones da lib:
	    nome de ícone da lib, rbxassetid://, número, URL externa (https://...png) ou arquivo da
	    pasta workspace do executor. Troca em tempo real com Section:SetIcon(...)
	  • Checkbox: o ✓ agora é desenhado pela própria lib quando a lista de ícones não carrega

	Principais mudanças em relação à versão anterior:
	  • Corrigidos bugs que quebravam a lib (typo `Comnection` no SetTheme, `VerifyTheme` usado
	    antes de ser declarado, `SetSlider` global compartilhado entre sliders, Visible(false) que
	    nunca escondia, TextWrapped com string no Discord, chaves de tema ausentes em Dark/Darker...)
	  • Suporte real a toque (mobile) em arrastar janela, redimensionar e sliders
	  • Partículas independentes de FPS, pausadas quando a UI está oculta/minimizada
	  • Dropdown reescrito (abre para cima quando falta espaço, API Add/Remove/Select funcionando)
	  • Callbacks nunca mais são sobrescritos (Set(func) agora adiciona)
	  • Limpeza correta de conexões/instâncias ao fechar (sem vazamento de memória)
	  • Novos: redzlib:Notify, Window:SetToggleKey, Window:Destroy, :Get() nos elementos
	  • O download dos ícones agora é protegido com pcall (a lib carrega mesmo offline)
]]

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local Player = Players.LocalPlayer

local MouseButton1 = Enum.UserInputType.MouseButton1
local MouseMovement = Enum.UserInputType.MouseMovement
local Touch = Enum.UserInputType.Touch

local function IsPointer(Input)
	return Input.UserInputType == MouseButton1 or Input.UserInputType == Touch
end

local function IsMove(Input)
	return Input.UserInputType == MouseMovement or Input.UserInputType == Touch
end

local function LoadIcons()
	local ok, result = pcall(function()
		return loadstring(game:HttpGet("https://raw.githubusercontent.com/raelhubfunctions/Rael-hub-libary/refs/heads/main/Icons.lua"))()
	end)
	return (ok and type(result) == "table") and result or {}
end

local redzlib = {
	Themes = {
		Darker = {
			["Color Hub 1"] = ColorSequence.new({
				ColorSequenceKeypoint.new(0.00, Color3.fromRGB(25, 25, 25)),
				ColorSequenceKeypoint.new(0.50, Color3.fromRGB(32.5, 32.5, 32.5)),
				ColorSequenceKeypoint.new(1.00, Color3.fromRGB(25, 25, 25))
			}),
			["Color Hub 2"] = Color3.fromRGB(30, 30, 30),
			["Color Stroke"] = Color3.fromRGB(40, 40, 40),
			["Color Theme"] = Color3.fromRGB(88, 101, 242),
			["Color Text"] = Color3.fromRGB(243, 243, 243),
			["Color Dark Text"] = Color3.fromRGB(180, 180, 180),
			["Color Dark Purple"] = Color3.fromRGB(88, 101, 242),
			["Color Dark Greem"] = Color3.fromRGB(43, 255, 0)
		},
		Dark = {
			["Color Hub 1"] = ColorSequence.new({
				ColorSequenceKeypoint.new(0.00, Color3.fromRGB(40, 40, 40)),
				ColorSequenceKeypoint.new(0.50, Color3.fromRGB(47.5, 47.5, 47.5)),
				ColorSequenceKeypoint.new(1.00, Color3.fromRGB(40, 40, 40))
			}),
			["Color Hub 2"] = Color3.fromRGB(45, 45, 45),
			["Color Stroke"] = Color3.fromRGB(65, 65, 65),
			["Color Theme"] = Color3.fromRGB(65, 150, 255),
			["Color Text"] = Color3.fromRGB(245, 245, 245),
			["Color Dark Text"] = Color3.fromRGB(190, 190, 190),
			["Color Dark Purple"] = Color3.fromRGB(65, 150, 255),
			["Color Dark Greem"] = Color3.fromRGB(43, 255, 0)
		},
		Purple = {
			["Color Hub 1"] = ColorSequence.new({
				ColorSequenceKeypoint.new(0.00, Color3.fromRGB(27.5, 25, 30)),
				ColorSequenceKeypoint.new(0.50, Color3.fromRGB(32.5, 32.5, 32.5)),
				ColorSequenceKeypoint.new(1.00, Color3.fromRGB(27.5, 25, 30))
			}),
			["Color Hub 2"] = Color3.fromRGB(30, 30, 30),
			["Color Stroke"] = Color3.fromRGB(40, 40, 40),
			["Color Theme"] = Color3.fromRGB(179, 0, 255),
			["Color Text"] = Color3.fromRGB(240, 240, 240),
			["Color Dark Text"] = Color3.fromRGB(180, 180, 180),
			["Color Dark Purple"] = Color3.fromRGB(179, 0, 255),
			["Color Dark Greem"] = Color3.fromRGB(43, 255, 0)
		}
	},
	Info = {
		Version = "1.2.0"
	},
	Save = {
		UISize = {550, 380},
		TabSize = 160,
		Theme = "Purple"
	},
	Settings = {},
	Connection = {},
	Instances = {},
	Elements = {},
	Options = {},
	Flags = {},
	Tabs = {},
	Icons = LoadIcons()
}

local SaveFileName = "redz library V5.json"
local GuiName = "redz Library V5"

local Camera = workspace.CurrentCamera
local ScaleBase = 450
local UIScale = (Camera and Camera.ViewportSize.Y or ScaleBase) / ScaleBase

local Settings = redzlib.Settings
local Flags = redzlib.Flags

-- /////////// Utilidades de criação /////////// --
local SetProps, SetChildren, InsertTheme, Create do
	InsertTheme = function(Inst, Type)
		local Entry = {Instance = Inst, Type = Type}
		table.insert(redzlib.Instances, Entry)

		Inst.Destroying:Connect(function()
			local Index = table.find(redzlib.Instances, Entry)
			if Index then
				table.remove(redzlib.Instances, Index)
			end
		end)
		return Inst
	end

	SetChildren = function(Inst, Children)
		if Children then
			for _, Child in ipairs(Children) do
				Child.Parent = Inst
			end
		end
		return Inst
	end

	SetProps = function(Inst, Props)
		if Props then
			for Prop, Value in pairs(Props) do
				Inst[Prop] = Value
			end
		end
		return Inst
	end

	-- Create("Frame", Parent, Props, Children)  ou  Create("Frame", Props, Children)
	Create = function(ClassName, A, B, C)
		local New = Instance.new(ClassName)

		if typeof(A) == "Instance" then
			SetProps(New, B)
			SetChildren(New, C)
			New.Parent = A
		else
			SetProps(New, A)
			SetChildren(New, B)
		end
		return New
	end
end

local function VerifyTheme(ThemeName)
	return type(ThemeName) == "string" and redzlib.Themes[ThemeName] ~= nil
end

local function SaveJson(FileName, Data)
	if not writefile then return end
	pcall(function()
		writefile(FileName, HttpService:JSONEncode(Data))
	end)
end

local function LoadSave()
	if not (readfile and isfile) then return end

	local ok, Data = pcall(function()
		if isfile(SaveFileName) then
			return HttpService:JSONDecode(readfile(SaveFileName))
		end
	end)
	if not ok or type(Data) ~= "table" then return end

	local Size = Data.UISize
	if type(Size) == "table" and tonumber(Size[1]) and tonumber(Size[2]) then
		redzlib.Save.UISize = {
			math.clamp(Size[1], 430, 1000),
			math.clamp(Size[2], 200, 500)
		}
	end
	if tonumber(Data.TabSize) then
		redzlib.Save.TabSize = math.clamp(Data.TabSize, 135, 250)
	end
	if VerifyTheme(Data.Theme) then
		redzlib.Save.Theme = Data.Theme
	end
end
LoadSave()

local Theme = redzlib.Themes[redzlib.Save.Theme]

-- /////////// Funções auxiliares /////////// --
local Funcs = {} do
	function Funcs:InsertCallback(Tab, Func)
		if type(Func) == "function" then
			table.insert(Tab, Func)
		end
		return Func
	end

	function Funcs:FireCallback(Tab, ...)
		for _, Func in ipairs(Tab) do
			if type(Func) == "function" then
				task.spawn(Func, ...)
			end
		end
	end

	-- Bool == nil alterna a visibilidade
	function Funcs:ToggleVisible(Obj, Bool)
		if Bool == nil then
			Obj.Visible = not Obj.Visible
		else
			Obj.Visible = Bool and true or false
		end
	end

	function Funcs:GetConnectionFunctions(ConnectedFuncs, Func)
		local Connected = {Function = Func, Connected = true}

		function Connected:Disconnect()
			if self.Connected then
				self.Connected = false
				local Index = table.find(ConnectedFuncs, self.Function)
				if Index then
					table.remove(ConnectedFuncs, Index)
				end
			end
		end

		function Connected:Fire(...)
			if self.Connected then
				task.spawn(self.Function, ...)
			end
		end

		return Connected
	end

	function Funcs:GetCallback(Configs, Index)
		local Func = Configs[Index] or Configs.Callback or function() end

		if type(Func) == "table" then
			local Target, Key = Func[1], Func[2]
			return {function(Value) Target[Key] = Value end}
		end
		return {Func}
	end
end

local Connections, Connection = {}, redzlib.Connection do
	local function NewConnectionList(List)
		for _, CoName in ipairs(List) do
			local ConnectedFuncs, Connect = {}, {}
			Connection[CoName] = Connect
			Connections[CoName] = ConnectedFuncs
			Connect.Name = CoName

			function Connect:Connect(Func)
				if type(Func) == "function" then
					table.insert(ConnectedFuncs, Func)
					return Funcs:GetConnectionFunctions(ConnectedFuncs, Func)
				end
			end

			function Connect:Once(Func)
				if type(Func) == "function" then
					local Connected
					local function Wrapper(...)
						Connected:Disconnect()
						task.spawn(Func, ...)
					end

					table.insert(ConnectedFuncs, Wrapper)
					Connected = Funcs:GetConnectionFunctions(ConnectedFuncs, Wrapper)
					return Connected
				end
			end
		end
	end

	function Connection:FireConnection(CoName, ...)
		local Name = type(CoName) == "string" and CoName or CoName.Name
		local List = Connections[Name]
		if not List then return end

		-- cópia: um callback pode se desconectar durante o disparo
		for _, Func in ipairs(table.clone(List)) do
			task.spawn(Func, ...)
		end
	end

	NewConnectionList({"FlagsChanged", "ThemeChanged", "FileSaved", "ThemeChanging", "OptionAdded"})
end

local GetFlag, SetFlag, CheckFlag do
	CheckFlag = function(Name)
		return type(Name) == "string" and Flags[Name] ~= nil
	end

	GetFlag = function(Name)
		return type(Name) == "string" and Flags[Name]
	end

	SetFlag = function(Flag, Value)
		if Flag and (Value ~= Flags[Flag] or type(Value) == "table") then
			Flags[Flag] = Value
			Connection:FireConnection("FlagsChanged", Flag, Value)
		end
	end

	-- Salva no máximo uma vez a cada 0.25s, sempre com o estado mais recente
	local SavePending = false
	Connection.FlagsChanged:Connect(function()
		local ScriptFile = Settings.ScriptFile
		if SavePending or not ScriptFile or not writefile then return end

		SavePending = true
		task.delay(0.25, function()
			SavePending = false

			local Success, Encoded = pcall(function()
				return HttpService:JSONEncode(Flags)
			end)
			if Success and pcall(writefile, ScriptFile, Encoded) then
				Connection:FireConnection("FileSaved", "Script-Flags", ScriptFile, Encoded)
			end
		end)
	end)
end

-- /////////// ScreenGui /////////// --
local ScreenGui do
	local function GetGuiParent()
		local ok, Hui = pcall(function() return gethui and gethui() end)
		if ok and typeof(Hui) == "Instance" then return Hui end
		return CoreGui
	end

	-- remove instâncias antigas ANTES de criar a nova
	for _, Parent in ipairs({CoreGui, GetGuiParent()}) do
		pcall(function()
			local Old = Parent:FindFirstChild(GuiName)
			if Old then Old:Destroy() end
		end)
	end

	ScreenGui = Create("ScreenGui", GetGuiParent(), {
		Name = GuiName,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	})
end

local ScaleObject = Create("UIScale", ScreenGui, {
	Scale = UIScale,
	Name = "Scale"
})

local function UpdateScale()
	local Viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, ScaleBase)
	UIScale = math.max(Viewport.Y / ScaleBase, 0.1)
	ScaleObject.Scale = UIScale
end
UpdateScale()

if Camera then
	Camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)
end

local function GetStr(Val)
	if type(Val) == "function" then
		return Val()
	end
	return Val
end

local function CreateTween(Configs)
	local Inst = Configs[1] or Configs.Instance
	local Prop = Configs[2] or Configs.Prop
	local NewVal = Configs[3] or Configs.NewVal
	local Time = Configs[4] or Configs.Time or 0.5
	local TweenWait = Configs[5] or Configs.wait or false
	local Style = Configs[6] or Configs.Style or Enum.EasingStyle.Quint

	local Tween = TweenService:Create(Inst, TweenInfo.new(Time, Style), {[Prop] = NewVal})
	Tween:Play()
	if TweenWait then
		Tween.Completed:Wait()
	end
	return Tween
end

-- Executa Func quando o clique/toque é solto sobre Inst
local function ConnectSave(Inst, Func)
	Inst.InputBegan:Connect(function(Input)
		if IsPointer(Input) then
			local Conn
			Conn = Input.Changed:Connect(function()
				if Input.UserInputState == Enum.UserInputState.End then
					Conn:Disconnect()
					Func()
				end
			end)
		end
	end)
end

-- Arrasta Inst com mouse OU toque. Smooth = true suaviza o movimento.
-- Define o atributo "redzDragged" quando houve movimento real (útil para ignorar cliques após arrastar).
local function MakeDrag(Inst, Smooth)
	pcall(function()
		Inst.Active = true
		Inst.AutoButtonColor = false
	end)

	local Dragging, DragInput = false, nil
	local DragStart, StartPos, Target
	local ReleasedAt = 0
	local Heartbeat

	local function StopSmooth()
		if Heartbeat then
			Heartbeat:Disconnect()
			Heartbeat = nil
		end
	end

	local function StartSmooth()
		if Heartbeat then return end
		Heartbeat = RunService.Heartbeat:Connect(function(dt)
			if not Inst.Parent then return StopSmooth() end

			Inst.Position = Inst.Position:Lerp(Target, math.clamp(dt * 25, 0, 1))
			if not Dragging and os.clock() - ReleasedAt > 0.3 then
				Inst.Position = Target
				StopSmooth()
			end
		end)
	end

	Inst.InputBegan:Connect(function(Input)
		if not IsPointer(Input) then return end

		Dragging = true
		DragStart = Input.Position
		StartPos = Inst.Position
		Target = StartPos
		Inst:SetAttribute("redzDragged", false)

		local Conn
		Conn = Input.Changed:Connect(function()
			if Input.UserInputState == Enum.UserInputState.End then
				Dragging = false
				ReleasedAt = os.clock()
				Conn:Disconnect()
			end
		end)
	end)

	Inst.InputChanged:Connect(function(Input)
		if IsMove(Input) then
			DragInput = Input
		end
	end)

	local InputConn = UserInputService.InputChanged:Connect(function(Input)
		if not Dragging or Input ~= DragInput then return end

		local Delta = Input.Position - DragStart
		if Delta.Magnitude > 4 then
			Inst:SetAttribute("redzDragged", true)
		end

		Target = UDim2.new(
			StartPos.X.Scale, StartPos.X.Offset + Delta.X / UIScale,
			StartPos.Y.Scale, StartPos.Y.Offset + Delta.Y / UIScale
		)

		if Smooth then
			StartSmooth()
		else
			Inst.Position = Target
		end
	end)

	Inst.Destroying:Connect(function()
		InputConn:Disconnect()
		StopSmooth()
	end)

	return Inst
end

-- /////////// Elementos base /////////// --
local function AddEle(Name, Func)
	redzlib.Elements[Name] = Func
end

local function Make(Ele, Inst, Props, ...)
	return redzlib.Elements[Ele](Inst, Props, ...)
end

AddEle("Corner", function(Parent, CornerRadius)
	return Create("UICorner", Parent, {
		CornerRadius = CornerRadius or UDim.new(0, 7)
	})
end)

AddEle("Stroke", function(Parent, Props, ...)
	local Args = {...}
	return InsertTheme(SetProps(Create("UIStroke", Parent, {
		Color = Args[1] or Theme["Color Stroke"],
		Thickness = Args[2] or 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}), Props), "Stroke")
end)

AddEle("Button", function(Parent, Props, ...)
	local Args = {...}
	local New = InsertTheme(SetProps(Create("TextButton", Parent, {
		Text = "",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Theme["Color Hub 2"],
		AutoButtonColor = false
	}), Props), "Frame")

	-- Escala em vez de mexer no Size: não briga com AutomaticSize/UIListLayout
	local PressScale = Create("UIScale", New, {Scale = 1})
	local IsMouseOver = false

	New.MouseEnter:Connect(function()
		IsMouseOver = true
		CreateTween({New, "BackgroundTransparency", 0.4, 0.15})
	end)

	New.MouseLeave:Connect(function()
		IsMouseOver = false
		CreateTween({New, "BackgroundTransparency", 0, 0.15})
		CreateTween({PressScale, "Scale", 1, 0.15})
	end)

	New.MouseButton1Down:Connect(function()
		CreateTween({PressScale, "Scale", 0.98, 0.1})
		CreateTween({New, "BackgroundTransparency", 0.6, 0.1})
	end)

	New.MouseButton1Up:Connect(function()
		CreateTween({PressScale, "Scale", 1, 0.15})
		CreateTween({New, "BackgroundTransparency", IsMouseOver and 0.4 or 0, 0.15})
	end)

	if Args[1] then
		New.Activated:Connect(Args[1])
	end

	return New
end)

AddEle("Gradient", function(Parent, Props)
	return InsertTheme(SetProps(Create("UIGradient", Parent, {
		Color = Theme["Color Hub 1"]
	}), Props), "Gradient")
end)

local function ButtonFrame(Parent, Title, Description, HolderSize)
	local TitleL = InsertTheme(Create("TextLabel", {
		Font = Enum.Font.FredokaOne,
		TextColor3 = Theme["Color Text"],
		Size = UDim2.new(1, -20),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0, 0, 0.5),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		RichText = true
	}), "Text")

	local DescL = InsertTheme(Create("TextLabel", {
		Font = Enum.Font.Gotham,
		TextColor3 = Theme["Color Dark Text"],
		Size = UDim2.new(1, -20),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0, 12, 0, 15),
		BackgroundTransparency = 1,
		TextWrapped = true,
		TextSize = 8,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		RichText = true
	}), "DarkText")

	local Frame = Make("Button", Parent, {
		Size = UDim2.new(1, 0, 0, 25),
		AutomaticSize = Enum.AutomaticSize.Y,
		Name = "Option"
	})
	Make("Corner", Frame, UDim.new(0, 6))

	local LabelHolder = Create("Frame", Frame, {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = HolderSize,
		Position = UDim2.new(0, 10, 0),
		AnchorPoint = Vector2.new(0, 0)
	}, {
		Create("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 2)
		}),
		Create("UIPadding", {
			PaddingBottom = UDim.new(0, 5),
			PaddingTop = UDim.new(0, 5)
		}),
		TitleL,
		DescL
	})

	local Label = {}
	function Label:SetTitle(NewTitle)
		if type(NewTitle) == "string" and NewTitle:gsub(" ", ""):len() > 0 then
			TitleL.Text = NewTitle
		end
	end
	function Label:SetDesc(NewDesc)
		if type(NewDesc) == "string" and NewDesc:gsub(" ", ""):len() > 0 then
			DescL.Visible = true
			DescL.Text = NewDesc
			LabelHolder.Position = UDim2.new(0, 10, 0)
			LabelHolder.AnchorPoint = Vector2.new(0, 0)
		else
			DescL.Visible = false
			DescL.Text = ""
			LabelHolder.Position = UDim2.new(0, 10, 0.5)
			LabelHolder.AnchorPoint = Vector2.new(0, 0.5)
		end
	end

	Label:SetTitle(Title)
	Label:SetDesc(Description)
	return Frame, Label
end

-- Propriedade de cor correta para cada tipo de instância
local function GetColor(Inst)
	if Inst:IsA("UIStroke") then
		return "Color"
	elseif Inst:IsA("ScrollingFrame") then
		return "ScrollBarImageColor3"
	elseif Inst:IsA("TextLabel") or Inst:IsA("TextButton") or Inst:IsA("TextBox") then
		return "TextColor3"
	elseif Inst:IsA("ImageLabel") or Inst:IsA("ImageButton") then
		return "ImageColor3"
	elseif Inst:IsA("GuiObject") then
		return "BackgroundColor3"
	end
	return ""
end

local ThemeKeys = {
	Stroke = "Color Stroke",
	Theme = "Color Theme",
	Text = "Color Text",
	DarkText = "Color Dark Text",
	ScrollBar = "Color Theme",
	Accent = "Color Dark Purple",
	Success = "Color Dark Greem"
}

local function ApplyTheme(Entry, Animate)
	local Inst, Type = Entry.Instance, Entry.Type
	if not Inst then return end

	local Prop, Value
	if Type == "Gradient" then
		Inst.Color = Theme["Color Hub 1"]
		return
	elseif Type == "Frame" then
		Prop, Value = "BackgroundColor3", Theme["Color Hub 2"]
	elseif ThemeKeys[Type] then
		Prop, Value = GetColor(Inst), Theme[ThemeKeys[Type]]
	end

	if not Prop or Prop == "" or Value == nil then return end
	if Animate then
		CreateTween({Inst, Prop, Value, 0.25})
	else
		Inst[Prop] = Value
	end
end

-- /////////// API pública (global) /////////// --
function redzlib:GetIcon(Index)
	if type(Index) ~= "string" or Index:find("rbxassetid://") or #Index == 0 then
		return Index
	end

	local FirstMatch = nil
	Index = string.lower(Index):gsub("lucide", ""):gsub("-", "")

	for Name, Icon in pairs(self.Icons) do
		Name = Name:gsub("lucide", ""):gsub("-", "")
		if Name == Index then
			return Icon
		elseif not FirstMatch and Name:find(Index, 1, true) then
			FirstMatch = Icon
		end
	end

	return FirstMatch or Index
end

-- Converte qualquer "fonte de imagem" em algo que o ImageLabel.Image aceita.
-- Aceita:
--   • nome de ícone da lib ("home", "lucide-sword")
--   • "rbxassetid://123", "rbxthumb://...", "rbxasset://..." ou link roblox.com/asset
--   • número (123) ou string só com dígitos ("123")  -> rbxassetid://
--   • URL externa ("https://site.com/icone.png")  -> baixa e converte com getcustomasset (executor)
--   • arquivo da pasta workspace do executor ("meus_icones/foto.png")
-- Apply(Image) recebe a imagem final; "" = sem ícone. Em URLs a chamada é assíncrona.
-- Se a fonte não puder ser resolvida, só avisa (warn) e NÃO chama Apply (o ícone atual é mantido).
local ImageFolder = "redz_icons"
local ImageCache = {}

local function GetCustomAsset(Path)
	local Fn = getcustomasset or getsynasset
	if Fn then return Fn(Path) end
end

local function IsLocalFile(Path)
	if not isfile then return false end
	local Ok, Res = pcall(isfile, Path)
	return Ok and Res == true
end

local function HashString(Str)
	local H = 5381
	for I = 1, #Str do
		H = (H * 33 + Str:byte(I)) % 4294967296
	end
	return string.format("%08x", H)
end

local function DownloadFile(Url)
	local Ok, Body = pcall(game.HttpGet, game, Url)
	if Ok and type(Body) == "string" and #Body > 0 then return Body end

	local Req = request or http_request or (syn and syn.request)
	if Req then
		local Ok2, Res = pcall(Req, {Url = Url, Method = "GET"})
		if Ok2 and type(Res) == "table" and Res.Success ~= false and type(Res.Body) == "string" and #Res.Body > 0 then
			return Res.Body
		end
	end
end

local function ResolveImage(Input, Apply)
	if type(Input) == "number" then
		return Apply("rbxassetid://" .. string.format("%d", math.floor(Input)))
	end
	if type(Input) ~= "string" then return Apply("") end

	local Str = Input:match("^%s*(.-)%s*$")
	if Str == "" then return Apply("") end
	if Str:match("^%d+$") then return Apply("rbxassetid://" .. Str) end

	local Lower = Str:lower()
	if Lower:find("^rbxassetid://") or Lower:find("^rbxasset://") or Lower:find("^rbxthumb://")
		or Lower:find("^rbxgameasset://") or Lower:find("^https?://www%.roblox%.com/asset")
		or Lower:find("^https?://assetdelivery%.roblox%.com") then
		return Apply(Str)
	end

	-- URL externa: baixa uma vez para a pasta workspace e vira um asset local
	if Lower:find("^https?://") then
		if ImageCache[Str] then return Apply(ImageCache[Str]) end

		if not (getcustomasset or getsynasset) or not writefile or not isfile then
			warn("[redz] URL de ícone precisa de um executor com getcustomasset/writefile: " .. Str)
			return
		end

		task.spawn(function()
			local Path = ImageFolder .. "/" .. HashString(Str) .. ".png"
			local Ok, Asset = pcall(function()
				if not IsLocalFile(Path) then
					if makefolder and isfolder and not isfolder(ImageFolder) then
						makefolder(ImageFolder)
					end
					local Body = DownloadFile(Str)
					if not Body then error("download falhou") end
					writefile(Path, Body)
				end
				return GetCustomAsset(Path)
			end)

			if Ok and Asset then
				ImageCache[Str] = Asset
				Apply(Asset)
			else
				warn("[redz] não consegui carregar o ícone: " .. Str)
			end
		end)
		return
	end

	-- arquivo local (pasta workspace do executor)
	if IsLocalFile(Str) then
		local Ok, Asset = pcall(GetCustomAsset, Str)
		if Ok and Asset then return Apply(Asset) end
	end

	-- nome de ícone da lib
	local LibIcon = redzlib:GetIcon(Str)
	if type(LibIcon) == "string" and LibIcon:find("rbxassetid://") then
		return Apply(LibIcon)
	end

	warn("[redz] ícone não encontrado: " .. Str)
end

function redzlib:SetTheme(NewTheme)
	if not VerifyTheme(NewTheme) then return end

	Connection:FireConnection("ThemeChanging", NewTheme)

	redzlib.Save.Theme = NewTheme
	SaveJson(SaveFileName, redzlib.Save)
	Theme = redzlib.Themes[NewTheme]

	for _, Entry in ipairs(redzlib.Instances) do
		ApplyTheme(Entry, true)
	end

	Connection:FireConnection("ThemeChanged", NewTheme)
end

-- NewScale = "altura virtual" da tela: menor valor = UI maior
function redzlib:SetScale(NewScale)
	ScaleBase = math.clamp(tonumber(NewScale) or 450, 300, 2000)
	UpdateScale()
end

-- Notificações (toast) no canto inferior direito
local NotifyHolder
function redzlib:Notify(Configs)
	if type(Configs) == "string" then Configs = {Text = Configs} end
	Configs = Configs or {}

	local NTitle = Configs[1] or Configs.Title or "Notification"
	local NText = Configs[2] or Configs.Text or Configs.Content or ""
	local NDuration = Configs[3] or Configs.Duration or 4

	if not NotifyHolder or not NotifyHolder.Parent then
		NotifyHolder = Create("Frame", ScreenGui, {
			Name = "Notifications",
			Size = UDim2.new(0, 230, 1, -20),
			Position = UDim2.new(1, -10, 1, -10),
			AnchorPoint = Vector2.new(1, 1),
			BackgroundTransparency = 1
		}, {
			Create("UIListLayout", {
				Padding = UDim.new(0, 6),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Bottom
			})
		})
	end

	local Wrapper = Create("Frame", NotifyHolder, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = math.floor(os.clock() * 100)
	})

	local Card = InsertTheme(Create("Frame", Wrapper, {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0, 260, 0, 0),
		BackgroundColor3 = Theme["Color Hub 2"]
	}), "Frame")
	Make("Corner", Card, UDim.new(0, 6))
	Make("Stroke", Card)

	-- conteúdo em um frame próprio: a barra de destaque fica fora do UIListLayout
	Create("Frame", Card, {
		Name = "Content",
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1
	}, {
		Create("UIListLayout", {
			Padding = UDim.new(0, 2),
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8)
		}),
		InsertTheme(Create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Font = Enum.Font.FredokaOne,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			TextColor3 = Theme["Color Text"],
			Text = NTitle,
			LayoutOrder = 1
		}), "Text"),
		InsertTheme(Create("TextLabel", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			TextSize = 9,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			TextColor3 = Theme["Color Dark Text"],
			Text = NText,
			LayoutOrder = 2
		}), "DarkText")
	})

	local Bar = InsertTheme(Create("Frame", Card, {
		Size = UDim2.new(0, 3, 1, -10),
		Position = UDim2.new(0, 4, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Theme["Color Theme"],
		BorderSizePixel = 0
	}), "Theme")
	Make("Corner", Bar, UDim.new(0.5, 0))

	CreateTween({Card, "Position", UDim2.new(0, 0, 0, 0), 0.35})

	local Closed = false
	local function Close()
		if Closed then return end
		Closed = true
		CreateTween({Card, "Position", UDim2.new(0, 260, 0, 0), 0.3, true})
		Wrapper:Destroy()
	end

	task.delay(NDuration, Close)
	return {Close = Close}
end

function redzlib:MakeWindow(Configs)
	Configs = Configs or {}
	local WTitle = Configs[1] or Configs.Name or Configs.Title or "redz Library V5"
	local WMiniText = Configs[2] or Configs.SubTitle or "by : redz9999"

	Settings.ScriptFile = Configs[3] or Configs.SaveFolder or false

	-- Carrega as flags salvas SEM trocar a tabela (outros módulos guardam referência a ela)
	do
		local File = Settings.ScriptFile
		if type(File) == "string" and readfile and isfile then
			local ok, Saved = pcall(function()
				if isfile(File) then
					return HttpService:JSONDecode(readfile(File))
				end
			end)
			if ok and type(Saved) == "table" then
				for Key, Value in pairs(Saved) do
					Flags[Key] = Value
				end
			end
		end
	end

	local Cleanups = {}
	local function Track(Conn)
		table.insert(Cleanups, Conn)
		return Conn
	end

	local Minimized, SaveSize, WaitClick = false, nil, false
	local Window, FirstTab = {}, false
	local ContainerList = {}

	local UISizeX, UISizeY = table.unpack(redzlib.Save.UISize)
	local MainFrame = InsertTheme(Create("ImageButton", ScreenGui, {
		Size = UDim2.fromOffset(UISizeX, UISizeY),
		Position = UDim2.new(0.5, -UISizeX / 2, 0.5, -UISizeY / 2),
		BackgroundTransparency = 0.03,
		Name = "Hub"
	}), "Main")
	Make("Gradient", MainFrame, {Rotation = 45})
	MakeDrag(MainFrame, true)

	local MainCorner = Make("Corner", MainFrame)

	local Components = Create("Folder", MainFrame, {Name = "Components"})
	local DropdownHolder = Create("Folder", ScreenGui, {Name = "Dropdown"})

	local TopBar = Create("Frame", Components, {
		Size = UDim2.new(1, 0, 0, 28),
		BackgroundTransparency = 1,
		Name = "Top Bar"
	})

	local Title = InsertTheme(Create("TextLabel", TopBar, {
		Position = UDim2.new(0, 15, 0.5),
		AnchorPoint = Vector2.new(0, 0.5),
		AutomaticSize = Enum.AutomaticSize.XY,
		Text = WTitle,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextSize = 12,
		TextColor3 = Theme["Color Text"],
		BackgroundTransparency = 1,
		Font = Enum.Font.FredokaOne,
		Name = "Title"
	}, {
		InsertTheme(Create("TextLabel", {
			Size = UDim2.fromScale(0, 1),
			AutomaticSize = Enum.AutomaticSize.X,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(1, 5, 0.9),
			Text = WMiniText,
			TextColor3 = Theme["Color Dark Greem"],
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Bottom,
			TextSize = 9,
			Font = Enum.Font.Gotham,
			Name = "SubTitle"
		}), "Success")
	}), "Text")

	local MainScroll = InsertTheme(Create("ScrollingFrame", Components, {
		Size = UDim2.new(0, redzlib.Save.TabSize, 1, -TopBar.Size.Y.Offset),
		ScrollBarImageColor3 = Theme["Color Theme"],
		Position = UDim2.new(0, 0, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		ScrollBarThickness = 1.5,
		BackgroundTransparency = 1,
		ScrollBarImageTransparency = 0.2,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		BorderSizePixel = 0,
		Name = "Tab Scroll"
	}, {
		Create("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10)
		}),
		Create("UIListLayout", {
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	}), "ScrollBar")

	local Containers = Create("Frame", Components, {
		Size = UDim2.new(1, -MainScroll.Size.X.Offset, 1, -TopBar.Size.Y.Offset),
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Name = "Containers"
	})

	-- /////////// Partículas /////////// --
	local ParticleContainer = Create("Frame", Containers, {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Name = "ThemeParticles",
		ZIndex = -5,
		ClipsDescendants = true
	})

	local ParticleConfig = {
		MaxParticles = 15,
		SpawnRate = 0.2,
		ParticleSize = {Min = 7, Max = 12},
		ParticleSpeed = {Min = 12, Max = 25},
		ParticleLifetime = 5,
		FadeIn = 1.5,
		BodyAlpha = 0.88,
		GlowAlpha = 0.2
	}

	local ActiveParticles = {}
	local SpawnTimer = 0
	local ParticlesEnabled = true

	local function ClearParticles()
		for _, Particle in ipairs(ActiveParticles) do
			Particle.Frame:Destroy()
		end
		table.clear(ActiveParticles)
	end

	local function CreateParticle()
		if #ActiveParticles >= ParticleConfig.MaxParticles then return end

		local Container = ParticleContainer.AbsoluteSize / UIScale
		if Container.X < 40 or Container.Y < 40 then return end

		local Size = math.random(ParticleConfig.ParticleSize.Min, ParticleConfig.ParticleSize.Max)
		local Speed = math.random(ParticleConfig.ParticleSpeed.Min, ParticleConfig.ParticleSpeed.Max)
		local Color = Theme["Color Theme"]

		local Frame = Create("Frame", ParticleContainer, {
			Size = UDim2.fromOffset(Size, Size),
			BackgroundColor3 = Color,
			BackgroundTransparency = 1,
			BorderSizePixel = 0
		}, {
			Create("UICorner", {CornerRadius = UDim.new(0.5, 0)})
		})

		local Glow = Create("Frame", Frame, {
			Size = UDim2.new(1, 4, 1, 4),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ZIndex = -1
		}, {
			Create("UICorner", {CornerRadius = UDim.new(0.5, 0)})
		})

		table.insert(ActiveParticles, {
			Frame = Frame,
			Glow = Glow,
			X = math.random(10, math.floor(Container.X) - 10),
			Y = Container.Y + 20,
			VX = math.random(-8, 8),
			VY = -Speed,
			Age = 0,
			FloatOffset = math.random(0, 360)
		})
	end

	local function UpdateParticles(dt)
		local Container = ParticleContainer.AbsoluteSize / UIScale
		local Config = ParticleConfig

		for i = #ActiveParticles, 1, -1 do
			local P = ActiveParticles[i]
			P.Age = P.Age + dt

			if P.Age >= Config.ParticleLifetime or P.Y < -20 or P.X < -20 or P.X > Container.X + 20 then
				P.Frame:Destroy()
				table.remove(ActiveParticles, i)
			else
				local Float = math.sin((P.Age * 1.2 + P.FloatOffset) * 0.6) * 8
				P.X = P.X + (P.VX + Float) * dt
				P.Y = P.Y + P.VY * dt
				P.Frame.Position = UDim2.fromOffset(P.X, P.Y)

				-- fade-in no começo, fade-out no último quarto da vida
				local Life = P.Age / Config.ParticleLifetime
				local Fade = 0
				if P.Age < Config.FadeIn then
					Fade = 1 - (P.Age / Config.FadeIn)
				elseif Life > 0.75 then
					Fade = (Life - 0.75) / 0.25
				end

				P.Frame.BackgroundTransparency = Config.BodyAlpha + (1 - Config.BodyAlpha) * Fade
				P.Glow.BackgroundTransparency = Config.GlowAlpha + (1 - Config.GlowAlpha) * Fade
			end
		end
	end

	local ParticleConnection
	local function StartParticles()
		if ParticleConnection then return end
		ParticleConnection = RunService.Heartbeat:Connect(function(dt)
			if not ParticlesEnabled or not MainFrame.Visible or Minimized then return end

			UpdateParticles(dt)
			SpawnTimer = SpawnTimer + dt
			if SpawnTimer >= ParticleConfig.SpawnRate then
				SpawnTimer = 0
				CreateParticle()
			end
		end)
	end
	StartParticles()

	Track(Connection.ThemeChanged:Connect(function(NewTheme)
		local NewColor = redzlib.Themes[NewTheme]["Color Theme"]
		for _, P in ipairs(ActiveParticles) do
			CreateTween({P.Frame, "BackgroundColor3", NewColor, 0.5})
			CreateTween({P.Glow, "BackgroundColor3", NewColor, 0.5})
		end
	end))

	-- /////////// Redimensionar /////////// --
	local ControlSize1 = MakeDrag(Create("ImageButton", MainFrame, {
		Size = UDim2.new(0, 35, 0, 35),
		Position = MainFrame.Size,
		Active = true,
		AnchorPoint = Vector2.new(0.8, 0.8),
		BackgroundTransparency = 1,
		Name = "Control Hub Size"
	}))

	local ControlSize2 = MakeDrag(Create("ImageButton", MainFrame, {
		Size = UDim2.new(0, 20, 1, -30),
		Position = UDim2.new(0, MainScroll.Size.X.Offset, 1, 0),
		AnchorPoint = Vector2.new(0.5, 1),
		Active = true,
		BackgroundTransparency = 1,
		Name = "Control Tab Size"
	}))

	local function ControlSize()
		local Pos1, Pos2 = ControlSize1.Position, ControlSize2.Position
		ControlSize1.Position = UDim2.fromOffset(math.clamp(Pos1.X.Offset, 430, 1000), math.clamp(Pos1.Y.Offset, 200, 500))
		ControlSize2.Position = UDim2.new(0, math.clamp(Pos2.X.Offset, 135, 250), 1, 0)

		MainScroll.Size = UDim2.new(0, ControlSize2.Position.X.Offset, 1, -TopBar.Size.Y.Offset)
		Containers.Size = UDim2.new(1, -MainScroll.Size.X.Offset, 1, -TopBar.Size.Y.Offset)
		MainFrame.Size = ControlSize1.Position
	end

	ControlSize1:GetPropertyChangedSignal("Position"):Connect(ControlSize)
	ControlSize2:GetPropertyChangedSignal("Position"):Connect(ControlSize)

	ConnectSave(ControlSize1, function()
		if not Minimized then
			redzlib.Save.UISize = {MainFrame.Size.X.Offset, MainFrame.Size.Y.Offset}
			SaveJson(SaveFileName, redzlib.Save)
		end
	end)

	ConnectSave(ControlSize2, function()
		redzlib.Save.TabSize = MainScroll.Size.X.Offset
		SaveJson(SaveFileName, redzlib.Save)
	end)

	-- /////////// Botões do topo /////////// --
	local ButtonsFolder = Create("Folder", TopBar, {Name = "Buttons"})

	local CloseButton = Create("ImageButton", {
		Size = UDim2.new(0, 14, 0, 14),
		Position = UDim2.new(1, -10, 0.5),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://10747384394",
		AutoButtonColor = false,
		Name = "Close"
	})

	local MinimizeButton = SetProps(CloseButton:Clone(), {
		Position = UDim2.new(1, -35, 0.5),
		Image = "rbxassetid://10734896206",
		Name = "Minimize"
	})

	SetChildren(ButtonsFolder, {CloseButton, MinimizeButton})

	-- /////////// Métodos da janela /////////// --
	function Window:Destroy()
		for _, Conn in ipairs(Cleanups) do
			pcall(function() Conn:Disconnect() end)
		end
		table.clear(Cleanups)

		if ParticleConnection then
			ParticleConnection:Disconnect()
			ParticleConnection = nil
		end

		-- abas inativas ficam sem Parent e não morreriam junto com a ScreenGui
		for _, Cont in ipairs(ContainerList) do
			Cont:Destroy()
		end
		table.clear(ContainerList)
		table.clear(redzlib.Tabs)

		if ScreenGui then ScreenGui:Destroy() end
	end

	-- se outra execução da lib remover esta ScreenGui, solta as conexões também
	ScreenGui.Destroying:Connect(function()
		if ParticleConnection then
			ParticleConnection:Disconnect()
			ParticleConnection = nil
		end
		for _, Conn in ipairs(Cleanups) do
			pcall(function() Conn:Disconnect() end)
		end
		table.clear(Cleanups)
	end)

	function Window:CloseBtn()
		Window:Dialog({
			Title = "Close",
			Text = Configs.CloseText or ("Deseja realmente fechar o " .. tostring(WTitle) .. "? Ele contém recursos essenciais e fechar agora pode interromper funções importantes, causar falhas ou perder suas configurações. Cuidado antes de prosseguir!"),
			Options = {
				{"Confirm", function() Window:Destroy() end},
				{"Cancel"}
			}
		})
	end

	function Window:MinimizeBtn()
		if WaitClick then return end
		WaitClick = true

		if Minimized then
			MinimizeButton.Image = "rbxassetid://10734896206"
			CreateTween({MainFrame, "Size", SaveSize, 0.25, true})
			ControlSize1.Visible = true
			ControlSize2.Visible = true
			Minimized = false
		else
			MinimizeButton.Image = "rbxassetid://10734924532"
			SaveSize = MainFrame.Size
			ControlSize1.Visible = false
			ControlSize2.Visible = false
			ClearParticles()
			Minimized = true
			CreateTween({MainFrame, "Size", UDim2.fromOffset(MainFrame.Size.X.Offset, 28), 0.25, true})
		end

		WaitClick = false
	end

	function Window:Minimize()
		MainFrame.Visible = not MainFrame.Visible
	end

	function Window:SetThemeParticles(Enabled)
		ParticlesEnabled = Enabled and true or false
		ParticleContainer.Visible = ParticlesEnabled
		if not ParticlesEnabled then
			ClearParticles()
		end
	end

	-- Tecla para mostrar/esconder a UI (ex.: Window:SetToggleKey(Enum.KeyCode.RightShift))
	local ToggleKeyConn
	function Window:SetToggleKey(KeyCode)
		if ToggleKeyConn then
			ToggleKeyConn:Disconnect()
			ToggleKeyConn = nil
		end
		if not KeyCode then return end

		ToggleKeyConn = Track(UserInputService.InputBegan:Connect(function(Input, Processed)
			if not Processed and Input.KeyCode == KeyCode then
				Window:Minimize()
			end
		end))
	end

	function Window:AddMinimizeButton(Config)
		Config = Config or {}

		local Button = MakeDrag(Create("ImageButton", ScreenGui, {
			Size = UDim2.fromOffset(60, 60),
			Position = UDim2.fromScale(0.15, 0.15),
			BackgroundTransparency = 1,
			AutoButtonColor = false
		}), true)

		local Stroke, Corner

		if Config.Corner then
			Corner = Make("Corner", Button)
			SetProps(Corner, Config.Corner)
		end

		if Config.Stroke then
			Stroke = Make("Stroke", Button)
			SetProps(Stroke, Config.Stroke)
		end

		SetProps(Button, Config.Button)

		Button.Activated:Connect(function()
			-- ignora o "clique" que acontece ao soltar depois de arrastar
			if Button:GetAttribute("redzDragged") then return end
			Window:Minimize()
		end)

		return {
			Stroke = Stroke,
			Corner = Corner,
			Button = Button
		}
	end

	function Window:Set(Val1, Val2)
		if type(Val1) == "string" and type(Val2) == "string" then
			Title.Text = Val1
			Title.SubTitle.Text = Val2
		elseif type(Val1) == "string" then
			Title.Text = Val1
		end
	end

	function Window:Dialog(DConfigs)
		if MainFrame:FindFirstChild("Dialog") then return end
		if Minimized then
			Window:MinimizeBtn()
		end

		local DTitle = DConfigs[1] or DConfigs.Title or "Dialog"
		local DText = DConfigs[2] or DConfigs.Text or "This is a Dialog"
		local DOptions = DConfigs[3] or DConfigs.Options or {}

		local Screen = InsertTheme(Create("Frame", MainFrame, {
			BackgroundTransparency = 1,
			Active = true,
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Theme["Color Stroke"],
			ZIndex = 5,
			Name = "Dialog"
		}), "Stroke")
		MainCorner:Clone().Parent = Screen

		local ButtonsHolder = Create("Frame", {
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			LayoutOrder = 3
		}, {
			Create("UIListLayout", {
				Padding = UDim.new(0, 10),
				VerticalAlignment = Enum.VerticalAlignment.Center,
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center
			})
		})

		local DialogWidth = math.clamp(MainFrame.Size.X.Offset - 40, 220, 300)
		local Frame = Create("CanvasGroup", Screen, {
			Active = true,
			Size = UDim2.new(0, DialogWidth, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			GroupTransparency = 1,
			ZIndex = 6
		}, {
			Create("UIListLayout", {
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			Create("UIPadding", {
				PaddingLeft = UDim.new(0, 15),
				PaddingRight = UDim.new(0, 15),
				PaddingTop = UDim.new(0, 12),
				PaddingBottom = UDim.new(0, 14)
			}),
			InsertTheme(Create("TextLabel", {
				Font = Enum.Font.GothamBold,
				Size = UDim2.new(1, 0, 0, 20),
				Text = DTitle,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = Theme["Color Text"],
				TextSize = 15,
				BackgroundTransparency = 1,
				LayoutOrder = 1
			}), "Text"),
			InsertTheme(Create("TextLabel", {
				Font = Enum.Font.GothamMedium,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				Text = DText,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextColor3 = Theme["Color Dark Text"],
				TextSize = 12,
				BackgroundTransparency = 1,
				TextWrapped = true,
				LayoutOrder = 2
			}), "DarkText"),
			ButtonsHolder
		})
		Make("Gradient", Frame, {Rotation = 270})
		Make("Corner", Frame)

		CreateTween({Screen, "BackgroundTransparency", 0.3, 0.15})
		CreateTween({Frame, "GroupTransparency", 0, 0.2})

		local ButtonCount, Dialog = 0, {}
		local Closing = false

		function Dialog:Close()
			if Closing then return end
			Closing = true
			CreateTween({Screen, "BackgroundTransparency", 1, 0.15})
			CreateTween({Frame, "GroupTransparency", 1, 0.15, true})
			Screen:Destroy()
		end

		function Dialog:Button(BConfigs)
			local Name = BConfigs[1] or BConfigs.Name or BConfigs.Title or ""
			local Callback = BConfigs[2] or BConfigs.Callback or function() end

			ButtonCount = ButtonCount + 1
			local Button = Make("Button", ButtonsHolder)
			Make("Corner", Button)
			SetProps(Button, {
				Text = Name,
				Font = Enum.Font.GothamBold,
				TextColor3 = Theme["Color Text"],
				TextSize = 12,
				LayoutOrder = ButtonCount
			})
			InsertTheme(Button, "Text")

			for _, Other in ipairs(ButtonsHolder:GetChildren()) do
				if Other:IsA("TextButton") then
					Other.Size = UDim2.new(1 / ButtonCount, -(((ButtonCount - 1) * 10) / ButtonCount), 0, 32)
				end
			end

			Button.Activated:Connect(function()
				Dialog:Close()
				task.spawn(Callback)
			end)
		end

		for _, Button in ipairs(DOptions) do
			Dialog:Button(Button)
		end
		return Dialog
	end

	function Window:SelectTab(TabSelect)
		if type(TabSelect) == "number" then
			local Entry = redzlib.Tabs[TabSelect]
			if Entry then Entry.func:Enable() end
		elseif type(TabSelect) == "table" then
			for _, Tab in ipairs(redzlib.Tabs) do
				if Tab.Cont == TabSelect.Cont then
					Tab.func:Enable()
				end
			end
		end
	end

	function Window:MakeTab(Paste, TConfigs)
		if type(Paste) == "table" then TConfigs = Paste end
		TConfigs = TConfigs or {}

		local TName = TConfigs[1] or TConfigs.Title or "Tab!"
		local TIcon = TConfigs[2] or TConfigs.Icon or ""

		TIcon = redzlib:GetIcon(TIcon)
		if type(TIcon) ~= "string" or not TIcon:find("rbxassetid://") or (TIcon:gsub("rbxassetid://", "")):len() < 6 then
			TIcon = false
		end

		local TabSelect = Make("Button", MainScroll, {
			Size = UDim2.new(1, 0, 0, 24),
			LayoutOrder = #ContainerList + 1
		})
		Make("Corner", TabSelect)

		local LabelTitle = InsertTheme(Create("TextLabel", TabSelect, {
			Size = UDim2.new(1, TIcon and -25 or -15, 1),
			Position = UDim2.fromOffset(TIcon and 25 or 15),
			BackgroundTransparency = 1,
			Font = Enum.Font.BuilderSansBold,
			Text = TName,
			TextColor3 = Theme["Color Text"],
			TextSize = 10,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTransparency = FirstTab and 0.3 or 0,
			TextTruncate = Enum.TextTruncate.AtEnd
		}), "Text")

		local LabelIcon = InsertTheme(Create("ImageLabel", TabSelect, {
			Position = UDim2.new(0, 8, 0.5),
			Size = UDim2.new(0, 13, 0, 13),
			AnchorPoint = Vector2.new(0, 0.5),
			Image = TIcon or "",
			BackgroundTransparency = 1,
			ImageTransparency = FirstTab and 0.3 or 0
		}), "Text")

		local Selected = InsertTheme(Create("Frame", TabSelect, {
			Size = FirstTab and UDim2.new(0, 4, 0, 4) or UDim2.new(0, 4, 0, 13),
			Position = UDim2.new(0, 1, 0.5),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Theme["Color Theme"],
			BackgroundTransparency = FirstTab and 1 or 0
		}), "Theme")
		Make("Corner", Selected, UDim.new(0.5, 0))

		local Container = InsertTheme(Create("ScrollingFrame", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 1),
			AnchorPoint = Vector2.new(0, 1),
			ScrollBarThickness = 1.5,
			BackgroundTransparency = 1,
			ScrollBarImageTransparency = 0.2,
			ScrollBarImageColor3 = Theme["Color Theme"],
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(),
			Name = ("Container %i [ %s ]"):format(#ContainerList + 1, TName)
		}, {
			Create("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10)
			}),
			Create("UIListLayout", {
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder
			})
		}), "ScrollBar")

		table.insert(ContainerList, Container)

		if not FirstTab then Container.Parent = Containers end

		local Tab = {}

		local function SelectThisTab()
			if Container.Parent then return end

			for _, Entry in ipairs(redzlib.Tabs) do
				if Entry.Win == Window and Entry.Cont ~= Container then
					Entry.func:Disable()
				end
			end

			Container.Parent = Containers
			Container.Size = UDim2.new(1, 0, 1, 150)
			CreateTween({Container, "Size", UDim2.new(1, 0, 1, 0), 0.3})
			CreateTween({LabelTitle, "TextTransparency", 0, 0.35})
			CreateTween({LabelIcon, "ImageTransparency", 0, 0.35})
			CreateTween({Selected, "Size", UDim2.new(0, 4, 0, 13), 0.35})
			CreateTween({Selected, "BackgroundTransparency", 0, 0.35})
		end
		TabSelect.Activated:Connect(SelectThisTab)

		FirstTab = true
		table.insert(redzlib.Tabs, {
			TabInfo = {Name = TName, Icon = TIcon},
			func = Tab,
			Cont = Container,
			Win = Window,
			Button = TabSelect
		})
		Tab.Cont = Container

		function Tab:Disable()
			Container.Parent = nil
			CreateTween({LabelTitle, "TextTransparency", 0.3, 0.35})
			CreateTween({LabelIcon, "ImageTransparency", 0.3, 0.35})
			CreateTween({Selected, "Size", UDim2.new(0, 4, 0, 4), 0.35})
			CreateTween({Selected, "BackgroundTransparency", 1, 0.35})
		end

		function Tab:Enable()
			SelectThisTab()
		end

		function Tab:Visible(Bool)
			Funcs:ToggleVisible(TabSelect, Bool)

			-- se escondeu a aba aberta, abre a primeira aba visível
			if not TabSelect.Visible and Container.Parent then
				Tab:Disable()
				for _, Entry in ipairs(redzlib.Tabs) do
					if Entry.Win == Window and Entry.Cont ~= Container and Entry.Button.Visible then
						Entry.func:Enable()
						break
					end
				end
			end
		end

		function Tab:Destroy()
			for Index, Entry in ipairs(redzlib.Tabs) do
				if Entry.Cont == Container then
					table.remove(redzlib.Tabs, Index)
					break
				end
			end
			local ListIndex = table.find(ContainerList, Container)
			if ListIndex then table.remove(ContainerList, ListIndex) end

			TabSelect:Destroy()
			Container:Destroy()
		end

		-- Section com ícone opcional à esquerda do título:
		--   Tab:AddSection("Farm")
		--   Tab:AddSection({"Farm", "sword"})                         -- ícone da lib
		--   Tab:AddSection({"Farm", Icon = "rbxassetid://123456789"})   -- qualquer asset
		--   Tab:AddSection({"Farm", Icon = "https://site.com/a.png", IconColor = Color3.fromRGB(255, 80, 80)})
		--   Tab:AddSection("Farm", 123456789)                          -- ícone como 2º argumento
		-- Depois de criada:  Section:SetIcon(novo [, cor])  |  Section:SetIcon() remove
		--                    Section:SetIconColor(Color3)   |  Section:GetIcon()
		function Tab:AddSection(SConfigs, SIcon)
			local SectionName, IconInput, IconColor
			if type(SConfigs) == "table" then
				SectionName = SConfigs[1] or SConfigs.Name or SConfigs.Title or SConfigs.Section
				IconInput = SConfigs[2] or SConfigs.Icon
				IconColor = SConfigs.IconColor
			else
				SectionName = SConfigs
			end
			if SIcon ~= nil then IconInput = SIcon end

			local SectionFrame = Create("Frame", Container, {
				Size = UDim2.new(1, 0, 0, 20),
				BackgroundTransparency = 1,
				Name = "Option"
			})

			-- o título já começa em X=30, então o ícone ocupa o vão à esquerda (alinhado com o texto dos botões)
			local SectionIcon = Create("ImageLabel", SectionFrame, {
				Name = "SectionIcon",
				Size = UDim2.new(0, 14, 0, 14),
				Position = UDim2.new(0, 10, 0.5, 0),
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundTransparency = 1,
				ScaleType = Enum.ScaleType.Fit,
				Image = "",
				Visible = false
			})

			local SectionLabel = InsertTheme(Create("TextLabel", SectionFrame, {
				Font = Enum.Font.BuilderSansExtraBold,
				Text = tostring(SectionName or ""),
				TextColor3 = Theme["Color Dark Purple"],
				Size = UDim2.new(1, -25, 1, 0),
				Position = UDim2.new(0, 30),
				BackgroundTransparency = 1,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left
			}), "Accent")

			local Section = {}
			table.insert(redzlib.Options, {type = "Section", Name = SectionName, func = Section})

			-- cada chamada invalida as anteriores (um download lento não sobrescreve um ícone mais novo)
			local IconToken = 0
			local function ApplyIcon(Input)
				IconToken = IconToken + 1
				local Token = IconToken
				ResolveImage(Input, function(Image)
					if Token ~= IconToken or not SectionIcon.Parent then return end
					SectionIcon.Image = Image
					SectionIcon.Visible = Image ~= ""
				end)
			end

			function Section:SetIconColor(Color)
				SectionIcon.ImageColor3 = typeof(Color) == "Color3" and Color or Color3.new(1, 1, 1)
			end
			function Section:SetIcon(NewIcon, NewColor)
				if NewColor ~= nil then Section:SetIconColor(NewColor) end
				ApplyIcon(NewIcon)
			end
			function Section:GetIcon()
				return SectionIcon.Image
			end

			Section:SetIconColor(IconColor)
			ApplyIcon(IconInput)

			function Section:Visible(Bool)
				Funcs:ToggleVisible(SectionFrame, Bool)
			end
			function Section:Destroy()
				SectionFrame:Destroy()
			end
			function Section:Set(New)
				if New then
					SectionLabel.Text = GetStr(New)
				end
			end
			return Section
		end

		function Tab:AddParagraph(PConfigs)
			local PName = PConfigs[1] or PConfigs.Title or "Paragraph"
			local PDesc = PConfigs[2] or PConfigs.Text or ""

			local Frame, LabelFunc = ButtonFrame(Container, PName, PDesc, UDim2.new(1, -20))

			local Paragraph = {}
			function Paragraph:Visible(...) Funcs:ToggleVisible(Frame, ...) end
			function Paragraph:Destroy() Frame:Destroy() end
			function Paragraph:SetTitle(Val)
				LabelFunc:SetTitle(GetStr(Val))
			end
			function Paragraph:SetDesc(Val)
				LabelFunc:SetDesc(GetStr(Val))
			end
			function Paragraph:Set(Val1, Val2)
				if Val1 and Val2 then
					LabelFunc:SetTitle(GetStr(Val1))
					LabelFunc:SetDesc(GetStr(Val2))
				elseif Val1 then
					LabelFunc:SetDesc(GetStr(Val1))
				end
			end
			return Paragraph
		end

		function Tab:AddButton(BConfigs)
			local BName = BConfigs[1] or BConfigs.Name or BConfigs.Title or "Button!"
			local BDescription = BConfigs.Desc or BConfigs.Description or ""
			local Callback = Funcs:GetCallback(BConfigs, 2)

			local FButton, LabelFunc = ButtonFrame(Container, BName, BDescription, UDim2.new(1, -20))

			Create("ImageLabel", FButton, {
				Size = UDim2.new(0, 14, 0, 14),
				Position = UDim2.new(1, -10, 0.5),
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://10734934585"
			})

			FButton.Activated:Connect(function()
				Funcs:FireCallback(Callback)
			end)

			local Button = {}
			function Button:Visible(...) Funcs:ToggleVisible(FButton, ...) end
			function Button:Destroy() FButton:Destroy() end
			function Button:Callback(...) Funcs:InsertCallback(Callback, ...) end
			function Button:Set(Val1, Val2)
				if type(Val1) == "string" and type(Val2) == "string" then
					LabelFunc:SetTitle(Val1)
					LabelFunc:SetDesc(Val2)
				elseif type(Val1) == "string" then
					LabelFunc:SetTitle(Val1)
				elseif type(Val1) == "function" then
					Funcs:InsertCallback(Callback, Val1)
				end
			end
			return Button
		end

		function Tab:AddToggle(TConfigs2)
			local TogName = TConfigs2[1] or TConfigs2.Name or TConfigs2.Title or "Toggle"
			local TDesc = TConfigs2.Desc or TConfigs2.Description or ""
			local Callback = Funcs:GetCallback(TConfigs2, 3)
			local Flag = TConfigs2[4] or TConfigs2.Flag or false
			local Default = TConfigs2[2] or TConfigs2.Default or false
			if CheckFlag(Flag) then Default = GetFlag(Flag) end
			Default = Default and true or false

			local Button, LabelFunc = ButtonFrame(Container, TogName, TDesc, UDim2.new(1, -38))

			local ToggleHolder = InsertTheme(Create("Frame", Button, {
				Size = UDim2.new(0, 35, 0, 18),
				Position = UDim2.new(1, -10, 0.5),
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = Theme["Color Stroke"]
			}), "Stroke")
			Make("Corner", ToggleHolder, UDim.new(0.5, 0))

			local Track = Create("Frame", ToggleHolder, {
				BackgroundTransparency = 1,
				Size = UDim2.new(0.8, 0, 0.8, 0),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5)
			})

			local Knob = InsertTheme(Create("Frame", Track, {
				Size = UDim2.new(0, 12, 0, 12),
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Theme["Color Theme"]
			}), "Theme")
			Make("Corner", Knob, UDim.new(0.5, 0))

			local function Render(Val, Animate)
				local Pos = Val and UDim2.new(1, -12, 0.5, 0) or UDim2.new(0, 0, 0.5, 0)
				local Alpha = Val and 0 or 0.8
				if Animate then
					CreateTween({Knob, "Position", Pos, 0.25})
					CreateTween({Knob, "BackgroundTransparency", Alpha, 0.25})
				else
					Knob.Position, Knob.BackgroundTransparency = Pos, Alpha
				end
			end
			Render(Default, false)

			local function SetToggle(Val)
				Default = Val and true or false
				SetFlag(Flag, Default)
				Funcs:FireCallback(Callback, Default)
				Render(Default, true)
			end

			-- dispara os callbacks uma vez com o valor inicial (comportamento original)
			task.spawn(function()
				SetFlag(Flag, Default)
				Funcs:FireCallback(Callback, Default)
			end)

			Button.Activated:Connect(function()
				SetToggle(not Default)
			end)

			local Toggle = {}
			function Toggle:Visible(...) Funcs:ToggleVisible(Button, ...) end
			function Toggle:Destroy() Button:Destroy() end
			function Toggle:Get() return Default end
			function Toggle:Callback(Func)
				local Added = Funcs:InsertCallback(Callback, Func)
				if Added then task.spawn(Added, Default) end
			end
			function Toggle:Set(Val1, Val2)
				if type(Val1) == "string" and type(Val2) == "string" then
					LabelFunc:SetTitle(Val1)
					LabelFunc:SetDesc(Val2)
				elseif type(Val1) == "string" then
					LabelFunc:SetTitle(Val1)
				elseif type(Val1) == "boolean" then
					SetToggle(Val1)
				elseif type(Val1) == "function" then
					Funcs:InsertCallback(Callback, Val1)
				end
			end
			return Toggle
		end

		function Tab:AddCheckbox(CConfigs)
			local CName = CConfigs[1] or CConfigs.Name or CConfigs.Title or "Checkbox"
			local CDesc = CConfigs.Desc or CConfigs.Description or ""
			local Callback = Funcs:GetCallback(CConfigs, 3)
			local Flag = CConfigs[4] or CConfigs.Flag or false
			local Default = CConfigs[2] or CConfigs.Default or false
			if CheckFlag(Flag) then Default = GetFlag(Flag) end
			Default = Default and true or false

			local Button, LabelFunc = ButtonFrame(Container, CName, CDesc, UDim2.new(1, -38))

			local Box = InsertTheme(Create("Frame", Button, {
				Size = UDim2.new(0, 18, 0, 18),
				Position = UDim2.new(1, -10, 0.5),
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = Theme["Color Stroke"]
			}), "Stroke")
			Make("Corner", Box, UDim.new(0, 4))

			local Fill = InsertTheme(Create("Frame", Box, {
				Size = UDim2.new(0, 0, 0, 0),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Theme["Color Theme"],
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = true
			}), "Theme")
			Make("Corner", Fill, UDim.new(0, 4))

			-- ícone de "check" da lib; se a lista de ícones não carregou, desenha o ✓ com dois traços
			local CheckImage = redzlib:GetIcon("check")
			if type(CheckImage) == "string" and CheckImage:find("rbxassetid://") then
				Create("ImageLabel", Fill, {
					Size = UDim2.new(0, 12, 0, 12),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = CheckImage
				})
			else
				-- Mark tem tamanho fixo (18x18, igual à caixa) e é cortado pelo Fill enquanto ele está encolhido.
				-- Medidas em escala (/18) porque UDim.Offset não aceita meio pixel.
				local Mark = Create("Frame", Fill, {
					Size = UDim2.new(0, 18, 0, 18),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1
				})

				local function Bar(CenterX, CenterY, Length, Rotation)
					local Part = Create("Frame", Mark, {
						Size = UDim2.new(Length / 18, 0, 2 / 18, 0),
						Position = UDim2.new(CenterX / 18, 0, CenterY / 18, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Rotation = Rotation,
						BackgroundColor3 = Color3.new(1, 1, 1),
						BorderSizePixel = 0
					})
					Make("Corner", Part, UDim.new(1, 0))
				end
				Bar(6, 10.5, 6.24, 45)    -- haste curta  (4.5,9) -> (7.5,12)
				Bar(10.5, 9, 10.49, -45)  -- haste longa  (7.5,12) -> (13.5,6)
			end

			local function Render(Val, Animate)
				local Size = Val and UDim2.new(1, 0, 1, 0) or UDim2.new(0, 0, 0, 0)
				local Alpha = Val and 0 or 1
				if Animate then
					CreateTween({Fill, "Size", Size, 0.2})
					CreateTween({Fill, "BackgroundTransparency", Alpha, 0.2})
				else
					Fill.Size, Fill.BackgroundTransparency = Size, Alpha
				end
			end
			Render(Default, false)

			local function SetChecked(Val)
				Default = Val and true or false
				SetFlag(Flag, Default)
				Funcs:FireCallback(Callback, Default)
				Render(Default, true)
			end

			-- dispara os callbacks uma vez com o valor inicial
			task.spawn(function()
				SetFlag(Flag, Default)
				Funcs:FireCallback(Callback, Default)
			end)

			Button.Activated:Connect(function()
				SetChecked(not Default)
			end)

			local Checkbox = {}
			function Checkbox:Visible(...) Funcs:ToggleVisible(Button, ...) end
			function Checkbox:Destroy() Button:Destroy() end
			function Checkbox:Get() return Default end
			function Checkbox:Callback(Func)
				local Added = Funcs:InsertCallback(Callback, Func)
				if Added then task.spawn(Added, Default) end
			end
			function Checkbox:Set(Val1, Val2)
				if type(Val1) == "string" and type(Val2) == "string" then
					LabelFunc:SetTitle(Val1)
					LabelFunc:SetDesc(Val2)
				elseif type(Val1) == "string" then
					LabelFunc:SetTitle(Val1)
				elseif type(Val1) == "boolean" then
					SetChecked(Val1)
				elseif type(Val1) == "function" then
					Funcs:InsertCallback(Callback, Val1)
				end
			end
			return Checkbox
		end

		function Tab:AddDropdown(DConfigs)
			local DName = DConfigs[1] or DConfigs.Name or DConfigs.Title or "Dropdown"
			local DDesc = DConfigs.Desc or DConfigs.Description or ""
			local DOptions = DConfigs[2] or DConfigs.Options or {}
			local OpDefault = DConfigs[3] or DConfigs.Default or {}
			local Flag = DConfigs[5] or DConfigs.Flag or false
			local MultiSelect = DConfigs.MultiSelect or false
			local Callback = Funcs:GetCallback(DConfigs, 4)

			local DropWidth = 152
			local ArrowClosed, ArrowOpen = "rbxassetid://10709791523", "rbxassetid://10709790948"

			local Button, LabelFunc = ButtonFrame(Container, DName, DDesc, UDim2.new(1, -180))

			local SelectedFrame = InsertTheme(Create("Frame", Button, {
				Size = UDim2.new(0, 150, 0, 18),
				Position = UDim2.new(1, -10, 0.5),
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = Theme["Color Stroke"]
			}), "Stroke")
			Make("Corner", SelectedFrame, UDim.new(0, 4))

			local ActiveLabel = InsertTheme(Create("TextLabel", SelectedFrame, {
				Size = UDim2.new(1, -12, 1, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				TextSize = 10,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = Theme["Color Text"],
				Text = "..."
			}), "Text")

			local Arrow = Create("ImageLabel", SelectedFrame, {
				Size = UDim2.new(0, 15, 0, 15),
				Position = UDim2.new(0, -5, 0.5),
				AnchorPoint = Vector2.new(1, 0.5),
				Image = ArrowClosed,
				BackgroundTransparency = 1
			})

			-- fundo que captura cliques fora do dropdown (grande o bastante para qualquer escala)
			local NoClickFrame = Create("TextButton", DropdownHolder, {
				Name = "AntiClick",
				Size = UDim2.new(3, 0, 3, 0),
				Position = UDim2.new(-1, 0, -1, 0),
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Visible = false,
				Text = "",
				ZIndex = 50
			})

			local DropFrame = Create("Frame", DropdownHolder, {
				Size = UDim2.fromOffset(DropWidth, 0),
				BackgroundTransparency = 0.1,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				Name = "DropdownFrame",
				ClipsDescendants = true,
				Active = true,
				Visible = false,
				ZIndex = 51
			})
			Make("Corner", DropFrame)
			Make("Stroke", DropFrame)
			Make("Gradient", DropFrame, {Rotation = 60})

			local ScrollFrame = InsertTheme(Create("ScrollingFrame", DropFrame, {
				ScrollBarImageColor3 = Theme["Color Theme"],
				Size = UDim2.new(1, 0, 1, 0),
				ScrollBarThickness = 1.5,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				ScrollingDirection = Enum.ScrollingDirection.Y,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				Active = true
			}, {
				Create("UIPadding", {
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8),
					PaddingTop = UDim.new(0, 5),
					PaddingBottom = UDim.new(0, 5)
				}),
				Create("UIListLayout", {
					Padding = UDim.new(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder
				})
			}), "ScrollBar")

			local Options, Order = {}, {}
			local OrderCounter = 0
			local Selected
			local ScrollSize = 10
			local Open = false

			-- posição: abaixo do campo, ou acima se não couber na tela
			local function CalculatePos()
				local Pos = SelectedFrame.AbsolutePosition / UIScale
				local Size = SelectedFrame.AbsoluteSize / UIScale
				local Screen = ScreenGui.AbsoluteSize / UIScale

				local X = math.clamp(Pos.X, 4, math.max(Screen.X - DropWidth - 4, 4))
				local GoUp = (Pos.Y + Size.Y + ScrollSize + 8 > Screen.Y) and (Pos.Y - ScrollSize - 8 >= 0)

				DropFrame.AnchorPoint = Vector2.new(0, GoUp and 1 or 0)
				DropFrame.Position = UDim2.fromOffset(X, GoUp and (Pos.Y - 4) or (Pos.Y + Size.Y + 4))
			end

			local function SetOpen(State)
				if Open == State then return end
				Open = State

				if State then
					CalculatePos()
					NoClickFrame.Visible = true
					DropFrame.Visible = true
					Arrow.Image = ArrowOpen
					CreateTween({Arrow, "ImageColor3", Theme["Color Theme"], 0.2})
					CreateTween({DropFrame, "Size", UDim2.fromOffset(DropWidth, ScrollSize), 0.2})
				else
					Arrow.Image = ArrowClosed
					CreateTween({Arrow, "ImageColor3", Color3.fromRGB(255, 255, 255), 0.2})
					CreateTween({DropFrame, "Size", UDim2.fromOffset(DropWidth, 0), 0.2})
					task.delay(0.2, function()
						if not Open then
							NoClickFrame.Visible = false
							DropFrame.Visible = false
						end
					end)
				end
			end

			local function CalculateSize()
				ScrollSize = math.clamp(#Order, 0, 10) * 25 + 10
				if Open then
					CalculatePos()
					CreateTween({DropFrame, "Size", UDim2.fromOffset(DropWidth, ScrollSize), 0.2})
				end
			end

			local AddNewOptions, AddOption, RemoveOption, SelectOption, UpdateSelected, CallbackSelected do
				local Default = type(OpDefault) ~= "table" and {OpDefault} or OpDefault

				if MultiSelect then
					Selected = {}
					local Source = CheckFlag(Flag) and GetFlag(Flag) or Default
					if type(Source) == "table" then
						for Index, Value in pairs(Source) do
							if type(Index) == "string" then
								Selected[Index] = Value and true or false
							else
								Selected[tostring(Value)] = true
							end
						end
					end
				else
					Selected = CheckFlag(Flag) and GetFlag(Flag) or Default[1]
				end

				CallbackSelected = function()
					SetFlag(Flag, MultiSelect and Selected or tostring(Selected))
					Funcs:FireCallback(Callback, Selected)
				end

				local function UpdateLabel()
					if MultiSelect then
						local List = {}
						for _, Name in ipairs(Order) do
							if Selected[Name] then
								table.insert(List, Name)
							end
						end
						ActiveLabel.Text = #List > 0 and table.concat(List, ", ") or "..."
					else
						ActiveLabel.Text = tostring(Selected or "...")
					end
				end

				UpdateSelected = function()
					for _, Opt in pairs(Options) do
						local Active, Nodes
						Nodes = Opt.nodes
						if MultiSelect then
							Active = Opt.Stats
						else
							Active = Opt.Value == Selected
						end

						local Off = MultiSelect and 0.8 or 1
						CreateTween({Nodes[2], "BackgroundTransparency", Active and 0 or Off, 0.35})
						CreateTween({Nodes[2], "Size", Active and UDim2.fromOffset(4, MultiSelect and 12 or 14) or UDim2.fromOffset(4, 4), 0.35})
						CreateTween({Nodes[3], "TextTransparency", Active and 0 or 0.4, 0.35})
					end
					UpdateLabel()
				end

				SelectOption = function(Opt)
					if MultiSelect then
						Opt.Stats = not Opt.Stats
						Selected[Opt.Name] = Opt.Stats
					else
						Selected = Opt.Value
					end
					CallbackSelected()
					UpdateSelected()
				end

				AddOption = function(Index, Value)
					local Name = tostring(type(Index) == "string" and Index or Value)
					if Options[Name] then return end

					OrderCounter = OrderCounter + 1
					local Opt = {Index = Index, Value = Value, Name = Name, Stats = false}
					Options[Name] = Opt
					table.insert(Order, Name)

					if MultiSelect then
						Opt.Stats = Selected[Name] == true
						Selected[Name] = Opt.Stats
					end

					local OptButton = Make("Button", ScrollFrame, {
						Name = "Option",
						Size = UDim2.new(1, 0, 0, 21),
						LayoutOrder = OrderCounter
					})
					Make("Corner", OptButton, UDim.new(0, 4))

					local IsSelected = InsertTheme(Create("Frame", OptButton, {
						Position = UDim2.new(0, 1, 0.5),
						Size = UDim2.new(0, 4, 0, 4),
						BackgroundColor3 = Theme["Color Theme"],
						BackgroundTransparency = 1,
						AnchorPoint = Vector2.new(0, 0.5)
					}), "Theme")
					Make("Corner", IsSelected, UDim.new(0.5, 0))

					local OptionName = InsertTheme(Create("TextLabel", OptButton, {
						Size = UDim2.new(1, 0, 1),
						Position = UDim2.new(0, 10),
						Text = Name,
						TextColor3 = Theme["Color Text"],
						Font = Enum.Font.FredokaOne,
						TextXAlignment = Enum.TextXAlignment.Left,
						BackgroundTransparency = 1,
						TextTransparency = 0.4
					}), "Text")

					OptButton.Activated:Connect(function()
						SelectOption(Opt)
					end)

					Opt.nodes = {OptButton, IsSelected, OptionName}
				end

				RemoveOption = function(Name)
					local Opt = Options[Name]
					if not Opt then return end

					if MultiSelect then
						Selected[Name] = nil
					elseif Selected == Opt.Value then
						Selected = nil
					end

					Opt.nodes[1]:Destroy()
					Options[Name] = nil

					local OrderIndex = table.find(Order, Name)
					if OrderIndex then table.remove(Order, OrderIndex) end
				end

				AddNewOptions = function(List, Clear)
					if Clear then
						for _, Name in ipairs(table.clone(Order)) do
							RemoveOption(Name)
						end
					end
					for Index, Value in pairs(List) do
						AddOption(Index, Value)
					end

					CalculateSize()
					CallbackSelected()
					UpdateSelected()
				end

				for Index, Value in pairs(DOptions) do
					AddOption(Index, Value)
				end

				-- descarta padrões que não existem nas opções
				if MultiSelect then
					for Name in pairs(Selected) do
						if not Options[Name] then Selected[Name] = nil end
					end
				end

				CalculateSize()
				CallbackSelected()
				UpdateSelected()
			end

			Button.Activated:Connect(function()
				SetOpen(not Open)
			end)
			NoClickFrame.Activated:Connect(function()
				SetOpen(false)
			end)
			MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
				SetOpen(false)
			end)
			SelectedFrame:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
				if Open then CalculatePos() end
			end)

			local Dropdown = {}
			function Dropdown:Visible(...) Funcs:ToggleVisible(Button, ...) end
			function Dropdown:Destroy()
				Button:Destroy()
				NoClickFrame:Destroy()
				DropFrame:Destroy()
			end
			function Dropdown:Get() return Selected end
			function Dropdown:Callback(Func)
				local Added = Funcs:InsertCallback(Callback, Func)
				if Added then task.spawn(Added, Selected) end
			end

			function Dropdown:Add(...)
				local NewOptions = {...}
				if type(NewOptions[1]) == "table" then
					NewOptions = NewOptions[1]
				end
				for _, Name in ipairs(NewOptions) do
					AddOption(nil, Name)
				end
				CalculateSize()
				UpdateSelected()
			end

			-- Option: nome (string) ou posição (número)
			function Dropdown:Remove(Option)
				local Name = type(Option) == "number" and Order[Option] or tostring(Option)
				RemoveOption(Name)
				CalculateSize()
				UpdateSelected()
			end

			function Dropdown:Select(Option)
				local Name = type(Option) == "number" and Order[Option] or tostring(Option)
				local Opt = Options[Name]
				if not Opt then return end

				if MultiSelect then
					if not Opt.Stats then SelectOption(Opt) end
				else
					SelectOption(Opt)
				end
			end

			-- Set(lista, true) adiciona sem apagar as opções atuais; Set(lista) substitui
			function Dropdown:Set(Val1, Keep)
				if type(Val1) == "table" then
					AddNewOptions(Val1, not Keep)
				elseif type(Val1) == "function" then
					Funcs:InsertCallback(Callback, Val1)
				end
			end
			return Dropdown
		end

		function Tab:AddSlider(SConfigs)
			local SName = SConfigs[1] or SConfigs.Name or SConfigs.Title or "Slider!"
			local SDesc = SConfigs.Desc or SConfigs.Description or ""
			local Min = SConfigs[2] or SConfigs.MinValue or SConfigs.Min or 10
			local Max = SConfigs[3] or SConfigs.MaxValue or SConfigs.Max or 100
			local Increase = SConfigs[4] or SConfigs.Increase or 1
			local Callback = Funcs:GetCallback(SConfigs, 6)
			local Flag = SConfigs[7] or SConfigs.Flag or false
			local Default = SConfigs[5] or SConfigs.Default or 25
			if CheckFlag(Flag) then Default = GetFlag(Flag) end

			if Max <= Min then Max = Min + 1 end
			if Increase <= 0 then Increase = 1 end
			Default = tonumber(Default) or Min

			local Button, LabelFunc = ButtonFrame(Container, SName, SDesc, UDim2.new(1, -180))

			local SliderHolder = Create("TextButton", Button, {
				Size = UDim2.new(0.45, 0, 1),
				Position = UDim2.new(1),
				AnchorPoint = Vector2.new(1, 0),
				AutoButtonColor = false,
				Text = "",
				BackgroundTransparency = 1
			})

			local SliderBar = InsertTheme(Create("Frame", SliderHolder, {
				BackgroundColor3 = Theme["Color Stroke"],
				Size = UDim2.new(1, -20, 0, 6),
				Position = UDim2.new(0.5, 0, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5)
			}), "Stroke")
			Make("Corner", SliderBar)

			local Indicator = InsertTheme(Create("Frame", SliderBar, {
				BackgroundColor3 = Theme["Color Theme"],
				Size = UDim2.fromScale(0.3, 1),
				BorderSizePixel = 0
			}), "Theme")
			Make("Corner", Indicator)

			local SliderIcon = Create("Frame", SliderBar, {
				Size = UDim2.new(0, 6, 0, 12),
				BackgroundColor3 = Color3.fromRGB(220, 220, 220),
				Position = UDim2.fromScale(0.3, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 0.2
			})
			Make("Corner", SliderIcon)

			local LabelVal = InsertTheme(Create("TextLabel", SliderHolder, {
				Size = UDim2.new(0, 14, 0, 14),
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(0, 0, 0.5),
				BackgroundTransparency = 1,
				TextColor3 = Theme["Color Text"],
				Font = Enum.Font.FredokaOne,
				TextSize = 12,
				Text = ""
			}), "Text")

			local PopScale = Create("UIScale", LabelVal)

			local Value = Min

			local function Snap(V)
				V = math.clamp(V, Min, Max)
				V = Min + math.floor((V - Min) / Increase + 0.5) * Increase
				V = math.clamp(V, Min, Max)
				return math.floor(V * 10000 + 0.5) / 10000
			end

			local function Render(V, Pop)
				local Alpha = (V - Min) / (Max - Min)
				SliderIcon.Position = UDim2.fromScale(Alpha, 0.5)
				Indicator.Size = UDim2.new(Alpha, 0, 1, 0)

				local Text = tostring(V)
				if LabelVal.Text ~= Text then
					LabelVal.Text = Text
					if Pop then
						PopScale.Scale = 1.25
						LabelVal.Rotation = math.random(-1, 1) * 5
						CreateTween({PopScale, "Scale", 1, 0.15})
						CreateTween({LabelVal, "Rotation", 0, 0.15})
					end
				end
			end

			local function SetValue(NewValue, Force)
				NewValue = Snap(NewValue)
				if NewValue == Value and not Force then return end

				Value = NewValue
				Render(Value, not Force)
				Funcs:FireCallback(Callback, Value)
			end

			local function FromX(X)
				local Alpha = math.clamp((X - SliderBar.AbsolutePosition.X) / math.max(SliderBar.AbsoluteSize.X, 1), 0, 1)
				SetValue(Min + Alpha * (Max - Min))
			end

			local Dragging = false
			SliderHolder.InputBegan:Connect(function(Input)
				if not IsPointer(Input) or Dragging then return end

				Dragging = true
				Container.ScrollingEnabled = false
				CreateTween({SliderIcon, "BackgroundTransparency", 0, 0.3})
				FromX(Input.Position.X)

				local MoveConn, EndConn
				MoveConn = UserInputService.InputChanged:Connect(function(Moved)
					if IsMove(Moved) then
						FromX(Moved.Position.X)
					end
				end)
				EndConn = Input.Changed:Connect(function()
					if Input.UserInputState == Enum.UserInputState.End then
						MoveConn:Disconnect()
						EndConn:Disconnect()
						Dragging = false
						Container.ScrollingEnabled = true
						CreateTween({SliderIcon, "BackgroundTransparency", 0.2, 0.3})
						SetFlag(Flag, Value)
					end
				end)
			end)

			Value = Snap(Default)
			Render(Value, false)
			SetFlag(Flag, Value)
			Funcs:FireCallback(Callback, Value)

			local Slider = {}
			function Slider:Set(NewVal1, NewVal2)
				if NewVal1 and NewVal2 then
					LabelFunc:SetTitle(NewVal1)
					LabelFunc:SetDesc(NewVal2)
				elseif type(NewVal1) == "string" then
					LabelFunc:SetTitle(NewVal1)
				elseif type(NewVal1) == "function" then
					Funcs:InsertCallback(Callback, NewVal1)
				elseif type(NewVal1) == "number" then
					SetValue(NewVal1)
					SetFlag(Flag, Value)
				end
			end
			function Slider:Get() return Value end
			function Slider:Callback(Func)
				local Added = Funcs:InsertCallback(Callback, Func)
				if Added then task.spawn(Added, Value) end
			end
			function Slider:Visible(...) Funcs:ToggleVisible(Button, ...) end
			function Slider:Destroy() Button:Destroy() end
			return Slider
		end

		function Tab:AddTextBox(TBConfigs)
			local TBName = TBConfigs[1] or TBConfigs.Name or TBConfigs.Title or "Text Box"
			local TBDesc = TBConfigs.Desc or TBConfigs.Description or ""
			local TDefault = TBConfigs[2] or TBConfigs.Default or ""
			local TPlaceholderText = TBConfigs[5] or TBConfigs.PlaceholderText or "Input"
			local TClearText = TBConfigs[3] or TBConfigs.ClearText or false
			local Callback = Funcs:GetCallback(TBConfigs, 4)
			local Flag = TBConfigs.Flag or false

			if CheckFlag(Flag) then TDefault = GetFlag(Flag) end
			if type(TDefault) ~= "string" or TDefault:gsub(" ", ""):len() < 1 then
				TDefault = false
			end

			local Button, LabelFunc = ButtonFrame(Container, TBName, TBDesc, UDim2.new(1, -180))

			local SelectedFrame = InsertTheme(Create("Frame", Button, {
				Size = UDim2.new(0, 150, 0, 18),
				Position = UDim2.new(1, -10, 0.5),
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = Theme["Color Stroke"]
			}), "Stroke")
			Make("Corner", SelectedFrame, UDim.new(0, 4))

			local TextBoxInput = InsertTheme(Create("TextBox", SelectedFrame, {
				Size = UDim2.new(0.85, 0, 0.85, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				TextScaled = true,
				TextColor3 = Theme["Color Text"],
				ClearTextOnFocus = TClearText,
				PlaceholderText = TPlaceholderText,
				Text = TDefault or ""
			}), "Text")

			local Pencil = Create("ImageLabel", SelectedFrame, {
				Size = UDim2.new(0, 12, 0, 12),
				Position = UDim2.new(0, -5, 0.5),
				AnchorPoint = Vector2.new(1, 0.5),
				Image = "rbxassetid://15637081879",
				BackgroundTransparency = 1
			})

			local TextBox = {OnChanging = false}

			local function Input()
				local Text = TextBoxInput.Text
				if Text:gsub(" ", ""):len() > 0 then
					if TextBox.OnChanging then Text = TextBox.OnChanging(Text) or Text end
					TextBoxInput.Text = Text
					SetFlag(Flag, Text)
					Funcs:FireCallback(Callback, Text)
				end
			end

			TextBoxInput.FocusLost:Connect(function()
				Input()
				CreateTween({Pencil, "ImageColor3", Color3.fromRGB(255, 255, 255), 0.2})
			end)
			TextBoxInput.Focused:Connect(function()
				CreateTween({Pencil, "ImageColor3", Theme["Color Theme"], 0.2})
			end)
			Input()

			function TextBox:Visible(...) Funcs:ToggleVisible(Button, ...) end
			function TextBox:Destroy() Button:Destroy() end
			function TextBox:Get() return TextBoxInput.Text end
			function TextBox:Set(Val1, Val2)
				if type(Val1) == "string" and type(Val2) == "string" then
					LabelFunc:SetTitle(Val1)
					LabelFunc:SetDesc(Val2)
				elseif type(Val1) == "string" then
					TextBoxInput.Text = Val1
					Input()
				elseif type(Val1) == "function" then
					Funcs:InsertCallback(Callback, Val1)
				end
			end
			return TextBox
		end

		function Tab:AddDiscordInvite(DIConfigs)
			local DITitle = DIConfigs[1] or DIConfigs.Name or DIConfigs.Title or "Discord"
			local Desc = DIConfigs.Desc or DIConfigs.Description or ""
			local Logo = DIConfigs[2] or DIConfigs.Logo or ""
			local Invite = DIConfigs[3] or DIConfigs.Invite or ""

			local InviteHolder = Create("Frame", Container, {
				Size = UDim2.new(1, 0, 0, 80),
				Name = "Option",
				BackgroundTransparency = 1
			})

			Create("TextLabel", InviteHolder, {
				Size = UDim2.new(1, 0, 0, 15),
				Position = UDim2.new(0, 5),
				TextColor3 = Color3.fromRGB(40, 150, 255),
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				TextSize = 10,
				Text = Invite
			})

			local FrameHolder = InsertTheme(Create("Frame", InviteHolder, {
				Size = UDim2.new(1, 0, 0, 65),
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1),
				BackgroundColor3 = Theme["Color Hub 2"]
			}), "Frame")
			Make("Corner", FrameHolder)

			local ImageLabel = Create("ImageLabel", FrameHolder, {
				Size = UDim2.new(0, 30, 0, 30),
				Position = UDim2.new(0, 7, 0, 7),
				Image = Logo,
				BackgroundTransparency = 1
			})
			Make("Corner", ImageLabel, UDim.new(0, 4))
			Make("Stroke", ImageLabel)

			InsertTheme(Create("TextLabel", FrameHolder, {
				Size = UDim2.new(1, -52, 0, 15),
				Position = UDim2.new(0, 44, 0, 7),
				Font = Enum.Font.GothamBold,
				TextColor3 = Theme["Color Text"],
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				TextSize = 10,
				Text = DITitle
			}), "Text")

			InsertTheme(Create("TextLabel", FrameHolder, {
				Size = UDim2.new(1, -52, 0, 0),
				Position = UDim2.new(0, 44, 0, 22),
				TextWrapped = true,
				AutomaticSize = Enum.AutomaticSize.Y,
				Font = Enum.Font.Gotham,
				TextColor3 = Theme["Color Dark Text"],
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				TextSize = 8,
				Text = Desc
			}), "DarkText")

			local JoinButton = Create("TextButton", FrameHolder, {
				Size = UDim2.new(1, -14, 0, 16),
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.new(0.5, 0, 1, -7),
				Text = "Join",
				Font = Enum.Font.GothamBold,
				TextSize = 12,
				TextColor3 = Color3.fromRGB(220, 220, 220),
				BackgroundColor3 = Color3.fromRGB(50, 150, 50)
			})
			Make("Corner", JoinButton, UDim.new(0, 5))

			local ClickDelay = false
			JoinButton.Activated:Connect(function()
				if ClickDelay then return end
				ClickDelay = true

				local Copied = setclipboard and pcall(setclipboard, Invite)
				SetProps(JoinButton, {
					Text = Copied and "Copied to Clipboard" or "Clipboard indisponível",
					BackgroundColor3 = Color3.fromRGB(100, 100, 100),
					TextColor3 = Color3.fromRGB(150, 150, 150)
				})
				task.wait(5)
				if not JoinButton.Parent then return end
				SetProps(JoinButton, {
					Text = "Join",
					BackgroundColor3 = Color3.fromRGB(50, 150, 50),
					TextColor3 = Color3.fromRGB(220, 220, 220)
				})
				ClickDelay = false
			end)

			local DiscordInvite = {}
			function DiscordInvite:Destroy() InviteHolder:Destroy() end
			function DiscordInvite:Visible(...) Funcs:ToggleVisible(InviteHolder, ...) end
			return DiscordInvite
		end

		return Tab
	end

	CloseButton.Activated:Connect(function() Window:CloseBtn() end)
	MinimizeButton.Activated:Connect(function() Window:MinimizeBtn() end)

	return Window
end

return redzlib
