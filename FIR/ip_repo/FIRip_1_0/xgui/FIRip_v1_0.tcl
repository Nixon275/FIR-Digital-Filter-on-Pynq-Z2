# Definitional proc to organize widgets for parameters.
proc init_gui { IPINST } {
  ipgui::add_param $IPINST -name "Component_Name"
  ipgui::add_param $IPINST -name "ADDR_WIDTH"
  ipgui::add_param $IPINST -name "C_AXIS_TDATA_WIDTH"
  ipgui::add_param $IPINST -name "N_TAPS"
  ipgui::add_param $IPINST -name "COEFF_ADDR_WIDTH"
  ipgui::add_param $IPINST -name "N_DSP"
  ipgui::add_param $IPINST -name "N_LAYERS"
  ipgui::add_param $IPINST -name "INPUT_WIDTH"
  ipgui::add_param $IPINST -name "COEFF_WIDTH"
  ipgui::add_param $IPINST -name "OUTPUT_WIDTH"
  ipgui::add_param $IPINST -name "MAC_WIDTH"
  ipgui::add_param $IPINST -name "ACC_WIDTH"

}

proc update_PARAM_VALUE.ACC_WIDTH { PARAM_VALUE.ACC_WIDTH } {
	# Procedure called to update ACC_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.ACC_WIDTH { PARAM_VALUE.ACC_WIDTH } {
	# Procedure called to validate ACC_WIDTH
	return true
}

proc update_PARAM_VALUE.ADDR_WIDTH { PARAM_VALUE.ADDR_WIDTH } {
	# Procedure called to update ADDR_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.ADDR_WIDTH { PARAM_VALUE.ADDR_WIDTH } {
	# Procedure called to validate ADDR_WIDTH
	return true
}

proc update_PARAM_VALUE.COEFF_ADDR_WIDTH { PARAM_VALUE.COEFF_ADDR_WIDTH } {
	# Procedure called to update COEFF_ADDR_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.COEFF_ADDR_WIDTH { PARAM_VALUE.COEFF_ADDR_WIDTH } {
	# Procedure called to validate COEFF_ADDR_WIDTH
	return true
}

proc update_PARAM_VALUE.COEFF_WIDTH { PARAM_VALUE.COEFF_WIDTH } {
	# Procedure called to update COEFF_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.COEFF_WIDTH { PARAM_VALUE.COEFF_WIDTH } {
	# Procedure called to validate COEFF_WIDTH
	return true
}

proc update_PARAM_VALUE.C_AXIS_TDATA_WIDTH { PARAM_VALUE.C_AXIS_TDATA_WIDTH } {
	# Procedure called to update C_AXIS_TDATA_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.C_AXIS_TDATA_WIDTH { PARAM_VALUE.C_AXIS_TDATA_WIDTH } {
	# Procedure called to validate C_AXIS_TDATA_WIDTH
	return true
}

proc update_PARAM_VALUE.INPUT_WIDTH { PARAM_VALUE.INPUT_WIDTH } {
	# Procedure called to update INPUT_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.INPUT_WIDTH { PARAM_VALUE.INPUT_WIDTH } {
	# Procedure called to validate INPUT_WIDTH
	return true
}

proc update_PARAM_VALUE.MAC_WIDTH { PARAM_VALUE.MAC_WIDTH } {
	# Procedure called to update MAC_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.MAC_WIDTH { PARAM_VALUE.MAC_WIDTH } {
	# Procedure called to validate MAC_WIDTH
	return true
}

proc update_PARAM_VALUE.N_DSP { PARAM_VALUE.N_DSP } {
	# Procedure called to update N_DSP when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.N_DSP { PARAM_VALUE.N_DSP } {
	# Procedure called to validate N_DSP
	return true
}

proc update_PARAM_VALUE.N_LAYERS { PARAM_VALUE.N_LAYERS } {
	# Procedure called to update N_LAYERS when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.N_LAYERS { PARAM_VALUE.N_LAYERS } {
	# Procedure called to validate N_LAYERS
	return true
}

proc update_PARAM_VALUE.N_TAPS { PARAM_VALUE.N_TAPS } {
	# Procedure called to update N_TAPS when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.N_TAPS { PARAM_VALUE.N_TAPS } {
	# Procedure called to validate N_TAPS
	return true
}

proc update_PARAM_VALUE.OUTPUT_WIDTH { PARAM_VALUE.OUTPUT_WIDTH } {
	# Procedure called to update OUTPUT_WIDTH when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.OUTPUT_WIDTH { PARAM_VALUE.OUTPUT_WIDTH } {
	# Procedure called to validate OUTPUT_WIDTH
	return true
}


proc update_MODELPARAM_VALUE.ADDR_WIDTH { MODELPARAM_VALUE.ADDR_WIDTH PARAM_VALUE.ADDR_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.ADDR_WIDTH}] ${MODELPARAM_VALUE.ADDR_WIDTH}
}

proc update_MODELPARAM_VALUE.C_AXIS_TDATA_WIDTH { MODELPARAM_VALUE.C_AXIS_TDATA_WIDTH PARAM_VALUE.C_AXIS_TDATA_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.C_AXIS_TDATA_WIDTH}] ${MODELPARAM_VALUE.C_AXIS_TDATA_WIDTH}
}

proc update_MODELPARAM_VALUE.N_TAPS { MODELPARAM_VALUE.N_TAPS PARAM_VALUE.N_TAPS } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.N_TAPS}] ${MODELPARAM_VALUE.N_TAPS}
}

proc update_MODELPARAM_VALUE.COEFF_ADDR_WIDTH { MODELPARAM_VALUE.COEFF_ADDR_WIDTH PARAM_VALUE.COEFF_ADDR_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.COEFF_ADDR_WIDTH}] ${MODELPARAM_VALUE.COEFF_ADDR_WIDTH}
}

proc update_MODELPARAM_VALUE.N_DSP { MODELPARAM_VALUE.N_DSP PARAM_VALUE.N_DSP } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.N_DSP}] ${MODELPARAM_VALUE.N_DSP}
}

proc update_MODELPARAM_VALUE.N_LAYERS { MODELPARAM_VALUE.N_LAYERS PARAM_VALUE.N_LAYERS } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.N_LAYERS}] ${MODELPARAM_VALUE.N_LAYERS}
}

proc update_MODELPARAM_VALUE.INPUT_WIDTH { MODELPARAM_VALUE.INPUT_WIDTH PARAM_VALUE.INPUT_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.INPUT_WIDTH}] ${MODELPARAM_VALUE.INPUT_WIDTH}
}

proc update_MODELPARAM_VALUE.COEFF_WIDTH { MODELPARAM_VALUE.COEFF_WIDTH PARAM_VALUE.COEFF_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.COEFF_WIDTH}] ${MODELPARAM_VALUE.COEFF_WIDTH}
}

proc update_MODELPARAM_VALUE.OUTPUT_WIDTH { MODELPARAM_VALUE.OUTPUT_WIDTH PARAM_VALUE.OUTPUT_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.OUTPUT_WIDTH}] ${MODELPARAM_VALUE.OUTPUT_WIDTH}
}

proc update_MODELPARAM_VALUE.MAC_WIDTH { MODELPARAM_VALUE.MAC_WIDTH PARAM_VALUE.MAC_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.MAC_WIDTH}] ${MODELPARAM_VALUE.MAC_WIDTH}
}

proc update_MODELPARAM_VALUE.ACC_WIDTH { MODELPARAM_VALUE.ACC_WIDTH PARAM_VALUE.ACC_WIDTH } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.ACC_WIDTH}] ${MODELPARAM_VALUE.ACC_WIDTH}
}

