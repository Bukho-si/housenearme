/**
 * HOUSE NEAR ME — Zimbabwe demo seed.
 *
 * Seeding for the client demo. Idempotent (safe to re-run).
 * Replaces the SA data with Zimbabwe locations, a HOUSE NEAR ME property
 * category set, and demo listings across Bulawayo & Harare.
 *
 * Run with (after adding to scripts/package.json):
 *   pnpm --filter @workspace/scripts run seed-zimbabwe
 *
 * Requires DATABASE_URL in the environment.
 */
import {
  db,
  usersTable,
  categoriesTable,
  listingsTable,
  propertyDetailsTable,
  locationsTable,
  verticalConfigsTable,
  platformSettingsTable,
} from "@workspace/db";
import { eq, count } from "drizzle-orm";
import bcrypt from "bcryptjs";

const DAY = 24 * 60 * 60 * 1000;

// ---------------------------------------------------------------------------
// 1. Demo users (Zimbabwe)
// ---------------------------------------------------------------------------
const DEMO_USERS = [
  { name: "Mandlenkosi Nkomo", email: "admin@housenearme.co.zw", password: "admin123", role: "ADMIN" as const },
  { name: "Thabo Moyo", email: "landlord@housenearme.co.zw", password: "landlord123", role: "PROVIDER" as const },
  { name: "Sibusiso Dube", email: "tenant@housenearme.co.zw", password: "tenant123", role: "CUSTOMER" as const },
];

// ---------------------------------------------------------------------------
// 2. Zimbabwe locations (province / city / suburb)
// ---------------------------------------------------------------------------
const ZW_LOCATIONS = [
  { province: "Bulawayo", city: "Bulawayo", suburb: null as string | null },
  { province: "Bulawayo", city: "Bulawayo", suburb: "Nkulumane" },
  { province: "Bulawayo", city: "Bulawayo", suburb: "Cowdray Park" },
  { province: "Bulawayo", city: "Bulawayo", suburb: "Kelvin" },
  { province: "Bulawayo", city: "Bulawayo", suburb: "Pumula" },
  { province: "Bulawayo", city: "Bulawayo", suburb: "Nketa" },
  { province: "Bulawayo", city: "Bulawayo", suburb: "Emganwini" },
  { province: "Harare", city: "Harare", suburb: null },
  { province: "Harare", city: "Harare", suburb: "Avondale" },
  { province: "Harare", city: "Harare", suburb: "Borrowdale" },
  { province: "Harare", city: "Harare", suburb: "Mbare" },
  { province: "Harare", city: "Chitungwiza", suburb: null },
  { province: "Mashonaland West", city: "Norton", suburb: null },
  { province: "Mashonaland West", city: "Chinhoyi", suburb: null },
  { province: "Mashonaland East", city: "Marondera", suburb: null },
  { province: "Mashonaland Central", city: "Bindura", suburb: null },
  { province: "Midlands", city: "Gweru", suburb: null },
  { province: "Midlands", city: "Kwekwe", suburb: null },
  { province: "Manicaland", city: "Mutare", suburb: null },
  { province: "Masvingo", city: "Masvingo", suburb: null },
  { province: "Matabeleland North", city: "Victoria Falls", suburb: null },
  { province: "Matabeleland South", city: "Gwanda", suburb: null },
];

// ---------------------------------------------------------------------------
// 3. HOUSE NEAR ME property categories (PROPERTY vertical)
// ---------------------------------------------------------------------------
const ZW_CATEGORIES = [
  { name: "Rooms", slug: "rooms", icon: "Bed", sortOrder: 1 },
  { name: "Flats / Apartments", slug: "flats", icon: "Building", sortOrder: 2 },
  { name: "Houses", slug: "houses", icon: "Home", sortOrder: 3 },
  { name: "Cottages", slug: "cottages", icon: "House", sortOrder: 4 },
  { name: "Backyard Rooms", slug: "backyard-rooms", icon: "Home", sortOrder: 5 },
  { name: "Shared Accommodation", slug: "shared-accommodation", icon: "Users", sortOrder: 6 },
  { name: "Student Accommodation", slug: "student-accommodation", icon: "GraduationCap", sortOrder: 7 },
  { name: "Short Stay", slug: "short-stay", icon: "Hotel", sortOrder: 8 },
  { name: "Shops", slug: "shops", icon: "Store", sortOrder: 9 },
  { name: "Offices", slug: "offices", icon: "Briefcase", sortOrder: 10 },
  { name: "Warehouses / Storage", slug: "warehouses", icon: "Warehouse", sortOrder: 11 },
  { name: "Stands", slug: "stands", icon: "LandPlot", sortOrder: 12 },
  { name: "Land / Farms / Plots", slug: "land-farms", icon: "TreePine", sortOrder: 13 },
  { name: "Commercial Complex / Floor", slug: "commercial-complex", icon: "Building2", sortOrder: 14 },
];

