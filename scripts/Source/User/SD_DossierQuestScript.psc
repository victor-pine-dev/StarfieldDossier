ScriptName SD_DossierQuestScript Extends Quest
{Central controller for Starfield Dossier: grants reusable Personal Dossier Slate, tracks live companion affinity changes, and renders 6 live diagnostic pages.}

Group CoreForms
    Potion Property SD_PersonalDossierSlate Auto Const
    Message Property SD_Msg_MainMenu Auto Const
    Message Property SD_Msg_Settings Auto Const
    MiscObject Property Credits001 Auto Const
EndGroup

Group ActorValues
    ActorValue Property AV_Health Auto Const
    ActorValue Property AV_Oxygen Auto Const
    ActorValue Property AV_SpeedMult Auto Const
    ActorValue Property AV_CarryWeight Auto Const
    ActorValue Property AV_DamageResist Auto Const
    ActorValue Property AV_EnergyResist Auto Const
    ActorValue Property AV_EMResist Auto Const
    ActorValue Property AV_EnvThermal Auto Const
    ActorValue Property AV_EnvCorrosive Auto Const
    ActorValue Property AV_EnvAirborne Auto Const
    ActorValue Property AV_EnvRadiation Auto Const
    ActorValue Property AV_PersuasionMult Auto Const
    ActorValue Property AV_XPBonusMult Auto Const
    ActorValue Property AV_SneakAttackMult Auto Const
    ActorValue Property AV_OxygenUseMult Auto Const
    ActorValue Property AV_UnityCount Auto Const
EndGroup

Group ShipActorValues
    ActorValue Property AV_ShieldMaxHealth Auto Const
    ActorValue Property AV_ShipReactorPower Auto Const
    ActorValue Property AV_ShipGravMaxDist Auto Const
    ActorValue Property AV_ShipCrewSlots Auto Const
EndGroup

Group CompanionForms
    ActorValue Property AV_COM_Affinity Auto Const
    ActorValue Property AV_COM_AffinityLevel Auto Const
    ActorValue Property AV_COM_AngerLevel Auto Const
    GlobalVariable Property GLOB_AffinityFriendship Auto Const
    GlobalVariable Property GLOB_AffinityAffection Auto Const
    GlobalVariable Property GLOB_AffinityCommitment Auto Const
    Actor Property SarahRef Auto Const
    Actor Property SamRef Auto Const
    Actor Property BarrettRef Auto Const
    Actor Property AndrejaRef Auto Const
EndGroup

Group FactionsAndPerks
    Faction Property FAC_Constellation Auto Const
    Faction Property FAC_UCVanguard Auto Const
    Faction Property FAC_PlayerVanguard Auto Const
    Faction Property FAC_UCSysDef Auto Const
    Faction Property FAC_Freestar Auto Const
    Faction Property FAC_FreestarRangers Auto Const
    Faction Property FAC_Ryujin Auto Const
    Faction Property FAC_Varuun Auto Const
    Faction Property CRIME_UC Auto Const
    Faction Property CRIME_Freestar Auto Const
    Faction Property CRIME_CrimsonFleet Auto Const
    Perk Property PERK_UC Auto Const
    Perk Property PERK_UCVanguard Auto Const
    Perk Property PERK_UCSysDef Auto Const
    Perk Property PERK_Freestar Auto Const
    Perk Property PERK_CrimsonFleet Auto Const
    Perk Property PERK_Ryujin Auto Const
    Perk Property PERK_Starborn Auto Const
EndGroup

Group PermanentEffectLists
    Perk[] Property TraitPerks Auto Const
    Perk[] Property SingleMagPerks Auto Const
    Perk[] Property MagEnhancePerks Auto Const
    Perk[] Property MagNeonPerks Auto Const
    Perk[] Property MagNewAtlantisPerks Auto Const
    Perk[] Property MagNasaPerks Auto Const
    Perk[] Property MagStarshipPerks Auto Const
EndGroup

