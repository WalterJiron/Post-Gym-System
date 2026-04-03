CREATE DATABASE vigor_tech;

----------------------------------------- LOCATION MODEL ----------------------------------------- 
CREATE TABLE country (
    id_country SMALLSERIAL PRIMARY KEY NOT NULL,
    Name VARCHAR(50) UNIQUE NOT NULL,
    phone_code VARCHAR(15) UNIQUE NOT NULL,
    description TEXT,
    
    active BOOLEAN DEFAULT TRUE
);


----------------------------------------- USER AND SECURITY MODEL -----------------------------------------
CREATE TABLE role (
    id_role SERIAL PRIMARY KEY NOT NULL,
    role_name VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,

    date_create TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    date_update TIMESTAMPTZ,
    date_delete TIMESTAMPTZ,
    
    active BOOLEAN DEFAULT TRUE
);


CREATE TABLE users (
    id_user BIGSERIAL PRIMARY KEY NOT NULL,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    id_role INT REFERENCES role(id_role) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    
    last_login TIMESTAMPTZ,
    date_create TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    date_update TIMESTAMPTZ,
    date_delete TIMESTAMPTZ,
    
    active BOOLEAN DEFAULT TRUE
);


CREATE TABLE password_history (
    id_pass SERIAL PRIMARY KEY NOT NULL,
    id_user BIGINT REFERENCES users(id_user) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    password_user TEXT NOT NULL,
    
    date_create TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    active BOOLEAN DEFAULT TRUE 
);


----------------------------------------- CONTACT MODEL -----------------------------------------
CREATE TABLE phone_type (
    id_phone_type SMALLSERIAL PRIMARY KEY NOT NULL,
    name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    
    active BOOLEAN DEFAULT TRUE
);


CREATE TABLE phone (
    id_phone BIGSERIAL PRIMARY KEY NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    id_country SMALLINT REFERENCES country(id_country) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    id_phone_type SMALLINT REFERENCES phone_type(id_phone_type) ON DELETE RESTRICT ON UPDATE CASCADE,

    date_create TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    date_update TIMESTAMPTZ,
    date_delete TIMESTAMPTZ,
    
    active BOOLEAN DEFAULT TRUE,
    
    UNIQUE(id_country, phone_number)
);


----------------------------------------- SALES MODEL -----------------------------------------
CREATE TABLE tax (
    id_tax SERIAL PRIMARY KEY NOT NULL,
    name VARCHAR(50) UNIQUE NOT NULL,
    tax_code VARCHAR(20) UNIQUE NOT NULL,        
    percentage DECIMAL(4,3) NOT NULL CHECK (Percentage >= 0 AND Percentage <= 100),
    description TEXT,

    date_create TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    date_update TIMESTAMPTZ,
    date_delete TIMESTAMPTZ,
    
    active BOOLEAN DEFAULT TRUE
);


CREATE TABLE discounts (
    id_discounts SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    percentage_value DECIMAL(5, 2), 
    fixed_value DECIMAL(10, 3),    
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,

    date_create TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    date_update TIMESTAMPTZ,
    date_delete TIMESTAMPTZ,
    active BOOLEAN DEFAULT TRUE
);


CREATE TABLE membership (
    id_membership SERIAL PRIMARY KEY NOT NULL,
    name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    price DECIMAL(15,3) CHECK(price >= 0) DEFAULT 0 NOT NULL,
    duration_days INT CHECK(duration_days > 0) NOT NULL,
    id_tax INT REFERENCES tax(id_tax) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    id_discount INT REFERENCES discounts(id_discounts) ON DELETE RESTRICT ON UPDATE CASCADE,

    date_create TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    date_update TIMESTAMPTZ,
    date_delete TIMESTAMPTZ,
    
    active BOOLEAN DEFAULT TRUE
);


CREATE TABLE customer (
    id_customer BIGSERIAL PRIMARY KEY NOT NULL,
    name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    id_phone BIGINT REFERENCES phone(id_phone) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    address TEXT,

    date_create TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    date_update TIMESTAMPTZ,
    date_delete TIMESTAMPTZ,
    
    active BOOLEAN DEFAULT TRUE
);


CREATE TABLE customer_membership (
    id_customer_membership BIGSERIAL PRIMARY KEY NOT NULL,
    id_membership INT REFERENCES membership(id_membership) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    id_customer BEGIN REFERENCES customer(id_customer) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,

    active BOOLEAN DEFAULT TRUE  
);

CREATE TABLE payment_forms (
    id_payment_forms SERIAL PRIMARY KEY,
    form_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,

    active BOOLEAN DEFAULT TRUE
);


CREATE TYPE sale_status AS ENUM ('pending', 'completed', 'canceled');
CREATE SEQUENCE sale_id_sale_seq START 1;

