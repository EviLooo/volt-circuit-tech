# SWE 483 – Vitrine Mobile Application: Student API Guide & Reference Manual

Welcome to the backend API documentation for **SWE 483 – Mobile Applications Development**!

This document provides the complete API specification required to build your mobile application. You do **not** need to develop any backend services; all authentication, catalog browsing, shopping cart, and order submission operations are provided by this API.

---

## 1. Quick Start & Connection Details

### Base URLs & Headers
Your mobile application connects to the shared Supabase project using standard HTTPS requests or the official Supabase SDK (Flutter, React Native, Swift, Kotlin).

* **API Base URL**: `https://YOUR_PROJECT.supabase.co`
* **Public Anon / Publishable Key**: `YOUR_SUPABASE_ANON_KEY`

### Required Headers for Every Request
| Header | Description | Required For |
| :--- | :--- | :--- |
| `apikey` | The public anonymous key provided by your instructor | **All Requests** |
| `Authorization` | `Bearer <USER_ACCESS_TOKEN>` obtained after Login | **All Authenticated Requests** |
| `Content-Type` | `application/json` | POST / PUT / PATCH requests |

---

## 2. Pre-Provisioned Student Groups & Test Accounts

You will be assigned one of the following 7 virtual vitrines. Each group operates inside its own isolated vitrine:

| Group Code | Virtual Store Name | Store Theme | Pre-configured Customer | Pre-configured Seller | Password |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`GRP01`** | **Artisan Roast & Bakery** | Coffee & Pastries | `student@example.com` | `student@example.com` | `YOUR_TEST_PASSWORD` |
| **`GRP02`** | **Volt Circuit Tech** | Tech & Mobile Gear | `student@example.com` | `student@example.com` | `YOUR_TEST_PASSWORD` |
| **`GRP03`** | **Loom & Linen Apparel** | Streetwear & Fashion | `student@example.com` | `student@example.com` | `YOUR_TEST_PASSWORD` |
| **`GRP04`** | **Campus Quill Books** | Textbooks & Stationery | `student@example.com` | `student@example.com` | `YOUR_TEST_PASSWORD` |
| **`GRP05`** | **Green Orchard Market** | Fresh Organics & Juices | `student@example.com` | `student@example.com` | `YOUR_TEST_PASSWORD` |
| **`GRP06`** | **Apex Sport & Fitness** | Training & Gym Gear | `student@example.com` | `student@example.com` | `YOUR_TEST_PASSWORD` |
| **`GRP07`** | **Aroma & Bloom Botanicals** | Plants & Workspaces | `student@example.com` | `student@example.com` | `YOUR_TEST_PASSWORD` |

---

## 3. End-to-End Workflow Overview

Your mobile app will typically follow this sequence:

```mermaid
graph TD
    A[1. Register / Login] --> B[2. Load Vitrine Information]
    B --> C[3. Load Categories & Products]
    C --> D[4. Search / Filter Products]
    D --> E[5. View Product & Manage Favorites]
    E --> F[6. Add Products to Cart]
    F --> G[7. Submit Order RPC]
    G --> H[8. View Order History & Status]
```

---

## 4. API Endpoints Specification (By Functional Requirement)

---

### FR1 — User Registration & Authentication

#### 1. Register New Customer
* **Logical Endpoint**: `POST /auth/register`
* **Actual Supabase URL**: `POST {{BASE_URL}}/auth/v1/signup`
* **Auth Requirement**: Public (Anon key only)
* **Request Body**:
```json
{
  "email": "student@example.com",
  "password": "Password123!",
  "data": {
    "full_name": "Khalid Al-Mansoor",
    "group_code": "GRP01",
    "phone": "+966500000000"
  }
}
```
* **Success Response (`200 OK`)**:
```json
{
  "access_token": "eyJhbGciOi...",
  "token_type": "bearer",
  "expires_in": 3600,
  "refresh_token": "...",
  "user": {
    "id": "e2f3d4c5-...",
    "email": "student@example.com",
    "user_metadata": {
      "full_name": "Khalid Al-Mansoor",
      "group_code": "GRP01"
    }
  }
}
```
* **Error Response (`400 Bad Request`)**:
```json
{
  "code": 400,
  "msg": "Password should be at least 6 characters"
}
```

