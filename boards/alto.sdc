# Timing constraints for the Xerox Alto on the MiST family (MiST, SiDi,
# SiDi128, Poseidon). One file for every board: the board clock is CLOCK_27 or
# CLOCK_50. Derived from the Calypso port (teiram/calypso-ports, alto).

set pll_base pll|altpll_component|auto_generated|pll1

if {[get_collection_size [get_ports -nowarn {CLOCK_27}]] > 0} {
	create_clock -name {CLOCK_27} -period 37.037 [get_ports {CLOCK_27}]
}
if {[get_collection_size [get_ports -nowarn {CLOCK_50}]] > 0} {
	create_clock -name {CLOCK_50} -period 20.000 [get_ports {CLOCK_50}]
}
create_clock -name {SPI_SCK} -period 41.666 -waveform { 20.8 41.666 } [get_ports {SPI_SCK}]

derive_pll_clocks
derive_clock_uncertainty

set clk_sys ${pll_base}|clk[0]
set clk_mem $clk_sys

# SDRAM_CLK = clk_mem inverted by the DDIO register of the pin
create_generated_clock -name sdram_clk -source [get_pins $clk_mem] -invert [get_ports {SDRAM_CLK}]

set sys_group [list $clk_sys sdram_clk]

# clk[1] is the clock of the VGA picture. The line buffer is a memory with a clock for each
# side, and the rest goes through synchronizers
set groups [list -group [get_clocks {SPI_SCK}] -group [get_clocks $sys_group] -group [get_clocks ${pll_base}|clk[1]]]

# HDMI (SiDi128, rtl/alto_hdmi.sv): 74.25 MHz for two pixels and 148.5 MHz for the pins.
# HDMI_PCLK is the second one inverted by the DDIO register of the pin
if {[get_collection_size [get_ports -nowarn {HDMI_PCLK}]] > 0} {
	set hdmi_base pll_hdmi|altpll_component|auto_generated|pll1
	create_generated_clock -name hdmi_pclk -source [get_pins ${hdmi_base}|clk[1]] -invert [get_ports {HDMI_PCLK}]
	lappend groups -group [get_clocks [list ${hdmi_base}|clk[0] ${hdmi_base}|clk[1] hdmi_pclk]]
}
eval set_clock_groups -asynchronous $groups

# SPI
set_input_delay -add_delay -clock_fall -clock [get_clocks {SPI_SCK}] 1.000 [get_ports {SPI_DI CONF_DATA0 SPI_SS2 SPI_SS3}]
set_output_delay -add_delay -clock_fall -clock [get_clocks {SPI_SCK}] 1.000 [get_ports {SPI_DO}]

# SDRAM reads: the chip launches DQ on a rising edge of SDRAM_CLK (tAC 6 ns at
# CL 2, tOH 2.7 ns); rtl/alto_sdram.sv takes it on the next falling edge of clk_mem.
set_input_delay -clock sdram_clk -max 6.0 [get_ports {SDRAM_DQ[*]}]
set_input_delay -clock sdram_clk -min 2.7 [get_ports {SDRAM_DQ[*]}]
# Writes, address and commands: launched on clk_mem, taken by the chip half a
# period later (tIS 1.5 ns, tIH 0.8 ns)
set_output_delay -clock sdram_clk -max  1.5 [get_ports {SDRAM_DQ[*] SDRAM_A[*] SDRAM_BA[*] SDRAM_DQM* SDRAM_n* SDRAM_CKE}]
set_output_delay -clock sdram_clk -min -0.8 [get_ports {SDRAM_DQ[*] SDRAM_A[*] SDRAM_BA[*] SDRAM_DQM* SDRAM_n* SDRAM_CKE}]

# Pins where timing does not matter
set_false_path -to [get_ports {VGA_* LED}]
set_false_path -to [get_ports -nowarn {I2S_* AUDIO_L AUDIO_R}]

# HDMI: the data leaves on the rising edge of clk[1] and the IT6613 takes it on the rising edge
# of HDMI_PCLK, half a cycle later (setup and hold about 1 ns)
if {[get_collection_size [get_ports -nowarn {HDMI_PCLK}]] > 0} {
	set_output_delay -clock hdmi_pclk -max  1.5 [get_ports {HDMI_R[*] HDMI_G[*] HDMI_B[*] HDMI_HS HDMI_VS HDMI_DE}]
	set_output_delay -clock hdmi_pclk -min -1.5 [get_ports {HDMI_R[*] HDMI_G[*] HDMI_B[*] HDMI_HS HDMI_VS HDMI_DE}]
	set_false_path -to [get_ports {HDMI_RST HDMI_SDA HDMI_SCL HDMI_MCLK HDMI_BCK HDMI_LRCK HDMI_SDATA}]
	set_false_path -from [get_ports {HDMI_SDA HDMI_SCL}]
}
