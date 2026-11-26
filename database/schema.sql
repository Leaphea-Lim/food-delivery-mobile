-- =============================================================================
-- Smart Food Delivery System — PostgreSQL Database Schema
-- Version: 1.0.0
-- Compatible with PostgreSQL 13+ / 14 / 15 / 16 / Supabase
-- =============================================================================

-- Drop existing tables in reverse dependency order (clean reset)
DROP TABLE IF EXISTS loyalty_points CASCADE;
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS promo_codes CASCADE;
DROP TABLE IF EXISTS menu_items CASCADE;
DROP TABLE IF EXISTS restaurants CASCADE;
DROP TABLE IF EXISTS addresses CASCADE;
DROP TABLE IF EXISTS otp_codes CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- -----------------------------------------------------------------------------
-- 1. USERS TABLE
-- Handles Customers, Drivers, Restaurant Partners, and Administrators
-- -----------------------------------------------------------------------------
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(30) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'customer'
        CHECK (role IN ('customer', 'driver', 'restaurant', 'admin')),
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    avatar_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_phone ON users(phone);
CREATE INDEX idx_users_role ON users(role);

-- -----------------------------------------------------------------------------
-- 2. OTP CODES TABLE
-- Authentication and phone/email verification codes
-- -----------------------------------------------------------------------------
CREATE TABLE otp_codes (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    code VARCHAR(10) NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    is_used BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_otp_user_id ON otp_codes(user_id);

-- -----------------------------------------------------------------------------
-- 3. ADDRESSES TABLE
-- Customer saved delivery locations
-- -----------------------------------------------------------------------------
CREATE TABLE addresses (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    label VARCHAR(50) NOT NULL DEFAULT 'Home',
    address_line TEXT NOT NULL,
    delivery_note TEXT,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_addresses_user_id ON addresses(user_id);

-- -----------------------------------------------------------------------------
-- 4. RESTAURANTS TABLE
-- Food vendors and restaurant establishments
-- -----------------------------------------------------------------------------
CREATE TABLE restaurants (
    id SERIAL PRIMARY KEY,
    owner_id INT REFERENCES users(id) ON DELETE SET NULL,
    name VARCHAR(150) NOT NULL,
    name_khmer VARCHAR(150),
    cuisine VARCHAR(100) NOT NULL DEFAULT 'General',
    rating DECIMAL(2, 1) NOT NULL DEFAULT 0.0 CHECK (rating >= 0.0 AND rating <= 5.0),
    review_count INT NOT NULL DEFAULT 0 CHECK (review_count >= 0),
    delivery_time_minutes INT NOT NULL DEFAULT 25 CHECK (delivery_time_minutes > 0),
    delivery_fee DECIMAL(10, 2) NOT NULL DEFAULT 1.50 CHECK (delivery_fee >= 0.0),
    address TEXT NOT NULL,
    phone VARCHAR(30),
    image_url TEXT,
    banner_url TEXT,
    is_open BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_restaurants_cuisine ON restaurants(cuisine);
CREATE INDEX idx_restaurants_is_open ON restaurants(is_open);

-- -----------------------------------------------------------------------------
-- 5. MENU ITEMS TABLE
-- Dishes, beverages, and products offered by restaurants
-- -----------------------------------------------------------------------------
CREATE TABLE menu_items (
    id SERIAL PRIMARY KEY,
    restaurant_id INT NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE,
    name VARCHAR(150) NOT NULL,
    name_khmer VARCHAR(150),
    description TEXT,
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0.0),
    image_url TEXT,
    category VARCHAR(80) NOT NULL DEFAULT 'General',
    options JSONB DEFAULT '[]'::jsonb,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_menu_items_restaurant_id ON menu_items(restaurant_id);
CREATE INDEX idx_menu_items_category ON menu_items(category);
CREATE INDEX idx_menu_items_is_available ON menu_items(is_available);

-- -----------------------------------------------------------------------------
-- 6. PROMO CODES TABLE
-- Vouchers, promotional discounts, and campaigns
-- -----------------------------------------------------------------------------
CREATE TABLE promo_codes (
    id SERIAL PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    discount_type VARCHAR(20) NOT NULL CHECK (discount_type IN ('fixed', 'percentage')),
    discount_value DECIMAL(10, 2) NOT NULL CHECK (discount_value > 0.0),
    min_order_amount DECIMAL(10, 2) DEFAULT 0.0,
    max_discount_amount DECIMAL(10, 2),
    expires_at TIMESTAMPTZ,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_promo_codes_code ON promo_codes(code);

-- -----------------------------------------------------------------------------
-- 7. ORDERS TABLE
-- Central order tracking linking Customer, Restaurant, and Driver
-- -----------------------------------------------------------------------------
CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    order_number VARCHAR(30) UNIQUE NOT NULL,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    restaurant_id INT NOT NULL REFERENCES restaurants(id) ON DELETE RESTRICT,
    driver_id INT REFERENCES users(id) ON DELETE SET NULL,
    address_id INT REFERENCES addresses(id) ON DELETE SET NULL,
    order_status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (order_status IN (
            'pending',
            'confirmed',
            'accepted',
            'preparing',
            'readyForPickup',
            'pickedUp',
            'inDelivery',
            'completed',
            'cancelled',
            'rejected'
        )),
    subtotal DECIMAL(10, 2) NOT NULL CHECK (subtotal >= 0.0),
    delivery_fee DECIMAL(10, 2) NOT NULL DEFAULT 0.0 CHECK (delivery_fee >= 0.0),
    discount DECIMAL(10, 2) NOT NULL DEFAULT 0.0 CHECK (discount >= 0.0),
    total DECIMAL(10, 2) NOT NULL CHECK (total >= 0.0),
    promo_code_id INT REFERENCES promo_codes(id) ON DELETE SET NULL,
    delivery_address_text TEXT NOT NULL,
    customer_note TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_orders_restaurant_id ON orders(restaurant_id);
CREATE INDEX idx_orders_driver_id ON orders(driver_id);
CREATE INDEX idx_orders_status ON orders(order_status);
CREATE INDEX idx_orders_created_at ON orders(created_at DESC);

-- -----------------------------------------------------------------------------
-- 8. ORDER ITEMS TABLE
-- Individual items within an order
-- -----------------------------------------------------------------------------
CREATE TABLE order_items (
    id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    menu_item_id INT REFERENCES menu_items(id) ON DELETE SET NULL,
    item_name VARCHAR(150) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL CHECK (unit_price >= 0.0),
    selected_options TEXT,
    note TEXT
);

CREATE INDEX idx_order_items_order_id ON order_items(order_id);

-- -----------------------------------------------------------------------------
-- 9. PAYMENTS TABLE
-- Payment transactions for orders
-- -----------------------------------------------------------------------------
CREATE TABLE payments (
    id SERIAL PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    method VARCHAR(50) NOT NULL
        CHECK (method IN ('aba_pay', 'khqr', 'cash_on_delivery', 'credit_card')),
    payment_status VARCHAR(30) NOT NULL DEFAULT 'pending'
        CHECK (payment_status IN ('pending', 'completed', 'failed', 'refunded')),
    amount DECIMAL(10, 2) NOT NULL CHECK (amount >= 0.0),
    transaction_reference VARCHAR(100),
    paid_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_payments_order_id ON payments(order_id);
CREATE INDEX idx_payments_status ON payments(payment_status);

-- -----------------------------------------------------------------------------
-- 10. LOYALTY POINTS TABLE
-- Customer points and reward transactions
-- -----------------------------------------------------------------------------
CREATE TABLE loyalty_points (
    id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    points INT NOT NULL,
    action VARCHAR(50) NOT NULL
        CHECK (action IN ('order_reward', 'redeemed', 'referral_bonus', 'adjustment')),
    order_id INT REFERENCES orders(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_loyalty_points_user_id ON loyalty_points(user_id);
