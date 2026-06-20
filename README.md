# Valentine 💜 — Reproductor de música para Android

Port a **Android (Flutter)** del elegante reproductor de música
[Valentine](https://github.com/JesusChapman/valentine) (originalmente nativo de
macOS). La meta: la misma estética cuidada —**glassmorphism**, **brillos neón**
y **letras sincronizadas**— pero en el bolsillo.

## ✨ Características

- **Reproductor con diseño premium.** Carátula con halo neón cuyo color se
  extrae automáticamente de la portada que está sonando.
- **Glassmorphism.** Vidrio esmerilado translúcido en el mini-reproductor y los
  paneles, sobre un fondo en degradado profundo.
- **Fondo dinámico.** La carátula difuminada tiñe toda la pantalla de
  reproducción.
- **Letras sincronizadas.** Resaltado línea por línea en tiempo real vía
  [LRCLib](https://lrclib.net) (la misma fuente del Valentine original). Toca una
  línea para saltar a ese momento.
- **Biblioteca del dispositivo.** Lista todas tus canciones con sus carátulas.
- **Controles completos.** Play/pausa, anterior/siguiente, aleatorio, repetir
  (todo / una), barra de progreso con búsqueda y mini-reproductor persistente.

## 🏗️ Arquitectura

```
lib/
├── main.dart                     # Providers + tema
├── theme/app_theme.dart          # Paleta, degradado y estilos neón/vidrio
├── models/lyric_line.dart        # Modelo de letras (LRC)
├── services/
│   ├── audio_controller.dart     # Núcleo: just_audio + cola + color dinámico
│   ├── library_service.dart      # Consulta de canciones (on_audio_query)
│   └── lyrics_service.dart       # Búsqueda y parseo de LRC (LRCLib)
├── screens/
│   ├── splash_screen.dart        # Bienvenida con logo neón
│   ├── library_screen.dart       # Biblioteca + mini-reproductor
│   └── now_playing_screen.dart   # Reproductor a pantalla completa
└── widgets/
    ├── glass_container.dart       # Efecto glassmorphism
    ├── neon_artwork.dart          # Carátula con halo neón
    ├── seek_bar.dart              # Barra de progreso
    ├── playback_controls.dart     # Botones de reproducción
    ├── mini_player.dart           # Barra compacta inferior
    └── lyrics_view.dart           # Letras sincronizadas
```

## 📦 Dependencias clave

| Paquete | Uso |
|---|---|
| `just_audio` | Motor de reproducción |
| `on_audio_query` | Biblioteca, carátulas y permiso de audio |
| `palette_generator` | Color neón a partir de la carátula |
| `http` | Letras desde LRCLib |
| `provider` | Estado |

## 🚀 Cómo ejecutar

```bash
flutter pub get
flutter run
```

Requiere un dispositivo/emulador Android con archivos de música. La app pide el
permiso `READ_MEDIA_AUDIO` (Android 13+) en el primer arranque.

## 📝 Notas

- Diseño oscuro por defecto, fiel al espíritu neón + glass del original.
- Para reproducción en segundo plano con controles en la pantalla de bloqueo se
  puede añadir `just_audio_background` / `audio_service` como mejora futura.
