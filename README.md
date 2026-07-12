# SV-CRC — SystemVerilog CRC Library

UVM-compatible CRC library with 21 built-in standard CRC models and fully configurable custom mode.

## File Structure

```
sv-crc/
├── crc_params_pkg.sv    # Parameter package: 21 standard CRC models + parameter struct
├── crc_sv.sv           # CRC class: calculation engine + UVM object utilities
├── README.md           # This file
└── examples.md         # Usage examples (merged from 调用示例.txt / 调用示例2.txt)
```

## 21 Standard CRC Models

| Enum | Width | Polynomial | Init | XOR | RefIn | RefOut |
|------|-------|-----------|------|-----|-------|--------|
| `CRC_4_ITU` | 4 | 0x03 | 0x00 | 0x00 | ✓ | ✓ |
| `CRC_5_EPC` | 5 | 0x09 | 0x09 | 0x00 | ✗ | ✗ |
| `CRC_5_ITU` | 5 | 0x15 | 0x00 | 0x00 | ✓ | ✓ |
| `CRC_5_USB` | 5 | 0x05 | 0x1F | 0x1F | ✓ | ✓ |
| `CRC_6_ITU` | 6 | 0x03 | 0x00 | 0x00 | ✓ | ✓ |
| `CRC_7_MMC` | 7 | 0x09 | 0x00 | 0x00 | ✗ | ✗ |
| `CRC_8` | 8 | 0x07 | 0x00 | 0x00 | ✗ | ✗ |
| `CRC_8_ITU` | 8 | 0x07 | 0x00 | 0x55 | ✗ | ✗ |
| `CRC_8_ROHC` | 8 | 0x07 | 0xFF | 0x00 | ✓ | ✓ |
| `CRC_8_MAXIM` | 8 | 0x31 | 0x00 | 0x00 | ✓ | ✓ |
| `CRC_16_IBM` | 16 | 0x8005 | 0x0000 | 0x0000 | ✓ | ✓ |
| `CRC_16_MAXIM` | 16 | 0x8005 | 0x0000 | 0xFFFF | ✓ | ✓ |
| `CRC_16_USB` | 16 | 0x8005 | 0xFFFF | 0xFFFF | ✓ | ✓ |
| `CRC_16_MODBUS` | 16 | 0x8005 | 0xFFFF | 0x0000 | ✓ | ✓ |
| `CRC_16_CCITT` | 16 | 0x1021 | 0x0000 | 0x0000 | ✓ | ✓ |
| `CRC_16_CCITT_FALSE` | 16 | 0x1021 | 0xFFFF | 0x0000 | ✗ | ✗ |
| `CRC_16_X25` | 16 | 0x1021 | 0xFFFF | 0xFFFF | ✓ | ✓ |
| `CRC_16_XMODEM` | 16 | 0x1021 | 0x0000 | 0x0000 | ✗ | ✗ |
| `CRC_16_DNP` | 16 | 0x3D65 | 0x0000 | 0xFFFF | ✓ | ✓ |
| `CRC_32` | 32 | 0x04C11DB7 | 0xFFFFFFFF | 0xFFFFFFFF | ✓ | ✓ |
| `CRC_32_MPEG2` | 32 | 0x04C11DB7 | 0xFFFFFFFF | 0x00000000 | ✗ | ✗ |

## Quick Start

```systemverilog
// 1. Create CRC instance
crc_sv #(16) std_crc16;
std_crc16 = crc_sv #(16)::type_id::create("std_crc16");

// 2. Prepare input data
byte std_data[] = '{8'h12, 8'h34, 8'h56, 8'h78};

// 3. Call standard model in one line
std_crc16.calc_standard_crc(CRC_16_IBM, std_data);

// 4. Print result
`uvm_info(get_full_name(),
          $sformatf("\033[1;36m Model[%0s] CRC result=0x%0h \033[0m",
                    std_crc16.model_name, std_crc16.crc_result),
          UVM_LOW)
```

See `examples.md` for detailed usage patterns.
