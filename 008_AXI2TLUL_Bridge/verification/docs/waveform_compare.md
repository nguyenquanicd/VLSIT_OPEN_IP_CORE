# Simulated waveforms against the figures of the specification

Each scenario is simulated by `verification/tests/verificationvlsit_run_sim.py scenarios` on the delivered RTL (configuration CFG-BASE). The inputs of the bridge
are driven cycle by cycle from the input rows of the specification figure; the outputs of the figure are compared with the simulated ones
cycle by cycle (levels exactly, data labels decoded to values where the label has a value). Cycle 0 is the first cycle after the release of the reset.

| Waveform ID | Specification figure | Simulated waveform | Result | Note |
|---|---|---|---|---|
| WF-001 | [Specification](../../spec/figures/wf-001.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-001.svg) | MATCH | Same values in all 14 compared cycles |
| WF-002 | [Specification](../../spec/figures/wf-002.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-002.svg) | MATCH | Same values in all 6 compared cycles |
| WF-003 | [Specification](../../spec/figures/wf-003.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-003.svg) | MATCH | Same values in all 9 compared cycles |
| WF-004 | [Specification](../../spec/figures/wf-004.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-004.svg) | MATCH | Same values in all 10 compared cycles |
| WF-005 | [Specification](../../spec/figures/wf-005.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-005.svg) | MATCH | Same values in all 9 compared cycles |
| WF-006 | [Specification](../../spec/figures/wf-006.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-006.svg) | MATCH | Same values in all 11 compared cycles |
| WF-007 | [Specification](../../spec/figures/wf-007.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-007.svg) | MATCH | Same values in all 6 compared cycles |
| WF-008 | [Specification](../../spec/figures/wf-008.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-008.svg) | MATCH | Same values in all 9 compared cycles |
| WF-009 | [Specification](../../spec/figures/wf-009.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-009.svg) | MATCH | Same values in all 12 compared cycles |
| WF-010 | [Specification](../../spec/figures/wf-010.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-010.svg) | MATCH | Same values in all 7 compared cycles |
| WF-011 | [Specification](../../spec/figures/wf-011.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-011.svg) | MATCH | Same values in all 9 compared cycles |
| WF-012 | [Specification](../../spec/figures/wf-012.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-012.svg) | MATCH | Same values in all 9 compared cycles |
| WF-013 | [Specification](../../spec/figures/wf-013.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-013.svg) | MATCH | Same values in all 10 compared cycles |
| WF-014 | [Specification](../../spec/figures/wf-014.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-014.svg) | MATCH | Same values in all 9 compared cycles |
| WF-015 | [Specification](../../spec/figures/wf-015.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-015.svg) | MATCH | Same values in all 10 compared cycles |
| WF-016 | [Specification](../../spec/figures/wf-016.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-016.svg) | MATCH | Same values in all 12 compared cycles |
| WF-017 | [Specification](../../spec/figures/wf-017.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-017.svg) | MATCH | Same values in all 8 compared cycles |
| WF-018 | [Specification](../../spec/figures/wf-018.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-018.svg) | MATCH | Same values in all 8 compared cycles |
| WF-019 | [Specification](../../spec/figures/wf-019.svg) | [Simulation](../sim/axi2tlul_waveforms/wf-019.svg) | MATCH | Same values in all 10 compared cycles |