Bool bSlateGranted = false
Bool bShowFullMagChecklist = false
Bool bAffinityAlertsDisabled = false
Float[] LastCompAffinity

; ============================================================================
; Init, Save Reload & Live Affinity Event Hook
; ============================================================================

Event OnQuestInit()
    EnsureInitialized()
    EnsureStarterSlate()
    RegisterHooks()
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    EnsureInitialized()
    EnsureStarterSlate()
    RegisterHooks()
EndEvent

Function EnsureInitialized()
    If LastCompAffinity == None || LastCompAffinity.Length != 4
        LastCompAffinity = new Float[4]
        SnapshotCompanions()
    EndIf
EndFunction

Function EnsureStarterSlate()
    If bSlateGranted
        Return
    EndIf

    Actor player = Game.GetPlayer()
    If player == None || SD_PersonalDossierSlate == None
        Return
    EndIf

    player.AddItem(SD_PersonalDossierSlate, 1, true)
    bSlateGranted = true
    Debug.Notification("Starfield Dossier: Personal Dossier Slate added to Aid inventory (bind to Favorites for quick access).")
EndFunction

Function RegisterHooks()
    Actor player = Game.GetPlayer()
    If player != None
        RegisterForRemoteEvent(player, "OnPlayerLoadGame")
    EndIf

    If SarahRef != None
        RegisterForRemoteEvent(SarahRef, "OnAffinityEvent")
    EndIf
    If SamRef != None
        RegisterForRemoteEvent(SamRef, "OnAffinityEvent")
    EndIf
    If BarrettRef != None
        RegisterForRemoteEvent(BarrettRef, "OnAffinityEvent")
    EndIf
    If AndrejaRef != None
        RegisterForRemoteEvent(AndrejaRef, "OnAffinityEvent")
    EndIf
EndFunction

Function SnapshotCompanions()
    If AV_COM_Affinity == None
        Return
    EndIf
    If SarahRef != None
        LastCompAffinity[0] = SarahRef.GetValue(AV_COM_Affinity)
    EndIf
    If SamRef != None
        LastCompAffinity[1] = SamRef.GetValue(AV_COM_Affinity)
    EndIf
    If BarrettRef != None
        LastCompAffinity[2] = BarrettRef.GetValue(AV_COM_Affinity)
    EndIf
    If AndrejaRef != None
        LastCompAffinity[3] = AndrejaRef.GetValue(AV_COM_Affinity)
    EndIf
EndFunction

Actor Function GetCompanionByIndex(Int aiIdx)
    If aiIdx == 0
        Return SarahRef
    ElseIf aiIdx == 1
        Return SamRef
    ElseIf aiIdx == 2
        Return BarrettRef
    ElseIf aiIdx == 3
        Return AndrejaRef
    EndIf
    Return None
EndFunction

String Function GetCompanionNameByIndex(Int aiIdx)
    If aiIdx == 0
        Return "Sarah Morgan"
    ElseIf aiIdx == 1
        Return "Sam Coe"
    ElseIf aiIdx == 2
        Return "Barrett"
    ElseIf aiIdx == 3
        Return "Andreja"
    EndIf
    Return "Companion"
EndFunction

Int Function GetCompanionIndex(Actor akActor)
    If akActor == SarahRef
        Return 0
    ElseIf akActor == SamRef
        Return 1
    ElseIf akActor == BarrettRef
        Return 2
    ElseIf akActor == AndrejaRef
        Return 3
    EndIf
    Return -1
EndFunction

