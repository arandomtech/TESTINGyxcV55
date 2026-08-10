local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")

local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

local getupvalues = (debug and debug.getupvalues) or getupvalues
local getconns = getconnections or (debug and debug.getconnections)
local setupv = (debug and debug.setupvalue) or setupvalue

local function isOurGui(instance)
    local p = instance
    for _ = 1, 10 do
        if not p then break end
        if p.Name == "YattaCodeRedeemV55" or p.Name == "YattaxCatvapeSniper" then return true end
        p = p.Parent
    end
    return false
end

local function findAllTextBoxes(pg)
    local boxes = {}
    for _, gui in ipairs(pg:GetChildren()) do
        if gui:IsA("ScreenGui") and gui.Enabled and not isOurGui(gui) then
            for _, d in ipairs(gui:GetDescendants()) do
                if d:IsA("TextBox") and not isOurGui(d) then
                    boxes[#boxes+1] = d
                end
            end
        end
    end
    return boxes
end

local function isVisibleChain(inst)
    local current = inst
    while current do
        if current:IsA("GuiObject") then
            if not current.Visible then return false end
        end
        if current:IsA("ScreenGui") then
            if not current.Enabled then return false end
            return true
        end
        current = current.Parent
    end
    return true
end

local function findCodeButtons(pg)
    local btns = {}
    for _, gui in ipairs(pg:GetChildren()) do
        if gui:IsA("ScreenGui") and gui.Enabled and not isOurGui(gui) then
            for _, d in ipairs(gui:GetDescendants()) do
                if (d:IsA("TextButton") or d:IsA("ImageButton")) and not isOurGui(d) then
                    local n = d.Name:lower()
                    local pn = (d.Parent and d.Parent.Name or ""):lower()
                    if (n:find("code") or n:find("redeem") or pn:find("code") or pn:find("redeem")) and isVisibleChain(d) then
                        btns[#btns+1] = d
                    end
                end
            end
        end
    end
    return btns
end

local function clickButton(btn)
    if not btn then return false end
    local methods = {}
    methods[#methods+1] = function() btn.MouseButton1Click:Fire() end
    methods[#methods+1] = function() btn.Activated:Fire() end
    if typeof(firesignal) == "function" then
        methods[#methods+1] = function() firesignal(btn.MouseButton1Click) end
        methods[#methods+1] = function() firesignal(btn.Activated) end
    end
    if typeof(getconns) == "function" then
        methods[#methods+1] = function()
            local ok, cs = pcall(getconns, btn.MouseButton1Click)
            if ok and type(cs) == "table" then
                for _, c in ipairs(cs) do pcall(function() c:Fire() end) end
            end
            local ok2, cs2 = pcall(getconns, btn.Activated)
            if ok2 and type(cs2) == "table" then
                for _, c in ipairs(cs2) do pcall(function() c:Fire() end) end
            end
        end
    end
    if typeof(fireclick) == "function" then
        methods[#methods+1] = function() fireclick(btn) end
    end
    local anyOk = false
    for _, fn in ipairs(methods) do
        local ok = pcall(fn)
        anyOk = anyOk or ok
    end
    return anyOk
end

local function writeCodeToBox(box, code)
    if not box then return false end
    pcall(function() box.Text = code end)
    return box.Text == code
end

local function fireBoxFocusLost(box)
    if not box then return false end
    local anyFired = false
    if typeof(firesignal) == "function" then
        local ok = pcall(firesignal, box.FocusLost, true)
        anyFired = anyFired or ok
    end
    if typeof(getconns) == "function" then
        local ok, cs = pcall(getconns, box.FocusLost)
        if ok and type(cs) == "table" then
            for _, c in ipairs(cs) do
                local fn
                pcall(function() fn = c.Function end)
                if fn and typeof(getupvalues) == "function" and typeof(setupv) == "function" then
                    local uOk, ups = pcall(getupvalues, fn)
                    if uOk and type(ups) == "table" then
                        for i, v in pairs(ups) do
                            if type(v) == "boolean" and v == true then
                                pcall(setupv, fn, i, false)
                            end
                        end
                    end
                end
                local fOk = pcall(function()
                    if c.Enabled ~= false then c:Fire(true) end
                end)
                anyFired = anyFired or fOk
            end
        end
    end
    return anyFired
end

local function typeAndSubmitCode(code)
    if not LP then return false, "no LP" end
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if not pg then return false, "no PlayerGui" end
    local codesGui = pg:FindFirstChild("Codes")
    if codesGui then
        if codesGui:IsA("ScreenGui") then codesGui.Enabled = true end
        local codesFrame = codesGui:FindFirstChild("Codes") or codesGui
        if codesFrame then
            if codesFrame:IsA("GuiObject") then codesFrame.Visible = true end
            local cur = codesFrame
            while cur and cur ~= codesGui do
                if cur:IsA("GuiObject") then cur.Visible = true end
                cur = cur.Parent
            end
            local box = nil
            for _, d in ipairs(codesFrame:GetDescendants()) do
                if d:IsA("TextBox") and not isOurGui(d) then box = d break end
            end
            local submitBtn = nil
            for _, d in ipairs(codesFrame:GetDescendants()) do
                if (d:IsA("TextButton") or d:IsA("ImageButton")) and not isOurGui(d) then
                    local n = d.Name:lower()
                    local txt = ""
                    pcall(function() txt = d.Text:lower() end)
                    if n:find("submit") or txt:find("submit") or n:find("redeem") or txt:find("redeem") or n:find("claim") or txt:find("confirm") or n:find("enter") then
                        submitBtn = d break
                    end
                end
            end
            if not submitBtn then
                for _, d in ipairs(codesFrame:GetDescendants()) do
                    if (d:IsA("TextButton") or d:IsA("ImageButton")) and not isOurGui(d) then
                        local n = d.Name:lower()
                        if not n:find("close") and not n:find("x") and not n:find("toggle") then
                            submitBtn = d break
                        end
                    end
                end
            end
            if box then
                writeCodeToBox(box, code)
                if submitBtn then clickButton(submitBtn) end
                fireBoxFocusLost(box)
                return true, "submitted via PlayerGui.Codes.Codes"
            end
        end
    end
    local function tryOpenPanel()
        local btns = findCodeButtons(pg)
        for _, btn in ipairs(btns) do clickButton(btn) end
        return #btns > 0
    end
    tryOpenPanel()
    local box = nil
    local deadline = tick() + 1
    while tick() < deadline do
        local allBoxes = findAllTextBoxes(pg)
        for _, d in ipairs(allBoxes) do
            if isVisibleChain(d) then
                local n = d.Name:lower()
                local pn = (d.Parent and d.Parent.Name or ""):lower()
                if n:find("code") or pn:find("code") or n:find("redeem") or pn:find("redeem") or n:find("input") or pn:find("input") or n:find("textbox") or n:find("enter") then
                    box = d break
                end
            end
        end
        if not box then
            for _, d in ipairs(allBoxes) do
                if isVisibleChain(d) then box = d; break end
            end
        end
        if box then break end
        task.wait()
    end
    if not box then return false, "no codebox visible" end
    writeCodeToBox(box, code)
    local redeemBtn = nil
    local searchNames = {"submit","redeem","claim","confirm","enter","send","apply","ok","use","go","check"}
    local p = box.Parent
    for _ = 1, 8 do
        if not p then break end
        for _, d in ipairs(p:GetDescendants()) do
            if (d:IsA("TextButton") or d:IsA("ImageButton")) and not isOurGui(d) and d ~= box then
                local n = d.Name:lower()
                local txt = ""
                pcall(function() txt = d.Text:lower() end)
                for _, sn in ipairs(searchNames) do
                    if n:find(sn) or txt:find(sn) then
                        if isVisibleChain(d) then redeemBtn = d break end
                    end
                end
                if redeemBtn then break end
            end
        end
        if redeemBtn then break end
        p = p.Parent
    end
    if redeemBtn then clickButton(redeemBtn) end
    fireBoxFocusLost(box)
    return true, "fallback methods used"
end

local function resolveNotifyRemote()
    if _G.PhiNotifyRemote then return _G.PhiNotifyRemote end
    local Net = ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Net")
    local getinfo = debug and (debug.getinfo or debug.info)
    if getgc and getinfo and getconnections then
        for _, d in ipairs(Net:GetDescendants()) do
            if d:IsA("RemoteEvent") then
                local ok, cs = pcall(getconnections, d.OnClientEvent)
                if ok then
                    for _, c in ipairs(cs) do
                        local f, fn = pcall(function() return c.Function end)
                        if f and type(fn) == "function" then
                            local i, info = pcall(getinfo, fn)
                            if i and tostring(info.short_src or info.source or ""):find("NotificationController", 1, true) then
                                return d
                            end
                        end
                    end
                end
            end
        end
    end
    return nil
end

local notifyRemote = resolveNotifyRemote()

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "YattaxCatvapeSniper"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
screenGui.Parent = PlayerGui

local introFrame = Instance.new("Frame")
introFrame.Name = "IntroFrame"
introFrame.Size = UDim2.new(1, 0, 1, 0)
introFrame.Position = UDim2.new(0, 0, 0, 0)
introFrame.BackgroundColor3 = Color3.fromRGB(45, 35, 0)
introFrame.BorderSizePixel = 0
introFrame.ZIndex = 100
introFrame.Parent = screenGui

local txtYatta = Instance.new("TextLabel")
txtYatta.Size = UDim2.new(0, 300, 0, 80)
txtYatta.Position = UDim2.new(-0.4, 0, 0.4, 0)
txtYatta.BackgroundTransparency = 1
txtYatta.Text = "Yatta"
txtYatta.TextColor3 = Color3.fromRGB(255, 220, 0)
txtYatta.Font = Enum.Font.GothamBlack
txtYatta.TextSize = 65
txtYatta.ZIndex = 101
txtYatta.Parent = introFrame

local strokeYatta = Instance.new("UIStroke")
strokeYatta.Color = Color3.fromRGB(110, 85, 0)
strokeYatta.Thickness = 4
strokeYatta.Parent = txtYatta

local txtCatvape = Instance.new("TextLabel")
txtCatvape.Size = UDim2.new(0, 300, 0, 80)
txtCatvape.Position = UDim2.new(1.4, 0, 0.4, 0)
txtCatvape.BackgroundTransparency = 1
txtCatvape.Text = "Catvape"
txtCatvape.TextColor3 = Color3.fromRGB(0, 0, 0)
txtCatvape.Font = Enum.Font.GothamBlack
txtCatvape.TextSize = 65
txtCatvape.ZIndex = 101
txtCatvape.Parent = introFrame

local strokeCatvape = Instance.new("UIStroke")
strokeCatvape.Color = Color3.fromRGB(255, 255, 255)
strokeCatvape.Thickness = 4
strokeCatvape.Parent = txtCatvape

local txtSub = Instance.new("TextLabel")
txtSub.Size = UDim2.new(1, 0, 0, 40)
txtSub.Position = UDim2.new(0, 0, 0.58, 0)
txtSub.BackgroundTransparency = 1
txtSub.Text = "The best codes sniper ever."
txtSub.TextColor3 = Color3.fromRGB(255, 255, 180)
txtSub.Font = Enum.Font.GothamMedium
txtSub.TextSize = 22
txtSub.TextTransparency = 1
txtSub.ZIndex = 102
txtSub.Parent = introFrame

local bgMusic = Instance.new("Sound")
bgMusic.SoundId = "rbxassetid://1848354536"
bgMusic.PlaybackSpeed = 1.2
bgMusic.Volume = 0
bgMusic.Looped = false
bgMusic.Parent = SoundService

local hitSound = Instance.new("Sound")
hitSound.SoundId = "rbxassetid://78578056584058"
hitSound.Volume = 1
hitSound.Parent = SoundService

task.spawn(function()
    bgMusic:Play()
    TweenService:Create(bgMusic, TweenInfo.new(0.8), {Volume = 1}):Play()

    TweenService:Create(txtYatta, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0.5, -210, 0.4, 0)}):Play()
    TweenService:Create(txtCatvape, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0.5, -70, 0.4, 0)}):Play()

    task.wait(1.8)

    hitSound:Play()

    txtYatta.Visible = false
    txtCatvape.Visible = false

    local letras = {}

    local function explodirTexto(texto, posInicialX, cor, strokeCor)
        for i = 1, #texto do
            local char = texto:sub(i, i)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0, 45, 0, 80)
            lbl.Position = UDim2.new(0.5, posInicialX + ((i - 1) * 38), 0.4, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = char
            lbl.TextColor3 = cor
            lbl.Font = Enum.Font.GothamBlack
            lbl.TextSize = 65
            lbl.ZIndex = 101
            lbl.Parent = introFrame

            local strk = Instance.new("UIStroke")
            strk.Color = strokeCor
            strk.Thickness = 4
            strk.Parent = lbl

            table.insert(letras, {Label = lbl, Stroke = strk})
        end
    end

    explodirTexto("Yatta", -210, Color3.fromRGB(255, 220, 0), Color3.fromRGB(110, 85, 0))
    explodirTexto("Catvape", -70, Color3.fromRGB(0, 0, 0), Color3.fromRGB(255, 255, 255))

    local rng = Random.new()
    for _, item in ipairs(letras) do
        local lbl = item.Label
        local offX = rng:NextNumber(-380, 380)
        local offY = rng:NextNumber(-220, 220)
        local rot = rng:NextNumber(-180, 180)

        TweenService:Create(lbl, TweenInfo.new(1.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
            Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset + offX, lbl.Position.Y.Scale, lbl.Position.Y.Offset + offY),
            Rotation = rot,
            TextTransparency = 0.3
        }):Play()
    end

    task.wait(0.3)

    TweenService:Create(txtSub, TweenInfo.new(0.6), {TextTransparency = 0}):Play()

    task.wait(1.4)
    TweenService:Create(bgMusic, TweenInfo.new(1.2), {Volume = 0}):Play()
    TweenService:Create(introFrame, TweenInfo.new(1.2), {BackgroundTransparency = 1}):Play()
    TweenService:Create(txtSub, TweenInfo.new(1.2), {TextTransparency = 1}):Play()

    for _, item in ipairs(letras) do
        TweenService:Create(item.Label, TweenInfo.new(1.2), {TextTransparency = 1}):Play()
        TweenService:Create(item.Stroke, TweenInfo.new(1.2), {Transparency = 1}):Play()
    end

    task.wait(1.2)

    introFrame:Destroy()
    bgMusic:Destroy()
    hitSound:Destroy()
end)

local CORES = {
    TextoPrincipal = Color3.fromRGB(255, 255, 255),
    TextoContraste = Color3.fromRGB(45, 20, 0),
    TextoSecundario = Color3.fromRGB(255, 245, 220),
    Desativado = Color3.fromRGB(240, 60, 60),
    DesativadoHover = Color3.fromRGB(210, 40, 40),
    Ativado = Color3.fromRGB(45, 230, 110),
    AtivadoHover = Color3.fromRGB(25, 195, 90),
    Botoes = Color3.fromRGB(55, 38, 12),
    BotoesHover = Color3.fromRGB(80, 55, 20),
    IconeFundo = Color3.fromRGB(255, 210, 0),
    PremiumGlow = Color3.fromRGB(255, 255, 255),
    BotaoFarm = Color3.fromRGB(150, 40, 210),
    BotaoFarmHover = Color3.fromRGB(175, 55, 240),
    BotaoStatusInfo = Color3.fromRGB(35, 30, 60),
    BotaoStatusInfoHover = Color3.fromRGB(50, 42, 85)
}

local TWEEN_SUAVE = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_REBOTE = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_RAPIDO = TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local scanning = false

local function adicionarEfeitosBotao(botao, obterCorNormal, obterCorHover, escalaHover)
    local tamanhoOriginal = botao.Size
    botao.MouseEnter:Connect(function()
        TweenService:Create(botao, TWEEN_SUAVE, {BackgroundColor3 = obterCorHover()}):Play()
        if escalaHover then
            TweenService:Create(botao, TWEEN_SUAVE, {Size = UDim2.new(tamanhoOriginal.X.Scale, tamanhoOriginal.X.Offset + 5, tamanhoOriginal.Y.Scale, tamanhoOriginal.Y.Offset + 3)}):Play()
        end
    end)
    botao.MouseLeave:Connect(function()
        TweenService:Create(botao, TWEEN_SUAVE, {BackgroundColor3 = obterCorNormal()}):Play()
        if escalaHover then
            TweenService:Create(botao, TWEEN_SUAVE, {Size = tamanhoOriginal}):Play()
        end
    end)
    botao.MouseButton1Down:Connect(function()
        TweenService:Create(botao, TWEEN_RAPIDO, {Size = UDim2.new(tamanhoOriginal.X.Scale, tamanhoOriginal.X.Offset - 3, tamanhoOriginal.Y.Scale, tamanhoOriginal.Y.Offset - 3)}):Play()
    end)
    botao.MouseButton1Up:Connect(function()
        local tamanhoAlvo = botao.Active and UDim2.new(tamanhoOriginal.X.Scale, tamanhoOriginal.X.Offset + 5, tamanhoOriginal.Y.Scale, tamanhoOriginal.Y.Offset + 3) or tamanhoOriginal
        TweenService:Create(botao, TWEEN_RAPIDO, {Size = tamanhoAlvo}):Play()
    end)
end

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 420, 0, 380)
mainFrame.Position = UDim2.new(0.5, -210, 0.5, -190)
mainFrame.BackgroundColor3 = Color3.fromRGB(255, 230, 100)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = false
mainFrame.Visible = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local fundoGradiente = Instance.new("UIGradient")
fundoGradiente.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 215, 70)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(195, 120, 10))
})
fundoGradiente.Rotation = 45
fundoGradiente.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(0, 320, 0, 40)
titleLabel.Position = UDim2.new(0, 20, 0, 15)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Yatta x Catvape <font color='#FFFFFF'>Codes Sniper</font> <font color='#FF4500' size='12'><b>v55</b></font>"
titleLabel.RichText = true
titleLabel.TextColor3 = CORES.TextoContraste
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 20
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = mainFrame

