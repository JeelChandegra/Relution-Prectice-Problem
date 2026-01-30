# Smart Inventory Reorder System - API Documentation

Base URL: `http://localhost:3000`

## Table of Contents
1. [Get API Info](#1-get-api-info)
2. [List All Products](#2-list-all-products)
3. [Get Product by ID](#3-get-product-by-id)
4. [Create New Product](#4-create-new-product)
5. [Record Stock Movement](#5-record-stock-movement)
6. [Get Reorder Analysis](#6-get-reorder-analysis)

---

## 1. Get API Info

Get information about available API endpoints.

**Endpoint:** `GET /`

**Request:**
```bash
curl http://localhost:3000/
```

**Response:**
```json
{
  "message": "Smart Inventory Reorder System API",
  "endpoints": {
    "GET /products": "List all products",
    "GET /products/:id": "Get product by ID",
    "POST /products": "Create new product",
    "POST /products/:id/stock": "Record stock movement (IN/OUT)",
    "GET /reorder-analysis": "Get products that need reordering"
  }
}
```

---

## 2. List All Products

Get a list of all products in the inventory.

**Endpoint:** `GET /products`

**Request:**
```bash
curl http://localhost:3000/products
```

**Response:**
```json
{
  "count": 2,
  "products": [
    {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "name": "Laptop Charger",
      "sku": "LAPTOP-CHG-001",
      "currentStock": 50,
      "minStock": 10,
      "leadTimeDays": 7,
      "createdAt": "2026-01-30T10:00:00.000Z",
      "updatedAt": "2026-01-30T10:00:00.000Z"
    },
    {
      "id": "550e8400-e29b-41d4-a716-446655440001",
      "name": "USB Cable",
      "sku": "USB-CABLE-002",
      "currentStock": 100,
      "minStock": 20,
      "leadTimeDays": 5,
      "createdAt": "2026-01-30T11:00:00.000Z",
      "updatedAt": "2026-01-30T11:00:00.000Z"
    }
  ]
}
```

---

## 3. Get Product by ID

Get detailed information about a specific product including its stock history.

**Endpoint:** `GET /products/:id`

**Parameters:**
- `id` (path parameter) - Product UUID

**Request:**
```bash
curl http://localhost:3000/products/550e8400-e29b-41d4-a716-446655440000
```

**Response:**
```json
{
  "product": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "name": "Laptop Charger",
    "sku": "LAPTOP-CHG-001",
    "currentStock": 50,
    "minStock": 10,
    "leadTimeDays": 7,
    "createdAt": "2026-01-30T10:00:00.000Z",
    "updatedAt": "2026-01-30T10:00:00.000Z",
    "history": [
      {
        "id": "660e8400-e29b-41d4-a716-446655440000",
        "productId": "550e8400-e29b-41d4-a716-446655440000",
        "type": "OUT",
        "quantity": 5,
        "createdAt": "2026-01-30T12:00:00.000Z"
      },
      {
        "id": "660e8400-e29b-41d4-a716-446655440001",
        "productId": "550e8400-e29b-41d4-a716-446655440000",
        "type": "IN",
        "quantity": 50,
        "createdAt": "2026-01-30T10:30:00.000Z"
      }
    ]
  }
}
```

**Error Response (Product Not Found):**
```json
{
  "error": "Product not found"
}
```
Status Code: `404`

---

## 4. Create New Product

Add a new product to the inventory system.

**Endpoint:** `POST /products`

**Request Headers:**
```
Content-Type: application/json
```

**Request Body:**
```json
{
  "name": "Laptop Charger",
  "sku": "LAPTOP-CHG-001",
  "currentStock": 50,
  "minStock": 10,
  "leadTimeDays": 7
}
```

**Field Descriptions:**
- `name` (required) - Product name
- `sku` (required) - Stock Keeping Unit (must be unique)
- `currentStock` (required) - Current quantity in stock
- `minStock` (required) - Minimum safe stock level
- `leadTimeDays` (required) - Supplier delivery time in days

**Request (curl):**
```bash
curl -X POST http://localhost:3000/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Laptop Charger",
    "sku": "LAPTOP-CHG-001",
    "currentStock": 50,
    "minStock": 10,
    "leadTimeDays": 7
  }'
```

**Request (PowerShell):**
```powershell
$body = @{
    name = "Laptop Charger"
    sku = "LAPTOP-CHG-001"
    currentStock = 50
    minStock = 10
    leadTimeDays = 7
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/products" -Method POST -Body $body -ContentType "application/json"
```

**Success Response:**
```json
{
  "message": "Product created successfully",
  "product": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "name": "Laptop Charger",
    "sku": "LAPTOP-CHG-001",
    "currentStock": 50,
    "minStock": 10,
    "leadTimeDays": 7,
    "createdAt": "2026-01-30T10:00:00.000Z",
    "updatedAt": "2026-01-30T10:00:00.000Z"
  }
}
```
Status Code: `201`

**Error Responses:**

Missing Required Fields:
```json
{
  "error": "name and sku are required"
}
```
Status Code: `400`

Duplicate SKU:
```json
{
  "error": "SKU already exists"
}
```
Status Code: `409`

---

## 5. Record Stock Movement

Record incoming or outgoing stock movements. This automatically updates the product stock and creates a history record.

**Endpoint:** `POST /products/:id/stock`

**Parameters:**
- `id` (path parameter) - Product UUID

**Request Headers:**
```
Content-Type: application/json
```

**Request Body:**
```json
{
  "type": "OUT",
  "quantity": 10
}
```

**Field Descriptions:**
- `type` (required) - Movement type: `"IN"` (stock added) or `"OUT"` (stock removed)
- `quantity` (required) - Number of units (must be positive)

**Request - Stock IN (curl):**
```bash
curl -X POST http://localhost:3000/products/550e8400-e29b-41d4-a716-446655440000/stock \
  -H "Content-Type: application/json" \
  -d '{
    "type": "IN",
    "quantity": 100
  }'
```

**Request - Stock OUT (curl):**
```bash
curl -X POST http://localhost:3000/products/550e8400-e29b-41d4-a716-446655440000/stock \
  -H "Content-Type: application/json" \
  -d '{
    "type": "OUT",
    "quantity": 15
  }'
```

**Request (PowerShell):**
```powershell
$body = @{
    type = "OUT"
    quantity = 15
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/products/550e8400-e29b-41d4-a716-446655440000/stock" -Method POST -Body $body -ContentType "application/json"
```

**Success Response:**
```json
{
  "message": "Stock OUT recorded successfully",
  "product": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "name": "Laptop Charger",
    "sku": "LAPTOP-CHG-001",
    "currentStock": 35,
    "minStock": 10,
    "leadTimeDays": 7,
    "createdAt": "2026-01-30T10:00:00.000Z",
    "updatedAt": "2026-01-30T12:00:00.000Z"
  },
  "history": {
    "id": "660e8400-e29b-41d4-a716-446655440000",
    "productId": "550e8400-e29b-41d4-a716-446655440000",
    "type": "OUT",
    "quantity": 15,
    "createdAt": "2026-01-30T12:00:00.000Z"
  }
}
```
Status Code: `200`

**Error Responses:**

Missing Required Fields:
```json
{
  "error": "type and quantity are required"
}
```
Status Code: `400`

Invalid Type:
```json
{
  "error": "type must be either IN or OUT"
}
```
Status Code: `400`

Invalid Quantity:
```json
{
  "error": "quantity must be positive"
}
```
Status Code: `400`

Insufficient Stock:
```json
{
  "error": "Insufficient stock for OUT operation"
}
```
Status Code: `400`

Product Not Found:
```json
{
  "error": "Product not found"
}
```
Status Code: `404`

---

## 6. Get Reorder Analysis

Analyze all products and identify which ones need reordering based on demand forecasting and lead time.

**Endpoint:** `GET /reorder-analysis`

**Formula Used:**
```
needsReorder = (current_stock - (average_daily_usage × lead_time)) <= minimum_stock
```

**Request:**
```bash
curl http://localhost:3000/reorder-analysis
```

**Response:**
```json
{
  "timestamp": "2026-01-30T12:30:00.000Z",
  "totalProducts": 5,
  "productsNeedingReorder": 2,
  "reorderList": [
    {
      "product": {
        "id": "550e8400-e29b-41d4-a716-446655440000",
        "name": "Laptop Charger",
        "sku": "LAPTOP-CHG-001",
        "currentStock": 25,
        "minStock": 10,
        "leadTimeDays": 7
      },
      "analysis": {
        "averageDailyUsage": 3.5,
        "forecastedDemand": 24.5,
        "projectedStock": 0.5,
        "needsReorder": true,
        "daysUntilStockout": 7.14
      }
    },
    {
      "product": {
        "id": "550e8400-e29b-41d4-a716-446655440001",
        "name": "USB Cable",
        "sku": "USB-CABLE-002",
        "currentStock": 30,
        "minStock": 20,
        "leadTimeDays": 5
      },
      "analysis": {
        "averageDailyUsage": 5.2,
        "forecastedDemand": 26,
        "projectedStock": 4,
        "needsReorder": true,
        "daysUntilStockout": 5.77
      }
    }
  ],
  "message": "2 product(s) need reordering"
}
```

**Field Descriptions:**
- `averageDailyUsage` - Average units consumed per day (calculated from history)
- `forecastedDemand` - Expected consumption during lead time period
- `projectedStock` - Expected stock after lead time (current - forecasted)
- `needsReorder` - Whether reorder is recommended
- `daysUntilStockout` - Estimated days until stock runs out

**Response (No Products Need Reordering):**
```json
{
  "timestamp": "2026-01-30T12:30:00.000Z",
  "totalProducts": 5,
  "productsNeedingReorder": 0,
  "reorderList": [],
  "message": "All products are sufficiently stocked"
}
```

---

## Complete Usage Workflow

### Step 1: Create Products
```bash
# Create Product 1
curl -X POST http://localhost:3000/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Laptop Charger",
    "sku": "LAPTOP-CHG-001",
    "currentStock": 100,
    "minStock": 20,
    "leadTimeDays": 7
  }'

# Create Product 2
curl -X POST http://localhost:3000/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "USB Cable",
    "sku": "USB-CABLE-002",
    "currentStock": 150,
    "minStock": 30,
    "leadTimeDays": 5
  }'
```

### Step 2: Record Stock Movements (Build History)
```bash
# Record sales/usage over time
curl -X POST http://localhost:3000/products/{PRODUCT_ID}/stock \
  -H "Content-Type: application/json" \
  -d '{"type": "OUT", "quantity": 10}'

# Wait a day or change date...
curl -X POST http://localhost:3000/products/{PRODUCT_ID}/stock \
  -H "Content-Type: application/json" \
  -d '{"type": "OUT", "quantity": 8}'

# Record incoming stock
curl -X POST http://localhost:3000/products/{PRODUCT_ID}/stock \
  -H "Content-Type: application/json" \
  -d '{"type": "IN", "quantity": 50}'
```

### Step 3: View All Products
```bash
curl http://localhost:3000/products
```

### Step 4: View Specific Product with History
```bash
curl http://localhost:3000/products/{PRODUCT_ID}
```

### Step 5: Run Reorder Analysis
```bash
curl http://localhost:3000/reorder-analysis
```

---

## Testing with PowerShell

```powershell
# 1. Create a product
$product = @{
    name = "Laptop Charger"
    sku = "LAPTOP-CHG-001"
    currentStock = 100
    minStock = 20
    leadTimeDays = 7
} | ConvertTo-Json

$result = Invoke-RestMethod -Uri "http://localhost:3000/products" -Method POST -Body $product -ContentType "application/json"
$productId = $result.product.id

# 2. Record stock OUT
$stockOut = @{
    type = "OUT"
    quantity = 15
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:3000/products/$productId/stock" -Method POST -Body $stockOut -ContentType "application/json"

# 3. Get all products
Invoke-RestMethod -Uri "http://localhost:3000/products" -Method GET

# 4. Run reorder analysis
Invoke-RestMethod -Uri "http://localhost:3000/reorder-analysis" -Method GET
```

---

## Error Handling

All endpoints return appropriate HTTP status codes:

- `200` - Success (GET, general POST)
- `201` - Created (POST /products)
- `400` - Bad Request (validation errors)
- `404` - Not Found (product doesn't exist)
- `409` - Conflict (duplicate SKU)
- `500` - Internal Server Error

Error responses follow this format:
```json
{
  "error": "Error message description"
}
```

---

## Notes

1. **Product IDs** are UUIDs generated automatically
2. **Stock movements** are tracked in `ProductHistory` table
3. **Reorder analysis** requires historical data to calculate average daily usage
4. **Without history**, `averageDailyUsage` will be 0 and `daysUntilStockout` will be null
5. **Transactions** ensure stock updates and history records are atomic
6. All timestamps are in **ISO 8601 format**
