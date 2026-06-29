-- Roblox Lua Script: Module Executor GUI
-- Executes require scripts from a GUI interface

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Function to initialize modules folder and create sample modules
local function initializeModulesFolder()
	local replicatedStorage = game:GetService("ReplicatedStorage")
	
	-- Create Modules folder if it doesn't exist
	local modulesFolder = replicatedStorage:FindFirstChild("Modules")
	if not modulesFolder then
		modulesFolder = Instance.new("Folder")
		modulesFolder.Name = "Modules"
		modulesFolder.Parent = replicatedStorage
		print("[ModuleExecutor] Created Modules folder in ReplicatedStorage")
	end
	
	-- Create sample ModuleScripts if folder is empty
	if #modulesFolder:GetChildren() == 0 then
		-- Sample Module 1
		local sampleModule1 = Instance.new("ModuleScript")
		sampleModule1.Name = "MathUtilities"
		sampleModule1.Source = [[return {
	add = function(a, b) return a + b end,
	subtract = function(a, b) return a - b end,
	multiply = function(a, b) return a * b end,
	divide = function(a, b) return a / b end,
}]]
		sampleModule1.Parent = modulesFolder
		print("[ModuleExecutor] Created MathUtilities module")
		
		-- Sample Module 2
		local sampleModule2 = Instance.new("ModuleScript")
		sampleModule2.Name = "StringUtilities"
		sampleModule2.Source = [[return {
	capitalize = function(str) return str:sub(1, 1):upper() .. str:sub(2) end,
	reverse = function(str) return string.reverse(str) end,
	repeat_str = function(str, times) return string.rep(str, times) end,
}]]
		sampleModule2.Parent = modulesFolder
		print("[ModuleExecutor] Created StringUtilities module")
		
		-- Sample Module 3 - External require
		local sampleModule3 = Instance.new("ModuleScript")
		sampleModule3.Name = "MorphExecutor"
		sampleModule3.Source = [[return function()
	local success, result = pcall(function()
		return require(75834950186546).MorphMonster("xndbfrnx", "guilt")
	end)
	
	if success then
		print("[MorphExecutor] Successfully executed MorphMonster")
		return result
	else
		print("[MorphExecutor] Error:", result)
		error(result)
	end
end]]
		sampleModule3.Parent = modulesFolder
		print("[ModuleExecutor] Created MorphExecutor module")
	end
	
	return modulesFolder
end

-- Initialize modules folder
local modulesFolder = initializeModulesFolder()

-- Create the main GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ModuleExecutorGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Create the main frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 400, 0, 500)
mainFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
mainFrame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- Add corner radius
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

-- Create title label
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(1, 0, 0, 50)
titleLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
titleLabel.BorderSizePixel = 0
titleLabel.Text = "Module Executor"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 24
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = mainFrame

-- Create title corner
local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = titleLabel

-- Create output text box
local outputLabel = Instance.new("TextLabel")
outputLabel.Name = "OutputLabel"
outputLabel.Size = UDim2.new(1, -20, 0, 30)
outputLabel.Position = UDim2.new(0, 10, 0, 60)
outputLabel.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
outputLabel.BorderSizePixel = 0
outputLabel.Text = "Status: Ready"
outputLabel.TextColor3 = Color3.fromRGB(100, 200, 100)
outputLabel.TextSize = 14
outputLabel.Font = Enum.Font.Gotham
outputLabel.TextXAlignment = Enum.TextXAlignment.Left
outputLabel.Parent = mainFrame

-- Create scroll frame for buttons
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Name = "ScrollFrame"
scrollFrame.Size = UDim2.new(1, -20, 1, -200)
scrollFrame.Position = UDim2.new(0, 10, 0, 100)
scrollFrame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 10
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.Parent = mainFrame

-- Create UIListLayout for auto-arranging buttons
local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 10)
listLayout.Parent = scrollFrame

-- Function to create a module button
local function createModuleButton(moduleName, moduleScript)
	local button = Instance.new("TextButton")
	button.Name = moduleName .. "Button"
	button.Size = UDim2.new(1, -20, 0, 40)
	button.BackgroundColor3 = Color3.fromRGB(70, 120, 200)
	button.BorderSizePixel = 0
	button.Text = moduleName
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.TextSize = 16
	button.Font = Enum.Font.GothamBold
	button.Parent = scrollFrame
	
	-- Add corner radius
	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	btnCorner.Parent = button
	
	-- Add mouse hover effects
	local mouseEnter = button.MouseEnter:Connect(function()
		button.BackgroundColor3 = Color3.fromRGB(100, 150, 220)
	end)
	
	local mouseLeave = button.MouseLeave:Connect(function()
		button.BackgroundColor3 = Color3.fromRGB(70, 120, 200)
	end)
	
	-- Button click handler
	button.Activated:Connect(function()
		local success, result = pcall(function()
			return require(moduleScript)
		end)
		
		if success then
			outputLabel.Text = "✓ Loaded: " .. moduleName
			outputLabel.TextColor3 = Color3.fromRGB(100, 200, 100)
			print("[ModuleExecutor] Successfully loaded: " .. moduleName)
		else
			outputLabel.Text = "✗ Error: " .. tostring(result)
			outputLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
			print("[ModuleExecutor] Failed to load " .. moduleName .. ": " .. tostring(result))
		end
	end)
	
	return button
