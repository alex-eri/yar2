-- name: create_tables1#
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

create table if not exists frame (
	id INTEGER primary key,
	layout TEXT,
	theme TEXT,
	colors JSON,
	page_home INTEGER,
	screensaver INTEGER,
	savetime INTEGER default 30,
	hometime INTEGER default 120,
	extra_css TEXT,
	touchmebutton TEXT default ' Коснитесь экрана '--,
	--FOREIGN KEY(page_home) REFERENCES page(id) ON DELETE SET NULL,
	--FOREIGN KEY(screensaver) REFERENCES page(id) ON DELETE SET NULL
);
create table if not exists page (
	id INTEGER primary key,
	icon text,
	title text,
	type text
);
create table if not exists simplepage (
	id INTEGER UNIQUE,
	richtext text,
	pages JSON,
	style json,
	FOREIGN KEY(id) REFERENCES page(id) ON DELETE CASCADE
);
create table if not exists pdfpage (
	id INTEGER UNIQUE,
	url text,
	FOREIGN KEY(id) REFERENCES page(id) ON DELETE CASCADE
);
create table if not exists iframepage (
	id INTEGER UNIQUE,
	url text,
	FOREIGN KEY(id) REFERENCES page(id) ON DELETE CASCADE
);
create table if not exists gallerypage (
	id INTEGER UNIQUE,
	urls JSON,
	FOREIGN KEY(id) REFERENCES page(id) ON DELETE CASCADE
);


create table if not exists videopage (
	id INTEGER UNIQUE,
	urls JSON,
	pages JSON,
	FOREIGN KEY(id) REFERENCES page(id) ON DELETE CASCADE
);
