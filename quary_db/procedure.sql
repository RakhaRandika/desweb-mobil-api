DELIMITER $$

CREATE PROCEDURE register_pelanggan (
    IN p_name VARCHAR(50),
    IN p_email VARCHAR(50),
    IN p_password VARCHAR(50),
    IN p_no_telp VARCHAR(20),
    IN p_alamat VARCHAR(100)
)
BEGIN
    DECLARE v_user_id INT;
    DECLARE v_email_exists INT;
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Gagal melakukan registrasi.' AS pesan, FALSE AS success;
    END;

    START TRANSACTION;
    
    SELECT COUNT(*) INTO v_email_exists 
    FROM users 
    WHERE email = p_email;
    
    IF v_email_exists > 0 THEN
        ROLLBACK;
        SELECT 'Email sudah terdaftar!' AS pesan, FALSE AS success;
    ELSE
        INSERT INTO users (name, email, password, no_telp, alamat)
        VALUES (p_name, p_email, p_password, p_no_telp, p_alamat);
        
        SET v_user_id = LAST_INSERT_ID();
        
        INSERT INTO user_roles (id_user, id_role)
        VALUES (v_user_id, 3);
        
        COMMIT;
        
        SELECT 
            'Registrasi berhasil!' AS pesan, 
            TRUE AS success,
            v_user_id AS id_user,
            p_name AS name,
            p_email AS email,
            'Pelanggan' AS role;
    END IF;
END

DELIMITER ;


DELIMITER $$

CREATE PROCEDURE login_user (
    IN p_email VARCHAR(50),
    IN p_password VARCHAR(50)
)
BEGIN
    DECLARE v_user_id INT;
    DECLARE v_name VARCHAR(50);
    DECLARE v_password VARCHAR(50);
    DECLARE v_role_name VARCHAR(50);
    DECLARE v_no_telp VARCHAR(20);
    DECLARE v_alamat VARCHAR(100);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Terjadi kesalahan saat login' AS pesan, FALSE AS success;
    END;

    -- Ambil data user dan role
    SELECT 
        u.id_user,
        u.name,
        u.password,
        u.no_telp,
        u.alamat,
        r.role_name
    INTO 
        v_user_id,
        v_name,
        v_password,
        v_no_telp,
        v_alamat,
        v_role_name
    FROM users u
    JOIN user_roles ur ON u.id_user = ur.id_user
    JOIN roles r ON ur.id_role = r.id_role
    WHERE u.email = p_email
    LIMIT 1;
    
    -- Cek apakah user ditemukan
    IF v_user_id IS NULL THEN
        SELECT 'Email tidak terdaftar!' AS pesan, FALSE AS success;
    ELSEIF v_password != p_password THEN
        SELECT 'Password salah!' AS pesan, FALSE AS success;
    ELSE
        -- Login berhasil
        SELECT 
            'Login berhasil!' AS pesan,
            TRUE AS success,
            v_user_id AS id_user,
            v_name AS name,
            p_email AS email,
            v_no_telp AS no_telp,
            v_alamat AS alamat,
            v_role_name AS role;
    END IF;
END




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

DELIMITER $$

CREATE PROCEDURE Hapus_mobil (
    IN p_id_mobil INT,
    IN p_id_pemilik INT

)

DELIMITER $$

CREATE PROCEDURE update_mobil(
    IN p_id_mobil INT,
    IN p_merk VARCHAR(50),
    IN p_tipe VARCHAR(50),
    IN p_tahun INT,
    IN p_harga DECIMAL(15,2),
    IN p_deskripsi TEXT,
    IN p_status_mobil VARCHAR(20)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION 
    BEGIN
        ROLLBACK;
        SELECT 'Gagal mengupdate data mobil.' AS pesan, FALSE AS success;
    END;

    START TRANSACTION;

    IF (SELECT COUNT(*) FROM mobil WHERE id_mobil = p_id_mobil) = 0 THEN
        ROLLBACK;
        SELECT 'Mobil tidak ditemukan.' AS pesan, FALSE AS success;

    ELSE
        UPDATE mobil
        SET 
            merk = p_merk,
            tipe = p_tipe,
            tahun = p_tahun,
            harga = p_harga,
            deskripsi = p_deskripsi
        WHERE id_mobil = p_id_mobil;
        IF p_status_mobil IS NOT NULL THEN
            UPDATE mobil
            SET status_mobil = p_status_mobil
            WHERE id_mobil = p_id_mobil;
        END IF;

        COMMIT;

        SELECT 
            'Data mobil berhasil diperbarui.' AS pesan, 
            TRUE AS success,
            p_id_mobil AS id_mobil;
    END IF;

END$$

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
    JOIN users u ON t.id_user = u.id_user     
    JOIN users o ON m.id_user = o.id_user     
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

DELIMITER $$

DROP PROCEDURE IF EXISTS lihat_daftar_mobil_tersedia$$

CREATE PROCEDURE lihat_daftar_mobil_tersedia()
BEGIN
    SELECT 
        m.id_mobil,
        m.merk,
        m.tipe,
        m.tahun,
        m.harga,
        m.deskripsi,
        m.status_mobil,
        u.name AS nama_pemilik,
        u.no_telp AS kontak_pemilik
    FROM mobil m
    JOIN users u ON m.id_user = u.id_user
    WHERE m.status_mobil = 'tersedia'
    ORDER BY m.id_mobil DESC;
END$$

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
DROP PROCEDURE IF EXISTS hapus $$
DELIMITER $$

CREATE PROCEDURE hapus (IN p_id_mobil INT, IN p_id_user INT)
proc_end: BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Gagal menghapus mobil (SQL Error)' AS pesan;
    END;

    START TRANSACTION;

    DELETE FROM mobil 
    WHERE id = p_id_mobil AND id_user = p_id_user;

    IF ROW_COUNT() = 0 THEN
        ROLLBACK;
        SELECT 'Mobil tidak ditemukan atau bukan milik user ini' AS pesan;
        LEAVE proc_end;
    END IF;

    COMMIT;
    SELECT 'Mobil berhasil dihapus' AS pesan;
END;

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

CALL update_mobil (3, 'Civic', 'Honda', 2021, 350000000, 'Mobil sedan sporty dengan performa tinggi', 'tersedia');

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

CALL membeli_mobil(2, 10, 1);

SELECT * FROM mobil;

SELECT * FROM transaksi;

CALL register_pelanggan(
    'nofal faza', 
    'naufal@gmail.com', 
    'naufal123', 
    '081234567898', 
    'Jl. Kenangan No.10, Balikpapan'
);

CALL login_user('admin1@gmail.com', 'admin123');
CALL login_user('fajar@gmail.com', 'fajar123');
CALL login_user('andi@gmail.com', 'andi123');

CALL check_user_role(3);

SELECT 
    u.id_user,
    u.name,
    u.email,
    r.role_name
FROM users u
JOIN user_roles ur ON u.id_user = ur.id_user
JOIN roles r ON ur.id_role = r.id_role
ORDER BY r.id_role, u.name;


CALL lihat_daftar_mobil_tersedia();

CALL update_user_profile(
    1, 
    'Andi Wijaya', 
    '082345678901', 
    'Jl. Baru No.99, Balikpapan'
);

CALL login_user('admin1@gmail.com', 'admin123');
CALL login_user('fajar@gmail.com', 'fajar123');

CALL lihat_daftar_mobil_tersedia();

CALL lihat_total_belanja_pelanggan(3);

CALL check_user_role(9);

CALL lihat_riwayat_pembelian(1);

CALL membeli_mobil (4,4,1);

CALL hapus_mobil(16);

CALL hapus (10,6)