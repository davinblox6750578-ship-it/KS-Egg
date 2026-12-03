local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local lp = Players.LocalPlayer

local MIN, MAX, FMAX = 16, 3000, 1000 -- tetos não medidos: escolhidos por mim
local want, flySpeed, flyOn = nil, 100, false
local speedConn, flyConn, bv, bg

if getgenv().KSOld then pcall(getgenv().KSOld) end

local function stopFly()
	if flyConn then flyConn:Disconnect() flyConn = nil end
	if bv then bv:Destroy() bv = nil end
	if bg then bg:Destroy() bg = nil end
	local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
	if h then h.PlatformStand = false end
end

local function startFly()
	stopFly()
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local h = char and char:FindFirstChildOfClass("Humanoid")
	if not (hrp and h) then return end
	h.PlatformStand = true
	bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.one * 1e9
	bv.Velocity = Vector3.zero
	bv.Parent = hrp
	bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.one * 1e9
	bg.P = 1e5
	bg.CFrame = hrp.CFrame
	bg.Parent = hrp
	flyConn = RS.RenderStepped:Connect(function()
		local cam = workspace.CurrentCamera
		if not (cam and hrp.Parent and h.Health > 0) then return end
		local look, right = cam.CFrame.LookVector, cam.CFrame.RightVector
		local fl = Vector3.new(look.X, 0, look.Z)
		local fr = Vector3.new(right.X, 0, right.Z)
		local md = h.MoveDirection
		local f = fl.Magnitude > 0 and md:Dot(fl.Unit) or 0
		local r = fr.Magnitude > 0 and md:Dot(fr.Unit) or 0
		local dir = look * f + right * r
		if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
		bv.Velocity = dir.Magnitude > 0 and dir.Unit * flySpeed or Vector3.zero
		bg.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + look)
	end)
end

local function bind(char)
	if speedConn then speedConn:Disconnect() speedConn = nil end
	task.spawn(function()
		local h = char:WaitForChild("Humanoid", 10)
		if not h then return end
		speedConn = h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if want and h.WalkSpeed ~= want then h.WalkSpeed = want end
		end)
		if want then h.WalkSpeed = want end
		if flyOn and char:WaitForChild("HumanoidRootPart", 10) then startFly() end
	end)
end
local charConn = lp.CharacterAdded:Connect(bind)
if lp.Character then bind(lp.Character) end

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local Window = Rayfield:CreateWindow({
	Name = "KS Hub", LoadingTitle = "KS Hub", LoadingSubtitle = "KS NEXUS",
	Theme = "Default", ToggleUIKeybind = "K",
	ConfigurationSaving = { Enabled = false }, KeySystem = false,
})
local Tab = Window:CreateTab("Principal", 4483362458)

Tab:CreateSlider({
	Name = "Velocidade", Range = { MIN, MAX }, Increment = 1, Suffix = "",
	CurrentValue = MIN, Flag = "KSSpeed",
	Callback = function(v)
		want = v
		local h = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if h then h.WalkSpeed = v end
	end,
})

Tab:CreateToggle({
	Name = "Fly", CurrentValue = false, Flag = "KSFly",
	Callback = function(on)
		flyOn = on
		if on then startFly() else stopFly() end
	end,
})

Tab:CreateSlider({
	Name = "Velocidade do Fly", Range = { 10, FMAX }, Increment = 1, Suffix = "",
	CurrentValue = flySpeed, Flag = "KSFlySpeed",
	Callback = function(v) flySpeed = v end,
})

getgenv().KSOld = function()
	want, flyOn = nil, false
	stopFly()
	if speedConn then speedConn:Disconnect() end
	charConn:Disconnect()
	pcall(function() Rayfield:Destroy() end)
end
