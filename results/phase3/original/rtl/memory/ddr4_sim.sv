// Simulation PHY only. LiteDDR4 (generated independently) owns the command
// schedule. Observe its four DFI phases, including ACT/PRE/REF. The host
// backing array is accessed only on actual DRAM transfers.
`include "ddr_params.svh"
module ddr4_sim (
  input logic sys_clk, sys_rst,
  input logic arvalid, awvalid, wvalid, wlast, rready, bready,
  input logic [63:0] araddr, awaddr,
  input logic [19:0] arid, awid,
  input logic [7:0] arlen, awlen,
  input logic [2:0] arsize, awsize,
  input logic [1:0] arburst, awburst,
  input logic [255:0] wdata, input logic [31:0] wstrb,
  output logic arready, awready, wready, rvalid, rlast, bvalid,
  output logic [19:0] rid, bid,
  output logic [255:0] rdata, output logic [1:0] rresp, bresp,
  output logic refresh, read_cmd, write_cmd, activate, precharge
);
  import "DPI-C" function void dpi_dram_read256(input longint unsigned addr, output bit [255:0] data);
  import "DPI-C" function void dpi_dram_write256(input longint unsigned addr, input bit [255:0] data, input int unsigned wstrb);
  localparam int RD = `MEM_RDLAT, WR = `MEM_WRLAT, SHIFT = $clog2(`MEM_BANK_ALIGNMENT);
  localparam int LIMIT = `MEM_MAX_OUTSTANDING;
  logic [59:0] dfi_address;
  logic [15:0] dfi_bank;
  logic [3:0] dfi_cas_n,dfi_ras_n,dfi_we_n,dfi_cs_n,dfi_cke,dfi_odt,dfi_reset_n;
  logic [3:0] dfi_wrdata_en,dfi_rddata_en;
  logic [511:0] dfi_wrdata,dfi_rddata;
  logic [63:0] dfi_wrdata_mask;
  logic [14:0] rows [16];
  logic [15:0] opened;
  logic [511:0] rd_pipe [RD];
  logic [63:0] wr_addr [WR];
  logic [WR-1:0] wr_valid;
  logic [9:0] nr, nw;
  wire ar_space = nr < LIMIT;
  wire aw_space = nw < LIMIT;
  wire int_arready, int_awready;
  assign arready = ar_space && int_arready;
  assign awready = aw_space && int_awready;
  LiteDDR4 ctrl(.arvalid(arvalid && ar_space), .awvalid(awvalid && aw_space),
                .arready(int_arready), .awready(int_awready), .*);
  assign dfi_rddata = rd_pipe[RD-1];
  assign read_cmd = |dfi_rddata_en;
  assign write_cmd = |dfi_wrdata_en;
  assign activate = |(~dfi_ras_n & dfi_cas_n & dfi_we_n);
  assign precharge = |(~dfi_ras_n & dfi_cas_n & ~dfi_we_n);
  assign refresh = |(~dfi_ras_n & ~dfi_cas_n & dfi_we_n);
  always_ff @(posedge sys_clk) begin
    if (sys_rst) begin
      nr <= 0;
      nw <= 0;
      wr_valid <= '0;
      opened <= '0;
    end else begin
      nr <= nr + (arvalid && arready) - (rvalid && rready && rlast);
      nw <= nw + (awvalid && awready) - (bvalid && bready);
      for (int i=1; i<RD; i++) rd_pipe[i] <= rd_pipe[i-1];
      for (int i=1; i<WR; i++) wr_addr[i] <= wr_addr[i-1];
      wr_valid <= (wr_valid << 1) | write_cmd;
      if (wr_valid[WR-1]) begin
        dpi_dram_write256(wr_addr[WR-1],dfi_wrdata[255:0],~dfi_wrdata_mask[31:0]);
        dpi_dram_write256(wr_addr[WR-1]+32,dfi_wrdata[511:256],~dfi_wrdata_mask[63:32]);
      end
      for (int i=0; i<4; i++) begin
        automatic logic [3:0] bank = dfi_bank[4*i+:4];
        automatic logic [14:0] a = dfi_address[15*i+:15];
        if (!dfi_ras_n[i] && dfi_cas_n[i]) begin
          if (dfi_we_n[i]) begin
            rows[bank] <= a;
            opened[bank] <= 1;
          end else if (a[10]) opened <= '0;
          else opened[bank] <= 0;
        end
        if (dfi_rddata_en[i] || dfi_wrdata_en[i]) begin
          automatic logic [63:0] rc = {rows[bank],a[9:3],6'b0};
          automatic logic [63:0] addr = 64'h80000000 + ((rc >> SHIFT) << (SHIFT+4))
              + (64'(bank) << SHIFT) + (rc & ((64'd1 << SHIFT)-1));
          automatic bit [255:0] lo,hi;
          assert (opened[bank] && addr < 64'ha0000000) else $fatal(1,"Invalid DDR4 command %x",addr);
          if (a[10]) opened[bank] <= 0;
          if (dfi_wrdata_en[i]) wr_addr[0] <= addr;
          else begin
            dpi_dram_read256(addr,lo);
            dpi_dram_read256(addr+32,hi);
            rd_pipe[0] <= {hi,lo};
          end
        end
      end
    end
  end
endmodule
