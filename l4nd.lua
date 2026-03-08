--// Rayfield
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "L4ND DH SCRIPT",
   LoadingTitle = "Loading",
   LoadingSubtitle = "L4ND DH SCRIPT",
   ConfigurationSaving = {
      Enabled = false
   }
})

local AimTab = Window:CreateTab("Aimlock", 4483362458)

--// variables
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local Enabled = false
local Target = nil

getgenv().Prediction = 0.037
getgenv().AimPart = "UpperTorso"
getgenv().Key = "z"

--// get player from mouse
function GetPlayerFromMouse()
    local target = Mouse.Target

    if target then
        local character = target:FindFirstAncestorOfClass("Model")
        if character then
            local player = Players:GetPlayerFromCharacter(character)
            if player and player ~= LocalPlayer then
                return player
            end
        end
    end

    return nil
end

--// keybind lock
Mouse.KeyDown:Connect(function(k)

    if k == getgenv().Key then

        Enabled = not Enabled

        if Enabled then

            Target = GetPlayerFromMouse()

            if Target then
                Rayfield:Notify({
                    Title = "Aimlock",
                    Content = "Locked on "..Target.Name,
                    Duration = 3
                })
            else
                Enabled = false
                Rayfield:Notify({
                    Title = "Aimlock",
                    Content = "No player under cursor",
                    Duration = 3
                })
            end

        else
            Target = nil
        end

    end

end)

--// prediction marker
local Marker = Instance.new("Part",workspace)
Marker.Anchored = true
Marker.CanCollide = false
Marker.Transparency = 1
Marker.Size = Vector3.new(.1,.1,.1)

game:GetService("RunService").Stepped:Connect(function()

    if Enabled and Target and Target.Character and Target.Character:FindFirstChild(getgenv().AimPart) then

        local Part = Target.Character[getgenv().AimPart]

        Marker.CFrame =
            CFrame.new(
                Part.Position + (Part.Velocity * getgenv().Prediction)
            )

    end

end)

--// silent aim hook
local mt = getrawmetatable(game)
local old = mt.__namecall
setreadonly(mt,false)

mt.__namecall = newcclosure(function(...)

    local args = {...}

    if Enabled
    and getnamecallmethod() == "FireServer"
    and args[2] == "UpdateMousePos"
    and Target
    and Target.Character
    and Target.Character:FindFirstChild(getgenv().AimPart) then

        local Part = Target.Character[getgenv().AimPart]

        args[3] =
            Part.Position + (Part.Velocity * getgenv().Prediction)

        return old(unpack(args))
    end

    return old(...)

end)

--// UI controls

AimTab:CreateToggle({
   Name = "Enable Silent Aim",
   CurrentValue = false,
   Callback = function(v)
        Enabled = v
   end,
})

AimTab:CreateSlider({
   Name = "Prediction",
   Range = {0,0.2},
   Increment = 0.001,
   CurrentValue = 0.037,
   Callback = function(v)
        getgenv().Prediction = v
   end,
})

AimTab:CreateDropdown({
   Name = "Aim Part",
   Options = {"Head","UpperTorso","HumanoidRootPart"},
   CurrentOption = "UpperTorso",
   Callback = function(v)
        getgenv().AimPart = v
   end,
})
