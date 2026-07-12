package crc_params_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // Enumeration: Only 21 standard CRC models (fixed, no custom)
  typedef enum {
    CRC_4_ITU,
    CRC_5_EPC, CRC_5_ITU, CRC_5_USB,
    CRC_6_ITU,
    CRC_7_MMC,
    CRC_8, CRC_8_ITU, CRC_8_ROHC, CRC_8_MAXIM,
    CRC_16_IBM, CRC_16_MAXIM, CRC_16_USB, CRC_16_MODBUS,
    CRC_16_CCITT, CRC_16_CCITT_FALSE, CRC_16_X25, CRC_16_XMODEM, CRC_16_DNP,
    CRC_32, CRC_32_MPEG2
  } crc_model_e;

  // Struct: CRC parameter carrier (1:1 mapping with core class)
  typedef struct {
    int          crc_width;    // CRC bit width
    bit [31:0]   poly;         // Polynomial (32-bit for compatibility)
    bit [31:0]   init_val;     // Initial value
    bit [31:0]   xor_val;      // Final XOR value
    bit          din_rev_en;   // Input reverse enable (RefIn)
    bit          dout_rev_en;  // Output reverse enable (RefOut)
    string       model_name;   // Model name for logging
  } crc_param_s;

  // Associative array: Standard model -> parameters (only 21 entries)
  crc_param_s crc_param_db[crc_model_e];
  // Static flag: Prevent repeated initialization
  static bit is_db_initialized = 1'b0;

  // Function: Initialize standard CRC parameter database
  function void init_crc_param_db();
    if (is_db_initialized) return;
    crc_param_db.delete();

    // 4-bit models
    crc_param_db[CRC_4_ITU]        = '{4,  4'h03,  4'h00,  4'h00,  1'b1, 1'b1, "CRC_4_ITU"};
    // 5-bit models
    crc_param_db[CRC_5_EPC]        = '{5,  5'h09,  5'h09,  5'h00,  1'b0, 1'b0, "CRC_5_EPC"};
    crc_param_db[CRC_5_ITU]        = '{5,  5'h15,  5'h00,  5'h00,  1'b1, 1'b1, "CRC_5_ITU"};
    crc_param_db[CRC_5_USB]        = '{5,  5'h05,  5'h1F,  5'h1F,  1'b1, 1'b1, "CRC_5_USB"};
    // 6-bit models
    crc_param_db[CRC_6_ITU]        = '{6,  6'h03,  6'h00,  6'h00,  1'b1, 1'b1, "CRC_6_ITU"};
    // 7-bit models
    crc_param_db[CRC_7_MMC]        = '{7,  7'h09,  7'h00,  7'h00,  1'b0, 1'b0, "CRC_7_MMC"};
    // 8-bit models
    crc_param_db[CRC_8]            = '{8,  8'h07,  8'h00,  8'h00,  1'b0, 1'b0, "CRC_8"};
    crc_param_db[CRC_8_ITU]        = '{8,  8'h07,  8'h00,  8'h55,  1'b0, 1'b0, "CRC_8_ITU"};
    crc_param_db[CRC_8_ROHC]       = '{8,  8'h07,  8'hFF,  8'h00,  1'b1, 1'b1, "CRC_8_ROHC"};
    crc_param_db[CRC_8_MAXIM]      = '{8,  8'h31,  8'h00,  8'h00,  1'b1, 1'b1, "CRC_8_MAXIM"};
    // 16-bit models
    crc_param_db[CRC_16_IBM]       = '{16, 16'h8005,16'h0000,16'h0000,1'b1,1'b1, "CRC_16_IBM"};
    crc_param_db[CRC_16_MAXIM]     = '{16, 16'h8005,16'h0000,16'hFFFF,1'b1,1'b1, "CRC_16_MAXIM"};
    crc_param_db[CRC_16_USB]       = '{16, 16'h8005,16'hFFFF,16'hFFFF,1'b1,1'b1, "CRC_16_USB"};
    crc_param_db[CRC_16_MODBUS]    = '{16, 16'h8005,16'hFFFF,16'h0000,1'b1,1'b1, "CRC_16_MODBUS"};
    crc_param_db[CRC_16_CCITT]     = '{16, 16'h1021,16'h0000,16'h0000,1'b1,1'b1, "CRC_16_CCITT"};
    crc_param_db[CRC_16_CCITT_FALSE] = '{16,16'h1021,16'hFFFF,16'h0000,1'b0,1'b0, "CRC_16_CCITT_FALSE"};
    crc_param_db[CRC_16_X25]       = '{16, 16'h1021,16'hFFFF,16'hFFFF,1'b1,1'b1, "CRC_16_X25"};
    crc_param_db[CRC_16_XMODEM]    = '{16, 16'h1021,16'h0000,16'h0000,1'b0,1'b0, "CRC_16_XMODEM"};
    crc_param_db[CRC_16_DNP]       = '{16, 16'h3D65,16'h0000,16'hFFFF,1'b1,1'b1, "CRC_16_DNP"};
    // 32-bit models
    crc_param_db[CRC_32]           = '{32, 32'h04C11DB7,32'hFFFFFFFF,32'hFFFFFFFF,1'b1,1'b1, "CRC_32"};
    crc_param_db[CRC_32_MPEG2]     = '{32, 32'h04C11DB7,32'hFFFFFFFF,32'h00000000,1'b0,1'b0, "CRC_32_MPEG2"};

    is_db_initialized = 1'b1;
    `uvm_info("CRC_PARAM_DB", $sformatf("Init standard DB done, total: %0d models", crc_param_db.num()), UVM_LOW)
    endfunction

    // Function: Get standard CRC parameters (lazy initialization)
    function crc_param_s get_crc_param(crc_model_e model);
        crc_param_s param;
        int nominal_width;
        if (!is_db_initialized) init_crc_param_db(); // Lazy init
        
        if (!crc_param_db.exists(model)) begin
            `uvm_fatal("CRC_PARAM_ERR", $sformatf("Standard model %0s not found", model.name()))
        end
        param = crc_param_db[model];

        // Validate: Nominal width matches parameter width
        nominal_width = get_model_width(model);
        if (param.crc_width != nominal_width) begin
            `uvm_fatal("CRC_WIDTH_ERR", $sformatf("Model %0s: nominal width=%0d vs param width=%0d", model.name(), nominal_width, param.crc_width))
        end

        // Validate: Polynomial within width range
        if (param.poly >> param.crc_width != 0) begin
            `uvm_fatal("CRC_POLY_ERR", $sformatf("Model %0s: poly=0x%0h exceeds width=%0d", param.model_name, param.poly, param.crc_width))
        end

        return param;
    endfunction

    // Function: Get nominal width of standard CRC model
    function int get_model_width(crc_model_e model);
        case(model)
            CRC_4_ITU:        return 4;
            CRC_5_EPC, CRC_5_ITU, CRC_5_USB: return 5;
            CRC_6_ITU:        return 6;
            CRC_7_MMC:        return 7;
            CRC_8, CRC_8_ITU, CRC_8_ROHC, CRC_8_MAXIM: return 8;
            CRC_16_IBM, CRC_16_MAXIM, CRC_16_USB, CRC_16_MODBUS,
            CRC_16_CCITT, CRC_16_CCITT_FALSE, CRC_16_X25, CRC_16_XMODEM, CRC_16_DNP: return 16;
            CRC_32, CRC_32_MPEG2: return 32;
            default:          return -1;
        endcase
    endfunction

    // Function: Reset standard parameter DB (for multi-testcase)
    function void reset_crc_param_db();
        is_db_initialized = 1'b0;
        init_crc_param_db();
        `uvm_info("CRC_PARAM_DB", "Reset DB to standard models", UVM_LOW)
    endfunction
endpackage
