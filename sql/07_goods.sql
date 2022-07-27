-- name: create_tables_goods#
create table if not exists good (
    id INTEGER UNIQUE,
    description text,
    price numeric,
    enabled BOOLEAN DEFAULT true,
    good_type text, -- category, weight, piece, service
    fid text,
    barcode text,
    code text,
    children JSON DEFAULT '[]',
    options JSON DEFAULT '[]',
    PRIMARY KEY("id"),
    FOREIGN KEY(id) REFERENCES page(id) ON DELETE CASCADE
);

create table if not EXISTS good_specifications (
    id INTEGER,
    spec text,
    value JSON,
    PRIMARY KEY("id"),
    FOREIGN KEY(id) REFERENCES good(id) ON DELETE CASCADE
);

create table if not exists good_good_category (
    good INTEGER,
    category INTEGER,
    FOREIGN KEY(good) REFERENCES good(id) ON DELETE CASCADE,
    FOREIGN KEY(category) REFERENCES good(id) ON DELETE CASCADE,
    UNIQUE(good, category) ON CONFLICT REPLACE
);

create table if not exists warehouse (
    good INTEGER UNIQUE,
    stock numeric,
    FOREIGN KEY(good) REFERENCES good(id) ON DELETE CASCADE
);

create table if not EXISTS reciept(
    id INTEGER primary key,
    created DATETIME DEFAULT (datetime('now')),
    goods JSON DEFAULT '[]',
    payments JSON DEFAULT '[]',
    fiscal JSON DEFAULT '[]',
    debit NUNERIC DEFAULT 0,
    credit NUNERIC DEFAULT 0
);

create table if not EXISTS warehouse_reg(
    good INTEGER,
    count numeric,
    doctype text,
    doc INTEGER,
    FOREIGN KEY(good) REFERENCES good(id)
);


create TRIGGER if not EXISTS warehouse_reg_insert AFTER INSERT on warehouse_reg BEGIN 
    insert OR IGNORE into warehouse (good,stock) values ( NEW.good, 0);
    update warehouse set stock=stock+NEW.count where good=NEW.good;
end;


-- name: checkout_upsert<!
insert or replace into reciept (id, goods, debit) values ( :id, :goods, :debit) ;

-- name: checkgood_upsert<!
update reciept SET (goods, debit) = (:goods, :debit) WHERE id = :id ;

-- name: payment_upsert<!
update reciept SET (payments, credit) = (:payments, :credit) WHERE id = :id ;

-- name: fiscal_upsert<!
update reciept SET (fiscal) = (:fiscal) WHERE id = :id ;

-- name: good_list
select * from good INNER JOIN page on page.id = good.id;

-- name: good_get^
select * from good INNER JOIN page on page.id = good.id where good.id=:id;


-- name: reciept_get^
select * from reciept where id = :id ;

-- category, weight, piece, service


-- name: good_insert<!
insert or ignore into good (
    id, description, price, enabled, good_type, fid, barcode, code, children
  ) values ( 
    :id, :description, :price, :enabled, :good_type, :fid, :barcode, :code, :children
  )

-- name: good_update<!
UPDATE good SET (
    description, price, enabled, good_type, fid, barcode, code, children, options
  ) = ( 
    :description, :price, :enabled, :good_type, :fid, :barcode, :code, :children, :options
) WHERE id=:id;

-- #name: good_upsert<!
-- insert into good (
--    id, description, price, enabled, good_type, fid, barcode, code, children
--  ) values ( 
--    :id, :description, :price, :enabled, :good_type, :fid, :barcode, :code, :children
--  ) on CONFLICT do UPDATE SET (
--    description, price, enabled, good_type, fid, barcode, code, children
--  ) = ( 
--    :description, :price, :enabled, :good_type, :fid, :barcode, :code, :children
-- );

-- name: good_remove
DELETE FROM page WHERE id = :id;


-- name: goodenable_upsert<!
UPDATE good SET enabled=:enabled WHERE id=:id;



-- name: goodcategory_upsert^
INSERT OR IGNORE INTO good_good_category (good, category) VALUES (:good, :category);

-- name: goodcategory_list
select * from good_good_category 
INNER JOIN good ON good_good_category.good = good.id 
INNER JOIN page on page.id = good.id 
where category=:id and enabled=true;


-- name: shift_list
select * from reciept ORDER by created DESC limit 1000;



-- name: saveoptions_upsert<!
UPDATE good SET options=:options WHERE id=:id;


