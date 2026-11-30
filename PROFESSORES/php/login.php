<?php

session_start();

include("conexao.php");

function falhar_login($motivo)
{
    header("Location: ../index.php?erro=" . urlencode($motivo));
    exit();
}

$email = trim($_POST["email"] ?? "");
$senha = $_POST["senha"] ?? "";

if ($email === "" || $senha === "") {
    falhar_login("campos");
}

$stmt = $conexao->prepare("SELECT id, nome, email, senha FROM professores WHERE email = ? LIMIT 1");
if (!$stmt) {
    falhar_login("banco");
}

$stmt->bind_param("s", $email);
$stmt->execute();
$resultado = $stmt->get_result();

if ($resultado->num_rows === 0) {
    falhar_login("nao_encontrado");
}

$professor = $resultado->fetch_assoc();
$stmt->close();

if (!password_verify($senha, $professor["senha"])) {
    falhar_login("senha");
}

// Evita reaproveitar um id de sessão de antes do login.
session_regenerate_id(true);

$_SESSION["id"] = $professor["id"];
$_SESSION["nome"] = $professor["nome"];
$_SESSION["email"] = $professor["email"];

header("Location: ../painel.php");
exit();
