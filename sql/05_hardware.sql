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
	id INTEGER,
	type text,
	driver text,
	options json,
	FOREIGN KEY(id) REFERENCES hardware(id) ON DELETE CASCADE
);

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


-- name: peripheral_get
select rowid, * from peripheral WHERE id=:id;