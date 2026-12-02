-- Correção do banco local da área de professores.
--
-- Bancos criados de forma parcial ficaram sem PRIMARY KEY, UNIQUE, AUTO_INCREMENT
-- e sem a tabela `turmas`. Com isso, novos professores eram salvos com id = 0 e
-- o painel redirecionava de volta para o login.
--
-- Uso: mysql -u root < PROFESSORES/migracao_login.sql
-- Pode ser executado mais de uma vez.

USE `lumi_professor`;

-- 1. Contas antigas com id = 0 recebem o próximo id livre (e suas referências).
SET @novo_id := (
    SELECT COALESCE(MAX(`id`), 0) + 1
    FROM (SELECT `id` FROM `professores` WHERE `id` <> 0) AS p
);

UPDATE `alunos` SET `professor_id` = @novo_id WHERE `professor_id` = 0;
UPDATE `professores` SET `id` = @novo_id WHERE `id` = 0;

-- 2. Recria a tabela de turmas caso ela não exista.
CREATE TABLE IF NOT EXISTS `turmas` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `professor_id` int(11) NOT NULL,
    `nome` varchar(100) NOT NULL,
    `descricao` text DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `professor_id` (`professor_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci AUTO_INCREMENT=11;

INSERT INTO `turmas` (`id`, `professor_id`, `nome`, `descricao`)
SELECT 5, 1, '1ºA', NULL FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `turmas` WHERE `id` = 5);
INSERT INTO `turmas` (`id`, `professor_id`, `nome`, `descricao`)
SELECT 6, 1, '1ºC', NULL FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `turmas` WHERE `id` = 6);
INSERT INTO `turmas` (`id`, `professor_id`, `nome`, `descricao`)
SELECT 7, 2, '1 ano D', NULL FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `turmas` WHERE `id` = 7);
INSERT INTO `turmas` (`id`, `professor_id`, `nome`, `descricao`)
SELECT 8, 2, '1 ano A', NULL FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `turmas` WHERE `id` = 8);
INSERT INTO `turmas` (`id`, `professor_id`, `nome`, `descricao`)
SELECT 9, 3, '1 ano D', NULL FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `turmas` WHERE `id` = 9);
INSERT INTO `turmas` (`id`, `professor_id`, `nome`, `descricao`)
SELECT 10, 3, '1 ano A', NULL FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM `turmas` WHERE `id` = 10);

-- 3. Aplica índices/AUTO_INCREMENT apenas se ainda não existirem.

SET @sql := IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
      WHERE TABLE_SCHEMA = 'lumi_professor' AND TABLE_NAME = 'professores' AND INDEX_NAME = 'PRIMARY') = 0,
    'ALTER TABLE `professores` ADD PRIMARY KEY (`id`)',
    'DO 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
      WHERE TABLE_SCHEMA = 'lumi_professor' AND TABLE_NAME = 'professores'
        AND INDEX_NAME = 'email' AND NON_UNIQUE = 0) = 0,
    'ALTER TABLE `professores` ADD UNIQUE KEY `email` (`email`)',
    'DO 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = 'lumi_professor' AND TABLE_NAME = 'professores'
        AND COLUMN_NAME = 'id' AND EXTRA LIKE '%auto_increment%') = 0,
    'ALTER TABLE `professores` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT',
    'DO 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS
      WHERE TABLE_SCHEMA = 'lumi_professor' AND TABLE_NAME = 'alunos' AND INDEX_NAME = 'PRIMARY') = 0,
    'ALTER TABLE `alunos` ADD PRIMARY KEY (`id`)',
    'DO 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql := IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = 'lumi_professor' AND TABLE_NAME = 'alunos'
        AND COLUMN_NAME = 'id' AND EXTRA LIKE '%auto_increment%') = 0,
    'ALTER TABLE `alunos` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT',
    'DO 1'
);
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 4. Recria a tabela de provas (usada pela área do aluno) caso não exista.
CREATE TABLE IF NOT EXISTS `provas` (
    `id` int(11) NOT NULL AUTO_INCREMENT,
    `aluno_id` int(11) NOT NULL,
    `nota` int(11) DEFAULT 0,
    `total` int(11) DEFAULT 0,
    `percentual` decimal(5,2) DEFAULT 0.00,
    `data_realizacao` timestamp NOT NULL DEFAULT current_timestamp(),
    PRIMARY KEY (`id`),
    KEY `provas_aluno_id` (`aluno_id`),
    CONSTRAINT `provas_aluno_fk` FOREIGN KEY (`aluno_id`) REFERENCES `alunos` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

SELECT 'Migração concluída.' AS resultado;
