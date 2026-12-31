# 🏮 Café del Alma — Pan de Medianoche & Café Espiritual

**Café del Alma** es un juego *cozy* narrativo y simulador de panadería/cafetería en 2D desarrollado en **Godot 4.x** (GDScript con tipado estático), inspirado en *Coffee Talk*, *VA-11 Hall-A* y *El Viaje de Chihiro* (*Spirited Away*).

## ✨ Sobre el juego
Eres el anfitrión de una pequeña panadería y cafetería de madera escondida en el umbral entre el mundo de los vivos y los espíritus. Cada medianoche, bajo una lluvia constante iluminada por faroles de papel, flores de cempasúchil y cerezos, distintos viajeros espectrales entran a refugiarse del frío.





Tu misión es escuchar sus recuerdos, deducir qué necesita su corazón usando tu **Libreta de Recetas** y preparar la combinación adecuada sin presión ni temporizadores.






## 🎮 Características principales
* **Narrativa *Cozy* sin estrés:** 5 noches completas con 5 visitantes únicos (Mensajero Kitsune, Farolero de Hollín, Samurái Errante de Papel, Viajera del Valle de Cempasúchil y El Guardián del Alba) y múltiples expresiones emocionales.
* **Preparación táctil en 2 pasos:**
  * **Horno:** Pan de Muerto, Concha, Mochi Suave y Taiyaki Crujiente.
  * **Barra:** Chocolate Caliente Espeso y Café Espiritual.
* **6 Combinaciones Emblemáticas:** *Abrazo de Noviembre*, *Serenidad Nocturna*, *Dulce Refugio*, *Chispa del Camino*, *Recuerdo Dorado* y *Nube Tibia*.
* **Mezclador Ambiental Lo-Fi:** Control independiente de música lo-fi, lluvia en el ventanal, crepitar del horno y efectos de barra mediante `AudioServer`.
* **Progresión y Decoración:** Gana Monedas de Cobre al cierre de cada noche para desbloquear detalles acogedores en el local (Gato Calicó, Bonsái de Cerezo, Faroles de Cempasúchil y Radio Lo-Fi).
* **Multiplataforma:** Diseñado para PC y exportación Web (HTML5) jugable directo en navegador en **itch.io**.

## 🛠️ Tecnologías y Arquitectura
* **Motor:** Godot Engine 4.x (Renderizador *Compatibility* optimizado para Pixel Art y WebGL).
* **Lenguaje:** GDScript con tipado estático y recursos desacoplados (`Resource` / `.tres`).
* **Estructura del proyecto:**
  * `assets/` — Sprites pixel-art de personajes, panadería, decoraciones y pistas de audio.
  * `resources/orders/` — Datos modulares (`.tres`) de recetas, pistas emocionales y reacciones.
  * `scenes/` — Escena principal (`MainCafe.tscn`), libreta (`RecipeBook.tscn`) y tienda nocturna (`NightShop.tscn`).
  * `scripts/` — Lógica de flujo de clientes, estación de preparación, sistema de guardado y mezclador de sonido.

## 🚀 Cómo ejecutar el proyecto
1. Clona este repositorio o descarga el código fuente.
2. Abre **Godot 4.x**, haz clic en **Importar** y selecciona el archivo `CafeDelAlma/project.godot`.
3. Presiona **F5** para iniciar la partida.
