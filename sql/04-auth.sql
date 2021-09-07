-- name: create_table_auth#
create table if not exists auth (
	id INTEGER primary key,
	username text,
	password text
);
insert OR IGNORE INTO auth (id, username, password) VALUES (1, "admin", "d033e22ae348aeb5660fc2140aec35850c4da997");


-- name: check_auth$
SELECT id from auth WHERE username=:username and password=:password;

-- name: change_auth$
INSERT OR REPLACE into auth (id, username, password) values (:id, :username, :password);

-- name: user_get^
SELECT username from auth WHERE id=:id;