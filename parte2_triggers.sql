-- ============================================================
-- PARTE 2 — TRIGGERS PARA AUTOMAÇÃO (CENARIO E-COMMERCE)
-- ============================================================
-- Autor: Enzo Vieira
-- Formação: SQL Database Specialist — DIO
-- Módulo: Técnicas Avançadas em Banco de Dados com MySQL
-- ============================================================

USE ecommerce;

-- ============================================================
-- 1. TRIGGER BEFORE DELETE — AUDITORIA DE USUÁRIOS REMOVIDOS
-- ============================================================
-- Objetivo: Capturar dados do usuário ANTES de excluir (OLD não existe após DELETE)
-- Tabela auditoria_usuario já criada no schema_referencia.sql

DROP TRIGGER IF EXISTS trg_auditoria_delete_usuario;

DELIMITER //

CREATE TRIGGER trg_auditoria_delete_usuario
BEFORE DELETE ON usuario
FOR EACH ROW
BEGIN
    -- Insere na auditoria usando valores de OLD (dados antes da exclusão)
    INSERT INTO auditoria_usuario (usuario_id, nome, email, data_exclusao)
    VALUES (OLD.id, OLD.nome, OLD.email, NOW());
END //

DELIMITER ;

-- ============================================================
-- 2. TRIGGER BEFORE UPDATE — LOG DE ALTERAÇÃO DE SALÁRIO
-- ============================================================
-- Objetivo: Registrar toda alteração de salário de colaboradores
-- Tabela log_salario já criada no schema_referencia.sql

DROP TRIGGER IF EXISTS trg_log_alteracao_salario;

DELIMITER //

CREATE TRIGGER trg_log_alteracao_salario
BEFORE UPDATE ON colaborador
FOR EACH ROW
BEGIN
    -- Só registra se o salário realmente mudou
    IF NEW.salario <> OLD.salario THEN
        INSERT INTO log_salario (colaborador_id, salario_antigo, salario_novo, data_alteracao)
        VALUES (OLD.id, OLD.salario, NEW.salario, NOW());
    END IF;

    -- Exemplo extra: bloquear redução salarial maior que 20%
    -- IF NEW.salario < OLD.salario * 0.80 THEN
    --     SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Redução salarial não pode exceder 20%';
    -- END IF;
END //

DELIMITER ;

-- ============================================================
-- 3. TRIGGER EXTRA — BEFORE INSERT VALIDAÇÃO (BÔNUS)
-- ============================================================
-- Exemplo: validar email único e salário mínimo ao inserir colaborador

DROP TRIGGER IF EXISTS trg_validar_insert_colaborador;

DELIMITER //

CREATE TRIGGER trg_validar_insert_colaborador
BEFORE INSERT ON colaborador
FOR EACH ROW
BEGIN
    -- Valida salário mínimo
    IF NEW.salario < 1500 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Salário deve ser >= 1500';
    END IF;

    -- Valida formato de email básico
    IF NEW.email NOT LIKE '%_@__%.__%' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Email inválido';
    END IF;
END //

DELIMITER ;

-- ============================================================
-- 4. TESTES DE VERIFICAÇÃO
-- ============================================================

-- Teste 1: Trigger BEFORE DELETE (auditoria usuario)
-- DELETE FROM usuario WHERE id = 1;
-- SELECT * FROM auditoria_usuario;

-- Teste 2: Trigger BEFORE UPDATE (log salario)
-- UPDATE colaborador SET salario = 9500 WHERE id = 1;
-- SELECT * FROM log_salario;

-- Teste 3: Trigger BEFORE INSERT (validacao)
-- INSERT INTO colaborador (nome, email, cargo, salario, departamento)
-- VALUES ('Teste', 'teste@email.com', 'Estagiario', 1000, 'TI');
-- Deve falhar: "Salário deve ser >= 1500"

-- ============================================================
-- NOTAS IMPORTANTES
-- ============================================================
-- * BEFORE DELETE: use OLD para capturar dados antes de sumirem
-- * BEFORE UPDATE: tem acesso a OLD (antes) e NEW (depois)
-- * BEFORE INSERT: valida/modifica NEW antes de gravar
-- * SIGNAL SQLSTATE '45000' lança erro customizado e cancela a operação
-- * DELIMITER // ... DELIMITER ; necessário para blocos com ; interno
-- * Triggers são por tabela e timing (BEFORE/AFTER) + evento (INSERT/UPDATE/DELETE)
-- * Em produção: evite lógica pesada em triggers (performance)