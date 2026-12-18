namespace KeralaPoliceManual

/-! ## 1. Statutory Identifiers & Repeal Registry -/

inductive Statute where
  | kpa1960   -- Kerala Police Act, 1960 (Act 5 of 1961), repealed by KPA 2011 s. 131(1)
  | kpa2011   -- Kerala Police Act, 2011 (Act 8 of 2011), in force
  | ipc1860   -- Indian Penal Code, 1860, replaced effective 1 July 2024
  | bns2023   -- Bharatiya Nyaya Sanhita, 2023, in force
  | crpc1973  -- Code of Criminal Procedure, 1973, replaced effective 1 July 2024
  | bnss2023  -- Bharatiya Nagarik Suraksha Sanhita, 2023, in force
  deriving DecidableEq, Repr, BEq

def Statute.label : Statute → String
  | .kpa1960  => "Kerala Police Act, 1960 (Act 5 of 1961)"
  | .kpa2011  => "Kerala Police Act, 2011 (Act 8 of 2011)"
  | .ipc1860  => "IPC, 1860"
  | .bns2023  => "BNS, 2023"
  | .crpc1973 => "CrPC, 1973"
  | .bnss2023 => "BNSS, 2023"

def Statute.isSuperseded : Statute → Bool
  | .kpa1960  => true
  | .ipc1860  => true
  | .crpc1973 => true
  | .kpa2011  => false
  | .bns2023  => false
  | .bnss2023 => false

/-- Structured section key (e.g., 124A = { main := 124, letter := some 'A' }, 303(2) = { main := 303, sub := some 2 }). -/
structure SectionId where
  main   : Nat
  letter : Option Char := none
  sub    : Option Nat  := none
  deriving DecidableEq, Repr, BEq

def SectionId.format (s : SectionId) : String :=
  let l   := match s.letter with | some c => s!"{c}"   | none => ""
  let sub := match s.sub    with | some n => s!"({n})" | none => ""
  s!"{s.main}{l}{sub}"

structure StatuteRef where
  statute : Statute
  sec     : SectionId
  deriving DecidableEq, Repr, BEq

def StatuteRef.format (r : StatuteRef) : String :=
  s!"{r.statute.label} s. {r.sec.format}"

inductive CitationStatus where
  | mappedReplacement (newRef : StatuteRef) (note : String)
  | omittedWithNearest (nearestRef : StatuteRef) (note : String)
  | repealedUnmapped (note : String)
  deriving DecidableEq, Repr, BEq

structure RepealEntry where
  oldRef : StatuteRef
  status : CitationStatus
  deriving DecidableEq, Repr, BEq

/-- Verified starter mapping table for superseded statutory citations. -/
def repealMap : List RepealEntry := [
  { oldRef := { statute := .kpa1960,  sec := { main := 16 } },
    status := .mappedReplacement
      { statute := .kpa2011, sec := { main := 20 } }
      "Police Manual & standing orders power; 1960 Act repealed by s. 131(1) with s. 131(2) savings" },
  { oldRef := { statute := .ipc1860,  sec := { main := 21 } },
    status := .mappedReplacement
      { statute := .bns2023, sec := { main := 2, sub := some 28 } }
      "Definition of public servant" },
  { oldRef := { statute := .ipc1860,  sec := { main := 124, letter := some 'A' } },
    status := .omittedWithNearest
      { statute := .bns2023, sec := { main := 152 } }
      "Sedition omitted; nearest differently worded provision covers sovereignty/unity/integrity" },
  { oldRef := { statute := .ipc1860,  sec := { main := 141 } },
    status := .mappedReplacement
      { statute := .bns2023, sec := { main := 189, sub := some 1 } }
      "Unlawful assembly" },
  { oldRef := { statute := .ipc1860,  sec := { main := 302 } },
    status := .mappedReplacement
      { statute := .bns2023, sec := { main := 103, sub := some 1 } }
      "Punishment for murder" },
  { oldRef := { statute := .ipc1860,  sec := { main := 379 } },
    status := .mappedReplacement
      { statute := .bns2023, sec := { main := 303, sub := some 2 } }
      "Punishment for theft; new repeat-offender and under-Rs-5,000 community-service rules" },
  { oldRef := { statute := .crpc1973, sec := { main := 41 } },
    status := .mappedReplacement
      { statute := .bnss2023, sec := { main := 35, sub := some 1 } }
      "Arrest without warrant; spans s. 35(1)-(2) BNSS" },
  { oldRef := { statute := .crpc1973, sec := { main := 154 } },
    status := .mappedReplacement
      { statute := .bnss2023, sec := { main := 173 } }
      "FIR in cognizable cases; adds electronic FIR and zero FIR" },
  { oldRef := { statute := .crpc1973, sec := { main := 167 } },
    status := .mappedReplacement
      { statute := .bnss2023, sec := { main := 187 } }
      "Procedure when investigation cannot be completed in 24 hours" },
  { oldRef := { statute := .crpc1973, sec := { main := 173 } },
    status := .mappedReplacement
      { statute := .bnss2023, sec := { main := 193 } }
      "Police report on completion of investigation" },
  { oldRef := { statute := .crpc1973, sec := { main := 174 } },
    status := .mappedReplacement
      { statute := .bnss2023, sec := { main := 194 } }
      "Police inquiry and report on suicide / unnatural death" }
]

