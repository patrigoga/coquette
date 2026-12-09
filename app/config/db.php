<?php
declare(strict_types=1);

function db(): PDO
{
    static $pdo = null;
    if ($pdo instanceof PDO) {
        return $pdo;
    }
    $path = '/home/u311361615/.coquette/database.ini';
    if (!is_readable($path)) {
        throw new RuntimeException('Configuración de base de datos no disponible.');
    }
    $config = @parse_ini_file($path, false, INI_SCANNER_RAW);
    if (!is_array($config) || !isset($config['DB_PASS']) || $config['DB_PASS'] === '') {
        throw new RuntimeException('Configuración de base de datos incompleta.');
    }
    $host = $config['DB_HOST'] ?? 'localhost';
    $port = $config['DB_PORT'] ?? '3306';
    $name = $config['DB_NAME'] ?? 'u311361615_coquette';
    $user = $config['DB_USER'] ?? 'u311361615_coquette_app';
    try {
        $pdo = new PDO(
            "mysql:host={$host};port={$port};dbname={$name};charset=utf8mb4",
            $user,
            $config['DB_PASS'],
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ]
        );
    } catch (PDOException $e) {
        throw new RuntimeException('No se pudo conectar a la base de datos.');
    }
    return $pdo;
}
