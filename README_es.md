# Xerox Alto para MiST, SiDi, SiDi128 y Poseidon

[English version](README.md)

El Xerox Alto II XM, el ordenador de Xerox PARC (1973) que introdujo la pantalla de mapa de bits, el ratón y las ventanas, para
las placas de la familia MiST. Tiene 256K palabras de memoria, dos unidades de disco Diablo 31 de 2,5 MB y una pantalla
vertical de 606x808 píxeles.

Es el core para Calypso de Manuel Teira
([teiram/calypso-ports](https://github.com/teiram/calypso-ports/tree/master/alto), versión 0.3). Lo escribió a partir del
manual de hardware del Alto, y ejecuta el microcódigo original de Xerox.

| | Poseidon | SiDi128 | MiST | SiDi |
|---|---|---|---|---|
| FPGA | EP4CGX150 | 10CL120 | EP3C25 | EP4CE22 |
| Vídeo | VGA 6 bits | VGA 8 bits | VGA 6 bits | VGA 6 bits |
| HDMI | – | 1920x1080 | – | – |

![El Executive con la lista de ficheros](docs/executive.png)

## Vídeo

La imagen tiene un punto por cada píxel del Alto. *Screen* elige el modo que mejor se vea en el monitor:

| Modo | Reloj de píxel | Frecuencia |
|---|---|---|
| 1440x900 (el inicial) | 106,7 MHz | 60 Hz |
| 1280x1024 | 106,7 MHz | 59 Hz |
| 1152x864 | 106,7 MHz | 74 Hz |
| 1600x900 | 106,7 MHz | 59 Hz |

Hace falta un monitor que admita alguno de estos modos por la entrada VGA. No hay modo de 15 kHz para una televisión, porque
808 líneas no caben en ella.

Si el monitor deja la imagen a un lado, es que ha tomado el borde de la página por el de la pantalla. Se elige *White Frame* o
*Gray* en *Border* y se usa el autoajuste del monitor.

## HDMI (SiDi128)

En la SiDi128 el core también saca la imagen por el conector HDMI (transmisor ITE IT6613): siempre 1920x1080 a 60 Hz, el modo
de cualquier televisión, sea cual sea *VGA Screen*. El Alto no tiene sonido.

- La temporización de la imagen no cambia ni se para nunca: la tele no pierde el sincronismo con un reset ni con las opciones
  del OSD.
- El ARM de la placa configura el transmisor 1-2 s después de cargar el core, primero para otro modo y luego para este. La
  imagen puede tardar unos segundos.

## Estado

Compila y cumple tiempos en las cuatro placas (MiST con Quartus 13.1, las demás con 17.0):

| | MiST | SiDi | SiDi128 | Poseidon |
|---|---|---|---|---|
| Elementos lógicos | 4.761 (19 %) | 4.722 (21 %) | 5.501 (5 %) | 4.744 (3 %) |
| Bloques de memoria M9K | 37 de 66 | 37 de 66 | 42 de 432 | 37 de 720 |
| Peor setup / hold | 7,87 / 0,12 ns | 6,57 / 0,14 ns | 1,32 / 0,13 ns | 7,66 / 0,09 ns |

Todavía sin probar en las placas. En simulación el core da el mismo resultado que el simulador palo en cada microinstrucción: el Executive, dos discos con escritura y Galaxian.

La interfaz Ethernet está porque algunos programas la necesitan, pero no está conectada a ninguna red.

## Uso

El core no necesita ROM. Necesita una imagen de disco, que no está incluida: un fichero `.dsk` de 2.601.648 bytes, como los de
[ContrAlto](https://github.com/livingcomputermuseum/ContrAlto/tree/master/Contralto/Disk) (los `.dsk44` son para otra unidad y
no sirven). `allgames.dsk` es bueno para empezar.

1. Se elige la imagen con *Disk Drive 0*. El Alto arranca solo y muestra el Executive tras unos 9 segundos.
2. Se escribe `?` para ver la lista de ficheros, o el nombre de un programa y Return para ejecutarlo.

| Para ejecutar | Se escribe |
|---|---|
| Un juego en un fichero `.boot` | `bootfrom galaxian.boot` |
| Smalltalk-76 | `resume xmsmall.boot` |
| Smalltalk-80 (disco `maststlk.dsk`, cerca de un minuto) | `altost80 altost80feb8.im` |

En las órdenes con flecha hay que dejar un espacio a cada lado: `copy nuevo.txt ← viejo.txt`. El ajedrez espera cerca de un
minuto a un servidor de red antes de mostrar el tablero. Para salir de un programa sin salida se usa *Reset*.

### Discos

- Los programas escriben en los discos y los cambios van a los ficheros de la SD: conviene guardar una copia de las imágenes.
  **No hay que apagar la placa con el LED encendido.**
- *Disk Drive 1* es para un segundo disco. Los discos se pueden cambiar con el Alto encendido. Para arrancar desde otro disco en
  la unidad 0 se usa *Reset*.
- El tamaño de las imágenes no es múltiplo de 512 bytes. El firmware de la placa lee el último trozo desde noviembre de 2026.
  Con uno anterior hay que agrandar el fichero a 2.601.984 bytes: `truncate -s 2601984 disco.dsk`, o en Windows, como
  administrador, `fsutil file seteof disco.dsk 2601984`.

### Control Store

Elige entre dos versiones del Alto II: 3K palabras de RAM para microcódigo, o 1K y una segunda ROM para los programas escritos
en Mesa. Cambia con el siguiente *Reset*. Smalltalk-80 y Othello necesitan los 3K, y los programas en Mesa van con los dos.

## Teclado y ratón

Las letras, los números y los símbolos están en el sitio de un teclado US.

| Tecla | Alto |
|---|---|
| ` o cursor izquierda | ← |
| Supr | DEL |
| F10 | LF |
| Bloq Mayús | LOCK |
| F7, F8, F9 | Teclas en blanco: superior, central e inferior |

El Alto usa los tres botones del ratón. Alt funciona como el central.

## OSD

| Opción | Notas |
|---|---|
| Disk Drive 0, Disk Drive 1 | `.DSK` |
| Screen, o VGA Screen en la SiDi128 | el modo de la VGA |
| Border | gris, marco blanco o negro |
| Control Store | 3K RAM, o 2K ROM + 1K RAM |
| Reset | reinicia el Alto desde la unidad 0 |

El LED se enciende mientras se carga un disco y mientras hay cambios que aún no están en la SD.

## Cambios respecto al core de Calypso

- Salida HDMI en la SiDi128: una segunda imagen de 1920x1080 con sus propias lecturas de la memoria de vídeo
  (`rtl/alto_video.sv`) y dos relojes, 74,25 MHz para cada dos píxeles y 148,5 MHz para los pines (`rtl/alto_hdmi.sv`).
  `rtl/user_io_hdmi.v` es el `user_io.v` de mist-modules con un bit más, que le pide ese modo al ARM.
- Top de placa (`rtl/alto_mist_top.sv`) para las cuatro placas, elegida con una macro en cada `.qsf`: reloj de 27 o 50 MHz, VGA
  de 6 u 8 bits. Un PLL da 47,06 MHz al Alto (47,01 desde 27 MHz) y 53,33 MHz a la imagen.
- La SDRAM se refresca el doble de veces: los chips de estas placas tienen 8192 filas, y el de la Calypso 4096.
- `SDRAM_CLK` es el reloj de memoria invertido en el registro DDIO del pin; el controlador de la
  SDRAM (`rtl/alto_sdram.sv`) toma el dato leído en el flanco de bajada y lo registra en el siguiente
  de subida, sin más latencia. El modelo del chip en `sim/` funciona igual.
- `sim/build.sh` construye una prueba que ejecuta el core a la vez que el simulador
  [palo](https://github.com/hsnaves/palo) y compara cada microinstrucción, la memoria, los discos y las imágenes. `sim/osd.sh`
  comprueba la temporización de la VGA y del HDMI con el OSD.

## Compilar

```
git clone --recursive https://github.com/rwmist-devel/Alto_MiST.git
```

Cada placa tiene su proyecto en `boards/<placa>/` (`alto_<placa>.qpf`):

- Poseidon, SiDi128, SiDi: Quartus Prime Lite 17.0.
- MiST: Quartus II 13.1 (el último con Cyclone III).

Los PLL (`pll.v` de cada placa, y `pll_hdmi.v` en la SiDi128) y los
`.qsf` los genera `tools/mkall.sh`. Las restricciones de tiempos son comunes a todas las
placas (`boards/alto.sdc`).

GitHub Actions (`.github/workflows/build.yml`) compila las cuatro placas y guarda los `.rbf`
como artefacto; una etiqueta `v*` crea además una release.

## Créditos

- **Manuel Teira (teiram)**: el core, para la Calypso.
- **Xerox PARC**: el Alto y su microcódigo.
- **Living Computers: Museum + Labs** ([ContrAlto](https://github.com/livingcomputermuseum/ContrAlto)) y **hsnaves**
  ([palo](https://github.com/hsnaves/palo)): los simuladores que sirvieron de referencia.
- **mist-devel**: mist-modules y el firmware de MiST.

## Agradecimientos

- Al **[Retro-Wiki](https://www.retrowiki.es) FPGA-dev Team**.
- A **Ron (RetroCripta)**, por sus ideas y por probar las versiones.

## Ayuda de IA y recursos

Partes de este port se han desarrollado con la ayuda de Claude (Anthropic): código,
simulación y documentación. El acceso lo ha proporcionado
[Advanced Computer Trading, S.L.](https://www.actsl.com), que ha autorizado su publicación.
Las decisiones de diseño, la integración, las pruebas en hardware y la revisión final son
del autor.

## Licencia

Este programa es software libre: puedes redistribuirlo y/o modificarlo bajo los términos de
la Licencia Pública General GNU publicada por la Free Software Foundation, en su versión 3 o
(a tu elección) cualquier versión posterior. Ver [LICENSE](LICENSE).

Hace falta la versión 3 porque los ficheros de mist-modules son GPL v3 o posterior. El top del core
de Calypso es GPL v2 o posterior; sus demás ficheros no llevan aviso (calypso-ports no
tiene fichero LICENSE), y los de terceros mantienen sus propios avisos.
El microcódigo del ordenador, en `rom/`, pertenece a sus dueños.

## Exención de responsabilidad

Este proyecto se ofrece "tal cual", sin garantía de ningún tipo. Los autores no serán
responsables de ningún daño derivado de su uso; úsalo bajo tu propia responsabilidad.

---

Port de Shaeon (Carlos Palmero).
