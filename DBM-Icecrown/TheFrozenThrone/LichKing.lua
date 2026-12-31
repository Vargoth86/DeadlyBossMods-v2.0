local mod    = DBM:NewMod("LichKing", "DBM-Icecrown", 5)
local L        = mod:GetLocalizedStrings()

local UnitGUID, UnitName, GetSpellInfo, UnitExists = UnitGUID, UnitName, GetSpellInfo, UnitExists
local UnitInRange, UnitIsUnit, UnitInVehicle, IsInRaid = UnitInRange, UnitIsUnit, UnitInVehicle, DBM.IsInRaid

mod:SetRevision("20260807230359")
mod:SetCreatureID(36597)
mod:SetEncounterID(856)
mod:SetUsedIcons(1, 2, 3, 4, 5, 6, 7)
mod:SetHotfixNoticeRev(20260807000000)
mod:SetMinSyncRevision(20220921000000)

mod:RegisterCombat("combat")

mod:RegisterEvents(
    "CHAT_MSG_MONSTER_YELL"
)

mod:RegisterEventsInCombat(
    "SPELL_CAST_START 68981 74270 74271 74272 72259 74273 74274 74275 72143 72146 72147 72148 72262 70358 70498 70541 73779 73780 73781 72762 73539 73650 72350 69242 73800 73801 73802",
    "SPELL_CAST_SUCCESS 70337 73912 73913 73914 69409 73797 73798 73799 69200 68980 74325 74326 74327 73654 74295 74296 74297",
    "SPELL_DISPEL",
    "SPELL_AURA_APPLIED 28747 72754 73708 73709 73710",
    "SPELL_AURA_APPLIED_DOSE 70338 73785 73786 73787",
    "SPELL_SUMMON 69037 70372",
    "SPELL_DAMAGE 68983 73791 73792 73793",
    "SPELL_MISSED 68983 73791 73792 73793",
    "UNIT_HEALTH_UNFILTERED",
    "UNIT_AURA_UNFILTERED",
    "UNIT_DIED",
    "UNIT_SPELLCAST_SUCCEEDED_UNFILTERED"
)

local myRealm = select(3, DBM:GetMyPlayerInfo())

-- General
local timerCombatStartlocal timerCombatStart        = mod:NewCombatTimer(53)
local berserkTimer            = mod:NewBerserkTimer(myRealm == "Lordaeron" and mod:IsNormal() and 720 or 900)

mod:AddBoolOption("RemoveImmunes")
mod:AddMiscLine(L.FrameGUIDesc)
mod:AddBoolOption("ShowFrame", false)
mod:AddBoolOption("FrameLocked", false)
mod:AddBoolOption("FrameClassColor", true, nil, function()
        mod:UpdateColors()
end)
mod:AddBoolOption("FrameUpwards", false, nil, function()
        mod:ChangeFrameOrientation()
end)
mod:AddButton(L.FrameGUIMoveMe, function() mod:CreateFrame() end, nil, 130, 20)

-- Stage One
mod:AddTimerLine(DBM_CORE_L.SCENARIO_STAGE:format(1))
local warnShamblingSoon                = mod:NewSoonAnnounce(70372, 2)
local warnShamblingHorror            = mod:NewSpellAnnounce(70372, 3)
local warnDrudgeGhouls                = mod:NewSpellAnnounce(70358, 2)
local warnShamblingEnrage            = mod:NewTargetNoFilterAnnounce(72143, 3, nil, "Tank|Healer|RemoveEnrage")
local warnNecroticPlague            = mod:NewTargetNoFilterAnnounce(70337, 3)
local warnNecroticPlagueJump        = mod:NewAnnounce("WarnNecroticPlagueJump", 4, 70337, nil, nil, nil, 70337)
local warnInfest                    = mod:NewCountAnnounce(70541, 3, nil, "Healer|RaidCooldown")
local warnTrapCast                    = mod:NewTargetDistanceAnnounce(73539, 4, nil, nil, nil, nil, nil, nil, true)

local specWarnNecroticPlague        = mod:NewSpecialWarningMoveAway(70337, nil, nil, nil, 1, 2)
local specWarnInfest                = mod:NewSpecialWarningCount(70541, nil, nil, nil, 1)
local specWarnTrap                    = mod:NewSpecialWarningYou(73539, nil, nil, nil, 3, 2, 3)
local yellTrap                        = mod:NewYellMe(73539)
local specWarnTrapNear                = mod:NewSpecialWarningClose(73539, nil, nil, nil, 3, 2, 3)
local specWarnEnrage                = mod:NewSpecialWarningSpell(72143, "Tank")
local specWarnEnrageLow                = mod:NewSpecialWarningSpell(28747, false)

