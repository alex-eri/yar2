-- name: hardware_list
select * from hardware;

-- name: frame_list
select * from frame;

-- name: page_list
select * from page;

-- name: contentpage_list
select * from page where type !='good';

-- name: iframepage_list
select * from iframepage;