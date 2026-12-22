#ifdef QWEN_LAYER_REPLAY
#define QROWS 36
#define QSHAPE "36x4096"
#define QDIR "../results/qwen36/"
#define QBENCH "05_qwen_vtrace"
#define QINPUTS 36
#else
#define QROWS 32
#define QSHAPE "32x4096"
#define QDIR "../benchmarks/models/q_proj_sample/"
#define QBENCH "04_qwen_qproj"
#define QINPUTS 1
#endif