local timerInfestCD                    = mod:NewCDCountTimer(21.2, 70541, nil, "Healer|RaidCooldown", nil, 5, nil, DBM_COMMON_L.HEALER_ICON, true)
local timerNecroticPlagueCleanse    = mod:NewTimer(5, "TimerNecroticPlagueCleanse", 70337, "Healer", nil, 5, DBM_COMMON_L.HEALER_ICON, nil, nil, nil, nil, nil, nil, 70337)
local timerNecroticPlagueCD            = mod:NewCDTimer(30, 70337, nil, nil, nil, 3, nil, DBM_COMMON_L.DISEASE_ICON, true)
local timerEnrageCD                    = mod:NewCDCountTimer("d20", 72143, nil, "Tank|RemoveEnrage", nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)
local timerShamblingHorror            = mod:NewNextTimer(60, 70372, nil, nil, nil, 1)
local timerDrudgeGhouls                = mod:NewNextTimer(30, 70358, nil, nil, nil, 1)
local timerTrapCD                    = mod:NewNextTimer(15.5, 73539, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON, nil, 1, 4)

mod:AddSetIconOption("NecroticPlagueIcon", 70337, true, 0, {1})
mod:AddSetIconOption("TrapIcon", 73539, true, 0, {7})
mod:AddArrowOption("TrapArrow", 73539, true)
mod:AddBoolOption("AnnouncePlagueStack", false, nil, nil, nil, nil, 70337)

-- Stage Two
mod:AddTimerLine(DBM_CORE_L.SCENARIO_STAGE:format(2))
local warnPhase2                    = mod:NewPhaseAnnounce(2, 2, nil, nil, nil, nil, nil, 2)
local valkyrGrabWarning                = mod:NewAnnounce("ValkyrWarning", 3, 71844, nil, nil, nil, 69037)
local warnDefileSoon                = mod:NewSoonCountAnnounce(72762, 3)
local warnSoulreaper                = mod:NewTargetCountAnnounce(69409, 4)
local warnDefileCast                = mod:NewTargetCountDistanceAnnounce(72762, 4, nil, nil, nil, nil, nil, nil, true)
local warnSummonValkyr                = mod:NewCountAnnounce(69037, 3, 71844)

local specWarnYouAreValkd            = mod:NewSpecialWarning("SpecWarnYouAreValkd", nil, nil, nil, 1, 2, nil, 71844, 69037)
local specWarnDefileCast            = mod:NewSpecialWarningMoveAway(72762, nil, nil, nil, 3, 2)
local yellDefile                    = mod:NewYellMe(72762)
local specWarnDefileNear            = mod:NewSpecialWarningClose(72762, nil, nil, nil, 1, 2)
local specWarnSoulreaper            = mod:NewSpecialWarningDefensive(69409, nil, nil, nil, 1, 2)
local specwarnSoulreaper            = mod:NewSpecialWarningTarget(69409, true)
local specWarnSoulreaperOtr            = mod:NewSpecialWarningTaunt(69409, false, nil, nil, 1, 2)
local specWarnValkyrLow                = mod:NewSpecialWarning("SpecWarnValkyrLow", nil, nil, nil, 1, 2, nil, 71844, 69037)