CREATE TABLE sale (
    id_sale BIGINT PRIMARY KEY DEFAULT nextval('sale_id_sale_seq') NOT NULL,
    reference_code VARCHAR(20) UNIQUE DEFAULT 'VENTA-' || LPAD(nextval('sale_id_sale_seq')::text, 7, '0') NOT NULL, -- public code 
    id_customer BIGINT REFERENCES customer(id_customer) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    id_payment_forms INT REFERENCES payment_forms(id_payment_forms) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    sale_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    sub_total DECIMAL(15,3) CHECK(sub_total >= 0) DEFAULT 0 NOT NULL,
    taxt_total DECIMAL(15,3) CHECK(taxt_total >= 0) DEFAULT 0 NOT NULL,
    total DECIMAL(15,3) CHECK(total >= 0) DEFAULT 0 NOT NULL,
    status sale_status DEFAULT 'pending' NOT NULL,
    id_user BIGINT REFERENCES users(id_user) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,

    date_create TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    date_update TIMESTAMPTZ,
    date_delete TIMESTAMPTZ,
    
    active BOOLEAN DEFAULT TRUE
);


CREATE TABLE sale_detail (
    id_sale_detail BIGSERIAL PRIMARY KEY NOT NULL,
    id_sale BIGINT REFERENCES sale(id_sale) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    id_membership INT REFERENCES membership(id_membership) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    quantity INT CHECK(quantity > 0) NOT NULL,
    unit_price DECIMAL(15,3) CHECK(unit_price >= 0) DEFAULT 0 NOT NULL,
    id_discount INT REFERENCES discounts(id_discounts) ON DELETE RESTRICT ON UPDATE CASCADE,
    sub_total DECIMAL(15,3) CHECK(sub_total >= 0) DEFAULT 0 NOT NULL,
    taxt_rate DECIMAL(4,3) CHECK(taxt_rate >= 0 AND taxt_rate <= 100) DEFAULT 0 NOT NULL,

    date_create TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    date_update TIMESTAMPTZ,
    date_delete TIMESTAMPTZ,
    
    active BOOLEAN DEFAULT TRUE
);

----------------------------------------- CASH REGISTER MODEL -----------------------------------------
CREATE TABLE cash_register (
    id_cash_register SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL, 
    active BOOLEAN DEFAULT TRUE
);


CREATE TYPE cash_session_status AS ENUM ('open', 'closed');
CREATE TABLE cash_session (
    id_session BIGSERIAL PRIMARY KEY,
    id_cash_register INT REFERENCES cash_register(id_cash_register) NOT NULL,
    id_user BIGINT REFERENCES users(id_user) NOT NULL,
    
    opening_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    opening_balance DECIMAL(15,3) NOT NULL DEFAULT 0, 
    
    closing_date TIMESTAMPTZ,
    -- total generated in the session 
    expected_balance DECIMAL(15,3), -- calculated: opening_balance + sum of payments received - sum of payments given as change
    actual_balance DECIMAL(15,3),   -- what the cashier reports at closing 
    difference DECIMAL(15,3),       
    
    status cash_session_status DEFAULT 'open' NOT NULL,
    note TEXT
);


CREATE TABLE cash_session_detail (
    id_session_detail BIGSERIAL PRIMARY KEY,
    id_session BIGINT REFERENCES cash_session(id_session) ON DELETE CASCADE,
    id_payment_forms INT REFERENCES payment_forms(id_payment_forms),
    
    expected_amount DECIMAL(15,3) DEFAULT 0, -- Amount according to system records
    actual_amount DECIMAL(15,3) DEFAULT 0,   -- Amount declared by the cashier
    difference DECIMAL(15,3) DEFAULT 0,      -- Difference for each payment method
    
    UNIQUE(id_session, id_payment_forms)
);


CREATE TYPE cash_movement_type AS ENUM ('in', 'out');
CREATE TABLE cash_movement (
    id_movement BIGSERIAL PRIMARY KEY,
    id_session BIGINT REFERENCES cash_session(id_session) NOT NULL,
    type cash_movement_type NOT NULL, 
    amount DECIMAL(15,3) NOT NULL CHECK (amount > 0),
    description TEXT NOT NULL,
    movement_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE payment (
    id_payment BIGSERIAL PRIMARY KEY NOT NULL,
    id_sale BIGINT REFERENCES sale(id_sale) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    payment_date TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    id_session BIGINT REFERENCES cash_session(id_session) ON DELETE RESTRICT ON UPDATE CASCADE NOT NULL,
    amount DECIMAL(15,3) CHECK(amount >= 0) DEFAULT 0 NOT NULL,
    received_amount DECIMAL(15,3) CHECK(received_amount >= 0) DEFAULT 0 NOT NULL,
    change_amount DECIMAL(15,3) CHECK(change_amount >= 0) DEFAULT 0 NOT NULL,

    date_create TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    date_update TIMESTAMPTZ,
    date_delete TIMESTAMPTZ,
    
    active BOOLEAN DEFAULT TRUE
);