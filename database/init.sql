-- ============================================================
-- Sistema Escolar - Script de Inicializacao do Banco de Dados
-- SGBD: PostgreSQL
-- Autor: Grupo (preencher integrantes no README)
-- ============================================================
-- Este script cria o banco, as tabelas principais e aplica
-- regras de negocio (CHECK constraints) para garantir a
-- integridade dos dados essenciais.
-- ============================================================

-- ------------------------------------------------------------
-- 1. Criacao do banco de dados
-- ------------------------------------------------------------
-- Obs.: execute a linha abaixo conectado a um banco existente
-- (ex.: 'postgres'). Depois conecte-se ao banco criado para
-- rodar o restante do script.
--
--   CREATE DATABASE sistema_escolar;
--   \c sistema_escolar
-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- 2. Entidade: PROFESSOR
-- ------------------------------------------------------------
CREATE TABLE professor (
    id_professor   SERIAL PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    email          VARCHAR(120) NOT NULL UNIQUE,
    titulacao      VARCHAR(40),
    data_admissao  DATE NOT NULL DEFAULT CURRENT_DATE
);

-- ------------------------------------------------------------
-- 3. Entidade: DISCIPLINA
-- ------------------------------------------------------------
CREATE TABLE disciplina (
    id_disciplina  SERIAL PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    carga_horaria  INTEGER NOT NULL,
    -- Regra de negocio (BONUS): carga horaria precisa ser positiva
    CONSTRAINT chk_carga_horaria CHECK (carga_horaria > 0)
);

-- ------------------------------------------------------------
-- 4. Entidade: ALUNO
-- ------------------------------------------------------------
CREATE TABLE aluno (
    id_aluno       SERIAL PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    email          VARCHAR(120) NOT NULL UNIQUE,
    matricula      VARCHAR(20) NOT NULL UNIQUE,
    data_nascimento DATE,
    data_ingresso  DATE NOT NULL DEFAULT CURRENT_DATE
);

-- ------------------------------------------------------------
-- 5. Entidade: TURMA
-- Uma turma pertence a UMA disciplina e e ministrada por UM professor.
-- ------------------------------------------------------------
CREATE TABLE turma (
    id_turma       SERIAL PRIMARY KEY,
    id_disciplina  INTEGER NOT NULL,
    id_professor   INTEGER NOT NULL,
    ano            INTEGER NOT NULL,
    semestre       INTEGER NOT NULL,
    vagas          INTEGER NOT NULL DEFAULT 40,
    CONSTRAINT fk_turma_disciplina
        FOREIGN KEY (id_disciplina) REFERENCES disciplina (id_disciplina),
    CONSTRAINT fk_turma_professor
        FOREIGN KEY (id_professor) REFERENCES professor (id_professor),
    -- Regras de negocio (BONUS)
    CONSTRAINT chk_semestre CHECK (semestre IN (1, 2)),
    CONSTRAINT chk_vagas CHECK (vagas > 0)
);

-- ------------------------------------------------------------
-- 6. Entidade associativa: MATRICULA
-- Resolve o relacionamento N:N entre ALUNO e TURMA.
-- Um aluno pode cursar varias turmas; uma turma tem varios alunos.
-- ------------------------------------------------------------
CREATE TABLE matricula (
    id_matricula   SERIAL PRIMARY KEY,
    id_aluno       INTEGER NOT NULL,
    id_turma       INTEGER NOT NULL,
    data_matricula DATE NOT NULL DEFAULT CURRENT_DATE,
    nota_final     NUMERIC(4,2),
    frequencia     NUMERIC(5,2),
    CONSTRAINT fk_matricula_aluno
        FOREIGN KEY (id_aluno) REFERENCES aluno (id_aluno),
    CONSTRAINT fk_matricula_turma
        FOREIGN KEY (id_turma) REFERENCES turma (id_turma),
    -- Um aluno nao pode se matricular duas vezes na mesma turma
    CONSTRAINT uq_aluno_turma UNIQUE (id_aluno, id_turma),
    -- Regras de negocio (BONUS)
    CONSTRAINT chk_nota CHECK (nota_final IS NULL OR nota_final BETWEEN 0 AND 10),
    CONSTRAINT chk_frequencia CHECK (frequencia IS NULL OR frequencia BETWEEN 0 AND 100)
);

-- ------------------------------------------------------------
-- 7. Dados de exemplo (opcional - para teste rapido)
-- ------------------------------------------------------------
INSERT INTO professor (nome, email, titulacao)
VALUES ('Ana Souza', 'ana.souza@escola.edu', 'Mestre'),
       ('Carlos Lima', 'carlos.lima@escola.edu', 'Doutor');

INSERT INTO disciplina (nome, carga_horaria)
VALUES ('Banco de Dados', 80),
       ('Algoritmos', 60);

INSERT INTO aluno (nome, email, matricula, data_nascimento)
VALUES ('Joao Pereira', 'joao.pereira@aluno.edu', '2026001', '2005-03-14'),
       ('Maria Santos', 'maria.santos@aluno.edu', '2026002', '2004-11-02');

INSERT INTO turma (id_disciplina, id_professor, ano, semestre, vagas)
VALUES (1, 1, 2026, 2, 40);

INSERT INTO matricula (id_aluno, id_turma, nota_final, frequencia)
VALUES (1, 1, 8.5, 92.0),
       (2, 1, 9.0, 88.5);

-- ------------------------------------------------------------
-- Fim do script
-- ------------------------------------------------------------
