# NX Shop — Flutter E-Commerce App
### Complete Documentation

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Folder Structure](#2-folder-structure)
3. [Architecture](#3-architecture)
4. [Firebase Setup](#4-firebase-setup)
5. [Models](#5-models)
6. [Services](#6-services)
7. [Providers (Riverpod)](#7-providers-riverpod)
8. [Screens & Features](#8-screens--features)
9. [Firestore Database Schema](#9-firestore-database-schema)
10. [Security Rules](#10-security-rules)
11. [Running the App](#11-running-the-app)
12. [Key Features Reference](#12-key-features-reference)

---

## 1. Project Overview

**NX Shop** is a complete, production-ready Flutter e-commerce application using:

| Technology | Purpose |
|---|---|
| **Flutter** | Cross-platform UI framework |
| **Firebase Auth** | Role-based authentication (Admin / User) |
| **Cloud Firestore** | Real-time NoSQL database |
| **Firebase Storage** | Product image uploads |
| **Riverpod 2.x** | Reactive state management |
| **cached_network_image** | Efficient image loading |
| **image_picker** | Admin product image selection |

### App Flow Summary
```
App Launch
  └── SplashScreen
        ├── No user → LoginScreen ↔ SignupScreen
        │                    (role: admin or user)
        ├── Admin → AdminHomeScreen
        │     ├── Upload/Edit/Delete Products
        │     └── View & Update All Orders
        └── User → UserHomeScreen
              ├── Home Tab (Browse, Filter by Category)
              ├── Favorites Tab
              └── Profile Tab
                    ├── My Orders
                    ├── Payment Methods
                    └── Log Out
```

---

## 2. Folder Structure

```
flutter_ecommerce/
├── pubspec.yaml                    # Dependencies
├── firestore.rules                 # Firestore security rules
├── storage.rules                   # Firebase Storage rules
├── assets/
│   └── images/
│       ├── login_illustration.png  # Optional: place your own assets
│       └── signup_illustration.png
└── lib/
    ├── main.dart                   # App entry point
    ├── firebase_options.dart       # Firebase config (replace values!)
    ├── theme/
    │   └── app_theme.dart          # Colors, typography, button styles
    ├── models/
    │   ├── user_model.dart         # UserModel (uid, name, email, role)
    │   ├── product_model.dart      # ProductModel
    │   ├── order_model.dart        # OrderModel
    │   └── cart_item_model.dart    # CartItemModel + PaymentMethodModel
    ├── services/
    │   ├── auth_service.dart       # Firebase Auth operations
    │   ├── product_service.dart    # Products, Favorites, Cart (Firestore)
    │   ├── order_service.dart      # Orders CRUD (Firestore)
    │   └── payment_service.dart    # Payment methods & processing
    ├── providers/
    │   └── app_providers.dart      # All Riverpod providers
    └── screens/
        ├── auth/
        │   ├── splash_screen.dart  # Auth gate + loading
        │   ├── login_screen.dart   # Email/password login
        │   └── signup_screen.dart  # Signup with role selection
        ├── admin/
        │   ├── admin_home_screen.dart      # Dashboard with stats
        │   ├── admin_products_screen.dart  # Product list + filter
        │   ├── admin_orders_screen.dart    # All orders + status update
        │   └── upload_product_screen.dart  # Add/edit product form
        └── user/
            ├── user_home_screen.dart       # Bottom nav wrapper
            ├── home_tab.dart               # Banner, categories, product grid
            ├── product_detail_screen.dart  # Detail + color/size + buy
            ├── cart_screen.dart            # Cart with quantity controls
            ├── favorites_screen.dart       # Saved favorites
            ├── profile_screen.dart         # User profile menu
            ├── orders_screen.dart          # User's order history
            └── payment_methods_screen.dart # Add/manage payment cards
```

---

## 3. Architecture

The app follows a **Service → Provider → Screen** architecture:

```
Screen (ConsumerWidget)
    │ watches/reads
    ▼
Riverpod Provider (StreamProvider / StateProvider)
    │ calls
    ▼
Service (AuthService / ProductService / ...)
    │ communicates with
    ▼
Firebase (Auth / Firestore / Storage)
```

**Data Flow Example (Buy Now):**
```
ProductDetailScreen
  → reads paymentMethodsStreamProvider (Riverpod)
    → PaymentService.getPaymentMethodsStream(userId)
      → Firestore: paymentMethods collection
  → calls PaymentService.processPayment(...)
  → calls OrderService.placeOrder(...)
  → Firestore writes: orders collection
```

---

## 4. Firebase Setup

### Step 1 — Create Firebase Project
1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Create a new project (e.g. `nx-shop`)
3. Enable **Google Analytics** (optional)

### Step 2 — Enable Firebase Services
In your Firebase project, enable:
- **Authentication** → Sign-in method → Email/Password → Enable
- **Firestore Database** → Create database → Start in **test mode** (update rules later)
- **Storage** → Get started → Start in test mode

### Step 3 — Register Your App
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure your Flutter project
flutterfire configure
```
This auto-generates `lib/firebase_options.dart` with real values. Replace the placeholder file provided in this project.

### Step 4 — Add google-services.json (Android)
Download from Firebase Console → Project Settings → Android app → `google-services.json`
Place it in `android/app/google-services.json`

### Step 5 — Add GoogleService-Info.plist (iOS)
Download from Firebase Console → Project Settings → iOS app → `GoogleService-Info.plist`
Place it in `ios/Runner/GoogleService-Info.plist`

### Step 6 — Deploy Security Rules
```bash
# Install Firebase CLI
npm install -g firebase-tools
firebase login

# Initialize
firebase init firestore
firebase init storage

# Deploy rules
firebase deploy --only firestore:rules
firebase deploy --only storage
```

---

## 5. Models

### UserModel (`lib/models/user_model.dart`)

| Field | Type | Description |
|---|---|---|
| `uid` | String | Firebase Auth UID |
| `name` | String | Display name |
| `email` | String | Email address |
| `role` | String | `"admin"` or `"user"` |
| `photoUrl` | String? | Optional profile image URL |

**Key getter:** `bool get isAdmin => role == 'admin'`

---

### ProductModel (`lib/models/product_model.dart`)

| Field | Type | Description |
|---|---|---|
| `id` | String | Firestore document ID |
| `name` | String | Product name |
| `description` | String | Full description |
| `price` | double | Sale price |
| `originalPrice` | double | Original (crossed-out) price |
| `category` | String | Women / Men / Teens / Kids / Baby |
| `brand` | String | Brand name |
| `imageUrls` | List<String> | Firebase Storage URLs |
| `colors` | List<String> | Available colors (e.g. `["red","blue"]`) |
| `sizes` | List<String> | Available sizes (e.g. `["S","M","L"]`) |
| `rating` | double | 0.0 – 5.0 |
| `reviewCount` | int | Number of reviews |
| `vendorId` | String | Admin UID who uploaded |
| `createdAt` | DateTime | Upload timestamp |

---

### OrderModel (`lib/models/order_model.dart`)

| Field | Type | Description |
|---|---|---|
| `id` | String | Firestore document ID |
| `userId` | String | Buyer's UID |
| `userName` | String | Buyer's name |
| `productId` | String | Product reference |
| `productName` | String | Snapshot of product name |
| `productImage` | String | Snapshot of product image |
| `totalPrice` | double | Final amount paid |
| `quantity` | int | Items ordered |
| `selectedColor` | String | Chosen color |
| `selectedSize` | String | Chosen size |
| `deliveryAddress` | String | Shipping address |
| `paymentMethod` | String | Payment method ID |
| `status` | String | pending / processing / shipped / delivered / cancelled |
| `createdAt` | DateTime | Order timestamp |

---

### PaymentMethodModel (`lib/models/cart_item_model.dart`)

| Field | Type | Description |
|---|---|---|
| `id` | String | Firestore document ID |
| `userId` | String | Owner's UID |
| `type` | String | `mastercard` / `visa` / `paypal` |
| `cardHolderName` | String | Name on card |
| `cardNumber` | String | Card number (stored as plain text — encrypt in production!) |
| `balance` | double | Available balance |

---

## 6. Services

### AuthService
```dart
// Sign up with role
await authService.signUp(name, email, password, role);

// Login
await authService.login(email, password);

// Get user data from Firestore
await authService.getUserData(uid);

// Sign out
await authService.signOut();
```

### ProductService
```dart
// Real-time product stream (optional category filter)
productService.getProductsStream(category: 'Women');

// Upload product image to Firebase Storage
final url = await productService.uploadProductImage(file);

// CRUD
await productService.addProduct(product);
await productService.updateProduct(id, data);
await productService.deleteProduct(id);

// Favorites
await productService.toggleFavorite(userId, productId);
productService.getFavoritesStream(userId);

// Cart
await productService.addToCart(userId, itemMap);
await productService.removeFromCart(cartItemId);
await productService.updateCartQuantity(cartItemId, newQty);
```

### OrderService
```dart
// Place new order
await orderService.placeOrder(order);

// Real-time streams
orderService.getUserOrdersStream(userId);
orderService.getAllOrdersStream(); // Admin only

// Update status (admin)
await orderService.updateOrderStatus(orderId, 'shipped');
```

### PaymentService
```dart
// Add payment method
await paymentService.addPaymentMethod(method);

// Process payment (deducts from balance)
final success = await paymentService.processPayment(
  paymentMethodId: id,
  amount: 191.99,
);

// Load funds
await paymentService.addFunds(paymentMethodId, amount);
```

---

## 7. Providers (Riverpod)

All providers are in `lib/providers/app_providers.dart`.

| Provider | Type | Description |
|---|---|---|
| `authServiceProvider` | `Provider<AuthService>` | Auth service singleton |
| `productServiceProvider` | `Provider<ProductService>` | Product service singleton |
| `orderServiceProvider` | `Provider<OrderService>` | Order service singleton |
| `paymentServiceProvider` | `Provider<PaymentService>` | Payment service singleton |
| `currentUserProvider` | `StateProvider<UserModel?>` | Logged-in user state |
| `selectedCategoryProvider` | `StateProvider<String>` | Active category filter |
| `productsStreamProvider` | `StreamProvider<List<ProductModel>>` | All products (filtered) |
| `favoritesStreamProvider` | `StreamProvider<List<ProductModel>>` | User favorites |
| `cartStreamProvider` | `StreamProvider<List<Map>>` | User cart |
| `cartCountProvider` | `Provider<int>` | Cart item count badge |
| `userOrdersStreamProvider` | `StreamProvider<List<OrderModel>>` | User's orders |
| `allOrdersStreamProvider` | `StreamProvider<List<OrderModel>>` | All orders (admin) |
| `paymentMethodsStreamProvider` | `StreamProvider<List<PaymentMethodModel>>` | User payment methods |
| `searchQueryProvider` | `StateProvider<String>` | Search string |
| `searchResultsProvider` | `FutureProvider<List<ProductModel>>` | Search results |

**Usage in widgets:**
```dart
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final products = ref.watch(productsStreamProvider);

    // Read (no rebuild)
    ref.read(productServiceProvider).deleteProduct(id);

    // Modify state
    ref.read(selectedCategoryProvider.notifier).state = 'Women';
  }
}
```

---

## 8. Screens & Features

### Auth Screens

#### SplashScreen
- Shows app logo and loading indicator
- Checks Firebase Auth state on startup
- Routes to LoginScreen, AdminHomeScreen, or UserHomeScreen

#### SignupScreen
- Fields: Name, Email, Password, Role (User/Admin)
- Role selector dropdown (User or Admin)
- On success → navigates to correct home screen

#### LoginScreen
- Fields: Email, Password
- Navigates to admin or user home based on role

---

### User Screens

#### HomeTab
- **Banner** — Promotional banner with "New Collections 20% OFF"
- **Categories** — Horizontal scrollable circular icons (Women, Men, Teens, Kids, Baby)
  - Tapping a category filters the product grid
  - Tapping again or "See All" clears the filter
- **Curated For You** — 2-column product grid
  - Each card shows: image, brand, rating, name, price (with strikethrough if discounted)
  - Heart icon toggles favorite status
  - Cart icon in app bar shows count badge

#### ProductDetailScreen
- **Image gallery** — PageView with dot indicators
- **Info section** — Brand, rating, name, price, description
- **Color selector** — Circular color swatches
- **Size selector** — Pill buttons (X, S, M, L, XL, XX, etc.)
- **ADD TO CART** — Saves item to Firestore cart
- **BUY NOW** — Opens confirm dialog with:
  - Order summary (product, qty, color, size, total)
  - Payment method selector (radio buttons)
  - Delivery address input
  - On confirm: deducts balance and creates order

#### CartScreen
- Lists all cart items with image, name, color, size, price
- Quantity +/− buttons
- Delete button per item
- Total price footer

#### FavoritesScreen
- Lists favorited products
- Swipe or tap delete icon to remove

#### ProfileScreen
- Avatar + name + email
- Menu items: Order, Payment Method, About Us, Log Out

#### OrdersScreen
- Lists user's orders with:
  - Product name, color, size, address, price, date
  - Status badge (PENDING, SHIPPED, DELIVERED, etc.)

#### PaymentMethodsScreen
- Lists all payment cards/accounts
- Shows balance and "Add Fund" button per method
- FAB (+) to add new payment method:
  - Select type (Mastercard, Visa, PayPal)
  - Card holder name, card number, initial balance

---

### Admin Screens

#### AdminHomeScreen (Dashboard)
- Welcome banner with admin name
- Stats cards: Total Products, Total Orders, Pending Orders, Revenue
- Quick action cards: Upload Product, View Products, View All Orders
- Recent orders preview list

#### AdminProductsScreen
- Filter chips by category
- Product list with image, name, category, rating, price
- Edit (pencil) → UploadProductScreen with pre-filled data
- Delete (trash) → confirmation dialog

#### UploadProductScreen
- Image picker (multiple images from gallery)
- Form fields: Name, Brand, Description, Price, Original Price, Rating, Review Count
- Category dropdown
- Color multi-select chips
- Size multi-select chips
- Works for both **add** (new product) and **edit** (existing product)

#### AdminOrdersScreen
- All orders from all users
- Status dropdown per order: pending → processing → shipped → delivered → cancelled
- Real-time updates via Firestore stream

---

## 9. Firestore Database Schema

### `users` collection
```
users/
  {uid}/
    uid: string
    name: string
    email: string
    role: "admin" | "user"
    photoUrl: string (optional)
```

### `products` collection
```
products/
  {productId}/
    name: string
    description: string
    price: number
    originalPrice: number
    category: string          // "Women" | "Men" | "Teens" | "Kids" | "Baby"
    brand: string
    imageUrls: string[]       // Firebase Storage download URLs
    colors: string[]          // ["red", "blue", "green", ...]
    sizes: string[]           // ["S", "M", "L", "XL", ...]
    rating: number            // 0.0 – 5.0
    reviewCount: number
    vendorId: string          // admin UID
    createdAt: number         // millisecondsSinceEpoch
```

### `orders` collection
```
orders/
  {orderId}/
    userId: string
    userName: string
    productId: string
    productName: string
    productImage: string
    totalPrice: number
    quantity: number
    selectedColor: string
    selectedSize: string
    deliveryAddress: string
    paymentMethod: string     // paymentMethod document ID
    status: string            // "pending" | "processing" | "shipped" | "delivered" | "cancelled"
    createdAt: number
```

### `cart` collection
```
cart/
  {cartId}/
    userId: string
    productId: string
    productName: string
    productImage: string
    price: number
    quantity: number
    selectedColor: string
    selectedSize: string
    category: string
```

### `favorites` collection
```
favorites/
  {favId}/
    userId: string
    productId: string
    createdAt: number
```

### `paymentMethods` collection
```
paymentMethods/
  {methodId}/
    userId: string
    type: "mastercard" | "visa" | "paypal"
    cardHolderName: string
    cardNumber: string
    balance: number
```

---

## 10. Security Rules

### Firestore Rules Summary (`firestore.rules`)

| Collection | Read | Write |
|---|---|---|
| `users` | Owner or Admin | Owner (create), Admin (delete) |
| `products` | Any signed-in user | Admin only |
| `orders` | Owner or Admin | Any signed-in (create), Admin (update/delete) |
| `cart` | Owner only | Owner only |
| `favorites` | Owner only | Owner only |
| `paymentMethods` | Owner only | Owner only |

---

## 11. Running the App

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Dart SDK ≥ 3.0.0
- An active Firebase project (see Section 4)

### Installation Steps

```bash
# 1. Clone / navigate to the project
cd flutter_ecommerce

# 2. Install dependencies
flutter pub get

# 3. Configure Firebase (generates firebase_options.dart)
flutterfire configure

# 4. Create assets directory
mkdir -p assets/images

# 5. Run the app
flutter run
```

### Platform-Specific Notes

**Android** — Add to `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        minSdkVersion 21  // Required for Firebase
    }
}
```

**iOS** — In `ios/Podfile`, ensure:
```ruby
platform :ios, '12.0'
```

**iOS Info.plist** — Add camera/gallery permissions for image picker:
```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>We need access to your photo library to select product images.</string>
<key>NSCameraUsageDescription</key>
<string>We need camera access to take product photos.</string>
```

---

## 12. Key Features Reference

### Role-Based Auth Flow
```
SignupScreen → selects role (User/Admin)
    → Firebase Auth createUser
    → Firestore users/{uid} saved with role
    → SplashScreen reads role on next launch
    → Routes to AdminHomeScreen or UserHomeScreen
```

### Product Image Upload
```
Admin taps "Add Image" in UploadProductScreen
    → image_picker opens gallery
    → File selected → stored in _newImages list
    → On submit: ProductService.uploadProductImage(file)
      → Firebase Storage: products/{uuid}
      → Returns download URL
    → URL saved in product.imageUrls[]
```

### Buy Now + Payment Flow
```
User taps BUY NOW
    → ConfirmOrder dialog opens
    → Shows: product summary, payment methods, address field
    → User selects payment method
    → User enters address
    → Taps Confirm:
      1. PaymentService.processPayment(methodId, amount)
         → Checks balance ≥ amount
         → Deducts balance in Firestore
      2. OrderService.placeOrder(order)
         → Creates order document in Firestore
      3. Success snackbar shown
```

### Real-Time Updates
All lists use `StreamProvider` which wraps Firestore `.snapshots()`:
- Product grid updates instantly when admin adds/deletes
- Order status updates reflect immediately for both admin and user
- Cart count badge updates in real time
- Payment balance updates after each purchase

---

## Production Checklist

Before going live, make sure to:

- [ ] Replace placeholder `firebase_options.dart` with real `flutterfire configure` output
- [ ] Update Firestore rules from test mode to the rules in `firestore.rules`
- [ ] Encrypt card numbers before storing (or use Stripe/PayStack instead)
- [ ] Add input validation and error boundaries throughout
- [ ] Enable Firebase App Check for security
- [ ] Set up Firebase Crashlytics for error monitoring
- [ ] Configure proper CORS for Firebase Storage if using web
- [ ] Test on both Android and iOS physical devices
- [ ] Add loading states and empty state illustrations

---

*Built with Flutter, Firebase, and Riverpod. Designed to match the NX Shop e-commerce UI.*
