local _, ns = ...
local L = ns.L

-- Window with a text box, used to copy an export or paste someone else's.
local WIDTH, HEIGHT = 440, 260

local window

local function CreateWindow()
    window = CreateFrame("Frame", "AzerbiotaShareWindow", UIParent, "BasicFrameTemplateWithInset")
    window:SetSize(WIDTH, HEIGHT)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:EnableMouse(true)
    window:Hide()
    tinsert(UISpecialFrames, "AzerbiotaShareWindow") -- close with Escape

    window.hint = window:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    window.hint:SetPoint("TOPLEFT", 16, -34)
    window.hint:SetPoint("RIGHT", -16, 0)
    window.hint:SetJustifyH("LEFT")

    local scroll = CreateFrame("ScrollFrame", nil, window, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 16, -56)
    scroll:SetPoint("BOTTOMRIGHT", -36, 44)

    local editBox = CreateFrame("EditBox", nil, scroll)
    editBox:SetMultiLine(true)
    editBox:SetAutoFocus(false)
    editBox:SetFontObject(ChatFontNormal)
    editBox:SetWidth(WIDTH - 60)
    editBox:SetScript("OnEscapePressed", function() window:Hide() end)
    scroll:SetScrollChild(editBox)
    -- An empty edit box is one line high; let clicks below it reach it too.
    scroll:EnableMouse(true)
    scroll:SetScript("OnMouseDown", function() editBox:SetFocus() end)
    window.editBox = editBox

    window.button = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    window.button:SetSize(110, 24)
    window.button:SetPoint("BOTTOMRIGHT", -14, 12)
end

local function OpenWindow(hint, text, buttonText, onClick)
    if not window then CreateWindow() end
    window.hint:SetText(hint)
    window.editBox:SetText(text)
    window.button:SetText(buttonText)
    window.button:SetScript("OnClick", onClick)
    window:Show()
    window.editBox:SetFocus()
    window.editBox:HighlightText()
end

function ns.OpenExport()
    local text = ns.ExportEvidence()
    if not text then
        ns.Print(L.NO_EVIDENCE)
        return
    end
    OpenWindow(L.EXPORT_HINT, text, L.CLOSE, function() window:Hide() end)
end

function ns.OpenImport()
    OpenWindow(L.IMPORT_HINT, "", L.IMPORT, function()
        local imported, skipped = ns.ImportEvidence(window.editBox:GetText())
        if not imported then
            ns.Print(L.IMPORT_INVALID)
            return
        end
        ns.Print(L.IMPORT_DONE:format(imported, skipped))
        window:Hide()
    end)
end
