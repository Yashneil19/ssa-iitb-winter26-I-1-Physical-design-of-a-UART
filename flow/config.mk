export DESIGN_NAME = uart
export PLATFORM    = sky130hd

export VERILOG_FILES = $(DESIGN_HOME)/src/uart/uart.v \
                       $(DESIGN_HOME)/src/uart/uart_tx.v \
                       $(DESIGN_HOME)/src/uart/uart_rx.v
export SDC_FILE      = $(DESIGN_HOME)/$(PLATFORM)/$(DESIGN_NICKNAME)/constraint.sdc

export CORE_UTILIZATION = 30