// ---------------------------------------------------------------------------
// 4. Branding / vertical settings
// ---------------------------------------------------------------------------
const BRAND_SETTINGS = [
  { key: "platform_name", value: "HOUSE NEAR ME", type: "string" },
  { key: "default_country", value: "Zimbabwe", type: "string" },
  { key: "default_currency", value: "USD", type: "string" },
  { key: "default_vertical", value: "PROPERTY", type: "string" },
  { key: "hero_headline", value: "Houses, shops & spaces near you.", type: "string" },
  { key: "hero_subtext", value: "Rent or buy houses, shops, offices, warehouses and stands across Zimbabwe — all in one place.", type: "string" },
  { key: "support_whatsapp", value: "+263 77 000 0000", type: "string" },
  { key: "popular_chips", value: "Rooms,Flats,Houses,Shops,Offices,Stands,Short Stay", type: "string" },
];

const VERTICALS = [
  { key: "PROPERTY", label: "Property & Spaces", slug: "property", status: "ACTIVE", sortOrder: 1, showOnHome: true, showOnBrowse: true },
  { key: "SERVICES", label: "Other Services", slug: "services", status: "COMING_SOON", sortOrder: 2, showOnHome: false, showOnBrowse: false },
  { key: "SHOPS_DEALS", label: "Shops & Deals", slug: "shops-deals", status: "COMING_SOON", sortOrder: 3, showOnHome: false, showOnBrowse: false },
  { key: "RESTAURANTS", label: "Restaurants", slug: "restaurants", status: "COMING_SOON", sortOrder: 4, showOnHome: false, showOnBrowse: false },
  { key: "PERSONAL", label: "Personal", slug: "personal", status: "COMING_SOON", sortOrder: 5, showOnHome: false, showOnBrowse: false },
  { key: "JOBS", label: "Jobs", slug: "jobs", status: "COMING_SOON", sortOrder: 6, showOnHome: false, showOnBrowse: false },
  { key: "EVENTS", label: "Events", slug: "events", status: "COMING_SOON", sortOrder: 7, showOnHome: false, showOnBrowse: false },
  { key: "SPORTS_ACTIVITIES", label: "Sports & Activities", slug: "sports-activities", status: "COMING_SOON", sortOrder: 8, showOnHome: false, showOnBrowse: false },
];

// ---------------------------------------------------------------------------
// 5. Demo listings (Bulawayo & Harare)
// ---------------------------------------------------------------------------
type DemoListing = {
  categorySlug: string;
  title: string;
  description: string;
  province: string;
  city: string;
  suburb: string | null;
  latitude: number;
  longitude: number;
  priceType: "FIXED" | "FROM";
  priceAmount: string;
  whatsappNumber: string;
  propertyType: string;
  bedrooms: number | null;
  bathrooms: number | null;
  rentOrSale: "RENT" | "BUY";
  deposit: string | null;
  furnished: boolean;
  floorSize: string | null;
  parkingAvailable: boolean;
  petFriendly: boolean;
};