#### 2. Customer Login
* **Logical Endpoint**: `POST /auth/login`
* **Actual Supabase URL**: `POST {{BASE_URL}}/auth/v1/token?grant_type=password`
* **Auth Requirement**: Public (Anon key only)
* **Request Body**:
```json
{
  "email": "student@example.com",
  "password": "YOUR_TEST_PASSWORD"
}
```
* **Success Response (`200 OK`)**:
```json
{
  "access_token": "eyJhbGciOi...",
  "token_type": "bearer",
  "expires_in": 3600,
  "refresh_token": "...",
  "user": {
    "id": "a0000001-0000-0000-0000-000000000001",
    "email": "student@example.com"
  }
}
```

#### 3. Retrieve Current User Profile
* **Logical Endpoint**: `GET /profile`
* **Actual Supabase URL**: `GET {{BASE_URL}}/rest/v1/profiles?id=eq.{user_id}&select=*`
* **Auth Requirement**: Bearer Token
* **Success Response (`200 OK`)**:
```json
[
  {
    "id": "a0000001-0000-0000-0000-000000000001",
    "full_name": "Sarah Al-Rashid (GRP01)",
    "email": "student@example.com",
    "phone": "+966501000001",
    "role": "Customer",
    "group_id": "11111111-1111-1111-1111-111111111111"
  }
]
```

#### 4. Update Profile
* **Logical Endpoint**: `PUT /profile`
* **Actual Supabase URL**: `PATCH {{BASE_URL}}/rest/v1/profiles?id=eq.{user_id}`
* **Auth Requirement**: Bearer Token
* **Request Body**:
```json
{
  "full_name": "Sarah A. Al-Rashid",
  "phone": "+966509998877"
}
```

---

### FR2 — Vitrine Access

#### 1. Retrieve My Group's Vitrine
* **Logical Endpoint**: `GET /vitrine`
* **Actual Supabase URL**: `GET {{BASE_URL}}/rest/v1/vitrines?select=*`
* **Auth Requirement**: Bearer Token
* **Description**: You do **not** specify a group ID. Row Level Security automatically detects your authenticated group and returns exactly 1 vitrine.
* **Success Response (`200 OK`)**:
```json
[
  {
    "id": "10000000-0000-0000-0000-000000000001",
    "group_id": "11111111-1111-1111-1111-111111111111",
    "name": "Artisan Roast & Bakery",
    "description": "Handcrafted specialty coffee and fresh French pastries baked daily.",
    "logo_url": "https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=400&q=80",
    "contact_phone": "+966 50 111 0001",
    "contact_email": "contact@artisanbakes.edu",
    "address": "KSU Campus, Building 31 Food Court, Riyadh",
    "is_active": true
  }
]
```

---

### FR3 — Category and Product Browsing

#### 1. Retrieve Categories
* **Logical Endpoint**: `GET /categories`
* **Actual Supabase URL**: `GET {{BASE_URL}}/rest/v1/categories?is_active=eq.true&order=name.asc`
* **Auth Requirement**: Bearer Token
* **Success Response (`200 OK`)**:
```json
[
  {
    "id": "c1111111-0001-0000-0000-000000000001",
    "group_id": "11111111-1111-1111-1111-111111111111",
    "name": "Hot Espresso & Brews",
    "description": "Single-origin espresso, pour-overs, and lattes",
    "is_active": true
  },
  {
    "id": "c1111111-0002-0000-0000-000000000002",
    "group_id": "11111111-1111-1111-1111-111111111111",
    "name": "Cold Coffee & Tonics",
    "description": "Cold brews, iced Spanish lattes, and cascara tonics",
    "is_active": true
  }
]
```

#### 2. Retrieve Products (with Category details)
* **Logical Endpoint**: `GET /products`
* **Actual Supabase URL**: `GET {{BASE_URL}}/rest/v1/products?select=*,category:categories(name)&order=created_at.desc`
* **Auth Requirement**: Bearer Token
* **Success Response (`200 OK`)**:
```json
[
  {
    "id": "9a12c8b7-...",
    "category_id": "c1111111-0001-0000-0000-000000000001",
    "name": "Ethiopian Yirgacheffe V60",
    "description": "Floral aroma with bright bergamot and peach tasting notes.",
    "image_url": "https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=600&q=80",
    "price": 22.00,
    "is_available": true,
    "category": {
      "name": "Hot Espresso & Brews"
    }
  }
]
```

---

### FR4 — Search and Filtering

Supabase PostgREST allows chaining filters directly in query parameters.

