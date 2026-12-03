# Créditos de arte y audio

Todo el arte de Noches de Diciembre es propio, generado por código (`scripts_dev/generar_*.gd`). El audio también es propio: sintetizado por código (chiptune), sin archivos con derechos.

| Recurso | Origen |
|---|---|
| Elfos, pesebre y estrella (`assets/sprites/novena/`) | Propio, `scripts_dev/generar_sprites_novena.gd` |
| Animación `brindar` del elfo y mesa con cervezas (`mesa_cervezas.png`) | Propio, mismo generador |
| Camino navideño y velitas: adoquín nevado, farolitos de papel, arbolito, lazo, guirnalda y velitas (`assets/sprites/navidad/adoquin_nevado.png`, `farolito_hoja.png`, `arbolito_navidad.png`, `lazo_navidad.png`, `guirnalda_camino.png`, `velita_hoja.png`) | Propio, `scripts_dev/generar_sprites_velitas.gd` |
| Reto de la alborada: botella de cerveza y mesa de la casa (`assets/sprites/alborada/cerveza.png`, `mesa_casa.png`) | Propio, `scripts_dev/generar_sprites_alborada.gd` |
| Nochebuena: Los Gruñones (4 pelajes verdes y grises, creación original), regalos de colores y trineo de Papá Noel con renos (`assets/sprites/nochebuena/grunon_hoja.png`, `regalo_hoja.png`, `trineo_papa_noel.png`) | Propio, `scripts_dev/generar_sprites_nochebuena.gd` |
| Ropa navideña del jugador: gorro de Papá Noel, saco rojo y verde con copos y bufanda (`assets/sprites/jugador/jugador_navidad_hoja.png`, `jugador_navidad_frames.tres`) | Propio, `scripts_dev/generar_sprites_jugador_navidad.gd` (extiende `generar_sprites_jugador.gd`) |
| Jinete navideño del caballo: el mismo gorro, saco y bufanda del jugador sobre el jinete (`assets/sprites/caballo/caballo_navidad_hoja.png`, `caballo_navidad_frames.tres`); el caballo sin jinete no cambia | Propio, `scripts_dev/generar_sprites_caballo_navidad.gd` (extiende `generar_sprites_caballo.gd`); prendas compartidas con el jugador en `scripts_dev/ropa_navidena.gd` |
| Pólvora (cohetes, chispas, volcanes, texto en el cielo) | Propio, partículas de Godot sin texturas externas |
| Audio: silbido y estallido de la pólvora (`assets/audio/efectos/*.wav`) y villancico en bucle (`assets/audio/musica/villancico.ogg`) | Generados por computador, `scripts_dev/generar_audio.gd` (ondas de pulso, triángulo y ruido; el OGG se convierte con ffmpeg). Melodía: adaptación aproximada de "Noche de paz" (Franz Gruber, 1818), de dominio público |
| José (túnica marrón con bastón) y María (manto azul) de la novena, con caminar, quieto, asustado y cantar (`assets/sprites/jose_maria/`) | Propio, `scripts_dev/generar_sprites_jose_maria.gd` |
