# Verification of m_vlsit_axi2tlul_top

Simulation only (iverilog, `-g2012 -DVLSIT_SYNTHESIS`). There is no formal proof, no coverage measurement, no STA, and no CDC check (single clock).

The layout follows the IP rules of `VLSIT_OPEN_IP_CORE/README.md`: sources in `env/` and `tests/`, runs in `sim/`, documents flat in this folder.

## Files

| File | Purpose |
|---|---|
| `../env/tb_axi2tlul.sv` | Self-checking testbench: AXI4 manager model, TL-UL device model with random delay and reordering, scoreboard, directed phases (latency, burst continuity, arbitration order, wrong opcode, orphan response, reset in traffic), random batches, and a scenario mode that drives the inputs of a specification figure |
| `../tests/axi2tlul_checks.sv` | Protocol and requirement assertions (clocked check tasks with hit and fail counters); every assertion must fire at least once (rule R-025) |
| `../tests/vlsit_run_sim.py` | Runner: `regress` (8 configurations x seeds), `scenarios` (19 figures of the specification compared cycle by cycle), `mutants` (20 RTL mutants) |
| `../sim/axi2tlul_logs/` | Logs and diffs of the last runner run; `mutation_result.md` lists the mutants |
| `../sim/axi2tlul_waveforms/` | VCD-derived waveforms of the scenarios |
| `waveform_compare.md` | Comparison of the simulated waveforms with the specification figures (written by `scenarios`) |
| `../sim/make_verify/` | Output of `make verify` (compiled model and log) |
| `../sim/sim*_legacy*.tar`, `../sim/sim*_root_build.tar` | Preserved archives of the earlier layout (`verification/logs`, `verification/waveforms_sim`, root `build/`) |

## Run

Put `C:\Tools\oss-cad-suite\bin` and `lib` on `PATH`, then, from the IP folder:

```bash
make verify                                   # base configuration, one seed
python verification/tests/vlsit_run_sim.py regress --seeds 1,2,3
python verification/tests/vlsit_run_sim.py scenarios
python verification/tests/vlsit_run_sim.py mutants
```

A run passes when `assertion failures: 0, assertions never exercised: 0` and the line `PASS tb_axi2tlul` are printed.

## Configurations

`base` (default), `wide` (DW 256, AW 40, NRD 32), `macro` (storage macro option, DW 64, NRD 64), `min` (2 slots, 1 ID, `a_source` 2 bits), `id2` (4 slots, 2 ID contexts), `rdprio`, `wrprio` (arbitration modes), `rdlim`, `wrlim` (priority modes with `PARA_ARB_LIMIT` 3 and 2), `dw1024` (NRD 4), `slots128` (128 slots per direction).

## Testbench notes

- Burst continuity (REL-12) depends on the slot count: a burst needs one free read slot per beat, so the burst length is 8 beats for NRD >= 8, 4 beats for NRD >= 4, and 2 beats below that; two bursts back to back are checked for NRD >= 16.
- Event counting is per output: `o_evt_axi_err_rd` for illegal AR, `o_evt_axi_err_wr` for illegal AW and WLAST mismatch (DEC-021).
- The tags (`a_source`) seen in the figures are the ones of the lowest-free-slot allocation (DEC-020).
- Directed tests of phase 3b (assertions REL-16 to REL-19): `id_overtake` (two IDs, the device answers the newest request first: the second ID overtakes with two contexts, the order is kept with one), `ctx_exhaust` (NIDR + 1 IDs while the device is paused: only NIDR requests leave, then every burst completes), `cycle1_beat` (a channel-D beat in the first cycle after reset gives one orphan pulse). The device model has two knobs for them, `dev_pause` and `dev_rev`; they are 0 in the random batches, so the random sequences did not change.
- Arbitration (REQ-FUNC-013, 014, 021, DEC-023) is checked by `arb_order` (REL-15): 8 read and 8 write requests in a tie, the expected order is computed in the testbench from the specification (mode 0 alternates; mode 1 or 2 grants the preferred direction, except every (N+1)th tie when `PARA_ARB_LIMIT` = N above 0).
- A read beat that completes with SLVERR carries RDATA 0 (DEC-022, REL-20); the device model returns all ones on a read error, so a forwarded value is detected.
- A channel-D beat counts only when `i_tl_d_valid` and `o_tl_d_ready` are both 1 (REQ-RESET-003, REQ-ERR-005).
