# Injected bugs (a copy of the RTL, the delivered RTL is untouched)

| Bug | Result |
|---|---|
| wr_opcode_always_partial | caught: ASSERT FAIL @7735000: equest equals the expected write beat (REQ-FUNC-002, 003, 004, 005, 006) |
| wr_mask_or | caught: ASSERT FAIL @7705000: equest equals the expected write beat (REQ-FUNC-002, 003, 004, 005, 006) |
| wrap_as_incr | caught: ASSERT FAIL @9775000:  Get request equals the expected read beat (REQ-FUNC-001, 003, 004, 008) |
| fixed_as_incr | caught: ASSERT FAIL @7745000:  Get request equals the expected read beat (REQ-FUNC-001, 003, 004, 008) |
| no_4k_check | caught: ASSERT FAIL @53965000:  Get request equals the expected read beat (REQ-FUNC-001, 003, 004, 008) |
| rlast_zero_bypass | caught: ASSERT FAIL @155000: AXI-17 RLAST on the beat ARLEN+1 only (IHI0022H A3.4.1, REQ-FUNC-001) |
| interleave_allowed | caught: ASSERT FAIL @8655000: REL-06 R and B in order for equal ID, RID and BID right (REQ-FUNC-009) |
| error_ignored_read | caught: ASSERT FAIL @50715000: REL-05 device error gives SLVERR on the beat or burst (REQ-ERR-001, 002) |
| error_ignored_write | caught: ASSERT FAIL @48785000: REL-05 device error gives SLVERR on the beat or burst (REQ-ERR-001, 002) |
| sticky_error_lost | caught: ASSERT FAIL @48785000: REL-05 device error gives SLVERR on the beat or burst (REQ-ERR-001, 002) |
| d_ready_late | caught: ASSERT FAIL @55000: TL-21 d_ready 1 from the second cycle after reset (REQ-IF-006) |
| src_direction_lost | caught: simulation timeout |
| instr_type_inverted | caught: ASSERT FAIL @7715000:  Get request equals the expected read beat (REQ-FUNC-001, 003, 004, 008) |
| read_priority_ignored | caught: ASSERT FAIL @3415000: ration order of simultaneous read and write requests (REQ-FUNC-013, 014) |
| arb_limit_ignored | caught: ASSERT FAIL @3415000: ration order of simultaneous read and write requests (REQ-FUNC-013, 014) |
| rdata_error_forwarded | caught: ASSERT FAIL @50845000: n SLVERR read beat, device error or illegal burst (REQ-ERR-001, DEC-022) |
| beat_not_gated | caught: ASSERT FAIL @7545000: se for one beat presented in the first cycle after reset (REQ-RESET-003) |
| orphan_not_reported | caught: ASSERT FAIL @5395000: orphaned response gives one orphan pulse and no AXI effect (REQ-ERR-005) |
| evt_rd_wr_merged | caught: ASSERT FAIL @88885000: t_axi_err_wr once per illegal burst or WLAST mismatch (REQ-ERR-003, 006) |
| illegal_event_lost | caught: ASSERT FAIL @88885000: t_axi_err_wr once per illegal burst or WLAST mismatch (REQ-ERR-003, 006) |

Caught: 20 of 20.
