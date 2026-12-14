# Quyết định đã đưa ra khi dựng (ghi lại từ sổ theo dõi, 2026-12-14)

Mỗi dòng: quyết định — lý do — rủi ro nếu sai. Nguồn: sổ theo dõi 3 kế hoạch trong docs/superpowers/plans/.

## qt2-nhap-hang
- Ruling: during QT2 slice, check_solution pass = no errors except đề-level requirement errors from check_requirements ("Chưa có Document nào", "cần ít nhất 1 Information register", "cần ít nhất 1 Accumulation register", "cần ít nhất 2 vai trò", "cần ít nhất 2 báo cáo") — those need later slices — cost if wrong: a real error hidden among them; reviewer checks the full list.
- Task 1: implementer DONE_WITH_CONCERNS, commit 9d0e45d. Concern1 (ConfigurationExtensionCompatibilityMode=8_3_27) = correctness → resumed implementer to set 8_3_22. Ruling: concern2 WriteFails unused until Task 2 — accepted — cost: untested helper until T2 build. Ruling: concern3 lint-bsl skipped (no Java) — accepted — cost: BSL LS warnings unseen.
- Ruling: Minor "WriteFails catch-all" → from Task 2, rejection checks also assert the expected user message via GetUserMessages(True) (helper WriteFailsWith) — avoids false PASS from lock/rights errors — cost: one more helper.
- Ruling: Minor "Check status lạ" in check_solution → fold into Task 2 (else-branch err) — cost: none.
- Ruling: Minor1 LineNumberLength → Task 3 makes clone_object.py write 5 when CompatibilityMode < Version8_3_27 (and check_solution errs on ≠5) — prevents load errors in every later TS — cost: small tool change.
- Ruling: Minor3 Items local ReportError/var Message → Task 3 switches Items to PostingServer.ReportError (UserMsg) — cost: none.
- Ruling: Minor2 Items BeforeWrite skips CheckFilling when only DeletionMark is being set → Task 3 — cost: none.
- Ruling: Minor2b Items BeforeWrite→CheckFilling is a deviation from metadata-plan → Task 3 records it in metadata-plan Items module — cost: none.
- Ruling: Minor2 Goods.Item FillChecking=ShowError and Minor3 CurrentEmployee guard (UserName()="" → empty ref) folded into Task 4 — small, same slice — cost: Task 4 diff touches GoodsReceipt/ServiceServer.
- Ruling: Pattern for later posting documents: BeforeWrite calls CheckFilling() when WriteMode=Posting (programmatic posting skips FillCheckProcessing) — carry into QT3+ plans.
- Ruling: re-review Minor "$p.ExitCode may be $null without -Wait" → fold into Task 5: add `$null = $p.Handle` after Start-Process — cheap guard — cost: none.
- Task 4: minor (deferred): Kill() race/throw before printing log on timeout; Except Text.Write unprotected; 900 s applies to DESIGNER too.
- Task 5: minor (deferred): set_role_rights lacks Configuration (→ plan 2 Task 1); AccessRight checks only InteractivePosting (→ plan 2 Task 5 adds Update/UndoPosting checks); Warehouse/Accountant no View on Management subsystem (by matrix).
- Ruling: whole-branch final review deferred to end of the last build plan (same branch design/nuoc-sach-hp) — one broad review instead of one per slice — cost: cross-slice issues found later.

## qt1-qt3-ban-hang
- Task 1: implementer DONE_WITH_CONCERNS 01b5c78. Ruling: SystemAdministrator Output/SaveUserData reorder to FullRights template order accepted — same rights, Designer order — cost: none.
- Ruling: Minor set_role_rights config_name None guard + bsl-coding skill mention of SelfCheckServer folded into Task 2 — cost: none.
- Ruling: CommonForm ConstantsForm has no platform sample to clone → implement as DataProcessor `SystemSettings` ("Tham số hệ thống", cloned from SampleDataProcessor which has a Form): form attributes for the 2 constants, OnCreateAtServer reads, Save command writes Constants.X.Set() at server; update metadata-plan (Common form row → DataProcessor) — keeps "clone, never hand-write" rule — cost: one DataProcessor instead of CommonForm.
- Ruling: Minors folded into Task 3: SystemSettings form Synonym/Title "Tham số hệ thống"; SaveAtServer validates threshold 0..100 and days >= 0; customer phones → clearly fictional 0900 000 00x — avoid colliding with real numbers — cost: none.
- Ruling: Minor 5 (SystemSettings "R U" → rights Use, View; Director needs Read+Update on both constants) carried to Task 5 dispatch.
- Ruling: Quotation/SalesOrder TS warnings "Wrong property FillFromFillingValue/FillValue" → clean in Task 5 — cosmetic load warnings — cost: none.
- Ruling: folded into Task 5: IA Filling split loop uses Int quantity / last-row condition `Counter >= Row.Quantity`; Technician/TechLead Insert/Update InstalledEquipment + Read Customers; Quotation/SalesOrder TS FillFromFillingValue/FillValue warnings cleanup; SystemSettings "R U" → Use, View + Director Read/Update constants.
- Task 4: minor (deferred): SerialNumber uniqueness / orphan cards if form closed unsaved.

