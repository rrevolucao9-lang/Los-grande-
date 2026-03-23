--// YIED REVOLUÇÃO v3.3 (FIXED VERSION)

--// SERVICES
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

--// NIGHT VISION EFFECT
local NightEffect = Instance.new("ColorCorrectionEffect")
NightEffect.Parent = Lighting
NightEffect.Enabled = false

--// RAYFIELD
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
Name = "⚡ YIED REVOLUÇÃO",
LoadingTitle = "YIED HUB",
LoadingSubtitle = "Ultimate Combat Script",
ConfigurationSaving = {
Enabled = true,
FolderName = "YIEDHub",
FileName = "Config"
}
})

--// TABS
local Combate = Window:CreateTab("⚔ Combate")
local Visual = Window:CreateTab("👁 Visual")

--// CONFIG
_G.Yied = {
Aimbot = true,
FOVSize = 60,
AimPart = "Head",
ESP = true,
TeamCheck = true,
WallCheck = true,
KillCheck = true,
RGBMode = true,
CustomColor = Color3.fromRGB(255,0,0),
SpinBot = false
}

--// RGB SYSTEM
local RGBColor = Color3.new(1,0,0)
RunService.RenderStepped:Connect(function()
RGBColor = Color3.fromHSV(tick()%5/5,1,1)
end)

--// FOV CIRCLE
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

local FOVCircle = Instance.new("Frame")
FOVCircle.Parent = ScreenGui
FOVCircle.AnchorPoint = Vector2.new(0.5,0.5)
FOVCircle.Position = UDim2.new(0.5,0,0.5,0)
FOVCircle.BackgroundTransparency = 1

local Stroke = Instance.new("UIStroke")
Stroke.Parent = FOVCircle
Stroke.Thickness = 2

local Corner = Instance.new("UICorner")
Corner.Parent = FOVCircle
Corner.CornerRadius = UDim.new(1,0)

--// COMBAT OPTIONS
Combate:CreateToggle({Name="Aimbot",CurrentValue=_G.Yied.Aimbot,Callback=function(v)_G.Yied.Aimbot=v end})
Combate:CreateToggle({Name="Team Check",CurrentValue=_G.Yied.TeamCheck,Callback=function(v)_G.Yied.TeamCheck=v end})
Combate:CreateToggle({Name="Wall Check",CurrentValue=_G.Yied.WallCheck,Callback=function(v)_G.Yied.WallCheck=v end})
Combate:CreateToggle({Name="Kill Check",CurrentValue=_G.Yied.KillCheck,Callback=function(v)_G.Yied.KillCheck=v end})

Combate:CreateSlider({
Name="FOV Size",
Range={1,200},
Increment=1,
CurrentValue=60,
Callback=function(v)
_G.Yied.FOVSize=v
end
})

--// AIM PART SWITCH
local AimButton
AimButton = Combate:CreateButton({
Name="Aim Part: Head",
Callback=function()

if _G.Yied.AimPart=="Head" then
_G.Yied.AimPart="HumanoidRootPart"
AimButton:Set("Aim Part: Body")
else
_G.Yied.AimPart="Head"
AimButton:Set("Aim Part: Head")
end

end
})

--// VISUAL OPTIONS
Visual:CreateToggle({Name="ESP",CurrentValue=_G.Yied.ESP,Callback=function(v)_G.Yied.ESP=v end})
Visual:CreateToggle({Name="RGB Mode",CurrentValue=_G.Yied.RGBMode,Callback=function(v)_G.Yied.RGBMode=v end})

Visual:CreateColorPicker({
Name="ESP Color",
Color=_G.Yied.CustomColor,
Callback=function(v)
_G.Yied.CustomColor=v
end
})

--// ESP SYSTEM
local ESPObjects = {}

local function RemoveESP(player)
if ESPObjects[player] then
for _,v in pairs(ESPObjects[player]) do
pcall(function() v:Remove() end)
end
ESPObjects[player]=nil
end
end

local function CreateESP(player)

if player==LocalPlayer then return end
RemoveESP(player)

