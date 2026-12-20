CREATE USER 'karbon_uygulama'@'127.0.0.1' IDENTIFIED BY RANDOM PASSWORD;

GRANT EXECUTE ON PROCEDURE karbon_ayak_izi.sp_kullanicilari_listele
TO 'karbon_uygulama'@'127.0.0.1';

GRANT EXECUTE ON PROCEDURE karbon_ayak_izi.sp_kullanici_ekle
TO 'karbon_uygulama'@'127.0.0.1';

GRANT EXECUTE ON PROCEDURE karbon_ayak_izi.sp_kullanici_hedef_guncelle
TO 'karbon_uygulama'@'127.0.0.1';

GRANT EXECUTE ON PROCEDURE karbon_ayak_izi.sp_aktivite_turleri_listele
TO 'karbon_uygulama'@'127.0.0.1';

GRANT EXECUTE ON PROCEDURE karbon_ayak_izi.sp_aktiviteleri_listele
TO 'karbon_uygulama'@'127.0.0.1';

GRANT EXECUTE ON PROCEDURE karbon_ayak_izi.sp_aktivite_ekle
TO 'karbon_uygulama'@'127.0.0.1';

GRANT EXECUTE ON PROCEDURE karbon_ayak_izi.sp_aktivite_sil
TO 'karbon_uygulama'@'127.0.0.1';

GRANT EXECUTE ON PROCEDURE karbon_ayak_izi.sp_kullanici_ozet_rapor
TO 'karbon_uygulama'@'127.0.0.1';

GRANT EXECUTE ON PROCEDURE karbon_ayak_izi.sp_kullanici_rozetleri
TO 'karbon_uygulama'@'127.0.0.1';
