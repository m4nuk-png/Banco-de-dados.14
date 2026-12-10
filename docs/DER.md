# Diagrama Entidade-Relacionamento (DER)

Sistema Escolar — modelo relacional (PostgreSQL).

## Diagrama

```mermaid
erDiagram
    PROFESSOR ||--o{ TURMA : ministra
    DISCIPLINA ||--o{ TURMA : "e oferecida em"
    TURMA ||--o{ MATRICULA : possui
    ALUNO ||--o{ MATRICULA : realiza

    PROFESSOR {
        int id_professor PK
        varchar nome
        varchar email
        varchar titulacao
        date data_admissao
    }
    DISCIPLINA {
        int id_disciplina PK
        varchar nome
        int carga_horaria
    }
    ALUNO {
        int id_aluno PK
        varchar nome
        varchar email
        varchar matricula
        date data_nascimento
        date data_ingresso
    }
    TURMA {
        int id_turma PK
        int id_disciplina FK
        int id_professor FK
        int ano
        int semestre
        int vagas
    }
    MATRICULA {
        int id_matricula PK
        int id_aluno FK
        int id_turma FK
        date data_matricula
        numeric nota_final
        numeric frequencia
    }
```

## Descrição dos relacionamentos

- **Professor (1) — (N) Turma:** um professor pode ser responsável por várias turmas; cada turma tem exatamente um professor.
- **Disciplina (1) — (N) Turma:** uma disciplina pode ser ofertada em várias turmas (em períodos diferentes); cada turma refere-se a uma única disciplina.
- **Aluno (N) — (N) Turma:** um aluno cursa várias turmas e uma turma reúne vários alunos. Esse relacionamento N:N é resolvido pela entidade associativa **Matrícula**.
- **Matrícula:** além de ligar aluno e turma, armazena os atributos do vínculo — data da matrícula, nota final e frequência.

## Chaves

- **Chaves primárias (PK):** `id_professor`, `id_disciplina`, `id_aluno`, `id_turma`, `id_matricula`.
- **Chaves estrangeiras (FK):** `turma.id_disciplina`, `turma.id_professor`, `matricula.id_aluno`, `matricula.id_turma`.
- **Chave única composta:** `(id_aluno, id_turma)` em `matricula`, para impedir matrícula duplicada.
