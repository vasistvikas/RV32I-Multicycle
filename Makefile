IVERILOG ?= iverilog
VVP ?= vvp
RTL := $(wildcard rtl/*.v)

.PHONY: test original extended clean
test: original extended

original:
	mkdir -p build
	$(IVERILOG) -g2012 -Wall -s riscv_top_tb -o build/original $(RTL) sim/riscv_top_tb.v
	$(VVP) build/original

extended:
	mkdir -p build
	$(IVERILOG) -g2012 -Wall -s rv32i_extended_tb -o build/extended $(RTL) sim/rv32i_extended_tb.v
	$(VVP) build/extended

clean:
	rm -rf build
