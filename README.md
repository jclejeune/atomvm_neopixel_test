# AtomVM + NeoPixel WS2812 sur ESP32

Guide pour faire fonctionner une matrice LED WS2812 (NeoPixel) avec AtomVM et Erlang sur ESP32.

## Prérequis

- Ubuntu 24.04 (ou similaire)
- ESP32 avec flash 4MB minimum
- Matrice WS2812 (ex: 8x8 = 64 LEDs)

## 1. Installation ESP-IDF

```bash
# Dépendances
sudo apt update
sudo apt install git wget flex bison gperf python3 python3-pip python3-venv \
    cmake ninja-build ccache libffi-dev libssl-dev dfu-util libusb-1.0-0

# Clone ESP-IDF v5.1.4
mkdir -p ~/esp
cd ~/esp
git clone -b v5.1.4 --recursive https://github.com/espressif/esp-idf.git --depth 1

# Installation toolchain (plusieurs Go)
cd esp-idf
./install.sh esp32

# Activer l'environnement (à faire à chaque session)
. ./export.sh
```

## 2. Compilation AtomVM avec NIF NeoPixel

```bash
# Clone AtomVM
cd ~/esp
git clone --recursive https://github.com/atomvm/AtomVM.git
cd AtomVM

# Ajouter la NIF neopixel
cd src/platforms/esp32/components
git clone https://github.com/atomvm/atomvm_neopixel.git
cd ../../../..

# Build
cd src/platforms/esp32
. ~/esp/esp-idf/export.sh
idf.py set-target esp32
idf.py build

# Flash AtomVM sur l'ESP32
idf.py -p /dev/ttyUSB0 flash
```

## 3. Création du projet Erlang

```bash
cd ~/esp
rebar3 new app neopixel_test
cd neopixel_test
```

### rebar.config

```erlang
{erl_opts, [debug_info]}.

{deps, [
    {atomvm_neopixel, {git, "https://github.com/atomvm/atomvm_neopixel.git", {branch, "master"}}}
]}.

{plugins, [
    atomvm_rebar3_plugin
]}.

{atomvm_rebar3_plugin, [
    {packbeam, []}
]}.
```

### src/neopixel_test.erl

```erlang
-module(neopixel_test).
-export([start/0]).

-define(PIN, 18).
-define(NUM_LEDS, 64).

start() ->
    {ok, NeoPixel} = neopixel:start(?PIN, ?NUM_LEDS),
    loop(NeoPixel).

loop(NeoPixel) ->
    %% Rouge (intensité basse pour pas se cramer les yeux)
    set_all(NeoPixel, 20, 0, 0),
    neopixel:refresh(NeoPixel),
    timer:sleep(500),
    
    %% Eteint
    neopixel:clear(NeoPixel),
    neopixel:refresh(NeoPixel),
    timer:sleep(500),
    
    loop(NeoPixel).

set_all(NeoPixel, R, G, B) ->
    lists:foreach(
        fun(I) -> neopixel:set_pixel_rgb(NeoPixel, I, R, G, B) end,
        lists:seq(0, ?NUM_LEDS - 1)
    ).
```

## 4. Compilation et flash du programme

```bash
rebar3 compile
rebar3 atomvm packbeam
rebar3 atomvm esp32_flash -p /dev/ttyUSB0
```

## 5. Moniteur série (debug)

```bash
# Installer picocom si nécessaire
sudo apt install picocom

# Lancer le moniteur
picocom -b 115200 /dev/ttyUSB0
# Quitter: Ctrl+A puis Ctrl+X
```

## API NeoPixel

| Fonction | Description |
|----------|-------------|
| `neopixel:start(Pin, NumLeds)` | Initialise, retourne `{ok, Pid}` |
| `neopixel:set_pixel_rgb(Pid, Index, R, G, B)` | Définit une LED (index 0 à N-1) |
| `neopixel:set_pixel_hsv(Pid, Index, H, S, V)` | Couleur en HSV |
| `neopixel:refresh(Pid)` | Envoie les données aux LEDs |
| `neopixel:clear(Pid)` | Éteint toutes les LEDs |
| `neopixel:stop(Pid)` | Arrête le driver |

## Notes

- Les valeurs RGB vont de 0 à 255, mais 20-30 suffit pour un usage normal
- Le pin par défaut dans cet exemple est GPIO 18
- La matrice 8x8 = 64 LEDs, indexées de 0 à 63