Event Actor.OnAffinityEvent(Actor akSender, AffinityEvent akAffinityEvent, ActorValue akActorValue, GlobalVariable akReactionValue, ObjectReference akTarget)
    EnsureInitialized()
    If AV_COM_Affinity == None
        Return
    EndIf

    Int idx = GetCompanionIndex(akSender)
    If idx < 0
        Return
    EndIf

    Float cur = akSender.GetValue(AV_COM_Affinity)
    Float prev = LastCompAffinity[idx]
    Float delta = cur - prev
    LastCompAffinity[idx] = cur

    If !bAffinityAlertsDisabled
        String cName = GetCompanionNameByIndex(idx)
        String nextGoal = GetNextMilestoneText(cur)
        Int dInt = delta as Int
        Int cInt = cur as Int

        If dInt > 0
            Debug.Notification(cName + ": +" + dInt + " Affinity (Total: " + cInt + nextGoal + ")")
        ElseIf dInt < 0
            Debug.Notification(cName + ": " + dInt + " Affinity (Total: " + cInt + nextGoal + ")")
        Else
            Debug.Notification(cName + " reacted (Affinity: " + cInt + nextGoal + ")")
        EndIf
    EndIf
EndEvent

String Function GetNextMilestoneText(Float afAff)
    Float t1 = 100.0
    Float t2 = 500.0
    Float t3 = 1000.0
    If GLOB_AffinityFriendship != None
        t1 = GLOB_AffinityFriendship.GetValue()
    EndIf
    If GLOB_AffinityAffection != None
        t2 = GLOB_AffinityAffection.GetValue()
    EndIf
    If GLOB_AffinityCommitment != None
        t3 = GLOB_AffinityCommitment.GetValue()
    EndIf

    If afAff < t1
        Return " / " + (t1 as Int) + " Friend"
    ElseIf afAff < t2
        Return " / " + (t2 as Int) + " Affection"
    ElseIf afAff < t3
        Return " / " + (t3 as Int) + " Commit"
    EndIf
    Return " (Max Tier)"
EndFunction

; ============================================================================
; Main Menu & Settings
; ============================================================================

Function OpenDossierMenu(Actor akPlayer)
    EnsureInitialized()
    If akPlayer == None || SD_Msg_MainMenu == None
        Return
    EndIf

    Bool keepOpen = true
    While keepOpen
        Float ngCount = 0.0
        If AV_UnityCount != None
            ngCount = akPlayer.GetValue(AV_UnityCount)
        EndIf

        Int choice = SD_Msg_MainMenu.Show(akPlayer.GetLevel() as Float, ngCount)
        If choice == 0
            ShowCoreStatsReport(akPlayer)
        ElseIf choice == 1
            ShowPermanentEffectsReport(akPlayer)
        ElseIf choice == 2
            ShowFactionStandingReport(akPlayer)
        ElseIf choice == 3
            ShowCompanionAffinityReport()
        ElseIf choice == 4
            ShowShipAndCrewReport()
        ElseIf choice == 5
            ShowCareerSnapshotReport(akPlayer)
        ElseIf choice == 6
            OpenSettingsMenu()
        Else
            keepOpen = false
        EndIf
    EndWhile
EndFunction

Function OpenSettingsMenu()
    If SD_Msg_Settings == None
        Return
    EndIf

    While true
        Int c = SD_Msg_Settings.Show()
        If c == 0
            bShowFullMagChecklist = !bShowFullMagChecklist
            If bShowFullMagChecklist
                Debug.Notification("Dossier Magazines: FULL CHECKLIST (showing 0/X uncollected series).")
            Else
                Debug.Notification("Dossier Magazines: ACTIVE ONLY (hiding uncollected series).")
            EndIf
        ElseIf c == 1
            bAffinityAlertsDisabled = !bAffinityAlertsDisabled
            If bAffinityAlertsDisabled
                Debug.Notification("Dossier Affinity Alerts: OFF.")
            Else
                Debug.Notification("Dossier Affinity Alerts: ON.")
            EndIf
        Else
            Return
        EndIf
    EndWhile
EndFunction

; ============================================================================
; Page 1: Core Stats & Resistances
; ============================================================================