local btnMinimize = Instance.new("TextButton")
btnMinimize.Size = UDim2.new(0, 30, 0, 30)
btnMinimize.Position = UDim2.new(1, -75, 0, 20)
btnMinimize.BackgroundColor3 = CORES.Botoes
btnMinimize.Text = "-"
btnMinimize.TextColor3 = CORES.TextoPrincipal
btnMinimize.Font = Enum.Font.GothamBold
btnMinimize.TextSize = 18
btnMinimize.TextScaled = false
btnMinimize.Parent = mainFrame

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 6)
minCorner.Parent = btnMinimize
adicionarEfeitosBotao(btnMinimize, function() return CORES.Botoes end, function() return CORES.BotoesHover end, false)

local btnClose = Instance.new("TextButton")
btnClose.Size = UDim2.new(0, 30, 0, 30)
btnClose.Position = UDim2.new(1, -40, 0, 20)
btnClose.BackgroundColor3 = CORES.Botoes
btnClose.Text = "✕"
btnClose.TextColor3 = Color3.fromRGB(255, 90, 90)
btnClose.Font = Enum.Font.GothamBold
btnClose.TextSize = 13
btnClose.Parent = mainFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = btnClose
adicionarEfeitosBotao(btnClose, function() return CORES.Botoes end, function() return Color3.fromRGB(140, 35, 35) end, false)

