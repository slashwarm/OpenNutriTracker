-- OpenNutriTracker - PostgreSQL Food Database Setup Script

-- 1. Create Tables
-- Main food entries
CREATE TABLE IF NOT EXISTS public.fdc_food (
    fdc_id INT PRIMARY KEY,
    description_en TEXT NOT NULL,
    description_de TEXT,
    brand_name TEXT,
    gtin_upc TEXT,
    -- Search vectors for Full-Text Search (includes brand name for better results)
    search_vector_en tsvector GENERATED ALWAYS AS (
        setweight(to_tsvector('english', description_en), 'A') || 
        setweight(to_tsvector('english', COALESCE(brand_name, '')), 'B')
    ) STORED,
    search_vector_de tsvector GENERATED ALWAYS AS (
        setweight(to_tsvector('german', COALESCE(description_de, '')), 'A') ||
        setweight(to_tsvector('german', COALESCE(brand_name, '')), 'B')
    ) STORED
);

-- Nutrient values per food
CREATE TABLE IF NOT EXISTS public.fdc_nutrients (
    id SERIAL PRIMARY KEY,
    fdc_id INT REFERENCES public.fdc_food(fdc_id) ON DELETE CASCADE,
    nutrient_id INT NOT NULL,
    amount FLOAT NOT NULL
);

-- Serving sizes and portions
CREATE TABLE IF NOT EXISTS public.fdc_portions (
    id SERIAL PRIMARY KEY,
    fdc_id INT REFERENCES public.fdc_food(fdc_id) ON DELETE CASCADE,
    measure_unit_id INT,
    amount FLOAT,
    gram_weight FLOAT
);

-- 2. Create Indexes
-- GIN indexes for fast full-text searching
CREATE INDEX IF NOT EXISTS idx_fdc_food_search_en ON public.fdc_food USING GIN (search_vector_en);
CREATE INDEX IF NOT EXISTS idx_fdc_food_search_de ON public.fdc_food USING GIN (search_vector_de);

-- B-tree indexes for relationship lookups
CREATE INDEX IF NOT EXISTS idx_fdc_nutrients_fdc_id ON public.fdc_nutrients(fdc_id);
CREATE INDEX IF NOT EXISTS idx_fdc_portions_fdc_id ON public.fdc_portions(fdc_id);

-- Metadata: Nutrient types (mapping IDs to names like "Protein", "Calories")
CREATE TABLE IF NOT EXISTS public.fdc_nutrient_types (
    id INT PRIMARY KEY,
    name TEXT,
    unit_name TEXT
);

CREATE INDEX IF NOT EXISTS idx_fdc_nutrient_types_id ON public.fdc_nutrient_types(id);

-- 3. Optimization Tip
-- After seeding data, you should run:
-- ANALYZE fdc_food;
-- ANALYZE fdc_nutrients;
-- ANALYZE fdc_portions;