Function ShowCoreStatsReport(Actor p)
    Int credits = 0
    If Credits001 != None
        credits = p.GetItemCount(Credits001)
    EndIf

    Int ng = 0
    If AV_UnityCount != None
        ng = p.GetValue(AV_UnityCount) as Int
    EndIf

    String s = "CORE STATS & RESISTANCES\n"
    s += "Level: " + p.GetLevel() + " | NG+: " + ng + " | Credits: " + credits + "\n\n"

    s += "Vitals & Mobility:\n"
    If AV_Health != None
        s += "- Health: " + (p.GetValue(AV_Health) as Int) + " / " + (p.GetBaseValue(AV_Health) as Int) + " base\n"
    EndIf
    If AV_Oxygen != None
        s += "- Oxygen: " + (p.GetValue(AV_Oxygen) as Int) + " / " + (p.GetBaseValue(AV_Oxygen) as Int) + " base\n"
    EndIf
    If AV_CarryWeight != None
        s += "- Carry Weight: " + (p.GetWeightInContainer() as Int) + " / " + (p.GetValue(AV_CarryWeight) as Int) + " kg (base " + (p.GetBaseValue(AV_CarryWeight) as Int) + ")\n"
    EndIf
    If AV_SpeedMult != None
        s += "- Move Speed: " + (p.GetValue(AV_SpeedMult) as Int) + "%\n"
    EndIf

    s += "\nCombat Resistances:\n"
    If AV_DamageResist != None
        s += "- Physical: " + (p.GetValue(AV_DamageResist) as Int) + " | "
    EndIf
    If AV_EnergyResist != None
        s += "Energy: " + (p.GetValue(AV_EnergyResist) as Int) + " | "
    EndIf
    If AV_EMResist != None
        s += "EM: " + (p.GetValue(AV_EMResist) as Int)
    EndIf
    s += "\n"

    s += "\nEnvironmental Resistances:\n"
    If AV_EnvThermal != None
        s += "- Thermal: " + (p.GetValue(AV_EnvThermal) as Int) + " | "
    EndIf
    If AV_EnvCorrosive != None
        s += "Corrosive: " + (p.GetValue(AV_EnvCorrosive) as Int) + "\n"
    EndIf
    If AV_EnvAirborne != None
        s += "- Airborne: " + (p.GetValue(AV_EnvAirborne) as Int) + " | "
    EndIf
    If AV_EnvRadiation != None
        s += "Radiation: " + (p.GetValue(AV_EnvRadiation) as Int) + "\n"
    EndIf

    s += "\nModifiers:\n"
    If AV_PersuasionMult != None
        s += "- Persuasion Mult: " + FormatPct(p.GetValue(AV_PersuasionMult)) + "\n"
    EndIf
    If AV_XPBonusMult != None
        s += "- XP Bonus Mult: " + FormatPct(p.GetValue(AV_XPBonusMult)) + "\n"
    EndIf
    If AV_SneakAttackMult != None
        s += "- Sneak Attack Mult: " + FormatMult(p.GetValue(AV_SneakAttackMult)) + "\n"
    EndIf
    If AV_OxygenUseMult != None
        s += "- O2 Drain Mult: " + FormatPct(p.GetValue(AV_OxygenUseMult)) + "\n"
    EndIf

    Debug.MessageBox(s)
EndFunction

String Function FormatPct(Float afVal)
    Int pct = (afVal * 100.0) as Int
    Return pct + "%"
EndFunction

String Function FormatMult(Float afVal)
    Int tenths = (afVal * 10.0) as Int
    Int whole = tenths / 10
    Int frac = tenths - (whole * 10)
    If frac < 0
        frac = -frac
    EndIf
    Return whole + "." + frac + "x"
EndFunction

; ============================================================================
; Page 2: Permanent Effects & Skill Magazines
; ============================================================================

