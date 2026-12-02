-- PingFPS: mostra o ping logo acima do contador de FPS (Ctrl+R),
-- com a mesma fonte, tamanho, cor e sombra, e so quando o FPS esta visivel.
-- As linhas ficam alinhadas pela direita com o numero do FPS.
--
-- WORLD = latencia do servidor de mundo: e a que afeta combate, magias e movimento.
-- HOME  = latencia do servidor de chat/guilda/leilao.

local UPDATE_INTERVAL = 0.5     -- segundos entre atualizacoes
local OFFSET_X, OFFSET_Y = 0, 1 -- ajuste fino da posicao
local SHOW_HOME = true          -- false = mostra so o WORLD
local AUTO_SHOW = true          -- liga o FPS sozinho ao entrar / depois do /reload
local ABBREVIATE = false       -- true = "H:123" / "W:123" em vez de HOME/WORLD
local SIZE_ADJUST = 1.0        -- multiplicador manual do tamanho (1.0 = igual ao FPS)
local SCREEN_MARGIN = 2         -- folga minima ate a borda direita da tela

-- Frame proprio (nao mexe no frame do FPS do jogo, para nao desloca-lo).
local driver = CreateFrame("Frame", "PingFPSFrame", UIParent)
local ping = driver:CreateFontString("PingFPSText", "OVERLAY", "GameFontNormal")
ping:SetJustifyH("RIGHT")
ping:Hide()

local label     -- o texto "FPS:" do jogo
local number    -- o numero do FPS ao lado dele
local elapsed = UPDATE_INTERVAL
local rightEdge -- borda direita do FPS, em pixels de tela (so cresce: evita tremedeira)
local posX, posY

local function FindRegions()
    -- Clientes antigos: FramerateLabel/FramerateText globais.
    -- Clientes novos: FramerateFrame.Label / FramerateFrame.FramerateText.
    label = FramerateLabel or (FramerateFrame and FramerateFrame.Label)
    number = FramerateText or (FramerateFrame and FramerateFrame.FramerateText) or label
end

local function Width(fs)
    if fs.GetUnboundedStringWidth then
        return fs:GetUnboundedStringWidth()
    end
    return fs:GetStringWidth()
end

local function Scale(fs)
    if fs.GetEffectiveScale then
        return fs:GetEffectiveScale()
    end
    local parent = fs:GetParent()
    return parent and parent:GetEffectiveScale() or 1
end

-- Copia o estilo do "FPS:" e acerta o tamanho medindo o texto na tela:
-- escreve o mesmo texto do label e iguala a largura real em pixels.
local function MatchLabel()
    local font, size, flags = label:GetFont()
    if not font then return end

    ping:SetFont(font, size, flags)
    ping:SetTextColor(label:GetTextColor())
    ping:SetShadowColor(label:GetShadowColor())
    ping:SetShadowOffset(label:GetShadowOffset())

    local ref = label:GetText()
    if ref and ref ~= "" then
        ping:SetText(ref)
        local mine = Width(ping) * Scale(ping)
        local theirs = Width(label) * Scale(label)
        if mine > 0 and theirs > 0 then
            ping:SetFont(font, size * (theirs / mine) * SIZE_ADJUST, flags)
        end
    end

    local parent = label:GetParent()
    if parent and parent.GetFrameStrata then
        driver:SetFrameStrata(parent:GetFrameStrata())
    end

    rightEdge, posX, posY = nil, nil, nil
end

-- Posiciona o canto inferior direito do nosso texto em cima do canto
-- superior direito do FPS, em coordenadas de tela. Nao depende da largura
-- do nosso texto, entao nunca passa da borda nem fica deslocado.
local function Reposition()
    local right, top = number:GetRight(), label:GetTop()
    local screenRight = UIParent:GetRight()
    if not right or not top or not screenRight then return end

    local mine = Scale(ping)
    right = right * Scale(number)
    top = top * Scale(label)

    if not rightEdge or right > rightEdge then
        rightEdge = right
    end
    local x = math.min(rightEdge / mine, screenRight - SCREEN_MARGIN) + OFFSET_X
    local y = top / mine + OFFSET_Y

    if not posX or math.abs(x - posX) > 0.5 or math.abs(y - posY) > 0.5 then
        posX, posY = x, y
        ping:ClearAllPoints()
        ping:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMLEFT", x, y)
    end
end

local function GetPingText()
    -- 3.3.5: down, up, latencia
    -- 4.0.6+: down, up, latenciaHome, latenciaWorld
    local _, _, home, world = GetNetStats()
    home = home or 0
    if not world then
        return string.format("MS:%d", home)
    end
    if SHOW_HOME then
        if ABBREVIATE then
            return string.format("H:%d\nW:%d", home, world)
        end
        return string.format("HOME:%d\nWORLD:%d", home, world)
    end
    return string.format("MS:%d", world)
end

-- Liga o contador de FPS sozinho ao entrar no jogo ou depois de um /reload.
-- Ctrl+R continua funcionando para desligar/ligar na mao.
if AUTO_SHOW then
    driver:RegisterEvent("PLAYER_ENTERING_WORLD")
    driver:SetScript("OnEvent", function(self)
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
        if not label then FindRegions() end
        if label and label:IsVisible() then return end
        if ToggleFramerate then
            ToggleFramerate()
        elseif FramerateFrame and FramerateFrame.Toggle then
            FramerateFrame:Toggle()
        end
    end)
end

driver:SetScript("OnUpdate", function(self, dt)
    if not label then
        FindRegions()
        if not label then return end
    end

    if not label:IsVisible() then
        if ping:IsShown() then ping:Hide() end
        elapsed = UPDATE_INTERVAL -- atualiza na hora quando reaparecer
        return
    end

    if not ping:IsShown() then
        -- Recalibra toda vez que o FPS e ligado (a escala da UI pode ter mudado).
        MatchLabel()
        ping:Show()
        elapsed = UPDATE_INTERVAL
    end

    Reposition()

    elapsed = elapsed + dt
    if elapsed >= UPDATE_INTERVAL then
        elapsed = 0
        ping:SetText(GetPingText())
    end
end)
