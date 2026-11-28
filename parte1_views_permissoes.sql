-- ============================================================
-- PARTE 1 — VIEWS + USUÁRIOS + PERMISSÕES (CENARIO COMPANY)
-- ============================================================
-- Autor: Enzo Vieira
-- Formação: SQL Database Specialist — DIO
-- Módulo: Técnicas Avançadas em Banco de Dados com MySQL
-- ============================================================

USE company;

-- ============================================================
-- 1. VIEWS PARA CONSULTAS DE NEGÓCIO
-- ============================================================

-- View 1: Número de empregados por departamento e localidade
CREATE OR REPLACE VIEW vw_emp_dept_local AS
SELECT d.nome AS departamento,
       c.nome AS localidade,
       COUNT(f.id) AS total_empregados
FROM funcionario f
JOIN departamento d ON f.departamento_id = d.id
JOIN cidade c ON d.cidade_id = c.id
GROUP BY d.nome, c.nome
ORDER BY total_empregados DESC;

-- View 2: Lista de departamentos e seus gerentes
CREATE OR REPLACE VIEW vw_dept_gerentes AS
SELECT d.nome AS departamento,
       g.nome AS gerente,
       g.email AS email_gerente,
       c.nome AS localidade
FROM departamento d
JOIN funcionario g ON d.gerente_id = g.id
JOIN cidade c ON d.cidade_id = c.id
ORDER BY d.nome;

-- View 3: Projetos com maior número de empregados (ordenação DESC)
CREATE OR REPLACE VIEW vw_projetos_maior_emp AS
SELECT p.nome AS projeto,
       d.nome AS departamento,
       g.nome AS gerente_projeto,
       COUNT(f.id) AS total_empregados
FROM projeto p
JOIN departamento d ON p.departamento_id = d.id
JOIN funcionario g ON p.gerente_id = g.id
LEFT JOIN funcionario f ON f.departamento_id = d.id
GROUP BY p.nome, d.nome, g.nome
ORDER BY total_empregados DESC;

-- View 4: Lista de projetos, departamentos e gerentes
CREATE OR REPLACE VIEW vw_projetos_dept_gerentes AS
SELECT p.nome AS projeto,
       d.nome AS departamento,
       g.nome AS gerente,
       p.data_inicio,
       p.data_fim
FROM projeto p
JOIN departamento d ON p.departamento_id = d.id
JOIN funcionario g ON p.gerente_id = g.id
ORDER BY p.nome;

-- View 5: Quais empregados possuem dependentes e se são gerentes
CREATE OR REPLACE VIEW vw_emp_dependentes_gerente AS
SELECT f.id,
       f.nome AS funcionario,
       f.cargo,
       d.nome AS departamento,
       CASE WHEN f.gerente_id IS NULL THEN 'SIM' ELSE 'NÃO' END AS eh_gerente,
       COUNT(dep.id) AS qtd_dependentes,
       GROUP_CONCAT(dep.nome SEPARATOR ', ') AS nomes_dependentes
FROM funcionario f
JOIN departamento d ON f.departamento_id = d.id
LEFT JOIN dependente dep ON dep.funcionario_id = f.id
GROUP BY f.id, f.nome, f.cargo, d.nome, f.gerente_id
ORDER BY f.nome;

-- ============================================================
-- 2. CRIAÇÃO DE USUÁRIOS E PERMISSÕES (PRINCÍPIO MENOR PRIVILÉGIO)
-- ============================================================

-- Remove usuários se existirem (para reexecução limpa)
DROP USER IF EXISTS 'gerente'@'localhost';
DROP USER IF EXISTS 'employee'@'localhost';
DROP USER IF EXISTS 'analista'@'localhost';

-- Usuário GERENTE: acessa views de departamento/empregados
CREATE USER 'gerente'@'localhost' IDENTIFIED BY 'Gerente@123';
GRANT SELECT ON company.vw_emp_dept_local TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_dept_gerentes TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_projetos_dept_gerentes TO 'gerente'@'localhost';

-- Usuário EMPLOYEE: acesso restrito (não vê dados de departamentos/gerentes)
CREATE USER 'employee'@'localhost' IDENTIFIED BY 'Employee@123';
GRANT SELECT ON company.vw_emp_dependentes_gerente TO 'employee'@'localhost';
-- NÃO tem acesso a vw_dept_gerentes, vw_emp_dept_local, etc.

-- Usuário ANALISTA: visão de projetos (para relatórios)
CREATE USER 'analista'@'localhost' IDENTIFIED BY 'Analista@123';
GRANT SELECT ON company.vw_projetos_maior_emp TO 'analista'@'localhost';
GRANT SELECT ON company.vw_projetos_dept_gerentes TO 'analista'@'localhost';

-- Aplica permissões
FLUSH PRIVILEGES;

-- ============================================================
-- 3. TESTES DE VERIFICAÇÃO
-- ============================================================

-- Teste views (execute como root ou user com acesso total)
-- SELECT * FROM vw_emp_dept_local;
-- SELECT * FROM vw_dept_gerentes;
-- SELECT * FROM vw_projetos_maior_emp;
-- SELECT * FROM vw_projetos_dept_gerentes;
-- SELECT * FROM vw_emp_dependentes_gerente;

-- Teste permissões (conecte como cada usuário):
-- mysql -u gerente -pGerente@123 -e "USE company; SELECT * FROM vw_emp_dept_local;"
-- mysql -u employee -pEmployee@123 -e "USE company; SELECT * FROM vw_emp_dependentes_gerente;"
-- mysql -u analista -pAnalista@123 -e "USE company; SELECT * FROM vw_projetos_maior_emp;"

-- ============================================================
-- NOTAS
-- ============================================================
-- * Views armazenam a query, não dados (exceto materialized views, não nativas no MySQL)
-- * GRANT em view não dá acesso às tabelas base
-- * Princípio: cada role vê apenas o necessário para sua função
-- * Para produção: use hosts específicos (% ou IP), não 'localhost' apenas