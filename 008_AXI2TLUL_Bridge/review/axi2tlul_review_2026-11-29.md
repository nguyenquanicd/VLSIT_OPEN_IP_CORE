# AXI2TLUL Bridge: design analysis, check of a pasted critique, and fix proposals

Date: 2026-11-29. Scope: `spec/AXI2TLUL_Bridge_Design_Specification.md` (v0.1 draft), `rtl/` (10 files), `lint/`, `verification/`, `Makefile`.
No spec, RTL or test file was changed by this review. All proposals below are for approval.

## 1. What was run

| Check | Result |
|---|---|
| Base configuration, iverilog `-g2012 -DVLSIT_SYNTHESIS`, `verification/tests/verificationaxi2tlul_checks.sv` + `verification/env/verificationtb_axi2tlul.sv` | `assertion failures: 0, assertions never exercised: 0`, `PASS tb_axi2tlul` (this review, one configuration only) |
| `make verify` (the Makefile target) | Fails: the checks module is not on the command line (`Unknown module type: axi2tlul_checks`) |
| Micro test of `m_vlsit_axi2tlul_rsp_dec` alone (scratch, not kept) | One beat presented in the first cycle after reset release gives two orphan conditions (see F-1) |
| Not run | The other 7 regression configurations, the scenarios, the 16 mutants, formal, STA, synthesis |

## 2. Verdict on the pasted critique

| Item of the critique | Verdict | Evidence |
|---|---|---|
| Spec contradicts itself on when `o_tl_d_ready` rises; follow Section 7.3 and REQ-IF-006 (second cycle) | **Confirmed, and the proposal is right** | Section 6.3 line 341 says "from the first cycle after reset release". Section 7.3, REQ-IF-006, the port table, ASM-013, SVA-003, RTL `m_vlsit_axi2tlul_rsp_dec.sv` (`reg_ready` is 0 in reset, 1 after the first edge) and TB assertion TL-21 all say second cycle. Only line 341 is wrong. |
| The spec says three status pulses but lists four; check all four | **Confirmed** | Four outputs exist (6.2, 6.4 table, `m_vlsit_axi2tlul_evt`). "Three" remains at lines 52, 366, 579, 632, 696, 789. DEC-012 already records the split into four (DEC-021). |
| CFG-MIN has one ID context, so it cannot cover reorder between two IDs; use a 4-slot, 2-context configuration | **Confirmed** | CFG-MIN sets `PARA_NUM_ID_RD/WR` = 1, so all IDs share one queue and no overtaking exists. TEST-022 and the "different IDs may overtake" check name CFG-MIN. The runner has no configuration with 2 contexts and a small slot table (`min`: 2 slots, 1 context; `dw1024`: 4 slots, default contexts; `slots128`: 8 contexts). The proposed configuration is the right smallest case. |
| ASM items, orphan-response behavior, fairness and liveness should be split out for the owner to decide | **Confirmed, and incomplete** | 14 assumptions are unconfirmed (ASM-002, 004, 006 to 017). The critique does not mention F-1 to F-4 below, which come from the code. |

## 3. Findings from the design itself

Severity: H = can cause a wrong result in a legal system, M = spec or evidence gap, L = hygiene.

