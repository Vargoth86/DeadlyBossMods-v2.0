local mod    = DBM:NewMod("Putricide", "DBM-Icecrown", 2)
local L        = mod:GetLocalizedStrings()

local select = select

mod:SetRevision("20251101211532")
mod:SetCreatureID(36678)
mod:SetEncounterID(851)
mod:SetUsedIcons(1, 2, 3, 4)
mod:SetHotfixNoticeRev(20240611000000)
mod:SetMinSyncRevision(20220908000000)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
    "SPELL_CAST_START 70351 71966 71967 71968 71617 72842 72843 72851 72852 71621 72850 70672 72455 72832 72833 73121 73122 73120 71893",
    "SPELL_CAST_SUCCESS 70341 71255 72855 72856 70911 72615 72295 74280 74281",
    "SPELL_AURA_APPLIED 70447 72836 72837 72838 70672 72455 72832 72833 72451 72463 72671 72672 70542 70539 72457 72875 72876 70352 74118 70353 74119 72855 72856 70911",
    "SPELL_AURA_APPLIED_DOSE 72451 72463 72671 72672 70542",
    "SPELL_AURA_REFRESH 70539 72457 72875 72876 70542",
    "SPELL_AURA_REMOVED 70447 72836 72837 72838 70672 72455 72832 72833 72855 72856 70911 71615 70539 72457 72875 72876 70542",
    "SPELL_SUMMON 70342",
    "CHAT_MSG_MONSTER_YELL",
    "UNIT_HEALTH_UNFILTERED"
)

local myRealm = select(3, DBM:GetMyPlayerInfo())

-- General
local berserkTimer                    = mod:NewBerserkTimer((myRealm == "Lordaeron" or myRealm == "Frostmourne") and (mod:IsDifficulty("normal10") and 437.5 or mod:IsDifficulty("normal25") and 450 or 480) or 600)