## qt4-qt5-bao-cao
- Ruling: carried minors → Task 3: R2 SliceLast(ENDOFPERIOD(&ReportDate, DAY)) for consistency with Balance; reports-plan.md R2 query text synced to code (Balance(ENDOFPERIOD...)) — doc feeds PDF — cost: none.
- EXTERNAL REVIEW (user, DANH-GIA-ban-sua-vong-2.docx) checked vs src/cf @ Task1-in-progress:
- Ruling: insert Task 1b (fixes 1,4,6 + verify 2 + docs) after Task 1 review, before Task 2 — reviewer-flagged security/correctness — cost: one extra task.
- Ruling: MaintenanceOrder.Customer FillChecking=ShowError → fold into Task 1b (debt to empty customer otherwise) — cost: none.
- Ruling: review Minor1 (Customer auto from Equipment.Owner in BeforeWrite) folded into Task 1b.
- Task 1b: implementer DONE e0c4601 (51 Check PASS). FINDING: external review item 1 WRONG — removing FR Record.Period fails seed "Record is invalid! Period cannot be empty!" on 8.3.27/compat 8.3.22; line restored with comment.
- Ruling: skill bsl-coding sections 7-8 (DemoDataServer→BuildServerCall) folded into Task 2; check FR_Period_Auto keeps name but now asserts Period = document date — cost: none.
- Ruling: fold into Task 2: rename check FR_Period_Auto → FR_Period_EqualsDocDate; metadata-plan note "theo số chứng từ" → "theo vị trí chứng từ (ngày, rồi thứ tự ghi)"; bsl-coding skill §7-8 → BuildServerCall.
- Task 1b: minor (deferred): OtherOrderExists no lock (concurrency, accepted).
- Ruling: Minor1 back-dated CashReceipt overpay → Task 5 adds a current-balance check (Balance without boundary < 0 → error) in CashReceipt.Posting + check CR_BackdatedOverPay — cheap, closes real hole — cost: none.
- Task 2: minor (deferred): seed full pay via Round(Total*100/100) (Total integer → ok); PostingChangeBlocked asserts message only.
- Ruling: fold into Task 4: reports-plan R6 filter text = Technician only (drop PlannedDate); R6 red appearance also covers PlannedDate grouping field.
- Task 4: implementer DONE 8701eb9 (66 Check PASS). FINDING: DCS parameter expression CurrentDate() overrode settings values → earlier date-based report checks ran on system date; fixed in all 6 reports (StandardBeginningDate defaults). Doc rows R1/R2/R6 "CurrentDate()" → Task 5.
- Ruling: Task 5 also carries: CashReceipt current-balance check + CR_BackdatedOverPay; date dataParameters userSettingID (ReportDate/BeginOfPeriod/EndOfPeriod) in 6 reports; remove BOM from docs/design/reports-plan.md line 1.
- FINAL REVIEW: dispatched opus on 44985b2..59c1a92 with triage list all-rulings-and-deferred.md
- FINAL REVIEW: Not ready — Important I1 (negative qty / discount range), I2 (GI↔IA chain: IA from unposted GI; GI undo/repost after IA), I3 (Customer not forced from basis on IA/GI/MO), I4 (stock current-balance check in GI/MO), I5 docs internal traces (→ PDF stage, design docs stay internal), I6 lower-platform restore untestable (→ state build platform + compat in PDF). Minors M1–M9.
- Ruling: one fix wave = I1–I4 + M1, M2, M3, M4, M7, M8 (Version "1.0"; Vendor after team name) with self-checks; M5, M6 parked (low risk, documented as intended); I5 handled by doc-writer (clean PDF, docs/design remain internal); I6 → PDF states platform 8.3.27 build, compat 8.3.22, + ask BTC; M9 at packaging — cost if wrong: jury finds residual edge cases.

