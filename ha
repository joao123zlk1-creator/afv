-- =============================================
-- STEAL A BRAINROT - AUTO-WRITE FURTIVO
-- Detecta anúncios do Sammy e escreve automaticamente
-- Pressione F8 para ATIVAR/DESATIVAR
-- =============================================

local player = game.Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local ativado = true

-- Evita escanear a própria interface do script
local guiScript = Instance.new("ScreenGui")
guiScript.Name = "FurtiveAutoWrite"
guiScript.ResetOnSpawn = false
guiScript.Parent = playerGui

-- ======== FUNÇÃO PARA COPIAR TEXTO ========
local function copiarTexto(texto)
    if texto and texto ~= "" then
        pcall(function()
            if setclipboard then setclipboard(texto) end
        end)
        return true
    end
    return false
end

-- ======== DETECTA ANÚNCIO (BUSCA POR PALAVRAS-CHAVE) ========
local function isAnuncio(obj)
    if not obj then return false end
    
    local nome = (obj.Name or ""):lower()
    local classe = (obj.ClassName or ""):lower()
    local texto = ""
    
    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
        texto = (obj.Text or ""):lower()
    end
    
    -- Palavras-chave comuns em anúncios do Sammy
    local palavras = {
        "anúncio", "anuncio", "reward", "recompensa",
        "promo", "patrocinado", "oferta", "offer",
        "sammy", "code", "código", "resgate", "redeem"
    }
    
    for _, p in ipairs(palavras) do
        if nome:find(p) or classe:find(p) or texto:find(p) then
            return true
        end
    end
    return false
end

-- ======== EXTRAI O TEXTO DO ANÚNCIO ========
local function extrairTexto(obj)
    if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
        return obj.Text or ""
    end
    
    -- Se for um container, busca texto nos filhos
    for _, filho in ipairs(obj:GetChildren()) do
        if filho:IsA("TextLabel") or filho:IsA("TextButton") then
            local txt = filho.Text
            if txt and txt ~= "" then
                return txt
            end
        end
    end
    return ""
end

-- ======== PROCURA A CAIXA DE RESPOSTA ========
local function findAnswerBox()
    local bestBox = nil
    local bestScore = -1
    
    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj:IsA("TextBox") and obj.Visible and not obj:IsDescendantOf(guiScript) then
            local score = 0
            local nome = (obj.Name or ""):lower()
            
            if nome:find("answer") or nome:find("input") or nome:find("code") then
                score = score + 10
            end
            
            if obj.TextEditable then
                score = score + 2
            end
            
            if score > bestScore then
                bestScore = score
                bestBox = obj
            end
        end
    end
    
    return bestBox
end

-- ======== ESCREVE NA CAIXA ========
local function escreverResposta(texto)
    local box = findAnswerBox()
    if not box then return false end
    
    pcall(function()
        box.Text = texto
        box.CursorPosition = #texto + 1
    end)
    
    return true
end

-- ======== ENVIA (APERTA ENTER) ========
local function enviarResposta()
    local box = findAnswerBox()
    if not box then return false end
    
    pcall(function()
        -- Simula Enter sem usar VirtualInputManager
        local fakeEvent = {
            KeyCode = Enum.KeyCode.Return,
            UserInputType = Enum.UserInputType.Keyboard,
        }
        game:GetService("UserInputService"):InputBegan(fakeEvent, false)
        task.wait(0.05)
        game:GetService("UserInputService"):InputEnded(fakeEvent, false)
    end)
    
    return true
end

-- ======== MONITORAMENTO PRINCIPAL ========
local ultimoTexto = ""
local ultimoEnvio = 0

spawn(function()
    while wait(0.3) do -- Verifica a cada 300ms (rápido, mas sem sobrecarregar)
        if not ativado then continue end
        
        -- Procura por elementos que parecem anúncios
        for _, obj in ipairs(playerGui:GetDescendants()) do
            if isAnuncio(obj) and obj.Visible then
                local texto = extrairTexto(obj)
                
                if texto and texto ~= "" and texto ~= ultimoTexto then
                    ultimoTexto = texto
                    
                    -- Tenta escrever automaticamente
                    if escreverResposta(texto) then
                        print("✅ Auto-Write: " .. texto)
                        
                        -- Espera um pouco e tenta enviar
                        task.wait(0.15)
                        if enviarResposta() then
                            print("✅ Auto-Submit enviado")
                        end
                    end
                    
                    -- Evita processar o mesmo texto várias vezes
                    task.wait(2)
                end
            end
        end
    end
end)

-- ======== ATALHO F8 ========
game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F8 then
        ativado = not ativado
        print(ativado and "✅ SCRIPT ATIVADO" or "❌ SCRIPT DESATIVADO")
    end
end)

print("🔍 SCRIPT INICIADO! Pressione F8 para ativar/desativar.")
