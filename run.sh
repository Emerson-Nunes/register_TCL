
# ----------------------
# Script executável bash
# ----------------------

cd "$(dirname "$0")" || exit 1
mkdir -p logs

MODELO=tech/gsclib045/verilog/slow_vdd1v0_basicCells.v
# MODELO=tech/gsclib045/verilog/fast_vdd1v0_basicCells.v
TOP=tb_register
NETLIST=netlist/register_netlist.v

clear
echo "Etapa: Limpando resultados anteriores..."
rm -rf waves.shm waves_rtl.shm waves_post.shm
rm -rf xcelium.d xrun.history xrun.key xrun.log
rm -rf logs/* reports/* netlist/*
rm -rf syn/fv syn/genus.cmd* syn/genus.log*
mkdir -p logs reports netlist

echo "Etapa: Simulação RTL"
rm -rf xcelium.d
xrun -sv rtl/register.sv tb/tb_register.sv -top $TOP -timescale 1ns/1ps +access+rwc -l logs/xrun_rtl.log
mv waves.shm waves_rtl.shm

echo "Etapa: Síntese Lógica (Genus)"
(cd syn && genus -f synth.tcl -log ../logs/genus.log)

echo "Etapa: Simulação Pós-Síntese"
rm -rf xcelium.d
xrun -sv netlist/register_netlist.v $MODELO tb/tb_register_netlist.sv -top $TOP -timescale 1ns/1ps +access+rwc -l logs/xrun_post.log
mv waves.shm waves_netlist.shm
clear

echo "Todas as etapas foram concluídas com sucesso!" ;
echo "Acesse as pastas logs, netlist e reports para ver os resultados!" ;