local timerSoulreaper                = mod:NewTargetTimer(5.1, 69409, nil, "Tank|Healer|TargetedCooldown")
local timerSoulreaperCD                = mod:NewCDCountTimer(30.5, 69409, nil, "Tank|Healer|TargetedCooldown", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerDefileCD                    = mod:NewCDCountTimer(32, 72762, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON, true, 1, 4)
local timerSummonValkyr                = mod:NewCDCountTimer(45.2, 69037, nil, nil, nil, 1, 71844, DBM_COMMON_L.DAMAGE_ICON, true, 2, 3)

mod:AddSetIconOption("DefileIcon", 72762, true, 0, {7})
mod:AddSetIconOption("ValkyrIcon", 69037, true, 5, {2, 3, 4})
mod:AddArrowOption("DefileArrow", 72762, true)
mod:AddBoolOption("AnnounceValkGrabs", false, nil, nil, nil, nil, 69037)

-- Stage Three
mod:AddTimerLine(DBM_CORE_L.SCENARIO_STAGE:format(3))
local warnPhase3                    = mod:NewPhaseAnnounce(3, 2, nil, nil, nil, nil, nil, 2)
local warnSummonVileSpirit            = mod:NewSpellAnnounce(70498, 2)
local warnHarvestSoul                = mod:NewTargetNoFilterAnnounce(68980, 3)
local warnRestoreSoul                = mod:NewCastAnnounce(73650, 2)

local specWarnHarvestSoul            = mod:NewSpecialWarningYou(68980, nil, nil, nil, 1, 2)
local specWarnHarvestSouls            = mod:NewSpecialWarningSpell(73654, nil, nil, nil, 1, 2, 3)

local timerHarvestSoul                = mod:NewTargetTimer(6, 68980)
local timerHarvestSoulCD            = mod:NewNextTimer(75, 68980, nil, nil, nil, 6)
local timerVileSpirit                = mod:NewNextTimer(30.5, 70498, nil, nil, nil, 1)
local timerRestoreSoul                = mod:NewCastTimer(40, 73650, nil, nil, nil, 6)
local timerRoleplay                    = mod:NewTimer(162, "TimerRoleplay", 72350, nil, nil, 6)

mod:AddSetIconOption("HarvestSoulIcon", 68980, false, 0, {5})

-- Intermission
mod:AddTimerLine(DBM_COMMON_L.INTERMISSION)
local warnRemorselessWinter            = mod:NewSpellAnnounce(68981, 3)
local warnQuake                        = mod:NewSpellAnnounce(72262, 4)
local warnRagingSpirit                = mod:NewTargetNoFilterAnnounce(69200, 3)
local warnIceSpheresTarget            = mod:NewTargetAnnounce(69103, 3, 69712, nil, 69090)
local warnPhase2Soon                = mod:NewPrePhaseAnnounce(2)
local warnPhase3Soon                = mod:NewPrePhaseAnnounce(3)

local specWarnRagingSpirit            = mod:NewSpecialWarningYou(69200, nil, nil, nil, 1, 2)
local specWarnIceSpheresYou            = mod:NewSpecialWarningMoveAway(69103, nil, 69090, nil, 1, 2)
local specWarnGTFO                    = mod:NewSpecialWarningGTFO(68983, nil, nil, nil, 1, 8)
local timerPhaseTransition            = mod:NewTimer(62.5, "PhaseTransition", 72262, nil, nil, 6)
local timerRagingSpiritCD            = mod:NewNextCountTimer(22.6, 69200, nil, nil, nil, 1)
local timerSoulShriekCD                = mod:NewVarTimer("v12-15", 69242, nil, nil, nil, 1)
mod:AddRangeFrameOption(8, 72133)
mod:AddSetIconOption("RagingSpiritIcon", 69200, false, 0, {6})

-- P1 variables
mod.vb.warned_preP2 = false
mod.vb.infestCount = 0
-- Intermission variables
mod.vb.ragingSpiritCount = 0
-- P2 variables
mod.vb.warned_preP3 = false
mod.vb.defileCount = 0
mod.vb.soulReaperCount = 0
mod.vb.valkyrWaveCount = 0
mod.vb.valkIcon = 2
local shamblingHorrorsGUIDs = {}
local iceSpheresGUIDs = {}
local ragingSpiritsGUIDs = {}
local warnedValkyrGUIDs = {}
local valkyrTargets = {}
local plagueHop = DBM:GetSpellInfo(70338)
local spellnameSummonValkyr = DBM:GetSpellInfo(69037)
local spellnameSummonValkyrPeriodic = DBM:GetSpellInfo(74361)
local plagueExpires = {}
local grabIcon = 2
local warnedAchievement = false
local lastPlague

local function RemoveImmunes(self)
    if self.Options.RemoveImmunes then
        CancelUnitBuff("player", (GetSpellInfo(10278)))
        CancelUnitBuff("player", (GetSpellInfo(642)))
        CancelUnitBuff("player", (GetSpellInfo(45438)))
        CancelUnitBuff("player", (GetSpellInfo(19752)))
    end
end

local function NextPhase(self, delay)
    self.vb.infestCount = 0
    self.vb.defileCount = 0
    self.vb.valkyrWaveCount = 0
    self.vb.soulReaperCount = 0
    if self.vb.phase == 1 then
        berserkTimer:Start(-delay)
        warnShamblingSoon:Schedule(15-delay)
        timerShamblingHorror:Start(20-delay)
        timerDrudgeGhouls:Start(10-delay)
        if self:IsHeroic() then
            timerTrapCD:Start(-delay)
        end
        timerNecroticPlagueCD:Start(-delay)
        timerInfestCD:Start(5.0-delay, self.vb.infestCount+1)
    elseif self.vb.phase == 2 then
        warnPhase2:Show()
        if self.Options.ShowFrame then
            self:CreateFrame()
        end
        timerSummonValkyr:Start(17, self.vb.valkyrWaveCount+1)
        timerSoulreaperCD:Start(40, self.vb.soulReaperCount+1)
        timerDefileCD:Start(37.5, self.vb.defileCount+1)
        timerInfestCD:Start(12.2, self.vb.infestCount+1)
        warnDefileSoon:Schedule(33, self.vb.defileCount+1)
        self:RegisterShortTermEvents(
            "UNIT_ENTERING_VEHICLE",
            "UNIT_EXITING_VEHICLE"
        )
    elseif self.vb.phase == 3 then
        warnPhase3:Show()
        timerVileSpirit:Start(17)
        if timerDefileCD:GetRemaining() > 0 then
            local remDefile = timerDefileCD:GetRemaining()
            if remDefile > 5 then
                warnDefileSoon:Schedule(remDefile-5, self.vb.defileCount+1)
            else
                warnDefileSoon:Show(self.vb.defileCount+1)
            end
        end
        timerHarvestSoulCD:Start(13.6)
    end
end
local function leftFrostmourne(self)
    timerHarvestSoulCD:Start(58.72)
    timerDefileCD:Start(1.5, self.vb.defileCount+1)
    warnDefileSoon:Show(self.vb.defileCount+1)
    timerSoulreaperCD:Start(3.5, self.vb.soulReaperCount+1)
    timerVileSpirit:Start(7.81)
end
local function RestoreWipeTime(self)
    self:SetWipeTime(5)
end
function mod:OnCombatStart(delay)
    self:DestroyFrame()
    self:SetStage(1)
    self.vb.valkIcon = 2
    self.vb.warned_preP2 = false
    self.vb.warned_preP3 = false
    self.vb.ragingSpiritCount = 0
    NextPhase(self, delay)
    table.wipe(shamblingHorrorsGUIDs)
    table.wipe(iceSpheresGUIDs)
    table.wipe(ragingSpiritsGUIDs)
    table.wipe(warnedValkyrGUIDs)
    table.wipe(plagueExpires)
end
function mod:OnCombatEnd()
    self:UnregisterShortTermEvents()
    self:DestroyFrame()
    if self.Options.RangeFrame then
        DBM.RangeCheck:Hide()
    end
end
function mod:DefileTarget(targetname, uId)
    if not targetname and not uId then return end
    if self.Options.DefileIcon then
        self:SetIcon(targetname, 7, 4)
    end
    if targetname == UnitName("player") then
        specWarnDefileCast:Show()
        yellDefile:Yell()
    elseif self:CheckNearby(11, targetname) then
        specWarnDefileNear:Show(targetname)
    end
    warnDefileCast:Show(self.vb.defileCount, targetname, DBM.RangeCheck:GetDistance(uId))
    if self.Options.DefileArrow and uId and UnitExists(uId) then
        local x, y = GetPlayerMapPosition(uId)
        if x == 0 and y == 0 then
            SetMapToCurrentZone()
            x, y = GetPlayerMapPosition(uId)
        end
        DBM.Arrow:ShowRunAway(x, y, 10, 5)
    end
end
function mod:TrapTarget(targetname, uId)
    if not targetname and not uId then return end
    if self.Options.TrapIcon then
        self:SetIcon(targetname, 7, 4)
    end
    if targetname == UnitName("player") then
        specWarnTrap:Show()
        yellTrap:Yell()
    elseif self:CheckNearby(15, targetname) then
        specWarnTrapNear:Show(targetname)
    end
    warnTrapCast:Show(targetname, DBM.RangeCheck:GetDistance(uId))
    if self.Options.TrapArrow and uId and UnitExists(uId) then
        local x, y = GetPlayerMapPosition(uId)
        if x == 0 and y == 0 then
            SetMapToCurrentZone()
            x, y = GetPlayerMapPosition(uId)
        end
        DBM.Arrow:ShowRunAway(x, y, 10, 5)
    end
end
function mod:SPELL_CAST_START(args)
    local spellId = args.spellId
    if args:IsSpellID(68981, 74270, 74271, 74272) or args:IsSpellID(72259, 74273, 74274, 74275) then
        self:SetStage(self.vb.phase + 0.5)
        self.vb.ragingSpiritCount = 1
        warnRemorselessWinter:Show()
        timerPhaseTransition:Start()
        if self.vb.phase == 1.5 then
            timerRagingSpiritCD:Start(3.0, self.vb.ragingSpiritCount)
        else
            timerRagingSpiritCD:Start(5.0, self.vb.ragingSpiritCount)
        end
        warnShamblingSoon:Cancel()
        timerShamblingHorror:Cancel()
        timerDrudgeGhouls:Cancel()
        timerSummonValkyr:Cancel()
        timerInfestCD:Cancel()
        timerNecroticPlagueCD:Cancel()
        timerTrapCD:Cancel()
        warnDefileSoon:Cancel()
        self:RegisterShortTermEvents(
            "UPDATE_MOUSEOVER_UNIT",
            "UNIT_TARGET_UNFILTERED"
        )
        self:DestroyFrame()
        if self.Options.RangeFrame then
            DBM.RangeCheck:Show(8)
        end
    elseif args:IsSpellID(72143, 72146, 72147, 72148) then
        local shamblingCount = DBM:tIndexOf(shamblingHorrorsGUIDs, args.sourceGUID)
        warnShamblingEnrage:Show(args.sourceName)
        specWarnEnrage:Show()
        timerEnrageCD:Stop(shamblingCount, args.sourceGUID)
        timerEnrageCD:Unschedule(nil, shamblingCount, args.sourceGUID)
        timerEnrageCD:Start(nil, shamblingCount, args.sourceGUID)
        timerEnrageCD:Schedule(25, nil, shamblingCount, args.sourceGUID)
    elseif spellId == 72262 then
        self.vb.ragingSpiritCount = 0
        warnQuake:Show()
        timerRagingSpiritCD:Cancel()
        self:SetStage(self.vb.phase + 0.5)
        self:UnregisterShortTermEvents()
        NextPhase(self)
        if self.Options.RangeFrame then
            DBM.RangeCheck:Hide()
        end
    elseif spellId == 70358 then
        warnDrudgeGhouls:Show()
        timerDrudgeGhouls:Start()
    elseif spellId == 70498 then
        warnSummonVileSpirit:Show()
        timerVileSpirit:Start()
    elseif args:IsSpellID(70541, 73779, 73780, 73781) then
        self.vb.infestCount = self.vb.infestCount + 1
        warnInfest:Show(self.vb.infestCount)
        specWarnInfest:Show(self.vb.infestCount)
        timerInfestCD:Start(nil, self.vb.infestCount+1)
    elseif spellId == 72762 then
        self.vb.defileCount = self.vb.defileCount + 1
        self:BossTargetScanner(36597, "DefileTarget", 0.05, 10)
        warnDefileSoon:Cancel()
        warnDefileSoon:Schedule(27, self.vb.defileCount+1)
        timerDefileCD:Start(nil, self.vb.defileCount+1)
    elseif spellId == 73539 then
        self:BossTargetScanner(36597, "TrapTarget", 0.05, 8)
        timerTrapCD:Start()
    elseif spellId == 73650 then
        warnRestoreSoul:Show()
        timerRestoreSoul:Start()
        self:Schedule(40, leftFrostmourne, self)
        if self.Options.RemoveImmunes then
            self:Schedule(39.99, RemoveImmunes, self)
        end
    elseif spellId == 72350 then
        self:SetWipeTime(190)
        self:Stop()
        timerRoleplay:Start()
    elseif args:IsSpellID(69242, 73800, 73801, 73802) then
        timerSoulShriekCD:Start(args.sourceGUID)
    end
end
function mod:SPELL_CAST_SUCCESS(args)
    local spellId = args.spellId
    if args:IsSpellID(70337, 73912, 73913, 73914) then
        lastPlague = args.destName
        warnNecroticPlague:Show(lastPlague)
        timerNecroticPlagueCD:Start()
        timerNecroticPlagueCleanse:Start()
        if args:IsPlayer() then
            specWarnNecroticPlague:Show()
        end
        if self.Options.NecroticPlagueIcon then
            self:SetIcon(lastPlague, 4, 5)
        end
    elseif args:IsSpellID(69409, 73797, 73798, 73799) then
        self.vb.soulReaperCount = self.vb.soulReaperCount + 1
        timerSoulreaperCD:Cancel()
        warnSoulreaper:Show(self.vb.soulReaperCount, args.destName)
        specwarnSoulreaper:Show(args.destName)
        timerSoulreaper:Start(args.destName)
        timerSoulreaperCD:Start(nil, self.vb.soulReaperCount+1)
        if args:IsPlayer() then
            specWarnSoulreaper:Show()
        else
            specWarnSoulreaperOtr:Show(args.destName)
        end
    elseif spellId == 69200 then
        self.vb.ragingSpiritCount = self.vb.ragingSpiritCount + 1
        tinsert(ragingSpiritsGUIDs, "unknownSpiritGUID")
        timerSoulShriekCD:Start("v18-20", "unknownSpiritGUID")
        if args:IsPlayer() then
            specWarnRagingSpirit:Show()
        else
            warnRagingSpirit:Show(args.destName)
        end
        if self.vb.phase == 1.5 then
            timerRagingSpiritCD:Start(22.6, self.vb.ragingSpiritCount)
        else
            timerRagingSpiritCD:Start(18.4, self.vb.ragingSpiritCount)
        end
        if self.Options.RagingSpiritIcon then
            self:SetIcon(args.destName, 6, 5)
        end
    elseif args:IsSpellID(68980, 74325, 74326, 74327) then
        timerHarvestSoul:Start(args.destName)
        timerHarvestSoulCD:Start()
        if args:IsPlayer() then
            specWarnHarvestSoul:Show()
        else
            warnHarvestSoul:Show(args.destName)
        end
        if self.Options.HarvestSoulIcon then
            self:SetIcon(args.destName, 5, 5)
        end
    elseif args:IsSpellID(73654, 74295, 74296, 74297) then
        specWarnHarvestSouls:Show()
        timerVileSpirit:Cancel()
        timerSoulreaperCD:Cancel()
        timerDefileCD:Cancel()
        warnDefileSoon:Cancel()
        if self.Options.RangeFrame then
            DBM.RangeCheck:Hide()
        end
        self:SetWipeTime(50)
        self:Schedule(50, RestoreWipeTime, self)
    end
end
function mod:SPELL_DISPEL(args)
    local extraSpellId = args.extraSpellId
    if type(extraSpellId) == "number" and (extraSpellId == 70337 or extraSpellId == 73912 or extraSpellId == 73913 or extraSpellId == 73914 or extraSpellId == 70338 or extraSpellId == 73785 or extraSpellId == 73786 or extraSpellId == 73787) then
        if self.Options.NecroticPlagueIcon then
            self:SetIcon(args.destName, 0)
        end
    end
end
function mod:SPELL_AURA_APPLIED(args)
    local spellId = args.spellId
    if spellId == 28747 then
        specWarnEnrageLow:Show()
    elseif args:IsSpellID(72754, 73708, 73709, 73710) and args:IsPlayer() and self:AntiSpam(2, 1) then
        specWarnGTFO:Show(args.spellName)
    end
end
function mod:SPELL_AURA_APPLIED_DOSE(args)
    if args:IsSpellID(70338, 73785, 73786, 73787) then
        if self.Options.AnnouncePlagueStack and DBM:GetRaidRank() > 0 then
            if args.amount % 10 == 0 or (args.amount >= 10 and args.amount % 5 == 0) then
                SendChatMessage(L.PlagueStackWarning:format(args.destName, (args.amount or 1)), "RAID")
            elseif (args.amount or 1) >= 30 and not warnedAchievement then
                SendChatMessage(L.AchievementCompleted:format(args.destName, (args.amount or 1)), "RAID_WARNING")
                warnedAchievement = true
            end
        end
    end
end
function mod:SPELL_SUMMON(args)
    local spellId = args.spellId
    if spellId == 69037 then
        if self.Options.ShowFrame then
            self:CreateFrame()
        end
        if self.Options.ValkyrIcon then
            self:ScanForMobs(args.destGUID, 2, self.vb.valkIcon, 1, nil, 12, "ValkyrIcon")
        end
        self.vb.valkIcon = self.vb.valkIcon + 1
    elseif spellId == 70372 then
        tinsert(shamblingHorrorsGUIDs, args.destGUID)
        local shamblingCount = DBM:tIndexOf(shamblingHorrorsGUIDs, args.destGUID)
        warnShamblingSoon:Cancel()
        warnShamblingHorror:Show()
        warnShamblingSoon:Schedule(55)
        timerShamblingHorror:Start()
        timerEnrageCD:Start(12.3, shamblingCount, args.destGUID)
        timerEnrageCD:Schedule(12.3+2, nil, shamblingCount, args.destGUID)
    end
end
function mod:SPELL_DAMAGE(_, _, _, destGUID, _, _, spellId, spellName)
    if (spellId == 68983 or spellId == 73791 or spellId == 73792 or spellId == 73793) and destGUID == UnitGUID("player") and self:AntiSpam(2, 3) then
        specWarnGTFO:Show(spellName)
    end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE
function mod:UNIT_HEALTH_UNFILTERED(uId)
    if not uId or not UnitExists(uId) then return end
    local cid = self:GetUnitCreatureId(uId)
    local maxHP = UnitHealthMax(uId)
    if not maxHP or maxHP == 0 then return end
    if self:IsHeroic() and cid == 36609 and UnitHealth(uId) / maxHP <= 0.55 and not warnedValkyrGUIDs[UnitGUID(uId)] then
        warnedValkyrGUIDs[UnitGUID(uId)] = true
        specWarnValkyrLow:Show()
    end
    if self.vb.phase == 1 and not self.vb.warned_preP2 and cid == 36597 and UnitHealth(uId) / maxHP <= 0.73 then
        self.vb.warned_preP2 = true
        warnPhase2Soon:Show()
    elseif self.vb.phase == 2 and not self.vb.warned_preP3 and cid == 36597 and UnitHealth(uId) / maxHP <= 0.43 then
        self.vb.warned_preP3 = true
        warnPhase3Soon:Show()
    end
end
function mod:CHAT_MSG_MONSTER_YELL(msg)
    if msg == L.LKPull or msg:find(L.LKPull) then
        self:SendSync("CombatStart")
        if self.Options.ShowFrame then
            self:CreateFrame()
        end
    end
end
function mod:UNIT_DIED(args)
    local cid = self:GetCIDFromGUID(args.destGUID)
    if cid == 37698 then
        local shamblingCount = DBM:tIndexOf(shamblingHorrorsGUIDs, args.sourceGUID)
        timerEnrageCD:Stop(shamblingCount, args.sourceGUID)
        timerEnrageCD:Unschedule(nil, shamblingCount, args.sourceGUID)
    elseif cid == 36701 then
        timerSoulShriekCD:Cancel(args.sourceGUID)
    end
end
function mod:UNIT_AURA_UNFILTERED(uId)
    if not uId or not UnitExists(uId) then return end
    local name = DBM:GetUnitFullName(uId)
    if (not name) or (name == lastPlague) then return end
    local _, _, _, _, _, _, expires, _, _, _, spellId = DBM:UnitDebuff(uId, plagueHop)
    if not spellId or not expires then return end
    if (spellId == 73787 or spellId == 70338 or spellId == 73785 or spellId == 73786) and expires > 0 and not plagueExpires[expires] then
        plagueExpires[expires] = true
        warnNecroticPlagueJump:Show(name)
        timerNecroticPlagueCleanse:Restart()
        if name == UnitName("player") and not mod:IsTank() then
            specWarnNecroticPlague:Show()
        end
        if self.Options.NecroticPlagueIcon then
            self:SetIcon(uId, 4, 5)
        end
    end
end
function mod:UNIT_ENTERING_VEHICLE(uId)
    if not uId or not UnitExists(uId) then return end
    local unitName = UnitName(uId)
    if unitName and UnitInVehicle(uId) and not valkyrTargets[unitName] then
        valkyrGrabWarning:Show(DBM:GetUnitRoleIcon(uId), unitName, DBM:IconNumToTexture(grabIcon))
        valkyrTargets[unitName] = true
        local raidIndex = UnitInRaid(uId)
        if raidIndex then
            local name, _, subgroup, _, _, fileName = GetRaidRosterInfo(raidIndex + 1)
            if name == unitName then
                self:AddEntry(name, subgroup or 0, fileName, grabIcon)
            end
        end
        if UnitIsUnit(uId, "player") then
            specWarnYouAreValkd:Show()
        end
        if DBM:IsInGroup() and self.Options.AnnounceValkGrabs and DBM:GetRaidRank() > 1 then
            local channel = (IsInRaid() and "RAID") or "PARTY"
            if self.Options.ValkyrIcon then
                SendChatMessage(L.ValkGrabbedIcon:format(grabIcon, unitName), channel)
            else
                SendChatMessage(L.ValkGrabbed:format(unitName), channel)
            end
        end
        grabIcon = grabIcon + 1
    end
end
function mod:UNIT_EXITING_VEHICLE(uId)
    if not uId or not UnitExists(uId) then return end
    local unitName = UnitName(uId)
    if unitName and valkyrTargets[unitName] then
        valkyrTargets[unitName] = nil
        self:RemoveEntry(unitName)
    end
end
function mod:UNIT_SPELLCAST_SUCCEEDED_UNFILTERED(_, spellName)
    if (spellName == spellnameSummonValkyrPeriodic or spellName == spellnameSummonValkyr) and self:AntiSpam(5, 4) then
        table.wipe(valkyrTargets)
        grabIcon = 2
        self.vb.valkIcon = 2
        self.vb.valkyrWaveCount = self.vb.valkyrWaveCount + 1
        warnSummonValkyr:Show(self.vb.valkyrWaveCount)
        timerSummonValkyr:Start(nil, self.vb.valkyrWaveCount+1)
    end
end
function mod:UPDATE_MOUSEOVER_UNIT()
    if not UnitExists("mouseover") then return end
    if DBM:GetUnitCreatureId("mouseover") == 36633 then
        local sphereGUID = UnitGUID("mouseover")
        local sphereTarget = UnitName("mouseovertarget")
        if sphereGUID and sphereTarget and not iceSpheresGUIDs[sphereGUID] then
            local sphereString = ("%s\t%s"):format(sphereTarget, sphereGUID)
            self:SendSync("SphereTarget", sphereString)
        end
    elseif DBM:GetUnitCreatureId("mouseover") == 36701 then
        local spiritGUID = UnitGUID("mouseover")
        if spiritGUID and not tContains(ragingSpiritsGUIDs, spiritGUID) then
            local spiritIndex = DBM:tIndexOf(ragingSpiritsGUIDs, "unknownSpiritGUID")
            if spiritIndex then
                ragingSpiritsGUIDs[spiritIndex] = spiritGUID
                local totalTime = "v18-20"
                local elapsedTime = timerSoulShriekCD:GetTime("unknownSpiritGUID")
                timerSoulShriekCD:Cancel("unknownSpiritGUID")
                timerSoulShriekCD:Update(elapsedTime, totalTime, spiritGUID)
            end
        end
    end
end
function mod:UNIT_TARGET_UNFILTERED(uId)
    if not uId or not UnitExists(uId.."target") then return end
    if DBM:GetUnitCreatureId(uId.."target") == 36633 then
        local sphereGUID = UnitGUID(uId.."target")
        local sphereTarget = UnitName(uId.."targettarget")
        if sphereGUID and sphereTarget and not iceSpheresGUIDs[sphereGUID] then
            iceSpheresGUIDs[sphereGUID] = sphereTarget
            warnIceSpheresTarget:Show(sphereTarget)
            if sphereTarget == UnitName("player") then
                specWarnIceSpheresYou:Show()
            end
        end
    elseif DBM:GetUnitCreatureId(uId.."target") == 36701 then
        local spiritGUID = UnitGUID(uId.."target")
        if spiritGUID and not tContains(ragingSpiritsGUIDs, spiritGUID) then
            local spiritIndex = DBM:tIndexOf(ragingSpiritsGUIDs, "unknownSpiritGUID")
            if spiritIndex then
                ragingSpiritsGUIDs[spiritIndex] = spiritGUID
                local totalTime = "v18-20"
                local elapsedTime = timerSoulShriekCD:GetTime("unknownSpiritGUID")
                timerSoulShriekCD:Cancel("unknownSpiritGUID")
                timerSoulShriekCD:Update(elapsedTime, totalTime, spiritGUID)
            end
        end
    end
end
function mod:OnSync(msg, target)
    if msg == "CombatStart" then
        timerCombatStart:Start()
    elseif msg == "SphereTarget" then
        local sphereTarget, sphereGUID = strsplit("\t", target)
        if sphereTarget and sphereGUID and not iceSpheresGUIDs[sphereGUID] then
            iceSpheresGUIDs[sphereGUID] = sphereTarget
            warnIceSpheresTarget:Show(sphereTarget)
            if sphereTarget == UnitName("player") then
                specWarnIceSpheresYou:Show()
            end
        end
    end
end