local scanButton = Instance.new("TextButton")
scanButton.Size = UDim2.new(0, 370, 0, 45)
scanButton.Position = UDim2.new(0, 25, 0, 70)
scanButton.BackgroundColor3 = CORES.Desativado
scanButton.Text = "Start Announc. Scan"
scanButton.TextColor3 = Color3.fromRGB(255, 255, 255)
scanButton.Font = Enum.Font.GothamBold
scanButton.TextSize = 14
scanButton.Parent = mainFrame

local scanCorner = Instance.new("UICorner")
scanCorner.CornerRadius = UDim.new(0, 8)
scanCorner.Parent = scanButton
adicionarEfeitosBotao(scanButton, function() return scanning and CORES.Ativado or CORES.Desativado end, function() return scanning and CORES.AtivadoHover or CORES.DesativadoHover end, true)

local modeButton = Instance.new("TextButton")
modeButton.Size = UDim2.new(0, 370, 0, 35)
modeButton.Position = UDim2.new(0, 25, 0, 125)
modeButton.BackgroundColor3 = CORES.Botoes
modeButton.Text = "Mode: 3 Announcements"
modeButton.TextColor3 = CORES.TextoSecundario
modeButton.Font = Enum.Font.GothamBold
modeButton.TextSize = 11
modeButton.Parent = mainFrame

local modeCorner = Instance.new("UICorner")
modeCorner.CornerRadius = UDim.new(0, 8)
modeCorner.Parent = modeButton
adicionarEfeitosBotao(modeButton, function() return CORES.Botoes end, function() return CORES.BotoesHover end, true)

local previewBox = Instance.new("TextBox")
previewBox.Size = UDim2.new(0, 275, 0, 35)
previewBox.Position = UDim2.new(0, 25, 0, 170)
previewBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
previewBox.BackgroundTransparency = 0.85
previewBox.BorderSizePixel = 0
previewBox.PlaceholderText = "Captured code..."
previewBox.PlaceholderColor3 = Color3.fromRGB(100, 80, 40)
previewBox.Text = ""
previewBox.TextColor3 = CORES.TextoContraste
previewBox.ClearTextOnFocus = false
previewBox.Font = Enum.Font.GothamBold
previewBox.TextSize = 12
previewBox.TextXAlignment = Enum.TextXAlignment.Left
previewBox.Parent = mainFrame

local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 8)
boxCorner.Parent = previewBox

local pad = Instance.new("UIPadding")
pad.PaddingLeft = UDim.new(0, 10)
pad.Parent = previewBox

local redeemButton = Instance.new("TextButton")
redeemButton.Size = UDim2.new(0, 75, 0, 35)
redeemButton.Position = UDim2.new(1, -100, 0, 170)
redeemButton.BackgroundColor3 = CORES.Ativado
redeemButton.Text = "Auto Submit"
redeemButton.TextColor3 = Color3.fromRGB(255, 255, 255)
redeemButton.Font = Enum.Font.GothamBold
redeemButton.TextSize = 12
redeemButton.Parent = mainFrame

local redeemCorner = Instance.new("UICorner")
redeemCorner.CornerRadius = UDim.new(0, 8)
redeemCorner.Parent = redeemButton
adicionarEfeitosBotao(redeemButton, function() return CORES.Ativado end, function() return CORES.AtivadoHover end, true)

local delayLabel = Instance.new("TextLabel")
delayLabel.Size = UDim2.new(0, 50, 0, 30)
delayLabel.Position = UDim2.new(0, 25, 0, 215)
delayLabel.BackgroundTransparency = 1
delayLabel.Text = "Delay:"
delayLabel.TextColor3 = CORES.TextoContraste
delayLabel.Font = Enum.Font.GothamBold
delayLabel.TextSize = 13
delayLabel.TextXAlignment = Enum.TextXAlignment.Left
delayLabel.Parent = mainFrame

local delayBox = Instance.new("TextBox")
delayBox.Size = UDim2.new(0, 60, 0, 30)
delayBox.Position = UDim2.new(0, 80, 0, 215)
delayBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
delayBox.BackgroundTransparency = 0.85
delayBox.BorderSizePixel = 0
delayBox.Text = "0.01"
delayBox.TextColor3 = CORES.TextoContraste
delayBox.Font = Enum.Font.GothamBold
delayBox.TextSize = 13
delayBox.TextXAlignment = Enum.TextXAlignment.Center
delayBox.ClearTextOnFocus = false
delayBox.Parent = mainFrame

local delayCorner = Instance.new("UICorner")
delayCorner.CornerRadius = UDim.new(0, 8)
delayCorner.Parent = delayBox

local setButton = Instance.new("TextButton")
setButton.Size = UDim2.new(0, 65, 0, 30)
setButton.Position = UDim2.new(0, 150, 0, 215)
setButton.BackgroundColor3 = CORES.Botoes
setButton.Text = "SET"
setButton.TextColor3 = CORES.TextoPrincipal
setButton.Font = Enum.Font.GothamBold
setButton.TextSize = 11
setButton.Parent = mainFrame

local setCorner = Instance.new("UICorner")
setCorner.CornerRadius = UDim.new(0, 8)
setCorner.Parent = setButton
adicionarEfeitosBotao(setButton, function() return CORES.Botoes end, function() return CORES.BotoesHover end, true)

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 12, 0, 12)
statusDot.Position = UDim2.new(1, -35, 0, 305)
statusDot.BackgroundColor3 = Color3.fromRGB(220, 40, 50)
statusDot.BorderSizePixel = 0
statusDot.Parent = mainFrame

local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = statusDot

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0, 200, 0, 20)
statusLabel.Position = UDim2.new(0, 25, 0, 305)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: STOPPED"
statusLabel.TextColor3 = CORES.TextoContraste
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 12
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = mainFrame

local btnLoadPetsFarm = Instance.new("TextButton")
btnLoadPetsFarm.Size = UDim2.new(0, 370, 0, 35)
btnLoadPetsFarm.Position = UDim2.new(0, 25, 0, 260)
btnLoadPetsFarm.BackgroundColor3 = CORES.BotaoFarm
btnLoadPetsFarm.Text = "🐾 Load Pet's Farm"
btnLoadPetsFarm.TextColor3 = Color3.fromRGB(255, 255, 255)
btnLoadPetsFarm.Font = Enum.Font.GothamBold
btnLoadPetsFarm.TextSize = 13
btnLoadPetsFarm.Parent = mainFrame

local farmCorner = Instance.new("UICorner")
farmCorner.CornerRadius = UDim.new(0, 8)
farmCorner.Parent = btnLoadPetsFarm
adicionarEfeitosBotao(btnLoadPetsFarm, function() return CORES.BotaoFarm end, function() return CORES.BotaoFarmHover end, true)

btnLoadPetsFarm.MouseButton1Click:Connect(function()
    pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/arandomtech/YattaHubAutoFarmPets/main/script.lua"))()
    end)
end)

local miniIcon = Instance.new("TextButton")
miniIcon.Size = UDim2.new(0, 65, 0, 65)
miniIcon.Position = UDim2.new(0, 20, 0.5, -32)
miniIcon.BackgroundColor3 = CORES.IconeFundo
miniIcon.Text = "YxC onTop!"
miniIcon.Font = Enum.Font.GothamBold
miniIcon.TextColor3 = CORES.TextoContraste
miniIcon.TextSize = 11
miniIcon.TextScaled = false
miniIcon.TextWrapped = true
miniIcon.BackgroundTransparency = 1
miniIcon.TextTransparency = 1
miniIcon.Visible = false
miniIcon.Parent = screenGui

local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(1, 0)
iconCorner.Parent = miniIcon
adicionarEfeitosBotao(miniIcon, function() return CORES.IconeFundo end, function() return Color3.fromRGB(235, 195, 0) end, true)