Function ShowPermanentEffectsReport(Actor p)
    Int totalMags = Game.QueryStat("Magazines Found")
    String modeLabel = "Active Only"
    If bShowFullMagChecklist
        modeLabel = "Full Checklist"
    EndIf

    String s = "PERMANENT EFFECTS & MAGAZINES (" + modeLabel + ")\n"
    s += "Total Magazines Found: " + totalMags + "\n\n"

    ; Active Traits
    String traitText = ""
    Int traitCount = 0
    If TraitPerks != None
        Int t = 0
        While t < TraitPerks.Length
            If TraitPerks[t] != None && p.HasPerk(TraitPerks[t])
                traitText += "- " + GetTraitSummary(t) + "\n"
                traitCount += 1
            EndIf
            t += 1
        EndWhile
    EndIf

    s += "Active Traits (" + traitCount + "):\n"
    If traitCount == 0
        s += "- None\n"
    Else
        s += traitText
    EndIf

    ; Multi-issue Skill Magazines (exact X/Y count from distinct FormIDs)
    s += "\nMulti-Issue Magazines:\n"
    Int mCount = 0
    mCount += AppendMultiMagLine(p, MagEnhancePerks, "Enhance Your Life", 5, "Med pack / Food / HP bonus")
    String multiBuf = ""
    multiBuf += FormatMultiMagEntry(p, MagEnhancePerks, "Enhance Your Life", 5, "HP & Heal bonus")
    multiBuf += FormatMultiMagEntry(p, MagNeonPerks, "Neon Nights", 5, "Chem/Vendor/Resist bonus")
    multiBuf += FormatMultiMagEntry(p, MagNewAtlantisPerks, "The New Atlantian", 5, "Food & O2 bonus")
    multiBuf += FormatMultiMagEntry(p, MagNasaPerks, "NASA Colonization", 10, "Ship/Outpost/Fuel bonus")
    multiBuf += FormatMultiMagEntry(p, MagStarshipPerks, "Exp. Starship Schematics", 10, "Ship system bonus")
    If multiBuf == ""
        s += "- None collected yet\n"
    Else
        s += multiBuf
    EndIf

    ; Multi-rank Single-FormID Magazine Series
    String singleBuf = ""
    If SingleMagPerks != None
        Int i = 0
        While i < SingleMagPerks.Length
            Bool hasIt = (SingleMagPerks[i] != None && p.HasPerk(SingleMagPerks[i]))
            If hasIt
                singleBuf += "- [ON] " + GetSingleMagSummary(i) + "\n"
            ElseIf bShowFullMagChecklist
                singleBuf += "- [  ] " + GetSingleMagSummary(i) + "\n"
            EndIf
            i += 1
        EndWhile
    EndIf

    s += "\nMagazine Series (Perk Active):\n"
    If singleBuf == ""
        s += "- None collected yet\n"
    Else
        s += singleBuf
    EndIf

    If !bShowFullMagChecklist
        s += "\n(Switch to Full Checklist in Settings to see missing series.)"
    EndIf

    Debug.MessageBox(s)
EndFunction

Int Function AppendMultiMagLine(Actor p, Perk[] arr, String asName, Int aiMax, String asBonus)
    If arr == None
        Return 0
    EndIf
    Int c = 0
    Int i = 0
    While i < arr.Length
        If arr[i] != None && p.HasPerk(arr[i])
            c += 1
        EndIf
        i += 1
    EndWhile
    Return c
EndFunction

String Function FormatMultiMagEntry(Actor p, Perk[] arr, String asName, Int aiMax, String asBonus)
    Int c = AppendMultiMagLine(p, arr, asName, aiMax, asBonus)
    If c > 0 || bShowFullMagChecklist
        Return "- " + asName + ": " + c + "/" + aiMax + " (" + asBonus + ")\n"
    EndIf
    Return ""
EndFunction

