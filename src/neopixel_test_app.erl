%%%-------------------------------------------------------------------
%% @doc neopixel_test public API
%% @end
%%%-------------------------------------------------------------------

-module(neopixel_test_app).

-behaviour(application).

-export([start/2, stop/1]).

start(_StartType, _StartArgs) ->
    neopixel_test_sup:start_link().

stop(_State) ->
    ok.

%% internal functions
