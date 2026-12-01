-- =============================================================================
-- EOBD — Esquema operacional do BD Feedback (Seção 5.4.1)
-- SGBD: PostgreSQL 16 (decisão da Seção 5.4). Autor: Gabriel Tessarolo.
--
-- Fonte única das tabelas descritas em EOBD-01 a EOBD-04. Derivado do
-- ECBD-01 a ECBD-04, do DDC e das restrições RI01 a RI10 da Seção 5.3.
-- Rodar como superusuário num banco vazio:
--   psql -v ON_ERROR_STOP=1 -d bd_feedback -f eobd-bd-feedback.sql
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Papéis (MEC08): o dono do esquema faz as migrações; a aplicação usa um papel
-- sem UPDATE/DELETE nas tabelas somente inclusão.
-- -----------------------------------------------------------------------------
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'sf_dono') THEN
    CREATE ROLE sf_dono NOLOGIN;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'sf_aplicacao') THEN
    CREATE ROLE sf_aplicacao LOGIN;  -- senha definida por variável de ambiente (MEC15)
  END IF;
END $$;

CREATE SCHEMA IF NOT EXISTS feedback AUTHORIZATION sf_dono;
SET search_path TO feedback;
-- Todos os objetos abaixo pertencem ao dono do esquema, e não ao superusuário.
SET ROLE sf_dono;

-- =============================================================================
-- EOBD-01 — Organização e catálogo de competências (ECBD-01)
-- =============================================================================

CREATE TABLE cargo (
  id             UUID         NOT NULL DEFAULT gen_random_uuid(),
  nome           VARCHAR(100) NOT NULL,
  ativo          BOOLEAN      NOT NULL DEFAULT TRUE,
  criado_em      TIMESTAMPTZ  NOT NULL DEFAULT now(),
  atualizado_em  TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT pk_cargo PRIMARY KEY (id),
  CONSTRAINT uq_cargo_nome UNIQUE (nome)
);

-- "time" é palavra-chave não reservada no PostgreSQL; o nome é aceito sem aspas.
CREATE TABLE time (
  id             UUID         NOT NULL DEFAULT gen_random_uuid(),
  nome           VARCHAR(100) NOT NULL,
  id_gestor      UUID,
  ativo          BOOLEAN      NOT NULL DEFAULT TRUE,
  criado_em      TIMESTAMPTZ  NOT NULL DEFAULT now(),
  atualizado_em  TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT pk_time PRIMARY KEY (id),
  CONSTRAINT uq_time_nome UNIQUE (nome)
  -- fk_time_gestor é criada depois de usuario (referência circular)
);

CREATE TABLE usuario (
  id                     UUID         NOT NULL DEFAULT gen_random_uuid(),
  nome                   VARCHAR(150) NOT NULL,
  email                  VARCHAR(254) NOT NULL,
  perfil                 VARCHAR(12)  NOT NULL,
  id_cargo               UUID         NOT NULL,
  id_time                UUID,
  ativo                  BOOLEAN      NOT NULL DEFAULT TRUE,
  desativado_em          TIMESTAMPTZ,
  anonimizado_em         TIMESTAMPTZ,
  ciencia_finalidade_em  TIMESTAMPTZ,
  criado_em              TIMESTAMPTZ  NOT NULL DEFAULT now(),
  atualizado_em          TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT pk_usuario PRIMARY KEY (id),
  CONSTRAINT uq_usuario_email UNIQUE (email),
  CONSTRAINT ck_usuario_email_minusculo CHECK (email = lower(email)),
  CONSTRAINT ck_usuario_perfil CHECK (perfil IN ('COLABORADOR', 'GESTOR', 'RH')),
  CONSTRAINT ck_usuario_desativacao CHECK (ativo OR desativado_em IS NOT NULL),
  CONSTRAINT fk_usuario_cargo FOREIGN KEY (id_cargo) REFERENCES cargo (id),
  CONSTRAINT fk_usuario_time  FOREIGN KEY (id_time)  REFERENCES time (id)
);

ALTER TABLE time
  ADD CONSTRAINT fk_time_gestor FOREIGN KEY (id_gestor) REFERENCES usuario (id);

