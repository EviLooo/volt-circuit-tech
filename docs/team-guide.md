# GRP02 team guide

The app includes the Dart starter implementations from the team guide. The four files supplied separately for Student 2 are included verbatim.

| Student | Area | Files under `lib/` |
| --- | --- | --- |
| 1 | App setup, shared models and widgets, registration, login and profile | `main.dart`, `app.dart`, `core/`, `models/`, `widgets/common.dart`, `providers/auth_provider.dart`, `screens/auth/` |
| 2 | Volt Circuit Tech storefront, categories, product grid and details | `screens/vitrines/vitrine_list_screen.dart`, `screens/vitrines/vitrine_detail_screen.dart`, `screens/vitrines/product_detail_screen.dart`, `widgets/product_card.dart` |
| 3 | Search, filters and favorites | `screens/search/`, `screens/favorites/`, `providers/favorites_provider.dart`, `widgets/favorite_button.dart` |
| 4 | Cart, request submission, confirmation, order history and tracking | `providers/cart_provider.dart`, `screens/cart/`, `screens/orders/` |

Each student can fork the repository, branch from `main`, and open a pull request for review. Students with write access can create branches directly in this repository. Coordinate changes to shared models and interfaces on the relevant pull request. Keep credentials and test accounts in the group's private materials.

## Demo checklist

1. Log in to the GRP02 customer account and open Volt Circuit Tech. Browse categories and show the store contact information.
2. Search and filter products, open a product, and toggle its favorite.
3. Add products to the cart, change the quantity, check the total, and submit a request.
4. Open the confirmation and track the request from Orders. Only the seller can advance the status. Coordinate with the instructor if the demo needs to show a status change.

Before the demo, check session persistence, validation, empty states, and the app's response to a lost connection.

## Student 4 acceptance check

1. Start the app using the README and sign in with the private GRP02 customer account. Open **Cart** and check the starting contents before making changes.
2. Open an in-stock product from **Vitrine**, add it twice, and open **Cart**. Check that both additions appear as one line with quantity two. Increase and decrease the quantity and verify that the badge, subtotal, and estimated total follow it.
3. Add a second item, then remove it. To check the empty-cart action, tap the empty-cart icon and confirm. The badge and submit button should disappear. Add an item again for the next step.
4. Tap **Submit request** and cancel once. The cart should still contain the same items. Confirm on the second attempt and check **Request sent!**, the request number, **Pending** status, and total.
5. Tap **Track this request** and compare its items and total with the cart you submitted. Go back to **Cart** and verify that it is empty. Open **Orders** and find the same request at the top without pulling to refresh.
6. For a status-change demo, have the instructor or authorized seller advance that test request. On the request details screen, tap **Refresh request** or wait for the next 15-second refresh. Check that the tracker moves to the new stage.
