-module(neopixel_test).
-export([start/0]).

-define(PIN, 18).
-define(NUM_LEDS, 64).

start() ->
    {ok, NeoPixel} = neopixel:start(?PIN, ?NUM_LEDS),
    loop(NeoPixel).

loop(NeoPixel) ->
    %% Rouge
    set_all(NeoPixel, 255, 0, 0),
    neopixel:refresh(NeoPixel),
    timer:sleep(500),
    
    %% Eteint
    neopixel:clear(NeoPixel),
    neopixel:refresh(NeoPixel),
    timer:sleep(500),
    
    %% Bleu
    set_all(NeoPixel, 0, 0, 255),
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