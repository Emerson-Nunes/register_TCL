# Registrador Parametrizado — Fluxo RTL → Síntese Lógica → Simulação Pós-Síntese

Projeto da disciplina de **Arquitetura de FPGA/ASIC** (Exercício 5). Implementa um registrador parametrizado em SystemVerilog com *enable* e *reset* (síncrono ou assíncrono) e percorre o fluxo digital básico de ASIC:

1. Simulação **RTL** (Cadence Xcelium)
2. **Síntese lógica** (Cadence Genus) com a biblioteca de células **GPDK045 (gsclib045)** e **OSU180NM**
3. Simulação **pós-síntese** da netlist, nos cantos de processo *slow* e *fast*

## Estrutura do repositório

```
.
├── rtl/
│   └── register.sv                  # Módulo do registrador
├── tb/
│   ├── tb_register.sv               # Testbench RTL (passo de 10 ns)
│   ├── tb_register_15ns.sv          # Testbench RTL (passo de 15 ns)
│   ├── tb_register_netlist.sv       # Testbench pós-síntese (10 ns)
│   └── tb_register_netlist_15ns.sv  # Testbench pós-síntese (15 ns)
├── syn/
│   ├── synth.tcl                    # Script de síntese do Genus
│   └── constraints.sdc              # Restrições de timing (clock de 5 ns)
├── tech/
│   ├── gsclib045/{timing,verilog}   # Biblioteca de células 45 nm
│   └── gsclib180/{timing,verilog}   # Biblioteca de células 180 nm
├── resultados/
│   ├── slow/{netlist,reports}       # Síntese e relatórios — canto slow
│   ├── fast/{netlist,reports}       # Síntese e relatórios — canto fast
│   └── saidas/                      # Saídas das simulações (RTL e pós-síntese)
└── run.sh                           # Executa todo o fluxo
```

## O módulo `register`

Registrador de largura configurável, com reset ativo em nível **alto**.

| Parâmetro     | Padrão | Descrição                                          |
|---------------|--------|----------------------------------------------------|
| `WIDTH`       | `8`    | Largura do registrador em bits                     |
| `ASYNC_RESET` | `0`    | `0` = reset síncrono · `1` = reset assíncrono      |
| `RESET_VALUE` | `0`    | Valor carregado no registrador durante o reset     |

| Porta | Direção | Descrição                                       |
|-------|---------|-------------------------------------------------|
| `clk` | in      | Clock (borda de subida)                         |
| `rst` | in      | Reset ativo em nível alto                       |
| `en`  | in      | Habilita a captura de `d` em `q`                |
| `d`   | in      | Dado de entrada (`WIDTH` bits)                  |
| `q`   | out     | Dado armazenado (`WIDTH` bits)                  |

O tipo de reset é escolhido em tempo de elaboração com um bloco `generate`:

```systemverilog
if (ASYNC_RESET) begin : g_async
    always_ff @(posedge clk or posedge rst)
        if (rst)     q <= RESET_VALUE;
        else if (en) q <= d;
end else begin : g_sync
    always_ff @(posedge clk)
        if (rst)     q <= RESET_VALUE;
        else if (en) q <= d;
end
```

## Pré-requisitos

- Cadence **Xcelium** (`xrun`)
- Cadence **Genus**
- Bash em Linux

## Como executar

```bash
./run.sh
```

O script limpa os resultados anteriores e executa, em ordem:

1. **Simulação RTL** — `xrun` sobre `rtl/register.sv` e `tb/tb_register.sv`
2. **Síntese lógica** — `genus -f synth.tcl` (executado a partir de `syn/`)
3. **Simulação pós-síntese** — `xrun` sobre a netlist gerada, o modelo Verilog da biblioteca e `tb/tb_register_netlist.sv`

Os resultados são gerados nas pastas `logs/`, `netlist/` e `reports/`, e as formas de onda em `waves_rtl.shm` e `waves_netlist.shm`. Essas pastas são ignoradas pelo Git, e os resultados salvos ficam em `resultados/`.

### Escolha do canto de processo

Para alternar entre *slow* e *fast*, troque a biblioteca em dois lugares (descomente a linha desejada):

- `run.sh` — variável `MODELO` (modelo Verilog da simulação)
- `syn/synth.tcl` — variável `LIB_FILE` (biblioteca `.lib` da síntese)

### Visualizar as formas de onda

```bash
simvision waves_rtl.shm      # RTL
simvision waves_netlist.shm  # Pós-síntese
```

## Síntese

- **Ferramenta:** Cadence Genus (`syn_generic` → `syn_map` → `syn_opt`)
- **Tecnologia:** GPDK045 (45 nm), `vdd1v0`
- **Restrição de clock:** período de 5 ns (`create_clock -period 5`)
- **Relatórios:** área, timing, potência, portas e QoR
- **Saídas:** `register_netlist.v` e `register_netlist.sdc`

### Resultados (`WIDTH = 8`, reset síncrono)

| Métrica                   | Slow         | Fast         |
|---------------------------|--------------|--------------|
| Células                   | 25           | 25           |
| Área das células          | 69,084 µm²   | 69,084 µm²   |
| *Slack* de timing         | 4532 ps      | 4903 ps      |
| Potência total (aprox.)   | 3,80 µW      | 5,78 µW      |

A área é igual nos dois cantos porque a netlist mapeada tem as mesmas células. O canto *fast* tem mais folga de timing e consome mais potência.

> Valores extraídos dos relatórios em `resultados/*/reports/`. Consulte-os para ver os detalhes.

## Simulação e resultados

Os testbenches aplicam a seguinte sequência: reset, mudança de `d` com `en = 0` (o registrador deve manter o valor), captura com `en = 1` e novo reset. Cada versão `_15ns` usa um passo maior entre os estímulos.

As saídas impressas ficam em `resultados/saidas/`:

| Arquivo                               | Descrição                      |
|---------------------------------------|--------------------------------|
| `rtl_10ns.txt` / `rtl_15ns.txt`       | Simulação RTL                  |
| `post_slow_10ns.txt` / `_15ns.txt`    | Pós-síntese, canto slow        |
| `post_fast_10ns.txt` / `_15ns.txt`    | Pós-síntese, canto fast        |

Na simulação pós-síntese, `q` aparece **atrasado** em relação ao RTL. Isso acontece porque a netlist inclui os atrasos das células da biblioteca, que o RTL ideal não tem. Com o passo de 10 ns e a amostragem na borda do clock, o valor novo de `q` só aparece no ciclo seguinte. O atraso é maior no canto *slow* do que no *fast*.

## Autor

**Emerson Nunes**
