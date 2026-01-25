-- Final Optimized Import for OpenNutriTracker

SET client_min_messages TO WARNING;

-----------------------------------------------------------
-- 1. PREP: DROP INDEXES & SEARCH VECTORS
-----------------------------------------------------------
RAISE NOTICE 'Step 1: Dropping indexes for speed...';
DROP INDEX IF EXISTS idx_fdc_food_search_en;
DROP INDEX IF EXISTS idx_fdc_food_search_de;
DROP INDEX IF EXISTS idx_fdc_nutrients_fdc_id;
DROP INDEX IF EXISTS idx_fdc_portions_fdc_id;

-- Stop full-text search triggers during the load
ALTER TABLE fdc_food ALTER COLUMN search_vector_en DROP EXPRESSION;
ALTER TABLE fdc_food ALTER COLUMN search_vector_de DROP EXPRESSION;

-----------------------------------------------------------
-- 2. FOOD & BRANDED DATA (The 2-Step Merge)
-----------------------------------------------------------
RAISE NOTICE 'Step 2: Loading Food and Branded Data...';

-- Staging for food.csv
CREATE TEMP TABLE food_staging (fdc_id text, data_type text, description text, cat_id text, pub_date text);
\copy food_staging FROM 'food.csv' WITH (FORMAT csv, HEADER true, QUOTE '"', ESCAPE '"');

INSERT INTO fdc_food (fdc_id, description_en)
SELECT CAST(regexp_replace(fdc_id, '[^0-9]', '', 'g') AS INT), description FROM food_staging
ON CONFLICT (fdc_id) DO NOTHING;

-- Staging for branded_food.csv (21 columns)
CREATE TEMP TABLE branded_tmp (
    fdc_id text, b_owner text, b_name text, sub_name text, gtin text, ingr text, not_s text, 
    srv_sz text, srv_u text, house text, is_sub text, gln text, prep text, mod_d text, 
    avail_d text, country text, disc_d text, img text, pkg_w text, sugar text, meta text
);
\copy branded_tmp FROM 'branded_food.csv' WITH (FORMAT csv, HEADER true, QUOTE '"', ESCAPE '"', NULL '');

UPDATE fdc_food f 
SET brand_name = b.b_name, gtin_upc = b.gtin 
FROM branded_tmp b WHERE f.fdc_id = CAST(regexp_replace(b.fdc_id, '[^0-9]', '', 'g') AS INT);

-----------------------------------------------------------
-- 3. NUTRIENTS (The 27M Row Giant)
-----------------------------------------------------------
RAISE NOTICE 'Step 3: Loading Nutrients (27M+ rows)...';

CREATE TEMP TABLE nutrient_staging (id text, f_id text, n_id text, amt text, d1 text, d2 text, d3 text, d4 text, d5 text, d6 text, d7 text, d8 text, d9 text);
\copy nutrient_staging FROM 'food_nutrient.csv' WITH (FORMAT csv, HEADER true, QUOTE '"', ESCAPE '"', NULL '');

INSERT INTO fdc_nutrients (fdc_id, nutrient_id, amount)
SELECT 
    CAST(regexp_replace(f_id, '[^0-9]', '', 'g') AS INT), 
    CAST(regexp_replace(n_id, '[^0-9]', '', 'g') AS INT), 
    NULLIF(regexp_replace(amt, '[^0-9.]', '', 'g'), '')::FLOAT
FROM nutrient_staging
WHERE f_id ~ '[0-9]';

-----------------------------------------------------------
-- 4. PORTIONS (The "Armored" Logic)
-----------------------------------------------------------
RAISE NOTICE 'Step 4: Loading Portions...';

CREATE TEMP TABLE portion_staging (id text, f_id text, seq text, amt text, u_id text, descr text, mod text, gram text, d1 text, d2 text, d3 text);
\copy portion_staging FROM 'food_portion.csv' WITH (FORMAT csv, HEADER true, QUOTE '"', ESCAPE '"', NULL '');

INSERT INTO fdc_portions (fdc_id, measure_unit_id, amount, gram_weight)
SELECT 
    CAST(regexp_replace(f_id, '[^0-9]', '', 'g') AS INT), 
    NULLIF(regexp_replace(u_id, '[^0-9]', '', 'g'), '')::INT, 
    NULLIF(regexp_replace(amt, '[^0-9.]', '', 'g'), '')::FLOAT, 
    NULLIF(regexp_replace(gram, '[^0-9.]', '', 'g'), '')::FLOAT
FROM portion_staging
WHERE f_id ~ '[0-9]';

-----------------------------------------------------------
-- 5. REBUILD: RESTORE INDEXES & SEARCH
-----------------------------------------------------------
RAISE NOTICE 'Step 5: Finalizing Database...';

-- Re-enable Search Vectors (Calculates everything in one pass)
ALTER TABLE fdc_food ALTER COLUMN search_vector_en SET GENERATED ALWAYS AS (
    setweight(to_tsvector('english', description_en), 'A') || 
    setweight(to_tsvector('english', COALESCE(brand_name, '')), 'B')
) STORED;

-- Re-create Indexes
CREATE INDEX idx_fdc_food_search_en ON public.fdc_food USING GIN (search_vector_en);
CREATE INDEX idx_fdc_nutrients_fdc_id ON public.fdc_nutrients(fdc_id);
CREATE INDEX idx_fdc_portions_fdc_id ON public.fdc_portions(fdc_id);

VACUUM ANALYZE;
RAISE NOTICE 'IMPORT COMPLETE! Database is ready.';