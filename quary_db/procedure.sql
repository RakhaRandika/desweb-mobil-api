DELIMITER $$

CREATE PROCEDURE membeli_mobil (
    IN p_id_pelanggan INT,
    IN p_id_mobil INT,
    IN p_jumlah INT
)
BEGIN
    DECLARE v_harga DECIMAL(15,2);
    DECLARE v_total DECIMAL(15,2);
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Terjadi kesalahan, transaksi dibatalkan' AS pesan;
    END;

    START TRANSACTION;
    SELECT harga, status_mobil INTO v_harga, v_status
    FROM mobil
    WHERE id_mobil = p_id_mobil
    FOR UPDATE;
    IF v_harga IS NULL THEN
        ROLLBACK;
        SELECT 'Mobil tidak ditemukan' AS pesan;
    ELSEIF v_status != 'tersedia' THEN
        ROLLBACK;
        SELECT 'Mobil sudah terjual atau tidak tersedia' AS pesan;
    ELSE
        SET v_total = v_harga * p_jumlah;
        INSERT INTO transaksi (id_user, id_mobil, tanggal_transaksi, total_harga)
        VALUES (p_id_pelanggan, p_id_mobil, CURDATE(), v_total);
        UPDATE mobil
        SET status_mobil = 'terjual'
        WHERE id_mobil = p_id_mobil;

        COMMIT;

        SELECT 
            'Pembelian berhasil' AS pesan,
            LAST_INSERT_ID() AS id_transaksi,
            v_total AS total_transaksi;
    END IF;
END

DELIMITER ;





----procedure tambah_mobil
DELIMITER $$