CREATE TABLE credencial (
  id_usuario            UUID         NOT NULL,
  verificador_senha     VARCHAR(255) NOT NULL,
  parametros_derivacao  VARCHAR(100) NOT NULL,
  tentativas_falhas     SMALLINT     NOT NULL DEFAULT 0,
  bloqueada_ate         TIMESTAMPTZ,
  alterada_em           TIMESTAMPTZ  NOT NULL DEFAULT now(),
  criado_em             TIMESTAMPTZ  NOT NULL DEFAULT now(),
  atualizado_em         TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT pk_credencial PRIMARY KEY (id_usuario),
  CONSTRAINT ck_credencial_tentativas CHECK (tentativas_falhas >= 0),
  CONSTRAINT fk_credencial_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id)
);

CREATE TABLE competencia (
  id                  UUID         NOT NULL DEFAULT gen_random_uuid(),
  nome                VARCHAR(100) NOT NULL,
  descricao           VARCHAR(500),
  indicador_sugerido  VARCHAR(300),
  ativo               BOOLEAN      NOT NULL DEFAULT TRUE,
  criado_em           TIMESTAMPTZ  NOT NULL DEFAULT now(),
  atualizado_em       TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT pk_competencia PRIMARY KEY (id),
  CONSTRAINT uq_competencia_nome UNIQUE (nome)
);

CREATE TABLE competencia_cargo (
  id_competencia  UUID        NOT NULL,
  id_cargo        UUID        NOT NULL,
  ativo           BOOLEAN     NOT NULL DEFAULT TRUE,
  criado_em       TIMESTAMPTZ NOT NULL DEFAULT now(),
  atualizado_em   TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT pk_competencia_cargo PRIMARY KEY (id_competencia, id_cargo),
  CONSTRAINT fk_compcargo_competencia FOREIGN KEY (id_competencia) REFERENCES competencia (id),
  CONSTRAINT fk_compcargo_cargo       FOREIGN KEY (id_cargo)       REFERENCES cargo (id)
);

CREATE TABLE competencia_especifica (
  id              UUID        NOT NULL DEFAULT gen_random_uuid(),
  id_colaborador  UUID        NOT NULL,
  id_competencia  UUID        NOT NULL,
  id_gestor       UUID        NOT NULL,
  ativo           BOOLEAN     NOT NULL DEFAULT TRUE,
  criado_em       TIMESTAMPTZ NOT NULL DEFAULT now(),
  atualizado_em   TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT pk_competencia_especifica PRIMARY KEY (id),
  CONSTRAINT fk_compesp_colaborador FOREIGN KEY (id_colaborador) REFERENCES usuario (id),
  CONSTRAINT fk_compesp_competencia FOREIGN KEY (id_competencia) REFERENCES competencia (id),
  CONSTRAINT fk_compesp_gestor      FOREIGN KEY (id_gestor)      REFERENCES usuario (id)
);
-- Único entre os vínculos ativos (DDC): índice único parcial.
CREATE UNIQUE INDEX uq_compesp_ativa
  ON competencia_especifica (id_colaborador, id_competencia) WHERE ativo;

-- =============================================================================
-- EOBD-03 — Rodada de avaliação (ECBD-03)
-- Criada antes do EOBD-02 porque FEEDBACK e PLANO_ACAO referenciam RODADA.
-- =============================================================================

CREATE TABLE rodada (
  id                   UUID         NOT NULL DEFAULT gen_random_uuid(),
  id_gestor            UUID         NOT NULL,
  id_time              UUID         NOT NULL,
  nome                 VARCHAR(150) NOT NULL,
  prazo                DATE         NOT NULL,
  anonima_entre_pares  BOOLEAN      NOT NULL,
  status               VARCHAR(10)  NOT NULL DEFAULT 'ABERTA',
  aberta_em            TIMESTAMPTZ  NOT NULL DEFAULT now(),
  encerrada_em         TIMESTAMPTZ,
  criado_em            TIMESTAMPTZ  NOT NULL DEFAULT now(),
  atualizado_em        TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT pk_rodada PRIMARY KEY (id),
  CONSTRAINT ck_rodada_status CHECK (status IN ('ABERTA', 'ENCERRADA', 'CANCELADA')),
  CONSTRAINT ck_rodada_encerrada CHECK (status <> 'ENCERRADA' OR encerrada_em IS NOT NULL),
  CONSTRAINT fk_rodada_gestor FOREIGN KEY (id_gestor) REFERENCES usuario (id),
  CONSTRAINT fk_rodada_time   FOREIGN KEY (id_time)   REFERENCES time (id)
);

