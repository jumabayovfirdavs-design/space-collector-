# Space Collector — Flutter Desktop Edition

2D arkada o'yini (Windows / macOS / Linux). Kema bilan moviy va oltin kristallarni
yig'ing, olovli meteoritlardan qoching.

## Ishga tushirish

Flutter SDK (3.19+) o'rnatilgan bo'lishi kerak va desktop qo'llab-quvvatlashi yoqilgan:

```bash
flutter config --enable-windows-desktop   # yoki --enable-macos-desktop / --enable-linux-desktop
cd space_collector
flutter create --platforms=windows,macos,linux .   # platforma papkalarini yaratadi (lib/ ga tegmaydi)
flutter pub get
flutter run -d windows     # yoki macos / linux
```

Linux'da avval: `sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev`

## Boshqaruv

| Tugma | Amal |
|---|---|
| A / D yoki ← / → | Kemani chapga / o'ngga |
| P yoki Esc | Pauza / davom etish |
| Enter | Start va Game Over ekranida o'yinni boshlash |
| ← / → (menyuda) | Qiyinlik darajasini almashtirish |

## Qoidalar

- Moviy kristal +10, oltin kristal +25 ball.
- Meteorit −1 jon (jami 3 jon, 0 bo'lsa Game Over). Teggandan keyin 1.2 s daxlsizlik.
- Har 150 ballda LEVEL +1, obyektlar tezligi (SPEED) +0.2x.
- HI-SCORE va tanlangan qiyinlik `shared_preferences` orqali saqlanadi.

## Arxitektura

```
lib/
├── main.dart                         # kirish nuqtasi, repository yaratish
├── app/app.dart                      # MaterialApp, Theme, controller yaratish
├── features/game/
│   ├── models/game_entity.dart       # FallingItem, Star, Particle, ItemType
│   ├── models/game_state.dart        # GameStatus, Difficulty, GameState
│   ├── logic/game_controller.dart    # delta-time loop, klaviatura, collision, ball
│   ├── storage/score_repository.dart # HI-SCORE saqlash
│   └── widgets/
│       ├── game_screen.dart          # Ticker + Focus + Stack
│       ├── game_canvas.dart          # CustomPainter (fon, kema, kristal, meteorit)
│       ├── hud_overlay.dart          # HUD, Menu, Pause, Game Over
│       └── neon_widgets.dart         # NeonPanel, NeonButton
└── shared/constants/game_constants.dart
```

Muhim qarorlar:

- **Mantiq va UI ajratilgan:** hamma hisob-kitob `GameController`da; vidjetlar faqat `state`ni chizadi.
- **Delta-time:** `position += velocity * dt`, `dt` 0.05 s bilan cheklangan.
- **Fokus:** `Focus(autofocus: true)` + sichqoncha bosilganda qayta fokus; oyna fokusni
  yo'qotsa tugmalar tozalanadi va o'yin avtomatik pauzaga tushadi.
- **Responsive:** 800x600 dunyo `FittedBox(BoxFit.contain)` bilan oynaga masshtablanadi.
- **Repaint:** `CustomPainter` faqat `frame` notifier orqali qayta chiziladi; HUD
  vidjetlari esa faqat ball/jon/holat o'zgarganda qayta quriladi.

## Keyingi qadamlar (ixtiyoriy)

- Ovoz effektlari: `audioplayers` paketi.
- Oyna sarlavhasi va minimal o'lchami: `window_manager` paketi.
- Sprite rasmlar yoki `Flame` bilan grafikani almashtirish.
