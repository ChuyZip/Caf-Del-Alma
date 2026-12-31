# Café del Alma (Godot 4.x)

Proyecto base listo para abrir en Godot 4.3+ (`project.godot`).

## Archivos incluidos
- `project.godot`: Resolución pixel-art `640x360` (ventana `1280x720`), filtro `Nearest` (`default_texture_filter=0`), renderizador `GL Compatibility` para PC y HTML5 (itch.io).
- `default_bus_layout.tres`: Buses `Master`, `LoFi`, `Rain`, `Oven` y `SFX`.
- `scripts/`: `GameManager.gd`, `OrderData.gd`, `CounterStation.gd`, `CustomerManager.gd`, `SoundMixerUI.gd`, `RecipeBookUI.gd`, `NightShopUI.gd`, `MainCafeController.gd`.
- `resources/orders/`: Las 6 recetas emblemáticas (`01_abrazo_noviembre.tres` a `06_nube_tibia.tres`).
- `scenes/`: `MainCafe.tscn`, `RecipeBook.tscn` y `NightShop.tscn`.

## Rutas de Assets esperadas
Coloca tus imágenes recortadas (PNG sin fondo magenta) en:
- `assets/backgrounds/main_bakery_bg.png`
- `assets/backgrounds/decor/` (`cat_calico.png`, `lofi_radio.png`, `marigold_lantern.png`, `sakura_bonsai.png`)
- `assets/characters/` (`kitsune_courier_calm.png`, `kitsune_courier_smile.png`, etc.)
- `assets/food/` (`pan_de_muerto.png`, `concha.png`, `mochi.png`, `taiyaki.png`, `chocolate_caliente.png`, `cafe_espiritual.png`)

## Exportar a Web (itch.io)
1. Editor > Manage Export Templates > descargar las de tu versión.
2. Project > Export > preset "Web" (incluido, sin hilos) > exportar como `build/web/index.html`.
3. Comprimir el contenido de `build/web/` (con `index.html` en la raíz) y subirlo como proyecto HTML.
4. En itch.io: "This file will be played in the browser", tamaño 1280x720, botón de pantalla completa.

## Audio
Ver `assets/audio/LEEME.txt`.

## Controles
- Esc u "Opciones": pausa, mezclador, guardar, cargar y nueva partida.
- Clic en el cuadro de diálogo: completa el texto.
- La partida se guarda en `user://savegame.save` (en Web, en el almacenamiento del navegador).

## Capas de la escena (de atrás hacia delante)
Fondo > lluvia (recortada al ventanal) > interior con vidrios transparentes > visitante > mostrador > adornos y vapor > interfaz.
