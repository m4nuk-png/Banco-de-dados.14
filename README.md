# Sistema Escolar — Escopo Inicial e Decisão Tecnológica

> Entregável de Banco de Dados — Escopo Inicial e Decisão Tecnológica de Projeto (Semana 14)

Projeto acadêmico de um **Sistema de Gestão Escolar**: cadastro de alunos, professores, disciplinas e turmas, com matrícula de alunos e registro de notas e frequência.

---

## 👥 Integrantes do Grupo

| Nome | Matrícula |
|------|-----------|
| _(preencher)_ | _(preencher)_ |
| _(preencher)_ | _(preencher)_ |
| _(preencher)_ | _(preencher)_ |

---

## Parte 1 — Formação e Definição do Escopo

### Tema do projeto
**Sistema de Gestão Escolar.**

Para evitar *scope creep*, o projeto foca **apenas** no núcleo acadêmico: matrícula de alunos em turmas e registro do desempenho (nota e frequência). Funções como financeiro, biblioteca e portal de comunicação ficam **fora do escopo** deste primeiro momento.

### Requisitos funcionais (o que o sistema deve fazer)
1. Cadastrar, consultar e atualizar **alunos**.
2. Cadastrar, consultar e atualizar **professores**.
3. Cadastrar **disciplinas** com sua carga horária.
4. Criar **turmas** vinculadas a uma disciplina e a um professor responsável.
5. **Matricular** alunos em turmas, impedindo matrícula duplicada na mesma turma.
6. Registrar e consultar **nota final** e **frequência** de cada aluno por turma.

### Requisitos não-funcionais
1. **Integridade e consistência (ACID):** matrículas e notas não podem ficar em estado inconsistente — por exemplo, não pode existir matrícula apontando para um aluno ou turma inexistente.
2. **Disponibilidade e desempenho:** o sistema deve responder a consultas de matrícula e boletim em menos de 1 segundo e suportar os acessos simultâneos de um período de matrícula (centenas de alunos ao mesmo tempo).

---

## Parte 2 — Entidades e Decisão Tecnológica

### Entidades principais e relacionamentos

| Entidade | Descrição | Relacionamentos |
|----------|-----------|-----------------|
| **Aluno** | Pessoa matriculada na instituição. | Participa de várias **Matrículas**. |
| **Professor** | Docente responsável por turmas. | Ministra várias **Turmas**. |
| **Disciplina** | Matéria oferecida (ex.: Banco de Dados). | É oferecida em várias **Turmas**. |
| **Turma** | Oferta de uma disciplina em um período, com um professor. | Pertence a uma **Disciplina** e a um **Professor**; possui várias **Matrículas**. |
| **Matrícula** | Entidade associativa que liga **Aluno** e **Turma** e guarda nota e frequência. | Liga **Aluno** ↔ **Turma** (resolve o N:N). |

Resumo das cardinalidades:
- Um **Professor** ministra várias **Turmas** (1:N).
- Uma **Disciplina** é oferecida em várias **Turmas** (1:N).
- Um **Aluno** cursa várias **Turmas** e uma **Turma** tem vários **Alunos** → relacionamento **N:N**, resolvido pela entidade associativa **Matrícula**.

### Decisão tecnológica
**PostgreSQL (banco relacional).**

### Justificativa
Escolhemos **PostgreSQL** porque o sistema é fortemente **transacional e estruturado**: os dados têm um formato fixo e bem definido (todo aluno tem nome, matrícula e e-mail; toda turma tem disciplina e professor) e os relacionamentos entre as entidades são o coração do sistema. A integridade **ACID** é obrigatória — não pode existir uma matrícula sem um aluno real, nem uma nota atribuída a uma turma que não existe. As **chaves estrangeiras** e **constraints** do modelo relacional garantem isso de forma nativa, e as consultas de boletim e histórico são naturalmente expressas com `JOIN`. Um banco NoSQL orientado a documentos exigiria duplicar dados ou controlar a integridade na aplicação, o que aumentaria o risco de inconsistência em um domínio onde a consistência é inegociável.

---

## Parte 3 — Modelagem e Script Inicial

### Diagrama Entidade-Relacionamento (DER)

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

> O diagrama acima é renderizado automaticamente pelo GitHub (Mermaid). A versão descritiva também está em [`docs/DER.md`](docs/DER.md).

### Script de criação
O script completo está em [`database/init.sql`](database/init.sql). Ele cria o banco, as cinco tabelas, as chaves estrangeiras e inclui dados de exemplo para teste.

Para executar:
```bash
# conectado ao PostgreSQL
createdb sistema_escolar
psql -d sistema_escolar -f database/init.sql
```

### Bônus — Regras de negócio (integridade)
Foram adicionadas `CHECK constraints` para proteger dados essenciais:

| Regra | Onde | Garantia |
|-------|------|----------|
| `chk_nota` | `matricula.nota_final` | Nota entre **0 e 10**. |
| `chk_frequencia` | `matricula.frequencia` | Frequência entre **0 e 100**. |
| `chk_carga_horaria` | `disciplina.carga_horaria` | Carga horária **> 0**. |
| `chk_semestre` | `turma.semestre` | Semestre só pode ser **1 ou 2**. |
| `chk_vagas` | `turma.vagas` | Número de vagas **> 0**. |
| `uq_aluno_turma` | `matricula` | Impede matrícula **duplicada** do mesmo aluno na mesma turma. |

---

## Parte 4 — Reflexão

**Por que a escolha do SGBD (Relacional vs. NoSQL) deve ser feita com base nos requisitos de acesso aos dados e não na preferência da equipe? Qual o impacto de uma escolha errada no início do projeto?**

A escolha do SGBD deve partir dos **requisitos de acesso aos dados** porque cada modelo é otimizado para um tipo de problema. O relacional brilha quando os dados são estruturados e as relações e a consistência são críticas; o NoSQL de documentos brilha quando o formato dos dados varia muito ou quando se precisa de escala horizontal com leituras simples. Decidir por "preferência" ou por "ser mais moderno" ignora como o sistema realmente vai ler e gravar os dados — que é o que determina o desempenho e a confiabilidade no dia a dia.

Uma escolha errada no início gera um impacto caro e difícil de reverter: **gargalos de performance** (consultas com muitos `JOIN` forçados sobre um banco que não foi feito para isso, ou o oposto, integridade controlada manualmente na aplicação), **dificuldade de modelagem** (forçar dados relacionais em documentos, ou duplicar e dessincronizar informação), e **custos desnecessários de infraestrutura e retrabalho**, já que migrar de SGBD com o projeto avançado costuma significar reescrever grande parte da camada de dados. Por isso o levantamento de requisitos e a análise das entidades vêm **antes** do código: é nessa fase que a arquitetura é decidida.

---

## 📁 Estrutura do Repositório

```
sistema-escolar/
├── README.md            # Escopo documentado (este arquivo)
├── docs/
│   └── DER.md           # Diagrama Entidade-Relacionamento e descrição
├── database/
│   └── init.sql         # Script de criação do banco + regras de negócio
└── src/
    └── .gitkeep         # Reservado para o código-fonte da aplicação
```
