// Takes a picture with the data enable, as the IT6613 does, and checks the timing.
//   hdmi_tb picture border
#include <cstdio>
#include <cstdlib>
#include <vector>
#include "Vhdmi_tb.h"

int main(int argc, char **argv) {
    Vhdmi_tb t;
    t.border = atoi(argv[2]);
    // clk rises with each second edge of clk2. A register of clk2 takes the old values of clk
    int n = 0;
    auto clk = [&] { t.clk2 = 0; if (n & 1) t.clk = 0; t.eval(); t.clk2 = 1; if (!(n & 1)) t.clk = 1; t.eval(); n++; };
    auto byte = [&](int b) {
        for (int i = 7; i >= 0; i--) {
            t.SPI_DI = b >> i & 1; t.SPI_SCK = 0; clk(); clk(); t.SPI_SCK = 1; clk(); clk();
        }
        t.SPI_SCK = 0; clk();
    };
    t.SPI_SS3 = 1; clk();
    for (int l = 0; l < 16; l++) {
        t.SPI_SS3 = 0; clk(); byte(0x20 | l);
        for (int x = 0; x < 256; x++) byte(l == 0 || l == 15 || x < 8 || x > 247 ? 0xFF : x % 8 == 7 ? 0 : 0x3C);
        t.SPI_SS3 = 1; clk();
    }
    t.SPI_SS3 = 0; clk(); byte(0x41); t.SPI_SS3 = 1; clk();
    for (int i = 0; i < 2200 * 1125 * 3; i++) clk();
    while (t.vs) clk();
    while (!t.vs) clk();
    std::vector<unsigned char> p;
    int hs = 1, x = 0, y = 0, bad = 0, first = -1, last = 0, total = 0, hsw = 0, line = 0, vsl = 0;
    bool ode = false, ohs = true;
    do {
        clk(); total++; line++;
        if (t.hs && !ohs) { hs++; if (line != 2200 && hs > 2) bad++; line = 0; vsl += t.vs; }
        hsw += t.hs;
        if (t.de) { p.push_back(t.r); p.push_back(t.g); p.push_back(t.b); x++; if (first < 0) first = hs; last = hs; if (t.hs || t.vs) bad++; }
        else { if (t.r | t.g | t.b) bad++; if (ode) { if (x != 1920) bad++; x = 0; y++; } }
        ode = t.de; ohs = t.hs;
    } while (total < 2200 * 1125);
    // Stripes of one pixel in the picture of the Alto, outside of the OSD
    int stripes = 0;
    for (int yy = 136; yy < 300; yy++) for (int xx = 656; xx < 1262; xx++)
        stripes += (p[3 * (yy * 1920 + xx)] == 255) != (((xx ^ yy) & 1) != (p[3 * (136 * 1920 + 656)] == 255));
    printf("border %d: %d lines of 1920, hsync %d dots, vsync %d lines, wrong stripes %d, errors %d\n", t.border, y, hsw / 1125, vsl, stripes, bad);
    FILE *f = fopen(argv[1], "wb");
    fprintf(f, "P6 1920 1080 255\n"); fwrite(p.data(), 1, p.size(), f); fclose(f);
    return bad || stripes || y != 1080;
}
