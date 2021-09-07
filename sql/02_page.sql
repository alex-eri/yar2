-- name: page_insert<!
insert into page(icon, title, type) values (:icon, :title, :type);

-- name: page_get^
select * from page where id=:id;

-- name: page_update<!
update page set icon=:icon, title=:title, type=:type where id=:id;

-- name: page_upsert<!
insert or replace into page (id, icon, title, type) values
( :id, :icon, :title, :type);

-- name: page_remove
DELETE FROM page WHERE id = :id;

-- name: simplepage_get^
select * from simplepage where id=:id;

-- name: simplepage_upsert<!
insert or replace into simplepage (id, richtext, pages, style) values
(:id, :richtext, :pages, :style);

-- name: pdfpage_get^
select * from pdfpage where id=:id;

-- name: pdfpage_upsert<!
insert or replace into pdfpage (id, url) values
(:id, :url);

-- name: iframepage_get^
select * from iframepage where id=:id;

-- name: iframepage_upsert<!
insert or replace into iframepage (id, url) values
(:id, :url);

-- name: gallerypage_get^
select * from gallerypage where id=:id;

-- name: gallerypage_upsert<!
insert or replace into gallerypage (id, urls) values
( :id, :urls);

-- name: videopage_get^
select * from videopage where id=:id;

-- name: videopage_upsert<!
insert or replace into videopage (id, urls, pages) values
( :id, :urls, :pages);