| ID | Sev | Finding | Evidence | Status |
|---|---|---|---|---|
| F-1 | M | Channel-D completion and the status pulses are not qualified by `reg_ready`. A beat presented while `o_tl_d_ready` = 0 (first cycle after release) is counted, then counted again when it is accepted. | `rsp_dec.sv:93-104` use `i_tl_d_valid` only. Scratch simulation: two orphan conditions for one beat. | Confirmed by simulation. Impact is small because the spec requires the device to be reset with the bridge, but REQ-RESET-003 says one pulse per orphan beat. |
| F-2 | M | `make verify` is broken, file names are damaged by the reorganization (`verificationtb_axi2tlul.sv`, `verificationvlsit_run_sim.py`), and the runner cannot start from the current layout: it looks for the testbench in `tests/` (it is in `env/`) and it fails on the `#` header lines of `rtl/filelist.f`. `verification/docs/verificationREADME.md` names files and folders (`logs/`, `waveforms_sim/`) that exist only inside `.tar` files. | Makefile `TB_SRCS`; runner line 69 and its filelist parser; folder listing. Reproduced: `python verificationvlsit_run_sim.py regress` stops with `tb_axi2tlul.sv: No such file`. | Confirmed. |
| F-3 | M | REQ-RTL-003 and lint evidence disagree. The spec requires lint with 0 warnings; `lint/lint_verilator.log` ends with `Exiting due to 14 warning(s)` (all UNUSEDSIGNAL on the ignored ports `awlock`, `awcache`, `awqos`, `awregion`, `arlock`, ...). Slang reports 0. Rule check reports a WARN, HIE-02, in `m_vlsit_axi2tlul_store.sv`. | Lint logs, `lint/rtl_rule_check_report.md`. | Confirmed. |
| F-4 | M | The regression `min` configuration uses `SRCW` 3, while CFG-MIN in the spec says `PARA_TL_SRC_W` 2, which is the legal minimum for 2 slots (`LPARA_SLOT_W + 1`). The smallest tag width is never exercised. | `verificationvlsit_run_sim.py:39`; spec Section 8 CFG-MIN. | Confirmed by reading. |
| F-5 | M | Priority modes (`PARA_ARB_MODE` 1 and 2) have no liveness statement. With continuous read requests in mode 1 a write never wins a tie. REQ-FUNC-013 gives a fairness bound only for mode 0. | `arb.sv:156-167`. | Design behavior, not a bug. Needs a stated decision. |
| F-6 | M | `RDATA` of a beat with a TL-UL error is `d_data` unchanged (ASM-007). OpenTitan defines the value on error as all ones (`DataWhenError`), so a device may return stale data on a non-OpenTitan fabric and the bridge forwards it. | Spec line 466; `research/opentitan_ref/tlul_pkg.sv:44`. | Confirmed by reading. Needs a decision. |
| F-7 | M | The wide configurations (DW above 32) cannot be used with the OpenTitan integrity blocks that Section 18 and DEP-003 point to. In the downloaded `tlul_pkg.sv`, `DataMaxWidth` is 32 and `data_intg` is 7 bits for that width. | `tlul_pkg.sv:33-34`; spec Sections 1.1, 18, DEP-003. | Confirmed by reading. Not stated in the spec. |
| F-8 | L | Documentation counts disagree: main `README.md` lists `wf-001` to `wf-018` and gives 125 and 128 verification files in two places; `spec/README.md` says 19 waveforms (`wf-019` exists). | READMEs, `spec/figures/`. | Confirmed. |

## 4. Proposed spec fixes

Each fix is one edit. IDs for new requirements continue the existing numbering.

| # | Place | Change |
|---|---|---|
| S-1 | Section 6.3, line 341 | Replace "from the first cycle after reset release" by "from the second cycle after reset release (REQ-IF-006)". |
| S-2 | Section 7.3, reset behavior item 2 | Define the cycles: "Cycle 1 is the cycle that ends at the first rising edge of `i_clk_main` at which `i_rst_n_main` is sampled high. The ready outputs are 0 in cycle 1 and 1 from cycle 2." Add: "A TL-UL beat presented in cycle 1 is not accepted and has no effect until cycle 2." |
| S-3 | Lines 52, 366, 579, 632, 696, 789 | "three" status pulses becomes "four" (`o_evt_orphan_resp`, `o_evt_bad_resp`, `o_evt_axi_err_rd`, `o_evt_axi_err_wr`). Line 696: "all four pulses covered". Add a rule to the glossary or Section 6.4: the number of status outputs is stated once, in Section 6.4, and other sections refer to it. |
| S-4 | Section 8 configuration table and Section 4 | Add `CFG-ID2`: `PARA_NUM_RD` 4, `PARA_NUM_WR` 4, `PARA_NUM_ID_RD` 2, `PARA_NUM_ID_WR` 2, `PARA_AXI_ID_W` 2, `PARA_TL_SRC_W` 3, DW 32. Verification target: TEST-022, TEST-007. Remove CFG-MIN from the "different IDs may overtake" part of TEST-022 and say CFG-MIN covers slot exhaustion and a single context only. |
| S-5 | REQ-RESET-003, REQ-ERR-005 | State "one pulse per accepted beat": a beat is a channel-D handshake (`i_tl_d_valid` and `o_tl_d_ready`). |
| S-6 | New requirement REQ-FUNC-021 (liveness) | "With `PARA_ARB_MODE` 1 or 2 the lower-priority direction may be delayed without bound while the other direction requests every cycle; with mode 0 neither direction waits more than one grant of the other." Add the decision to Section 20 so the owner can instead choose a starvation limit parameter (see R-5). |
| S-7 | Section 9 row for `RDATA` with TL-UL error and ASM-007 | Decide between (a) forward `d_data`, (b) return all ones as OpenTitan does, (c) return 0 as for an illegal burst. Option (c) makes the output independent of the device and matches the illegal-burst case. State the choice as a DEC and update REQ-ERR-001. |
| S-8 | Sections 1.1 and 18, DEP-003 | Add: "The OpenTitan integrity blocks assume 32-bit data; for `PARA_DATA_W` above 32 the integrity fields stay at their default and the target device shall not check integrity." |
| S-9 | Section 20 | Split the table in three: decisions, assumptions that carry risk (ASM-002, 004, 007, 012, 017), assumptions that are choices of style (ASM-006, 008 to 011, 013 to 016). Recommended answers are in Section 6. |
| S-10 | Section 8 CFG-MIN | Keep `PARA_TL_SRC_W` 2 and make the regression use it (see V-2). |

