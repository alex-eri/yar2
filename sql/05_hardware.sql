-- name: hardware_insert<!
INSERT or IGNORE into hardware (serial) values (:serial);

-- name: hardware_serial$
select id from hardware where serial=:serial;


-- name: hardware_get^
select * from hardware where id=:id;

-- name: hardware_upsert<!
insert or replace into hardware 
  (id, serial, hwkey, monitor_rotation,touch_rotation,touch_matrix, touch_name)
  values (:id, :serial, :hwkey, :monitor_rotation,:touch_rotation,:touch_matrix, :touch_name);
