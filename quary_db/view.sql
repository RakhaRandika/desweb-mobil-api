-----view
CREATE VIEW view_laporan_penjualan AS
SELECT 
    t.id_transaksi,
    u.name AS nama_pelanggan,
    m.merk,
    m.tipe,
    m.tahun,
    m.harga,
    m.status_mobil,
    o.name AS nama_pemilik,
    t.tanggal_transaksi,
    t.total_harga
FROM transaksi t
JOIN users u ON t.id_user = u.id_user
JOIN mobil m ON t.id_mobil = m.id_mobil
JOIN users o ON m.id_user = o.id_user;

SELECT * FROM view_laporan_penjualan;



SELECT * FROM user_roles;
 















 ------procedure 
--  DELIMITER $$
-- CREATE PROCEDURE batalkan_transaksi (
--     IN p_id_transaksi INT
-- )
-- BEGIN
--     DECLARE v_id_mobil INT;

--     START TRANSACTION;

--     -- ambil mobil dari transaksi
--     SELECT id_mobil INTO v_id_mobil FROM transaksi WHERE id_transaksi = p_id_transaksi;

--     IF v_id_mobil IS NULL THEN
--         ROLLBACK;
--         SIGNAL SQLSTATE '45000'
--         SET MESSAGE_TEXT = 'Transaksi tidak ditemukan';
--     ELSE
--         -- hapus transaksi
--         DELETE FROM transaksi WHERE id_transaksi = p_id_transaksi;

--         -- mobil kembali tersedia
--         UPDATE mobil SET status_mobil = 'tersedia' WHERE id_mobil = v_id_mobil;

--         COMMIT;
--     END IF;
-- END$$
-- DELIMITER ;


-- DELIMITER $$

-- CREATE PROCEDURE batalkan_transaksi (
--     IN p_id_transaksi INT
-- )
-- BEGIN
--     DECLARE v_id_mobil INT;

--     -- Error handling: kalau ada error maka rollback
--     DECLARE EXIT HANDLER FOR SQLEXCEPTION
--     BEGIN
--         ROLLBACK;
--         SIGNAL SQLSTATE '45000'
--         SET MESSAGE_TEXT = 'Terjadi error saat membatalkan transaksi!';
--     END;

--     START TRANSACTION;

--     -- ambil mobil dari transaksi
--     SELECT id_mobil INTO v_id_mobil 
--     FROM transaksi 
--     WHERE id_transaksi = p_id_transaksi;

--     IF v_id_mobil IS NULL THEN
--         ROLLBACK;
--         SIGNAL SQLSTATE '45000'
--         SET MESSAGE_TEXT = 'Transaksi tidak ditemukan';
--     ELSE
--         -- hapus transaksi
--         DELETE FROM transaksi WHERE id_transaksi = p_id_transaksi;

--         -- mobil kembali tersedia
--         UPDATE mobil 
--         SET status_mobil = 'tersedia' 
--         WHERE id_mobil = v_id_mobil;

--         COMMIT;
--     END IF;
-- END$$

-- DELIMITER ;
