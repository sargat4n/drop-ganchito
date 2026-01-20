# Droppear Ganchito

Plugin para Counter-Strike 1.6 (AMX Mod X) que permite dropear un ganchito (knife personalizado) cuando muere un terrorista. Solo los terroristas pueden recogerlo. El ganchito desaparece tras un tiempo configurable y se limpia al iniciar cada ronda.

## Demo (video)

[Ver demo](demo.mp4)

## Requisitos

- AMX Mod X 1.8.2 o superior
- Módulos: engine, fakemeta, cstrike
- Modelos:
  - models/p_knife_1.mdl
  - models/v_knife_1.mdl

## Instalación

1) Compilá el plugin `droppear-ganchito.sma`.
2) Copiá el `.amxx` en `cstrike/addons/amxmodx/plugins/`.
3) Copiá los modelos en `cstrike/models/`:
   - `p_knife_1.mdl`
   - `v_knife_1.mdl`
4) Activá el plugin en `cstrike/addons/amxmodx/configs/plugins.ini`:

   droppear-ganchito.amxx

5) Reiniciá el servidor o cambiá el mapa.

## Comandos

- `/ganchito` (o `ganchito` en consola): entrega el ganchito al jugador si es terrorista.

## Cvars

- `ganchito_debug` (default `0`)
  - 1: habilita logs de debug en consola del servidor.

- `ganchito_drop_pitch` (default `0.0`)
  - Rotación vertical del modelo al dropear.

- `ganchito_drop_roll` (default `80.0`)
  - Rotación lateral del modelo al dropear.

## Comportamiento

- Si un terrorista tiene el ganchito y muere, se dropea en el lugar de muerte.
- Solo los terroristas pueden recogerlo.
- El ganchito desaparece a los 15 segundos si no se recoge.
- Todos los ganchitos se eliminan al iniciar una ronda.
- Al recogerlo se reproduce un sonido (audible para todos).

## Ajustes recomendados

Si el ganchito queda vertical, ajustá las rotaciones con:

- `amx_cvar ganchito_drop_pitch 0`
- `amx_cvar ganchito_drop_roll 80`

## Autor

Sargatan (https://steamcommunity.com/id/sargatan)
