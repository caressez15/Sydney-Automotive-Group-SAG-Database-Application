-- changed to use the correct date format for PostgreSQL
SET datestyle = 'ISO, DMY'; 

DROP TABLE IF EXISTS Make CASCADE;
DROP TABLE IF EXISTS Model CASCADE;
DROP TABLE IF EXISTS Salesperson CASCADE;
DROP TABLE IF EXISTS Customer CASCADE;
DROP TABLE IF EXISTS CarSales CASCADE;

CREATE TABLE Salesperson (
    UserName VARCHAR(10) PRIMARY KEY,
    Password VARCHAR(20) NOT NULL,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
	UNIQUE(FirstName, LastName)
);

INSERT INTO Salesperson VALUES 
('jdoe', 'Pass1234', 'John', 'Doe'),
('brown', 'Passwxyz', 'Bob', 'Brown'),
('ksmith1', 'Pass5566', 'Karen', 'Smith');

CREATE TABLE Customer (
    CustomerID VARCHAR(10) PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Mobile VARCHAR(20) NOT NULL
);

INSERT INTO Customer VALUES 
('c001', 'David', 'Wilson', '4455667788'),
('c899', 'Eva', 'Taylor', '5566778899'),
('c199',  'Frank', 'Anderson', '6677889900'),
('c910', 'Grace', 'Thomas', '7788990011'),
('c002',  'Stan', 'Martinez', '8899001122'),
('c233', 'Laura', 'Roberts', '9900112233'),
('c123', 'Charlie', 'Davis', '7712340011'),
('c321', 'Jane', 'Smith', '9988990011'),
('c211', 'Alice', 'Johnson', '7712222221');

CREATE TABLE Make (
    MakeCode VARCHAR(5) PRIMARY KEY,
    MakeName VARCHAR(20) UNIQUE NOT NULL
);

INSERT INTO Make VALUES ('MB', 'Mercedes Benz');
INSERT INTO Make VALUES ('TOY', 'Toyota');
INSERT INTO Make VALUES ('VW', 'Volkswagen');
INSERT INTO Make VALUES ('LEX', 'Lexus');
INSERT INTO Make VALUES ('LR', 'Land Rover');

CREATE TABLE Model (
    ModelCode VARCHAR(10) PRIMARY KEY,
    ModelName VARCHAR(20) UNIQUE NOT NULL,
    MakeCode VARCHAR(10) NOT NULL,  
    FOREIGN KEY (MakeCode) REFERENCES Make(MakeCode)
);

INSERT INTO Model (ModelCode, ModelName, MakeCode) VALUES
('aclass', 'A Class', 'MB'),
('cclass', 'C Class', 'MB'),
('eclass', 'E Class', 'MB'),
('camry', 'Camry', 'TOY'),
('corolla', 'Corolla', 'TOY'),
('rav4', 'RAV4', 'TOY'),
('defender', 'Defender', 'LR'),
('rangerover', 'Range Rover', 'LR'),
('discosport', 'Discovery Sport', 'LR'),
('golf', 'Golf', 'VW'),
('passat', 'Passat', 'VW'),
('troc', 'T Roc', 'VW'),
('ux', 'UX', 'LEX'),
('gx', 'GX', 'LEX'),
('nx', 'NX', 'LEX');

CREATE TABLE CarSales (
  CarSaleID SERIAL primary key,
  MakeCode VARCHAR(10) NOT NULL REFERENCES Make(MakeCode),
  ModelCode VARCHAR(10) NOT NULL REFERENCES Model(ModelCode),
  BuiltYear INTEGER NOT NULL CHECK (BuiltYear BETWEEN 1950 AND EXTRACT(YEAR FROM CURRENT_DATE)),
  Odometer INTEGER NOT NULL,
  Price Decimal(10,2) NOT NULL,
  IsSold Boolean NOT NULL,
  BuyerID VARCHAR(10) REFERENCES Customer,
  SalespersonID VARCHAR(10) REFERENCES Salesperson,
  SaleDate Date
);

