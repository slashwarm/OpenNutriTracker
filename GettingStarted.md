# Getting Started

For setup first you need the following things:

- Flutter Version 3.27.1
- IDE like Android Studio or VS Code with Flutter Plugin installed.

## Self-Hosting the Food Database

OpenNutriTracker uses a PostgreSQL database to store and search for nutritional data from the USDA FoodData Central (FDC). To run your own instance:

1.  **Setup PostgreSQL:** Install PostgreSQL locally or use a cloud provider like Aiven or Supabase (500MB limit applies).
2.  **Initialize Schema:** Run the provided SQL script in your database:
    ```bash
    psql -U your_user -d your_db -f database/setup.sql
    ```
3.  **Seed Data:** Download CSV files from [FDC](https://fdc.nal.usda.gov/download-datasets.html).
    - **Full Dataset:** Use "Full Download of All Data Types" (several GBs). Highly recommended for searching branded products.

    You can use the `\copy` command in `psql` for high-performance importing. **Important:** Branded info requires a two-step import:
    - **Step 1: Basic Food Data**
      ```sql
      \copy fdc_food(fdc_id, description_en) FROM 'food.csv' WITH (FORMAT csv, HEADER true);
      ```
    - **Step 2: Branded Details (Optional but Recommended)**
      To get brand names and barcodes, you must update the table using `branded_food.csv`.

      ```sql
      -- Create a temporary table
      CREATE TEMP TABLE branded_tmp (fdc_id int, brand_owner text, brand_name text, subbrand_name text, gtin_upc text, ingredients text, not_signif text, serving_size float, serving_size_unit text, household_serving text, gln text, prep_state text, mod_date text, avail_date text, market_country text, disc_date text);

      -- Load the CSV
      \copy branded_tmp FROM 'branded_food.csv' WITH (FORMAT csv, HEADER true);

      -- Update the main table
      UPDATE fdc_food f SET brand_name = b.brand_name, gtin_upc = b.gtin_upc FROM branded_tmp b WHERE f.fdc_id = b.fdc_id;
      ```

    - **Nutrients & Portions:**
      ```sql
      \copy fdc_nutrients(fdc_id, nutrient_id, amount) FROM 'food_nutrient.csv' WITH (FORMAT csv, HEADER true);
      \copy fdc_portions(fdc_id, measure_unit_id, amount, gram_weight) FROM 'food_portion.csv' WITH (FORMAT csv, HEADER true);
      ```
    - **Nutrient Names (Metadata):**
      ```sql
      \copy fdc_nutrient_types(id, name, unit_name) FROM 'nutrient.csv' WITH (FORMAT csv, HEADER true);
      ```

    > If using a GUI tool (DBeaver, Supabase Dashboard, pgAdmin), map the source CSV columns to the matching database columns manually. For `fdc_food`, map `description` to `description_en`.

    > If using a GUI tool (DBeaver, Supabase Dashboard, pgAdmin), ensure you map the source CSV columns to the matching database columns manually. For `fdc_food`, map `description` to `description_en`.

4.  **Configure `.env`:** Update your `.env` file with your database credentials.

## Steps to run App

1.⁠ ⁠Clone the repository with Git

`git clone https://github.com/simonoppowa/OpenNutriTracker.git`

2.⁠ ⁠Get Dependencies

`flutter pub get`

3.⁠ ⁠Run Build Runner to generate Files

`flutter pub run build_runner build`

4.⁠ ⁠Run App

`flutter run lib/main.dart`

## Running the Application

The application can be run on multiple platforms. Here are the commands for each:

### Web (Chrome)

```bash
flutter run -d chrome
```

### iOS

```bash
open -a Simulator
flutter run
```

### macOS

```bash
flutter run -d macos
```

### Android

```bash
flutter run -d android
```