local function HabilitarArrastoManual(frame)
    local arrastando = false
    local focoInput, posInicial, posFrameInicial
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            arrastando = true
            posInicial = input.Position
            posFrameInicial = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    arrastando = false
                end
            end)
        end
    end)
    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            focoInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == focoInput and arrastando then
            local variacao = input.Position - posInicial
            TweenService:Create(frame, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Position = UDim2.new(posFrameInicial.X.Scale, posFrameInicial.X.Offset + variacao.X, posFrameInicial.Y.Scale, posFrameInicial.Y.Offset + variacao.Y)
            }):Play()
        end
    end)
end

HabilitarArrastoManual(mainFrame)
HabilitarArrastoManual(miniIcon)

local controleArrasteIcone = false
miniIcon.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        controleArrasteIcone = false
    end
end)
miniIcon.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        controleArrasteIcone = true
    end
end)

miniIcon.MouseButton1Click:Connect(function()
    if not controleArrasteIcone then
        TweenService:Create(miniIcon, TWEEN_SUAVE, {BackgroundTransparency = 1, TextTransparency = 1}):Play()
        task.wait(0.1)
        miniIcon.Visible = false
        mainFrame.Visible = true
        mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        TweenService:Create(mainFrame, TWEEN_REBOTE, {Size = UDim2.new(0, 420, 0, 380), Position = UDim2.new(0.5, -210, 0.5, -190)}):Play()
    end
end)

btnMinimize.MouseButton1Click:Connect(function()
    TweenService:Create(mainFrame, TWEEN_SUAVE, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
    task.wait(0.12)
    mainFrame.Visible = false
    miniIcon.Visible = true
    TweenService:Create(miniIcon, TWEEN_REBOTE, {BackgroundTransparency = 0, TextTransparency = 0}):Play()
end)

local confirmFrame = Instance.new("Frame")
confirmFrame.Size = UDim2.new(0, 0, 0, 0)
confirmFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
confirmFrame.BackgroundColor3 = Color3.fromRGB(255, 230, 100)
confirmFrame.Visible = false
confirmFrame.ClipsDescendants = false
confirmFrame.Parent = screenGui

local confCorner = Instance.new("UICorner")
confCorner.CornerRadius = UDim.new(0, 12)
confCorner.Parent = confirmFrame

local confTitle = Instance.new("TextLabel")
confTitle.Size = UDim2.new(1, -40, 0, 30)
confTitle.Position = UDim2.new(0, 20, 0, 20)
confTitle.BackgroundTransparency = 1
confTitle.Text = "Is this a goodbye...?"
confTitle.TextColor3 = Color3.fromRGB(180, 20, 20)
confTitle.Font = Enum.Font.GothamBold
confTitle.TextSize = 18
confTitle.Parent = confirmFrame

local confText = Instance.new("TextLabel")
confText.Size = UDim2.new(1, -40, 0, 110)
confText.Position = UDim2.new(0, 20, 0, 55)
confText.BackgroundTransparency = 1
confText.Text = "Are you sure you want to close the Codes Sniper? :("
confText.TextColor3 = CORES.TextoContraste
confText.Font = Enum.Font.GothamSemibold
confText.TextSize = 12
confText.TextWrapped = true
confText.TextYAlignment = Enum.TextYAlignment.Top
confText.Parent = confirmFrame

local bFrame = Instance.new("Frame")
bFrame.Size = UDim2.new(1, -20, 0, 40)
bFrame.Position = UDim2.new(0, 10, 1, -55)
bFrame.BackgroundTransparency = 1
bFrame.Parent = confirmFrame

local confLayout = Instance.new("UIListLayout")
confLayout.FillDirection = Enum.FillDirection.Horizontal
confLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
confLayout.Padding = UDim.new(0, 8)
confLayout.Parent = bFrame

local function criarOpcaoDialogo(texto, cor)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 105, 1, 0)
    btn.BackgroundColor3 = cor
    btn.Text = texto
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = bFrame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn
    adicionarEfeitosBotao(btn, function() return cor end, function() return cor:Lerp(Color3.fromRGB(255,255,255), 0.12) end, true)
    return btn
end

local btnConfMinimize = criarOpcaoDialogo("Minimize", CORES.Botoes)
local btnConfAccidental = criarOpcaoDialogo("Cancel", CORES.Ativado)
local btnConfImSure = criarOpcaoDialogo("Im Sure", CORES.Desativado)

