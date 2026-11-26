# Smart Food Delivery System — PostgreSQL Database

This directory contains the complete database migration and seed data scripts for the Smart Food Delivery System backend.

---

## 📁 Files

- **`schema.sql`**: Full DDL schema creating all 10 core tables (`users`, `otp_codes`, `addresses`, `restaurants`, `menu_items`, `promo_codes`, `orders`, `order_items`, `payments`, `loyalty_points`) with constraints, foreign keys, and indexes.
- **`seed.sql`**: Comprehensive test dataset containing test accounts for all 4 roles, Phnom Penh restaurants, dishes, promo codes, orders, payments, and loyalty points.

---

## 🚀 How to Run

### Option 1: Using `psql` Command Line

```bash
# 1. Create the database (if not yet created)
createdb -U postgres food_delivery_db

# 2. Run the schema creation
psql -U postgres -d food_delivery_db -f schema.sql

# 3. Seed test data
psql -U postgres -d food_delivery_db -f seed.sql
```

### Option 2: Using pgAdmin or DBeaver
1. Connect to your PostgreSQL server.
2. Create a new database named `food_delivery_db`.
3. Open the **Query Tool**.
4. Open and execute `schema.sql`.
5. Open and execute `seed.sql`.

### Option 3: Using Docker PostgreSQL

```bash
# Run PostgreSQL container
docker run --name food_delivery_pg -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=food_delivery_db -p 5432:5432 -d postgres:16

# Copy and execute schema & seed
docker exec -i food_delivery_pg psql -U postgres -d food_delivery_db < schema.sql
docker exec -i food_delivery_pg psql -U postgres -d food_delivery_db < seed.sql
```

### Option 4: Using Supabase or Neon (Cloud PostgreSQL)
1. Go to the **SQL Editor** in your Supabase or Neon project dashboard.
2. Paste the contents of `schema.sql` and click **Run**.
3. Paste the contents of `seed.sql` and click **Run**.

---

## 🔑 Default Test Accounts (Seed Data)

All test accounts use the password: `Password123!`

| Role | Email | Phone | Name |
| :--- | :--- | :--- | :--- |
| **Customer** | `sokha@example.com` | `+85512345678` | Sokha Chan |
| **Customer** | `bopha@example.com` | `+85598765432` | Bopha Keo |
| **Driver** | `rathana.driver@example.com` | `+85511223344` | Rathana Seng |
| **Driver** | `vanna.driver@example.com` | `+85577889900` | Vanna Kim |
| **Restaurant** | `dara.chef@example.com` | `+85512998877` | Chef Dara |
| **Admin** | `admin@fooddelivery.com` | `+85512000000` | System Admin |

---

## 🏷️ Test Promo Codes

- **`RUPPFOOD`**: $2.00 fixed discount (Min order $10.00)
- **`WELCOME10`**: 10% discount (Max discount $5.00)
- **`FREESHIP`**: $1.50 fixed discount (Free delivery)