local line = Drawing.new("Line")
line.Thickness = 1.5

local text = Drawing.new("Text")
text.Size = 14
text.Center = true
text.Outline = true

ESPObjects[player] = {line,text}

RunService.RenderStepped:Connect(function()

if not player or not player.Parent then
RemoveESP(player)
return
end

if not _G.Yied.ESP then
line.Visible=false
text.Visible=false
return
end

local char = player.Character
if not char then return end

local hum = char:FindFirstChildOfClass("Humanoid")
local head = char:FindFirstChild("Head")
local root = char:FindFirstChild("HumanoidRootPart")

if not hum or not head or not root then
line.Visible=false
text.Visible=false
return
end

if _G.Yied.KillCheck and hum.Health<=0 then
line.Visible=false
text.Visible=false
return
end

if _G.Yied.TeamCheck and player.Team==LocalPlayer.Team then
line.Visible=false
text.Visible=false
return
end

local pos,onScreen = Camera:WorldToViewportPoint(head.Position)

if onScreen then

local color = _G.Yied.RGBMode and RGBColor or _G.Yied.CustomColor

local distance=0
if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
distance = math.floor((root.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude)
end

line.Visible=true
line.From=Vector2.new(Camera.ViewportSize.X/2,Camera.ViewportSize.Y)
line.To=Vector2.new(pos.X,pos.Y)
line.Color=color

text.Visible=true
text.Position=Vector2.new(pos.X,pos.Y-40)
text.Color=color
text.Text=player.Name.." | HP: "..math.floor(hum.Health).." | "..distance

else
line.Visible=false
text.Visible=false
end

end)

end

for _,p in pairs(Players:GetPlayers()) do
CreateESP(p)
end

Players.PlayerAdded:Connect(function(p)
task.wait(1)
CreateESP(p)
end)

Players.PlayerRemoving:Connect(function(p)
RemoveESP(p)
end)

--// AIMBOT
local function IsVisible(part)

if not _G.Yied.WallCheck then return true end

local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Blacklist
ray.FilterDescendantsInstances={LocalPlayer.Character}

local result=workspace:Raycast(
Camera.CFrame.Position,
(part.Position-Camera.CFrame.Position).Unit*500,
ray
)

return result==nil or result.Instance:IsDescendantOf(part.Parent)

end

RunService.RenderStepped:Connect(function()

FOVCircle.Visible=_G.Yied.Aimbot

local size=_G.Yied.FOVSize*2
FOVCircle.Size=UDim2.new(0,size,0,size)

if not _G.Yied.Aimbot then return end

local target=nil
local minDist=_G.Yied.FOVSize
local center=Vector2.new(Camera.ViewportSize.X/2,Camera.ViewportSize.Y/2)

for _,p in pairs(Players:GetPlayers()) do

if p~=LocalPlayer and p.Character and p.Character:FindFirstChild(_G.Yied.AimPart) then

local hum=p.Character:FindFirstChild("Humanoid")
if not hum then continue end

if _G.Yied.KillCheck and hum.Health<=0 then continue end
if _G.Yied.TeamCheck and p.Team==LocalPlayer.Team then continue end

local part=p.Character[_G.Yied.AimPart]
local pos,onScreen=Camera:WorldToViewportPoint(part.Position)

local dist=(Vector2.new(pos.X,pos.Y)-center).Magnitude

if onScreen and dist<minDist and IsVisible(part) then
target=p
minDist=dist
end

end

end

if target then
Camera.CFrame=CFrame.new(Camera.CFrame.Position,target.Character[_G.Yied.AimPart].Position)
end

end)

--// SPIN BOT
Combate:CreateToggle({
Name="Spin Bot",
CurrentValue=false,
Callback=function(v)
_G.Yied.SpinBot=v
end
})

RunService.RenderStepped:Connect(function()

if _G.Yied.SpinBot and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then

LocalPlayer.Character.HumanoidRootPart.CFrame =
LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.Angles(0,math.rad(10),0)

end

end)