INSERT INTO CarSales (MakeCode, ModelCode, BuiltYear, Odometer, Price, IsSold, BuyerID, SalespersonID, SaleDate) VALUES
('MB', 'cclass', 2020, 64210, 72000.00, TRUE, 'c001', 'jdoe', '01/03/2024'),
('MB', 'eclass', 2019, 31210, 89000.00, FALSE, NULL, NULL, NULL),
('TOY', 'camry', 2021, 98200, 37200.00, TRUE, 'c123', 'brown', '07/12/2023'),
('TOY', 'corolla', 2022, 65000, 35000.00, TRUE, 'c910', 'jdoe', '21/09/2024'),
('LR', 'defender', 2018, 115000, 97000.00, FALSE, NULL, NULL, NULL),
('VW', 'golf', 2023, 22000, 33000.00, TRUE, 'c233', 'jdoe', '06/11/2023'),
('LEX', 'nx', 2020, 67000, 79000.00, TRUE, 'c321', 'brown', '01/01/2025'),
('LR', 'discosport', 2021, 43080, 85000.00, TRUE, 'c211', 'ksmith1', '27/01/2021'),
('TOY', 'rav4', 2019, 92900, 48000.00, FALSE, NULL, NULL, NULL),
('MB', 'aclass', 2022, 47000, 57000.00, TRUE, 'c199', 'jdoe', '01/03/2025'),
('LEX', 'ux', 2023, 23000, 70000.00, TRUE, 'c899', 'brown', '01/01/2023'),
('VW', 'passat', 2020, 63720, 42000.00, FALSE, NULL, NULL, NULL),
('MB', 'eclass', 2021, 12000, 155000.00, TRUE, 'c002', 'ksmith1', '01/10/2024'),
('LR', 'rangerover', 2017, 60000, 128000.00, FALSE, NULL, NULL, NULL),
('TOY', 'camry', 2025, 10, 49995.00, FALSE, NULL, NULL, NULL),
('LR', 'discosport', 2022, 53000, 89900.00, FALSE, NULL, NULL, NULL),
('MB', 'cclass', 2023, 55000, 82100.00, FALSE, NULL, NULL, NULL),
('MB', 'aclass', 2025, 5, 78000.00, FALSE, NULL, NULL, NULL),
('MB', 'aclass', 2015, 8912, 12000.00, TRUE, 'c199', 'jdoe', '11/03/2020'),
('TOY', 'camry', 2024, 21000, 42000.00, FALSE, NULL, NULL, NULL),
('LEX', 'gx', 2025, 6, 128085.00, FALSE, NULL, NULL, NULL),
('MB', 'eclass', 2019, 99220, 105000.00, FALSE, NULL, NULL, NULL),
('VW', 'golf', 2023, 53849, 43000.00, FALSE, NULL, NULL, NULL),
('MB', 'cclass', 2022, 89200, 62000.00, FALSE, NULL, NULL, NULL);


-- ADD CARSALE FUNCTION
CREATE OR REPLACE FUNCTION add_carsale_func(
    in_make VARCHAR,
    in_model VARCHAR,
    in_builtyear INTEGER,
    in_odometer INTEGER,
    in_price DECIMAL
) RETURNS BOOLEAN AS $$
DECLARE
    v_makecode VARCHAR;
    v_modelcode VARCHAR;
    current_year INTEGER;
BEGIN
    -- check Make and Model
    SELECT MakeCode INTO v_makecode FROM Make WHERE LOWER(MakeName) = LOWER(in_make);
    IF v_makecode IS NULL THEN
        RETURN FALSE;
    END IF;

    SELECT ModelCode INTO v_modelcode FROM Model WHERE LOWER(ModelName) = LOWER(in_model) AND MakeCode = v_makecode;
    IF v_modelcode IS NULL THEN
        RETURN FALSE;
    END IF;

    -- check BuiltYear, Odometer and Price
    SELECT EXTRACT(YEAR FROM CURRENT_DATE) INTO current_year;
    IF in_builtyear < 1950 OR in_builtyear > current_year THEN
        RETURN FALSE;
    END IF;
    IF in_odometer < 0 OR in_price <= 0 THEN
        RETURN FALSE;
    END IF;

    -- insert into CarSales
    INSERT INTO CarSales (MakeCode, ModelCode, BuiltYear, Odometer, Price, IsSold)
    VALUES (v_makecode, v_modelcode, in_builtyear, in_odometer, in_price, FALSE);

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql;


-- UPDATE CARSALE FUNCTION
CREATE OR REPLACE FUNCTION update_carsale_func(
    in_carsaleid INTEGER,
    in_customer VARCHAR,
    in_salesperson VARCHAR,
    in_saledate DATE
) RETURNS BOOLEAN AS $$
DECLARE
    v_customerid VARCHAR;
    v_salespersonid VARCHAR;
    v_issold BOOLEAN;
BEGIN
    -- check CarSaleID
    SELECT IsSold INTO v_issold FROM CarSales WHERE CarSaleID = in_carsaleid;
    IF v_issold IS NULL OR v_issold = TRUE THEN
        RETURN FALSE;
    END IF;

    -- check Buyer (CustomerID, case-insensitive)
    SELECT CustomerID INTO v_customerid FROM Customer WHERE LOWER(CustomerID) = LOWER(in_customer);
    IF v_customerid IS NULL THEN
        RETURN FALSE;
    END IF;

    -- check Salesperson (UserName, case-insensitive)
    SELECT UserName INTO v_salespersonid FROM Salesperson WHERE LOWER(UserName) = LOWER(in_salesperson);
    IF v_salespersonid IS NULL THEN
        RETURN FALSE;
    END IF;

    -- check SaleDate (not in the future)
    IF in_saledate > CURRENT_DATE THEN
        RETURN FALSE;
    END IF;

    -- update CarSales
    UPDATE CarSales
    SET BuyerID = v_customerid,
        SalespersonID = v_salespersonid,
        SaleDate = in_saledate,
        IsSold = TRUE
    WHERE CarSaleID = in_carsaleid;

    RETURN TRUE;
END;
$$ LANGUAGE plpgsql;