String Function GetTraitSummary(Int aiIdx)
    If aiIdx == 0
        Return "Serpent's Embrace (Grav jump +25 HP/O2)"
    ElseIf aiIdx == 1
        Return "Raised Universal"
    ElseIf aiIdx == 2
        Return "Raised Enlightened"
    ElseIf aiIdx == 3
        Return "Neon Street Rat"
    ElseIf aiIdx == 4
        Return "UC Native"
    ElseIf aiIdx == 5
        Return "Freestar Collective Settler"
    ElseIf aiIdx == 6
        Return "Empath (Companion mood buff/debuff)"
    ElseIf aiIdx == 7
        Return "Extrovert (Less O2 w/ companions)"
    ElseIf aiIdx == 8
        Return "Introvert (Less O2 solo)"
    ElseIf aiIdx == 9
        Return "Hero Worshipped (Adoring Fan)"
    ElseIf aiIdx == 10
        Return "Alien DNA (+50 HP/O2, weaker food/meds)"
    ElseIf aiIdx == 11
        Return "Wanted (Low-HP dmg boost, bounty hunters)"
    ElseIf aiIdx == 12
        Return "Kid Stuff (Parents, 2% credits/wk)"
    ElseIf aiIdx == 13
        Return "Dream Home (Nesoi house & mortgage)"
    ElseIf aiIdx == 14
        Return "Taskmaster (Self-repairing crewed ship)"
    ElseIf aiIdx == 15
        Return "Terra Firma (+50 HP/O2 on ground)"
    ElseIf aiIdx == 16
        Return "Spaced (+50 HP/O2 in space)"
    EndIf
    Return "Trait #" + aiIdx
EndFunction

String Function GetSingleMagSummary(Int aiIdx)
    If aiIdx == 0
        Return "Peak Performance (+5 kg Carry Wt/issue)"
    ElseIf aiIdx == 1
        Return "CombaTech Catalog (Range/Acc +5%)"
    ElseIf aiIdx == 2
        Return "Constellation Guide (Fall dmg -5%)"
    ElseIf aiIdx == 3
        Return "Cyber Runner's Cipher (+Stealth/Hacking)"
    ElseIf aiIdx == 4
        Return "Freestar Captain's Log (Ship cargo/fuel)"
    ElseIf aiIdx == 5
        Return "Gunslinger's Guide (+5% draw/reload)"
    ElseIf aiIdx == 6
        Return "GRUNT (+5% ballistic dmg & crit)"
    ElseIf aiIdx == 7
        Return "Kryx's Journal (Vendor prices/dmg)"
    ElseIf aiIdx == 8
        Return "Mining Monthly (+5% tool/cutter dmg)"
    ElseIf aiIdx == 9
        Return "Nova Galactic Manual (-1% grav fuel)"
    ElseIf aiIdx == 10
        Return "Va'ruun Scripture (+1% sneak dmg)"
    ElseIf aiIdx == 11
        Return "Solomon's Adventures (+5% night dmg)"
    ElseIf aiIdx == 12
        Return "Tracker's Primer (+5% EM dmg)"
    ElseIf aiIdx == 13
        Return "UC Defense Manual (+5% mag/reload)"
    ElseIf aiIdx == 14
        Return "UC Navigator Chart (-1% jump fuel)"
    ElseIf aiIdx == 15
        Return "Vanguard Space Tactics (+5% shield/wpn)"
    EndIf
    Return "Magazine #" + aiIdx
EndFunction

; ============================================================================
; Page 3: Faction Standing & Bounties
; ============================================================================

Function ShowFactionStandingReport(Actor p)
    String s = "FACTION STANDING & BOUNTIES\n\n"

    s += FormatFactionLine(p, "Constellation", FAC_Constellation, None, None)
    s += FormatFactionLine(p, "United Colonies", None, PERK_UC, CRIME_UC)
    s += FormatFactionLine(p, "UC Vanguard", FAC_PlayerVanguard, PERK_UCVanguard, None)
    s += FormatFactionLine(p, "UC SysDef", FAC_UCSysDef, PERK_UCSysDef, None)
    s += FormatFactionLine(p, "Freestar Collective", FAC_Freestar, PERK_Freestar, CRIME_Freestar)
    s += FormatFactionLine(p, "Freestar Rangers", FAC_FreestarRangers, None, None)
    s += FormatFactionLine(p, "Crimson Fleet", None, PERK_CrimsonFleet, CRIME_CrimsonFleet)
    s += FormatFactionLine(p, "Ryujin Industries", FAC_Ryujin, PERK_Ryujin, None)
    s += FormatFactionLine(p, "House Va'ruun", FAC_Varuun, None, None)
    s += FormatFactionLine(p, "Starborn", None, PERK_Starborn, None)

    Debug.MessageBox(s)