def lookupRepeal (r : StatuteRef) : Option RepealEntry :=
  repealMap.find? (fun e => decide (e.oldRef = r))

/-! ## 2. Manual Order Schema & Synthetic Sample Corpus -/

structure OrderId where
  volume  : Nat
  orderNo : Nat
  deriving DecidableEq, Repr, BEq

def OrderId.format (id : OrderId) : String :=
  s!"Vol. {id.volume}, Order {id.orderNo}"

inductive RuleMode where
  | procedural
  | openTexturedDiscretion
  deriving DecidableEq, Repr, BEq

structure ManualOrder where
  id            : OrderId
  title         : String
  summary       : String
  mode          : RuleMode
  statutoryRefs : List StatuteRef
  internalRefs  : List OrderId
  termsUsed     : List String
  deriving DecidableEq, Repr

def definedTerms : List String := [
  "Standing Order",
  "State Police Chief",
  "Public Servant",
  "Cognizable Offence"
]

def sampleOrders : List ManualOrder := [
  { id := { volume := 1, orderNo := 1 },
    title := "Authority and Scope of Standing Orders (synthetic)",
    summary := "Frames Police Manual standing orders under the superseded 1960 Police Act.",
    mode := .procedural,
    statutoryRefs := [
      { statute := .kpa1960, sec := { main := 16 } }
    ],
    internalRefs := [{ volume := 1, orderNo := 2 }],
    termsUsed := ["Standing Order", "State Police Chief"] },

  { id := { volume := 1, orderNo := 2 },
    title := "Duties of Public Servants in Station Administration (synthetic)",
    summary := "Mixes an obsolete IPC reference with its modernized BNS equivalent.",
    mode := .procedural,
    statutoryRefs := [
      { statute := .ipc1860, sec := { main := 21 } },
      { statute := .bns2023, sec := { main := 2, sub := some 28 } }
    ],
    internalRefs := [],
    termsUsed := ["Public Servant"] },

  { id := { volume := 2, orderNo := 10 },
    title := "Registration of First Information Reports (synthetic)",
    summary := "Cites old FIR/theft sections, one broken internal order, and an undefined term.",
    mode := .procedural,
    statutoryRefs := [
      { statute := .crpc1973, sec := { main := 154 } },
      { statute := .ipc1860,  sec := { main := 379 } }
    ],
    internalRefs := [
      { volume := 4, orderNo := 5 },
      { volume := 2, orderNo := 999 }
    ],
    termsUsed := ["Cognizable Offence", "Zero FIR"] },

  { id := { volume := 2, orderNo := 25 },
    title := "Dispersal of Unlawful Assemblies and Public Order (synthetic)",
    summary := "Tagged open-textured because proportionality and public-order judgment stay human-led.",
    mode := .openTexturedDiscretion,
    statutoryRefs := [
      { statute := .ipc1860, sec := { main := 141 } },
      { statute := .ipc1860, sec := { main := 124, letter := some 'A' } }
    ],
    internalRefs := [{ volume := 1, orderNo := 1 }],
    termsUsed := ["Public Servant"] },

  { id := { volume := 4, orderNo := 5 },
    title := "Investigation Beyond 24 Hours and Final Report (synthetic)",
    summary := "Legacy investigation workflow citing pre-2024 CrPC sections.",
    mode := .procedural,
    statutoryRefs := [
      { statute := .crpc1973, sec := { main := 167 } },
      { statute := .crpc1973, sec := { main := 173 } },
      { statute := .crpc1973, sec := { main := 174 } }
    ],
    internalRefs := [{ volume := 2, orderNo := 10 }],
    termsUsed := ["Cognizable Offence"] },

  { id := { volume := 4, orderNo := 12 },
    title := "Modernized Murder Investigation Checklist (synthetic)",
    summary := "Clean post-2024 template referencing KPA 2011, BNS, and BNSS exclusively.",
    mode := .procedural,
    statutoryRefs := [
      { statute := .kpa2011,  sec := { main := 20 } },
      { statute := .bns2023,  sec := { main := 103, sub := some 1 } },
      { statute := .bnss2023, sec := { main := 173 } },
      { statute := .bnss2023, sec := { main := 193 } }
    ],
    internalRefs := [{ volume := 1, orderNo := 1 }],
    termsUsed := ["Standing Order", "State Police Chief"] }
]

