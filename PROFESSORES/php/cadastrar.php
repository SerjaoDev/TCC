<?php

session_start();

include("conexao.php");

function falhar_cadastro($motivo)
{
    header("Location: ../cadastro.php?erro=" . urlencode($motivo));
    exit();
}

$nome = trim($_POST["nome"] ?? "");
$email = trim($_POST["email"] ?? "");
$senha = $_POST["senha"] ?? "";
$confirmar = $_POST["confirmar"] ?? "";

if ($nome === "" || $email === "" || $senha === "" || $confirmar === "") {
    falhar_cadastro("campos");
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    falhar_cadastro("email");
}

if ($senha !== $confirmar) {
    falhar_cadastro("senhas");
}

if (strlen($senha) < 6) {
    falhar_cadastro("senha_curta");
}

// Evita e-mails repetidos mesmo em bancos que ainda não têm a constraint UNIQUE.
$stmt = $conexao->prepare("SELECT id FROM professores WHERE email = ? LIMIT 1");
if (!$stmt) {
    falhar_cadastro("banco");
}

$stmt->bind_param("s", $email);
$stmt->execute();
$emailJaCadastrado = $stmt->get_result()->num_rows > 0;
$stmt->close();

if ($emailJaCadastrado) {
    falhar_cadastro("duplicado");
}

$senhaHash = password_hash($senha, PASSWORD_DEFAULT);

$stmt = $conexao->prepare("INSERT INTO professores (nome, email, senha) VALUES (?, ?, ?)");
if (!$stmt) {
    falhar_cadastro("banco");
}

$stmt->bind_param("sss", $nome, $email, $senhaHash);
if (!$stmt->execute()) {
    falhar_cadastro("banco");
}

$idNovoProfessor = (int) $conexao->insert_id;
$stmt->close();

// O cadastro já entra no painel, sem precisar fazer login novamente.
session_regenerate_id(true);

$_SESSION["id"] = $idNovoProfessor;
$_SESSION["nome"] = $nome;
$_SESSION["email"] = $email;

header("Location: ../painel.php");
exit();
