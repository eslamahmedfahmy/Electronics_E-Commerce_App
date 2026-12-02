# Electronics E-Commerce App

A Flutter gadget store. Browse products, filter by brand, search, favorite items, build a cart, change quantities, review an order and place it. Everything is saved on the device, so the cart, favorites, address and order history are still there after a restart.

There is no backend. The product list is built-in sample data (5 gadgets, brand assignments are sample data too), and payment is simulated: no card is charged and no real card data is stored.

## Screenshots

Captured from the web build in headless Chrome at 390x800, using the real app and local data.

| Home | Brand filter | Product detail |
|---|---|---|
| ![Home](docs/screenshots/home.png) | ![Filter](docs/screenshots/home_filtered.png) | ![Detail](docs/screenshots/detail.png) |

| Cart | Order details | Profile after ordering |
|---|---|---|
| ![Cart](docs/screenshots/cart.png) | ![Order details](docs/screenshots/order_details.png) | ![Profile](docs/screenshots/profile.png) |

| My orders | Favorites | Categories | Search |
|---|---|---|---|
| ![Orders](docs/screenshots/orders.png) | ![Favorites](docs/screenshots/favorites.png) | ![Categories](docs/screenshots/categories.png) | ![Search](docs/screenshots/search.png) |

## Features

- **Home**: promo banner, brand chips that filter the product row, a price sort button, a cart button with an item count badge, and a recommended list. Every product opens its detail page.
- **Product detail**: add to cart (opens the cart) and a favorite heart.
- **Cart**: quantity plus and minus (minus at 1 removes the item), save for later and move back to cart, live sub-total, delivery and total. Delivery is $9.99, free from $200. An empty cart disables Place order.
- **Order details**: shows what you are buying, an editable delivery address, a simulated payment card choice and the final total. Place order saves the order and empties the cart.
- **My orders**: order history with items, totals, date and address.
- **Categories**: one card per brand, opens that brand's products.
- **Search**: filters by product name or brand as you type.
- **Favorites**: everything you hearted.
- **Profile**: delivery address (editable), cart summary, orders and favorites counts.

## Data and persistence

State lives in `lib/model/store.dart` and is saved with `shared_preferences` (cart, saved for later, favorites, orders, address). A corrupted save is ignored and the app starts fresh. Moving this to a server would only need a different `Store.load` and save.

## Tech

Flutter, `flutter_screenutil`, `flutter_svg`, `flutter_staggered_animations`, `shared_preferences`, Roboto fonts bundled as assets.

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

Tests cover the store (totals, delivery rule, save for later, orders, persistence across a restart, corrupted data) and the app flows (brand filter, detail to cart to order to history, address edit, search, categories, favorites, profile).

CI (`.github/workflows/flutter.yml`) runs analyze, tests, a web build and a debug APK build, and uploads the APK as the `electronics-debug-apk` artifact.

## License

MIT, see [LICENSE](LICENSE).