/-! ## 3. Structural Audit Functions -/

structure StaleFinding where
  orderId     : OrderId
  cited       : StatuteRef
  replacement : Option CitationStatus
  deriving DecidableEq, Repr

def findStaleInOrder (o : ManualOrder) : List StaleFinding :=
  o.statutoryRefs.filterMap fun ref =>
    if ref.statute.isSuperseded then
      some {
        orderId     := o.id
        cited       := ref
        replacement := (lookupRepeal ref).map (fun e => e.status)
      }
    else
      none

def allStaleCitations : List StaleFinding :=
  (sampleOrders.map findStaleInOrder).flatten

def staleByStatute (s : Statute) : List StaleFinding :=
  allStaleCitations.filter (fun f => decide (f.cited.statute = s))

def unmappedStaleCitations : List StaleFinding :=
  allStaleCitations.filter (fun f => f.replacement.isNone)

structure BrokenRefFinding where
  fromOrder : OrderId
  missing   : OrderId
  deriving DecidableEq, Repr

def orderExists (oid : OrderId) : Bool :=
  sampleOrders.any (fun o => decide (o.id = oid))

def brokenInternalRefs : List BrokenRefFinding :=
  (sampleOrders.map fun o =>
    o.internalRefs.filterMap fun target =>
      if orderExists target then none
      else some { fromOrder := o.id, missing := target }).flatten

structure UndefinedTermFinding where
  orderId : OrderId
  term    : String
  deriving DecidableEq, Repr

def isDefinedTerm (t : String) : Bool :=
  definedTerms.any (fun d => decide (d = t))

def undefinedTerms : List UndefinedTermFinding :=
  (sampleOrders.map fun o =>
    o.termsUsed.filterMap fun t =>
      if isDefinedTerm t then none
      else some { orderId := o.id, term := t }).flatten

def discretionOrders : List OrderId :=
  sampleOrders.filterMap fun o =>
    match o.mode with
    | .openTexturedDiscretion => some o.id
    | .procedural             => none

def isOrderClean (o : ManualOrder) : Bool :=
  (findStaleInOrder o).isEmpty &&
  o.internalRefs.all orderExists &&
  o.termsUsed.all isDefinedTerm

def cleanProceduralOrders : List OrderId :=
  sampleOrders.filterMap fun o =>
    if o.mode == .procedural && isOrderClean o then some o.id
    else none

def hasUniqueIds : List OrderId → Bool
  | []      => true
  | x :: xs => !(xs.any (fun y => decide (y = x))) && hasUniqueIds xs

/-! ## 4. Kernel-Checked Audit Theorems (`by decide`) -/

theorem unique_order_ids :
    hasUniqueIds (sampleOrders.map (fun o => o.id)) = true := by decide

theorem total_sample_orders :
    sampleOrders.length = 6 := by decide

theorem total_stale_count :
    allStaleCitations.length = 9 := by decide

theorem stale_kpa1960_count :
    (staleByStatute .kpa1960).length = 1 := by decide

theorem stale_ipc_count :
    (staleByStatute .ipc1860).length = 4 := by decide

theorem stale_crpc_count :
    (staleByStatute .crpc1973).length = 4 := by decide

theorem all_stale_have_mapping :
    unmappedStaleCitations = [] := by decide

theorem exact_broken_internal_refs :
    brokenInternalRefs = [
      { fromOrder := { volume := 2, orderNo := 10 },
        missing   := { volume := 2, orderNo := 999 } }
    ] := by decide

theorem exact_undefined_terms :
    undefinedTerms = [
      { orderId := { volume := 2, orderNo := 10 },
        term    := "Zero FIR" }
    ] := by decide

