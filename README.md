# ConectaDoa

Sistema de gestão de doações para ONGs. Projeto Integrador Extensionista II (ADS).

Cadastro de doadores, registro de doações com vários itens e login de voluntário.
Roda em ambiente local: frontend com Vite, API com Node.js e Express, banco MySQL.

## Pré-requisitos

- Node.js 22 ou mais recente
- pnpm (`npm install -g pnpm`)
- MySQL 8.0.16 ou mais recente rodando na máquina
- Git

## Como rodar

1. Clone o repositório e entre na pasta:

   ```
   git clone https://github.com/gubarreto/onu.git
   cd onu
   ```

2. Instale as dependências:

   ```
   pnpm install
   ```

3. Copie `.env.example` para `.env` e preencha a senha do banco (`DB_PASSWORD`) e o `JWT_SECRET`:

   ```
   cp .env.example .env
   ```

   No Windows (PowerShell): `Copy-Item .env.example .env`

4. Crie o banco e os dados de exemplo. No cliente do MySQL (`mysql -u root -p`), a partir da pasta do projeto:

   ```
   SOURCE database/schema.sql;
   SOURCE database/seed.sql;
   ```

   Também funciona abrindo os dois arquivos, nessa ordem, no MySQL Workbench, ou rodando `pnpm run db`.

5. Em um terminal, inicie a API:

   ```
   pnpm run api
   ```

6. Em outro terminal, inicie o frontend:

   ```
   pnpm run dev
   ```

7. Abra http://localhost:5173 e entre com o usuário de demonstração.

## Usuário de demonstração

| E-mail                 | Senha         |
| ---------------------- | ------------- |
| voluntario@exemplo.com | conectadoa123 |

Para trocar a senha, gere um novo hash com `node server/gerar-hash.js NOVA_SENHA`
e substitua o valor de `senha_hash` no `database/seed.sql`.

## Variáveis de ambiente

| Variável                 | Para que serve                                           |
| ------------------------ | -------------------------------------------------------- |
| `PORT`                   | Porta da API (padrão 3000)                               |
| `DB_HOST`, `DB_PORT`     | Endereço do banco. Use `127.0.0.1` em vez de `localhost` |
| `DB_USER`, `DB_PASSWORD` | Usuário e senha do banco                                 |
| `DB_NAME`                | Nome do banco (`conectadoa`)                             |
| `JWT_SECRET`             | Segredo que assina os tokens de login                    |
| `JWT_EXPIRES_IN`         | Validade do token (padrão `8h`)                          |

## Banco de dados

O `database/schema.sql` tem 6 tabelas: `usuario`, `doador`, `categoria`, `item`, `doacao`
e `doacao_item` (associativa do N:N entre doação e item). Além das chaves, o próprio banco
garante as regras do negócio com `CHECK`, `UNIQUE` e `FOREIGN KEY`: doador precisa ter
e-mail ou telefone, quantidade doada maior que zero, um doador com doações não pode ser
excluído e excluir uma doação apaga os itens dela.

LGPD: o sistema guarda só nome, e-mail e telefone do doador. CPF e endereço ficaram de fora.

## Rotas da API

| Método           | Rota              | Token? |
| ---------------- | ----------------- | ------ |
| GET              | /api/health       | não    |
| POST             | /api/auth/login   | não    |
| GET, POST        | /api/doadores     | sim    |
| GET, PUT, DELETE | /api/doadores/:id | sim    |
| GET              | /api/itens        | sim    |
| GET, POST        | /api/doacoes      | sim    |

O contrato completo está em `openapi.yaml`. Testes manuais em `api.http`.

## Backup do banco

```
mysqldump -u root -p conectadoa > backup.sql
```

## Estrutura

```
database/   schema.sql e seed.sql
server/     API Express (index.js, db.js, auth.js, validacao.js, criar-banco.js, routes/)
src/        frontend (main.js, api.js, ui.js, pages/, style.css)
```
