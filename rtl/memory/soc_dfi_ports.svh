// Four DFI phases. All data and commands transfer on clk when dfi_ce is high.
// This is a synchronous digital interface, not a board-level DDR pinout.
  output logic         dfi_ce,
  output logic [59:0]  dfi_address,
  output logic [15:0]  dfi_bank,
  output logic [3:0]   dfi_cas_n, dfi_ras_n, dfi_we_n, dfi_cs_n,
  output logic [3:0]   dfi_cke, dfi_odt, dfi_reset_n,
  output logic [511:0] dfi_wrdata,
  output logic [3:0]   dfi_wrdata_en, dfi_rddata_en,
  output logic [63:0]  dfi_wrdata_mask,
  input  logic [511:0] dfi_rddata,
