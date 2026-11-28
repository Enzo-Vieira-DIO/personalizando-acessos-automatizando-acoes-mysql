-- ============================================================
-- SCHEMA DE REFERÊNCIA — TABELAS BASE (COMPANY + E-COMMERCE)
-- ============================================================
-- Use este script para criar a estrutura antes de rodar views/triggers
-- ============================================================

-- ------------------------------------------------------------
-- BANCO: company
-- ------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS company;
USE company;

-- Cidades
CREATE TABLE IF NOT EXISTS cidade (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    estado CHAR(2)
);

-- Departamentos
CREATE TABLE IF NOT EXISTS departamento (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    cidade_id INT,
    gerente_id INT, -- FK para funcionario (auto-referência posterior)
    FOREIGN KEY (cidade_id) REFERENCES cidade(id)
);

-- Funcionários
CREATE TABLE IF NOT EXISTS funcionario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE,
    salario DECIMAL(10,2),
    cargo VARCHAR(50),
    departamento_id INT,
    gerente_id INT NULL, -- NULL = é gerente
    data_admissao DATE DEFAULT (CURRENT_DATE),
    FOREIGN KEY (departamento_id) REFERENCES departamento(id),
    FOREIGN KEY (gerente_id) REFERENCES funcionario(id)
);

-- Atualiza FK gerente_id em departamento após criar funcionario
ALTER TABLE departamento
ADD CONSTRAINT fk_dept_gerente FOREIGN KEY (gerente_id) REFERENCES funcionario(id);

-- Projetos
CREATE TABLE IF NOT EXISTS projeto (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    descricao TEXT,
    departamento_id INT,
    gerente_id INT,
    data_inicio DATE,
    data_fim DATE,
    FOREIGN KEY (departamento_id) REFERENCES departamento(id),
    FOREIGN KEY (gerente_id) REFERENCES funcionario(id)
);

-- Dependentes
CREATE TABLE IF NOT EXISTS dependente (
    id INT AUTO_INCREMENT PRIMARY KEY,
    funcionario_id INT NOT NULL,
    nome VARCHAR(150) NOT NULL,
    parentesco VARCHAR(50),
    data_nascimento DATE,
    FOREIGN KEY (funcionario_id) REFERENCES funcionario(id)
);

-- ------------------------------------------------------------
-- BANCO: ecommerce
-- ------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- Usuários (clientes)
CREATE TABLE IF NOT EXISTS usuario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    senha_hash VARCHAR(255) NOT NULL,
    cpf VARCHAR(14) UNIQUE,
    data_cadastro DATETIME DEFAULT CURRENT_TIMESTAMP,
    ativo BOOLEAN DEFAULT TRUE
);

-- Colaboradores (funcionários internos do e-commerce)
CREATE TABLE IF NOT EXISTS colaborador (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    cargo VARCHAR(50),
    salario DECIMAL(10,2) NOT NULL,
    departamento VARCHAR(50),
    data_admissao DATE DEFAULT (CURRENT_DATE),
    ativo BOOLEAN DEFAULT TRUE
);

-- Tabela de auditoria para usuários removidos
CREATE TABLE IF NOT EXISTS auditoria_usuario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL,
    data_exclusao DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Tabela de log de alteração de salário
CREATE TABLE IF NOT EXISTS log_salario (
    id INT AUTO_INCREMENT PRIMARY KEY,
    colaborador_id INT NOT NULL,
    salario_antigo DECIMAL(10,2),
    salario_novo DECIMAL(10,2),
    data_alteracao DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (colaborador_id) REFERENCES colaborador(id)
);

-- Dados de exemplo mínimos para teste
-- Company
USE company;
INSERT IGNORE INTO cidade (id, nome, estado) VALUES
(1, 'São Paulo', 'SP'), (2, 'Rio de Janeiro', 'RJ'), (3, 'Belo Horizonte', 'MG');

INSERT IGNORE INTO departamento (id, nome, cidade_id) VALUES
(1, 'TI', 1), (2, 'RH', 1), (3, 'Financeiro', 2), (4, 'Vendas', 3);

INSERT IGNORE INTO funcionario (id, nome, email, salario, cargo, departamento_id, gerente_id) VALUES
(1, 'Ana Silva', 'ana@company.com', 12000, 'Gerente TI', 1, NULL),
(2, 'Bruno Costa', 'bruno@company.com', 8000, 'Dev Senior', 1, 1),
(3, 'Carla Dias', 'carla@company.com', 7500, 'Dev Pleno', 1, 1),
(4, 'Daniel Souza', 'daniel@company.com', 9000, 'Gerente RH', 2, NULL),
(5, 'Eduarda Lima', 'eduarda@company.com', 6000, 'Analista RH', 2, 4);

UPDATE departamento SET gerente_id = 1 WHERE id = 1;
UPDATE departamento SET gerente_id = 4 WHERE id = 2;

INSERT IGNORE INTO projeto (id, nome, departamento_id, gerente_id) VALUES
(1, 'Sistema ERP', 1, 1), (2, 'App Mobile', 1, 1), (3, 'Reestruturação RH', 2, 4);

INSERT IGNORE INTO dependente (funcionario_id, nome, parentesco) VALUES
(2, 'Lucas Costa', 'Filho'), (3, 'Mariana Dias', 'Filha'), (5, 'Pedro Lima', 'Filho');

-- E-commerce
USE ecommerce;
INSERT IGNORE INTO usuario (id, nome, email, senha_hash, cpf) VALUES
(1, 'João Cliente', 'joao@email.com', 'hash123', '111.222.333-44'),
(2, 'Maria Cliente', 'maria@email.com', 'hash456', '555.666.777-88');

INSERT IGNORE INTO colaborador (id, nome, email, cargo, salario, departamento) VALUES
(1, 'Carlos Admin', 'carlos@ecommerce.com', 'Gerente', 10000, 'TI'),
(2, 'Fernanda Dev', 'fernanda@ecommerce.com', 'Desenvolvedora', 8500, 'TI');