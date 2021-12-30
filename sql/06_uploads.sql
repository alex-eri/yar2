-- name: create_tables_uploads#
create table if not exists uploads (
	id INTEGER primary key,
	url text,
    path text,
    type text
);

-- name: upload_insert<!
insert into uploads(url,path,type) values (:url,:path,:type);