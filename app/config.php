<?php
declare(strict_types=1);

function getDbConnection(): PDO
{
    $parola = getenv('KARBON_VERITABANI_PAROLASI');
    if ($parola === false || $parola === '') {
        throw new RuntimeException('KARBON_VERITABANI_PAROLASI ayarı eksik.');
    }

    $port = getenv('KARBON_VERITABANI_PORTU') ?: '3306';
    $dsn = "mysql:host=127.0.0.1;port={$port};dbname=karbon_ayak_izi;charset=utf8mb4";

    return new PDO($dsn, 'karbon_uygulama', $parola, [
        PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES   => false,
    ]);
}