CREATE TABLE rodada_participante (
  id_rodada      UUID        NOT NULL,
  id_usuario     UUID        NOT NULL,
  criado_em      TIMESTAMPTZ NOT NULL DEFAULT now(),
  atualizado_em  TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT pk_rodada_participante PRIMARY KEY (id_rodada, id_usuario),
  CONSTRAINT fk_rodpart_rodada  FOREIGN KEY (id_rodada)  REFERENCES rodada (id),
  CONSTRAINT fk_rodpart_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id)
);

CREATE TABLE rodada_competencia (
  id                     UUID         NOT NULL DEFAULT gen_random_uuid(),
  id_rodada              UUID         NOT NULL,
  id_competencia_origem  UUID         NOT NULL,
  nome_copia             VARCHAR(100) NOT NULL,
  descricao_copia        VARCHAR(500),
  nota_minima            SMALLINT     NOT NULL DEFAULT 1,
  nota_maxima            SMALLINT     NOT NULL DEFAULT 5,
  ordem                  SMALLINT     NOT NULL,
  criado_em              TIMESTAMPTZ  NOT NULL DEFAULT now(),
  atualizado_em          TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT pk_rodada_competencia PRIMARY KEY (id),
  CONSTRAINT uq_rodcomp_origem UNIQUE (id_rodada, id_competencia_origem),
  CONSTRAINT uq_rodcomp_ordem  UNIQUE (id_rodada, ordem),
  CONSTRAINT ck_rodcomp_escala CHECK (nota_minima >= 1 AND nota_maxima <= 5 AND nota_minima < nota_maxima),
  CONSTRAINT ck_rodcomp_ordem  CHECK (ordem > 0),
  CONSTRAINT fk_rodcomp_rodada      FOREIGN KEY (id_rodada)             REFERENCES rodada (id),
  CONSTRAINT fk_rodcomp_competencia FOREIGN KEY (id_competencia_origem) REFERENCES competencia (id)
);

CREATE TABLE avaliacao (
  id                UUID          NOT NULL DEFAULT gen_random_uuid(),
  id_rodada         UUID          NOT NULL,
  id_avaliador      UUID          NOT NULL,
  id_avaliado       UUID          NOT NULL,
  relacao           VARCHAR(6)    NOT NULL,
  status            VARCHAR(8)    NOT NULL DEFAULT 'PENDENTE',
  comentario_fatos  VARCHAR(2000),
  enviada_em        TIMESTAMPTZ,
  criado_em         TIMESTAMPTZ   NOT NULL DEFAULT now(),
  atualizado_em     TIMESTAMPTZ   NOT NULL DEFAULT now(),
  CONSTRAINT pk_avaliacao PRIMARY KEY (id),
  CONSTRAINT uq_avaliacao_par UNIQUE (id_rodada, id_avaliador, id_avaliado),
  CONSTRAINT ck_avaliacao_relacao CHECK (relacao IN ('AUTO', 'PAR', 'GESTOR')),
  CONSTRAINT ck_avaliacao_auto CHECK ((relacao = 'AUTO') = (id_avaliador = id_avaliado)),
  CONSTRAINT ck_avaliacao_status CHECK (status IN ('PENDENTE', 'RASCUNHO', 'ENVIADA')),
  CONSTRAINT ck_avaliacao_envio CHECK (
    status <> 'ENVIADA'
    OR (enviada_em IS NOT NULL AND comentario_fatos IS NOT NULL AND btrim(comentario_fatos) <> '')
  ),
  -- RI05: avaliador e avaliado são participantes da rodada.
  CONSTRAINT fk_avaliacao_avaliador FOREIGN KEY (id_rodada, id_avaliador)
    REFERENCES rodada_participante (id_rodada, id_usuario),
  CONSTRAINT fk_avaliacao_avaliado  FOREIGN KEY (id_rodada, id_avaliado)
    REFERENCES rodada_participante (id_rodada, id_usuario)
);