btnClose.MouseButton1Click:Connect(function()
    TweenService:Create(mainFrame, TWEEN_SUAVE, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
    task.wait(0.12)
    mainFrame.Visible = false
    confirmFrame.Visible = true
    confirmFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    TweenService:Create(confirmFrame, TWEEN_REBOTE, {Size = UDim2.new(0, 360, 0, 220), Position = UDim2.new(0.5, -180, 0.5, -110)}):Play()
end)

btnConfAccidental.MouseButton1Click:Connect(function()
    TweenService:Create(confirmFrame, TWEEN_SUAVE, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
    task.wait(0.12)
    confirmFrame.Visible = false
    mainFrame.Visible = true
    mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    TweenService:Create(mainFrame, TWEEN_REBOTE, {Size = UDim2.new(0, 420, 0, 380), Position = UDim2.new(0.5, -210, 0.5, -190)}):Play()
end)

btnConfMinimize.MouseButton1Click:Connect(function()
    TweenService:Create(confirmFrame, TWEEN_SUAVE, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
    task.wait(0.12)
    confirmFrame.Visible = false
    miniIcon.Visible = true
    TweenService:Create(miniIcon, TWEEN_REBOTE, {BackgroundTransparency = 0, TextTransparency = 0}):Play()
end)

btnConfImSure.MouseButton1Click:Connect(function()
    TweenService:Create(confirmFrame, TWEEN_SUAVE, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
    task.wait(0.15)
    pcall(function() screenGui:Destroy() end)
end)

local buffer = {}
local mode = 3
local delay = 0.01

local function updateDelay()
    local val = tonumber(delayBox.Text)
    if val and val >= 0.0001 and val <= 1 then
        delay = val
    else
        delayBox.Text = tostring(delay)
    end
end

delayBox.FocusLost:Connect(function(enter)
    if enter then updateDelay() end
end)

delayBox:GetPropertyChangedSignal("Text"):Connect(function()
    local val = tonumber(delayBox.Text)
    if val and val >= 0.0001 and val <= 1 then
        delay = val
    end
end)

setButton.MouseButton1Click:Connect(updateDelay)

local function isValidCode(msg)
    return msg:match("^[A-Za-z0-9]+$") ~= nil
end

local function updatePreview()
    if #buffer == 0 then
        previewBox.Text = ""
        return
    end
    local count = math.min(#buffer, mode)
    local combined = table.concat(buffer, "", 1, count)
    previewBox.Text = combined
end

local function processBuffer()
    if not scanning then return end
    while #buffer >= mode do
        local combined = table.concat(buffer, "", 1, mode)
        buffer = {}
        updatePreview()
        typeAndSubmitCode(combined)
        if delay < 0.03 then
            task.wait()
        else
            task.wait(delay)
        end
    end
    updatePreview()
end

local function onAnnouncement(txt)
    if not scanning or not txt or txt == "" then return end
    local msg = txt:match("^%s*(.-)%s*$")
    if msg and #msg > 0 and isValidCode(msg) then
        table.insert(buffer, msg)
        updatePreview()
        if #buffer >= mode then
            task.spawn(processBuffer)
        end
    end
end

local function toggleScan()
    scanning = not scanning
    if scanning then
        scanButton.Text = "Scanning Announcements..."
        scanButton.BackgroundColor3 = CORES.Ativado
        statusDot.BackgroundColor3 = Color3.fromRGB(50, 200, 80)
        statusLabel.Text = "Status: SCANNING"
        statusLabel.TextColor3 = CORES.Ativado
        buffer = {}
        updatePreview()
    else
        scanButton.Text = "Start Announc. Scan"
        scanButton.BackgroundColor3 = CORES.Desativado
        statusDot.BackgroundColor3 = Color3.fromRGB(220, 40, 50)
        statusLabel.Text = "Status: STOPPED"
        statusLabel.TextColor3 = CORES.TextoContraste
        buffer = {}
        updatePreview()
    end
end

scanButton.MouseButton1Click:Connect(toggleScan)

modeButton.MouseButton1Click:Connect(function()
    mode = (mode % 4) + 1
    modeButton.Text = "Mode: " .. mode .. " Announcements" .. (mode > 1 and "S" or "")
    updatePreview()
    if scanning and #buffer >= mode then
        task.spawn(processBuffer)
    end
end)

local function manualRedeem()
    local code = previewBox.Text
    if code and code ~= "" then
        typeAndSubmitCode(code)
        buffer = {}
        updatePreview()
    end
end

redeemButton.MouseButton1Click:Connect(manualRedeem)
previewBox.FocusLost:Connect(function(enter)
    if enter then manualRedeem() end
end)

if notifyRemote then
    notifyRemote.OnClientEvent:Connect(function(txt, ...)
        onAnnouncement(txt)
    end)
end

TweenService:Create(mainFrame, TWEEN_REBOTE, {Size = UDim2.new(0, 420, 0, 380), Position = UDim2.new(0.5, -210, 0.5, -190)}):Play()
    safeCall(function()
        for _, gui in ipairs(pg:GetChildren()) do
            if gui:IsA("ScreenGui") and gui.Enabled and not isOurGui(gui) then
                for _, d in ipairs(gui:GetDescendants()) do
                    if (d:IsA("TextButton") or d:IsA("ImageButton")) and not isOurGui(d) then
                        local n = d.Name:lower()
                        local pn = (d.Parent and d.Parent.Name or ""):lower()
                        if (n:find("code") or n:find("redeem") or pn:find("code") or pn:find("redeem")) and isVisibleChain(d) then 
                            table.insert(btns, d)
                        end
                    end
                end
            end
        end
    end)
    return btns
end

local function clickButton(btn)
    if not btn then return false end
    local executed = false

    if typeof(firesignal) == "function" then
        safeCall(function()
            firesignal(btn.MouseButton1Click)
            firesignal(btn.Activated)
            executed = true
        end)
    end

    if not executed and typeof(getconns) == "function" then
        safeCall(function()
            local cs = getconns(btn.MouseButton1Click)
            if type(cs) == "table" then
                for _, c in ipairs(cs) do
                    if c.Function then safeCall(c.Function) elseif c.Fire then safeCall(c.Fire, c) end
                end
                executed = true
            end
        end)
    end

    safeCall(function()
        if btn.MouseButton1Click then btn.MouseButton1Click:Fire() end
        if btn.Activated then btn.Activated:Fire() end
    end)

    return true
end

local function writeCodeToBox(box, code)
    if not box then return false end
    safeCall(function()
        box.Text = tostring(code)
    end)
    return box.Text == tostring(code)
end

local function fireBoxFocusLost(box)
    if not box then return false end
    local fired = false

    if typeof(firesignal) == "function" then
        fired = safeCall(firesignal, box.FocusLost, true)
    end

    if typeof(getconns) == "function" then
        safeCall(function()
            local cs = getconns(box.FocusLost)
            if type(cs) == "table" then
                for _, c in ipairs(cs) do
                    local fn
                    safeCall(function() fn = c.Function end)
                    if fn and typeof(getupvalues) == "function" and typeof(setupv) == "function" then
                        local uOk, ups = safeCall(getupvalues, fn)
                        if uOk and type(ups) == "table" then
                            for i, v in pairs(ups) do
                                if type(v) == "boolean" and v == true then
                                    safeCall(setupv, fn, i, false)
                                end
                            end
                        end
                    end
                    if c.Enabled ~= false then
                        if c.Function then safeCall(c.Function, true) elseif c.Fire then safeCall(c.Fire, c, true) end
                    end
                end
                fired = true
            end
        end)
    end

    safeCall(function() box:ReleaseFocus(true) end)
    return fired
end

local function typeAndSubmitCode(code)
    if not LP then return false, "no LP" end
    local pg = LP:FindFirstChildOfClass("PlayerGui") or PlayerGui
    if not pg then return false, "no PlayerGui" end

    local submitted = false
    safeCall(function()
        local codesGui = pg:FindFirstChild("Codes")
        if codesGui then
            if codesGui:IsA("ScreenGui") then codesGui.Enabled = true end
            local codesFrame = codesGui:FindFirstChild("Codes") or codesGui
            if codesFrame then
                if codesFrame:IsA("GuiObject") then codesFrame.Visible = true end
                local cur = codesFrame
                while cur and cur ~= codesGui do
                    if cur:IsA("GuiObject") then cur.Visible = true end
                    cur = cur.Parent
                end
                
                local box = nil
                for _, d in ipairs(codesFrame:GetDescendants()) do
                    if d:IsA("TextBox") and not isOurGui(d) then box = d; break end
                end
                
                local submitBtn = nil
                for _, d in ipairs(codesFrame:GetDescendants()) do
                    if (d:IsA("TextButton") or d:IsA("ImageButton")) and not isOurGui(d) then
                        local n = d.Name:lower()
                        local txt = ""
                        safeCall(function() txt = d.Text:lower() end)
                        if n:find("submit") or txt:find("submit") or n:find("redeem") or txt:find("redeem") or n:find("claim") or txt:find("confirm") or n:find("enter") then
                            submitBtn = d
                            break
                        end
                    end
                end
                
                if box then
                    writeCodeToBox(box, code)
                    if submitBtn then clickButton(submitBtn) end
                    fireBoxFocusLost(box)
                    submitted = true
                end
            end
        end
    end)

    if submitted then return true, "submitted via PlayerGui.Codes" end

    local box = nil
    local deadline = tick() + 0.5
    while tick() < deadline do
        local allBoxes = findAllTextBoxes(pg)
        for _, d in ipairs(allBoxes) do
            if isVisibleChain(d) then
                local n = d.Name:lower()
                local pn = (d.Parent and d.Parent.Name or ""):lower()
                if n:find("code") or pn:find("code") or n:find("redeem") or pn:find("redeem") or n:find("input") or pn:find("input") or n:find("enter") then
                    box = d
                    break
                end
            end
        end
        if box then break end
        task.wait()
    end

    if not box then return false, "no codebox visible" end

    writeCodeToBox(box, code)
    local redeemBtn = nil
    local searchNames = {"submit","redeem","claim","confirm","enter","send","apply","ok","use","go","check"}
    local p = box.Parent
    for _ = 1, 8 do
        if not p then break end
        for _, d in ipairs(p:GetDescendants()) do
            if (d:IsA("TextButton") or d:IsA("ImageButton")) and not isOurGui(d) and d ~= box then
                local n = d.Name:lower()
                local txt = ""
                safeCall(function() txt = d.Text:lower() end)
                for _, sn in ipairs(searchNames) do
                    if (n:find(sn) or txt:find(sn)) and isVisibleChain(d) then
                        redeemBtn = d
                        break
                    end
                end
                if redeemBtn then break end
            end
        end
        if redeemBtn then break end
        p = p.Parent
    end

    if redeemBtn then clickButton(redeemBtn) end
    fireBoxFocusLost(box)
    return true, "fallback methods used"
end

local function resolveNotifyRemote()
    if _G.PhiNotifyRemote then return _G.PhiNotifyRemote end
    local net = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Net")
    if not net then return nil end
    
    local getinfo = debug and (debug.getinfo or debug.info)
    if getgc and getinfo and typeof(getconns) == "function" then
        for _, d in ipairs(net:GetDescendants()) do
            if d:IsA("RemoteEvent") then
                local ok, cs = safeCall(getconns, d.OnClientEvent)
                if ok and type(cs) == "table" then
                    for _, c in ipairs(cs) do
                        local fn
                        safeCall(function() fn = c.Function end)
                        if type(fn) == "function" then
                            local i, info = safeCall(getinfo, fn)
                            if i and tostring(info.short_src or info.source or ""):find("NotificationController", 1, true) then
                                return d
                            end
                        end
                    end
                end
            end
        end
    end
    return nil
end

local notifyRemote = resolveNotifyRemote()

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "YattaxCatvapeSniper"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true

safeCall(function()
    if gethui then
        screenGui.Parent = gethui()
    elseif CoreGui and not RunService:IsStudio() then
        screenGui.Parent = CoreGui
    else
        screenGui.Parent = PlayerGui
    end
end)

if not screenGui.Parent then screenGui.Parent = PlayerGui end

local introFrame = Instance.new("Frame")
introFrame.Name = "IntroFrame"
introFrame.Size = UDim2.new(1, 0, 1, 0)
introFrame.Position = UDim2.new(0, 0, 0, 0)
introFrame.BackgroundColor3 = Color3.fromRGB(45, 35, 0)
introFrame.BorderSizePixel = 0
introFrame.ZIndex = 100
introFrame.Parent = screenGui

local txtYatta = Instance.new("TextLabel")
txtYatta.Size = UDim2.new(0, 300, 0, 80)
txtYatta.Position = UDim2.new(-0.4, 0, 0.4, 0)
txtYatta.BackgroundTransparency = 1
txtYatta.Text = "Yatta"
txtYatta.TextColor3 = Color3.fromRGB(255, 220, 0)
txtYatta.Font = Enum.Font.GothamBlack
txtYatta.TextSize = 65
txtYatta.ZIndex = 101
txtYatta.Parent = introFrame

local strokeYatta = Instance.new("UIStroke")
strokeYatta.Color = Color3.fromRGB(110, 85, 0)
strokeYatta.Thickness = 4
strokeYatta.Parent = txtYatta

local txtCatvape = Instance.new("TextLabel")
txtCatvape.Size = UDim2.new(0, 300, 0, 80)
txtCatvape.Position = UDim2.new(1.4, 0, 0.4, 0)
txtCatvape.BackgroundTransparency = 1
txtCatvape.Text = "Catvape"
txtCatvape.TextColor3 = Color3.fromRGB(0, 0, 0)
txtCatvape.Font = Enum.Font.GothamBlack
txtCatvape.TextSize = 65
txtCatvape.ZIndex = 101
txtCatvape.Parent = introFrame

local strokeCatvape = Instance.new("UIStroke")
strokeCatvape.Color = Color3.fromRGB(255, 255, 255)
strokeCatvape.Thickness = 4
strokeCatvape.Parent = txtCatvape

local txtSub = Instance.new("TextLabel")
txtSub.Size = UDim2.new(1, 0, 0, 40)
txtSub.Position = UDim2.new(0, 0, 0.58, 0)
txtSub.BackgroundTransparency = 1
txtSub.Text = "The best codes sniper ever."
txtSub.TextColor3 = Color3.fromRGB(255, 255, 180)
txtSub.Font = Enum.Font.GothamMedium
txtSub.TextSize = 22
txtSub.TextTransparency = 1
txtSub.ZIndex = 102
txtSub.Parent = introFrame

local bgMusic = Instance.new("Sound")
bgMusic.SoundId = "rbxassetid://1848354536"
bgMusic.PlaybackSpeed = 1.2
bgMusic.Volume = 0
bgMusic.Looped = false
bgMusic.Parent = SoundService

local hitSound = Instance.new("Sound")
hitSound.SoundId = "rbxassetid://78578056584058"
hitSound.Volume = 1
hitSound.Parent = SoundService

task.spawn(function()
    safeCall(function()
        bgMusic:Play()
        TweenService:Create(bgMusic, TweenInfo.new(0.8), {Volume = 1}):Play()
        TweenService:Create(txtYatta, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0.5, -210, 0.4, 0)}):Play()
        TweenService:Create(txtCatvape, TweenInfo.new(1.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(0.5, -70, 0.4, 0)}):Play()
    end)
    
    task.wait(1.8)
    safeCall(function() hitSound:Play() end)
    txtYatta.Visible = false
    txtCatvape.Visible = false

    local letras = {}
    local function explodirTexto(texto, posInicialX, cor, strokeCor)
        for i = 1, #texto do
            local char = texto:sub(i, i)
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(0, 45, 0, 80)
            lbl.Position = UDim2.new(0.5, posInicialX + ((i - 1) * 38), 0.4, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = char
            lbl.TextColor3 = cor
            lbl.Font = Enum.Font.GothamBlack
            lbl.TextSize = 65
            lbl.ZIndex = 101
            lbl.Parent = introFrame

            local strk = Instance.new("UIStroke")
            strk.Color = strokeCor
            strk.Thickness = 4
            strk.Parent = lbl

            table.insert(letras, {Label = lbl, Stroke = strk})
        end
    end

    explodirTexto("Yatta", -210, Color3.fromRGB(255, 220, 0), Color3.fromRGB(110, 85, 0))
    explodirTexto("Catvape", -70, Color3.fromRGB(0, 0, 0), Color3.fromRGB(255, 255, 255))

    local rng = Random.new()
    for _, item in ipairs(letras) do
        local lbl = item.Label
        local offX = rng:NextNumber(-380, 380)
        local offY = rng:NextNumber(-220, 220)
        local rot = rng:NextNumber(-180, 180)
        safeCall(function()
            TweenService:Create(lbl, TweenInfo.new(1.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset + offX, lbl.Position.Y.Scale, lbl.Position.Y.Offset + offY),
                Rotation = rot,
                TextTransparency = 0.3
            }):Play()
        end)
    end

    task.wait(0.3)
    safeCall(function() TweenService:Create(txtSub, TweenInfo.new(0.6), {TextTransparency = 0}):Play() end)
    task.wait(1.4)

    safeCall(function()
        TweenService:Create(bgMusic, TweenInfo.new(1.2), {Volume = 0}):Play()
        TweenService:Create(introFrame, TweenInfo.new(1.2), {BackgroundTransparency = 1}):Play()
        TweenService:Create(txtSub, TweenInfo.new(1.2), {TextTransparency = 1}):Play()
        for _, item in ipairs(letras) do
            TweenService:Create(item.Label, TweenInfo.new(1.2), {TextTransparency = 1}):Play()
            TweenService:Create(item.Stroke, TweenInfo.new(1.2), {Transparency = 1}):Play()
        end
    end)

    task.wait(1.2)
    safeCall(function()
        introFrame:Destroy()
        bgMusic:Destroy()
        hitSound:Destroy()
    end)
end)

local CORES = {
    TextoPrincipal = Color3.fromRGB(255, 255, 255),
    TextoContraste = Color3.fromRGB(45, 20, 0),
    TextoSecundario = Color3.fromRGB(255, 245, 220),
    Desativado = Color3.fromRGB(240, 60, 60),
    DesativadoHover = Color3.fromRGB(210, 40, 40),
    Ativado = Color3.fromRGB(45, 230, 110),
    AtivadoHover = Color3.fromRGB(25, 195, 90),
    Botoes = Color3.fromRGB(55, 38, 12),
    BotoesHover = Color3.fromRGB(80, 55, 20),
    IconeFundo = Color3.fromRGB(255, 210, 0),
    PremiumGlow = Color3.fromRGB(255, 255, 255),
    BotaoFarm = Color3.fromRGB(150, 40, 210),
    BotaoFarmHover = Color3.fromRGB(175, 55, 240),
    BotaoStatusInfo = Color3.fromRGB(35, 30, 60),
    BotaoStatusInfoHover = Color3.fromRGB(50, 42, 85)
}

local TWEEN_SUAVE = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_REBOTE = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_RAPIDO = TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local scanning = false

local function adicionarEfeitosBotao(botao, obterCorNormal, obterCorHover, escalaHover)
    local tamanhoOriginal = botao.Size
    botao.MouseEnter:Connect(function()
        safeCall(function()
            TweenService:Create(botao, TWEEN_SUAVE, {BackgroundColor3 = obterCorHover()}):Play()
            if escalaHover then
                TweenService:Create(botao, TWEEN_SUAVE, {Size = UDim2.new(tamanhoOriginal.X.Scale, tamanhoOriginal.X.Offset + 5, tamanhoOriginal.Y.Scale, tamanhoOriginal.Y.Offset + 3)}):Play()
            end
        end)
    end)
    botao.MouseLeave:Connect(function()
        safeCall(function()
            TweenService:Create(botao, TWEEN_SUAVE, {BackgroundColor3 = obterCorNormal()}):Play()
            if escalaHover then
                TweenService:Create(botao, TWEEN_SUAVE, {Size = tamanhoOriginal}):Play()
            end
        end)
    end)
    botao.MouseButton1Down:Connect(function()
        safeCall(function()
            TweenService:Create(botao, TWEEN_RAPIDO, {Size = UDim2.new(tamanhoOriginal.X.Scale, tamanhoOriginal.X.Offset - 3, tamanhoOriginal.Y.Scale, tamanhoOriginal.Y.Offset - 3)}):Play()
        end)
    end)
    botao.MouseButton1Up:Connect(function()
        safeCall(function()
            local tamanhoAlvo = botao.Active and UDim2.new(tamanhoOriginal.X.Scale, tamanhoOriginal.X.Offset + 5, tamanhoOriginal.Y.Scale, tamanhoOriginal.Y.Offset + 3) or tamanhoOriginal
            TweenService:Create(botao, TWEEN_RAPIDO, {Size = tamanhoAlvo}):Play()
        end)
    end)
end

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 420, 0, 380)
mainFrame.Position = UDim2.new(0.5, -210, 0.5, -190)
mainFrame.BackgroundColor3 = Color3.fromRGB(255, 230, 100)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = false
mainFrame.Visible = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local fundoGradiente = Instance.new("UIGradient")
fundoGradiente.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 215, 70)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(195, 120, 10))
})
fundoGradiente.Rotation = 45
fundoGradiente.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(0, 320, 0, 40)
titleLabel.Position = UDim2.new(0, 20, 0, 15)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Yatta x Catvape <font color='#FFFFFF'>Codes Sniper</font> <font color='#FF4500' size='12'><b>v55</b></font>"
titleLabel.RichText = true
titleLabel.TextColor3 = CORES.TextoContraste
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 20
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = mainFrame