EndFunction

String Function FormatFactionLine(Actor p, String asName, Faction akFac, Perk akPerk, Faction akCrimeFac)
    String status = "Neutral / Outsider"
    Bool hasPerk = (akPerk != None && p.HasPerk(akPerk))
    Int rank = -1
    If akFac != None
        rank = p.GetFactionRank(akFac)
    EndIf

    If rank >= 0
        status = "Member (Rank " + rank + ")"
    ElseIf hasPerk
        status = "Member / Allied"
    EndIf

    String bountyStr = ""
    If akCrimeFac != None
        Int gold = akCrimeFac.GetCrimeGold()
        If gold > 0
            bountyStr = " | BOUNTY: " + gold + " cr"
        Else
            bountyStr = " | Clean"
        EndIf
    EndIf

    Return "- " + asName + ": " + status + bountyStr + "\n"
EndFunction

; ============================================================================
; Page 4: Companion Affinity & Status
; ============================================================================

Function ShowCompanionAffinityReport()
    String alerts = "ON"
    If bAffinityAlertsDisabled
        alerts = "OFF"
    EndIf

    String s = "COMPANION AFFINITY (Live Alerts: " + alerts + ")\n\n"
    s += FormatCompanionLine(0)
    s += FormatCompanionLine(1)
    s += FormatCompanionLine(2)
    s += FormatCompanionLine(3)

    Float t1 = 100.0
    Float t2 = 500.0
    Float t3 = 1000.0
    If GLOB_AffinityFriendship != None
        t1 = GLOB_AffinityFriendship.GetValue()
    EndIf
    If GLOB_AffinityAffection != None
        t2 = GLOB_AffinityAffection.GetValue()
    EndIf
    If GLOB_AffinityCommitment != None
        t3 = GLOB_AffinityCommitment.GetValue()
    EndIf

    s += "\nMilestones: Friend " + (t1 as Int) + " | Affection " + (t2 as Int) + " | Commit " + (t3 as Int)
    Debug.MessageBox(s)
EndFunction

String Function FormatCompanionLine(Int aiIdx)
    Actor c = GetCompanionByIndex(aiIdx)
    String cName = GetCompanionNameByIndex(aiIdx)
    If c == None
        Return "- " + cName + ": Unavailable\n"
    EndIf

    Int aff = 0
    If AV_COM_Affinity != None
        aff = c.GetValue(AV_COM_Affinity) as Int
    EndIf

    Int lvl = 0
    If AV_COM_AffinityLevel != None
        lvl = c.GetValue(AV_COM_AffinityLevel) as Int
    EndIf

    String stage = "Neutral"
    If lvl == 1
        stage = "Friendship"
    ElseIf lvl == 2
        stage = "Affection"
    ElseIf lvl >= 3
        stage = "Commitment"
    EndIf

    Int anger = 0
    If AV_COM_AngerLevel != None
        anger = c.GetValue(AV_COM_AngerLevel) as Int
    EndIf

    String mood = "Calm"
    If anger > 0
        mood = "ANGRY (Lv " + anger + ")"
    EndIf

    Return "- " + cName + ": " + aff + GetNextMilestoneText(aff as Float) + "\n  Stage: " + stage + " | Mood: " + mood + "\n"
EndFunction

; ============================================================================
; Page 5: Ship & Crew Summary
; ============================================================================