## 5. Proposed RTL fixes

| # | File | Change | Cost |
|---|---|---|---|
| R-1 | `rtl/m_vlsit_axi2tlul_rsp_dec.sv` | Qualify the channel-D beat with `reg_ready`: use `w_beat = i_tl_d_valid & reg_ready` in `o_rd_cmp_valid`, `o_wr_cmp_valid`, `o_orphan` and `o_bad`. | 1 AND gate, no port change, closes F-1. |
| R-2 | `rtl/m_vlsit_axi2tlul_top.sv` (and the rule check) | Use a lint waiver comment for the ignored AXI sideband ports, or consume them in a documented `unused` sink, so Verilator `-Wall` gives 0 warnings (F-3). Prefer the waiver; the sink adds logic. | None for logic. |
| R-3 | `rtl/m_vlsit_axi2tlul_store.sv` | Split the instance and the logic (HIE-02): move the array into a leaf module, keep the wrapper structural. | Small refactor; re-run the macro configuration. |
| R-4 | Rd/Wr ROB (only if S-7 chooses (b) or (c)) | Gate `o_axi_rdata` with the error flag of the slot when the R register is loaded. | A mux term in the R register path; check timing. |
| R-5 | `rtl/m_vlsit_axi2tlul_arb.sv` (only if the owner wants a bound for modes 1 and 2) | Add `PARA_ARB_LIMIT`: after N consecutive grants to the preferred direction, one tie goes to the other. | One counter; changes REQ-FUNC-014. Do not do it unless chosen. |

No RTL change is proposed for the d_ready timing: the RTL already matches S-1.

## 6. Recommended answers for the open assumptions

| ASM | Recommendation | Reason |
|---|---|---|
| 002 d_ready always 1 | Accept | Safe because a slot is reserved per request. Add R-1. |
| 004 orphan discarded and counted | Accept with S-5 and R-1 | There is no timeout, so discarding is the only safe action. |
| 006 PutFullData only for a full mask | Accept | Matches the TL-UL rule that a partial mask needs PutPartialData. |
| 007 RDATA on error | Choose (c), RDATA 0 (S-7) | Deterministic, no stale data leaked. Needs the owner's decision. |
| 008 one AW burst at a time | Accept | The effect is bounded by REQ-PERF-005. |
| 009 no input registers | Accept | Matches the request: outputs only are registered. State the input-to-register timing in TBD-001 when numbers exist. |
| 010 `a_user` width 18 | Accept, confirm against the target `top_pkg` at integration | Spec says it was not read. |
| 011 ignore `d_size`, `d_param`, `d_sink`, `d_user` | Accept | Add a lint-friendly sink (R-2). |
| 012 WLAST mismatch | Accept | Pulses `o_evt_axi_err_wr`. |
| 013 ready one cycle later | Accept with S-1 and S-2 | Already implemented. |
| 014 three arbitration modes | Accept with S-6 | Needs the liveness statement. |
| 015 payload reset to 0 | Accept | Costs area, avoids X. |
| 016 one power domain | Accept | |
| 017 burst longer than half the table does not overlap | Accept | Deadlock freedom is worth the throughput limit. Document the limit in the datasheet figures. |

## 7. Proposed verification fixes