CREATE TABLE resposta_avaliacao (
  id                     UUID        NOT NULL DEFAULT gen_random_uuid(),
  id_avaliacao           UUID        NOT NULL,
  id_rodada_competencia  UUID        NOT NULL,
  nota                   SMALLINT    NOT NULL,
  criado_em              TIMESTAMPTZ NOT NULL DEFAULT now(),
  atualizado_em          TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT pk_resposta_avaliacao PRIMARY KEY (id),
  CONSTRAINT uq_resposta_competencia UNIQUE (id_avaliacao, id_rodada_competencia),
  CONSTRAINT ck_resposta_nota CHECK (nota BETWEEN 1 AND 5),
  CONSTRAINT fk_resposta_avaliacao   FOREIGN KEY (id_avaliacao)          REFERENCES avaliacao (id),
  CONSTRAINT fk_resposta_competencia FOREIGN KEY (id_rodada_competencia) REFERENCES rodada_competencia (id)
);

-- =============================================================================
-- EOBD-02 — Feedback, conversa agendada e plano de ação (ECBD-02)
-- =============================================================================

CREATE TABLE feedback (
  id                UUID          NOT NULL DEFAULT gen_random_uuid(),
  id_emissor        UUID          NOT NULL,
  id_receptor       UUID          NOT NULL,
  tipo              VARCHAR(11)   NOT NULL,
  fato              VARCHAR(2000) NOT NULL,
  texto             VARCHAR(4000),
  id_competencia    UUID,
  id_rodada_origem  UUID,
  criado_em         TIMESTAMPTZ   NOT NULL DEFAULT now(),
  atualizado_em     TIMESTAMPTZ   NOT NULL DEFAULT now(),
  CONSTRAINT pk_feedback PRIMARY KEY (id),
  CONSTRAINT ck_feedback_tipo CHECK (tipo IN ('POSITIVO', 'CONSTRUTIVO')),
  CONSTRAINT ck_feedback_partes CHECK (id_emissor <> id_receptor),          -- RI03
  CONSTRAINT ck_feedback_fato CHECK (btrim(fato) <> ''),                    -- RI03, RN01
  CONSTRAINT fk_feedback_emissor     FOREIGN KEY (id_emissor)       REFERENCES usuario (id),
  CONSTRAINT fk_feedback_receptor    FOREIGN KEY (id_receptor)      REFERENCES usuario (id),
  CONSTRAINT fk_feedback_competencia FOREIGN KEY (id_competencia)   REFERENCES competencia (id),
  CONSTRAINT fk_feedback_rodada      FOREIGN KEY (id_rodada_origem) REFERENCES rodada (id)
);

CREATE TABLE comentario (
  id             UUID          NOT NULL DEFAULT gen_random_uuid(),
  id_feedback    UUID          NOT NULL,
  id_autor       UUID          NOT NULL,
  texto          VARCHAR(2000) NOT NULL,
  criado_em      TIMESTAMPTZ   NOT NULL DEFAULT now(),
  atualizado_em  TIMESTAMPTZ   NOT NULL DEFAULT now(),
  CONSTRAINT pk_comentario PRIMARY KEY (id),
  CONSTRAINT ck_comentario_texto CHECK (btrim(texto) <> ''),
  CONSTRAINT fk_comentario_feedback FOREIGN KEY (id_feedback) REFERENCES feedback (id),
  CONSTRAINT fk_comentario_autor    FOREIGN KEY (id_autor)    REFERENCES usuario (id)
);

CREATE TABLE conversa_agendada (
  id               UUID         NOT NULL DEFAULT gen_random_uuid(),
  id_gestor        UUID         NOT NULL,
  id_participante  UUID         NOT NULL,
  id_feedback      UUID,
  data_hora        TIMESTAMPTZ  NOT NULL,
  assunto          VARCHAR(150),
  criado_em        TIMESTAMPTZ  NOT NULL DEFAULT now(),
  atualizado_em    TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT pk_conversa_agendada PRIMARY KEY (id),
  CONSTRAINT fk_conversa_gestor       FOREIGN KEY (id_gestor)       REFERENCES usuario (id),
  CONSTRAINT fk_conversa_participante FOREIGN KEY (id_participante) REFERENCES usuario (id),
  CONSTRAINT fk_conversa_feedback     FOREIGN KEY (id_feedback)     REFERENCES feedback (id)
);

