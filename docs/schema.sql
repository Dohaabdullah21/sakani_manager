CREATE TABLE properties (
 id INTEGER PRIMARY KEY, floor_number INTEGER NOT NULL CHECK(floor_number>=0), apartment_number INTEGER NOT NULL CHECK(apartment_number>0),
 apartment_code TEXT NOT NULL UNIQUE CHECK(apartment_code = floor_number || '_' || apartment_number),
 furnishing_type TEXT NOT NULL CHECK(furnishing_type IN ('furnished','unfurnished')),
 status TEXT NOT NULL CHECK(status IN ('available','rented','maintenance')), rent_amount REAL NOT NULL CHECK(rent_amount>0),
 description TEXT, area_name TEXT NOT NULL CHECK(trim(area_name)<>''), owner_name TEXT NOT NULL CHECK(trim(owner_name)<>''), owner_phone TEXT NOT NULL CHECK(trim(owner_phone)<>''),
 created_at TEXT NOT NULL, updated_at TEXT NOT NULL, UNIQUE(floor_number, apartment_number)
);
-- statement
CREATE TABLE tenants (id INTEGER PRIMARY KEY, full_name TEXT NOT NULL CHECK(trim(full_name)<>''), phone TEXT NOT NULL CHECK(trim(phone)<>''), identity_number TEXT, address TEXT, notes TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
-- statement
CREATE TABLE contracts (id INTEGER PRIMARY KEY, property_id INTEGER NOT NULL REFERENCES properties(id) ON DELETE RESTRICT, tenant_id INTEGER NOT NULL REFERENCES tenants(id) ON DELETE RESTRICT, start_date TEXT NOT NULL, end_date TEXT NOT NULL CHECK(end_date>=start_date), rent_amount REAL NOT NULL CHECK(rent_amount>0), deposit_amount REAL NOT NULL DEFAULT 0 CHECK(deposit_amount>=0), deposit_paid REAL NOT NULL DEFAULT 0 CHECK(deposit_paid>=0), billing_cycle_days INTEGER NOT NULL DEFAULT 30 CHECK(billing_cycle_days=30), status TEXT NOT NULL CHECK(status IN ('active','completed','cancelled')), notes TEXT, closed_on TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL);
-- statement
CREATE UNIQUE INDEX one_active ON contracts(property_id) WHERE status='active';
-- statement
CREATE INDEX tenant_contract ON contracts(tenant_id);
-- statement
CREATE INDEX by_apartment ON contracts(property_id);
-- statement
CREATE TABLE payments (id INTEGER PRIMARY KEY, contract_id INTEGER NOT NULL REFERENCES contracts(id) ON DELETE RESTRICT,payment_type TEXT NOT NULL CHECK(payment_type IN ('rent','deposit','other')), payment_date TEXT NOT NULL,amount REAL NOT NULL CHECK(amount>0),payment_method TEXT NOT NULL CHECK(payment_method IN ('cash','bank','transfer')),reference_number TEXT CHECK(payment_method<>'cash' OR reference_number IS NULL),notes TEXT,created_at TEXT NOT NULL);
-- statement
CREATE INDEX contract_receipts ON payments(contract_id,payment_type,payment_date);
-- statement
CREATE TRIGGER valid_lease BEFORE INSERT ON contracts WHEN NEW.status='active' AND (SELECT status FROM properties WHERE id=NEW.property_id)<>'available' BEGIN SELECT RAISE(ABORT,'unavailable'); END;
-- statement
CREATE TRIGGER occupy AFTER INSERT ON contracts WHEN NEW.status='active' BEGIN UPDATE properties SET status='rented',updated_at=NEW.updated_at WHERE id=NEW.property_id; END;
-- statement
CREATE TRIGGER release AFTER UPDATE OF status ON contracts WHEN OLD.status='active' AND NEW.status<>'active' BEGIN UPDATE properties SET status='available',updated_at=NEW.updated_at WHERE id=NEW.property_id AND status<>'maintenance'; END;
-- statement
CREATE TRIGGER protect_occupancy BEFORE UPDATE OF status ON properties WHEN NEW.status='available' AND EXISTS(SELECT 1 FROM contracts WHERE property_id=NEW.id AND status='active') BEGIN SELECT RAISE(ABORT,'occupied'); END;
-- statement
CREATE TRIGGER deposit_total AFTER INSERT ON payments WHEN NEW.payment_type='deposit' BEGIN UPDATE contracts SET deposit_paid=deposit_paid+NEW.amount,updated_at=NEW.created_at WHERE id=NEW.contract_id; END;