| # | Change |
|---|---|
| V-1 (DONE 2026-11-29) | Bring the verification folder to the layout rules of `VLSIT_OPEN_IP_CORE/README.md`: (a) rename the files whose names were glued by the reorganization (`verificationtb_axi2tlul.sv` to `env/tb_axi2tlul.sv`, `verificationaxi2tlul_checks.sv` to `tests/axi2tlul_checks.sv`, `verificationvlsit_run_sim.py` to `tests/vlsit_run_sim.py`); (b) make the runner read the testbench from `../env/`, skip `#` comment lines of `rtl/filelist.f` (it only skips `//` lines now and fails on the current file), and write runs to `verification/sim/<run>/` and the comparison report to the flat `verification/docs/`; (c) make `make verify` compile the checks file with `-DVLSIT_SYNTHESIS` and write its build output under `verification/sim/`, not a `build/` folder at the IP root; (d) do not create `logs/` or `waveforms_sim/` under `verification/` (not allowed); fix `verification/docs/verificationREADME.md` to the real paths. The three `.tar` archives stay directly in `verification/sim/`. |
| V-2 (DONE 2026-11-29) | Change the `min` configuration to `SRCW` 2 and add `('id2', {'IDW': 2, 'SRCW': 3, 'NRD': 4, 'NWR': 4, 'NIDR': 2, 'NIDW': 2})`. |
| V-3 (DONE 2026-11-29, (d) is covered by the existing `arb_order`) | Add directed tests: (a) beat presented in cycle 1 after reset gives one orphan pulse; (b) in `id2`, two bursts with different IDs and reversed device responses; (c) a third ID waits until a context is free; (d) arbitration mode 1 with continuous reads, a write waits (documents F-5). |
| V-4 | Add the four-pulse check: each of the four `o_evt_*` outputs is covered, and no two outputs share a source. |
| V-5 | Re-run all 8 configurations, the scenarios and the mutants after R-1; the old results were produced before this review and were not retained as evidence in this folder. |

## 8. Suggested order

1. Apply S-1, S-3, S-5 and R-1 (spec text and a one-gate fix). No decision needed.
2. Decide S-6, S-7, S-8 (owner decisions), then apply the matching RTL change if any.
3. Apply V-1 to V-4, then the full regression (V-5).
4. Apply R-2, R-3 and the documentation counts (F-8) last, because they only affect hygiene.

## 9. Limits of this review

- Only the base configuration was simulated. The other findings are from reading the spec, the RTL, the logs and the OpenTitan source files stored in `research/`.
- The ROB and request-engine files (`rd_rob`, `wr_rob`, `rd_req`, `wr_req`) were not read line by line; the top and the skid slices were not read. No functional bug was looked for there beyond what the existing regression exercises.
- No formal run, STA, synthesis or coverage report exists in this folder.

## 10. Status of applied changes (2026-11-29)

Applied: S-1, S-3, S-5, R-1 (one-gate fix in `rsp_dec`), V-1 (layout of `verification/`, runner, Makefile, `verification/docs/verification_guide.md`). Re-run from the new layout with `python verification/tests/vlsit_run_sim.py all`: regress 8 configurations seed 1 PASS (the earlier scratch run covered seeds 1 to 3, 24 of 24 PASS), 19 of 19 scenarios MATCH, 17 of 17 mutants CAUGHT; `make verify` PASS. Not applied: S-2, S-4, S-6 to S-10, R-2 to R-5, V-2 to V-5.

V-2 and V-3 applied the same day: configuration `min` now uses `SRCW` 2, configuration `id2` was added (NRD 4, NWR 4, NIDR 2, NIDW 2, IDW 2, SRCW 3), assertions REL-16 to REL-19 and the directed tests `cycle1_beat`, `id_overtake`, `ctx_exhaust` were added to the testbench, and a mutant `beat_not_gated` to the runner. Strength check: with `m_vlsit_axi2tlul_rsp_dec.sv` as it was before R-1, REL-16 fails (`cycle-1 beat: 2 orphan pulses (expected 1)`); with the fixed file it passes.

## 11. Owner decisions applied (2026-11-29)

