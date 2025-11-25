CREATE DATABASE belimobilDB;

USE belimobilDB;

CREATE TABLE users (
    id_user INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(50) NOT NULL,
    no_telp VARCHAR(20),
    alamat VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE roles (
    id_role INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL
);

CREATE TABLE user_roles (
    id_user INT,
    id_role INT,
    PRIMARY KEY (id_user, id_role),
    FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE,
    FOREIGN KEY (id_role) REFERENCES roles(id_role) ON DELETE CASCADE
);

CREATE TABLE mobil (
    id_mobil INT AUTO_INCREMENT PRIMARY KEY,
    id_user INT, 
    merk VARCHAR(50) NOT NULL,
    tipe VARCHAR(50) NOT NULL,
    tahun INT NOT NULL,
    harga DECIMAL(15,2) NOT NULL,
    deskripsi TEXT,
    status_mobil VARCHAR(20) DEFAULT 'tersedia',
    FOREIGN KEY (id_user) REFERENCES users(id_user)
        ON UPDATE CASCADE ON DELETE SET NULL
);


CREATE TABLE transaksi (
    id_transaksi INT AUTO_INCREMENT PRIMARY KEY,
    id_user INT,     
    id_mobil INT,
    tanggal_transaksi DATE NOT NULL,
    total_harga DECIMAL(15,2) NOT NULL,
    FOREIGN KEY (id_user) REFERENCES users(id_user) 
        ON UPDATE CASCADE ON DELETE SET NULL,
    FOREIGN KEY (id_mobil) REFERENCES mobil(id_mobil) 
        ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE log_admin (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_admin INT,
    aktivitas VARCHAR(255),
    waktu TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_admin) REFERENCES users(id_user)
        ON UPDATE CASCADE ON DELETE SET NULL
);

INSERT INTO roles (role_name) VALUES
('Admin'),
('Pemilik'),
('Pelanggan');

INSERT INTO users (name, email, password,no_telp, alamat) VALUES
-- 5 Pelanggan
('Andi Wijaya', 'andi@gmail.com', 'andi123', '081234567890', 'Jl. Indrakila Raya No.15, Balikpapan'),
('Budi Santoso', 'budi@gmail.com', 'budi123', '081234567891', 'Jl. Pahlawan No.27, Balikpapan'),
('Cici Lestari', 'cici@gmail.com', 'cici123', '081234567892', 'Jl. Sudirman No.33, Balikpapan'),
('Dedi Pratama', 'dedi@gmail.com', 'dedi123', '081234567893', 'Jl. Gatot Subroto No.48, Balikpapan'),
('Eka Saputra', 'eka@gmail.com', 'eka123', '081234567894', 'Jl. Asia Afrika No.57, Balikpapan');

INSERT INTO users (name, email, password,no_telp, alamat) VALUES
--- 3 Pemilik
('Fajar Saputra', 'fajar@gmail.com', 'fajar123', '081234567895', 'Jl. Pangeran Antasari No.12, Balikpapan'),
('Gina Marlina', 'gina@gmail.com', 'gina123', '081234567896', 'Jl. Ahmad Yani No.22, Balikpapan'),
('Hadi Pratama', 'hadi@gmail.com', 'hadi123', '081234567897', 'Jl. Mulawarman No.35, Balikpapan');


INSERT INTO users (name, email, password,no_telp, alamat) VALUES
--- 1 Admin
('Admin Satu', 'admin1@gmail.com', 'admin123', '081234567899', 'Jl. Sudirman No.10, Balikpapan');

INSERT INTO user_roles (id_user, id_role) VALUES (9, 1);
INSERT INTO user_roles (id_user, id_role) VALUES 
(6, 2),
(7, 2),
(8, 2);

INSERT INTO user_roles (id_user, id_role) VALUES 
(1, 3),
(2, 3),
(3, 3),
(4, 3),
(5, 3);

SELECT u.id_user, u.name, r.role_name
FROM users u
JOIN user_roles ur ON u.id_user = ur.id_user
JOIN roles r ON ur.id_role = r.id_role;

INSERT INTO mobil (id_user, merk, tipe, tahun, harga, deskripsi, status_mobil) VALUES
(6, 'Toyota', 'Avanza', 2020, 200000000, 'Kondisi sangat baik, jarang dipakai', 'tersedia'),
(6, 'Honda', 'Civic', 2019, 300000000, 'Body lecet sedikit di bagian depan', 'tersedia'),
(7, 'Suzuki', 'Ertiga', 2021, 220000000, 'No minus, pemakaian normal', 'tersedia'),
(7, 'Daihatsu', 'Xenia', 2018, 180000000, 'Kondisi cukup baik', 'tersedia'),
(8, 'Nissan', 'X-Trail', 2022, 400000000, 'Kondisi baru, siap pakai', 'tersedia');


INSERT INTO transaksi (id_user, id_mobil, tanggal_transaksi, total_harga) VALUES
(1, 1, '2023-10-01', 200000000),
(2, 2, '2023-10-05', 300000000),
(3, 3, '2023-11-10', 220000000),
(4, 4, '2023-11-15', 180000000),
(5, 5, '2023-12-01', 400000000);

INSERT INTO transaksi (id_user, id_mobil, tanggal_transaksi, total_harga) VALUES
(3, 6, '2024-01-10', 200000000),
(4, 7, '2024-01-15', 300000000);


SELECT * FROM mobil