| Filter Goal | Query Parameter | Example URL |
| :--- | :--- | :--- |
| **Search by Keyword** | `name=ilike.*{keyword}*` | `/rest/v1/products?name=ilike.*latte*` |
| **Filter by Category** | `category_id=eq.{cat_id}` | `/rest/v1/products?category_id=eq.c1111...` |
| **Price Range** | `price=gte.{min}&price=lte.{max}` | `/rest/v1/products?price=gte.15&price=lte.30` |
| **Available Only** | `is_available=eq.true` | `/rest/v1/products?is_available=eq.true` |
| **Combined Search** | Combine with `&` | `/rest/v1/products?name=ilike.*cold*&price=lte.25&is_available=eq.true` |

---

### FR5 — Product Details & Favorites

#### 1. Retrieve Product Details
* **Logical Endpoint**: `GET /products/{id}`
* **Actual Supabase URL**: `GET {{BASE_URL}}/rest/v1/products?id=eq.{id}&select=*,category:categories(*)`

#### 2. Add to Favorites
* **Logical Endpoint**: `POST /favorites`
* **Actual Supabase URL**: `POST {{BASE_URL}}/rest/v1/favorites`
* **Request Body**:
```json
{
  "product_id": "9a12c8b7-..."
}
```
* **Success Response (`201 Created`)**:
```json
[
  {
    "id": "f83a219...",
    "customer_id": "a0000001-0000-0000-0000-000000000001",
    "product_id": "9a12c8b7-..."
  }
]
```

#### 3. View Customer's Favorites
* **Logical Endpoint**: `GET /favorites`
* **Actual Supabase URL**: `GET {{BASE_URL}}/rest/v1/favorites?select=id,product:products(*)`

#### 4. Remove from Favorites
* **Logical Endpoint**: `DELETE /favorites/{product_id}`
* **Actual Supabase URL**: `DELETE {{BASE_URL}}/rest/v1/favorites?product_id=eq.{product_id}`

---

### FR6 — Shopping Cart

#### 1. Get My Cart (Recommended RPC)
* **Logical Endpoint**: `GET /cart`
* **Actual Supabase URL**: `POST {{BASE_URL}}/rest/v1/rpc/get_or_create_cart`
* **Request Body**: `{}`
* **Success Response (`200 OK`)**:
```json
{
  "cart_id": "8482a123-...",
  "total_items": 3,
  "total_price": 58.50,
  "items": [
    {
      "item_id": "550e8400-...",
      "product_id": "9a12c8b7-...",
      "name": "Ethiopian Yirgacheffe V60",
      "image_url": "https://images.unsplash.com/...",
      "price": 22.00,
      "quantity": 2,
      "subtotal": 44.00,
      "is_available": true
    },
    {
      "item_id": "660e8400-...",
      "product_id": "b112c8b7-...",
      "name": "Almond Butter Croissant",
      "image_url": "https://images.unsplash.com/...",
      "price": 14.50,
      "quantity": 1,
      "subtotal": 14.50,
      "is_available": true
    }
  ]
}
```

#### 2. Add Product to Cart
* **Logical Endpoint**: `POST /cart/items`
* **Actual Supabase URL**: `POST {{BASE_URL}}/rest/v1/cart_items`
* **Request Body**:
```json
{
  "cart_id": "8482a123-...",
  "product_id": "9a12c8b7-...",
  "quantity": 1
}
```

#### 3. Update Item Quantity
* **Logical Endpoint**: `PUT /cart/items/{item_id}`
* **Actual Supabase URL**: `PATCH {{BASE_URL}}/rest/v1/cart_items?id=eq.{item_id}`
* **Request Body**:
```json
{
  "quantity": 3
}
```

#### 4. Remove Item from Cart
* **Logical Endpoint**: `DELETE /cart/items/{item_id}`
* **Actual Supabase URL**: `DELETE {{BASE_URL}}/rest/v1/cart_items?id=eq.{item_id}`

#### 5. Clear Entire Cart
* **Logical Endpoint**: `DELETE /cart`
* **Actual Supabase URL**: `DELETE {{BASE_URL}}/rest/v1/cart_items?cart_id=eq.{cart_id}`

---

### FR7 — Submit Order (Atomic Transaction)

