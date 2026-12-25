-- =============================================================================
-- Smart Food Delivery System — PostgreSQL Seed Data
-- Version: 1.0.0
-- Realistic test data aligning with Flutter frontend mock data
-- =============================================================================

-- Clear existing data
TRUNCATE TABLE loyalty_points, payments, order_items, orders, promo_codes, 
               menu_items, restaurants, addresses, otp_codes, users 
RESTART IDENTITY CASCADE;

-- -----------------------------------------------------------------------------
-- 1. SEED USERS
-- Password for all test users is: Password123! (bcrypt hash below)
-- $2b$10$wE9mH6u3kRjO5z9y7.4tneB6R8K6b1Yw9pD0.J7j6m6Q9oK7w4e8O
-- -----------------------------------------------------------------------------
INSERT INTO users (id, name, email, phone, password_hash, role, is_verified, avatar_url) VALUES
(1, 'Sokha Chan', 'sokha@example.com', '+85512345678', '$2b$10$wE9mH6u3kRjO5z9y7.4tneB6R8K6b1Yw9pD0.J7j6m6Q9oK7w4e8O', 'customer', TRUE, 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde'),
(2, 'Bopha Keo', 'bopha@example.com', '+85598765432', '$2b$10$wE9mH6u3kRjO5z9y7.4tneB6R8K6b1Yw9pD0.J7j6m6Q9oK7w4e8O', 'customer', TRUE, 'https://images.unsplash.com/photo-1494790108377-be9c29b29330'),
(3, 'Rathana Seng', 'rathana.driver@example.com', '+85511223344', '$2b$10$wE9mH6u3kRjO5z9y7.4tneB6R8K6b1Yw9pD0.J7j6m6Q9oK7w4e8O', 'driver', TRUE, 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61'),
(4, 'Vanna Kim', 'vanna.driver@example.com', '+85577889900', '$2b$10$wE9mH6u3kRjO5z9y7.4tneB6R8K6b1Yw9pD0.J7j6m6Q9oK7w4e8O', 'driver', TRUE, 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d'),
(5, 'Chef Dara', 'dara.chef@example.com', '+85512998877', '$2b$10$wE9mH6u3kRjO5z9y7.4tneB6R8K6b1Yw9pD0.J7j6m6Q9oK7w4e8O', 'restaurant', TRUE, 'https://images.unsplash.com/photo-1583394838336-acd977736f90'),
(6, 'System Admin', 'admin@fooddelivery.com', '+85512000000', '$2b$10$wE9mH6u3kRjO5z9y7.4tneB6R8K6b1Yw9pD0.J7j6m6Q9oK7w4e8O', 'admin', TRUE, 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e');

ALTER SEQUENCE users_id_seq RESTART WITH 7;

-- -----------------------------------------------------------------------------
-- 2. SEED ADDRESSES
-- -----------------------------------------------------------------------------
INSERT INTO addresses (id, user_id, label, address_line, delivery_note, latitude, longitude, is_default) VALUES
(1, 1, 'Home', 'Building 14, St. 214, BKK1, Phnom Penh', 'Gate 2, 3rd floor', 11.552400, 104.923800, TRUE),
(2, 1, 'Office', 'Vattanac Capital Tower, Level 18, Preah Monivong Blvd, Phnom Penh', 'Call upon arrival at reception', 11.572100, 104.919200, FALSE),
(3, 2, 'Home', 'House 45, Street 155, Toul Tom Poung, Phnom Penh', 'Near Russian Market', 11.536100, 104.914500, TRUE);

ALTER SEQUENCE addresses_id_seq RESTART WITH 4;

-- -----------------------------------------------------------------------------
-- 3. SEED RESTAURANTS
-- -----------------------------------------------------------------------------
INSERT INTO restaurants (id, owner_id, name, name_khmer, cuisine, rating, review_count, delivery_time_minutes, delivery_fee, address, phone, is_open, image_url, banner_url) VALUES
(1, 5, 'Khmer Heritage Kitchen', 'ផ្ទះបាយមរតកខ្មែរ', 'Traditional Khmer', 4.8, 320, 20, 1.25, 'Street 302, BKK1, Phnom Penh', '+855 23 888 111', TRUE, 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5', 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4'),
(2, 5, 'Angkor Golden Grill & Lok Lak', 'អង្គរហ្គោលដិន ឡុកឡាក់សាច់គោ', 'Asian & Grill', 4.7, 215, 25, 1.50, 'Street 155, Toul Tom Poung, Phnom Penh', '+855 23 888 222', TRUE, 'https://images.unsplash.com/photo-1544025162-d76694265947', 'https://images.unsplash.com/photo-1550966871-3ed3cdb5ed0c'),
(3, 5, 'Nom Banh Chok Siem Reap House', 'នំបញ្ចុកសៀមរាបរសជាតិដើម', 'Traditional Noodles', 4.9, 450, 15, 1.00, 'Preah Monivong Blvd, Daun Penh, Phnom Penh', '+855 23 888 333', TRUE, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624', 'https://images.unsplash.com/photo-1541544741938-0af808871cc0'),
(4, 5, 'Mekong Breeze Cafe & Bakery', 'មេគង្គប្រ៊ីស កាហ្វេ និងនំ', 'Coffee & Bakery', 4.6, 180, 20, 1.25, 'Norodom Blvd, Phnom Penh', '+855 23 888 444', TRUE, 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb', 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085');

ALTER SEQUENCE restaurants_id_seq RESTART WITH 5;

-- -----------------------------------------------------------------------------
-- 4. SEED MENU ITEMS
-- -----------------------------------------------------------------------------
INSERT INTO menu_items (id, restaurant_id, name, name_khmer, description, price, category, options, is_available, image_url) VALUES
(1, 1, 'Broken Rice with Grilled Pork (Bay Sach Chrouk)', 'បាយសាច់ជ្រូកអាំងពិសេស', 'Marinated grilled pork over warm rice served with pickled vegetables and clear soup.', 2.75, 'Breakfast', '["Extra Pork", "Fried Egg", "More Pickles"]'::jsonb, TRUE, 'https://images.unsplash.com/photo-1600891964599-f61ba0e24092'),
(2, 1, 'Fish Amok in Coconut Cup', 'អាម៉ុកត្រីដូងខ្ចី', 'Steamed curried river fish cooked in aromatic kroeung spice paste and coconut milk.', 5.50, 'Lunch', '["Spicy", "Mild", "Extra Steamed Rice"]'::jsonb, TRUE, 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c'),
(3, 2, 'Tender Beef Lok Lak with Kampot Pepper', 'ឡុកឡាក់សាច់គោម្រេចកំពត', 'Stir-fried cubed tender beef served with fresh lettuce, tomatoes, and lime-pepper dip.', 4.50, 'Grill', '["Medium Rare", "Well Done", "Add Fried Egg"]'::jsonb, TRUE, 'https://images.unsplash.com/photo-1544025162-d76694265947'),
(4, 2, 'Grilled Beef Skewers (5 sticks)', 'សាច់គោអាំងចង្កាក់ (៥ ចង្កាក់)', 'Lemongrass marinated grilled beef skewers with papaya pickle.', 3.50, 'Grill', '["Baguette", "Sticky Rice"]'::jsonb, TRUE, 'https://images.unsplash.com/photo-1529193591184-b1d58069ecdd'),
(5, 3, 'Nom Banh Chok Samlor Khmer', 'នំបញ្ចុកសម្លខ្មែរ', 'Traditional Khmer rice noodles with yellow fish green curry broth, fresh herbs, and banana blossom.', 2.50, 'Noodles', '["Extra Herbs", "Extra Broth", "Crispy Fish"]'::jsonb, TRUE, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624'),
(6, 3, 'Nom Banh Chok Samlor Kari', 'នំបញ្ចុកសម្លការីសាច់មាន់', 'Khmer red curry chicken noodles with tender sweet potatoes and string beans.', 3.25, 'Noodles', '["Spicy", "Normal", "Extra Chicken"]'::jsonb, TRUE, 'https://images.unsplash.com/photo-1585032226651-759b368d7246'),
(7, 4, 'Iced Milk Coffee (Cafe Teuk Doh Koh Tik Kak)', 'កាហ្វេទឹកដោះគោទឹកកកពិសេស', 'Strong drip dark roast coffee sweetened with rich condensed milk over crushed ice.', 2.00, 'Coffee', '["Less Sweet (50%)", "Normal Sweet", "Extra Shot Espresso"]'::jsonb, TRUE, 'https://images.unsplash.com/photo-1517701604599-bb29b565090c'),
(8, 4, 'Passion Fruit Soda with Chia Seeds', 'ផាសិនសូដាគ្រាប់ជី', 'Refreshing tropical passion fruit puree with sparkling soda water and chia seeds.', 2.50, 'Drinks', '["Less Sweet", "Normal Sweet"]'::jsonb, TRUE, 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd');

ALTER SEQUENCE menu_items_id_seq RESTART WITH 9;

-- -----------------------------------------------------------------------------
-- 5. SEED PROMO CODES
-- -----------------------------------------------------------------------------
INSERT INTO promo_codes (id, code, discount_type, discount_value, min_order_amount, max_discount_amount, expires_at, is_active) VALUES
(1, 'RUPPFOOD', 'fixed', 2.00, 10.00, 2.00, CURRENT_TIMESTAMP + INTERVAL '90 days', TRUE),
(2, 'WELCOME10', 'percentage', 10.00, 5.00, 5.00, CURRENT_TIMESTAMP + INTERVAL '60 days', TRUE),
(3, 'FREESHIP', 'fixed', 1.50, 8.00, 1.50, CURRENT_TIMESTAMP + INTERVAL '30 days', TRUE);

ALTER SEQUENCE promo_codes_id_seq RESTART WITH 4;

-- -----------------------------------------------------------------------------
-- 6. SEED ORDERS
-- -----------------------------------------------------------------------------
INSERT INTO orders (id, order_number, user_id, restaurant_id, driver_id, address_id, order_status, subtotal, delivery_fee, discount, total, promo_code_id, delivery_address_text, customer_note, created_at) VALUES
(1, 'ORD-1042', 1, 2, 3, 1, 'inDelivery', 12.50, 1.50, 1.00, 13.00, 1, 'Building 14, St. 214, BKK1, Phnom Penh', 'Please ring the doorbell when arriving', CURRENT_TIMESTAMP - INTERVAL '25 minutes'),
(2, 'ORD-1041', 1, 1, NULL, 1, 'preparing', 5.50, 1.25, 0.00, 6.75, NULL, 'Building 14, St. 214, BKK1, Phnom Penh', 'Less chili for the soup please', CURRENT_TIMESTAMP - INTERVAL '10 minutes'),
(3, 'ORD-1039', 1, 4, 4, 1, 'completed', 4.00, 1.25, 0.00, 5.25, NULL, 'Building 14, St. 214, BKK1, Phnom Penh', NULL, CURRENT_TIMESTAMP - INTERVAL '1 day');

ALTER SEQUENCE orders_id_seq RESTART WITH 4;

-- -----------------------------------------------------------------------------
-- 7. SEED ORDER ITEMS
-- -----------------------------------------------------------------------------
INSERT INTO order_items (id, order_id, menu_item_id, item_name, quantity, unit_price, selected_options, note) VALUES
-- Items for Order 1
(1, 1, 3, 'Tender Beef Lok Lak with Kampot Pepper', 2, 4.50, 'Add Fried Egg', 'Medium well done'),
(2, 1, 4, 'Grilled Beef Skewers (5 sticks)', 1, 3.50, 'Sticky Rice', NULL),

-- Items for Order 2
(3, 2, 1, 'Broken Rice with Grilled Pork (Bay Sach Chrouk)', 2, 2.75, 'Extra Pork', 'Pickles separated'),

-- Items for Order 3
(4, 3, 7, 'Iced Milk Coffee (Cafe Teuk Doh Koh Tik Kak)', 2, 2.00, 'Less Sweet (50%)', NULL);

ALTER SEQUENCE order_items_id_seq RESTART WITH 5;

-- -----------------------------------------------------------------------------
-- 8. SEED PAYMENTS
-- -----------------------------------------------------------------------------
INSERT INTO payments (id, order_id, method, payment_status, amount, transaction_reference, paid_at) VALUES
(1, 1, 'aba_pay', 'completed', 13.00, 'ABA-TXN-20261126-001', CURRENT_TIMESTAMP - INTERVAL '25 minutes'),
(2, 2, 'khqr', 'completed', 6.75, 'KHQR-TXN-20261126-002', CURRENT_TIMESTAMP - INTERVAL '10 minutes'),
(3, 3, 'cash_on_delivery', 'completed', 5.25, 'COD-REC-20261125-003', CURRENT_TIMESTAMP - INTERVAL '1 day');

ALTER SEQUENCE payments_id_seq RESTART WITH 4;

-- -----------------------------------------------------------------------------
-- 9. SEED LOYALTY POINTS
-- -----------------------------------------------------------------------------
INSERT INTO loyalty_points (id, user_id, points, action, order_id, created_at) VALUES
(1, 1, 50, 'order_reward', 3, CURRENT_TIMESTAMP - INTERVAL '1 day'),
(2, 1, 130, 'order_reward', 1, CURRENT_TIMESTAMP - INTERVAL '25 minutes'),
(3, 1, 60, 'referral_bonus', NULL, CURRENT_TIMESTAMP - INTERVAL '5 days');

ALTER SEQUENCE loyalty_points_id_seq RESTART WITH 4;
