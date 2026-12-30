# Progreso: Xerox Alto para la familia MiST

Organización: rwmist-devel. Origen: teiram/calypso-ports (commit b6b4d90), alto v0.3; submódulo mist-modules@d239442.
No estaba para MiST ni SiDi.

## Hecho (30/12)
- Un solo PLL: 47,06 MHz (Alto y SDRAM) y 53,33 MHz (VGA, dos píxeles por reloj con DDIO). Desde 27 MHz, 47,01 y 53,28.
- SDRAM_CLK = reloj invertido (DDIO); el dato se toma en el flanco de bajada. Refresco cada 350 relojes (8192 filas).
- HDMI de la SiDi128 fijo a 1920x1080 a 60 Hz: segundo alto_video (HDMI=1) a 74,22 MHz con su puerto en la SDRAM, y
  alto_hdmi.sv a 148,44 MHz. El bit i2c_hiclk (rtl/user_io_hdmi.v) hace que el ARM configure el IT6613 para 1080p.
- Los cambios de los ficheros de Manuel: alto_cpu (ruta de las ROM), alto_sdram, alto_video, alto_osd (data enable) y
  alto_machine (segunda imagen). El resto son los suyos.

## Simulado (30/12, sim/build.sh y sim/osd.sh)
- El core a la vez que el simulador palo, con el chip de SDRAM a reloj invertido: 0 diferencias en microinstrucciones,
  memoria, líneas de pantalla, discos (en la SDRAM y en la tarjeta) e imágenes VGA y HDMI. Tres pruebas:
  - games.dsk, 3K, 15 s: arranque y lista de ficheros.
  - nonprog.dsk y bcpl.dsk, 2K ROM, 20 s: dos discos, ratón y una orden que escribe en el disco.
  - allgames.dsk, 3K, 26 s: bootfrom galaxian.boot, que carga microcódigo propio.
- HDMI hasta los pines, con el OSD: 2200x1125 puntos, 1920x1080 visibles, sin errores. Los cuatro modos de la VGA.
- No simulado aquí: Smalltalk, programas en Mesa y Othello (Manuel los da por buenos en la Calypso).

- Compilación (30/12, Quartus 17.0.2; MiST con 13.1.4):

| | MiST | SiDi | SiDi128 | Poseidon |
|---|---|---|---|---|
| Elementos lógicos | 4.761 (19 %) | 4.722 (21 %) | 5.501 (5 %) | 4.744 (3 %) |
| Bloques de memoria M9K | 37 de 66 | 37 de 66 | 42 de 432 | 37 de 720 |
| Peor setup / hold | 7,87 / 0,12 ns | 6,57 / 0,14 ns | 1,32 / 0,13 ns | 7,66 / 0,09 ns |

## Pendiente
- Pruebas en placa, sobre todo el HDMI a 148,5 MHz de la SiDi128: es el primer core nuestro con ese reloj.
- Red: la interfaz Ethernet no está conectada a nada.
