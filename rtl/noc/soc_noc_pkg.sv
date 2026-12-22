// 1:1 Aligned 2x2 Mesh NoC Package (VN_REQ + VN_RSP, 256-bit flit payload)
package soc_noc_pkg;
  import soc_arch_pkg::*;

  typedef enum logic [2:0] {
    MSG_AR   = 3'd0,
    MSG_AW_W = 3'd1,
    MSG_R    = 3'd2,
    MSG_B    = 3'd3
  } noc_msg_t;

  // Packed flit structure (396 bits total, 256-bit payload)
  typedef struct packed {
    logic         head;
    logic         tail;
    logic [1:0]   src_x;
    logic [1:0]   src_y;
    logic [1:0]   dst_x;
    logic [1:0]   dst_y;
    logic [2:0]   msg_type;
    logic [15:0]  axi_id;
    logic [7:0]   axi_len;
    logic [2:0]   axi_size;
    logic [1:0]   axi_burst;
    logic [1:0]   resp;
    logic [31:0]  wstrb;
    logic [63:0]  addr;
    logic [255:0] data;
  } noc_flit_t;

  // Unified physical address decoder -> (dst_x, dst_y)
  function automatic void decode_addr_to_coord(
    input  logic [63:0] addr,
    output logic [1:0]  dst_x,
    output logic [1:0]  dst_y
  );
    if (addr >= DRAM_BASE && addr < DRAM_END) begin
      dst_x = NODE_DRAM_X;
      dst_y = NODE_DRAM_Y;
    end else if (addr >= VORTEX_MMIO_BASE && addr < VORTEX_MMIO_END) begin
      dst_x = NODE_VORTEX_X;
      dst_y = NODE_VORTEX_Y;
    end else begin
      dst_x = NODE_PERIPH_X;
      dst_y = NODE_PERIPH_Y;
    end
  endfunction
endpackage
