CREATE DATABASE IF NOT EXISTS hormone CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hormone;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS shipping_rates;
DROP TABLE IF EXISTS shipping_methods;
DROP TABLE IF EXISTS testimonials;
DROP TABLE IF EXISTS collaborators;
DROP TABLE IF EXISTS contact_messages;
DROP TABLE IF EXISTS appointment_document_chunks;
DROP TABLE IF EXISTS appointment_documents;
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS appointment_slots;
DROP TABLE IF EXISTS appointment_services;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS legal_links;
DROP TABLE IF EXISTS newsletter_subscribers;
DROP TABLE IF EXISTS ambassador_payouts;
DROP TABLE IF EXISTS banners;
DROP TABLE IF EXISTS parameters;
DROP TABLE IF EXISTS faqs;
DROP TABLE IF EXISTS faq_categories;
DROP TABLE IF EXISTS order_payments;
DROP TABLE IF EXISTS order_shipping;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS order_addresses;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS coupon_usage;
DROP TABLE IF EXISTS coupons;
DROP TABLE IF EXISTS blog_post_category_pivot;
DROP TABLE IF EXISTS blog_posts;
DROP TABLE IF EXISTS blog_categories;
DROP TABLE IF EXISTS product_reviews;
DROP TABLE IF EXISTS product_images;
DROP TABLE IF EXISTS product_category_pivot;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS product_categories;
DROP TABLE IF EXISTS user_addresses;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS ambassadors;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE users (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  email VARCHAR(190) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  phone VARCHAR(30) DEFAULT NULL,
  is_admin TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE user_addresses (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  user_id VARCHAR(36) NOT NULL,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(190) NOT NULL,
  phone VARCHAR(30) DEFAULT NULL,
  address_line1 VARCHAR(255) NOT NULL,
  address_line2 VARCHAR(255) DEFAULT NULL,
  town VARCHAR(120) NOT NULL,
  postal_code VARCHAR(20) NOT NULL,
  country VARCHAR(120) NOT NULL,
  is_default TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_user_addresses_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE product_categories (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  parent_id VARCHAR(36) DEFAULT NULL,
  name VARCHAR(190) NOT NULL,
  slug VARCHAR(190) NOT NULL UNIQUE,
  description TEXT DEFAULT NULL,
  image_url VARCHAR(1000) DEFAULT NULL,
  display_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_product_categories_parent FOREIGN KEY (parent_id) REFERENCES product_categories(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE products (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  name VARCHAR(190) NOT NULL,
  slug VARCHAR(190) NOT NULL UNIQUE,
  description TEXT DEFAULT NULL,
  short_description VARCHAR(500) DEFAULT NULL,
  price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  compare_at_price DECIMAL(10,2) DEFAULT NULL,
  image_url VARCHAR(1000) DEFAULT NULL,
  category_id VARCHAR(36) DEFAULT NULL,
  stock_status ENUM('in_stock','limited','out_of_stock') NOT NULL DEFAULT 'in_stock',
  is_featured TINYINT(1) NOT NULL DEFAULT 0,
  is_new TINYINT(1) NOT NULL DEFAULT 0,
  ingredients TEXT DEFAULT NULL,
  `usage` TEXT DEFAULT NULL,
  suitability TEXT DEFAULT NULL,
  formula_benefits TEXT DEFAULT NULL,
  cure_duration TEXT DEFAULT NULL,
  usage_advice TEXT DEFAULT NULL,
  composition TEXT DEFAULT NULL,
  precautions TEXT DEFAULT NULL,
  benefits JSON DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES product_categories(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE product_category_pivot (
  product_id VARCHAR(36) NOT NULL,
  category_id VARCHAR(36) NOT NULL,
  PRIMARY KEY (product_id, category_id),
  CONSTRAINT fk_product_category_pivot_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  CONSTRAINT fk_product_category_pivot_category FOREIGN KEY (category_id) REFERENCES product_categories(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE product_images (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  product_id VARCHAR(36) NOT NULL,
  image_url VARCHAR(1000) NOT NULL,
  alt_text VARCHAR(255) DEFAULT NULL,
  display_order INT NOT NULL DEFAULT 0,
  is_primary TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_product_images_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE product_reviews (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  product_id VARCHAR(36) NOT NULL,
  customer_name VARCHAR(190) NOT NULL,
  customer_email VARCHAR(190) NOT NULL,
  rating TINYINT UNSIGNED NOT NULL,
  title VARCHAR(190) DEFAULT NULL,
  comment TEXT DEFAULT NULL,
  is_verified_purchase TINYINT(1) NOT NULL DEFAULT 0,
  helpful_count INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_product_reviews_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE blog_categories (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  parent_id VARCHAR(36) DEFAULT NULL,
  name VARCHAR(190) NOT NULL,
  slug VARCHAR(190) NOT NULL UNIQUE,
  description TEXT DEFAULT NULL,
  image_url VARCHAR(1000) DEFAULT NULL,
  display_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_blog_categories_parent FOREIGN KEY (parent_id) REFERENCES blog_categories(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE blog_posts (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  slug VARCHAR(190) NOT NULL UNIQUE,
  excerpt VARCHAR(500) DEFAULT NULL,
  content LONGTEXT DEFAULT NULL,
  reading_time INT NOT NULL DEFAULT 5,
  views INT NOT NULL DEFAULT 0,
  image_url VARCHAR(1000) DEFAULT NULL,
  status ENUM('draft','published','archived') NOT NULL DEFAULT 'published',
  published_at DATETIME DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE blog_post_category_pivot (
  blog_post_id VARCHAR(36) NOT NULL,
  category_id VARCHAR(36) NOT NULL,
  PRIMARY KEY (blog_post_id, category_id),
  CONSTRAINT fk_blog_post_category_pivot_post FOREIGN KEY (blog_post_id) REFERENCES blog_posts(id) ON DELETE CASCADE,
  CONSTRAINT fk_blog_post_category_pivot_category FOREIGN KEY (category_id) REFERENCES blog_categories(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE coupons (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  code VARCHAR(80) NOT NULL UNIQUE,
  description VARCHAR(500) NOT NULL,
  discount_type ENUM('percentage','fixed') NOT NULL,
  discount_value DECIMAL(10,2) NOT NULL,
  min_purchase_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  max_discount_amount DECIMAL(10,2) DEFAULT NULL,
  valid_from DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  valid_until DATETIME DEFAULT NULL,
  usage_limit_per_user INT NOT NULL DEFAULT 1,
  total_usage_limit INT DEFAULT NULL,
  current_usage_count INT NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  requires_first_order TINYINT(1) NOT NULL DEFAULT 0,
  requires_min_orders INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE coupon_usage (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  coupon_id VARCHAR(36) NOT NULL,
  user_id VARCHAR(36) NOT NULL,
  order_id VARCHAR(36) DEFAULT NULL,
  used_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_coupon_usage_coupon FOREIGN KEY (coupon_id) REFERENCES coupons(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE ambassadors (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  user_id VARCHAR(36) DEFAULT NULL,
  iban VARCHAR(34) DEFAULT NULL,
  bank_account_name VARCHAR(190) DEFAULT NULL,
  code VARCHAR(80) NOT NULL UNIQUE,
  name VARCHAR(190) DEFAULT NULL,
  email VARCHAR(190) DEFAULT NULL,
  commission_type ENUM('percentage','fixed') NOT NULL DEFAULT 'percentage',
  commission_value DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE orders (
  tracking_token VARCHAR(64) DEFAULT NULL,
  invoice_send_started_at DATETIME DEFAULT NULL,

  id VARCHAR(36) NOT NULL PRIMARY KEY,
  order_number VARCHAR(80) DEFAULT NULL,
  user_id VARCHAR(36) DEFAULT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'pending_payment',
  currency CHAR(3) NOT NULL DEFAULT 'EUR',
  subtotal_amount INT NOT NULL DEFAULT 0,
  discount_amount INT NOT NULL DEFAULT 0,
  shipping_amount INT NOT NULL DEFAULT 0,
  total_amount INT NOT NULL DEFAULT 0,
  coupon_code VARCHAR(80) DEFAULT NULL,
  ambassador_id VARCHAR(36) DEFAULT NULL,
  ambassador_code VARCHAR(80) DEFAULT NULL,
  ambassador_commission_amount INT NOT NULL DEFAULT 0,
  ambassador_commission_currency CHAR(3) NOT NULL DEFAULT 'EUR',
  shipping_method VARCHAR(80) DEFAULT NULL,
  shipping_status VARCHAR(50) NOT NULL DEFAULT 'not_set',
  shipping_tracking_number VARCHAR(190) DEFAULT NULL,
  shipping_tracking_url VARCHAR(1000) DEFAULT NULL,
  invoice_sent_at DATETIME DEFAULT NULL,
  stripe_checkout_session_id VARCHAR(255) DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE order_addresses (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  order_id VARCHAR(36) NOT NULL,
  full_name VARCHAR(190) NOT NULL,
  email VARCHAR(190) NOT NULL,
  phone VARCHAR(30) DEFAULT NULL,
  country VARCHAR(2) NOT NULL DEFAULT 'BE',
  city VARCHAR(120) NOT NULL,
  postal_code VARCHAR(20) NOT NULL,
  address1 VARCHAR(255) NOT NULL,
  address2 VARCHAR(255) DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_order_addresses_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE order_items (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  order_id VARCHAR(36) NOT NULL,
  product_id VARCHAR(36) DEFAULT NULL,
  product_name VARCHAR(190) NOT NULL,
  unit_price INT NOT NULL,
  quantity INT NOT NULL,
  line_total INT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_order_items_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE order_shipping (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  order_id VARCHAR(36) NOT NULL,
  provider VARCHAR(80) DEFAULT NULL,
  relay_point_id VARCHAR(190) DEFAULT NULL,
  relay_point_name VARCHAR(190) DEFAULT NULL,
  relay_point_address VARCHAR(500) DEFAULT NULL,
  label_url VARCHAR(1000) DEFAULT NULL,
  tracking_number VARCHAR(190) DEFAULT NULL,
  tracking_url VARCHAR(1000) DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_order_shipping_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE order_payments (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  order_id VARCHAR(36) NOT NULL,
  provider VARCHAR(80) NOT NULL,
  status VARCHAR(80) NOT NULL,
  stripe_payment_intent_id VARCHAR(255) DEFAULT NULL,
  stripe_charge_id VARCHAR(255) DEFAULT NULL,
  stripe_checkout_session_id VARCHAR(255) DEFAULT NULL,
  amount INT NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'EUR',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_order_payments_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE faq_categories (
  name VARCHAR(120) NOT NULL PRIMARY KEY,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO faq_categories (name) VALUES ('Général');

CREATE TABLE faqs (
  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  question VARCHAR(500) NOT NULL,
  answer TEXT NOT NULL,
  category VARCHAR(120) DEFAULT NULL,
  display_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE parameters (
  approach_title TEXT DEFAULT NULL,
  approach_intro TEXT DEFAULT NULL,
  approach_description TEXT DEFAULT NULL,
  approach_phyto_title TEXT DEFAULT NULL,
  approach_phyto_text TEXT DEFAULT NULL,
  approach_gemmo_title TEXT DEFAULT NULL,
  approach_gemmo_text TEXT DEFAULT NULL,
  approach_nutri_title TEXT DEFAULT NULL,
  approach_nutri_text TEXT DEFAULT NULL,
  approach_note TEXT DEFAULT NULL,

  whatsapp_after_purchase_link VARCHAR(1000) DEFAULT NULL,
  all_products_image VARCHAR(1000) DEFAULT NULL,
  tiktok_link VARCHAR(1000) DEFAULT NULL,
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  promotional_text VARCHAR(500) DEFAULT NULL,
  home_text TEXT DEFAULT NULL,
  story TEXT DEFAULT NULL,
  mission TEXT DEFAULT NULL,
  vision TEXT DEFAULT NULL,
  expertise TEXT DEFAULT NULL,
  name VARCHAR(190) DEFAULT NULL,
  email VARCHAR(190) DEFAULT NULL,
  address VARCHAR(255) DEFAULT NULL,
  phone VARCHAR(30) DEFAULT NULL,
  enterprise_number VARCHAR(80) DEFAULT NULL,
  facebook_link VARCHAR(1000) DEFAULT NULL,
  instagram_link VARCHAR(1000) DEFAULT NULL,
  twitter_link VARCHAR(1000) DEFAULT NULL,
  whatsapp_link VARCHAR(1000) DEFAULT NULL,
  logo_navbar VARCHAR(1000) DEFAULT NULL,
  logo_footer VARCHAR(1000) DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE banners (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  page_name VARCHAR(120) NOT NULL,
  title VARCHAR(255) NOT NULL,
  subtitle VARCHAR(500) DEFAULT NULL,
  button VARCHAR(120) DEFAULT NULL,
  link VARCHAR(500) DEFAULT NULL,
  background_img VARCHAR(1000) DEFAULT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  display_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE legal_links (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  file VARCHAR(500) NOT NULL,
  display_order INT NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE newsletter_subscribers (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  email VARCHAR(191) NOT NULL UNIQUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE ambassador_payouts (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  ambassador_id VARCHAR(36) NOT NULL,
  amount INT NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'EUR',
  paid_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  created_by_admin_id VARCHAR(36) DEFAULT NULL,
  note TEXT DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_ambassador_payouts_ambassador (ambassador_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE events (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  slug VARCHAR(190) NOT NULL UNIQUE,
  short_description VARCHAR(500) DEFAULT NULL,
  description LONGTEXT DEFAULT NULL,
  cover_image_url VARCHAR(1000) DEFAULT NULL,
  event_type ENUM('physical','online','hybrid') NOT NULL DEFAULT 'physical',
  location_name VARCHAR(190) DEFAULT NULL,
  city VARCHAR(120) DEFAULT NULL,
  online_url VARCHAR(1000) DEFAULT NULL,
  starts_at DATETIME NOT NULL,
  ends_at DATETIME DEFAULT NULL,
  capacity INT DEFAULT NULL,
  price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  currency CHAR(3) NOT NULL DEFAULT 'EUR',
  status ENUM('draft','published','archived') NOT NULL DEFAULT 'draft',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE appointment_services (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  name VARCHAR(190) NOT NULL,
  slug VARCHAR(190) NOT NULL UNIQUE,
  short_description VARCHAR(500) DEFAULT NULL,
  description TEXT DEFAULT NULL,
  duration_minutes INT NOT NULL DEFAULT 60,
  price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  meeting_type ENUM('online','physical','phone','hybrid') NOT NULL DEFAULT 'online',
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  display_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE appointment_slots (
  meeting_url VARCHAR(1000) DEFAULT NULL,
  price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  service_id VARCHAR(36) NOT NULL,
  available_date DATE NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  status ENUM('available','booked','blocked') NOT NULL DEFAULT 'available',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_appointment_slots_service FOREIGN KEY (service_id) REFERENCES appointment_services(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE appointments (
  platform_preference ENUM('default','whatsapp','google_meet','zoom') NOT NULL DEFAULT 'default',
  meeting_url VARCHAR(1000) DEFAULT NULL,
  confirmation_token CHAR(64) DEFAULT NULL UNIQUE,
  admin_notification_sent_at DATETIME DEFAULT NULL,
  admin_notification_started_at DATETIME DEFAULT NULL,
  confirmation_sent_at DATETIME DEFAULT NULL,
  confirmation_send_started_at DATETIME DEFAULT NULL,

  amount_cents INT UNSIGNED DEFAULT NULL,
  payment_status ENUM('free','pending','paid','expired') DEFAULT NULL,
  stripe_session_id VARCHAR(255) DEFAULT NULL UNIQUE,
  payment_expires_at INT UNSIGNED DEFAULT NULL,

  id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
  appointment_number VARCHAR(80) NOT NULL UNIQUE,
  service_id VARCHAR(36) NOT NULL,
  slot_id VARCHAR(36) NOT NULL,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(190) NOT NULL,
  phone VARCHAR(30) DEFAULT NULL,
  message TEXT DEFAULT NULL,
  gender ENUM('female','male') DEFAULT NULL,
  age TINYINT UNSIGNED DEFAULT NULL,
  baby_project TINYINT(1) DEFAULT NULL,
  main_concern TEXT DEFAULT NULL,
  consulted_professional TINYINT(1) DEFAULT NULL,
  exams_description TEXT DEFAULT NULL,
  has_diagnosis TINYINT(1) DEFAULT NULL,
  diagnosis_details TEXT DEFAULT NULL,
  consultation_reasons JSON DEFAULT NULL,
  consultation_reason_other TEXT DEFAULT NULL,
  status ENUM('confirmed','cancelled_by_client','cancelled_by_admin','completed','no_show','pending_payment','payment_expired') NOT NULL DEFAULT 'confirmed',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_appointments_service FOREIGN KEY (service_id) REFERENCES appointment_services(id) ON DELETE CASCADE,
  CONSTRAINT fk_appointments_slot FOREIGN KEY (slot_id) REFERENCES appointment_slots(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE appointment_documents (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  appointment_id INT NOT NULL,
  original_name VARCHAR(180) NOT NULL,
  content_type VARCHAR(50) NOT NULL,
  size_bytes INT UNSIGNED NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_appointment_documents_appointment (appointment_id),
  CONSTRAINT fk_appointment_documents_appointment FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE appointment_document_chunks (
  document_id VARCHAR(36) NOT NULL,
  chunk_index INT UNSIGNED NOT NULL,
  content MEDIUMBLOB NOT NULL,
  PRIMARY KEY (document_id, chunk_index),
  CONSTRAINT fk_appointment_document_chunks_document FOREIGN KEY (document_id) REFERENCES appointment_documents(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE testimonials (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  author_name VARCHAR(190) NOT NULL,
  photo_url VARCHAR(1000) NOT NULL,
  testimony TEXT NOT NULL,
  product_id VARCHAR(36) NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  display_order INT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_testimonials_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE collaborators (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  company_name VARCHAR(190) NOT NULL,
  person_name VARCHAR(190) DEFAULT NULL,
  address VARCHAR(500) DEFAULT NULL,
  phone VARCHAR(50) DEFAULT NULL,
  country VARCHAR(100) DEFAULT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  display_order INT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE contact_messages (
  id VARCHAR(36) NOT NULL PRIMARY KEY,
  name VARCHAR(190) NOT NULL,
  email VARCHAR(254) NOT NULL,
  subject VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  is_read TINYINT(1) NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE shipping_methods (
  method VARCHAR(30) NOT NULL PRIMARY KEY,
  free_shipping_threshold_cents INT UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE shipping_rates (
  method VARCHAR(30) NOT NULL,
  country_code CHAR(2) NOT NULL,
  country_name VARCHAR(100) NOT NULL,
  amount_cents INT UNSIGNED NOT NULL,
  PRIMARY KEY (method, country_code),
  FOREIGN KEY (method) REFERENCES shipping_methods(method) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT INTO shipping_methods (method) VALUES ('mondial_relay'), ('home_delivery');
INSERT INTO shipping_rates (method,country_code,country_name,amount_cents) VALUES
('mondial_relay','BE','Belgique',430),
('mondial_relay','DE','Allemagne',1430),
('mondial_relay','FR','France',550),
('mondial_relay','NL','Pays-Bas',480),
('mondial_relay','ES','Espagne',730),
('mondial_relay','IT','Italie',730),
('mondial_relay','PL','Pologne',1050),
('mondial_relay','PT','Portugal',730),
('home_delivery','BE','Belgique',787),
('home_delivery','FR','France',1235),
('home_delivery','NL','Pays-Bas',1235),
('home_delivery','LU','Luxembourg',1235),
('home_delivery','ES','Espagne',1450),
('home_delivery','IT','Italie',1450);