local btnMinimize = Instance.new("TextButton")
btnMinimize.Size = UDim2.new(0, 30, 0, 30)
btnMinimize.Position = UDim2.new(1, -75, 0, 20)
btnMinimize.BackgroundColor3 = CORES.Botoes
btnMinimize.Text = "-"
btnMinimize.TextColor3 = CORES.TextoPrincipal
btnMinimize.Font = Enum.Font.GothamBold
btnMinimize.TextSize = 18
btnMinimize.Parent = mainFrame

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 6)
minCorner.Parent = btnMinimize
adicionarEfeitosBotao(btnMinimize, function() return CORES.Botoes end, function() return CORES.BotoesHover end, false)

local btnClose = Instance.new("TextButton")
btnClose.Size = UDim2.new(0, 30, 0, 30)
btnClose.Position = UDim2.new(1, -40, 0, 20)
btnClose.BackgroundColor3 = CORES.Botoes
btnClose.Text = "✕"
btnClose.TextColor3 = Color3.fromRGB(255, 90, 90)
btnClose.Font = Enum.Font.GothamBold
btnClose.TextSize = 13
btnClose.Parent = mainFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = btnClose
adicionarEfeitosBotao(btnClose, function() return CORES.Botoes end, function() return Color3.fromRGB(140, 35, 35) end, false)

