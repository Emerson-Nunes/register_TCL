# ----------------------------------
# Sintese logica - modulo register
# Executar a partir da pasta syn/
# ----------------------------------

# Variáveis do projeto
set HDL_NAME register
set RTL_DIR  ../rtl
set RTL_FILES register.sv
set RPT_DIR  ../reports
set NET_DIR  ../netlist
set LIB_DIR  tech/gsclib045/timing/
set LIB_FILE slow_vdd1v0_basicCells.lib
# set LIB_FILE fast_vdd1v0_basicCells.lib

# Biblioteca e código-fonte
set_db init_lib_search_path ${LIB_DIR}
set_db library ${LIB_FILE}
set_db init_hdl_search_path ${RTL_DIR}

# Ler e elaborar o circuito
read_hdl -sv ${RTL_FILES}
elaborate ${HDL_NAME}
check_design -unresolved ${HDL_NAME}
# check_library
get_db current_design
read_sdc ./constraints.sdc
report_timing -lint
# puts "Biblioteca: [get_db library]"

# Síntese lógica
syn_generic
syn_map
syn_opt

report_area > ${RPT_DIR}/${HDL_NAME}_area.rpt
report_timing > ${RPT_DIR}/${HDL_NAME}_timing.rpt
report_power > ${RPT_DIR}/${HDL_NAME}_power.rpt
report_gates > ${RPT_DIR}/${HDL_NAME}_gates.rpt
report_qor > ${RPT_DIR}/${HDL_NAME}_qor.rpt

write_hdl > ${NET_DIR}/${HDL_NAME}_netlist.v
write_sdc > ${NET_DIR}/${HDL_NAME}_netlist.sdc


exit
