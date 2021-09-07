-- name: frame_get^
select * from frame where id=:id;

-- name: frame_upsert<!
insert or replace into frame (id, layout, theme, colors, page_home, screensaver, savetime, hometime, touchmebutton, extra_css) values
(:id, :layout, :theme, :colors, :page_home, :screensaver, :savetime, :hometime, :touchmebutton, :extra_css);