* **Logical Endpoint**: `POST /orders/submit`
* **Actual Supabase URL**: `POST {{BASE_URL}}/rest/v1/rpc/submit_order`
* **Auth Requirement**: Bearer Token
* **Request Body**: `{}`
* **Description**: Executes an atomic transaction inside PostgreSQL: validates group, checks that cart is not empty, validates all items are available, snapshots names & prices, creates the order, and empties the cart.
* **Success Response (`200 OK`)**:
```json
{
  "order_id": "771e8400-e29b-41d4-a716-446655440000",
  "group_id": "11111111-1111-1111-1111-111111111111",
  "customer_id": "a0000001-0000-0000-0000-000000000001",
  "status": "Pending",
  "total_amount": 58.50,
  "created_at": "2026-10-10T12:00:00Z",
  "items": [
    {
      "order_item_id": "881e8400-...",
      "product_id": "9a12c8b7-...",
      "product_name": "Ethiopian Yirgacheffe V60",
      "unit_price": 22.00,
      "quantity": 2,
      "subtotal": 44.00
    },
    {
      "order_item_id": "882e8400-...",
      "product_id": "b112c8b7-...",
      "product_name": "Almond Butter Croissant",
      "unit_price": 14.50,
      "quantity": 1,
      "subtotal": 14.50
    }
  ]
}
```
* **Error Response (`400 Bad Request`)**:
```json
{
  "code": "P0001",
  "message": "CART_EMPTY: Cannot submit an order with an empty cart"
}
```

---

### FR8 & FR9 — Order History, Details & Status Tracking

#### 1. Retrieve My Orders History
* **Logical Endpoint**: `GET /orders`
* **Actual Supabase URL**: `GET {{BASE_URL}}/rest/v1/orders?order=created_at.desc&select=*,order_items(*)`
* **Auth Requirement**: Bearer Token

#### 2. Retrieve Single Order Details
* **Logical Endpoint**: `GET /orders/{id}`
* **Actual Supabase URL**: `GET {{BASE_URL}}/rest/v1/orders?id=eq.{id}&select=*,order_items(*)`

#### 3. Track Order Status
* **Logical Endpoint**: `GET /orders/{id}/status`
* **Actual Supabase URL**: `GET {{BASE_URL}}/rest/v1/orders?id=eq.{id}&select=id,status,updated_at`
* **Status Lifecycle Values**:
  1. `Pending` (Initial submitted status)
  2. `Accepted` (Acknowledged by seller)
  3. `Ready` (Ready for pickup / fulfillment)
  4. `Completed` (Fulfilled)

> **Important Security Rule**: Customers cannot update order statuses. Any attempt by a customer to modify order status is automatically rejected by Row Level Security.

---

## 5. Flutter / Dart Code Snippets

### Initializing Supabase in Flutter
```dart
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://<YOUR_PROJECT_ID>.supabase.co',
    anonKey: '<YOUR_ANON_KEY>',
  );
  runApp(const MyApp());
}

final supabase = Supabase.instance.client;
```

### 1. Register with Group Code
```dart
Future<void> registerCustomer(String email, String password, String name, String groupCode) async {
  final AuthResponse res = await supabase.auth.signUp(
    email: email,
    password: password,
    data: {
      'full_name': name,
      'group_code': groupCode,
    },
  );
}
```

### 2. Fetch My Group's Vitrine
```dart
Future<Map<String, dynamic>> fetchMyVitrine() async {
  final data = await supabase
      .from('vitrines')
      .select()
      .single();
  return data;
}
```

### 3. Fetch Products with Filtering
```dart
Future<List<Map<String, dynamic>>> fetchProducts({String? categoryId, String? search}) async {
  var query = supabase.from('products').select('*, category:categories(name)');

  if (categoryId != null) {
    query = query.eq('category_id', categoryId);
  }
  if (search != null && search.isNotEmpty) {
    query = query.ilike('name', '%$search%');
  }

  final data = await query.order('created_at', ascending: false);
  return List<Map<String, dynamic>>.from(data);
}
```

### 4. Submit Order
```dart
Future<Map<String, dynamic>> submitOrder() async {
  final response = await supabase.rpc('submit_order');
  return Map<String, dynamic>.from(response);
}
```

---

## 6. Error Handling Reference Table

| HTTP Code | Error Message / Pattern | Mobile UI Action |
| :--- | :--- | :--- |
| `400` | `CART_EMPTY` | Show alert: "Your cart is empty. Add items before placing an order." |
| `400` | `PRODUCT_UNAVAILABLE` | Show alert: "One or more items in your cart is out of stock." |
| `401` | `JWT expired` or invalid token | Redirect user to Login Screen. |
| `403` | RLS violation / permission denied | Show alert: "You do not have permission to perform this action." |
| `404` | Empty array `[]` returned | Display empty state illustration (e.g. "No products found"). |
