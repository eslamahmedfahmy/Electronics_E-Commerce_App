# Electronics E-Commerce App

A Flutter UI for a gadget store: animated home screen, product details, cart and order details. Prices, ratings and cart contents are static sample data, and nothing talks to a backend. Place order and the cart quantity buttons are not wired to real logic yet.

## Screenshots

Captured from the web build at a phone-sized viewport.

| Home | Product detail | Cart | Order details |
|---|---|---|---|
| ![Home](docs/screenshots/home.png) | ![Detail](docs/screenshots/detail.png) | ![Cart](docs/screenshots/cart.png) | ![Order details](docs/screenshots/order_details.png) |

## Features

- Home screen with promo banner, brand chips and animated product cards
- Product detail page with description, reviews and perks
- Cart screen and order details screen with delivery address and payment cards
- Bottom navigation with five tabs (all tabs currently show the home screen)
- Responsive sizing with `flutter_screenutil`, SVG banner with `flutter_svg`

## Tech

Flutter, `flutter_screenutil`, `flutter_svg`, `flutter_staggered_animations`, Roboto fonts bundled as assets.

## Run

```bash
flutter pub get
flutter run
```

## Test and build

```bash
flutter analyze
flutter test
flutter build apk --debug
```

CI (`.github/workflows/flutter.yml`) runs analyze, tests, a web build and a debug APK build, and uploads the APK as the `electronics-debug-apk` artifact.

## License

MIT, see [LICENSE](LICENSE).
