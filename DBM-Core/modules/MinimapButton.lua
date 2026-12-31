local _, private = ...

local L = DBM_CORE_L

local LibStub = _G["LibStub"]

if not LibStub("LibDataBroker-1.1", true) or not LibStub("LibDBIcon-1.0") then
	function DBM:ToggleMinimapButton() end -- NOOP
	return
end

local dataBroker = LibStub("LibDataBroker-1.1"):NewDataObject("DBM", {
	type	= "launcher",
	label	= "DBM",
	icon	= "Interface\\Icons\\achievement_boss_nefarion"
})
private.dataBroker = dataBroker

function dataBroker.OnClick(self, button) -- self, button
	if IsShiftKeyDown() then return end
	if IsAltKeyDown() and button == "RightButton" then
		DBM.Options.SilentMode = DBM.Options.SilentMode == false and true or false
		DBM:AddMsg(L.SILENTMODE_IS .. (DBM.Options.SilentMode and "ON" or "OFF"))
	else
		DBM:LoadGUI()
	end
end

function dataBroker.OnTooltipShow(GameTooltip)
	GameTooltip:SetText("Deadly Boss Mods", 1, 1, 1) -- Titel (Weiß)
	GameTooltip:AddLine("Rising-Gods by Vargoth v2.0", NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, 1) -- Untertitel (Gelb)
	GameTooltip:AddLine(" ") -- Leerzeile
	GameTooltip:AddLine("Ziehen zum Verschieben", RAID_CLASS_COLORS.MAGE.r, RAID_CLASS_COLORS.MAGE.g, RAID_CLASS_COLORS.MAGE.b, 1) -- Blau
	GameTooltip:AddLine("Klicken zum Öffnen", RAID_CLASS_COLORS.MAGE.r, RAID_CLASS_COLORS.MAGE.g, RAID_CLASS_COLORS.MAGE.b) -- Blau
	GameTooltip:AddLine("Alt+Rechtsklick für Lautlos-Modus", RAID_CLASS_COLORS.MAGE.r, RAID_CLASS_COLORS.MAGE.g, RAID_CLASS_COLORS.MAGE.b) -- Blau
end


do
	local LibDBIcon = LibStub("LibDBIcon-1.0")

	function DBM:ToggleMinimapButton()
		DBM_MinimapIcon.hide = not DBM_MinimapIcon.hide
		if DBM_MinimapIcon.hide then
			LibDBIcon:Hide("DBM")
		else
			LibDBIcon:Show("DBM")
		end
	end
end
