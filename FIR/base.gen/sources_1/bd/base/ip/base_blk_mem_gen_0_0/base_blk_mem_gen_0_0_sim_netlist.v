// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
// Date        : Sat Jan  3 00:22:22 2026
// Host        : DESKTOP-3VHRQDE running 64-bit major release  (build 9200)
// Command     : write_verilog -force -mode funcsim
//               c:/Users/Niko/Documents/PYNQ/Presentation/GIT/FIR/base.gen/sources_1/bd/base/ip/base_blk_mem_gen_0_0/base_blk_mem_gen_0_0_sim_netlist.v
// Design      : base_blk_mem_gen_0_0
// Purpose     : This verilog netlist is a functional simulation representation of the design and should not be modified
//               or synthesized. This netlist cannot be used for SDF annotated simulation.
// Device      : xc7z020clg400-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CHECK_LICENSE_TYPE = "base_blk_mem_gen_0_0,blk_mem_gen_v8_4_11,{}" *) (* downgradeipidentifiedwarnings = "yes" *) (* x_core_info = "blk_mem_gen_v8_4_11,Vivado 2025.1" *) 
(* NotValidForBitStream *)
module base_blk_mem_gen_0_0
   (clka,
    rsta,
    ena,
    wea,
    addra,
    dina,
    douta,
    clkb,
    rstb,
    enb,
    web,
    addrb,
    dinb,
    doutb,
    rsta_busy,
    rstb_busy);
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA CLK" *) (* x_interface_mode = "slave BRAM_PORTA" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTA, MEM_ADDRESS_MODE BYTE_ADDRESS, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE BRAM_CTRL, READ_WRITE_MODE READ_WRITE, READ_LATENCY 1" *) input clka;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA RST" *) input rsta;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA EN" *) input ena;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA WE" *) input [3:0]wea;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA ADDR" *) input [31:0]addra;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA DIN" *) input [31:0]dina;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTA DOUT" *) output [31:0]douta;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB CLK" *) (* x_interface_mode = "slave BRAM_PORTB" *) (* x_interface_parameter = "XIL_INTERFACENAME BRAM_PORTB, MEM_ADDRESS_MODE BYTE_ADDRESS, MEM_SIZE 8192, MEM_WIDTH 32, MEM_ECC NONE, MASTER_TYPE BRAM_CTRL, READ_WRITE_MODE READ_WRITE, READ_LATENCY 1" *) input clkb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB RST" *) input rstb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB EN" *) input enb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB WE" *) input [3:0]web;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB ADDR" *) input [31:0]addrb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB DIN" *) input [31:0]dinb;
  (* x_interface_info = "xilinx.com:interface:bram:1.0 BRAM_PORTB DOUT" *) output [31:0]doutb;
  output rsta_busy;
  output rstb_busy;

  wire [31:0]addra;
  wire [31:0]addrb;
  wire clka;
  wire clkb;
  wire [31:0]dina;
  wire [31:0]dinb;
  wire [31:0]douta;
  wire [31:0]doutb;
  wire ena;
  wire enb;
  wire rsta;
  wire rsta_busy;
  wire rstb;
  wire rstb_busy;
  wire [3:0]wea;
  wire [3:0]web;
  wire NLW_U0_dbiterr_UNCONNECTED;
  wire NLW_U0_s_axi_arready_UNCONNECTED;
  wire NLW_U0_s_axi_awready_UNCONNECTED;
  wire NLW_U0_s_axi_bvalid_UNCONNECTED;
  wire NLW_U0_s_axi_dbiterr_UNCONNECTED;
  wire NLW_U0_s_axi_rlast_UNCONNECTED;
  wire NLW_U0_s_axi_rvalid_UNCONNECTED;
  wire NLW_U0_s_axi_sbiterr_UNCONNECTED;
  wire NLW_U0_s_axi_wready_UNCONNECTED;
  wire NLW_U0_sbiterr_UNCONNECTED;
  wire [31:0]NLW_U0_rdaddrecc_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_bid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_bresp_UNCONNECTED;
  wire [31:0]NLW_U0_s_axi_rdaddrecc_UNCONNECTED;
  wire [31:0]NLW_U0_s_axi_rdata_UNCONNECTED;
  wire [3:0]NLW_U0_s_axi_rid_UNCONNECTED;
  wire [1:0]NLW_U0_s_axi_rresp_UNCONNECTED;

  (* C_ADDRA_WIDTH = "32" *) 
  (* C_ADDRB_WIDTH = "32" *) 
  (* C_ALGORITHM = "1" *) 
  (* C_AXI_ID_WIDTH = "4" *) 
  (* C_AXI_SLAVE_TYPE = "0" *) 
  (* C_AXI_TYPE = "1" *) 
  (* C_BYTE_SIZE = "8" *) 
  (* C_COMMON_CLK = "0" *) 
  (* C_COUNT_18K_BRAM = "0" *) 
  (* C_COUNT_36K_BRAM = "2" *) 
  (* C_CTRL_ECC_ALGO = "NONE" *) 
  (* C_DEFAULT_DATA = "0" *) 
  (* C_DISABLE_WARN_BHV_COLL = "0" *) 
  (* C_DISABLE_WARN_BHV_RANGE = "0" *) 
  (* C_ELABORATION_DIR = "./" *) 
  (* C_ENABLE_32BIT_ADDRESS = "1" *) 
  (* C_EN_DEEPSLEEP_PIN = "0" *) 
  (* C_EN_ECC_PIPE = "0" *) 
  (* C_EN_RDADDRA_CHG = "0" *) 
  (* C_EN_RDADDRB_CHG = "0" *) 
  (* C_EN_SAFETY_CKT = "1" *) 
  (* C_EN_SHUTDOWN_PIN = "0" *) 
  (* C_EN_SLEEP_PIN = "0" *) 
  (* C_EST_POWER_SUMMARY = "Estimated Power for IP     :     10.7492 mW" *) 
  (* C_FAMILY = "zynq" *) 
  (* C_HAS_AXI_ID = "0" *) 
  (* C_HAS_ENA = "1" *) 
  (* C_HAS_ENB = "1" *) 
  (* C_HAS_INJECTERR = "0" *) 
  (* C_HAS_MEM_OUTPUT_REGS_A = "0" *) 
  (* C_HAS_MEM_OUTPUT_REGS_B = "0" *) 
  (* C_HAS_MUX_OUTPUT_REGS_A = "0" *) 
  (* C_HAS_MUX_OUTPUT_REGS_B = "0" *) 
  (* C_HAS_REGCEA = "0" *) 
  (* C_HAS_REGCEB = "0" *) 
  (* C_HAS_RSTA = "1" *) 
  (* C_HAS_RSTB = "1" *) 
  (* C_HAS_SOFTECC_INPUT_REGS_A = "0" *) 
  (* C_HAS_SOFTECC_OUTPUT_REGS_B = "0" *) 
  (* C_INITA_VAL = "0" *) 
  (* C_INITB_VAL = "0" *) 
  (* C_INIT_FILE = "NONE" *) 
  (* C_INIT_FILE_NAME = "no_coe_file_loaded" *) 
  (* C_INTERFACE_TYPE = "0" *) 
  (* C_LOAD_INIT_FILE = "0" *) 
  (* C_MEM_TYPE = "2" *) 
  (* C_MUX_PIPELINE_STAGES = "0" *) 
  (* C_PRIM_TYPE = "1" *) 
  (* C_READ_DEPTH_A = "2048" *) 
  (* C_READ_DEPTH_B = "2048" *) 
  (* C_READ_LATENCY_A = "1" *) 
  (* C_READ_LATENCY_B = "1" *) 
  (* C_READ_WIDTH_A = "32" *) 
  (* C_READ_WIDTH_B = "32" *) 
  (* C_RSTRAM_A = "0" *) 
  (* C_RSTRAM_B = "0" *) 
  (* C_RST_PRIORITY_A = "CE" *) 
  (* C_RST_PRIORITY_B = "CE" *) 
  (* C_SIM_COLLISION_CHECK = "ALL" *) 
  (* C_USE_BRAM_BLOCK = "1" *) 
  (* C_USE_BYTE_WEA = "1" *) 
  (* C_USE_BYTE_WEB = "1" *) 
  (* C_USE_DEFAULT_DATA = "0" *) 
  (* C_USE_ECC = "0" *) 
  (* C_USE_SOFTECC = "0" *) 
  (* C_USE_URAM = "0" *) 
  (* C_WEA_WIDTH = "4" *) 
  (* C_WEB_WIDTH = "4" *) 
  (* C_WRITE_DEPTH_A = "2048" *) 
  (* C_WRITE_DEPTH_B = "2048" *) 
  (* C_WRITE_MODE_A = "WRITE_FIRST" *) 
  (* C_WRITE_MODE_B = "WRITE_FIRST" *) 
  (* C_WRITE_WIDTH_A = "32" *) 
  (* C_WRITE_WIDTH_B = "32" *) 
  (* C_XDEVICEFAMILY = "zynq" *) 
  (* downgradeipidentifiedwarnings = "yes" *) 
  (* is_du_within_envelope = "true" *) 
  base_blk_mem_gen_0_0_blk_mem_gen_v8_4_11 U0
       (.addra({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,addra[12:2],1'b0,1'b0}),
        .addrb({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,addrb[12:2],1'b0,1'b0}),
        .clka(clka),
        .clkb(clkb),
        .dbiterr(NLW_U0_dbiterr_UNCONNECTED),
        .deepsleep(1'b0),
        .dina(dina),
        .dinb(dinb),
        .douta(douta),
        .doutb(doutb),
        .eccpipece(1'b0),
        .ena(ena),
        .enb(enb),
        .injectdbiterr(1'b0),
        .injectsbiterr(1'b0),
        .rdaddrecc(NLW_U0_rdaddrecc_UNCONNECTED[31:0]),
        .regcea(1'b1),
        .regceb(1'b1),
        .rsta(rsta),
        .rsta_busy(rsta_busy),
        .rstb(rstb),
        .rstb_busy(rstb_busy),
        .s_aclk(1'b0),
        .s_aresetn(1'b0),
        .s_axi_araddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arburst({1'b0,1'b0}),
        .s_axi_arid({1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_arready(NLW_U0_s_axi_arready_UNCONNECTED),
        .s_axi_arsize({1'b0,1'b0,1'b0}),
        .s_axi_arvalid(1'b0),
        .s_axi_awaddr({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awburst({1'b0,1'b0}),
        .s_axi_awid({1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awlen({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_awready(NLW_U0_s_axi_awready_UNCONNECTED),
        .s_axi_awsize({1'b0,1'b0,1'b0}),
        .s_axi_awvalid(1'b0),
        .s_axi_bid(NLW_U0_s_axi_bid_UNCONNECTED[3:0]),
        .s_axi_bready(1'b0),
        .s_axi_bresp(NLW_U0_s_axi_bresp_UNCONNECTED[1:0]),
        .s_axi_bvalid(NLW_U0_s_axi_bvalid_UNCONNECTED),
        .s_axi_dbiterr(NLW_U0_s_axi_dbiterr_UNCONNECTED),
        .s_axi_injectdbiterr(1'b0),
        .s_axi_injectsbiterr(1'b0),
        .s_axi_rdaddrecc(NLW_U0_s_axi_rdaddrecc_UNCONNECTED[31:0]),
        .s_axi_rdata(NLW_U0_s_axi_rdata_UNCONNECTED[31:0]),
        .s_axi_rid(NLW_U0_s_axi_rid_UNCONNECTED[3:0]),
        .s_axi_rlast(NLW_U0_s_axi_rlast_UNCONNECTED),
        .s_axi_rready(1'b0),
        .s_axi_rresp(NLW_U0_s_axi_rresp_UNCONNECTED[1:0]),
        .s_axi_rvalid(NLW_U0_s_axi_rvalid_UNCONNECTED),
        .s_axi_sbiterr(NLW_U0_s_axi_sbiterr_UNCONNECTED),
        .s_axi_wdata({1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0,1'b0}),
        .s_axi_wlast(1'b0),
        .s_axi_wready(NLW_U0_s_axi_wready_UNCONNECTED),
        .s_axi_wstrb({1'b0,1'b0,1'b0,1'b0}),
        .s_axi_wvalid(1'b0),
        .sbiterr(NLW_U0_sbiterr_UNCONNECTED),
        .shutdown(1'b0),
        .sleep(1'b0),
        .wea(wea),
        .web(web));
endmodule
`pragma protect begin_protected
`pragma protect version = 1
`pragma protect encrypt_agent = "XILINX"
`pragma protect encrypt_agent_info = "Xilinx Encryption Tool 2025.1"
`pragma protect key_keyowner="Synopsys", key_keyname="SNPS-VCS-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
gydSV72FvW4hnoyUt6yZFJHfJqjRQWPUfYIuDKP0fpjrPOkLRbJGBr4Z9msYTvoIHRlYtXJ2YMY0
d1TIQb+FK4gKsTRru9wr397OxuFBsTRf4e+ZjpYZEdsnqYWcgMSzhN4yhPvO06GyZO15y/LKBxa8
3OKwxVlOLYXhv+sxdXg=

`pragma protect key_keyowner="Aldec", key_keyname="ALDEC15_001", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
WHB6Zbfa5Qi47krP9T4L8UnPOlr881dWx7UcYaZfNGIQQM0gadcoXbhucIpRaUuyOKxv6yhKveRN
h0l+N9+KX6rbZ6+TRhP9JAMuPhlpI7T42QtRv5zx9+m3ct5S0NMszbFaK8zeTAYra5BGP7BHmtkr
MpKfLK5sFyaTE/A7ACtAace9MwFTHDZdl9uUs4aY6KJlm6GaypKduiqkNugukJp5vlFPX/ZapJqG
KMtMhI6grhcuYb1FJrwRZ4jW7hs9HxddSdGLzsZ0HsBcO/qaCPTst+ZA0YIQfd5ULlFmPqq39FfO
p1P+2hEH2n+LycbMj5cn4Dxfqv2R8eucM78R3w==

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VELOCE-RSA", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=128)
`pragma protect key_block
SmAzQA1VEuJXtJi5vXa2Jg7YvRqAJs6PX9HTZ1YqrJw4VfonBW3726gJ81BjlizpMkcf/Uk5sFIK
aPedVhEs4xCIZylz7gXYDshtytOA/pXUID2qV9nXr8qfI+FydSADUF3ScYDZmlkclFqlZrGq6DQ7
da3lJAzt2h/iR+cczrA=

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-VERIF-SIM-RSA-2", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
iAph5JWb/chMQpLPX1UoLjQDxN5l2I8McM/k2xN5wRht7HXoE6F5yV8luDjn3zkI6vnfUYo7BaI1
mogRRx+R3XcwxvhHr+lngh4+/YLVex1TFncl+kiUMAsu3M/FjFSiqGMVMdKTNLDqr35DuZJVyuiF
lTwXob/KkbQDJiJjBEoxbt+968rKRKRyJGcqIjm4mqRBdqMcgo3HOJFG74SFsWAQrxvXfBhdLSG3
OfoLfls9XDojBjp7G83k0h82g1eeWgBfydm/OcX9o48Pst93NvI4ua8WShZL8MCvRWYqWZrrjrWi
cfUjXAF5SDACjq1/OU6arz/Idz6/a7AP/jmexw==

`pragma protect key_keyowner="Real Intent", key_keyname="RI-RSA-KEY-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
BY49GZBxBT/gjZDPyaSWlti/sctckoR7jK6NuWdhnF9tiyNfVU7BqjjwxSnyMi0Uucv1BKHXC18h
8hQbFWnNtrq71ilURotXux7sssHlVJ2i1CsJWU18DOcBWxm2ai89uwvxDJh3TJkBJixB5KPvsDhL
lWOjTvZWPoR+Ixy+Tzo+U5Vx7z7SOakRwTrn3u7+c3vmCEBphE+HKeJExhBAoOEd0SXK5iwXaByW
D7Wb7zq6NNUmnCyaJ2BG9kGxLVsf+md7SlocuaFsYyaRZhwPyTucxIlz1tLYwcytKzx0ovoax3no
nYgzlzP/F0/PDWk9BqXgr/tuclc4EZYX0cf4ng==

`pragma protect key_keyowner="Xilinx", key_keyname="xilinxt_2025.1-2029.x", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
qGnCvL35qO7cbUEKCL50yDv1UvezcqBz601zctKop1954QlcjemzZWZHg1zJ00nJaToNdH2S8AKX
n8hNJvbQ+x5HEGL5DoSU9m5qjXd8xxocnZ0yzuZX/dGCT8kDn3gWJR2Gz13pT+w2LQUno1fX+MsC
ehgwvjBBT6GeYjdxHi+aybQUP9AblSxX/z3vh857SGCPohEWvghOgORCHAe45YD+ZWnL62FLxMM2
c+Ozq/Au/Q4q1Yzlzcfv8Mnsvg7OqOeEamQHbuYOfdkJUuYqOwsskEWW348u7FXtsf8m7P3pZyyz
IWyTDAW4igGguMPLHfbtK/twZx8ScJQmOKzglg==

`pragma protect key_keyowner="Metrics Technologies Inc.", key_keyname="DSim", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
Hz+6K8+wh5/fukU4ZWNDXGsq6hreSVCSPP67nA6kUz9Vpjy4TtTnOrrl1BWY0ivEC7Ldyw8VI60A
VO/WPlt409LdAZdMZGsEZ1JuTZ0m9LPcgu9CPCyoMECctmd8LHE+otY6etTmYABB9syY61rk2hrv
RgbcyT/HCK9TzWxSm+XMqvx2nvagCLkMDPh/JZv51fj2zcKaBPnxsz8rnDipaeo0fEyVRC3Y1F/V
U3RmXojBjIumPHSJkQ537dENJEIA0Ra65u8EM/+ItUn1bcryLcIbKy1xGadrHmHdHRUoRcAodO2C
B48bNVeL0VnGg8P9ACIB04lMNzn5p6A1tPOb4Q==

`pragma protect key_keyowner="Atrenta", key_keyname="ATR-SG-RSA-1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=384)
`pragma protect key_block
YDpb+UeT0rJ543Q8wCo2xSS3gpVAT+JoStgBlV5IMjJoUOWkiOPn691FGChmDi3BTq5NxC73KHHR
1galACCjeTGq6cv+0Zc2Ocm1oobdrnSPHp7TMDr5Zle8FX6WywJCiGdoWBODggZSlbOASIK/PVfY
cZM2z60M6RSvzsi3TnYHiKYHpju8THVoSgRd6r31GcbiSy9TjjARERXan0OVc79jGuAg90mmDEEq
91eqmn6NZ9yLI2fgBjFUZbtFCpmJ8WGxOL1h39niWnRK3ZXnk8jcpnZUlxLbYTPO0Z3vVr1zrvcn
RVQloU0OLqg7M95zSs7NtX5Vzvb6jGbMehWV+WMMyxWmxL2XOwsAwPSeX2dI2r77pioY7X6VzH7f
/JxMAnq9udra3WGPsUkD1G0CvPkCC3zdxjpVaflY37ztX9UONhKtzMQa8lJc1IL8GhXRY3R9Lg2c
HIeXSGkpNNuFDqKT6Khe/6Casq+SjFJq+IH9IUtz6RUZTkbFb0Xhgm2P

`pragma protect key_keyowner="Cadence Design Systems.", key_keyname="CDS_RSA_KEY_VER_1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
Q+63zFEYw/LeMgxa7g8g79GGvSyIKDKD8RvvC4DHDQuGObf6n9OGZX4e17v/E/+EDEwUhsWQHFDI
Lp/aH+6fNRmhu9BEWVjxq2WRrQSl4eQjfIaSOXu2dlYh3JjRJwiUp4LteVh8RFAf5t5sRQO4dRIK
x+h28yliSgibaWEAv5FaJQ1EFbNwmgedAaSYjgf2A3afBUcBh5Uy9VHbW/zRzdhhJdsVNBjZYcFy
CVLOcf1toCRp8J4U5FlnFMOzFegUbdXFQhq2VmIhPRxWjrfTk6iR4BcMEN9UMij/5IHRAeBdksyD
CqEKsyFxosbI5KVMRZ1Ln75Zipn0JdsGekHkxg==

`pragma protect key_keyowner="Synplicity", key_keyname="SYNP15_1", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
DPUa5DLPYRWvbPnX0U412yoWvvvHyuq43DrYmDJGTK0cR5U4U6th8icYgizC1/hUAEzt19kM/hVa
zZh7bXSWACYLpcfhPY8dRTVGDZVjpbkraw0ceBryLP7jc6Jt5JdNw88tZtZpprCB7nQ25lUL82Hf
WTwL1ZqgGIvtfHhxO0JF5L5ES5giedwQ6u5ffXG3UB6ELcpQD1NvpW5lAz4mfXyvVDCAPZN581TF
tlAy79iKbPKlJ2zFn1BS2cuRIHHe2JRxwPo+0n5VD5CXVgg+lCYxTnCxI8CdyFaTumbs4IfAKwVI
wSN/btbwDUhW9hAHWHIRo+BpdJ4qeGcTDPKtsA==

`pragma protect key_keyowner="Mentor Graphics Corporation", key_keyname="MGC-PREC-RSA", key_method="rsa"
`pragma protect encoding = (enctype="BASE64", line_length=76, bytes=256)
`pragma protect key_block
mf5hcf6JE6yLm0jNCQnHMVmogjLlPz6re0FwG67yvOJ3FuEorru0emIeAKEwgOoxjUYNWvcM7QAH
/UEeB2EIdjLl6glPAUda0HjtaCU2rdncVdM8k6DSMBggc4yo18Qx5F+1TD/RoBgoo0jNkMdDy6wJ
JHjqlN+R01z3yYIMQ9f2z6ZaYncbBYEp4+YAb7g1D7CSMxP5cFRpQznRpYp0JwqJfT9CHzlKgdab
8B288NxeLM66iYodiTS+GSRGLGtDWXpz9yeiuiPe6kJxae2GJyHIMSfluO/0Slc3m24DQNdbojf8
jdc0G2UnrDe5mCUTfYiDmpOWTUJOdYo0FK0N2g==

`pragma protect data_method = "AES128-CBC"
`pragma protect encoding = (enctype = "BASE64", line_length = 76, bytes = 61200)
`pragma protect data_block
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
`pragma protect end_protected
`ifndef GLBL
`define GLBL
`timescale  1 ps / 1 ps

module glbl ();

    parameter ROC_WIDTH = 100000;
    parameter TOC_WIDTH = 0;
    parameter GRES_WIDTH = 10000;
    parameter GRES_START = 10000;

//--------   STARTUP Globals --------------
    wire GSR;
    wire GTS;
    wire GWE;
    wire PRLD;
    wire GRESTORE;
    tri1 p_up_tmp;
    tri (weak1, strong0) PLL_LOCKG = p_up_tmp;

    wire PROGB_GLBL;
    wire CCLKO_GLBL;
    wire FCSBO_GLBL;
    wire [3:0] DO_GLBL;
    wire [3:0] DI_GLBL;
   
    reg GSR_int;
    reg GTS_int;
    reg PRLD_int;
    reg GRESTORE_int;

//--------   JTAG Globals --------------
    wire JTAG_TDO_GLBL;
    wire JTAG_TCK_GLBL;
    wire JTAG_TDI_GLBL;
    wire JTAG_TMS_GLBL;
    wire JTAG_TRST_GLBL;

    reg JTAG_CAPTURE_GLBL;
    reg JTAG_RESET_GLBL;
    reg JTAG_SHIFT_GLBL;
    reg JTAG_UPDATE_GLBL;
    reg JTAG_RUNTEST_GLBL;

    reg JTAG_SEL1_GLBL = 0;
    reg JTAG_SEL2_GLBL = 0 ;
    reg JTAG_SEL3_GLBL = 0;
    reg JTAG_SEL4_GLBL = 0;

    reg JTAG_USER_TDO1_GLBL = 1'bz;
    reg JTAG_USER_TDO2_GLBL = 1'bz;
    reg JTAG_USER_TDO3_GLBL = 1'bz;
    reg JTAG_USER_TDO4_GLBL = 1'bz;

    assign (strong1, weak0) GSR = GSR_int;
    assign (strong1, weak0) GTS = GTS_int;
    assign (weak1, weak0) PRLD = PRLD_int;
    assign (strong1, weak0) GRESTORE = GRESTORE_int;

    initial begin
	GSR_int = 1'b1;
	PRLD_int = 1'b1;
	#(ROC_WIDTH)
	GSR_int = 1'b0;
	PRLD_int = 1'b0;
    end

    initial begin
	GTS_int = 1'b1;
	#(TOC_WIDTH)
	GTS_int = 1'b0;
    end

    initial begin 
	GRESTORE_int = 1'b0;
	#(GRES_START);
	GRESTORE_int = 1'b1;
	#(GRES_WIDTH);
	GRESTORE_int = 1'b0;
    end

endmodule
`endif
