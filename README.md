\# 32-Bit 5-Stage Pipelined RISC-V (RV32I) Processor



A SystemVerilog implementation of a 32-bit 5-stage pipelined processor implementing the RV32I base integer instruction set.



\## Features

\- \*\*Pipeline Stages:\*\* Fetch (IF), Decode (ID), Execute (EX), Memory (MEM), Writeback (WB).

\- \*\*Hazard Resolution:\*\* 

&#x20; - Forwarding Unit to resolve EX/MEM and MEM/WB data hazards.

&#x20; - Hazard Detection Unit for Load-Use stalls and Branch flushes.

\- \*\*Supported Formats:\*\* R-type, I-type, S-type, B-type, and J-type instructions.



\## Repository Structure

\- `src/`: Core SystemVerilog RTL modules (`alu.sv`, `reg\_file.sv`, `control\_unit.sv`, etc.)

\- `tb/`: Testbenches and sample assembly machine code (`program.txt`)

