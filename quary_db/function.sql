-----total_belanja_pelanggan
DELIMITER $$
CREATE FUNCTION total_belanja_pelanggan (p_id_pelanggan INT)
RETURNS DECIMAL(15,2)
DETERMINISTIC
BEGIN
    DECLARE total DECIMAL(15,2);
    SELECT SUM(total_harga) INTO total
    FROM transaksi
    WHERE id_user = p_id_pelanggan;
    RETURN IFNULL(total, 0);
END$$
DELIMITER ;

-----total_mobil_terjual_pemilik
DELIMITER $$
CREATE FUNCTION total_mobil_terjual_pemilik (p_id_pemilik INT)
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE total INT;
    SELECT COUNT(*) INTO total
    FROM transaksi t
    JOIN mobil m ON t.id_mobil = m.id_mobil
    WHERE m.id_user = p_id_pemilik;
    RETURN IFNULL(total, 0);
END$$
DELIMITER ;

-----RUN TESTING FUNCTION
SELECT total_belanja_pelanggan(1) AS Total_Belanja_Andi_Wijaya;
SELECT total_mobil_terjual_pemilik(8) AS Total_Mobil_Terjual_Gina_Marlina;
