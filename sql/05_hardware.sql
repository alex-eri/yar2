-- name: create_tables_kiosk#
PRAGMA foreign_keys = ON;
create table if not exists hardware (
	id INTEGER primary key,
	serial TEXT UNIQUE,
	hwkey TEXT,
	monitor_rotation TEXT,
	touch_rotation TEXT,
	touch_name TEXT,
	touch_matrix TEXT DEFAULT "1 0 0 0 1 0 0 0 1"
	);
	
-- name: create_tables_frame#
create table if not exists frame (
	id INTEGER UNIQUE,
	layout TEXT,
	theme TEXT,
	colors JSON,
	page_home INTEGER,
	screensaver INTEGER,
	savetime INTEGER default 0,
	hometime INTEGER default 300,
	extra_css TEXT,
	touchmebutton TEXT default ' Коснитесь экрана '--,
	--FOREIGN KEY(page_home) REFERENCES page(id) ON DELETE SET NULL,
	--FOREIGN KEY(screensaver) REFERENCES page(id) ON DELETE SET NULL
);

-- name: create_tables_peripheral#

create table if not EXISTS peripheral (
    id INTEGER primary key,
	hid INTEGER,
	type text,
	driver text,
	options json DEFAULT '{}',
	FOREIGN KEY(hid) REFERENCES hardware(id) ON DELETE CASCADE
);

-- INSERT into peripheral (id,type,driver,options) VALUES (1,'printer','atolkkt','{}');
-- INSERT into peripheral (id,type,driver,options) VALUES (1,'printer','atolkkt','{}');
-- INSERT into peripheral (id,type,driver,options) VALUES (1,'fiscal','atolkkt','{}');
-- INSERT into peripheral (id,type,driver,options) VALUES (1,'acquiring','sb_pilot','{}');
-- INSERT into peripheral (id,type,driver,options) VALUES (1,'cash','cashcode','{}');

-- name: hardware_insert<!
INSERT or IGNORE into hardware (serial) values (:serial);

-- name: frame_insert<!
INSERT or IGNORE into frame (id) values (:id);

-- name: hardware_serial$
select id from hardware where serial=:serial;


-- name: hardware_get^
select * from hardware where id=:id;

-- name: hardware_upsert<!
insert or replace into hardware 
  (id, serial, hwkey, monitor_rotation,touch_rotation,touch_matrix, touch_name)
  values (:id, :serial, :hwkey, :monitor_rotation,:touch_rotation,:touch_matrix, :touch_name);


-- name: peripheral_list
select * from peripheral WHERE hid=:hid;

-- name: peripheral_get^
select * from peripheral WHERE id=:id;

-- name: peripheral_remove
DELETE FROM peripheral WHERE rowid = :id;

-- name: peripheral_insert<!
INSERT or ignore into peripheral(hid,type,driver,options) VALUES (:hid,:type,:driver,:settings);

-- name: peripheral_update<!
update peripheral set (hid,type,driver,options) = (:hid,:type,:driver,:settings) WHERE id=:id;
