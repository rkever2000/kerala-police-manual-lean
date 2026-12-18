import KeralaPoliceManual

open KeralaPoliceManual

private def formatStatus : CitationStatus → String
  | .mappedReplacement newRef note   => s!"-> {newRef.format} ({note})"
  | .omittedWithNearest nearest note => s!"-> OMITTED; nearest {nearest.format} ({note})"
  | .repealedUnmapped note           => s!"-> REPEALED (no direct replacement: {note})"

def main : IO Unit := do
  IO.println "=== Kerala Police Manual (Synthetic Starter) Audit ==="
  IO.println s!"Orders scanned: {sampleOrders.length}"
  IO.println s!"Stale citations: {allStaleCitations.length}"
  for f in allStaleCitations do
    let status := match f.replacement with
      | some s => formatStatus s
      | none   => "-> UNMAPPED (add to repealMap)"
    IO.println s!"  [{f.orderId.format}] {f.cited.format} {status}"
  IO.println s!"Broken internal refs: {brokenInternalRefs.length}"
  for b in brokenInternalRefs do
    IO.println s!"  [{b.fromOrder.format}] -> missing {b.missing.format}"
  IO.println s!"Undefined terms: {undefinedTerms.length}"
  for u in undefinedTerms do
    IO.println s!"  [{u.orderId.format}] undefined term '{u.term}'"
  IO.println s!"Open-textured (discretion-tagged) orders: {discretionOrders.length}"
  for d in discretionOrders do
    IO.println s!"  [{d.format}] requires human legal review"
  IO.println s!"Citation-clean procedural orders: {cleanProceduralOrders.length}"
  for c in cleanProceduralOrders do
    IO.println s!"  [{c.format}]"
  let sampleEfir : FirSubmission := {
    isCognizable := true, withinStationArea := false, mode := .electronic,
    signedByInformant := true, daysElapsedBeforeSign := 3
  }
  IO.println "Gate 1 (pending_human_review): BNSS s. 173(1) Zero FIR & e-FIR 3-day check"
  IO.println s!"  Sample out-of-area e-FIR signed on day 3 -> eligible={zeroFirEligible sampleEfir}, takenOnRecord={efirTakenOnRecord sampleEfir}"
  let sampleNotice : NoticeCase := {
    arrestRequiredUnder35_1 := false, noticeIssued := true,
    personComplies := true, writtenReasonsRecorded := false
  }
  IO.println s!"  BNSS s. 35(3)/(5) compliant notice -> mandatory={noticeMandatory sampleNotice}, arrestPermitted={arrestPermittedUnder35_5 sampleNotice}"
  let samplePrelim : PreliminaryInquiryRecord := {
    isCognizable := true, maxPunishmentYears := 5,
    hasPriorDyspApproval := true, daysTaken := 14
  }
  IO.println s!"  BNSS s. 173(3) 5y prelim inquiry (DySP ok, day 14) -> valid={preliminaryInquiryValid samplePrelim}"
