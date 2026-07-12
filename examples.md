# CRC Library — Usage Examples

## Example 1: Standard Model (CRC_16_IBM)

```systemverilog
// 1. Create CRC instance (16-bit width)
crc_sv #(16) std_crc16;
std_crc16 = crc_sv #(16)::type_id::create("std_crc16");

// 2. Prepare input data
byte std_data[] = '{8'h12, 8'h34, 8'h56, 8'h78};

// 3. One-shot call to standard template
std_crc16.calc_standard_crc(CRC_16_IBM, std_data);
// Other models available:
//   std_crc16.calc_standard_crc(CRC_16_MODBUS, std_data);
//   std_crc16.calc_standard_crc(CRC_16_MAXIM, std_data);
//   ... (any of the 21 standard models)

// 4. Print result (with color highlight)
`uvm_info(get_full_name(),
          $sformatf("\033[1;36m Model[%0s] CRC result=0x%0h \033[0m",
                    std_crc16.model_name,
                    std_crc16.crc_result),
          UVM_LOW)
```

---

## Example 2: Custom Parameters (32-bit CRC)

```systemverilog
// 1. Create CRC instance (32-bit width)
crc_sv #(32) crc32;
crc32 = crc_sv #(32)::type_id::create("crc32");

// 2. Set custom CRC parameters via set_crc_params
crc32.set_crc_params(
    .poly_i(32'h04c11db7),
    .init_val_i(32'hffff_ffff),
    .xor_val_i(32'h0000_0000),
    .din_rev_en_i(0),
    .dout_rev_en_i(0)
);

// 3. Prepare data and calculate
byte data[] = '{8'h12, 8'h34, 8'h56, 8'h78};
crc32.dyn_data = data;
crc32.calculate_crc();

// 4. Print result
`uvm_info(get_full_name(),
          $sformatf("Custom CRC result=0x%0h", crc32.crc_result),
          UVM_LOW)
```

### Parameter Description

| Parameter | Direction | Description |
|-----------|-----------|-------------|
| `poly_i` | Input | CRC polynomial (MSB implicit, width bits max) |
| `init_val_i` | Input | Initial CRC register value |
| `xor_val_i` | Input | Final XOR mask before output |
| `din_rev_en_i` | Input | Byte-wise input bit reversal (RefIn) |
| `dout_rev_en_i` | Input | Output bit reversal before XOR (RefOut) |
