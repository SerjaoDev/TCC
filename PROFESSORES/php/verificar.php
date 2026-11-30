<?php

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Uma conta é considerada autenticada quando possui id (inclusive o id 0 de contas antigas).
if (!isset($_SESSION['id']) || $_SESSION['id'] === '') {
    // Caminho absoluto da área do professor, independente de onde o arquivo foi incluído.
    $raiz = str_replace('\\', '/', dirname(__DIR__));
    $documentRoot = rtrim(str_replace('\\', '/', realpath($_SERVER['DOCUMENT_ROOT'])), '/');
    $base = ($documentRoot !== '' && strpos($raiz, $documentRoot) === 0)
        ? rtrim(substr($raiz, strlen($documentRoot)), '/')
        : '';

    header("Location: {$base}/index.php");
    exit();
}
