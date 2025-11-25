----trg_duplicate_transaksi
-- DELIMITER $$

-- CREATE TRIGGER trg_duplicate_transaksi
-- BEFORE INSERT ON transaksi
-- FOR EACH ROW
-- BEGIN

--     IF EXISTS (
--         SELECT 1 
--         FROM transaksi 
--         WHERE id_mobil = NEW.id_mobil
--     ) THEN
--         SIGNAL SQLSTATE '45000'
--         SET MESSAGE_TEXT = 'Transaksi duplikat! Mobil ini sudah pernah dibeli.';
--     END IF;
-- END$$

DELIMITER ;

----trg_log_transaksi_admin
DELIMITER $$
CREATE TRIGGER trg_log_transaksi_admin
AFTER INSERT ON transaksi
FOR EACH ROW
BEGIN
    INSERT INTO log_admin (id_admin, aktivitas)
    VALUES (9, CONCAT('Transaksi baru ID ', NEW.id_transaksi,
                      ' oleh User ID ', NEW.id_user,
                      ' untuk Mobil ID ', NEW.id_mobil));
END$$
DELIMITER ;

----trg_log_update_mobil
DELIMITER $$
CREATE TRIGGER trg_log_update_mobil
AFTER UPDATE ON mobil
FOR EACH ROW
BEGIN
    IF OLD.status_mobil <> NEW.status_mobil THEN
        INSERT INTO log_admin (id_admin, aktivitas)
        VALUES (9, CONCAT('Status mobil ID ', NEW.id_mobil,
                          ' berubah dari ', OLD.status_mobil,
                          ' menjadi ', NEW.status_mobil));
    END IF;
END$$
DELIMITER ;

----procedure backup_log_admin
DELIMITER $$
CREATE PROCEDURE backup_log_admin (IN p_id_admin INT)
BEGIN
    INSERT INTO log_admin (id_admin, aktivitas)
    VALUES (p_id_admin, 'Backup data transaksi & mobil dilakukan');
END$$
DELIMITER ;

----trg_insert_transaksi_otomatis
DELIMITER $$
CREATE TRIGGER trg_insert_transaksi_otomatis
AFTER INSERT ON mobil
FOR EACH ROW
BEGIN
    -- Misalnya transaksi otomatis untuk "dummy pelanggan"
    INSERT INTO transaksi (id_user, id_mobil, tanggal_transaksi, total_harga)
    VALUES (1, NEW.id_mobil, CURDATE(), NEW.harga);
END$$
DELIMITER ;


------trg_log_insert_mobil
DELIMITER $$
CREATE TRIGGER trg_log_insert_mobil
AFTER INSERT ON mobil
FOR EACH ROW
BEGIN
    INSERT INTO log_admin (id_admin, aktivitas)
    VALUES (1, CONCAT('Mobil baru ditambahkan: ', NEW.merk, ' ', NEW.tipe));
END$$
DELIMITER ;






-----testing trigger
CALL backup_log_admin(9);
