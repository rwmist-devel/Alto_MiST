// The picture of the HDMI from alto_video to the pins, with the OSD.

module hdmi_tb(
    input clk,
    input clk2,
    input [1:0] border,
    input SPI_SCK,
    input SPI_SS3,
    input SPI_DI,
    output [7:0] r,
    output [7:0] g,
    output [7:0] b,
    output hs,
    output vs,
    output de
);

    wire [1:0] pixels;
    wire [1:0] frame;
    wire gray, hsync, vsync, hblank, vblank, de_core;

    // Vertical stripes of one pixel, inverted in every line
    reg [6:0] a = 7'd0;
    always @(posedge clk) a <= a + 7'd1;

    alto_video #(.HDMI(1)) alto_video(
        .clk_vid(clk), .enable(1'b1), .mode(2'd0), .border(border), .line_req(), .line(),
        .clk_sys(clk), .line_we(1'b1), .line_addr(a), .line_data(a[6] ? 16'hAAAA : 16'h5555),
        .pixels(pixels), .frame(frame), .gray(gray), .hsync(hsync), .vsync(vsync),
        .hblank(hblank), .vblank(vblank), .de(de_core));

    alto_hdmi alto_hdmi(
        .clk_io(1'b0), .i2c_start(1'b0), .i2c_read(1'b0), .i2c_addr(7'd0), .i2c_subaddr(8'd0), .i2c_dout(8'd0),
        .i2c_din(), .i2c_ack(), .i2c_end(),
        .clk_hdmi(clk), .clk_hdmi2(clk2), .SPI_SCK(SPI_SCK), .SPI_SS3(SPI_SS3), .SPI_DI(SPI_DI),
        .pixels(pixels), .frame(frame), .gray(gray), .hsync(hsync), .vsync(vsync),
        .hblank(hblank), .vblank(vblank), .de(de_core),
        .HDMI_RST(), .HDMI_R(r), .HDMI_G(g), .HDMI_B(b), .HDMI_HS(hs), .HDMI_VS(vs), .HDMI_DE(de),
        .HDMI_PCLK(), .HDMI_SDA(), .HDMI_SCL(), .HDMI_MCLK(), .HDMI_BCK(), .HDMI_LRCK(), .HDMI_SDATA());

endmodule

// Not used here
module i2c_master #(parameter F = 0) (input CLK, I2C_START, I2C_READ, input [6:0] I2C_ADDR, input [7:0] I2C_SUBADDR, I2C_WDATA,
    output [7:0] I2C_RDATA, output I2C_END, I2C_ACK, inout I2C_SCL, I2C_SDA);
endmodule
module i2s(input reset, clk, input [31:0] clk_rate, output sclk, lrclk, sdata, input [15:0] left_chan, right_chan);
endmodule
module altddio_out #(parameter extend_oe_disable = "", lpm_type = "", oe_reg = "", power_up_high = "", width = 1) (
    input [width-1:0] datain_h, datain_l, input outclock, output [width-1:0] dataout,
    input aclr, aset, oe, outclocken, sclr, sset, output [width-1:0] oe_out);
endmodule