--Summary function
CREATE OR REPLACE FUNCTION get_car_sales_summary()
RETURNS TABLE(
    make             VARCHAR,
    model            VARCHAR,
    availableUnits   INTEGER,
    soldUnits        INTEGER,
    soldTotalPrices  NUMERIC,
    lastPurchaseAt   TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        mk.MakeName,
        md.ModelName,
        (COUNT(*) FILTER (WHERE NOT cs.IsSold))::INTEGER,
        (COUNT(*) FILTER (WHERE cs.IsSold))::INTEGER,
        COALESCE(SUM(cs.Price) FILTER (WHERE cs.IsSold), 0),
        CASE 
            WHEN MAX(cs.SaleDate) FILTER (WHERE cs.IsSold) IS NULL THEN ''
            ELSE TO_CHAR(MAX(cs.SaleDate) FILTER (WHERE cs.IsSold), 'DD-MM-YYYY')
        END
    FROM CarSales cs
    JOIN Make  mk ON cs.MakeCode  = mk.MakeCode
    JOIN Model md ON cs.ModelCode = md.ModelCode
    GROUP BY mk.MakeName, md.ModelName
    ORDER BY mk.MakeName, md.ModelName;
END;
$$ LANGUAGE plpgsql;


--Find function
CREATE OR REPLACE FUNCTION find_car_sales(search_string VARCHAR)
RETURNS TABLE(
    carsale_id   INTEGER,
    make         VARCHAR,
    model        VARCHAR,
    "builtYear"  INTEGER,
    odometer     INTEGER,
    price        NUMERIC,
    "isSold"     TEXT,
    sale_date    TEXT,
    buyer        TEXT,
    salesperson  TEXT
) AS $$
BEGIN
    search_string := COALESCE(search_string, '');

    IF EXISTS (SELECT 1 FROM Salesperson WHERE LOWER(UserName) = LOWER(search_string)) THEN
        RETURN QUERY
        SELECT
            cs.CarSaleID   AS carsale_id,
            mk.MakeName    AS make,
            md.ModelName   AS model,
            cs.BuiltYear   AS "builtYear",
            cs.Odometer    AS odometer,
            cs.Price       AS price,
            CASE WHEN cs.IsSold THEN 'True' ELSE 'False' END AS "isSold",
            COALESCE(TO_CHAR(cs.SaleDate, 'DD-MM-YYYY'), '') AS sale_date,
            COALESCE(c.FirstName || ' ' || c.LastName, '') AS buyer,
            COALESCE(s.FirstName || ' ' || s.LastName, '') AS salesperson
        FROM CarSales cs
        JOIN Make mk    ON cs.MakeCode  = mk.MakeCode
        JOIN Model md   ON cs.ModelCode = md.ModelCode
        LEFT JOIN Customer c      ON cs.BuyerID       = c.CustomerID
        LEFT JOIN Salesperson s   ON cs.SalespersonID = s.UserName
        WHERE LOWER(cs.SalespersonID) = LOWER(search_string)
        ORDER BY
            cs.IsSold ASC,
            COALESCE(cs.SaleDate, '9999-12-31') ASC,
            mk.MakeName ASC,
            md.ModelName ASC;
        RETURN;
    END IF;

    RETURN QUERY
    SELECT
        cs.CarSaleID   AS carsale_id,
        mk.MakeName    AS make,
        md.ModelName   AS model,
        cs.BuiltYear   AS "builtYear",
        cs.Odometer    AS odometer,
        cs.Price       AS price,
        CASE WHEN cs.IsSold THEN 'True' ELSE 'False' END AS "isSold",
        COALESCE(TO_CHAR(cs.SaleDate, 'DD-MM-YYYY'), '') AS sale_date,
        COALESCE(c.FirstName || ' ' || c.LastName, '') AS buyer,
        COALESCE(s.FirstName || ' ' || s.LastName, '') AS salesperson
    FROM CarSales cs
    JOIN Make mk    ON cs.MakeCode  = mk.MakeCode
    JOIN Model md   ON cs.ModelCode = md.ModelCode
    LEFT JOIN Customer c      ON cs.BuyerID       = c.CustomerID
    LEFT JOIN Salesperson s   ON cs.SalespersonID = s.UserName
    WHERE (
        LOWER(mk.MakeName)          LIKE LOWER('%' || search_string || '%')
     OR LOWER(md.ModelName)        LIKE LOWER('%' || search_string || '%')
     OR LOWER(c.FirstName || ' ' || c.LastName) LIKE LOWER('%' || search_string || '%')
     OR LOWER(s.FirstName || ' ' || s.LastName) LIKE LOWER('%' || search_string || '%')
    )
    AND (
        cs.IsSold = FALSE
        OR cs.SaleDate >= CURRENT_DATE - INTERVAL '3 years'
    )
    ORDER BY
        cs.IsSold ASC,
        COALESCE(cs.SaleDate, '9999-12-31') ASC,
        mk.MakeName ASC,
        md.ModelName ASC;
END;
$$ LANGUAGE plpgsql;
