-- =====================================================================
-- ConectaDoa · database/schema.sql
-- Projeto Integrador Extensionista II · Atividade 2
--
-- Cria o banco do zero a partir do MER do PIE I.
-- Atenção: o DROP DATABASE apaga os dados existentes (use só em desenvolvimento).
-- Requer MySQL 8.0.16 ou mais novo (ou MariaDB 10.4+) para as regras CHECK.
--
-- Tabelas:
--   usuario      voluntários que entram no sistema (login)  (entidade)
--   doador       pessoas e empresas que doam                  (entidade)
--   categoria    grupos de itens: alimento, higiene...        (entidade)
--   item         catálogo do que a ONG recebe                 (entidade, 1:N com categoria)
--   doacao       registro de cada doação recebida             (entidade, 1:N com doador)
--   doacao_item  itens e quantidades de cada doação           (associativa, N:N doacao x item)
--
-- LGPD: guardamos apenas nome, e-mail e telefone do doador, que a ONG usa
-- para agradecer e avisar sobre campanhas. CPF e endereço ficaram de fora
-- porque o sistema não tem uso para eles.
-- =====================================================================

SET NAMES utf8mb4;

DROP DATABASE IF EXISTS conectadoa;
CREATE DATABASE conectadoa CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE conectadoa;


-- ---------------------------------------------------------------------
-- usuario: voluntários que acessam o sistema (login com JWT)
-- A senha nunca é guardada: só o hash bcrypt (60 caracteres).
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
  id_usuario INT AUTO_INCREMENT PRIMARY KEY,
  nome       VARCHAR(100) NOT NULL,
  email      VARCHAR(100) NOT NULL UNIQUE,
  senha_hash CHAR(60) NOT NULL,
  criado_em  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

  CONSTRAINT ck_usuario_nome  CHECK (CHAR_LENGTH(TRIM(nome)) >= 2),
  CONSTRAINT ck_usuario_email CHECK (email LIKE '_%@_%._%')
);


-- ---------------------------------------------------------------------
-- doador: quem faz as doações (pessoa física ou empresa/instituição)
-- ---------------------------------------------------------------------
CREATE TABLE doador (
  id_doador     INT AUTO_INCREMENT PRIMARY KEY,
  nome          VARCHAR(150) NOT NULL,
  email         VARCHAR(100) UNIQUE,
  telefone      VARCHAR(20),
  data_cadastro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

  -- o nome não pode ser vazio nem só espaços
  CONSTRAINT ck_doador_nome     CHECK (CHAR_LENGTH(TRIM(nome)) >= 2),
  -- e-mail, quando informado, precisa ter o formato algo@dominio.ext
  CONSTRAINT ck_doador_email    CHECK (email IS NULL OR email LIKE '_%@_%._%'),
  -- telefone, quando informado, só com dígitos, espaços, parênteses, + e -
  CONSTRAINT ck_doador_telefone CHECK (telefone IS NULL OR telefone REGEXP '^[0-9 ()+-]{8,20}$'),
  -- a ONG precisa de pelo menos uma forma de contato com o doador
  CONSTRAINT ck_doador_contato  CHECK (email IS NOT NULL OR telefone IS NOT NULL)
);


-- ---------------------------------------------------------------------
-- categoria: agrupa os itens do catálogo (Alimento, Higiene, Vestuário...)
-- ---------------------------------------------------------------------
CREATE TABLE categoria (
  id_categoria INT AUTO_INCREMENT PRIMARY KEY,
  nome         VARCHAR(60) NOT NULL UNIQUE,

  CONSTRAINT ck_categoria_nome CHECK (CHAR_LENGTH(TRIM(nome)) >= 2)
);


-- ---------------------------------------------------------------------
-- item: catálogo do que a ONG recebe. Cada item pertence a uma categoria (1:N)
-- ---------------------------------------------------------------------
CREATE TABLE item (
  id_item      INT AUTO_INCREMENT PRIMARY KEY,
  id_categoria INT NOT NULL,
  nome         VARCHAR(150) NOT NULL,
  unidade      VARCHAR(20) NOT NULL DEFAULT 'unidade',

  -- o mesmo item não pode ser cadastrado duas vezes na mesma categoria
  CONSTRAINT uq_item_categoria_nome UNIQUE (id_categoria, nome),
  CONSTRAINT ck_item_nome    CHECK (CHAR_LENGTH(TRIM(nome)) >= 2),
  -- unidades de medida aceitas pela ONG
  CONSTRAINT ck_item_unidade CHECK (unidade IN ('unidade', 'pacote', 'caixa', 'lata',
                                                'garrafa', 'kg', 'litro', 'peça', 'par')),

  -- sem CASCADE: não dá para excluir uma categoria que ainda tem itens
  CONSTRAINT fk_item_categoria FOREIGN KEY (id_categoria)
    REFERENCES categoria (id_categoria)
    ON DELETE RESTRICT ON UPDATE CASCADE
);


-- ---------------------------------------------------------------------
-- doacao: cada doação recebida. Um doador faz várias doações (1:N)
-- ---------------------------------------------------------------------
CREATE TABLE doacao (
  id_doacao   INT AUTO_INCREMENT PRIMARY KEY,
  id_doador   INT NOT NULL,
  data_doacao DATE NOT NULL,
  observacao  VARCHAR(255),
  criado_em   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

  -- a ONG começou a registrar doações no sistema a partir de 2020
  CONSTRAINT ck_doacao_data CHECK (data_doacao >= '2020-01-01'),

  -- sem CASCADE: o banco impede excluir um doador que tem doações,
  -- protegendo o histórico da ONG
  CONSTRAINT fk_doacao_doador FOREIGN KEY (id_doador)
    REFERENCES doador (id_doador)
    ON DELETE RESTRICT ON UPDATE CASCADE,

  -- acelera o relatório mensal e o filtro por período
  INDEX idx_doacao_data (data_doacao)
);


-- ---------------------------------------------------------------------
-- doacao_item: tabela associativa do N:N entre doacao e item.
-- Guarda o atributo da relação: a quantidade doada de cada item.
-- ---------------------------------------------------------------------
CREATE TABLE doacao_item (
  id_doacao  INT NOT NULL,
  id_item    INT NOT NULL,
  quantidade INT NOT NULL,

  -- chave composta: o mesmo item não aparece duas vezes na mesma doação
  PRIMARY KEY (id_doacao, id_item),

  -- regra de negócio: não existe doação de zero ou de quantidade negativa
  CONSTRAINT ck_doacao_item_qtd CHECK (quantidade > 0 AND quantidade <= 10000),

  -- excluir a doação apaga os itens dela (o filho não faz sentido sem o pai)
  CONSTRAINT fk_doacao_item_doacao FOREIGN KEY (id_doacao)
    REFERENCES doacao (id_doacao)
    ON DELETE CASCADE ON UPDATE CASCADE,

  -- sem CASCADE: não dá para excluir um item que já foi doado
  CONSTRAINT fk_doacao_item_item FOREIGN KEY (id_item)
    REFERENCES item (id_item)
    ON DELETE RESTRICT ON UPDATE CASCADE
);
