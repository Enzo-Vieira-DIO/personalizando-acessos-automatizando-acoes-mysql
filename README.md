# Personalizando Acessos e Automatizando Ações no MySQL

Desafio prático da formação **SQL Database Specialist** (DIO) — Módulo: Técnicas Avançadas em Banco de Dados com MySQL.

## 📋 Descrição do Projeto

Implementação de **Views** com controle de acesso via **usuários/permissões** e **Triggers** para automação em cenários de **Company** e **E-commerce**.

## 🎯 Objetivos

### Parte 1 — Views e Permissões (Cenário Company)
- Criar 5 views para consultas de negócio
- Definir usuários e permissões por view (princípio do menor privilégio)
- Usuário `gerente` acessa apenas views permitidas; `employee` não vê dados de departamentos/gerentes

### Parte 2 — Triggers (Cenário E-commerce)
- Trigger `BEFORE DELETE`: auditoria ao remover usuários
- Trigger `BEFORE UPDATE`: log de alteração de salário/colaboradores

## 🗂 Estrutura

```
.
├── parte1_views_permissoes.sql   # Views + Users + Grants (Company)
├── parte2_triggers.sql           # Triggers (E-commerce)
├── schema_referencia.sql         # Tabelas base (referência)
└── README.md                     # Este arquivo
```

## 🛠 Como Executar

```bash
# 1. Crie os bancos e tabelas base
mysql -u root -p < schema_referencia.sql

# 2. Crie views, usuários e permissões (Company)
mysql -u root -p < parte1_views_permissoes.sql

# 3. Crie triggers (E-commerce)
mysql -u root -p < parte2_triggers.sql

# 4. Teste
# Teste views
SELECT * FROM vw_emp_dept_local;
# Teste trigger delete
DELETE FROM usuario WHERE id = 1;
SELECT * FROM auditoria_usuario;
# Teste trigger update
UPDATE colaborador SET salario = 5500 WHERE id = 1;
SELECT * FROM log_salario;
```

## 📚 Conceitos Aplicados

| Conceito | Aplicação |
|----------|-----------|
| CREATE VIEW | Simplifica queries complexas, encapsula lógica |
| CREATE USER / GRANT | Controle de acesso granular (view-level) |
| BEFORE DELETE Trigger | Captura dados em `OLD` antes da remoção |
| BEFORE UPDATE Trigger | Acessa `OLD` e `NEW` para auditoria/validação |
| FLUSH PRIVILEGES | Recarrega permissões imediatamente |

## 👤 Autor

**Enzo Vieira**
- GitHub: [@Enzo-Vieira-DIO](https://github.com/Enzo-Vieira-DIO)
- LinkedIn: [Enzo Vieira](https://linkedin.com/in/enzovieira)

---

*Formação SQL Database Specialist — Digital Innovation One*