local scanButton = Instance.new("TextButton")
scanButton.Size = UDim2.new(0, 370, 0, 45)
scanButton.Position = UDim2.new(0, 25, 0, 70)
scanButton.BackgroundColor3 = CORES.Desativado
scanButton.Text = "Start Announc. Scan"
scanButton.TextColor3 = Color3.fromRGB(255, 255, 255)
scanButton.Font = Enum.Font.GothamBold
scanButton.TextSize = 14
scanButton.Parent = mainFrame

local scanCorner = Instance.new("UICorner")
scanCorner.CornerRadius = UDim.new(0, 8)
scanCorner.Parent = scanButton
adicionarEfeitosBotao(scanButton, function() return scanning and CORES.Ativado or CORES.Desativado end, function() return scanning and CORES.AtivadoHover or CORES.DesativadoHover end, true)

local modeButton = Instance.new("TextButton")
modeButton.Size = UDim2.new(0, 370, 0, 35)
modeButton.Position = UDim2.new(0, 25, 0, 125)
modeButton.BackgroundColor3 = CORES.Botoes
modeButton.Text = "Mode: 3 Announcements"
modeButton.TextColor3 = CORES.TextoSecundario
modeButton.Font = Enum.Font.GothamBold
modeButton.TextSize = 11
modeButton.Parent = mainFrame

local modeCorner = Instance.new("UICorner")
modeCorner.CornerRadius = UDim.new(0, 8)
modeCorner.Parent = modeButton
adicionarEfeitosBotao(modeButton, function() return CORES.Botoes end, function() return CORES.BotoesHover end, true)

local previewBox = Instance.new("TextBox")
previewBox.Size = UDim2.new(0, 275, 0, 35)
previewBox.Position = UDim2.new(0, 25, 0, 170)
previewBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
previewBox.BackgroundTransparency = 0.85
previewBox.BorderSizePixel = 0
previewBox.PlaceholderText = "Captured code..."
previewBox.PlaceholderColor3 = Color3.fromRGB(100, 80, 40)
previewBox.Text = ""
previewBox.TextColor3 = CORES.TextoContraste
previewBox.ClearTextOnFocus = false
previewBox.Font = Enum.Font.GothamBold
previewBox.TextSize = 12
previewBox.TextXAlignment = Enum.TextXAlignment.Left
previewBox.Parent = mainFrame

local boxCorner = Instance.new("UICorner")
boxCorner.CornerRadius = UDim.new(0, 8)
boxCorner.Parent = previewBox

local pad = Instance.new("UIPadding")
pad.PaddingLeft = UDim.new(0, 10)
pad.Parent = previewBox

local redeemButton = Instance.new("TextButton")
redeemButton.Size = UDim2.new(0, 75, 0, 35)
redeemButton.Position = UDim2.new(1, -100, 0, 170)
redeemButton.BackgroundColor3 = CORES.Ativado
redeemButton.Text = "Auto Submit"
redeemButton.TextColor3 = Color3.fromRGB(255, 255, 255)
redeemButton.Font = Enum.Font.GothamBold
redeemButton.TextSize = 12
redeemButton.Parent = mainFrame

local redeemCorner = Instance.new("UICorner")
redeemCorner.CornerRadius = UDim.new(0, 8)
redeemCorner.Parent = redeemButton
adicionarEfeitosBotao(redeemButton, function() return CORES.Ativado end, function() return CORES.AtivadoHover end, true)

local delayLabel = Instance.new("TextLabel")
delayLabel.Size = UDim2.new(0, 50, 0, 30)
delayLabel.Position = UDim2.new(0, 25, 0, 215)
delayLabel.BackgroundTransparency = 1
delayLabel.Text = "Delay:"
delayLabel.TextColor3 = CORES.TextoContraste
delayLabel.Font = Enum.Font.GothamBold
delayLabel.TextSize = 13
delayLabel.TextXAlignment = Enum.TextXAlignment.Left
delayLabel.Parent = mainFrame

local delayBox = Instance.new("TextBox")
delayBox.Size = UDim2.new(0, 60, 0, 30)
delayBox.Position = UDim2.new(0, 80, 0, 215)
delayBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
delayBox.BackgroundTransparency = 0.85
delayBox.BorderSizePixel = 0
delayBox.Text = "0.01"
delayBox.TextColor3 = CORES.TextoContraste
delayBox.Font = Enum.Font.GothamBold
delayBox.TextSize = 13
delayBox.TextXAlignment = Enum.TextXAlignment.Center
delayBox.ClearTextOnFocus = false
delayBox.Parent = mainFrame

local delayCorner = Instance.new("UICorner")
delayCorner.CornerRadius = UDim.new(0, 8)
delayCorner.Parent = delayBox

local setButton = Instance.new("TextButton")
setButton.Size = UDim2.new(0, 65, 0, 30)
setButton.Position = UDim2.new(0, 150, 0, 215)
setButton.BackgroundColor3 = CORES.Botoes
setButton.Text = "SET"
setButton.TextColor3 = CORES.TextoPrincipal
setButton.Font = Enum.Font.GothamBold
setButton.TextSize = 11
setButton.Parent = mainFrame

local setCorner = Instance.new("UICorner")
setCorner.CornerRadius = UDim.new(0, 8)
setCorner.Parent = setButton
adicionarEfeitosBotao(setButton, function() return CORES.Botoes end, function() return CORES.BotoesHover end, true)

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 12, 0, 12)
statusDot.Position = UDim2.new(1, -35, 0, 305)
statusDot.BackgroundColor3 = Color3.fromRGB(220, 40, 50)
statusDot.BorderSizePixel = 0
statusDot.Parent = mainFrame

local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = statusDot

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0, 200, 0, 20)
statusLabel.Position = UDim2.new(0, 25, 0, 305)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: STOPPED"
statusLabel.TextColor3 = CORES.TextoContraste
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 12
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = mainFrame

local btnLoadPetsFarm = Instance.new("TextButton")
btnLoadPetsFarm.Size = UDim2.new(0, 370, 0, 35)
btnLoadPetsFarm.Position = UDim2.new(0, 25, 0, 260)
btnLoadPetsFarm.BackgroundColor3 = CORES.BotaoFarm
btnLoadPetsFarm.Text = "🐾 Load Pet's Farm"
btnLoadPetsFarm.TextColor3 = Color3.fromRGB(255, 255, 255)
btnLoadPetsFarm.Font = Enum.Font.GothamBold
btnLoadPetsFarm.TextSize = 13
btnLoadPetsFarm.Parent = mainFrame

local farmCorner = Instance.new("UICorner")
farmCorner.CornerRadius = UDim.new(0, 8)
farmCorner.Parent = btnLoadPetsFarm
adicionarEfeitosBotao(btnLoadPetsFarm, function() return CORES.BotaoFarm end, function() return CORES.BotaoFarmHover end, true)

btnLoadPetsFarm.MouseButton1Click:Connect(function()
    safeCall(function()
        local req = (syn and syn.request) or (http and http.request) or http_request or request
        if req then
            loadstring(game:HttpGet("https://raw.githubusercontent.com/arandomtech/YattaHubAutoFarmPets/main/script.lua"))()
        else
            loadstring(game:HttpGet("https://raw.githubusercontent.com/arandomtech/YattaHubAutoFarmPets/main/script.lua"))()
        end
    end)
end)

local miniIcon = Instance.new("TextButton")
miniIcon.Size = UDim2.new(0, 65, 0, 65)
miniIcon.Position = UDim2.new(0, 20, 0.5, -32)
miniIcon.BackgroundColor3 = CORES.IconeFundo
miniIcon.Text = "YxC onTop!"
miniIcon.Font = Enum.Font.GothamBold
miniIcon.TextColor3 = CORES.TextoContraste
miniIcon.TextSize = 11
miniIcon.TextScaled = false
miniIcon.TextWrapped = true
miniIcon.BackgroundTransparency = 1
miniIcon.TextTransparency = 1
miniIcon.Visible = false
miniIcon.Parent = screenGui

local iconCorner = Instance.new("UICorner")
iconCorner.CornerRadius = UDim.new(1, 0)
iconCorner.Parent = miniIcon
adicionarEfeitosBotao(miniIcon, function() return CORES.IconeFundo end, function() return Color3.fromRGB(235, 195, 0) end, true)

local function HabilitarArrastoManual(frame)
    local arrastando = false
    local focoInput, posInicial, posFrameInicial
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            arrastando = true
            posInicial = input.Position
            posFrameInicial = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    arrastando = false
                end
            end)
        end
    end)
    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            focoInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == focoInput and arrastando then
            safeCall(function()
                local variacao = input.Position - posInicial
                TweenService:Create(frame, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                    Position = UDim2.new(posFrameInicial.X.Scale, posFrameInicial.X.Offset + variacao.X, posFrameInicial.Y.Scale, posFrameInicial.Y.Offset + variacao.Y)
                }):Play()
            end)
        end
    end)
