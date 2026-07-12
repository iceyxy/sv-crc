`ifndef CRC_SV_SV
`define CRC_SV_SV

import crc_param_pkg::*;

class crc_sv #(int CRC_WIDTH = 16,
               parameter bit [CRC_WIDTH-1:0]  POLY_DEF   = 32'h0000_1021,
               parameter bit [CRC_WIDTH-1:0]  INIT_DEF   = 32'h0000_FFFF,
               parameter bit [CRC_WIDTH-1:0]  XOR_DEF    = 32'h0000_0000
              ) extends uvm_object;

    rand bit [CRC_WIDTH-1:0] poly;
    rand bit [CRC_WIDTH-1:0] init_val;
    rand bit [CRC_WIDTH-1:0] xor_val;
    rand bit                 din_rev_en;
    rand bit                 dout_rev_en;
    rand byte                dyn_data[]; //注意字节流顺序

    bit [CRC_WIDTH-1:0]      crc_result;

    string model_name = "UNKNOWN";

    constraint crc_base_constraint {
        poly != 0;
    }

    constraint crc_dyn_data {
        dyn_data.size() > 0;
        soft dyn_data.size() <= 4;
        foreach (dyn_data[i]) {
            dyn_data[i] inside {[0:255]};
        }
    }

    `uvm_object_param_utils_begin(crc_sv #(CRC_WIDTH))
        `uvm_field_int(poly, UVM_ALL_ON)
        `uvm_field_int(init_val, UVM_ALL_ON)
        `uvm_field_int(xor_val, UVM_ALL_ON)
        `uvm_field_int(din_rev_en, UVM_ALL_ON)
        `uvm_field_int(dout_rev_en, UVM_ALL_ON)
        `uvm_field_array_int(dyn_data, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "crc_sv");
        super.new(name);
      initialize _tr();
    endfunction

      
    virtual function initialize _tr();
      this.poly = POLY_DEF;
      this.init_val = INIT_DEF;
      this.xor_val = XOR_DEF;
      this.crc_result = this.init_val;
    endfunction

    function void load_standard_model(crc_model_e model);
        crc_param_s param = get_crc_param(model);

        if (param.crc_width != CRC_WIDTH) begin
            `uvm_fatal("CRC_CLASS_WIDTH_ERR", $sformatf("Model %0s width=%0d vs class width=%0d", param.model_name, param.crc_width, CRC_WIDTH))
        end

        poly        = param.poly[CRC_WIDTH-1:0];
        init_val    = param.init_val[CRC_WIDTH-1:0];
        xor_val     = param.xor_val[CRC_WIDTH-1:0];
        din_rev_en  = param.din_rev_en;
        dout_rev_en = param.dout_rev_en;
        model_name  = param.model_name;

        `uvm_info("CRC_LOAD_STD", $sformatf("Loaded standard model: %s (width=%0d)", model_name, CRC_WIDTH), UVM_MEDIUM)
    endfunction

    function bit [CRC_WIDTH-1:0] calc_standard_crc(crc_model_e model, byte data[]);
        this.load_standard_model(model);
        this.dyn_data = data;
        this.calculate_crc();
        return this.crc_result;
    endfunction

    function bit [7:0] reverse_byte(bit [7:0] data);
        for(int i=0; i<8; i++) begin
            reverse_byte[i] = data[7-i];
        end
    endfunction

    function bit [CRC_WIDTH-1:0] reverse_crc(bit [CRC_WIDTH-1:0] data);
        for(int i=0; i<CRC_WIDTH; i++) begin
            reverse_crc[i] = data[CRC_WIDTH-1-i];
        end
    endfunction

    virtual function bit [7:0] pre_process_byte(bit [7:0] data_byte);
        if(din_rev_en) begin
            pre_process_byte = reverse_byte(data_byte);
        end else begin
            pre_process_byte = data_byte;
        end
    endfunction

    virtual function bit [CRC_WIDTH-1:0] post_process_crc(bit [CRC_WIDTH-1:0] crc_reg);
        bit [CRC_WIDTH-1:0] temp_crc = crc_reg;
        if(dout_rev_en) begin
            temp_crc = reverse_crc(temp_crc);
        end
        temp_crc ^= xor_val;
        post_process_crc = temp_crc;
    endfunction

function void core_calc(ref bit [CRC_WIDTH-1:0] crc_reg, bit [7:0] data_byte);
    if (CRC_WIDTH >= 8) begin
        crc_reg ^= CRC_WIDTH'(data_byte) << (CRC_WIDTH - 8);
    end else begin
        crc_reg ^= CRC_WIDTH'(data_byte >> (8 - CRC_WIDTH));
    end
    
    for (int i = 0; i < 8; i++) begin
        if (crc_reg[CRC_WIDTH-1])
            crc_reg = (crc_reg << 1) ^ poly;
        else
            crc_reg = crc_reg << 1;
    end
endfunction
      
virtual function string convert2string();
    string s;
    // Concatenate CRC configuration parameters
    s = $sformatf("=== CRC Transaction Info ===\n");
    s = {s, $sformatf("CRC Width: %0d\n", CRC_WIDTH)};
    s = {s, $sformatf("Polynomial: 0x%0h (without highest bit)\n", poly)};
    s = {s, $sformatf("Initial Value: 0x%0h\n", init_val)};
    s = {s, $sformatf("Final XOR Value: 0x%0h\n", xor_val)};
    s = {s, $sformatf("Data Reverse: %0b (1=enable, 0=disable)\n", din_rev_en)};
    s = {s, $sformatf("Output Reverse: %0b (1=enable, 0=disable)\n", dout_rev_en)};
    // Concatenate dynamic data array
    s = {s, $sformatf("Dynamic Data Size: %0d\n", dyn_data.size())};
    s = {s, $sformatf("Dynamic Data Content: ")};
    
    foreach (dyn_data[i]) begin
        s = {s, $sformatf("0x%02h ", dyn_data[i])};
    end

    s = {s, $sformatf("\n==========================")};
    return s;
endfunction

  function void set_crc_params(
    bit [CRC_WIDTH-1:0] poly_i        = '0,
    bit [CRC_WIDTH-1:0] init_val_i    = '0,
    bit [CRC_WIDTH-1:0] xor_val_i     = '0,
    bit                 din_rev_en_i  = 1'b0,
    bit                 dout_rev_en_i = 1'b0
);

    poly        = poly_i;
    init_val    = init_val_i;
    xor_val     = xor_val_i;
    din_rev_en  = din_rev_en_i;
    dout_rev_en = dout_rev_en_i;

    `uvm_info("CRC_SEQ", this.convert2string(), UVM_MEDIUM)

endfunction

    function calculate_crc();
        bit [CRC_WIDTH-1:0] crc_reg;
        bit [7:0] data_byte;

        if(dyn_data.size() == 0) begin
          `uvm_warning("CRC_EMPTY_DATA", "Input data empty, result set to init_value")
            crc_result = this.init_val;
            return 0;
        end

        crc_reg = init_val;

        foreach(dyn_data[i]) begin
          data_byte = pre_process_byte(dyn_data[i]);
            core_calc(crc_reg, data_byte);
        end
      
      crc_result = post_process_crc(crc_reg);115

        `uvm_info("CRC_CALC_DONE", $sformatf("Model=%s, Data=%p, Result=0x%0h", model_name, dyn_data, crc_result), UVM_MEDIUM)
        return 1;
    endfunction

endclass

`endif
