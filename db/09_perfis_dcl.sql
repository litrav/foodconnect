-- =====================================================================
-- FoodConnect - Entrega final
-- 09 - Perfis de acesso (DCL): CREATE ROLE / CREATE USER / GRANT / REVOKE
-- Troque as senhas 'TROQUE_...' antes de rodar fora do ambiente de teste.
-- =====================================================================
USE foodconnect_db;

-- Perfis (roles) do MySQL 8: as permissões ficam no perfil e os usuários herdam.
CREATE ROLE IF NOT EXISTS 'fc_admin_dados', 'fc_gerente', 'fc_operador', 'fc_analista';

-- Administrador de dados: tudo no banco do projeto, mas sem repassar permissão (sem GRANT OPTION).
GRANT ALL PRIVILEGES ON foodconnect_db.* TO 'fc_admin_dados';

-- Gerente: lê tudo, atualiza excedentes e doações e executa as procedures (previsão, vencidos).
GRANT SELECT ON foodconnect_db.* TO 'fc_gerente';
GRANT UPDATE ON foodconnect_db.excedente TO 'fc_gerente';
GRANT UPDATE ON foodconnect_db.doacao TO 'fc_gerente';
GRANT EXECUTE ON foodconnect_db.* TO 'fc_gerente';

-- Operador (balcão do estabelecimento ou da ONG): cadastra e atualiza excedentes e doações,
-- lê só o que precisa. Não enxerga usuário (senha_hash) nem a auditoria.
GRANT SELECT ON foodconnect_db.alimento           TO 'fc_operador';
GRANT SELECT ON foodconnect_db.categoria_alimento TO 'fc_operador';
GRANT SELECT ON foodconnect_db.excedente          TO 'fc_operador';
GRANT SELECT ON foodconnect_db.doacao             TO 'fc_operador';
GRANT SELECT ON foodconnect_db.vw_excedentes_disponiveis TO 'fc_operador';
GRANT INSERT, UPDATE ON foodconnect_db.excedente  TO 'fc_operador';
GRANT INSERT, UPDATE ON foodconnect_db.doacao     TO 'fc_operador';

-- Analista: só consulta as views de indicadores e previsão (nenhuma tabela, nenhum dado de login).
GRANT SELECT ON foodconnect_db.vw_indicadores           TO 'fc_analista';
GRANT SELECT ON foodconnect_db.vw_indicadores_mensais   TO 'fc_analista';
GRANT SELECT ON foodconnect_db.vw_previsao_semana_atual TO 'fc_analista';
GRANT SELECT ON foodconnect_db.vw_acuracia_previsao     TO 'fc_analista';

-- Usuários nominais, cada um com o seu perfil.
CREATE USER IF NOT EXISTS 'pedro_dba'@'%'     IDENTIFIED BY 'TROQUE_SENHA_1';
CREATE USER IF NOT EXISTS 'joao_gerente'@'%'  IDENTIFIED BY 'TROQUE_SENHA_2';
CREATE USER IF NOT EXISTS 'balcao_op'@'%'     IDENTIFIED BY 'TROQUE_SENHA_3';
CREATE USER IF NOT EXISTS 'prof_analista'@'%' IDENTIFIED BY 'TROQUE_SENHA_4';

GRANT 'fc_admin_dados' TO 'pedro_dba'@'%';
GRANT 'fc_gerente'     TO 'joao_gerente'@'%';
GRANT 'fc_operador'    TO 'balcao_op'@'%';
GRANT 'fc_analista'    TO 'prof_analista'@'%';
SET DEFAULT ROLE ALL TO 'pedro_dba'@'%', 'joao_gerente'@'%', 'balcao_op'@'%', 'prof_analista'@'%';

-- Usuário da API: ver 05_usuario_aplicacao.sql (SELECT, INSERT, UPDATE e EXECUTE; sem DELETE e sem DDL).

-- REVOKE: retirar uma permissão sem apagar o usuário.
-- Exemplo: o operador deixa de poder alterar doações (só registrar novas).
REVOKE UPDATE ON foodconnect_db.doacao FROM 'fc_operador';
-- Exemplo: o gerente perde o direito de executar procedures.
REVOKE EXECUTE ON foodconnect_db.* FROM 'fc_gerente';

-- Conferência
SHOW GRANTS FOR 'balcao_op'@'%' USING 'fc_operador';
SHOW GRANTS FOR 'prof_analista'@'%' USING 'fc_analista';