CREATE PROCEDURE tambah_mobil (
    IN p_id_pemilik INT,
    IN p_merk VARCHAR(50),
    IN p_tipe VARCHAR(50),
    IN p_tahun INT,
    IN p_harga DECIMAL(15,2),
    IN p_deskripsi TEXT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Gagal menambahkan mobil. Transaksi dibatalkan.' AS pesan;
    END;

    START TRANSACTION;

    INSERT INTO mobil (id_user, merk, tipe, tahun, harga, deskripsi, status_mobil)
    VALUES (p_id_pemilik, p_merk, p_tipe, p_tahun, p_harga, p_deskripsi, 'tersedia');

    COMMIT;

    SELECT 'Mobil berhasil ditambahkan' AS pesan;
END

DELIMITER ;




----procedure backup_log_admin
DELIMITER $$

CREATE PROCEDURE backup_log_admin (IN p_id_admin INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Gagal mencatat log admin. Transaksi dibatalkan.' AS pesan;
    END;

    START TRANSACTION;

    INSERT INTO log_admin (id_admin, aktivitas)
    VALUES (p_id_admin, 'Backup data transaksi & mobil dilakukan');

    COMMIT;

    SELECT 'Backup log admin berhasil' AS pesan;
END

DELIMITER $$

CREATE PROCEDURE melihat_daftar_mobil_terjual()
BEGIN
    -- Handler untuk error SQL
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Terjadi kesalahan saat mengambil daftar mobil terjual, transaksi dibatalkan.' AS pesan;
    END;

    START TRANSACTION;

    SELECT 
        m.id_mobil,
        m.merk,
        m.tipe,
        m.tahun,
        m.harga,
        m.status_mobil,
        o.name AS nama_pemilik,
        u.name AS nama_pelanggan,
        t.tanggal_transaksi,
        t.total_harga
    FROM mobil m
    JOIN transaksi t ON m.id_mobil = t.id_mobil
    JOIN users u ON t.id_user = u.id_user     -- pembeli
    JOIN users o ON m.id_user = o.id_user     -- pemilik
    WHERE m.status_mobil = 'terjual'
    ORDER BY t.tanggal_transaksi DESC;

    COMMIT;
    SELECT 'Daftar mobil terjual berhasil ditampilkan.' AS pesan;
END

DELIMITER ;





-----procedure tampilkan_laporan_penjualan
DELIMITER $$

CREATE PROCEDURE tampilkan_laporan_penjualan()
BEGIN
    SELECT * FROM view_laporan_penjualan
    ORDER BY tanggal_transaksi DESC;
END$$
--lihat_daftar_mobil_tersedia
DELIMITER $$

CREATE PROCEDURE lihat_daftar_mobil_tersedia()
BEGIN
    -- Handler untuk error SQL
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Terjadi kesalahan saat menampilkan mobil tersedia, transaksi dibatalkan.' AS pesan;
    END;

    START TRANSACTION;

    SELECT 
        id_mobil,
        merk,
        tipe,
        tahun,
        harga,
        deskripsi,
        status_mobil,
        stok
    FROM mobil
    WHERE status_mobil = 'tersedia'
    ORDER BY tahun DESC;

    COMMIT;
    SELECT 'Daftar mobil tersedia berhasil ditampilkan.' AS pesan;
END

DELIMITER ;

------procedure lihat_riwayat_pembelian
CREATE PROCEDURE lihat_riwayat_pembelian(IN p_id_user INT)
BEGIN
    SELECT 
        t.id_transaksi,
        m.merk,
        m.tipe,
        t.tanggal_transaksi,
        t.total_harga
    FROM transaksi t
    JOIN mobil m ON t.id_mobil = m.id_mobil
    WHERE t.id_user = p_id_user
    ORDER BY t.tanggal_transaksi DESC;
END;
DELIMITER ;
------procedure lihat_mobil_pemilik
DELIMITER $$
CREATE PROCEDURE lihat_mobil_pemilik(IN p_id_user INT)
BEGIN
    SELECT * FROM mobil WHERE id_user = p_id_user;
END
DELIMITER ;
------procedure lihat_log_aktivitas
DELIMITER $$
CREATE PROCEDURE lihat_log_aktivitas()
BEGIN
    SELECT * FROM log_admin ORDER BY waktu DESC;
END;
DELIMITER $$


----procedure update_status_mobil
DELIMITER $$

CREATE PROCEDURE update_status_mobil(
    IN p_id_mobil INT,
    IN p_status VARCHAR(20)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Gagal mengupdate status mobil. Transaksi dibatalkan.' AS pesan;
    END;

    START TRANSACTION;

    UPDATE mobil
    SET status_mobil = p_status
    WHERE id_mobil = p_id_mobil;

    COMMIT;

    SELECT CONCAT('Status mobil berhasil diperbarui menjadi: ', p_status) AS pesan;
END

DELIMITER ;


DELIMITER $$

------procedure lihat_total_belanja_pelanggan
CREATE PROCEDURE lihat_total_belanja_pelanggan(
    IN p_id_user INT
)
BEGIN
    DECLARE v_total DECIMAL(15,2);
    SELECT 
        IFNULL(SUM(total_harga), 0) 
    INTO v_total
    FROM transaksi
    WHERE id_user = p_id_user;

    SELECT 
        u.name AS nama_pelanggan,
        v_total AS total_belanja
    FROM users u
    WHERE u.id_user = p_id_user;
END $$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE melihat_laporan_penjualan()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Terjadi kesalahan saat mengambil laporan penjualan. Transaksi dibatalkan.' AS pesan;
    END;

    START TRANSACTION;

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
    JOIN users o ON m.id_user = o.id_user
    WHERE m.status_mobil = 'terjual'
    ORDER BY t.tanggal_transaksi DESC;

    COMMIT;
    SELECT 'Laporan penjualan berhasil ditampilkan.' AS pesan;
END

DELIMITER ;
---hapsus_mobil
DELIMITER $$

CREATE PROCEDURE hapus_mobil (IN p_id_mobil INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Gagal menghapus mobil' AS pesan;
    END;
    
    START TRANSACTION;
    
    -- Hapus mobil berdasarkan ID
    DELETE FROM mobil WHERE id = p_id_mobil;
    
    COMMIT;
    SELECT 'Mobil berhasil dihapus' AS pesan;
END

DELIMITER ;



-------procedure buat_tampilkan_view_laporan_penjualan
DELIMITER $$
CREATE PROCEDURE buat_tampilkan_view_laporan_penjualan()
BEGIN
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
END$$
DELIMITER ;

DELIMITER $$

CREATE PROCEDURE lihat_detail_mobil(IN p_id_mobil INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT CONCAT('Terjadi kesalahan saat mengambil detail mobil ID: ', p_id_mobil, '. Transaksi dibatalkan.') AS pesan;
    END;

    START TRANSACTION;

    SELECT * 
    FROM mobil 
    WHERE id_mobil = p_id_mobil;

    COMMIT;
    SELECT CONCAT('Detail mobil ID ', p_id_mobil, ' berhasil ditampilkan.') AS pesan;
END

DELIMITER ;


DELIMITER $$

CREATE PROCEDURE lihat_riwayat_pembelian(IN p_id_user INT)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT CONCAT('Terjadi kesalahan saat menampilkan riwayat pembelian user ID: ', p_id_user, '. Transaksi dibatalkan.') AS pesan;
    END;

    START TRANSACTION;

    SELECT 
        t.id_transaksi,
        m.merk,
        m.tipe,
        t.tanggal_transaksi,
        t.total_harga
    FROM transaksi t
    JOIN mobil m ON t.id_mobil = m.id_mobil
    WHERE t.id_user = p_id_user
    ORDER BY t.tanggal_transaksi DESC;

    COMMIT;
    SELECT CONCAT('Riwayat pembelian user ID ', p_id_user, ' berhasil ditampilkan.') AS pesan;
END

DELIMITER ;


DELIMITER $$

CREATE PROCEDURE lihat_log_aktivitas()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Terjadi kesalahan saat menampilkan log aktivitas. Transaksi dibatalkan.' AS pesan;
    END;

    START TRANSACTION;

    SELECT * 
    FROM log_admin 
    ORDER BY waktu DESC;

    COMMIT;
    SELECT 'Log aktivitas admin berhasil ditampilkan.' AS pesan;
END

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE tampilkan_laporan_penjualan()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Terjadi kesalahan saat menampilkan view laporan penjualan. Transaksi dibatalkan.' AS pesan;
    END;

    START TRANSACTION;

    SELECT * 
    FROM view_laporan_penjualan
    ORDER BY tanggal_transaksi DESC;

    COMMIT;
    SELECT 'View laporan penjualan berhasil ditampilkan.' AS pesan;
END

DELIMITER ;






-----RUN TESTING PROCEDURE
CALL buat_transaksi(1, 1);
CALL buat_transaksi (4, 7);

CALL update_user_data(2, 'Budi Santoso', 'budi@example.com', 'Jl. Merdeka No. 2');
CALL lihat_log_aktivitas();
SELECT * FROM transaksi;
SELECT * FROM mobil;


CALL backup_log_admin(9);

CALL tambah_mobil(6, 'Sigra', 'Daihatsu', 2020, 200000000, 'Mobil keluarga yang nyaman dan irit bahan bakar');
SELECT * FROM user_roles


CALL tampilkan_laporan_penjualan();

CALL backup_log_admin(9);

CALL lihat_detail_mobil(3);

CALL melihat_daftar_mobil_terjual();
CALL lihat_daftar_mobil_tersedia

CALL melihat_laporan_penjualan();

SELECT * FROM mobil

CALL membeli_mobil(3, 2, 1);

SELECT * FROM mobil;

SELECT * FROM transaksi;