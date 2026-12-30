// HDMI output for the SiDi128 (ITE IT6613 transmitter, 24-bit RGB input): always 1920x1080 at
// 60 Hz, whatever the mode of the VGA is, so the television never loses the sync.
//
// The ARM configures the IT6613 over I2C (user_io, command 0x30) 1 to 2 s after the core is
// loaded, and i2c_hiclk of user_io_hdmi asks it for this mode. HDMI_RST is held high:
// resetting the chip from here would undo that.
//
// alto_video gives two pixels for each clock of 74.25 MHz (74.22, 0.04% slow). They go out one
// by one with a clock of the double, from the same PLL. HDMI_PCLK is that clock inverted: the
// chip takes the data half a cycle after it leaves.
//
// The Alto has no sound: the I2S lines carry silence.
//
// Shaeon (Carlos Palmero) for rwmist-devel.

module alto_hdmi #(
    parameter BIG_OSD = 1'b1,
    parameter IO_CLK_FREQ = 47_000_000
) (
    input clk_io,
    input i2c_start,
    input i2c_read,
    input [6:0] i2c_addr,
    input [7:0] i2c_subaddr,
    input [7:0] i2c_dout,
    output [7:0] i2c_din,
    output i2c_ack,
    output i2c_end,

    input clk_hdmi,
    input clk_hdmi2,
    input SPI_SCK,
    input SPI_SS3,
    input SPI_DI,
    input [1:0] pixels,
    input [1:0] frame,
    input gray,
    input hsync,
    input vsync,
    input hblank,
    input vblank,
    input de,

    output HDMI_RST,
    output reg [7:0] HDMI_R,
    output reg [7:0] HDMI_G,
    output reg [7:0] HDMI_B,
    output reg HDMI_HS,
    output reg HDMI_VS,
    output reg HDMI_DE,
    output HDMI_PCLK,
    inout HDMI_SDA,
    inout HDMI_SCL,
    output HDMI_MCLK,
    output HDMI_BCK,
    output HDMI_LRCK,
    output HDMI_SDATA
);

    assign HDMI_RST = 1'b1;
    assign HDMI_MCLK = 1'b0;

    i2c_master #(IO_CLK_FREQ) i2c_master(
        .CLK(clk_io),
        .I2C_START(i2c_start),
        .I2C_READ(i2c_read),
        .I2C_ADDR(i2c_addr),
        .I2C_SUBADDR(i2c_subaddr),
        .I2C_WDATA(i2c_dout),
        .I2C_RDATA(i2c_din),
        .I2C_END(i2c_end),
        .I2C_ACK(i2c_ack),
        .I2C_SCL(HDMI_SCL),
        .I2C_SDA(HDMI_SDA)
    );

    i2s i2s(
        .reset(1'b0),
        .clk(clk_io),
        .clk_rate(IO_CLK_FREQ),
        .sclk(HDMI_BCK),
        .lrclk(HDMI_LRCK),
        .sdata(HDMI_SDATA),
        .left_chan(16'd0),
        .right_chan(16'd0)
    );

    wire [3:0] left;
    wire [3:0] right;
    wire [3:0] blue;
    wire hs;
    wire vs;
    wire de_osd;

    alto_osd #(
        .BIG_OSD(BIG_OSD))
    alto_osd(
        .clk_vid(clk_hdmi),
        .SPI_SCK(SPI_SCK),
        .SPI_SS3(SPI_SS3),
        .SPI_DI(SPI_DI),
        .pixels(pixels),
        .frame(frame),
        .gray(gray),
        .hsync(hsync),
        .vsync(vsync),
        .hblank(hblank),
        .vblank(vblank),
        .de(de),
        .left(left),
        .right(right),
        .blue(blue),
        .hs(hs),
        .vs(vs),
        .de_out(de_osd)
    );

    // Changes with each pair, so clk_hdmi2 knows which of its two edges comes first
    reg pair = 1'b0;
    always @(posedge clk_hdmi) pair <= ~pair;

    reg pair_r = 1'b0;
    reg [3:0] y;
    reg [3:0] b;
    reg hs_r;
    reg vs_r;
    reg de_r;

    always @(posedge clk_hdmi2) begin
        pair_r <= pair;
        y <= pair != pair_r ? left : right;
        b <= blue;
        hs_r <= hs;
        vs_r <= vs;
        de_r <= de_osd;

        HDMI_R <= de_r ? {y, y} : 8'd0;
        HDMI_G <= de_r ? {y, y} : 8'd0;
        HDMI_B <= de_r ? {y | b, y | b} : 8'd0;
        HDMI_HS <= hs_r;
        HDMI_VS <= vs_r;
        HDMI_DE <= de_r;
    end

    altddio_out #(
        .extend_oe_disable("OFF"),
        .lpm_type("altddio_out"),
        .oe_reg("UNREGISTERED"),
        .power_up_high("OFF"),
        .width(1))
    hdmi_pclk_ddr(
        .datain_h(1'b0),
        .datain_l(1'b1),
        .outclock(clk_hdmi2),
        .dataout(HDMI_PCLK),
        .aclr(1'b0),
        .aset(1'b0),
        .oe(1'b1),
        .outclocken(1'b1),
        .sclr(1'b0),
        .sset(1'b0),
        .oe_out()
    );

endmodule
