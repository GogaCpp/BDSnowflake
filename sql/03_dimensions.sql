DROP TABLE IF EXISTS fact_sales CASCADE;
DROP TABLE IF EXISTS dim_product CASCADE;
DROP TABLE IF EXISTS dim_store CASCADE;
DROP TABLE IF EXISTS dim_supplier CASCADE;
DROP TABLE IF EXISTS dim_customer CASCADE;
DROP TABLE IF EXISTS dim_seller CASCADE;
DROP TABLE IF EXISTS dim_category CASCADE;
DROP TABLE IF EXISTS dim_pet CASCADE;
DROP TABLE IF EXISTS dim_address CASCADE;
DROP TABLE IF EXISTS dim_country CASCADE;
DROP TABLE IF EXISTS dim_date CASCADE;

-- Общий справочник стран (используется адресом, покупателем, продавцом)
CREATE TABLE dim_country (
    country_id      SERIAL PRIMARY KEY,
    country_name    TEXT NOT NULL UNIQUE
);

-- Адрес (город/область/страна) - используется магазином и поставщиком
CREATE TABLE dim_address (
    address_id      SERIAL PRIMARY KEY,
    city            TEXT,
    state           TEXT,
    country_id      INTEGER REFERENCES dim_country(country_id),
    UNIQUE (city, state, country_id)
);

-- Домашний питомец покупателя (снежинка от dim_customer)
CREATE TABLE dim_pet (
    pet_id          SERIAL PRIMARY KEY,
    pet_type        TEXT,
    pet_name        TEXT,
    pet_breed       TEXT,
    pet_category    TEXT,
    UNIQUE (pet_type, pet_name, pet_breed, pet_category)
);

CREATE TABLE dim_customer (
    customer_id     SERIAL PRIMARY KEY,
    first_name      TEXT,
    last_name       TEXT,
    age             INTEGER,
    email           TEXT UNIQUE,
    country_id      INTEGER REFERENCES dim_country(country_id),
    postal_code     TEXT,
    pet_id          INTEGER REFERENCES dim_pet(pet_id)
);

CREATE TABLE dim_seller (
    seller_id       SERIAL PRIMARY KEY,
    first_name      TEXT,
    last_name       TEXT,
    email           TEXT UNIQUE,
    country_id      INTEGER REFERENCES dim_country(country_id),
    postal_code     TEXT
);

-- Категория товара (снежинка от dim_product)
CREATE TABLE dim_category (
    category_id     SERIAL PRIMARY KEY,
    category_name   TEXT NOT NULL UNIQUE
);

CREATE TABLE dim_supplier (
    supplier_id     SERIAL PRIMARY KEY,
    name            TEXT,
    contact         TEXT,
    email           TEXT UNIQUE,
    phone           TEXT,
    address_id      INTEGER REFERENCES dim_address(address_id)
);

CREATE TABLE dim_product (
    product_id          SERIAL PRIMARY KEY,
    name                 TEXT,
    category_id          INTEGER REFERENCES dim_category(category_id),
    price                NUMERIC(12,2),
    weight               NUMERIC(12,2),
    color                TEXT,
    size                 TEXT,
    brand                TEXT,
    material             TEXT,
    description          TEXT,
    rating               NUMERIC(4,2),
    reviews              INTEGER,
    release_date         DATE,
    expiry_date          DATE,
    supplier_id          INTEGER REFERENCES dim_supplier(supplier_id)
);

CREATE TABLE dim_store (
    store_id        SERIAL PRIMARY KEY,
    name            TEXT,
    location        TEXT,
    phone           TEXT,
    email           TEXT,
    address_id      INTEGER REFERENCES dim_address(address_id),
    UNIQUE (name, location, phone, email, address_id)
);

CREATE TABLE dim_date (
    date_id         DATE PRIMARY KEY,
    year            INTEGER NOT NULL,
    quarter         INTEGER NOT NULL,
    month           INTEGER NOT NULL,
    day             INTEGER NOT NULL,
    day_of_week     INTEGER NOT NULL,
    day_name        TEXT NOT NULL
);

-- Таблица фактов продаж
CREATE TABLE fact_sales (
    sale_id         BIGSERIAL PRIMARY KEY,
    source_row_id   BIGINT,                 -- ссылка на исходную строку staging-таблицы
    customer_id     INTEGER REFERENCES dim_customer(customer_id),
    seller_id       INTEGER REFERENCES dim_seller(seller_id),
    product_id      INTEGER REFERENCES dim_product(product_id),
    store_id        INTEGER REFERENCES dim_store(store_id),
    date_id         DATE REFERENCES dim_date(date_id),
    quantity        INTEGER,
    total_price     NUMERIC(14,2)
);