end

HabilitarArrastoManual(mainFrame)
HabilitarArrastoManual(miniIcon)

local controleArrasteIcone = false
miniIcon.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        controleArrasteIcone = false
    end
end)
miniIcon.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        controleArrasteIcone = true
    end
end)

miniIcon.MouseButton1Click:Connect(function()
    if not controleArrasteIcone then
        safeCall(function()
            TweenService:Create(miniIcon, TWEEN_SUAVE, {BackgroundTransparency = 1, TextTransparency = 1}):Play()
            task.wait(0.1)
            miniIcon.Visible = false
            mainFrame.Visible = true
            mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
            TweenService:Create(mainFrame, TWEEN_REBOTE, {Size = UDim2.new(0, 420, 0, 380), Position = UDim2.new(0.5, -210, 0.5, -190)}):Play()
        end)
    end
end)

btnMinimize.MouseButton1Click:Connect(function()
    safeCall(function()
        TweenService:Create(mainFrame, TWEEN_SUAVE, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
        task.wait(0.12)
        mainFrame.Visible = false
        miniIcon.Visible = true
        TweenService:Create(miniIcon, TWEEN_REBOTE, {BackgroundTransparency = 0, TextTransparency = 0}):Play()
    end)
end)

local confirmFrame = Instance.new("Frame")
confirmFrame.Size = UDim2.new(0, 0, 0, 0)
confirmFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
confirmFrame.BackgroundColor3 = Color3.fromRGB(255, 230, 100)
confirmFrame.Visible = false
confirmFrame.ClipsDescendants = false
confirmFrame.Parent = screenGui

local confCorner = Instance.new("UICorner")
confCorner.CornerRadius = UDim.new(0, 12)
confCorner.Parent = confirmFrame

local confTitle = Instance.new("TextLabel")
confTitle.Size = UDim2.new(1, -40, 0, 30)
confTitle.Position = UDim2.new(0, 20, 0, 20)
confTitle.BackgroundTransparency = 1
confTitle.Text = "Is this a goodbye...?"
confTitle.TextColor3 = Color3.fromRGB(180, 20, 20)
confTitle.Font = Enum.Font.GothamBold
confTitle.TextSize = 18
confTitle.Parent = confirmFrame

local confText = Instance.new("TextLabel")
confText.Size = UDim2.new(1, -40, 0, 110)
confText.Position = UDim2.new(0, 20, 0, 55)
confText.BackgroundTransparency = 1
confText.Text = "Are you sure you want to close the Codes Sniper? :("
confText.TextColor3 = CORES.TextoContraste
confText.Font = Enum.Font.GothamSemibold
confText.TextSize = 12
confText.TextWrapped = true
confText.TextYAlignment = Enum.TextYAlignment.Top
confText.Parent = confirmFrame

local bFrame = Instance.new("Frame")
bFrame.Size = UDim2.new(1, -20, 0, 40)
bFrame.Position = UDim2.new(0, 10, 1, -55)
bFrame.BackgroundTransparency = 1
bFrame.Parent = confirmFrame

local confLayout = Instance.new("UIListLayout")
confLayout.FillDirection = Enum.FillDirection.Horizontal
confLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
confLayout.Padding = UDim.new(0, 8)
confLayout.Parent = bFrame

local function criarOpcaoDialogo(texto, cor)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 105, 1, 0)
    btn.BackgroundColor3 = cor
    btn.Text = texto
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = bFrame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn
    adicionarEfeitosBotao(btn, function() return cor end, function() return cor:Lerp(Color3.fromRGB(255,255,255), 0.12) end, true)
    return btn
end

local btnConfMinimize = criarOpcaoDialogo("Minimize", CORES.Botoes)
local btnConfAccidental = criarOpcaoDialogo("Cancel", CORES.Ativado)
local btnConfImSure = criarOpcaoDialogo("Im Sure", CORES.Desativado)

btnClose.MouseButton1Click:Connect(function()
    safeCall(function()
        TweenService:Create(mainFrame, TWEEN_SUAVE, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
        task.wait(0.12)
        mainFrame.Visible = false
        confirmFrame.Visible = true
        confirmFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        TweenService:Create(confirmFrame, TWEEN_REBOTE, {Size = UDim2.new(0, 360, 0, 220), Position = UDim2.new(0.5, -180, 0.5, -110)}):Play()
    end)
end)

btnConfAccidental.MouseButton1Click:Connect(function()
    safeCall(function()
        TweenService:Create(confirmFrame, TWEEN_SUAVE, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
        task.wait(0.12)
        confirmFrame.Visible = false
        mainFrame.Visible = true
        mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        TweenService:Create(mainFrame, TWEEN_REBOTE, {Size = UDim2.new(0, 420, 0, 380), Position = UDim2.new(0.5, -210, 0.5, -190)}):Play()
    end)
end)

btnConfMinimize.MouseButton1Click:Connect(function()
    safeCall(function()
        TweenService:Create(confirmFrame, TWEEN_SUAVE, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
        task.wait(0.12)
        confirmFrame.Visible = false
        miniIcon.Visible = true
        TweenService:Create(miniIcon, TWEEN_REBOTE, {BackgroundTransparency = 0, TextTransparency = 0}):Play()
    end)
end)

btnConfImSure.MouseButton1Click:Connect(function()
    safeCall(function()
        TweenService:Create(confirmFrame, TWEEN_SUAVE, {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
        task.wait(0.15)
        screenGui:Destroy()
    end)
end)

local buffer = {}
local mode = 3
local delayTime = 0.01

local function updateDelay()
    local val = tonumber(delayBox.Text)
    if val and val >= 0.0001 and val <= 1 then
        delayTime = val
    else
        delayBox.Text = tostring(delayTime)
    end
end

delayBox.FocusLost:Connect(function(enter) if enter then updateDelay() end end)
delayBox:GetPropertyChangedSignal("Text"):Connect(function()
    local val = tonumber(delayBox.Text)
    if val and val >= 0.0001 and val <= 1 then delayTime = val end
end)
setButton.MouseButton1Click:Connect(updateDelay)

local function isValidCode(msg)
    return msg:match("^[A-Za-z0-9]+$") ~= nil
end

local function updatePreview()
    if #buffer == 0 then
        previewBox.Text = ""
        return
    end
    local count = math.min(#buffer, mode)
    local combined = table.concat(buffer, "", 1, count)
    previewBox.Text = combined
end

local function processBuffer()
    if not scanning then return end
    while #buffer >= mode do
        local combined = table.concat(buffer, "", 1, mode)
        buffer = {}
        updatePreview()
        typeAndSubmitCode(combined)
        if delayTime < 0.03 then
            task.wait()
        else
            task.wait(delayTime)
        end
    end
    updatePreview()
end

local function onAnnouncement(txt)
    if not scanning or not txt or txt == "" then return end
    local msg = tostring(txt):match("^%s*(.-)%s*$")
    if msg and #msg > 0 and isValidCode(msg) then
        table.insert(buffer, msg)
        updatePreview()
        if #buffer >= mode then
            task.spawn(processBuffer)
        end
    end
end

local function toggleScan()
    scanning = not scanning
    if scanning then
        scanButton.Text = "Scanning Announcements..."
        scanButton.BackgroundColor3 = CORES.Ativado
        statusDot.BackgroundColor3 = Color3.fromRGB(50, 200, 80)
        statusLabel.Text = "Status: SCANNING"
        statusLabel.TextColor3 = CORES.Ativado
        buffer = {}
        updatePreview()
    else
        scanButton.Text = "Start Announc. Scan"
        scanButton.BackgroundColor3 = CORES.Desativado
        statusDot.BackgroundColor3 = Color3.fromRGB(220, 40, 50)
        statusLabel.Text = "Status: STOPPED"
        statusLabel.TextColor3 = CORES.TextoContraste
        buffer = {}
        updatePreview()
    end
end

scanButton.MouseButton1Click:Connect(toggleScan)

modeButton.MouseButton1Click:Connect(function()
    mode = (mode % 4) + 1
    modeButton.Text = "Mode: " .. mode .. " Announcement" .. (mode > 1 and "s" or "")
    updatePreview()
    if scanning and #buffer >= mode then
        task.spawn(processBuffer)
    end
end)

local function manualRedeem()
    local code = previewBox.Text
    if code and code ~= "" then
        typeAndSubmitCode(code)
        buffer = {}
        updatePreview()
    end
end

redeemButton.MouseButton1Click:Connect(manualRedeem)
previewBox.FocusLost:Connect(function(enter) if enter then manualRedeem() end end)

if notifyRemote then
    safeCall(function()
        notifyRemote.OnClientEvent:Connect(function(txt, ...)
            onAnnouncement(txt)
        end)
    end)
end

safeCall(function()
    TweenService:Create(mainFrame, TWEEN_REBOTE, {Size = UDim2.new(0, 420, 0, 380), Position = UDim2.new(0.5, -210, 0.5, -190)}):Play()
end)
