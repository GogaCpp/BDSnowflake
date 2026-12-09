-- Заполнение измерений из staging-таблицы mock_data

-- 1. Страны (общий справочник для покупателя, продавца, магазина, поставщика)
INSERT INTO dim_country (country_name)
SELECT DISTINCT country FROM (
    SELECT NULLIF(TRIM(customer_country), '') AS country FROM mock_data
    UNION
    SELECT NULLIF(TRIM(seller_country), '')   FROM mock_data
    UNION
    SELECT NULLIF(TRIM(store_country), '')    FROM mock_data
    UNION
    SELECT NULLIF(TRIM(supplier_country), '') FROM mock_data
) t
WHERE country IS NOT NULL;

-- 2. Адреса (город/область/страна), общий для магазина и поставщика
INSERT INTO dim_address (city, state, country_id)
SELECT DISTINCT a.city, a.state, co.country_id
FROM (
    SELECT NULLIF(TRIM(store_city), '') AS city, NULLIF(TRIM(store_state), '') AS state, NULLIF(TRIM(store_country), '') AS country
    FROM mock_data
    UNION
    SELECT NULLIF(TRIM(supplier_city), ''), NULL, NULLIF(TRIM(supplier_country), '')
    FROM mock_data
) a
LEFT JOIN dim_country co ON co.country_name = a.country
WHERE a.city IS NOT NULL OR a.state IS NOT NULL OR a.country IS NOT NULL;

-- 3. Питомцы покупателей
INSERT INTO dim_pet (pet_type, pet_name, pet_breed, pet_category)
SELECT DISTINCT
    NULLIF(TRIM(customer_pet_type), ''),
    NULLIF(TRIM(customer_pet_name), ''),
    NULLIF(TRIM(customer_pet_breed), ''),
    NULLIF(TRIM(pet_category), '')
FROM mock_data;

-- 4. Покупатели
INSERT INTO dim_customer (first_name, last_name, age, email, country_id, postal_code, pet_id)
SELECT DISTINCT ON (m.customer_email)
    m.customer_first_name,
    m.customer_last_name,
    m.customer_age,
    m.customer_email,
    co.country_id,
    m.customer_postal_code,
    p.pet_id
FROM mock_data m
LEFT JOIN dim_country co ON co.country_name = NULLIF(TRIM(m.customer_country), '')
LEFT JOIN dim_pet p
    ON p.pet_type   IS NOT DISTINCT FROM NULLIF(TRIM(m.customer_pet_type), '')
   AND p.pet_name   IS NOT DISTINCT FROM NULLIF(TRIM(m.customer_pet_name), '')
   AND p.pet_breed  IS NOT DISTINCT FROM NULLIF(TRIM(m.customer_pet_breed), '')
   AND p.pet_category IS NOT DISTINCT FROM NULLIF(TRIM(m.pet_category), '')
WHERE m.customer_email IS NOT NULL
ORDER BY m.customer_email, m.row_id;

-- 5. Продавцы
INSERT INTO dim_seller (first_name, last_name, email, country_id, postal_code)
SELECT DISTINCT ON (m.seller_email)
    m.seller_first_name,
    m.seller_last_name,
    m.seller_email,
    co.country_id,
    m.seller_postal_code
FROM mock_data m
LEFT JOIN dim_country co ON co.country_name = NULLIF(TRIM(m.seller_country), '')
WHERE m.seller_email IS NOT NULL
ORDER BY m.seller_email, m.row_id;

-- 6. Категории товаров
INSERT INTO dim_category (category_name)
SELECT DISTINCT NULLIF(TRIM(product_category), '')
FROM mock_data
WHERE NULLIF(TRIM(product_category), '') IS NOT NULL;

-- 7. Поставщики
INSERT INTO dim_supplier (name, contact, email, phone, address_id)
SELECT DISTINCT ON (m.supplier_email)
    m.supplier_name,
    m.supplier_contact,
    m.supplier_email,
    m.supplier_phone,
    ad.address_id
FROM mock_data m
LEFT JOIN dim_country co ON co.country_name = NULLIF(TRIM(m.supplier_country), '')
LEFT JOIN dim_address ad
    ON ad.city IS NOT DISTINCT FROM NULLIF(TRIM(m.supplier_city), '')
   AND ad.state IS NULL
   AND ad.country_id IS NOT DISTINCT FROM co.country_id
WHERE m.supplier_email IS NOT NULL
ORDER BY m.supplier_email, m.row_id;

-- 8. Товары (снежинка: категория и поставщик выделены в отдельные измерения)
INSERT INTO dim_product (
    name, category_id, price, weight, color, size, brand, material, description,
    rating, reviews, release_date, expiry_date, supplier_id
)
SELECT DISTINCT
    m.product_name,
    cat.category_id,
    m.product_price,
    m.product_weight,
    m.product_color,
    m.product_size,
    m.product_brand,
    m.product_material,
    m.product_description,
    m.product_rating,
    m.product_reviews,
    m.product_release_date,
    m.product_expiry_date,
    sup.supplier_id
FROM mock_data m
LEFT JOIN dim_category cat ON cat.category_name = NULLIF(TRIM(m.product_category), '')
LEFT JOIN dim_supplier sup ON sup.email = m.supplier_email;

-- 9. Магазины
INSERT INTO dim_store (name, location, phone, email, address_id)
SELECT DISTINCT
    m.store_name,
    m.store_location,
    m.store_phone,
    m.store_email,
    ad.address_id
FROM mock_data m
LEFT JOIN dim_country co ON co.country_name = NULLIF(TRIM(m.store_country), '')
LEFT JOIN dim_address ad
    ON ad.city IS NOT DISTINCT FROM NULLIF(TRIM(m.store_city), '')
   AND ad.state IS NOT DISTINCT FROM NULLIF(TRIM(m.store_state), '')
   AND ad.country_id IS NOT DISTINCT FROM co.country_id;

-- 10. Даты продаж
INSERT INTO dim_date (date_id, year, quarter, month, day, day_of_week, day_name)
SELECT DISTINCT
    sale_date,
    EXTRACT(YEAR FROM sale_date)::INT,
    EXTRACT(QUARTER FROM sale_date)::INT,
    EXTRACT(MONTH FROM sale_date)::INT,
    EXTRACT(DAY FROM sale_date)::INT,
    EXTRACT(ISODOW FROM sale_date)::INT,
    TRIM(TO_CHAR(sale_date, 'Day'))
FROM mock_data
WHERE sale_date IS NOT NULL;
