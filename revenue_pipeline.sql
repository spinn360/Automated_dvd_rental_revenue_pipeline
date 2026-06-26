-- =================================================================================
-- Project: Automated ETL Pipeline for Revenue Reporting
-- RDBMS: PostgreSQL
-- Description: Extracts transactional data, transforms MPAA ratings, loads into a 
--              detailed reporting table, and automatically triggers aggregate 
--              calculations for an executive summary table.
-- =================================================================================

-- 1. DROP EXISTING OBJECTS 
-- (Ensures a clean execution slate if the script is run multiple times)
DROP TABLE IF EXISTS summary_category_revenue CASCADE;
DROP TABLE IF EXISTS detailed_revenue_report CASCADE;
DROP FUNCTION IF EXISTS get_rating_description(VARCHAR);
DROP FUNCTION IF EXISTS update_summary_revenue();
DROP PROCEDURE IF EXISTS refresh_revenue_report();


-- 2. CREATE CUSTOM TRANSFORMATION FUNCTION
-- Transforms the raw MPAA rating acronym into a full, descriptive string
CREATE OR REPLACE FUNCTION get_rating_description(film_rating VARCHAR) 
RETURNS VARCHAR 
LANGUAGE plpgsql 
AS $$ 
BEGIN 
    RETURN CASE film_rating 
        WHEN 'G' THEN 'General Audiences' 
        WHEN 'PG' THEN 'Parental Guidance Suggested' 
        WHEN 'PG-13' THEN 'Parents Strongly Cautioned' 
        WHEN 'R' THEN 'Restricted' 
        WHEN 'NC-17' THEN 'Adults Only' 
        ELSE 'Unknown Rating' 
    END; 
END; 
$$; 


-- 3. CREATE TABLES
-- Detailed table for granular transaction auditing
CREATE TABLE detailed_revenue_report ( 
    payment_id INT PRIMARY KEY, 
    rental_date TIMESTAMP, 
    amount NUMERIC(5,2), 
    film_title VARCHAR(255), 
    category_name VARCHAR(50), 
    rating VARCHAR(10), 
    rating_description VARCHAR(100) 
); 

-- Summary table for executive macro-trend analysis
CREATE TABLE summary_category_revenue ( 
    category_name VARCHAR(50) PRIMARY KEY, 
    total_rentals INT, 
    total_revenue NUMERIC(10,2) 
); 


-- 4. CREATE TRIGGER FUNCTION
-- Calculates running totals and updates the summary table on the fly
CREATE OR REPLACE FUNCTION update_summary_revenue() 
RETURNS TRIGGER 
LANGUAGE plpgsql 
AS $$ 
BEGIN 
    -- Check if the category already exists in the summary table.
    IF EXISTS (SELECT 1 FROM summary_category_revenue WHERE category_name = NEW.category_name) THEN 
        UPDATE summary_category_revenue 
        SET total_rentals = total_rentals + 1, 
            total_revenue = total_revenue + NEW.amount 
        WHERE category_name = NEW.category_name; 
    ELSE 
        -- If it does not exist, insert a new row
        INSERT INTO summary_category_revenue (category_name, total_rentals, total_revenue) 
        VALUES (NEW.category_name, 1, NEW.amount);
    END IF; 
    
    RETURN NEW; 
END; 
$$; 


-- 5. BIND THE TRIGGER TO THE DETAILED TABLE
-- Fires automatically after any new row is inserted into the detailed table
CREATE TRIGGER trigger_update_summary 
AFTER INSERT ON detailed_revenue_report 
FOR EACH ROW 
EXECUTE FUNCTION update_summary_revenue();  


-- 6. CREATE STORED PROCEDURE (THE ETL REFRESH)
-- Clears existing data and repopulates tables with fresh extractions
CREATE OR REPLACE PROCEDURE refresh_revenue_report() 
LANGUAGE plpgsql 
AS $$ 
BEGIN 
    -- Clear existing data
    TRUNCATE TABLE summary_category_revenue; 
    TRUNCATE TABLE detailed_revenue_report; 

    -- Extract, Transform, and Load (ETL) raw data
    INSERT INTO detailed_revenue_report (payment_id, rental_date, amount, film_title, category_name, rating, rating_description) 
    SELECT 
        p.payment_id, 
        r.rental_date,
        p.amount,
        f.title,
        c.name AS category_name,
        f.rating,
        get_rating_description(f.rating::VARCHAR) 
    FROM payment p 
    JOIN rental r ON p.rental_id = r.rental_id 
    JOIN inventory i ON r.inventory_id = i.inventory_id 
    JOIN film f ON i.film_id = f.film_id 
    JOIN film_category fc ON f.film_id = fc.film_id  
    JOIN category c ON fc.category_id = c.category_id; 
    
    -- Note: Because we used TRUNCATE, the summary table is empty. 
    -- The Trigger created in step 5 will automatically populate the 
    -- summary_category_revenue table as the INSERT statement above runs.
    
    COMMIT; 
END; 
$$; 

-- =================================================================================
-- EXECUTION COMMAND:
-- To manually execute this ETL pipeline, run the following command:
-- CALL refresh_revenue_report();
-- =================================================================================