end

-- Function to register modules
local function registerModules()
	local replicatedStorage = game:GetService("ReplicatedStorage")
	local modulesFolder = replicatedStorage:FindFirstChild("Modules")
	
	if modulesFolder then
		for _, module in pairs(modulesFolder:GetChildren()) do
			if module:IsA("ModuleScript") then
				createModuleButton(module.Name, module)
			end
		end
	end
	
	-- Update canvas size
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 20)
end

-- Function to create control buttons
local function createControlButtons()
	local controlFrame = Instance.new("Frame")
	controlFrame.Name = "ControlFrame"
	controlFrame.Size = UDim2.new(1, 0, 0, 80)
	controlFrame.Position = UDim2.new(0, 0, 1, -80)
	controlFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	controlFrame.BorderSizePixel = 0
	controlFrame.Parent = mainFrame
	
	-- Clear button
	local clearButton = Instance.new("TextButton")
	clearButton.Name = "ClearButton"
	clearButton.Size = UDim2.new(0.5, -5, 0, 30)
	clearButton.Position = UDim2.new(0, 10, 0, 10)
	clearButton.BackgroundColor3 = Color3.fromRGB(200, 100, 100)
	clearButton.BorderSizePixel = 0
	clearButton.Text = "Clear Output"
	clearButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	clearButton.TextSize = 14
	clearButton.Font = Enum.Font.GothamBold
	clearButton.Parent = controlFrame
	
	local clearCorner = Instance.new("UICorner")
	clearCorner.CornerRadius = UDim.new(0, 6)
	clearCorner.Parent = clearButton
	
	clearButton.Activated:Connect(function()
		outputLabel.Text = "Status: Ready"
		outputLabel.TextColor3 = Color3.fromRGB(100, 200, 100)
	end)
	
	-- Refresh button
	local refreshButton = Instance.new("TextButton")
	refreshButton.Name = "RefreshButton"
	refreshButton.Size = UDim2.new(0.5, -5, 0, 30)
	refreshButton.Position = UDim2.new(0.5, 5, 0, 10)
	refreshButton.BackgroundColor3 = Color3.fromRGB(100, 200, 100)
	refreshButton.BorderSizePixel = 0
	refreshButton.Text = "Refresh Modules"
	refreshButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	refreshButton.TextSize = 14
	refreshButton.Font = Enum.Font.GothamBold
	refreshButton.Parent = controlFrame
	
	local refreshCorner = Instance.new("UICorner")
	refreshCorner.CornerRadius = UDim.new(0, 6)
	refreshCorner.Parent = refreshButton
	
	refreshButton.Activated:Connect(function()
		-- Clear all existing buttons
		for _, child in pairs(scrollFrame:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		registerModules()
		outputLabel.Text = "Status: Modules refreshed"
		outputLabel.TextColor3 = Color3.fromRGB(100, 200, 100)
	end)
	
	-- Close button
	local closeButton = Instance.new("TextButton")
	closeButton.Name = "CloseButton"
	closeButton.Size = UDim2.new(1, -20, 0, 30)
	closeButton.Position = UDim2.new(0, 10, 0, 45)
	closeButton.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
	closeButton.BorderSizePixel = 0
	closeButton.Text = "Close GUI"
	closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeButton.TextSize = 14
	closeButton.Font = Enum.Font.GothamBold
	closeButton.Parent = controlFrame
	
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 6)
	closeCorner.Parent = closeButton
	
	closeButton.Activated:Connect(function()
		screenGui:Destroy()
	end)
end

-- Initialize the GUI
registerModules()
createControlButtons()

-- Add keyboard shortcut to toggle GUI (F9)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	
	if input.KeyCode == Enum.KeyCode.F9 then
		mainFrame.Visible = not mainFrame.Visible
	end
end)

print("[ModuleExecutor] GUI initialized with sample modules.")
print("[ModuleExecutor] Press F9 to toggle visibility.")
