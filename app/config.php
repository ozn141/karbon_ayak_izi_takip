<?php
declare(strict_types=1);

/**
 * MAMP MySQL Bağlantı Ayarları
 *
 * Not:
 * - macOS MAMP varsayılan MySQL portu: 8889, şifre: root
 * - Windows MAMP varsayılan MySQL portu: 3306 (veya 8889), şifre: root
 * - 06_users.sql ile sınırlı yetkili kullanıcı oluşturduktan sonra
 *   DB_USER ve DB_PASS değerlerini o kullanıcıyla güncelleyebilirsiniz.
 */
define('DB_HOST', '127.0.0.1');
define('DB_PORT', '3306');
define('DB_NAME', 'karbon_ayak_izi');
define('DB_USER', 'root');
define('DB_PASS', 'root');
define('DB_CHARSET', 'utf8mb4');

function getDbConnection(): PDO
{
    $dsn = sprintf(
        'mysql:host=%s;port=%s;dbname=%s;charset=%s',
        DB_HOST,
        DB_PORT,
        DB_NAME,
        DB_CHARSET
    );

    return new PDO($dsn, DB_USER, DB_PASS, [
        PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES   => false,
    ]);
}
