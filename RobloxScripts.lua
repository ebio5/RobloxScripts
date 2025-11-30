-- Rayfield 読み込み
local success, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)

if not success or not Rayfield then
    Rayfield = {}
    function Rayfield:CreateWindow(data)
        local Window = {}
        function Window:CreateTab(name)
            local Tab = {}
            function Tab:CreateToggle(params) end
            return Tab
        end
        return Window
    end
end

-- GUIウィンドウ作成
local Window = Rayfield:CreateWindow({
    Name = "便利機能 HUB",
    LoadingTitle = "便利機能 HUB",
    LoadingSubtitle = "初心者おすすめ",
})

local Tab = Window:CreateTab("機能")

-- Noclipトグル
local player = game.Players.LocalPlayer
local noclipEnabled = false

Tab:CreateToggle({
    Name = "Wall Noclip",
    CurrentValue = noclipEnabled,
    Callback = function(value)
        noclipEnabled = value
    end
})

-- ノークリップ処理
spawn(function()
    while true do
        task.wait(0.03)
        local char = player.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = not noclipEnabled
                end
            end
        end
    end
end)

-- 🟢 ジャンプスケア（ブースト）設定
local normalSpeed = 16
local normalJump = 50
local boostSpeed = 50
local boostJump = 100
local boosted = false
local boostGUIButton = nil

-- Humanoid取得
local function getHumanoid()
	local character = player.Character or player.CharacterAdded:Wait()
	return character:WaitForChild("Humanoid")
end

-- ブースト用ボタン作成
local function createBoostButton()
	if boostGUIButton then return end -- 既に作成済みなら再作成しない
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "BoostGUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = player:WaitForChild("PlayerGui")

	local button = Instance.new("TextButton")
	button.Size = UDim2.new(0,200,0,50)
	button.Position = UDim2.new(0.5,-100,0.9,-25)
	button.AnchorPoint = Vector2.new(0.5,0.5)
	button.BackgroundColor3 = Color3.fromRGB(0,170,255)
	button.TextColor3 = Color3.fromRGB(255,255,255)
	button.Text = "ブーストON"
	button.Parent = screenGui

	boostGUIButton = button

	-- ボタンクリックでブースト切替
	button.MouseButton1Click:Connect(function()
		local humanoid = getHumanoid()
		if not humanoid then return end

		if not boosted then
			humanoid.WalkSpeed = boostSpeed
			humanoid.JumpPower = boostJump
			button.Text = "ブーストOFF"
			boosted = true
		else
			humanoid.WalkSpeed = normalSpeed
			humanoid.JumpPower = normalJump
			button.Text = "ブーストON"
			boosted = false
		end
	end)
end

-- ブーストボタン削除
local function removeBoostButton()
	if boostGUIButton then
		boostGUIButton.Parent:Destroy()
		boostGUIButton = nil
		-- オフ時は速度リセット
		local humanoid = getHumanoid()
		if humanoid then
			humanoid.WalkSpeed = normalSpeed
			humanoid.JumpPower = normalJump
			boosted = false
		end
	end
end

-- Rayfield内にトグル追加
Tab:CreateToggle({
	Name = "ブーストON/OFF",
	CurrentValue = false,
	Callback = function(value)
		if value then
			createBoostButton()
		else
			removeBoostButton()
		end
	end
})

-- キャラクター変更時にHumanoid更新
player.CharacterAdded:Connect(function(char)
	local humanoid = char:WaitForChild("Humanoid")
	if boosted then
		humanoid.WalkSpeed = boostSpeed
		humanoid.JumpPower = boostJump
	else
		humanoid.WalkSpeed = normalSpeed
		humanoid.JumpPower = normalJump
	end
end)