const DEMO_LISTINGS: DemoListing[] = [
  // --- Bulawayo ---
  {
    categorySlug: "houses", title: "3 Bedroom House in Nkulumane",
    description: "Spacious 3 bedroom family house with borehole and wifi. Close to schools and shops, available immediately.",
    province: "Bulawayo", city: "Bulawayo", suburb: "Nkulumane",
    latitude: -20.1605, longitude: 28.5494,
    priceType: "FIXED", priceAmount: "150", whatsappNumber: "+263 77 111 2233",
    propertyType: "House", bedrooms: 3, bathrooms: 2, rentOrSale: "RENT", deposit: "150",
    furnished: false, floorSize: "220 sqm", parkingAvailable: true, petFriendly: true,
  },
  {
    categorySlug: "shops", title: "Shop in Bulawayo CBD — ideal for salon or grocery",
    description: "Busy CBD shop space with toilet and storeroom. High foot traffic, near the bus rank.",
    province: "Bulawayo", city: "Bulawayo", suburb: null,
    latitude: -20.1550, longitude: 28.5873,
    priceType: "FIXED", priceAmount: "300", whatsappNumber: "+263 77 222 3344",
    propertyType: "Shop", bedrooms: null, bathrooms: null, rentOrSale: "RENT", deposit: "300",
    furnished: false, floorSize: "45 sqm", parkingAvailable: false, petFriendly: false,
  },
  {
    categorySlug: "offices", title: "Office in Bulawayo CBD with parking & wifi",
    description: "Secure office space with reception, parking and wifi. Suitable for a company branch or professional practice.",
    province: "Bulawayo", city: "Bulawayo", suburb: null,
    latitude: -20.1530, longitude: 28.5900,
    priceType: "FIXED", priceAmount: "500", whatsappNumber: "+263 77 333 4455",
    propertyType: "Office", bedrooms: null, bathrooms: 1, rentOrSale: "RENT", deposit: "500",
    furnished: false, floorSize: "80 sqm", parkingAvailable: true, petFriendly: false,
  },
  {
    categorySlug: "warehouses", title: "Warehouse in Kelvin with big gate for trucks",
    description: "Large storage warehouse in Kelvin, Bulawayo. Big access gate for trucks, good for storage or a church hall.",
    province: "Bulawayo", city: "Bulawayo", suburb: "Kelvin",
    latitude: -20.1045, longitude: 28.5958,
    priceType: "FIXED", priceAmount: "800", whatsappNumber: "+263 77 444 5566",
    propertyType: "Warehouse", bedrooms: null, bathrooms: null, rentOrSale: "RENT", deposit: "800",
    furnished: false, floorSize: "300 sqm", parkingAvailable: true, petFriendly: false,
  },
  {
    categorySlug: "stands", title: "Residential Stand in Cowdray Park, 200 sqm",
    description: "Serviced residential stand in Cowdray Park. 200 square metres, ready to build your home.",
    province: "Bulawayo", city: "Bulawayo", suburb: "Cowdray Park",
    latitude: -20.1072, longitude: 28.5544,
    priceType: "FIXED", priceAmount: "2000", whatsappNumber: "+263 77 555 6677",
    propertyType: "Stand", bedrooms: null, bathrooms: null, rentOrSale: "BUY", deposit: null,
    furnished: false, floorSize: "200 sqm", parkingAvailable: false, petFriendly: false,
  },
  {
    categorySlug: "cottages", title: "2 Room Cottage in Pumula",
    description: "Private cottage with own entrance, prepaid electricity and a small yard. Perfect for a small family.",
    province: "Bulawayo", city: "Bulawayo", suburb: "Pumula",
    latitude: -20.1727, longitude: 28.5254,
    priceType: "FIXED", priceAmount: "60", whatsappNumber: "+263 77 666 7788",
    propertyType: "Cottage", bedrooms: 2, bathrooms: 1, rentOrSale: "RENT", deposit: "60",
    furnished: false, floorSize: "40 sqm", parkingAvailable: false, petFriendly: false,
  },
  {
    categorySlug: "rooms", title: "Single Room in Nketa, close to bus stop",
    description: "Affordable single room near the bus stop and shops. Prepaid meter, shared bathroom.",
    province: "Bulawayo", city: "Bulawayo", suburb: "Nketa",
    latitude: -20.1780, longitude: 28.5200,
    priceType: "FIXED", priceAmount: "40", whatsappNumber: "+263 77 777 8899",
    propertyType: "Room", bedrooms: 1, bathrooms: null, rentOrSale: "RENT", deposit: "40",
    furnished: false, floorSize: "15 sqm", parkingAvailable: false, petFriendly: false,
  },
  {
    categorySlug: "short-stay", title: "Short Stay Cottage — $15 per night",
    description: "Clean cottage for short stays and visitors. Bed, wifi and secure parking. Like Airbnb but for locals.",
    province: "Bulawayo", city: "Bulawayo", suburb: null,
    latitude: -20.1506, longitude: 28.5873,
    priceType: "FROM", priceAmount: "15", whatsappNumber: "+263 77 888 9900",
    propertyType: "Cottage", bedrooms: 1, bathrooms: 1, rentOrSale: "RENT", deposit: null,
    furnished: true, floorSize: "30 sqm", parkingAvailable: true, petFriendly: false,
  },
  {
    categorySlug: "flats", title: "2 Bedroom Flat in Bulawayo CBD",
    description: "Well maintained 2 bedroom flat in the CBD, close to everything. Water and wifi included.",
    province: "Bulawayo", city: "Bulawayo", suburb: null,
    latitude: -20.1510, longitude: 28.5850,
    priceType: "FIXED", priceAmount: "120", whatsappNumber: "+263 77 999 0011",
    propertyType: "Flat", bedrooms: 2, bathrooms: 1, rentOrSale: "RENT", deposit: "120",
    furnished: false, floorSize: "65 sqm", parkingAvailable: false, petFriendly: false,
  },
  // --- Harare ---
  {
    categorySlug: "houses", title: "3 Bedroom House in Avondale",
    description: "Family home in a leafy Avondale suburb. Borehole, walled and gated, close to shops and schools.",
    province: "Harare", city: "Harare", suburb: "Avondale",
    latitude: -17.7867, longitude: 31.0350,
    priceType: "FIXED", priceAmount: "220", whatsappNumber: "+263 78 111 2233",
    propertyType: "House", bedrooms: 3, bathrooms: 2, rentOrSale: "RENT", deposit: "220",
    furnished: false, floorSize: "200 sqm", parkingAvailable: true, petFriendly: true,
  },
  {
    categorySlug: "offices", title: "Office in Harare CBD, 5 rooms with parking",
    description: "Spacious 5-room office suite in central Harare with parking and backup power. Great for a growing company.",
    province: "Harare", city: "Harare", suburb: null,
    latitude: -17.8252, longitude: 31.0335,
    priceType: "FIXED", priceAmount: "500", whatsappNumber: "+263 78 222 3344",
    propertyType: "Office", bedrooms: null, bathrooms: 2, rentOrSale: "RENT", deposit: "500",
    furnished: false, floorSize: "120 sqm", parkingAvailable: true, petFriendly: false,
  },
  {
    categorySlug: "shops", title: "Salon Shop Space in Harare CBD",
    description: "Shop space ready for a salon or boutique. Good passing trade in the CBD.",
    province: "Harare", city: "Harare", suburb: null,
    latitude: -17.8280, longitude: 31.0400,
    priceType: "FIXED", priceAmount: "250", whatsappNumber: "+263 78 333 4455",
    propertyType: "Shop", bedrooms: null, bathrooms: null, rentOrSale: "RENT", deposit: "250",
    furnished: false, floorSize: "40 sqm", parkingAvailable: false, petFriendly: false,
  },
  {
    categorySlug: "stands", title: "Residential Stand in Chitungwiza",
    description: "Affordable residential stand in Chitungwiza, 300 sqm, ready for development.",
    province: "Harare", city: "Chitungwiza", suburb: null,
    latitude: -18.0114, longitude: 31.0674,
    priceType: "FIXED", priceAmount: "3500", whatsappNumber: "+263 78 444 5566",
    propertyType: "Stand", bedrooms: null, bathrooms: null, rentOrSale: "BUY", deposit: null,
    furnished: false, floorSize: "300 sqm", parkingAvailable: false, petFriendly: false,
  },
  {
    categorySlug: "land-farms", title: "Small Farm / Plot in Norton",
    description: "Smallholding in Norton with a borehole. Good for poultry, horticulture or a weekend home.",
    province: "Mashonaland West", city: "Norton", suburb: null,
    latitude: -17.8833, longitude: 30.7000,
    priceType: "FIXED", priceAmount: "8000", whatsappNumber: "+263 78 555 6677",
    propertyType: "Farm", bedrooms: null, bathrooms: null, rentOrSale: "BUY", deposit: null,
    furnished: false, floorSize: "1.5 ha", parkingAvailable: false, petFriendly: true,
  },
  {
    categorySlug: "short-stay", title: "Short Stay Flat in Borrowdale — $20 per night",
    description: "Furnished flat for short stays in Borrowdale. Bed, wifi, secure parking. Ideal for business travellers.",
    province: "Harare", city: "Harare", suburb: "Borrowdale",
    latitude: -17.7490, longitude: 31.0680,
    priceType: "FROM", priceAmount: "20", whatsappNumber: "+263 78 666 7788",
    propertyType: "Flat", bedrooms: 1, bathrooms: 1, rentOrSale: "RENT", deposit: null,
    furnished: true, floorSize: "35 sqm", parkingAvailable: true, petFriendly: false,
  },
  {
    categorySlug: "flats", title: "1 Bedroom Flat in Mbare",
    description: "Affordable 1 bedroom flat in Mbare, close to transport and the market.",
    province: "Harare", city: "Harare", suburb: "Mbare",
    latitude: -17.8594, longitude: 31.0375,
    priceType: "FIXED", priceAmount: "50", whatsappNumber: "+263 78 777 8899",
    propertyType: "Flat", bedrooms: 1, bathrooms: 1, rentOrSale: "RENT", deposit: "50",
    furnished: false, floorSize: "45 sqm", parkingAvailable: false, petFriendly: false,
  },
];

