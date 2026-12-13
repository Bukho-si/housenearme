-- ============================================================================
-- HOUSE NEAR ME — full database setup (schema + Zimbabwe demo data)
-- Paste this ENTIRE file into Neon's SQL Editor and run it ONCE.
-- Safe to re-run: it skips things that already exist.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 1. Enums
-- ---------------------------------------------------------------------------
DO $$ BEGIN CREATE TYPE price_type AS ENUM ('FIXED','FROM','QUOTE','FREE','CONTACT'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE listing_status AS ENUM ('PENDING','ACTIVE','SUSPENDED','REJECTED','EXPIRED','NEEDS_REFRESH','PAUSED','RENEWED'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE vertical AS ENUM ('SERVICES','SHOPS_DEALS','RESTAURANTS','PROPERTY','PERSONAL','JOBS','EVENTS','SPORTS_ACTIVITIES'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE user_role AS ENUM ('CUSTOMER','PROVIDER','ADMIN'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE TYPE enquiry_status AS ENUM ('NEW','RESPONDED','CLOSED'); EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- ---------------------------------------------------------------------------
-- 2. Tables
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  phone TEXT,
  role user_role NOT NULL DEFAULT 'CUSTOMER',
  password_hash TEXT,
  is_verified BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMP NOT NULL DEFAULT now(),
  updated_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS categories (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  vertical vertical NOT NULL,
  icon TEXT NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT true,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS listings (
  id SERIAL PRIMARY KEY,
  owner_id INTEGER NOT NULL REFERENCES users(id),
  vertical TEXT NOT NULL,
  category_id INTEGER NOT NULL REFERENCES categories(id),
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  province TEXT NOT NULL,
  city TEXT NOT NULL,
  suburb TEXT NOT NULL,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  price_type price_type NOT NULL DEFAULT 'QUOTE',
  price_amount NUMERIC(10,2),
  whatsapp_number TEXT NOT NULL,
  status listing_status NOT NULL DEFAULT 'PENDING',
  is_promoted BOOLEAN NOT NULL DEFAULT false,
  rating_average NUMERIC(3,2) NOT NULL DEFAULT 0,
  review_count INTEGER NOT NULL DEFAULT 0,
  expires_at TIMESTAMP,
  expired_at TIMESTAMP,
  freshness_confirmed_at TIMESTAMP,
  needs_category_review BOOLEAN NOT NULL DEFAULT false,
  suggested_vertical TEXT,
  category_review_reason TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT now(),
  updated_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS service_details (
  id SERIAL PRIMARY KEY,
  listing_id INTEGER NOT NULL UNIQUE REFERENCES listings(id) ON DELETE CASCADE,
  years_experience TEXT,
  availability TEXT,
  service_area TEXT
);

CREATE TABLE IF NOT EXISTS restaurant_details (
  id SERIAL PRIMARY KEY,
  listing_id INTEGER NOT NULL UNIQUE REFERENCES listings(id) ON DELETE CASCADE,
  cuisine TEXT,
  opening_hours TEXT,
  menu_url TEXT,
  booking_url TEXT,
  delivery_options TEXT,
  price_level TEXT DEFAULT 'R',
  dine_in_available BOOLEAN DEFAULT true,
  takeaway_available BOOLEAN DEFAULT true,
  delivery_available BOOLEAN DEFAULT false
);

CREATE TABLE IF NOT EXISTS property_details (
  id SERIAL PRIMARY KEY,
  listing_id INTEGER NOT NULL UNIQUE REFERENCES listings(id) ON DELETE CASCADE,
  property_type TEXT,
  bedrooms INTEGER,
  bathrooms INTEGER,
  rent_or_sale TEXT DEFAULT 'RENT',
  deposit TEXT,
  furnished BOOLEAN DEFAULT false,
  floor_size TEXT,
  parking_available BOOLEAN DEFAULT false,
  pet_friendly BOOLEAN DEFAULT false
);

CREATE TABLE IF NOT EXISTS personal_details (
  id SERIAL PRIMARY KEY,
  listing_id INTEGER NOT NULL UNIQUE REFERENCES listings(id) ON DELETE CASCADE,
  intent TEXT,
  event_date TEXT,
  looking_for TEXT,
  age_range TEXT,
  safety_preference TEXT DEFAULT 'Public meetup'
);

CREATE TABLE IF NOT EXISTS job_details (
  id SERIAL PRIMARY KEY,
  listing_id INTEGER NOT NULL UNIQUE REFERENCES listings(id) ON DELETE CASCADE,
  job_type TEXT,
  salary_range TEXT,
  remote_or_onsite TEXT DEFAULT 'Onsite',
  experience_required TEXT
);

CREATE TABLE IF NOT EXISTS event_details (
  id SERIAL PRIMARY KEY,
  listing_id INTEGER NOT NULL UNIQUE REFERENCES listings(id) ON DELETE CASCADE,
  event_date TEXT NOT NULL,
  event_time TEXT,
  venue TEXT NOT NULL,
  ticket_url TEXT,
  ticket_available BOOLEAN NOT NULL DEFAULT false,
  free_or_paid TEXT NOT NULL DEFAULT 'Free',
  family_friendly BOOLEAN NOT NULL DEFAULT false,
  indoor_outdoor TEXT NOT NULL DEFAULT 'Indoor',
  organizer_name TEXT
);

CREATE TABLE IF NOT EXISTS activity_details (
  id SERIAL PRIMARY KEY,
  listing_id INTEGER NOT NULL UNIQUE REFERENCES listings(id) ON DELETE CASCADE,
  activity_type TEXT,
  skill_level TEXT NOT NULL DEFAULT 'All levels',
  schedule TEXT,
  free_or_paid TEXT NOT NULL DEFAULT 'Free',
  indoor_outdoor TEXT NOT NULL DEFAULT 'Outdoor',
  group_or_solo TEXT NOT NULL DEFAULT 'Group',
  equipment_needed TEXT,
  organizer_name TEXT,
  contact_method TEXT
);

CREATE TABLE IF NOT EXISTS enquiries (
  id SERIAL PRIMARY KEY,
  listing_id INTEGER NOT NULL REFERENCES listings(id) ON DELETE CASCADE,
  sender_name TEXT NOT NULL,
  sender_phone TEXT NOT NULL,
  sender_email TEXT,
  message TEXT NOT NULL,
  status enquiry_status NOT NULL DEFAULT 'NEW',
  created_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS reviews (
  id SERIAL PRIMARY KEY,
  listing_id INTEGER NOT NULL REFERENCES listings(id) ON DELETE CASCADE,
  reviewer_name TEXT NOT NULL,
  rating INTEGER NOT NULL,
  comment TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS platform_settings (
  id SERIAL PRIMARY KEY,
  key TEXT NOT NULL UNIQUE,
  value TEXT,
  type TEXT NOT NULL DEFAULT 'string',
  updated_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS vertical_configs (
  id SERIAL PRIMARY KEY,
  key TEXT NOT NULL UNIQUE,
  label TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  status TEXT NOT NULL DEFAULT 'COMING_SOON',
  sort_order INTEGER NOT NULL DEFAULT 0,
  show_on_home BOOLEAN NOT NULL DEFAULT true,
  show_on_browse BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMP NOT NULL DEFAULT now(),
  updated_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS locations (
  id SERIAL PRIMARY KEY,
  province TEXT NOT NULL,
  city TEXT NOT NULL,
  suburb TEXT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT now(),
  updated_at TIMESTAMP NOT NULL DEFAULT now()
);

-- Sessions table (used by express-session / connect-pg-simple)
CREATE TABLE IF NOT EXISTS sessions (
  sid VARCHAR NOT NULL PRIMARY KEY,
  sess JSON NOT NULL,
  expire TIMESTAMP(6) NOT NULL
);
CREATE INDEX IF NOT EXISTS IDX_session_expire ON sessions (expire);

-- ---------------------------------------------------------------------------
-- 3. Demo users (passwords: admin123 / landlord123 / tenant123)
-- ---------------------------------------------------------------------------
INSERT INTO users (id, name, email, role, password_hash, is_verified) VALUES
(1, 'Mandlenkosi Nkomo', 'admin@housenearme.co.zw', 'ADMIN', '$2b$12$YvoVdhuf.xz11GzCLfUwM.7ejw9Lk9Zv04NkFsOKP58.l7xBIhOpy', true),
(2, 'Thabo Moyo', 'landlord@housenearme.co.zw', 'PROVIDER', '$2b$12$n/jdM.HaBN7BhmqEBdzynuZnXf50yAZGGNA7SUvp.3E4pVBwGMYUq', true),
(3, 'Sibusiso Dube', 'tenant@housenearme.co.zw', 'CUSTOMER', '$2b$12$cNOboP6tebhsIfbXw8H.0eMkMb0TaOiJXXLjcvj5UksA0eOFhNtYe', true)
ON CONFLICT (email) DO NOTHING;

-- ---------------------------------------------------------------------------
-- 4. HOUSE NEAR ME property categories
-- ---------------------------------------------------------------------------
INSERT INTO categories (id, name, slug, vertical, icon, is_active, sort_order) VALUES
(1,'Rooms','rooms','PROPERTY','Bed',true,1),
(2,'Flats / Apartments','flats','PROPERTY','Building',true,2),
(3,'Houses','houses','PROPERTY','Home',true,3),
(4,'Cottages','cottages','PROPERTY','House',true,4),
(5,'Backyard Rooms','backyard-rooms','PROPERTY','Home',true,5),
(6,'Shared Accommodation','shared-accommodation','PROPERTY','Users',true,6),
(7,'Student Accommodation','student-accommodation','PROPERTY','GraduationCap',true,7),
(8,'Short Stay','short-stay','PROPERTY','Hotel',true,8),
(9,'Shops','shops','PROPERTY','Store',true,9),
(10,'Offices','offices','PROPERTY','Briefcase',true,10),
(11,'Warehouses / Storage','warehouses','PROPERTY','Warehouse',true,11),
(12,'Stands','stands','PROPERTY','LandPlot',true,12),
(13,'Land / Farms / Plots','land-farms','PROPERTY','TreePine',true,13),
(14,'Commercial Complex / Floor','commercial-complex','PROPERTY','Building2',true,14)
ON CONFLICT (slug) DO NOTHING;

-- ---------------------------------------------------------------------------
-- 5. Vertical configs (PROPERTY active, rest coming soon)
-- ---------------------------------------------------------------------------
INSERT INTO vertical_configs (key, label, slug, status, sort_order, show_on_home, show_on_browse) VALUES
('PROPERTY','Property & Spaces','property','ACTIVE',1,true,true),
('SERVICES','Other Services','services','COMING_SOON',2,false,false),
('SHOPS_DEALS','Shops & Deals','shops-deals','COMING_SOON',3,false,false),
('RESTAURANTS','Restaurants','restaurants','COMING_SOON',4,false,false),
('PERSONAL','Personal','personal','COMING_SOON',5,false,false),
('JOBS','Jobs','jobs','COMING_SOON',6,false,false),
('EVENTS','Events','events','COMING_SOON',7,false,false),
('SPORTS_ACTIVITIES','Sports & Activities','sports-activities','COMING_SOON',8,false,false)
ON CONFLICT (key) DO NOTHING;

-- ---------------------------------------------------------------------------
-- 6. Branding settings
-- ---------------------------------------------------------------------------
INSERT INTO platform_settings (key, value, type) VALUES
('platform_name','HOUSE NEAR ME','string'),
('default_country','Zimbabwe','string'),
('default_currency','USD','string'),
('default_vertical','PROPERTY','string'),
('hero_headline','Houses, shops & spaces near you.','string'),
('hero_subtext','Rent or buy houses, shops, offices, warehouses and stands across Zimbabwe — all in one place.','string'),
('support_whatsapp','+263 77 000 0000','string'),
('popular_chips','Rooms,Flats,Houses,Shops,Offices,Stands,Short Stay','string')
ON CONFLICT (key) DO NOTHING;

-- ---------------------------------------------------------------------------
-- 7. Zimbabwe locations
-- ---------------------------------------------------------------------------
INSERT INTO locations (province, city, suburb, is_active, sort_order)
SELECT * FROM (VALUES
  ('Bulawayo','Bulawayo',NULL,true,1),
  ('Bulawayo','Bulawayo','Nkulumane',true,2),
  ('Bulawayo','Bulawayo','Cowdray Park',true,3),
  ('Bulawayo','Bulawayo','Kelvin',true,4),
  ('Bulawayo','Bulawayo','Pumula',true,5),
  ('Bulawayo','Bulawayo','Nketa',true,6),
  ('Bulawayo','Bulawayo','Emganwini',true,7),
  ('Harare','Harare',NULL,true,8),
  ('Harare','Harare','Avondale',true,9),
  ('Harare','Harare','Borrowdale',true,10),
  ('Harare','Harare','Mbare',true,11),
  ('Harare','Chitungwiza',NULL,true,12),
  ('Mashonaland West','Norton',NULL,true,13),
  ('Mashonaland West','Chinhoyi',NULL,true,14),
  ('Mashonaland East','Marondera',NULL,true,15),
  ('Mashonaland Central','Bindura',NULL,true,16),
  ('Midlands','Gweru',NULL,true,17),
  ('Midlands','Kwekwe',NULL,true,18),
  ('Manicaland','Mutare',NULL,true,19),
  ('Masvingo','Masvingo',NULL,true,20),
  ('Matabeleland North','Victoria Falls',NULL,true,21),
  ('Matabeleland South','Gwanda',NULL,true,22)
) AS v(province, city, suburb, is_active, sort_order)
WHERE NOT EXISTS (SELECT 1 FROM locations);

-- ---------------------------------------------------------------------------
-- 8. Demo listings + property details (Bulawayo & Harare)
-- ---------------------------------------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM listings LIMIT 1) THEN

    INSERT INTO listings (id, owner_id, vertical, category_id, title, description, province, city, suburb, latitude, longitude, price_type, price_amount, whatsapp_number, status, expires_at, freshness_confirmed_at) VALUES
    (1, 2, 'PROPERTY', 3,  '3 Bedroom House in Nkulumane', 'Spacious 3 bedroom family house with borehole and wifi. Close to schools and shops, available immediately.', 'Bulawayo','Bulawayo','Nkulumane', -20.1605, 28.5494, 'FIXED', 150, '+263 77 111 2233', 'ACTIVE', now() + interval '45 days', now()),
    (2, 2, 'PROPERTY', 9,  'Shop in Bulawayo CBD - ideal for salon or grocery', 'Busy CBD shop space with toilet and storeroom. High foot traffic, near the bus rank.', 'Bulawayo','Bulawayo','', -20.1550, 28.5873, 'FIXED', 300, '+263 77 222 3344', 'ACTIVE', now() + interval '45 days', now()),
    (3, 2, 'PROPERTY', 10, 'Office in Bulawayo CBD with parking & wifi', 'Secure office space with reception, parking and wifi. Suitable for a company branch or professional practice.', 'Bulawayo','Bulawayo','', -20.1530, 28.5900, 'FIXED', 500, '+263 77 333 4455', 'ACTIVE', now() + interval '45 days', now()),
    (4, 2, 'PROPERTY', 11, 'Warehouse in Kelvin with big gate for trucks', 'Large storage warehouse in Kelvin, Bulawayo. Big access gate for trucks, good for storage or a church hall.', 'Bulawayo','Bulawayo','Kelvin', -20.1045, 28.5958, 'FIXED', 800, '+263 77 444 5566', 'ACTIVE', now() + interval '45 days', now()),
    (5, 2, 'PROPERTY', 12, 'Residential Stand in Cowdray Park, 200 sqm', 'Serviced residential stand in Cowdray Park. 200 square metres, ready to build your home.', 'Bulawayo','Bulawayo','Cowdray Park', -20.1072, 28.5544, 'FIXED', 2000, '+263 77 555 6677', 'ACTIVE', now() + interval '45 days', now()),
    (6, 2, 'PROPERTY', 4,  '2 Room Cottage in Pumula', 'Private cottage with own entrance, prepaid electricity and a small yard. Perfect for a small family.', 'Bulawayo','Bulawayo','Pumula', -20.1727, 28.5254, 'FIXED', 60, '+263 77 666 7788', 'ACTIVE', now() + interval '45 days', now()),
    (7, 2, 'PROPERTY', 1,  'Single Room in Nketa, close to bus stop', 'Affordable single room near the bus stop and shops. Prepaid meter, shared bathroom.', 'Bulawayo','Bulawayo','Nketa', -20.1780, 28.5200, 'FIXED', 40, '+263 77 777 8899', 'ACTIVE', now() + interval '45 days', now()),
    (8, 2, 'PROPERTY', 8,  'Short Stay Cottage - $15 per night', 'Clean cottage for short stays and visitors. Bed, wifi and secure parking. Like Airbnb but for locals.', 'Bulawayo','Bulawayo','', -20.1506, 28.5873, 'FROM', 15, '+263 77 888 9900', 'ACTIVE', now() + interval '45 days', now()),
    (9, 2, 'PROPERTY', 2,  '2 Bedroom Flat in Bulawayo CBD', 'Well maintained 2 bedroom flat in the CBD, close to everything. Water and wifi included.', 'Bulawayo','Bulawayo','', -20.1510, 28.5850, 'FIXED', 120, '+263 77 999 0011', 'ACTIVE', now() + interval '45 days', now()),
    (10, 2, 'PROPERTY', 3,  '3 Bedroom House in Avondale', 'Family home in a leafy Avondale suburb. Borehole, walled and gated, close to shops and schools.', 'Harare','Harare','Avondale', -17.7867, 31.0350, 'FIXED', 220, '+263 78 111 2233', 'ACTIVE', now() + interval '45 days', now()),
    (11, 2, 'PROPERTY', 10, 'Office in Harare CBD, 5 rooms with parking', 'Spacious 5-room office suite in central Harare with parking and backup power. Great for a growing company.', 'Harare','Harare','', -17.8252, 31.0335, 'FIXED', 500, '+263 78 222 3344', 'ACTIVE', now() + interval '45 days', now()),
    (12, 2, 'PROPERTY', 9,  'Salon Shop Space in Harare CBD', 'Shop space ready for a salon or boutique. Good passing trade in the CBD.', 'Harare','Harare','', -17.8280, 31.0400, 'FIXED', 250, '+263 78 333 4455', 'ACTIVE', now() + interval '45 days', now()),
    (13, 2, 'PROPERTY', 12, 'Residential Stand in Chitungwiza', 'Affordable residential stand in Chitungwiza, 300 sqm, ready for development.', 'Harare','Chitungwiza','', -18.0114, 31.0674, 'FIXED', 3500, '+263 78 444 5566', 'ACTIVE', now() + interval '45 days', now()),
    (14, 2, 'PROPERTY', 13, 'Small Farm / Plot in Norton', 'Smallholding in Norton with a borehole. Good for poultry, horticulture or a weekend home.', 'Mashonaland West','Norton','', -17.8833, 30.7000, 'FIXED', 8000, '+263 78 555 6677', 'ACTIVE', now() + interval '45 days', now()),
    (15, 2, 'PROPERTY', 8,  'Short Stay Flat in Borrowdale - $20 per night', 'Furnished flat for short stays in Borrowdale. Bed, wifi, secure parking. Ideal for business travellers.', 'Harare','Harare','Borrowdale', -17.7490, 31.0680, 'FROM', 20, '+263 78 666 7788', 'ACTIVE', now() + interval '45 days', now()),
    (16, 2, 'PROPERTY', 2,  '1 Bedroom Flat in Mbare', 'Affordable 1 bedroom flat in Mbare, close to transport and the market.', 'Harare','Harare','Mbare', -17.8594, 31.0375, 'FIXED', 50, '+263 78 777 8899', 'ACTIVE', now() + interval '45 days', now());

    INSERT INTO property_details (listing_id, property_type, bedrooms, bathrooms, rent_or_sale, deposit, furnished, floor_size, parking_available, pet_friendly) VALUES
    (1, 'House', 3, 2, 'RENT', '150', false, '220 sqm', true, true),
    (2, 'Shop', NULL, NULL, 'RENT', '300', false, '45 sqm', false, false),
    (3, 'Office', NULL, 1, 'RENT', '500', false, '80 sqm', true, false),
    (4, 'Warehouse', NULL, NULL, 'RENT', '800', false, '300 sqm', true, false),
    (5, 'Stand', NULL, NULL, 'BUY', NULL, false, '200 sqm', false, false),
    (6, 'Cottage', 2, 1, 'RENT', '60', false, '40 sqm', false, false),
    (7, 'Room', 1, NULL, 'RENT', '40', false, '15 sqm', false, false),
    (8, 'Cottage', 1, 1, 'RENT', NULL, true, '30 sqm', true, false),
    (9, 'Flat', 2, 1, 'RENT', '120', false, '65 sqm', false, false),
    (10, 'House', 3, 2, 'RENT', '220', false, '200 sqm', true, true),
    (11, 'Office', NULL, 2, 'RENT', '500', false, '120 sqm', true, false),
    (12, 'Shop', NULL, NULL, 'RENT', '250', false, '40 sqm', false, false),
    (13, 'Stand', NULL, NULL, 'BUY', NULL, false, '300 sqm', false, false),
    (14, 'Farm', NULL, NULL, 'BUY', NULL, false, '1.5 ha', false, true),
    (15, 'Flat', 1, 1, 'RENT', NULL, true, '35 sqm', true, false),
    (16, 'Flat', 1, 1, 'RENT', '50', false, '45 sqm', false, false);

  END IF;
END $$;

-- ---------------------------------------------------------------------------
-- 9. Reset sequences so future inserts don't collide with the seeded IDs
-- ---------------------------------------------------------------------------
SELECT setval(pg_get_serial_sequence('users','id'), COALESCE((SELECT MAX(id) FROM users), 1));
SELECT setval(pg_get_serial_sequence('categories','id'), COALESCE((SELECT MAX(id) FROM categories), 1));
SELECT setval(pg_get_serial_sequence('listings','id'), COALESCE((SELECT MAX(id) FROM listings), 1));
SELECT setval(pg_get_serial_sequence('property_details','id'), COALESCE((SELECT MAX(id) FROM property_details), 1));

-- Done! You should now have 3 users, 14 categories, 22 locations and 16 listings.
