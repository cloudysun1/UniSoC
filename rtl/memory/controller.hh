#pragma once
namespace cfg {
constexpr unsigned controller_div = 5;
constexpr unsigned cmd_depth = 8;
constexpr unsigned read_depth = 16;
constexpr unsigned write_depth = 16;
constexpr unsigned read_time = 64;
constexpr unsigned write_time = 32;
constexpr unsigned auto_precharge = 1;
constexpr unsigned bank_alignment = 8192;
constexpr unsigned max_outstanding = 32;
constexpr unsigned freq = 200000000;
constexpr unsigned cl = 11;
constexpr unsigned cwl = 9;
constexpr unsigned rdlat = 8;
constexpr unsigned wrlat = 2;
constexpr unsigned rtw = 4;
constexpr unsigned tRP = 4;
constexpr unsigned tRCD = 4;
constexpr unsigned tWR = 4;
constexpr unsigned tWTR = 3;
constexpr unsigned tREFI = 1563;
constexpr unsigned tRFC = 71;
constexpr unsigned tFAW = 6;
constexpr unsigned tCCD = 2;
constexpr unsigned tRRD = 2;
constexpr unsigned tRC = 10;
constexpr unsigned tRAS = 8;
constexpr unsigned tZQCS = 32;
constexpr unsigned tRTP = 3;
constexpr unsigned address_window = 536870912u;
constexpr const char *digest = "246bdecd7b9bf767812ff136b16af5ccc053021cfcd1f8d1a0ec0ed9e250af2d";
}
