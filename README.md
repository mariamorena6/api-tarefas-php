# API de Tarefas — Projeto Final Integração DevOps

API REST em PHP com um CRUD completo de tarefas e persistência em SQLite, desenvolvida para aplicar práticas de DevOps, CI/CD, conteinerização e DevSecOps.

## Integrantes
- Maria Morena da Silva Couto (Aplicação e Testes) – @mariamorena6
- Ana Julia Cardoso dos Santos  (CI/CD e Publicação de Imagem) – @Ana-123-Julia
- Jonathan Oliveira Rodrigues (Infraestrutura, DevSecOps e Documentação) – @abc15432

## Tecnologias e ferramentas
- **Linguagem e Runtime:** PHP 8.3 (Apache)
- **Banco de Dados:** SQLite (`PDO_SQLITE`)
- **Gerenciador de Dependências e Testes:** Composer e PHPUnit
- **Análise Estática e Segurança (DevSecOps):** Composer Audit, PHPStan (nível 5) e Trivy
- **Conteinerização e Orquestração:** Docker e Docker Compose
- **CI/CD e Registro de Artefatos:** GitHub Actions e GitHub Container Registry (GHCR)

## Como executar e testar a API

### 1. Configurar variáveis de ambiente
Copie o arquivo de exemplo para criar o `.env` local (ignorado pelo Git):
```bash
cp .env.example .env
```

### 2. Subir a aplicação com Docker Compose
```bash
docker compose pull
docker compose up -d
```
A API ficará disponível em `http://localhost:8000`.

### 3. Endpoints disponíveis e exemplos de teste

| Método | Rota | Descrição | Status de Sucesso |
| :--- | :--- | :--- | :--- |
| `GET` | `/health` | Verifica a saúde da API e a versão em execução | `200 OK` |
| `GET` | `/tarefas` | Lista todas as tarefas (aceita filtro `?concluida=1` ou `0`) | `200 OK` |
| `POST` | `/tarefas` | Cria uma nova tarefa (`{"titulo": "..."}`) | `201 Created` |
| `GET` | `/tarefas/{id}` | Busca uma tarefa específica pelo ID | `200 OK` |
| `PUT` | `/tarefas/{id}` | Atualiza título ou status (`concluida`) de uma tarefa | `200 OK` |
| `DELETE` | `/tarefas/{id}` | Remove uma tarefa pelo ID | `204 No Content` |

Exemplos rápidos com `curl`:
```bash
# Verificar saúde e versão
curl http://localhost:8000/health

# Criar uma tarefa
curl -X POST http://localhost:8000/tarefas \
  -H "Content-Type: application/json" \
  -d '{"titulo":"Finalizar entrega DevOps"}'

# Listar tarefas
curl http://localhost:8000/tarefas
```

## Estratégia de versionamento e branches
- **Branch `main` protegida:** bloqueada para commits diretos; toda alteração entra via Pull Request com aprovação de revisor e pipeline verde.
- **Padrão de branches:**
  - `feat/*` e `fix/*`: novas funcionalidades e correções na API
  - `ci/*`: configuração de pipeline e publicação de imagem
  - `infra/*`: arquivos de infraestrutura e Docker Compose
  - `sec/*`: verificações de segurança no pipeline
  - `docs/*`: documentação do projeto
- **Commits:** seguem o padrão *Conventional Commits* (`feat:`, `fix:`, `ci:`, `docs:`).
- **Releases:** versionamento semântico via tags Git (`v1.0.0`, `v1.1.0`, `v1.2.0`).

## Pipeline de CI/CD
Configurado em `.github/workflows/ci.yml`, executado automaticamente em `pull_request` para `main`, `push` nas branches configuradas e criação de tags `v*`:
1. **`build-e-testes`:** configura PHP 8.3, valida `composer.json`, instala dependências, verifica sintaxe de todos os arquivos `.php`, executa a suíte PHPUnit e publica o relatório JUnit (`relatorio-testes.xml`).
2. **`seguranca`:** executa auditoria de dependências, análise estática de código, validação de ausência de arquivos `.env` versionados e scan de vulnerabilidades/segredos.
3. **`publicar-imagem`:** após aprovação dos jobs anteriores em eventos de `push`, constrói a imagem Docker e publica no GHCR com tags de SHA, SemVer e `latest`.

## Testes automatizados
Os testes automatizados ficam no diretório `tests/` e são executados com PHPUnit:
```bash
vendor/bin/phpunit --testdox
```
No CI, a execução gera também o artefato `relatorio-testes` no formato JUnit XML.

## Artefato
A imagem oficial da aplicação é construída a partir do `Dockerfile` (base `php:8.3-apache` com extensão SQLite habilitada e `APP_VERSION` injetada no build) e publicada no GitHub Container Registry:
- **Imagem:** `ghcr.io/mariamorena6/api-tarefas-php`
- **Tags disponíveis:** `latest`, hash do commit e versões semânticas (`v1.0.0`, `v1.1.0`, `v1.2.0`).

## Implantação, atualização e rollback
A implantação utiliza `docker-compose.yml` com volume persistente (`dados:/var/www/html/data`), garantindo que o banco SQLite não seja perdido entre reinicializações ou trocas de versão.

- **Atualizar para uma nova versão:**
  1. Altere `APP_TAG` no arquivo `.env` (ex.: `APP_TAG=v1.2.0`).
  2. Execute:
     ```bash
     docker compose pull && docker compose up -d
     ```
  3. Confirme a versão ativa em `curl http://localhost:8000/health`.

- **Rollback para versão anterior:**
  1. Defina a tag anterior estável no `.env` (ex.: `APP_TAG=v1.0.0`).
  2. Recrie o container apontando para a imagem anterior:
     ```bash
     docker compose up -d
     ```
  3. Valide o retorno da versão anterior em `curl http://localhost:8000/health`.

## Segurança e monitoramento
- **Gestão de segredos:** `.env` listado no `.gitignore` e `.dockerignore`; apenas `.env.example` é versionado.
- **Controles DevSecOps no CI:**
  - `composer audit --no-interaction` para detectar vulnerabilidades conhecidas em pacotes.
  - `phpstan analyse src public --level=5` para análise estática e prevenção de falhas de tipagem/lógica.
  - Verificação automatizada impedindo o versionamento acidental do arquivo `.env`.
  - Scan de sistema de arquivos com **Trivy** (`vuln,secret`) buscando segredos expostos e falhas críticas.
- **Monitoramento e Logs:**
  - Endpoint `/health` monitorado nativamente pelo `healthcheck` do `docker-compose.yml` a cada 30 segundos.
  - Logs estruturados registrados pela classe `App\Logger` para operações de criação, exclusão, erros de validação e falhas internas.

## Evidências
- **Repositório e Histórico de Branches/Commits:** https://github.com/mariamorena6/api-tarefas-php
- **Pull Requests e Revisões:** https://github.com/mariamorena6/api-tarefas-php/pulls
- **Execuções do Pipeline (CI/CD e Segurança):** https://github.com/mariamorena6/api-tarefas-php/actions
- **Pacotes / Imagens Publicadas (GHCR):** https://github.com/mariamorena6/api-tarefas-php/pkgs/container/api-tarefas-php
- **Releases e Tags:** https://github.com/mariamorena6/api-tarefas-php/releases