CREATE TABLE plano_acao (
  id                  UUID         NOT NULL DEFAULT gen_random_uuid(),
  id_colaborador      UUID         NOT NULL,
  id_gestor           UUID         NOT NULL,
  objetivo            VARCHAR(300) NOT NULL,
  indicador           VARCHAR(300),
  data_final          DATE         NOT NULL,
  status              VARCHAR(12)  NOT NULL DEFAULT 'EM_ANDAMENTO',
  resultado           VARCHAR(12),
  encerrado_em        TIMESTAMPTZ,
  id_feedback_origem  UUID,
  id_rodada_origem    UUID,
  criado_em           TIMESTAMPTZ  NOT NULL DEFAULT now(),
  atualizado_em       TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT pk_plano_acao PRIMARY KEY (id),
  CONSTRAINT ck_plano_status CHECK (status IN ('EM_ANDAMENTO', 'ENCERRADO')),
  CONSTRAINT ck_plano_resultado CHECK (resultado IN ('MELHOROU', 'NAO_MELHOROU')),
  CONSTRAINT ck_plano_encerramento CHECK (                                   -- RI08
       (status = 'ENCERRADO'    AND resultado IS NOT NULL AND encerrado_em IS NOT NULL)
    OR (status = 'EM_ANDAMENTO' AND resultado IS NULL     AND encerrado_em IS NULL)
  ),
  CONSTRAINT fk_plano_colaborador FOREIGN KEY (id_colaborador)     REFERENCES usuario (id),
  CONSTRAINT fk_plano_gestor      FOREIGN KEY (id_gestor)          REFERENCES usuario (id),
  CONSTRAINT fk_plano_feedback    FOREIGN KEY (id_feedback_origem) REFERENCES feedback (id),
  CONSTRAINT fk_plano_rodada      FOREIGN KEY (id_rodada_origem)   REFERENCES rodada (id)
);

CREATE TABLE acao_plano (
  id              UUID         NOT NULL DEFAULT gen_random_uuid(),
  id_plano        UUID         NOT NULL,
  descricao       VARCHAR(300) NOT NULL,
  id_responsavel  UUID,
  concluida       BOOLEAN      NOT NULL DEFAULT FALSE,
  ativo           BOOLEAN      NOT NULL DEFAULT TRUE,
  criado_em       TIMESTAMPTZ  NOT NULL DEFAULT now(),
  atualizado_em   TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT pk_acao_plano PRIMARY KEY (id),
  CONSTRAINT fk_acao_plano       FOREIGN KEY (id_plano)       REFERENCES plano_acao (id),
  CONSTRAINT fk_acao_responsavel FOREIGN KEY (id_responsavel) REFERENCES usuario (id)
);

CREATE TABLE checkin_previsto (
  id             UUID        NOT NULL DEFAULT gen_random_uuid(),
  id_plano       UUID        NOT NULL,
  data_prevista  DATE        NOT NULL,
  criado_em      TIMESTAMPTZ NOT NULL DEFAULT now(),
  atualizado_em  TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT pk_checkin_previsto PRIMARY KEY (id),
  CONSTRAINT uq_checkin_data UNIQUE (id_plano, data_prevista),             -- RI09
  CONSTRAINT fk_checkin_plano FOREIGN KEY (id_plano) REFERENCES plano_acao (id)
);

CREATE TABLE registro_checkin (
  id                   UUID          NOT NULL DEFAULT gen_random_uuid(),
  id_checkin_previsto  UUID          NOT NULL,
  id_autor             UUID          NOT NULL,
  comentario           VARCHAR(1000) NOT NULL,
  criado_em            TIMESTAMPTZ   NOT NULL DEFAULT now(),
  atualizado_em        TIMESTAMPTZ   NOT NULL DEFAULT now(),
  CONSTRAINT pk_registro_checkin PRIMARY KEY (id),
  CONSTRAINT ck_regcheckin_comentario CHECK (btrim(comentario) <> ''),
  CONSTRAINT fk_regcheckin_previsto FOREIGN KEY (id_checkin_previsto) REFERENCES checkin_previsto (id),
  CONSTRAINT fk_regcheckin_autor    FOREIGN KEY (id_autor)            REFERENCES usuario (id)
);

-- =============================================================================
-- EOBD-04 — Notificação, auditoria e sessão (ECBD-04)
-- =============================================================================

