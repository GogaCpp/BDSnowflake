-- Заполнение таблицы фактов продаж ссылками на суррогатные ключи измерений

INSERT INTO fact_sales (source_row_id, customer_id, seller_id, product_id, store_id, date_id, quantity, total_price)
SELECT
    m.row_id,
    cust.customer_id,
    sell.seller_id,
    prod.product_id,
    st.store_id,
    m.sale_date,
    m.sale_quantity,
    m.sale_total_price
FROM mock_data m
LEFT JOIN dim_customer cust ON cust.email = m.customer_email
LEFT JOIN dim_seller   sell ON sell.email = m.seller_email
LEFT JOIN dim_category cat  ON cat.category_name = NULLIF(TRIM(m.product_category), '')
LEFT JOIN dim_supplier sup  ON sup.email = m.supplier_email
LEFT JOIN dim_product prod
    ON prod.name          IS NOT DISTINCT FROM m.product_name
   AND prod.category_id   IS NOT DISTINCT FROM cat.category_id
   AND prod.price         IS NOT DISTINCT FROM m.product_price
   AND prod.weight        IS NOT DISTINCT FROM m.product_weight
   AND prod.color         IS NOT DISTINCT FROM m.product_color
   AND prod.size          IS NOT DISTINCT FROM m.product_size
   AND prod.brand         IS NOT DISTINCT FROM m.product_brand
   AND prod.material      IS NOT DISTINCT FROM m.product_material
   AND prod.description   IS NOT DISTINCT FROM m.product_description
   AND prod.rating        IS NOT DISTINCT FROM m.product_rating
   AND prod.reviews       IS NOT DISTINCT FROM m.product_reviews
   AND prod.release_date  IS NOT DISTINCT FROM m.product_release_date
   AND prod.expiry_date   IS NOT DISTINCT FROM m.product_expiry_date
   AND prod.supplier_id   IS NOT DISTINCT FROM sup.supplier_id
LEFT JOIN dim_country stco ON stco.country_name = NULLIF(TRIM(m.store_country), '')
LEFT JOIN dim_address stad
    ON stad.city       IS NOT DISTINCT FROM NULLIF(TRIM(m.store_city), '')
   AND stad.state       IS NOT DISTINCT FROM NULLIF(TRIM(m.store_state), '')
   AND stad.country_id  IS NOT DISTINCT FROM stco.country_id
LEFT JOIN dim_store st
    ON st.name      IS NOT DISTINCT FROM m.store_name
   AND st.location    IS NOT DISTINCT FROM m.store_location
   AND st.phone       IS NOT DISTINCT FROM m.store_phone
   AND st.email       IS NOT DISTINCT FROM m.store_email
   AND st.address_id  IS NOT DISTINCT FROM stad.address_id;