-- buffs from "Drink Me"
local timerMutatedSlash                = mod:NewTargetTimer(20, 70542, nil, false, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerRegurgitatedOoze            = mod:NewTargetTimer(20, 70539, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

-- Stage One
mod:AddTimerLine(DBM_CORE_L.SCENARIO_STAGE:format(1)..": 100% – 80%")
local warnSlimePuddle                = mod:NewSpellAnnounce(70341, 2)
local warnUnstableExperimentSoon    = mod:NewSoonAnnounce(70351, 3)
local warnUnstableExperiment        = mod:NewSpellAnnounce(70351, 4)
local warnVolatileOozeAdhesive        = mod:NewTargetNoFilterAnnounce(70447, 3)
local warnGaseousBloat                = mod:NewTargetNoFilterAnnounce(70672, 3)
local warnUnboundPlague                = mod:NewTargetNoFilterAnnounce(70911, 3, nil, false, nil, nil, nil, true)

local specWarnVolatileOozeAdhesive    = mod:NewSpecialWarningYou(70447, nil, nil, nil, 1, 2)
local specWarnVolatileOozeAdhesiveT    = mod:NewSpecialWarningMoveTo(70447, nil, nil, nil, 1, 2)
local specWarnGaseousBloat            = mod:NewSpecialWarningRun(70672, nil, nil, nil, 4, 2)
local specWarnGaseousBloatCast        = mod:NewSpecialWarningMove(72833, nil, nil, nil, 1, 2)
local specWarnUnboundPlague            = mod:NewSpecialWarningYou(70911, nil, nil, nil, 1, 2, 3)
local yellUnboundPlague                = mod:NewYellMe(70911, false)

local timerGaseousBloat                = mod:NewTargetTimer(20, 70672, nil, nil, nil, 3)
local timerGaseousBloatCast            = mod:NewCastTimer(3, 70672, nil, nil, nil, 3)
local timerSlimePuddleCD            = mod:NewCDTimer(36.5, 70341, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerUnstableExperimentCD        = mod:NewCDTimer(35, 70351, nil, nil, nil, 1, nil, DBM_COMMON_L.DEADLY_ICON, true)
local timerUnboundPlagueCD            = mod:NewNextTimer(90, 70911, nil, nil, nil, 3, nil, DBM_COMMON_L.HEROIC_ICON)
local timerUnboundPlague            = mod:NewBuffActiveTimer(12, 70911, nil, nil, nil, 3)

local soundSlimePuddle                = mod:NewSound(70341)

mod:AddSetIconOption("OozeAdhesiveIcon", 70447, true, 0, {4})
mod:AddSetIconOption("GaseousBloatIcon", 70672, true, 0, {2})
mod:AddSetIconOption("UnboundPlagueIcon", 70911, true, 0, {3})

-- Stage Two
mod:AddTimerLine(DBM_CORE_L.SCENARIO_STAGE:format(2)..": 80% – 35%")
local warnPhase2                    = mod:NewPhaseAnnounce(2, 2, nil, nil, nil, nil, nil, 2)
local warnChokingGasBombSoon        = mod:NewPreWarnAnnounce(71255, 5, 3, nil, "Melee")
local warnChokingGasBomb            = mod:NewSpellAnnounce(71255, 3, nil, "Melee")

local specWarnChokingGasBomb        = mod:NewSpecialWarningMove(71255, "Melee", nil, nil, 1, 2)
local specWarnMalleableGooCast        = mod:NewSpecialWarningSpell(72295, "Ranged", nil, nil, 2, 2)

local timerChokingGasBombCD            = mod:NewCDTimer(35.2, 71255, nil, nil, nil, 3, nil, nil, true)
local timerChokingGasBombExplosion    = mod:NewCastTimer(12, 71279, nil, nil, nil, 2)
local timerMalleableGooCD            = mod:NewNextTimer(20, 72295, nil, nil, nil, 3)

local soundSpecWarnMalleableGoo        = mod:NewSound(72295, nil, "Ranged")
local soundMalleableGooSoon            = mod:NewSoundSoon(72295, nil, "Ranged")
local soundSpecWarnChokingGasBomb    = mod:NewSound(71255, nil, "Melee")
local soundChokingGasSoon            = mod:NewSoundSoon(71255, nil, "Melee")

-- Stage Three
mod:AddTimerLine(DBM_CORE_L.SCENARIO_STAGE:format(3)..": 35% – 0%")
local warnPhase3                    = mod:NewPhaseAnnounce(3, 2, nil, nil, nil, nil, nil, 2)
local warnMutatedPlague                = mod:NewStackAnnounce(72451, 3, nil, "Tank|Healer|RemoveEnrage")

local timerMutatedPlagueCD            = mod:NewCDTimer(10, 72451, nil, "Tank|Healer|RemoveEnrage", nil, 5, nil, DBM_COMMON_L.TANK_ICON)

-- Intermission
mod:AddTimerLine(DBM_COMMON_L.INTERMISSION)
local warnPhase2Soon                = mod:NewPrePhaseAnnounce(2)
local warnPhase3Soon                = mod:NewPrePhaseAnnounce(3)
local warnTearGas                    = mod:NewSpellAnnounce(71617, 2)
local warnVolatileExperiment        = mod:NewSpellAnnounce(72843, 4)
local warnReengage                    = mod:NewAnnounce("WarnReengage", 6, 1180)

local specWarnOozeVariable            = mod:NewSpecialWarningYou(70352, nil, nil, nil, nil, nil, 3)
local specWarnGasVariable            = mod:NewSpecialWarningYou(70353, nil, nil, nil, nil, nil, 3)

local timerNextPhase                = mod:NewPhaseTimer(30)
local timerReengage                    = mod:NewTimer(20, "TimerReengage", 1180, nil, nil, 6)

mod:GroupSpells(71255, 71279)

local redOozeGUIDsCasts = {}
local firstIntermisisonUnboundElapsed = 0
mod.vb.warned_preP2 = false
mod.vb.warned_preP3 = false
mod.vb.unboundCount = 0

local function NextPhase(self)
    self:SetStage(self.vb.phase + 0.5)
    if self.vb.phase == 2 then
        warnPhase2:Show()
        warnPhase2:Play("ptwo")
        timerUnstableExperimentCD:Start(30)
        warnUnstableExperimentSoon:Schedule(25)
        timerMalleableGooCD:Start(15)
        soundMalleableGooSoon:Schedule(15-3, "Interface\\AddOns\\DBM-Core\\sounds\\RaidAbilities\\malleable_soon.mp3")
        timerChokingGasBombCD:Start(25)
        soundChokingGasSoon:Schedule(25-3, "Interface\\AddOns\\DBM-Core\\sounds\\RaidAbilities\\choking_soon.mp3")
        warnChokingGasBombSoon:Schedule(25-5)
    elseif self.vb.phase == 3 then
        warnPhase3:Show()
        warnPhase3:Play("pthree")
    end
end

function mod:OnCombatStart(delay)
    self:SetStage(1)
    berserkTimer:Start(-delay)
    timerSlimePuddleCD:Start(10-delay)
    timerUnstableExperimentCD:Start(30-delay)
    warnUnstableExperimentSoon:Schedule(25-delay)
    table.wipe(redOozeGUIDsCasts)
    firstIntermisisonUnboundElapsed = 0
    self.vb.warned_preP2 = false
    self.vb.warned_preP3 = false
    self.vb.unboundCount = 0
    if self:IsHeroic() then
        timerUnboundPlagueCD:Start(20-delay)
    end
end

function mod:SPELL_CAST_START(args)
    local spellId = args.spellId
    if args:IsSpellID(70351, 71966, 71967, 71968) then
        warnUnstableExperimentSoon:Cancel()
        warnUnstableExperiment:Show()
        timerUnstableExperimentCD:Start()
        warnUnstableExperimentSoon:Schedule(30)
    elseif spellId == 71617 then
        self:SetStage(self.vb.phase + 0.5)
        warnTearGas:Show()
        local puddleElapsed = timerSlimePuddleCD:GetTime()
        timerSlimePuddleCD:Update(puddleElapsed, 59)
        if self.vb.phase == 2.5 then
            local gooElapsed = timerMalleableGooCD:GetTime()
            timerMalleableGooCD:Update(gooElapsed, 44)
            soundMalleableGooSoon:Schedule(44-gooElapsed-3, "Interface\\AddOns\\DBM-Core\\sounds\\RaidAbilities\\malleable_soon.mp3")
            local chokingElapsed = timerChokingGasBombCD:GetTime()
            timerChokingGasBombCD:Update(chokingElapsed, 59)
            soundChokingGasSoon:Schedule(59-chokingElapsed-3, "Interface\\AddOns\\DBM-Core\\sounds\\RaidAbilities\\choking_soon.mp3")
            warnChokingGasBombSoon:Schedule(59-chokingElapsed-5)
        end
    elseif args:IsSpellID(72842, 72843) then
        self:SetStage(self.vb.phase + 0.5)
        warnVolatileExperiment:Show()
        warnUnstableExperimentSoon:Cancel()
        timerUnstableExperimentCD:Cancel()
        local puddleElapsed = timerSlimePuddleCD:GetTime()
        local puddleMaxTimePerDifficulty = self:IsDifficulty("heroic25") and 68 or self:IsDifficulty("heroic10") and 78 or 59
        timerSlimePuddleCD:Update(puddleElapsed, puddleMaxTimePerDifficulty)
        local unboundElapsed = timerUnboundPlagueCD:GetTime()
        if self.vb.phase == 1.5 then
            firstIntermisisonUnboundElapsed = unboundElapsed
            timerUnboundPlagueCD:Update(unboundElapsed, 130)
        elseif self.vb.phase == 2.5 then
            if self.vb.unboundCount == 1 then
                timerUnboundPlagueCD:Update(firstIntermisisonUnboundElapsed, 170)
            else
                timerUnboundPlagueCD:Update(unboundElapsed, 130)
            end
            local gooElapsed = timerMalleableGooCD:GetTime()
            local gooMaxTimePerDifficulty = self:IsDifficulty("heroic25") and 60 or self:IsDifficulty("heroic10") and 70 or 44
            timerMalleableGooCD:Update(gooElapsed, gooMaxTimePerDifficulty)
            soundMalleableGooSoon:Schedule(gooMaxTimePerDifficulty-gooElapsed-3, "Interface\\AddOns\\DBM-Core\\sounds\\RaidAbilities\\malleable_soon.mp3")
            local chokingElapsed = timerChokingGasBombCD:GetTime()
            local chokingMaxTimePerDifficulty = self:IsDifficulty("heroic25") and 75 or self:IsDifficulty("heroic10") and 85 or 59
            timerChokingGasBombCD:Update(chokingElapsed, chokingMaxTimePerDifficulty)
            soundChokingGasSoon:Schedule(chokingMaxTimePerDifficulty-chokingElapsed-3, "Interface\AddOns\DBM-Core\sounds\RaidAbilities\choking_soon.mp3")
            warnChokingGasBombSoon:Schedule(chokingMaxTimePerDifficulty-chokingElapsed-5)
        end
    elseif args:IsSpellID(72851, 72852, 71621, 72850) then
        local castTime = self:IsHeroic() and 30 or 4
        warnUnstableExperimentSoon:Cancel()
        timerUnstableExperimentCD:Cancel()
        timerNextPhase:Start(castTime)
        self:Schedule(castTime, NextPhase, self)
        if self:IsHeroic() then
            self:RegisterShortTermEvents(
                "UNIT_TARGET_UNFILTERED"
            )
        end
    elseif args:IsSpellID(70672, 72455, 72832, 72833) then
        timerGaseousBloatCast:Start(args.sourceGUID)
        if not redOozeGUIDsCasts[args.sourceGUID] then
            redOozeGUIDsCasts[args.sourceGUID] = 1
        else
            redOozeGUIDsCasts[args.sourceGUID] = redOozeGUIDsCasts[args.sourceGUID] + 1
        end
        if redOozeGUIDsCasts[args.sourceGUID] > 1 then
            specWarnGaseousBloatCast:Show()
            specWarnGaseousBloatCast:Play("targetchange")
        end
    elseif args:IsSpellID(73121, 73122, 73120, 71893) then
        local castTime = self:IsDifficulty("heroic25") and 20 or self:IsDifficulty("heroic10") and 30 or 4
        timerUnstableExperimentCD:Cancel()
        timerNextPhase:Start(castTime)
        self:Schedule(castTime, NextPhase, self)
        if self:IsHeroic() then
            self:RegisterShortTermEvents(
                "UNIT_TARGET_UNFILTERED"
            )
        end
    end
end
function mod:SPELL_CAST_SUCCESS(args)
    local spellId = args.spellId
    if spellId == 70341 and self:AntiSpam(5, 1) then
        warnSlimePuddle:Show()
        soundSlimePuddle:Play("Interface\AddOns\DBM-Core\sounds\RaidAbilities\puddle_cast.mp3")
        timerSlimePuddleCD:Start()
    elseif spellId == 71255 then
        warnChokingGasBomb:Show()
        specWarnChokingGasBomb:Show()
        soundSpecWarnChokingGasBomb:Play("Interface\AddOns\DBM-Core\sounds\RaidAbilities\choking.mp3")
        soundChokingGasSoon:Cancel()
        soundChokingGasSoon:Schedule(35.5-3, "Interface\AddOns\DBM-Core\sounds\RaidAbilities\choking_soon.mp3")
        timerChokingGasBombCD:Start()
        timerChokingGasBombExplosion:Start()
        warnChokingGasBombSoon:Schedule(30.5)
    elseif args:IsSpellID(72855, 72856, 70911) then
        self.vb.unboundCount = self.vb.unboundCount + 1
        timerUnboundPlagueCD:Start()
    elseif args:IsSpellID(72615, 72295, 74280, 74281) then
        specWarnMalleableGooCast:Show()
        timerMalleableGooCD:Start()
        soundSpecWarnMalleableGoo:Play("Interface\AddOns\DBM-Core\sounds\RaidAbilities\malleable.mp3")
        soundMalleableGooSoon:Cancel()
        soundMalleableGooSoon:Schedule(20-3, "Interface\AddOns\DBM-Core\sounds\RaidAbilities\malleable_soon.mp3")
    end
end
function mod:SPELL_SUMMON(args)
    if args.spellId == 70342 and self:AntiSpam(5, 1) then
        warnSlimePuddle:Show()
        soundSlimePuddle:Play("Interface\AddOns\DBM-Core\sounds\RaidAbilities\puddle_cast.mp3")
        timerSlimePuddleCD:Start()
    end
end
function mod:SPELL_AURA_APPLIED(args)
    local spellId = args.spellId
    if args:IsSpellID(70447, 72836, 72837, 72838) then
        if args:IsPlayer() then
            specWarnVolatileOozeAdhesive:Show()
        elseif not self:IsTank() then
            specWarnVolatileOozeAdhesiveT:Show(args.destName)
            specWarnVolatileOozeAdhesiveT:Play("helpsoak")
        else
            warnVolatileOozeAdhesive:Show(args.destName)
        end
        if self.Options.OozeAdhesiveIcon then
            self:SetIcon(args.destName, 1)
        end
    elseif args:IsSpellID(70672, 72455, 72832, 72833) then
        timerGaseousBloat:Start(args.destName)
        if args:IsPlayer() then
            specWarnGaseousBloat:Show()
            specWarnGaseousBloat:Play("justrun")
            specWarnGaseousBloat:ScheduleVoice(1.5, "keepmove")
        else
            warnGaseousBloat:Show(args.destName)
        end
        if self.Options.GaseousBloatIcon then
            self:SetIcon(args.destName, 2)
        end
    elseif args:IsSpellID(72451, 72463, 72671, 72672) then
        warnMutatedPlague:Show(args.destName, args.amount or 1)
        timerMutatedPlagueCD:Start()
    elseif spellId == 70542 then
        timerMutatedSlash:Show(args.destName)
    elseif args:IsSpellID(70539, 72457, 72875, 72876) then
        timerRegurgitatedOoze:Show(args.destName)
    elseif args:IsSpellID(70352, 74118) then
        if args:IsPlayer() then
            specWarnOozeVariable:Show()
        end
    elseif args:IsSpellID(70353, 74119) then
        if args:IsPlayer() then
            specWarnGasVariable:Show()
        end
    elseif args:IsSpellID(72855, 72856, 70911) then
        if self.Options.UnboundPlagueIcon then
            self:SetIcon(args.destName, 3)
        end
        if args:IsPlayer() then
            specWarnUnboundPlague:Show()
            specWarnUnboundPlague:Play("targetyou")
            timerUnboundPlague:Start()
            yellUnboundPlague:Yell()
        else
            warnUnboundPlague:Show(args.destName)
        end
    end
end
function mod:SPELL_AURA_APPLIED_DOSE(args)
    if args:IsSpellID(72451, 72463, 72671, 72672) then
        warnMutatedPlague:Show(args.destName, args.amount or 1)
        timerMutatedPlagueCD:Start()
    elseif args.spellId == 70542 then
        timerMutatedSlash:Show(args.destName)
    end
end
function mod:SPELL_AURA_REFRESH(args)
    if args:IsSpellID(70539, 72457, 72875, 72876) then
        timerRegurgitatedOoze:Show(args.destName)
    elseif args.spellId == 70542 then
        timerMutatedSlash:Show(args.destName)
    end
end
function mod:SPELL_AURA_REMOVED(args)
    local spellId = args.spellId
    if args:IsSpellID(70447, 72836, 72837, 72838) then
        if self.Options.OozeAdhesiveIcon then
            self:SetIcon(args.destName, 0)
        end
    elseif args:IsSpellID(70672, 72455, 72832, 72833) then
        timerGaseousBloat:Cancel(args.destName)
        if self.Options.GaseousBloatIcon then
            self:SetIcon(args.destName, 0)
        end
    elseif args:IsSpellID(72855, 72856, 70911) then
        timerUnboundPlague:Stop(args.destName)
        if self.Options.UnboundPlagueIcon then
            self:SetIcon(args.destName, 0)
        end
    elseif spellId == 71615 and (self.vb.phase == 1.5 or self.vb.phase == 2.5) then
        DBM:Debug("Re-engaged")
    elseif args:IsSpellID(70539, 72457, 72875, 72876) then
        timerRegurgitatedOoze:Cancel(args.destName)
    elseif spellId == 70542 then
        timerMutatedSlash:Cancel(args.destName)
    elseif (args:IsSpellID(70352, 74118) or args:IsSpellID(70353, 74119)) and (self.vb.phase == 1.5 or self.vb.phase == 2.5) then
        DBM:Debug("Variable phasing time marker")
    end
end
function mod:CHAT_MSG_MONSTER_YELL(msg)
    if msg == L.YellTransform1 or msg:find(L.YellTransform1) then
        warnReengage:Schedule(5.5, L.name)
        timerReengage:Start(5.5)
    elseif msg == L.YellTransform2 or msg:find(L.YellTransform2) then
        warnReengage:Schedule(8.5, L.name)
        timerReengage:Start(8.5)
    end
end
function mod:UNIT_HEALTH_UNFILTERED(uId)
    if self.vb.phase == 1 and not self.vb.warned_preP2 and self:GetUnitCreatureId(uId) == 36678 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.83 then
        self.vb.warned_preP2 = true
        warnPhase2Soon:Show()
        warnPhase2Soon:Play("nextphasesoon")
    elseif self.vb.phase == 2 and not self.vb.warned_preP3 and self:GetUnitCreatureId(uId) == 36678 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.38 then
        self.vb.warned_preP3 = true
        warnPhase3Soon:Show()
        warnPhase3Soon:Play("nextphasesoon")
    elseif self:GetUnitCreatureId(uId) == 36678 and UnitHealth(uId) / UnitHealthMax(uId) == 0.35 then
        warnUnstableExperimentSoon:Cancel()
        warnChokingGasBombSoon:Cancel()
        soundMalleableGooSoon:Cancel()
        soundChokingGasSoon:Cancel()
    end
end
function mod:UNIT_TARGET_UNFILTERED(uId)
    if self:GetUnitCreatureId(uId) ~= 36678 then return end
    if UnitExists(uId.."target") then
        if self.vb.phase == 2 then
            self:SendSync("ProfessorPhase2")
        elseif self.vb.phase == 3 then
            self:SendSync("ProfessorPhase3")
        else
            self:UnregisterShortTermEvents()
            DBM:Debug("UNIT_TARGET phasing did not work since phase was wrongly set: " .. self.vb.phase)
        end
    end
end
function mod:OnSync(msg)
    if not self:IsInCombat() then return end
    if msg == "ProfessorPhase2" and self.vb.phase == 2 then
        self:UnregisterShortTermEvents()
        DBM:Debug("Putricide (phase 2) re-engaged via UNIT_TARGET sync")
    elseif msg == "ProfessorPhase3" and self.vb.phase == 3 then
        self:UnregisterShortTermEvents()
        DBM:Debug("Putricide (phase 3) re-engaged via UNIT_TARGET sync")
    end
end