theorem exact_discretion_orders :
    discretionOrders = [{ volume := 2, orderNo := 25 }] := by decide

theorem exact_clean_procedural_orders :
    cleanProceduralOrders = [{ volume := 4, orderNo := 12 }] := by decide

/-! ## 5. Sample Rigid Procedural Rule (24-Hour Custody Gate, BNSS s. 58 & s. 187)
    Note: BNSS s. 58 (formerly CrPC s. 57, Art. 22(2)) sets the 24-hour limit
    exclusive of necessary journey time from place of arrest to the Magistrate's
    Court (whether having jurisdiction or not), absent a s. 187 special order. -/

structure CustodyRecord where
  hoursSinceArrest     : Nat
  journeyHoursExcluded : Nat
  magistrateAuthorized : Bool
  deriving DecidableEq, Repr, BEq

def effectiveCustodyHours (c : CustodyRecord) : Nat :=
  c.hoursSinceArrest - c.journeyHoursExcluded

def custodyCompliant (c : CustodyRecord) : Bool :=
  decide (effectiveCustodyHours c ≤ 24) || c.magistrateAuthorized

example : custodyCompliant
    { hoursSinceArrest := 26, journeyHoursExcluded := 3, magistrateAuthorized := false } = true := by
  decide

example : custodyCompliant
    { hoursSinceArrest := 30, journeyHoursExcluded := 2, magistrateAuthorized := false } = false := by
  decide

example : custodyCompliant
    { hoursSinceArrest := 30, journeyHoursExcluded := 2, magistrateAuthorized := true } = true := by
  decide

theorem over_24h_requires_magistrate (c : CustodyRecord)
    (hOver : 24 < c.hoursSinceArrest - c.journeyHoursExcluded)
    (hOk   : custodyCompliant c = true) :
    c.magistrateAuthorized = true := by
  unfold custodyCompliant effectiveCustodyHours at hOk
  simp only [Bool.or_eq_true, decide_eq_true_eq] at hOk
  cases hOk with
  | inl hLe   => omega
  | inr hAuth => exact hAuth

/-! ## 6. Gate 1 Starter Rule: BNSS s. 173(1) Zero FIR & e-FIR 3-Day Gate
    Status: `pending_human_review` (see GitHub Issue #2).
    Educational model only — NOT legal advice.
    Based on public BNSS, 2023 s. 173(1)(i)-(ii) (replaced CrPC 1973 s. 154). -/

inductive InformationMode where
  | oral       -- BNSS s. 173(1)(i)
  | electronic -- BNSS s. 173(1)(ii)
  deriving DecidableEq, Repr, BEq

structure FirSubmission where
  isCognizable          : Bool
  withinStationArea     : Bool
  mode                  : InformationMode
  signedByInformant     : Bool
  daysElapsedBeforeSign : Nat
  deriving DecidableEq, Repr, BEq

/-- Under BNSS s. 173(1), cognizable-offence information is accepted
    "irrespective of the area where the offence is committed" (Zero FIR). -/
def zeroFirEligible (f : FirSubmission) : Bool :=
  f.isCognizable

/-- Under BNSS s. 173(1)(ii), electronic information is taken on record on being
    signed by the person giving it within 3 days. -/
def efirTakenOnRecord (f : FirSubmission) : Bool :=
  match f.mode with
  | .oral       => f.isCognizable && f.signedByInformant
  | .electronic => f.isCognizable && f.signedByInformant && decide (f.daysElapsedBeforeSign ≤ 3)

example : zeroFirEligible
    { isCognizable := true, withinStationArea := false, mode := .electronic,
      signedByInformant := false, daysElapsedBeforeSign := 0 } = true := by decide

example : efirTakenOnRecord
    { isCognizable := true, withinStationArea := false, mode := .electronic,
      signedByInformant := true, daysElapsedBeforeSign := 3 } = true := by decide

example : efirTakenOnRecord
    { isCognizable := true, withinStationArea := false, mode := .electronic,
      signedByInformant := true, daysElapsedBeforeSign := 4 } = false := by decide

theorem zero_fir_ignores_station_area (f : FirSubmission) (areaFlag : Bool) :
    zeroFirEligible { f with withinStationArea := areaFlag } = zeroFirEligible f := by
  cases f
  rfl

theorem efir_requires_signature_within_three_days (f : FirSubmission)
    (hMode : f.mode = .electronic)
    (hRec  : efirTakenOnRecord f = true) :
    f.signedByInformant = true ∧ f.daysElapsedBeforeSign ≤ 3 := by
  unfold efirTakenOnRecord at hRec
  rw [hMode] at hRec
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hRec
  exact ⟨hRec.1.2, hRec.2⟩

theorem late_efir_not_taken_on_record (f : FirSubmission)
    (hMode : f.mode = .electronic)
    (hLate : 3 < f.daysElapsedBeforeSign) :
    efirTakenOnRecord f = false := by
  unfold efirTakenOnRecord
  rw [hMode]
  simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not]
  exact Or.inr (by omega)

