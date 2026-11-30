-- =====================================================================
-- FoodConnect - Entrega final
-- 10 - Índices adicionais, escolhidos pelas consultas reais do sistema
-- (as colunas de FK já recebem índice automático do InnoDB).
-- =====================================================================
USE foodconnect_db;

-- Já existiam (01_foodconnect_ddl.sql):
--   idx_excedente_status_validade (status, data_validade)   -> lista de excedentes disponíveis
--   idx_excedente_est_cadastro    (id_estabelecimento, data_cadastro) -> histórico semanal e previsão
--   idx_doacao_instituicao_status (id_instituicao, status)  -> "minhas doações"

-- Novos:
-- Histórico da instituição por período (tela Minhas doações e relatórios).
CREATE INDEX idx_doacao_inst_data ON doacao (id_instituicao, data_solicitacao);
-- Indicadores mês a mês: filtra por status e agrupa pela data de retirada.
CREATE INDEX idx_doacao_status_retirada ON doacao (status, data_retirada);