// ---------------------------------------------------------------------------
// Seed logic
// ---------------------------------------------------------------------------
async function upsertSetting(key: string, value: string, type: string) {
  const existing = await db.select().from(platformSettingsTable).where(eq(platformSettingsTable.key, key));
  if (existing.length === 0) {
    await db.insert(platformSettingsTable).values({ key, value, type });
  } else {
    await db.update(platformSettingsTable).set({ value, type }).where(eq(platformSettingsTable.key, key));
  }
}

async function seed() {
  console.log("Seeding HOUSE NEAR ME (Zimbabwe)…");

  // --- Users ---
  const userIds: Record<string, number> = {};
  for (const u of DEMO_USERS) {
    const [existing] = await db.select().from(usersTable).where(eq(usersTable.email, u.email));
    if (existing) {
      userIds[u.email] = existing.id;
      await db.update(usersTable).set({ name: u.name, role: u.role, isVerified: true }).where(eq(usersTable.email, u.email));
      console.log(`  user (updated): ${u.email}`);
    } else {
      const [row] = await db.insert(usersTable).values({
        name: u.name, email: u.email, role: u.role,
        passwordHash: await bcrypt.hash(u.password, 12), isVerified: true,
      }).returning({ id: usersTable.id });
      userIds[u.email] = row.id;
      console.log(`  user (created): ${u.email}`);
    }
  }

  // --- Locations ---
  const [locCount] = await db.select({ c: count() }).from(locationsTable);
  if (Number(locCount.c) === 0) {
    await db.insert(locationsTable).values(ZW_LOCATIONS.map((l, i) => ({
      province: l.province, city: l.city, suburb: l.suburb, isActive: true, sortOrder: i + 1,
    })));
    console.log(`  locations: ${ZW_LOCATIONS.length} Zimbabwe locations`);
  } else {
    console.log("  locations: skipped (already seeded)");
  }

  // --- Categories ---
  const categoryIds: Record<string, number> = {};
  for (const c of ZW_CATEGORIES) {
    const [existing] = await db.select().from(categoriesTable).where(eq(categoriesTable.slug, c.slug));
    if (existing) {
      categoryIds[c.slug] = existing.id;
    } else {
      const [row] = await db.insert(categoriesTable).values({
        name: c.name, slug: c.slug, vertical: "PROPERTY", icon: c.icon, isActive: true, sortOrder: c.sortOrder,
      }).returning({ id: categoriesTable.id });
      categoryIds[c.slug] = row.id;
    }
  }
  console.log(`  categories: ${ZW_CATEGORIES.length} property categories`);

  // --- Vertical configs ---
  for (const v of VERTICALS) {
    const existing = await db.select().from(verticalConfigsTable).where(eq(verticalConfigsTable.key, v.key));
    if (existing.length === 0) {
      await db.insert(verticalConfigsTable).values({ ...v });
    } else {
      await db.update(verticalConfigsTable).set({ ...v }).where(eq(verticalConfigsTable.key, v.key));
    }
  }
  console.log("  verticals: PROPERTY active, others coming soon");

  // --- Brand settings ---
  for (const s of BRAND_SETTINGS) await upsertSetting(s.key, s.value, s.type);
  console.log("  settings: HOUSE NEAR ME branding applied");

  // --- Listings ---
  const landlordId = userIds["landlord@housenearme.co.zw"];
  let created = 0;
  for (const l of DEMO_LISTINGS) {
    const [exists] = await db.select({ id: listingsTable.id }).from(listingsTable).where(eq(listingsTable.title, l.title));
    if (exists) continue;

    const [row] = await db.insert(listingsTable).values({
      ownerId: landlordId,
      vertical: "PROPERTY",
      categoryId: categoryIds[l.categorySlug],
      title: l.title,
      description: l.description,
      province: l.province,
      city: l.city,
      suburb: l.suburb ?? "",
      latitude: l.latitude,
      longitude: l.longitude,
      priceType: l.priceType,
      priceAmount: l.priceAmount,
      whatsappNumber: l.whatsappNumber,
      status: "ACTIVE",
      expiresAt: new Date(Date.now() + 45 * DAY),
      freshnessConfirmedAt: new Date(),
    }).returning({ id: listingsTable.id });

    await db.insert(propertyDetailsTable).values({
      listingId: row.id,
      propertyType: l.propertyType,
      bedrooms: l.bedrooms,
      bathrooms: l.bathrooms,
      rentOrSale: l.rentOrSale,
      deposit: l.deposit,
      furnished: l.furnished,
      floorSize: l.floorSize,
      parkingAvailable: l.parkingAvailable,
      petFriendly: l.petFriendly,
    });
    created++;
  }
  console.log(`  listings: ${created} demo listings created`);

  console.log("Done.");
  process.exit(0);
}

seed().catch((err) => {
  console.error(err);
  process.exit(1);
});
