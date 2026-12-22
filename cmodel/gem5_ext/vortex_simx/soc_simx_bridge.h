#ifndef SOC_SIMX_BRIDGE_H
#define SOC_SIMX_BRIDGE_H

#include <cstdint>

#ifdef __cplusplus
extern "C" {
#endif

// A false return retains the current 32-byte AXI beat for retry.
// Each accepted beat, including masked writes, has one R or B completion.
typedef bool (*vx_soc_mem_req_cb_t)(void *ctx, uint64_t id, uint64_t addr,
                                    uint8_t write, uint32_t mask, const uint8_t *data);

typedef struct vx_soc_handle vx_soc_handle_t;

vx_soc_handle_t *vx_soc_create_axi(uint64_t dram_base,
                               uint64_t dram_size,
                               uint8_t *dram_host_ptr,
                               vx_soc_mem_req_cb_t mem_cb,
                               void *mem_ctx);

void vx_soc_destroy(vx_soc_handle_t *h);

void vx_soc_reset(vx_soc_handle_t *h);

int vx_soc_dcr_write(vx_soc_handle_t *h, uint32_t addr, uint32_t value);

void vx_soc_start(vx_soc_handle_t *h);

// Advance SimX by 1 clock cycle. Returns 1 if still busy, 0 if finished/idle.
int vx_soc_tick(vx_soc_handle_t *h);

int vx_soc_busy(vx_soc_handle_t *h);

// A read supplies 32 bytes. A write acknowledgement has no payload.
void vx_soc_mem_rsp(vx_soc_handle_t *h, uint64_t req_id, const uint8_t *data);

uint64_t vx_soc_retired_instrs(vx_soc_handle_t *h);

#ifdef __cplusplus
}
#endif

#endif // SOC_SIMX_BRIDGE_H
