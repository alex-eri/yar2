-- name: create_tables_pages#
PRAGMA foreign_keys = ON;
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