CREATE TABLE notificacao (
  id               UUID         NOT NULL DEFAULT gen_random_uuid(),
  id_destinatario  UUID         NOT NULL,
  tipo             VARCHAR(20)  NOT NULL,
  mensagem         VARCHAR(300) NOT NULL,
  entidade_ref     VARCHAR(50)  NOT NULL,
  id_ref           UUID         NOT NULL,
  chave_envio      VARCHAR(150) NOT NULL,
  lida_em          TIMESTAMPTZ,
  criado_em        TIMESTAMPTZ  NOT NULL DEFAULT now(),  -- "criada_em" do DDC
  atualizado_em    TIMESTAMPTZ  NOT NULL DEFAULT now(),
  CONSTRAINT pk_notificacao PRIMARY KEY (id),
  CONSTRAINT uq_notificacao_chave UNIQUE (chave_envio),                    -- RI10
  CONSTRAINT ck_notificacao_tipo CHECK (tipo IN (
    'NOVO_FEEDBACK', 'NOVO_COMENTARIO', 'CONVERSA_AGENDADA', 'LEMBRETE_CONVERSA',
    'PLANO_CRIADO', 'PLANO_ENCERRADO', 'LEMBRETE_CHECKIN', 'RODADA_ABERTA',
    'PRAZO_RODADA', 'RESULTADO_RODADA')),
  CONSTRAINT fk_notificacao_destinatario FOREIGN KEY (id_destinatario) REFERENCES usuario (id)
);

CREATE TABLE evento_auditoria (
  id             UUID         NOT NULL DEFAULT gen_random_uuid(),
  id_ator        UUID,
  operacao       VARCHAR(30)  NOT NULL,
  entidade       VARCHAR(50)  NOT NULL,
  id_alvo        UUID         NOT NULL,
  id_requisicao  VARCHAR(64),
  ocorrido_em    TIMESTAMPTZ  NOT NULL DEFAULT now(),
  metadados      JSONB,
  CONSTRAINT pk_evento_auditoria PRIMARY KEY (id),
  CONSTRAINT ck_auditoria_operacao CHECK (operacao IN (
    'LOGIN', 'FALHA_LOGIN', 'BLOQUEIO', 'CRIAR', 'ALTERAR', 'DESATIVAR',
    'ABRIR', 'ENVIAR', 'ENCERRAR', 'ANONIMIZAR')),
  CONSTRAINT fk_auditoria_ator FOREIGN KEY (id_ator) REFERENCES usuario (id)
  -- id_alvo é referência lógica, sem FK (DDC).
);

CREATE TABLE sessao (
  id                VARCHAR(128) NOT NULL,
  id_usuario        UUID         NOT NULL,
  token_csrf        VARCHAR(128) NOT NULL,
  criada_em         TIMESTAMPTZ  NOT NULL DEFAULT now(),
  ultimo_acesso_em  TIMESTAMPTZ  NOT NULL DEFAULT now(),
  expira_em         TIMESTAMPTZ  NOT NULL,
  CONSTRAINT pk_sessao PRIMARY KEY (id),
  CONSTRAINT ck_sessao_expiracao CHECK (expira_em > criada_em),
  CONSTRAINT fk_sessao_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id)
);

-- =============================================================================
-- RI01 — Avaliação e respostas deixam de ser alteráveis depois do envio.
-- A permissão (GRANT) não distingue linhas; por isso um gatilho complementa.
-- =============================================================================

CREATE FUNCTION fn_bloquear_avaliacao_enviada() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
  v_status VARCHAR(8);
BEGIN
  IF TG_TABLE_NAME = 'avaliacao' THEN
    v_status := OLD.status;
  ELSE
    SELECT a.status INTO v_status FROM avaliacao a WHERE a.id = OLD.id_avaliacao;
  END IF;
  IF v_status = 'ENVIADA' THEN
    RAISE EXCEPTION 'RI01: % de avaliação enviada não pode ser alterada', TG_TABLE_NAME
      USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$;

CREATE TRIGGER tg_avaliacao_imutavel
  BEFORE UPDATE ON avaliacao
  FOR EACH ROW EXECUTE FUNCTION fn_bloquear_avaliacao_enviada();

CREATE TRIGGER tg_resposta_imutavel
  BEFORE UPDATE ON resposta_avaliacao
  FOR EACH ROW EXECUTE FUNCTION fn_bloquear_avaliacao_enviada();