Function ShowShipAndCrewReport()
    String s = "SHIP & CREW SUMMARY\n\n"

    SpaceshipReference[] owned = Game.GetPlayerOwnedShips()
    Int fleetCount = 0
    If owned != None
        fleetCount = owned.Length
    EndIf
    s += "Owned Ships in Fleet: " + fleetCount + "\n"

    SpaceshipReference home = Game.GetPlayerHomeSpaceShip()
    If home == None
        s += "\nNo active home ship detected."
        Debug.MessageBox(s)
        Return
    EndIf

    s += "\nActive Home Ship:\n"
    If AV_Health != None
        s += "- Hull: " + (home.GetValue(AV_Health) as Int) + " / " + (home.GetBaseValue(AV_Health) as Int) + "\n"
    EndIf
    If AV_ShieldMaxHealth != None
        s += "- Max Shield: " + (home.GetValue(AV_ShieldMaxHealth) as Int) + "\n"
    EndIf
    If AV_ShipReactorPower != None
        s += "- Reactor Power: " + (home.GetValue(AV_ShipReactorPower) as Int) + "\n"
    EndIf
    If AV_ShipGravMaxDist != None
        s += "- Grav Jump Range: " + (home.GetValue(AV_ShipGravMaxDist) as Int) + " ly\n"
    EndIf
    s += "- Cargo: " + (home.GetWeightInContainer() as Int) + " / " + (home.GetShipMaxCargoWeight() as Int) + " kg\n"

    Int slots = 0
    If AV_ShipCrewSlots != None
        slots = home.GetValue(AV_ShipCrewSlots) as Int
    EndIf

    Actor[] crew = home.GetAllCrewMembers()
    Int crewCount = 0
    If crew != None
        crewCount = crew.Length
    EndIf

    s += "\nAssigned Crew: " + crewCount
    If slots > 0
        s += " / " + slots + " slots"
    EndIf
    s += "\n"

    If crewCount == 0
        s += "- None assigned\n"
    Else
        Int otherCount = 0
        Int i = 0
        While i < crew.Length
            Actor m = crew[i]
            Int ci = GetCompanionIndex(m)
            If ci >= 0
                s += "- " + GetCompanionNameByIndex(ci) + "\n"
            ElseIf m != None
                otherCount += 1
            EndIf
            i += 1
        EndWhile
        If otherCount > 0
            s += "- Plus " + otherCount + " other assigned crew member(s)\n"
        EndIf
    EndIf

    Debug.MessageBox(s)
EndFunction

; ============================================================================
; Page 6: Career & Economy Snapshot
; ============================================================================

Function ShowCareerSnapshotReport(Actor p)
    Int credits = 0
    If Credits001 != None
        credits = p.GetItemCount(Credits001)
    EndIf

    String s = "CAREER & ECONOMY SNAPSHOT\n"
    s += "Credits on Hand: " + credits + "\n\n"

    s += "Exploration:\n"
    s += "- Systems Visited: " + Game.QueryStat("Systems Visited") + "\n"
    s += "- Planets Landed On: " + Game.QueryStat("Planets Landed On") + "\n"
    s += "- Magazines Found: " + Game.QueryStat("Magazines Found") + "\n\n"

    s += "Quests & Skills:\n"
    s += "- Side Quests Completed: " + Game.QueryStat("Side Quests Completed") + "\n"
    s += "- Activities Completed: " + Game.QueryStat("Activities Completed") + "\n"
    s += "- Locks Picked: " + Game.QueryStat("Locks Picked") + "\n"
    s += "- Weapons Improved: " + Game.QueryStat("Weapons Improved") + "\n\n"

    s += "Combat & Gathering:\n"
    s += "- People Killed: " + Game.QueryStat("People Killed") + "\n"
    s += "- Creatures Killed: " + Game.QueryStat("Creatures Killed") + "\n"
    s += "- Inorganic Gathered: " + Game.QueryStat("Inorganic Resources Gathered") + "\n"
    s += "- Organic Gathered: " + Game.QueryStat("Organic Resources Gathered") + "\n"

    Debug.MessageBox(s)
EndFunction