/-! ## 7. Gate 1 Starter Rules: BNSS s. 35(3)/(5) & s. 173(3)
    Status: `pending_human_review` (see GitHub Issue #2).
    Educational models only — NOT legal advice. -/

/-- BNSS s. 35(3) & s. 35(5): notice of appearance and protection upon compliance. -/
structure NoticeCase where
  arrestRequiredUnder35_1 : Bool
  noticeIssued            : Bool
  personComplies          : Bool
  writtenReasonsRecorded  : Bool
  deriving DecidableEq, Repr, BEq

def noticeMandatory (n : NoticeCase) : Bool :=
  !n.arrestRequiredUnder35_1

def arrestPermittedUnder35_5 (n : NoticeCase) : Bool :=
  n.arrestRequiredUnder35_1 || !n.personComplies || n.writtenReasonsRecorded

example : noticeMandatory
    { arrestRequiredUnder35_1 := false, noticeIssued := true,
      personComplies := true, writtenReasonsRecorded := false } = true := by decide

example : arrestPermittedUnder35_5
    { arrestRequiredUnder35_1 := false, noticeIssued := true,
      personComplies := true, writtenReasonsRecorded := false } = false := by decide

theorem compliant_person_protected_without_reasons (n : NoticeCase)
    (hNoReq   : n.arrestRequiredUnder35_1 = false)
    (hComply  : n.personComplies = true)
    (hNoWrite : n.writtenReasonsRecorded = false) :
    arrestPermittedUnder35_5 n = false := by
  unfold arrestPermittedUnder35_5
  rw [hNoReq, hComply, hNoWrite]
  rfl

/-- BNSS s. 173(3): preliminary inquiry for cognizable offences punishable
    for 3 years or more but less than 7 years, with prior permission of an
    officer not below the rank of DySP, within 14 days. -/
structure PreliminaryInquiryRecord where
  isCognizable         : Bool
  maxPunishmentYears   : Nat
  hasPriorDyspApproval : Bool
  daysTaken            : Nat
  deriving DecidableEq, Repr, BEq

def preliminaryInquiryEligible (p : PreliminaryInquiryRecord) : Bool :=
  p.isCognizable && decide (3 ≤ p.maxPunishmentYears) && decide (p.maxPunishmentYears < 7)

def preliminaryInquiryValid (p : PreliminaryInquiryRecord) : Bool :=
  preliminaryInquiryEligible p && p.hasPriorDyspApproval && decide (p.daysTaken ≤ 14)

example : preliminaryInquiryValid
    { isCognizable := true, maxPunishmentYears := 5,
      hasPriorDyspApproval := true, daysTaken := 14 } = true := by decide

example : preliminaryInquiryValid
    { isCognizable := true, maxPunishmentYears := 5,
      hasPriorDyspApproval := false, daysTaken := 7 } = false := by decide

example : preliminaryInquiryValid
    { isCognizable := true, maxPunishmentYears := 5,
      hasPriorDyspApproval := true, daysTaken := 15 } = false := by decide

theorem prelim_inquiry_requires_dysp_and_14d (p : PreliminaryInquiryRecord)
    (hValid : preliminaryInquiryValid p = true) :
    p.hasPriorDyspApproval = true ∧ p.daysTaken ≤ 14 := by
  unfold preliminaryInquiryValid at hValid
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hValid
  exact ⟨hValid.1.2, hValid.2⟩

theorem prelim_inquiry_punishment_bounds (p : PreliminaryInquiryRecord)
    (hValid : preliminaryInquiryValid p = true) :
    3 ≤ p.maxPunishmentYears ∧ p.maxPunishmentYears < 7 := by
  unfold preliminaryInquiryValid preliminaryInquiryEligible at hValid
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hValid
  exact ⟨hValid.1.1.1.2, hValid.1.1.2⟩

end KeralaPoliceManual