-- =============================================================================
-- Índices (MEC13, RNF31). Chaves primárias e únicas já criam índice próprio.
-- =============================================================================

CREATE INDEX ix_usuario_time            ON usuario (id_time);
CREATE INDEX ix_usuario_retencao        ON usuario (desativado_em) WHERE NOT ativo AND anonimizado_em IS NULL;
CREATE INDEX ix_time_gestor             ON time (id_gestor);
CREATE INDEX ix_compcargo_cargo         ON competencia_cargo (id_cargo) WHERE ativo;

CREATE INDEX ix_feedback_receptor_data  ON feedback (id_receptor, criado_em DESC);
CREATE INDEX ix_feedback_emissor_data   ON feedback (id_emissor, criado_em DESC);
CREATE INDEX ix_feedback_competencia    ON feedback (id_competencia);
CREATE INDEX ix_feedback_rodada         ON feedback (id_rodada_origem);
CREATE INDEX ix_comentario_feedback     ON comentario (id_feedback, criado_em);
CREATE INDEX ix_conversa_participante   ON conversa_agendada (id_participante, data_hora);
CREATE INDEX ix_conversa_gestor         ON conversa_agendada (id_gestor, data_hora);
CREATE INDEX ix_conversa_data           ON conversa_agendada (data_hora);
CREATE INDEX ix_plano_colaborador       ON plano_acao (id_colaborador, status);
CREATE INDEX ix_plano_gestor            ON plano_acao (id_gestor, status);
CREATE INDEX ix_plano_atrasado          ON plano_acao (data_final) WHERE status = 'EM_ANDAMENTO';
CREATE INDEX ix_acao_plano              ON acao_plano (id_plano) WHERE ativo;
CREATE INDEX ix_checkin_data            ON checkin_previsto (data_prevista);
CREATE INDEX ix_regcheckin_previsto     ON registro_checkin (id_checkin_previsto);

CREATE INDEX ix_rodada_time             ON rodada (id_time, aberta_em DESC);
CREATE INDEX ix_rodada_aberta_prazo     ON rodada (prazo) WHERE status = 'ABERTA';
CREATE INDEX ix_rodpart_usuario         ON rodada_participante (id_usuario);
CREATE INDEX ix_rodcomp_origem          ON rodada_competencia (id_competencia_origem);
CREATE INDEX ix_avaliacao_avaliador     ON avaliacao (id_avaliador, status);
CREATE INDEX ix_avaliacao_avaliado      ON avaliacao (id_rodada, id_avaliado);
CREATE INDEX ix_resposta_competencia    ON resposta_avaliacao (id_rodada_competencia);

CREATE INDEX ix_notificacao_nao_lida    ON notificacao (id_destinatario, criado_em DESC) WHERE lida_em IS NULL;
CREATE INDEX ix_auditoria_alvo          ON evento_auditoria (entidade, id_alvo);
CREATE INDEX ix_auditoria_ator_data     ON evento_auditoria (id_ator, ocorrido_em DESC);
CREATE INDEX ix_auditoria_data          ON evento_auditoria (ocorrido_em DESC);
CREATE INDEX ix_sessao_usuario          ON sessao (id_usuario);
CREATE INDEX ix_sessao_expiracao        ON sessao (expira_em);

-- =============================================================================
-- Permissões por tabela (MEC08, RI01, RI02). Nenhuma tabela de negócio recebe
-- DELETE; as somente inclusão também não recebem UPDATE.
-- =============================================================================

GRANT USAGE ON SCHEMA feedback TO sf_aplicacao;

-- Cadastro e dados com estado: inclusão, leitura e alteração.
GRANT SELECT, INSERT, UPDATE ON
  cargo, time, usuario, credencial, competencia, competencia_cargo,
  competencia_especifica, rodada, avaliacao, resposta_avaliacao,
  conversa_agendada, plano_acao, acao_plano, notificacao
  TO sf_aplicacao;

-- Somente inclusão (RI01) e composição congelada da rodada (RI06).
GRANT SELECT, INSERT ON
  feedback, comentario, registro_checkin, evento_auditoria,
  rodada_participante, rodada_competencia, checkin_previsto
  TO sf_aplicacao;

-- Única exclusão física permitida (RI02).
GRANT SELECT, INSERT, UPDATE, DELETE ON sessao TO sf_aplicacao;
