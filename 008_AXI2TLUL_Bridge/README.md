# 008_AXI2TLUL_Bridge

## IP overview and status

Bridge from AXI4 transactions to the TileLink-UL (TL-UL) protocol.

**Status (2026-11-29):** the specification (v0.1 draft) passes `vlsit_spec_tool.py check`. The RTL has 11 files: the VLSIT rule check passes with no warning, and Verilator `-Wall` lint gives no warning in three configurations. The simulation regression passes for 11 configurations with 3 seeds each, the 19 waveform scenarios match the figures of the specification, and 20 of 20 injected bugs are caught. Not run: formal proof, STA, synthesis, coverage; clock-domain and reset-domain crossing checks do not apply (one clock, one reset). Review report: `review/axi2tlul_review_2026-11-29.md`.

## Standard directory structure

~~~text
<IP>/
├── README.md             Overall IP description and current status
├── LICENSE               Usage terms and retained upstream notices
├── spec/
│   ├── README.md          Index of key specifications, registers, and figures
│   └── figures/           Block diagrams, waveforms, and specification figures
├── rtl/                   Active synthesizable RTL; the sole filelist is filelist.f
├── lint/                  Lint setup and retained lint evidence
├── cdc/                   Clock-domain-crossing analysis and reports
├── rdc/                   Reset-domain-crossing analysis and reports
├── sdc/                   Timing constraints and timing collateral
├── syn/                   Synthesis setup and evidence
├── research/              Source research and external references
├── verification/          Exactly five direct categories
│   ├── docs/              Flat folder for plans, reports, and documentation
│   ├── tests/             Reusable testcase sources and generators
│   ├── models/            Independent reference models
│   ├── env/               Testbench, BFMs, scripts, and configuration
│   └── sim/               Isolated runs and preserved run archives
├── review/
│   ├── reference/         Supporting review evidence
│   └── *.md               One Markdown report per review step
└── archive/               Historical source snapshots and inactive collateral
~~~

000_Common is a shared-library exception and does not use this per-IP layout. Existing self-contained simulation workspaces remain atomic under verification/sim/ where moving their internal files would invalidate recorded run inputs or relative-path assumptions. formal/ is used when a standalone formal environment can be separated safely; otherwise formal collateral remains inside that self-contained verification package.

## Tổng quan IP và trạng thái

Bridge from AXI4 transactions to the TileLink-UL (TL-UL) protocol.

**Trạng thái (2026-11-29):** đặc tả (bản nháp v0.1) qua `vlsit_spec_tool.py check`. RTL có 11 file: rule check VLSIT không có cảnh báo, lint Verilator `-Wall` không có cảnh báo ở ba cấu hình. Regression mô phỏng pass 11 cấu hình, mỗi cấu hình 3 seed; 19 waveform scenario khớp hình của đặc tả; bắt được 20 trên 20 lỗi cài vào. Chưa chạy: formal, STA, synthesis, coverage; kiểm tra crossing clock và reset không áp dụng (một clock, một reset). Báo cáo review: `review/axi2tlul_review_2026-11-29.md`.

## Cấu trúc thư mục chuẩn

~~~text
<IP>/
├── README.md             Mô tả IP và trạng thái có bằng chứng
├── LICENSE               Điều khoản sử dụng và thông báo nguồn
├── spec/
│   ├── README.md          Chỉ mục đặc tả, thanh ghi và hình vẽ chính
│   └── figures/           Sơ đồ khối, waveform và hình của đặc tả
├── rtl/                   RTL tổng hợp được; filelist duy nhất là filelist.f
├── lint/                  Cấu hình lint và bằng chứng lint
├── cdc/                   Phân tích và báo cáo crossing clock domain
├── rdc/                   Phân tích và báo cáo crossing reset domain
├── sdc/                   Ràng buộc và tài liệu timing
├── syn/                   Cấu hình và bằng chứng synthesis
├── research/              Nghiên cứu nguồn và tài liệu tham khảo
├── verification/          Đúng năm loại thư mục trực tiếp
│   ├── docs/              Thư mục phẳng chứa plan, report và tài liệu
│   ├── tests/             Testcase và script sinh testcase
│   ├── models/            Reference model độc lập
│   ├── env/               Testbench, BFM, script và cấu hình
│   └── sim/               Run mô phỏng và archive được giữ lại
├── review/
│   ├── reference/         Bằng chứng hỗ trợ review
│   └── *.md               Mỗi bước review có một report Markdown
└── archive/               Snapshot RTL cũ và tài liệu không còn hoạt động
~~~


Specification of a high-performance, low-latency bridge from AMBA AXI4 (Subordinate) to OpenTitan TL-UL (host), one clock, configurable data width, all outputs from flip-flops.

| Item | File |
|---|---|
| Design specification (22 sections, REQ-xxx, 19 waveforms, 6 FSMs) | `spec/AXI2TLUL_Bridge_Design_Specification.md` |
| Block diagram (draw.io, SVG, diagram spec) | `spec/figures/vlsit_block_diagram.*` |
| Waveforms (WaveJSON and SVG), FSM figures | `spec/figures/wf-001` to `spec/figures/wf-019`, `spec/figures/vlsit_fsm_*` |
| Reference IP research log and OpenTitan source files with checksums | `research/` |
| Verification guide (testbench, runner, configurations) | `verification/docs/verification_guide.md` |
| Review report of 2026-11-29 | `review/axi2tlul_review_2026-11-29.md` |

**Status (2026-11-29):** the specification (v0.1 draft) passes `vlsit_spec_tool.py check`. The RTL has 11 files: the VLSIT rule check passes with no warning, and Verilator `-Wall` lint gives no warning in three configurations. The simulation regression passes for 11 configurations with 3 seeds each, the 19 waveform scenarios match the figures of the specification, and 20 of 20 injected bugs are caught. Not run: formal proof, STA, synthesis, coverage; clock-domain and reset-domain crossing checks do not apply (one clock, one reset). Review report: `review/axi2tlul_review_2026-11-29.md`.