| Item | Decision | Applied |
|---|---|---|
| S-6 | Option B: round-robin is the least-recently-granted order of the two directions (idea of the `ArbBalanceRR` arbiter reduced to two requesters, no code reused); priority modes get `PARA_ARB_LIMIT` (0 = fixed priority, default) | RTL `arb` and `top`, spec REQ-FUNC-013/014/021, DEC-023, parameter table, 10.4, TEST-011; testbench model of the grant order; configurations `rdlim`, `wrlim`; mutant `arb_limit_ignored` |
| S-7 | Option (c): RDATA 0 on every SLVERR read beat | RTL `rd_rob` (bypass and stored path), spec REQ-ERR-001, section 9, ERR-001, DEC-022 (ASM-007 closed), figure `wf-011` redrawn, assertion REL-20, mutant `rdata_error_forwarded` |
| S-8 | Spec only: integrity blocks of OpenTitan assume 32-bit data | Spec sections 1.1 and 18, DEP-003 |
| S-2, S-4 | Done with the above because the new tests refer to them | Cycle definition in 7.3, CFG-ID2, CFG-RDLIM, CFG-WRLIM, CFG-MIN note |

The wait bound of the priority modes is N grants of the preferred direction, counted over ties only: a tie needs both requests and a free A register. Not applied: S-9, S-10 (S-10 is already true in the runner), R-2, R-3, V-4, V-5.

## 12. Specification update to the skill vlsit-asic-ip-microspec (2026-11-29)

`vlsit_spec_tool.py check` went from 2 errors to PASS (0 errors, 22 sections).

- R-057: `figures/vlsit_block_diagram.json` added beside the block diagram (copy of the generator spec; a rebuild of the diagram fails in the current tool version with `EXTERNAL NOT PLACED: AXB`, so the existing `.drawio` and `.svg` were kept).
- R-068 to R-071: section 10.1 rewritten as six named FSMs (read and write request engines, output register, reorder slot, ID context, R path), each with figure, state table (entry, behavior, exit, outputs, hold) and transition table (trigger, exact condition, priority). The figures were built by `vlsit_fsm_diagram.py` from `figures/vlsit_fsm_*.json`: crossings 0, connector conflicts 0, label conflicts 0, node hits 0 for all six. DEC-024 records that hold loops are not drawn (deviation from FSM-005, the tool cannot close the geometry with them). The four lifecycle FSMs are flag-encoded in the RTL, and their state names are specification names. The two engine FSMs use the RTL names `ENUM_ST_*`.
- R-074: the 19 waveform SVG files were rendered again with a wider cell so that every label fits. `vlsit_waveform_svg.py check` needs the same cell: `--cell 48` for wf-001, 003, 004, 005, 007, 008, 009, 010, 013, 017; `--cell 60` for wf-006, 012, 014, 015, 018, 019; `--cell 72` for wf-002, 011, 016. At the default cell of 36 the check still reports labels that do not fit. The WaveJSON sources are unchanged, so the 19 scenarios still compare against the same signals.
- Not changed: RTL, verification, the other spec sections.

## 13. Open items closed in the last round (2026-11-29)

| Item | Result |
|---|---|
| R-2 lint warnings | The 14 UNUSEDSIGNAL warnings are removed with one waiver pair `verilator lint_off/lint_on UNUSEDSIGNAL` around the port list of `m_vlsit_axi2tlul_top` (the ignored inputs are listed in a comment). Verilator `-Wall` gives 0 warnings in the default, `PARA_STORE_MACRO` 1 and `PARA_ARB_LIMIT` 3 configurations. A per-port waiver and a sink module were tried: the first breaks rule FIL-06, the second adds a module. |
| R-3 HIE-02 | `m_vlsit_axi2tlul_store` is now structural; the inferred array moved to the new leaf `m_vlsit_axi2tlul_store_array` (added to `rtl/filelist.f` and to the table of section 14.2). The VLSIT rule check passes with 0 warnings; `lint/rtl_rule_check_report.md` is regenerated. |
| V-4 status pulses | New assertion REL-21 (`axi2tlul_checks.sv`): the orphan and bad-response pulses never occur together and all four pulses are low in reset. |
| S-9 assumptions | New section 20.1 groups the open assumptions by risk with the recommended answer. |
| F-8 documentation | `README.md` status and key-file table updated with measured results, `spec/figures` path typo fixed, `spec/README.md` counts updated. |

Final run on the changed RTL: regress 11 configurations x 3 seeds 33 of 33 PASS, scenarios 19 of 19 MATCH, mutants 20 of 20 CAUGHT.
